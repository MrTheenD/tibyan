import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show SnackBarAction;
import 'package:flutter/widgets.dart' show AppLifecycleListener, Text;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:drift/drift.dart' show TableUpdateQuery;

import '../prayer/prayer_providers.dart' show iqamaProvider;
import '../../core/db/habit_tables.dart' show newUuid;
import '../../core/downloads/download_notices_host.dart' show appMessengerKey;
import '../../core/downloads/download_registry.dart';
import '../../core/router/app_router.dart' show appRouterProvider;
import '../../core/settings/settings_controller.dart';
import '../../core/ui/app_toast.dart';
import '../../l10n/app_localizations.dart';
import '../../core/sync/cloud/cloud_store.dart';
import '../../core/sync/cloud/cloud_sync_engine.dart';
import '../../core/sync/cloud/desktop_google_auth.dart';
import '../../core/sync/cloud/google_drive_store.dart';
import '../../core/sync/cloud/icloud_store.dart';
import '../../core/sync/cloud/sync_providers.dart';
import '../../core/sync/cloud/sync_records.dart';
import '../khatma/khatma_providers.dart';
import '../prayer/data/qibla_photo_sync.dart';
import '../prayer/data/qibla_places_repository.dart';
import '../mushaf/mushaf_providers.dart';
import '../suggestions/suggestion_providers.dart'
    show suggestionsRefreshProvider;

/// The platform of this build, in the names [SyncProviders] knows.
String syncPlatformOs() => SyncProviders.osOf(
  isWeb: kIsWeb,
  isIOS: !kIsWeb && Platform.isIOS,
  isMacOS: !kIsWeb && Platform.isMacOS,
  isAndroid: !kIsWeb && Platform.isAndroid,
  isWindows: !kIsWeb && Platform.isWindows,
  isLinux: !kIsWeb && Platform.isLinux,
);

/// The platform, as a provider so tests can be an Apple device or a phone
/// without one.
final syncPlatformProvider = Provider<String>((ref) => syncPlatformOs());

/// The reader's chosen cloud on this device ([SyncProvider.icloud] or
/// [SyncProvider.gdrive]); null where the platform offers none.
final syncProviderProvider =
    NotifierProvider<SyncProviderController, SyncProvider?>(
      SyncProviderController.new,
    );

class SyncProviderController extends Notifier<SyncProvider?> {
  static const key = 'sync.cloud.provider';

  @override
  SyncProvider? build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return SyncProviders.resolve(
      os: ref.watch(syncPlatformProvider),
      saved: prefs.getString(key),
    );
  }

  /// Saves the reader's choice. Nothing is deleted from either cloud: the
  /// other one keeps its copy. The next sync starts afresh for this
  /// provider (its own file goes up, the records on it come down).
  Future<void> select(SyncProvider p) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(key, p.id);
    await prefs.remove(CloudSyncController.lastSyncKey);
    await prefs.remove(CloudSyncEngine.uploadedHashKey);
    state = p;
    debugPrint(
      'sync: provider -> ${p.id}; saved=${prefs.getString(key)} '
      'hash=${prefs.getString(CloudSyncEngine.uploadedHashKey)}',
    );
  }
}

/// The iCloud store of this build (Apple).
final icloudStoreProvider = Provider<CloudStore>((ref) => ICloudStore());

/// The Google Drive store of this build, signed in by whichever client the
/// platform has: google_sign_in on Android and on Apple, the browser flow
/// on Windows and Linux.
final googleDriveStoreProvider = Provider<CloudStore>((ref) {
  if (!kIsWeb && (Platform.isIOS || Platform.isMacOS)) {
    return GoogleDriveStore.withAppleSignIn();
  }
  if (!kIsWeb && Platform.isAndroid) {
    return GoogleDriveStore.withGoogleSignIn();
  }
  return desktopGoogleDriveStore(prefs: ref.read(sharedPreferencesProvider));
});

/// The reader's own cloud on this platform: iCloud on Apple devices, or
/// Google Drive — the primary there on Android and Windows/Linux, and the
/// second choice on Apple. None on the web.
final cloudStoreProvider = Provider<CloudStore?>((ref) {
  if (kIsWeb) return null;
  final os = ref.watch(syncPlatformProvider);
  final p = ref.watch(syncProviderProvider) ?? SyncProviders.resolve(os: os);
  return switch (p) {
    SyncProvider.icloud => ref.watch(icloudStoreProvider),
    SyncProvider.gdrive => ref.watch(googleDriveStoreProvider),
    null => null,
  };
});

enum SyncPhase { idle, syncing, failed }

class CloudSyncState {
  const CloudSyncState({
    required this.enabled,
    this.kind,
    this.unavailable,
    this.phase = SyncPhase.idle,
    this.lastSync,
  });

  /// The reader switched sync on.
  final bool enabled;

  /// `icloud` or `gdrive`; null where there is no store.
  final String? kind;

  /// Why sync cannot run now; null when it can (or before the first check).
  final CloudUnavailable? unavailable;
  final SyncPhase phase;
  final DateTime? lastSync;

  CloudSyncState copyWith({
    bool? enabled,
    CloudUnavailable? Function()? unavailable,
    SyncPhase? phase,
    DateTime? lastSync,
  }) => CloudSyncState(
    enabled: enabled ?? this.enabled,
    kind: kind,
    unavailable: unavailable == null ? this.unavailable : unavailable(),
    phase: phase ?? this.phase,
    lastSync: lastSync ?? this.lastSync,
  );
}

final cloudSyncProvider = NotifierProvider<CloudSyncController, CloudSyncState>(
  CloudSyncController.new,
);

/// What the screen shows before a provider switch: the two clouds and how
/// many device files each one has. Nothing is deleted on either side.
class SyncSwitchPreview {
  const SyncSwitchPreview({
    required this.from,
    required this.to,
    required this.fromDevices,
    required this.toDevices,
  });

  final SyncProvider from;
  final SyncProvider to;
  final int fromDevices;
  final int toDevices;
}

/// «المزامنة»: off until the reader switches it on. Then it syncs at start,
/// when the app comes back, a little after a change, and on «زامن الآن».
/// It never blocks the screen: a failed sync is tried again next time.
class CloudSyncController extends Notifier<CloudSyncState> {
  static const enabledKey = 'sync.cloud.enabled';
  static const lastSyncKey = 'sync.cloud.lastSync';
  static const deviceIdKey = 'sync.deviceId';

  /// The one-time «there are downloads on your other devices» notice.
  static const otherDownloadsNoticeKey = 'downloads.fromDevices.seen';

  /// How long after a change the sync waits for more changes.
  static const debounce = Duration(seconds: 20);

  Timer? _timer;
  Future<void>? _running;
  bool _applying = false;

  CloudStore? get _store => ref.read(cloudStoreProvider);

  @override
  CloudSyncState build() {
    final prefs = ref.read(sharedPreferencesProvider);
    final store = ref.watch(cloudStoreProvider);
    final last = prefs.getInt(lastSyncKey);
    final enabled = store != null && (prefs.getBool(enabledKey) ?? false);

    final lifecycle = AppLifecycleListener(onResume: _soon);
    final db = ref.read(userDatabaseProvider);
    final changes = db
        .tableUpdates(
          TableUpdateQuery.allOf([
            for (final t in db.allTables)
              if (syncedEntities.containsKey(t.actualTableName))
                TableUpdateQuery.onTable(t),
          ]),
        )
        .listen((_) => _changed());
    ref.listen(settingsProvider, (_, _) => _changed());
    ref.onDispose(() {
      lifecycle.dispose();
      unawaited(changes.cancel());
      _timer?.cancel();
    });
    if (enabled) Future.microtask(_soon);
    return CloudSyncState(
      enabled: enabled,
      kind: store?.kind,
      lastSync: last == null ? null : DateTime.fromMillisecondsSinceEpoch(last),
    );
  }

  void _changed() {
    if (!state.enabled || _applying) return;
    _timer?.cancel();
    _timer = Timer(debounce, () => unawaited(syncNow()));
  }

  void _soon() {
    if (state.enabled) unawaited(syncNow());
  }

  /// Checks the store without syncing (for the screen).
  Future<void> refresh() async {
    final store = _store;
    if (store == null) {
      state = state.copyWith(unavailable: () => CloudUnavailable.unsupported);
      return;
    }
    final why = await store.unavailable();
    state = state.copyWith(unavailable: () => why);
  }

  String _deviceId() {
    final prefs = ref.read(sharedPreferencesProvider);
    final have = prefs.getString(deviceIdKey);
    if (have != null) return have;
    final id = newUuid();
    unawaited(prefs.setString(deviceIdKey, id));
    return id;
  }

  CloudSyncEngine _engine(CloudStore store) => CloudSyncEngine(
    db: ref.read(userDatabaseProvider),
    prefs: SharedSyncPrefs(ref.read(sharedPreferencesProvider)),
    store: store,
    deviceId: _deviceId(),
  );

  /// Switches sync on, asking the reader to sign in when the store needs
  /// it. Returns whether it is on. Throws [CloudConnectException] when the
  /// sign-in did not finish, so the screen can say why.
  Future<bool> enable() async {
    final store = _store;
    if (store == null) return false;
    bool ok;
    try {
      ok = await store.connect();
    } on CloudConnectException {
      await refresh();
      rethrow;
    } on Object catch (e) {
      debugPrint('sync connect: $e');
      ok = false;
    }
    if (!ok) {
      await refresh();
      return false;
    }
    await ref.read(sharedPreferencesProvider).setBool(enabledKey, true);
    state = state.copyWith(enabled: true, unavailable: () => null);
    unawaited(syncNow());
    return true;
  }

  /// Stops syncing; what is in the cloud stays there.
  Future<void> disable() async {
    _timer?.cancel();
    await ref.read(sharedPreferencesProvider).setBool(enabledKey, false);
    state = state.copyWith(enabled: false, phase: SyncPhase.idle);
  }

  /// «إيقاف المزامنة وحذف بيانات السحابة»: stops syncing and deletes every
  /// device's sync file from the reader's cloud. What is on this device
  /// stays. Throws when the cloud cannot be reached (nothing is turned off
  /// then).
  Future<void> disableAndDeleteCloud() async {
    final store = _store;
    if (store == null) return;
    await _running;
    await store.deleteAll();
    await _engine(store).forget();
    await disable();
    await store.disconnect();
  }

  /// What would move when the reader switches to [to]: how many device
  /// files each side has. Never changes anything, on either side.
  Future<SyncSwitchPreview> previewSwitch(SyncProvider to) async {
    final from = ref.read(syncProviderProvider) ?? to;
    final current = storeFor(from);
    final target = storeFor(to);
    Future<int> files(CloudStore? s) async {
      if (s == null) return 0;
      try {
        return (await s.readAll()).length;
      } on Object catch (e) {
        debugPrint('sync preview: $e');
        return 0;
      }
    }

    return SyncSwitchPreview(
      from: from,
      to: to,
      fromDevices: await files(current),
      toDevices: await files(target),
    );
  }

  /// Signs in to [to] (Google asks once) without switching to it yet.
  /// Returns whether the provider can be used now.
  Future<bool> connectProvider(SyncProvider to) async {
    final store = storeFor(to);
    if (store == null) return false;
    try {
      return await store.connect();
    } on CloudConnectException {
      rethrow;
    } on Object catch (e) {
      debugPrint('sync connect: $e');
      return false;
    }
  }

  CloudStore? storeFor(SyncProvider p) => switch (p) {
    SyncProvider.icloud => ref.read(icloudStoreProvider),
    SyncProvider.gdrive => ref.read(googleDriveStoreProvider),
  };

  /// Why the provider this device is not using cannot be used here, if it
  /// cannot (a build without its client, or a phone without Google Play
  /// services). Null when the reader could switch to it.
  Future<CloudUnavailable?> otherAvailability() async {
    final os = ref.read(syncPlatformProvider);
    if (!SyncProviders.hasChoice(os)) return CloudUnavailable.unsupported;
    final current = ref.read(syncProviderProvider);
    for (final p in SyncProviders.forPlatform(os)) {
      if (p == current) continue;
      final store = storeFor(p);
      if (store == null) return CloudUnavailable.unsupported;
      try {
        return await store.unavailable();
      } on Object catch (e) {
        debugPrint('sync other: $e');
        return CloudUnavailable.notInThisBuild;
      }
    }
    return CloudUnavailable.unsupported;
  }

  /// Switches this device to another provider, after the reader has seen
  /// the preview. Nothing is deleted from the one left behind, and if sync
  /// is on it signs in again when the new cloud needs it and syncs at once,
  /// so the reader never has to switch sync off and on by hand.
  Future<void> selectProvider(SyncProvider to) async {
    final wasEnabled = state.enabled;
    await _running;
    await ref.read(syncProviderProvider.notifier).select(to);
    if (!wasEnabled) return;
    final store = _store;
    if (store == null) return;
    var why = await store.unavailable();
    debugPrint('sync: switched to ${to.id}; unavailable=$why');
    if (why == CloudUnavailable.noAccount) {
      try {
        await store.connect();
      } on CloudConnectException catch (e) {
        debugPrint('sync: sign-in after switch failed: $e');
        return;
      }
      why = await store.unavailable();
      debugPrint('sync: after sign-in to ${to.id}: unavailable=$why');
      if (why != null) return;
    }
    if (why != null) return;
    await syncNow();
    debugPrint('sync: switched to ${to.id} and synced');
  }

  /// Syncs now unless a sync is running (then waits for it).
  Future<void> syncNow() {
    final running = _running;
    if (running != null) return running;
    final f = _syncOnce().whenComplete(() => _running = null);
    return _running = f;
  }

  Future<void> _syncOnce() async {
    final store = _store;
    if (store == null || !state.enabled) {
      debugPrint('sync: skipped; store=$store enabled=${state.enabled}');
      return;
    }
    _timer?.cancel();
    final why = await store.unavailable();
    if (why != null) {
      debugPrint('sync: ${store.kind} unavailable: $why');
      state = state.copyWith(unavailable: () => why, phase: SyncPhase.failed);
      return;
    }
    state = state.copyWith(unavailable: () => null, phase: SyncPhase.syncing);
    try {
      _applying = true;
      final report = await _engine(store).sync();
      debugPrint(
        'sync: done ${store.kind} uploaded=${report.uploaded} '
        'applied=${report.applied}',
      );
      await _afterApply(report.changedEntities);
      try {
        await _noticeOtherDownloads();
      } on Object catch (e) {
        debugPrint('downloads notice: $e');
      }
      // «أماكني»: the rooms' photos, after their records. A failure here
      // leaves the records synced; the photos go next time.
      try {
        await QiblaPhotoSync(
          store,
          ref.read(qiblaPlacesRepositoryProvider),
        ).run();
      } on Object catch (e) {
        debugPrint('qibla photos: $e');
      }
      final now = DateTime.now();
      await ref
          .read(sharedPreferencesProvider)
          .setInt(lastSyncKey, now.millisecondsSinceEpoch);
      state = state.copyWith(phase: SyncPhase.idle, lastSync: now);
    } on Object catch (e) {
      debugPrint('sync: $e');
      state = state.copyWith(phase: SyncPhase.failed);
    } finally {
      // Writes made by the sync itself are not changes to sync again.
      Future.delayed(const Duration(milliseconds: 50), () => _applying = false);
    }
  }

  /// Tells the reader when a device syncs in downloads this one lacks:
  /// once per item (a later item brings the notice again). The Downloads
  /// Center always lists them all.
  Future<void> _noticeOtherDownloads() async {
    final prefs = ref.read(sharedPreferencesProvider);
    final seen = prefs.getStringList(otherDownloadsNoticeKey) ?? const [];
    final items = await ref.read(downloadRegistryProvider).remote();
    String idOf(RemoteDownload d) => '${d.kind.name}:${d.itemId}';
    final fresh = [
      for (final i in items)
        if (!seen.contains(idOf(i))) i,
    ];
    if (fresh.isEmpty) return;
    final messenger = appMessengerKey.currentState;
    final ctx = appMessengerKey.currentContext;
    if (messenger == null || ctx == null || !ctx.mounted) return;
    final l = AppLocalizations.of(ctx);
    messenger.showSnackBar(
      appToast(
        content: Text(l.downloadsFromDevicesNotice),
        action: SnackBarAction(
          label: l.downloadsOpen,
          // The messenger's own context sits above the router, so
          // `GoRouter.maybeOf` finds nothing; go through the app's router.
          onPressed: () => unawaited(
            ref.read(appRouterProvider).push<void>('/downloads'),
          ),
        ),
      ),
    );
    await prefs.setStringList(otherDownloadsNoticeKey, [
      for (final i in items) idOf(i),
    ]);
  }

  /// What shows the synced records is worked out again, without a restart.
  Future<void> _afterApply(Set<String> changed) async {
    // A snooze, a hidden kind or a clear from another device: the home
    // card follows at once.
    if (changed.contains('suggestion_state') ||
        changed.contains('feature_usage')) {
      ref.read(suggestionsRefreshProvider.notifier).bump();
    }
    if (changed.contains(prefEntity)) {
      ref
        ..invalidate(settingsProvider)
        ..invalidate(iqamaProvider);
    }
    if (changed.any(
      (e) =>
          khatmaEntities.contains(e) ||
          e == 'srs_item' ||
          e == 'memorization' ||
          e == 'hifz_goal' ||
          e.startsWith('recitation_'),
    )) {
      try {
        await ref.read(khatmaServiceProvider).afterRestore();
      } on Object catch (e) {
        debugPrint('after sync: $e');
      }
    }
  }
}
