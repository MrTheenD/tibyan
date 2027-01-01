import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tibyan/core/db/user_database.dart';
import 'package:tibyan/core/settings/settings_controller.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:tibyan/core/sync/cloud/cloud_store.dart';
import 'package:tibyan/core/sync/cloud/google_drive_store.dart';
import 'package:tibyan/core/sync/cloud/sync_providers.dart';
import 'package:tibyan/features/mushaf/mushaf_providers.dart';
import 'package:tibyan/core/sync/cloud/cloud_sync_engine.dart';
import 'package:tibyan/core/sync/cloud/sync_records.dart';
import 'package:tibyan/features/suggestions/data/suggestion_store.dart';
import 'package:tibyan/features/suggestions/domain/suggestion.dart';
import 'package:tibyan/features/suggestions/suggestion_providers.dart'
    show suggestionsRefreshProvider;
import 'package:tibyan/features/sync/sync_controller.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<(ProviderContainer, UserDatabase)> setUpContainer(
    CloudStore? store,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = UserDatabase(NativeDatabase.memory());
    final c = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        userDatabaseProvider.overrideWithValue(db),
        cloudStoreProvider.overrideWithValue(store),
      ],
    );
    addTearDown(() async {
      c.dispose();
      await db.close();
    });
    return (c, db);
  }

  testWidgets('off by default; switching on syncs and keeps the time', (
    tester,
  ) async {
    final store = MemoryCloudStore(kind: 'icloud');
    final (c, db) = (await tester.runAsync(() => setUpContainer(store)))!;
    expect(c.read(cloudSyncProvider).enabled, isFalse);
    await tester.runAsync(() async {
      await db.addBookmarkSet(
        name: 'الكهف',
        color: 1,
        surah: 18,
        ayah: 1,
        page: 293,
      );
      expect(await c.read(cloudSyncProvider.notifier).enable(), isTrue);
      await c.read(cloudSyncProvider.notifier).syncNow();
    });
    final s = c.read(cloudSyncProvider);
    expect(s.enabled, isTrue);
    expect(s.lastSync, isNotNull);
    expect(s.phase, SyncPhase.idle);
    expect(store.files.keys.single, startsWith('tibyan-sync-'));
    // Stop and delete: the cloud is empty, the device keeps its data.
    await tester.runAsync(
      () => c.read(cloudSyncProvider.notifier).disableAndDeleteCloud(),
    );
    expect(store.files, isEmpty);
    expect(c.read(cloudSyncProvider).enabled, isFalse);
    final rows = await tester.runAsync(() => db.select(db.bookmarkSets).get());
    expect(rows, hasLength(1));
  });

  // A «لاحقًا» from the other device reached the database but the home
  // card kept showing until the app was opened again.
  testWidgets('a synced snooze refreshes the suggestions at once', (
    tester,
  ) async {
    final store = MemoryCloudStore(kind: 'gdrive');
    final (c, _) = (await tester.runAsync(() => setUpContainer(store)))!;
    final other = UserDatabase(NativeDatabase.memory());
    addTearDown(other.close);
    await tester.runAsync(() async {
      expect(await c.read(cloudSyncProvider.notifier).enable(), isTrue);
      await c.read(cloudSyncProvider.notifier).syncNow();
      await SuggestionStore(other).snooze(
        const Suggestion(
          kind: SuggestionKind.tafsir,
          subject: '2:255',
          route: '/tafsir',
          score: 1,
        ),
      );
      await CloudSyncEngine(
        db: other,
        prefs: MapSyncPrefs(),
        store: store,
        deviceId: 'other-device',
      ).sync();
    });
    final before = c.read(suggestionsRefreshProvider);
    await tester.runAsync(() => c.read(cloudSyncProvider.notifier).syncNow());
    expect(c.read(suggestionsRefreshProvider), greaterThan(before));
  });

  testWidgets('a build without the capability cannot switch on', (
    tester,
  ) async {
    final store = MemoryCloudStore(
      kind: 'icloud',
      down: CloudUnavailable.notInThisBuild,
    );
    final (c, _) = (await tester.runAsync(() => setUpContainer(store)))!;
    final ok = await tester.runAsync(
      () => c.read(cloudSyncProvider.notifier).enable(),
    );
    expect(ok, isFalse);
    expect(c.read(cloudSyncProvider).enabled, isFalse);
    expect(
      c.read(cloudSyncProvider).unavailable,
      CloudUnavailable.notInThisBuild,
    );
  });

  testWidgets('a failed sync is reported and does not throw', (tester) async {
    final store = MemoryCloudStore(kind: 'gdrive');
    final (c, _) = (await tester.runAsync(() => setUpContainer(store)))!;
    await tester.runAsync(() async {
      await c.read(cloudSyncProvider.notifier).enable();
      await c.read(cloudSyncProvider.notifier).syncNow();
      store.down = CloudUnavailable.noAccount;
      await c.read(cloudSyncProvider.notifier).syncNow();
    });
    expect(c.read(cloudSyncProvider).phase, SyncPhase.failed);
    expect(c.read(cloudSyncProvider).unavailable, CloudUnavailable.noAccount);
  });

  testWidgets('a sign-in that did not finish is thrown to the screen', (
    tester,
  ) async {
    final store = _FailingConnect(kind: 'gdrive');
    final (c, _) = (await tester.runAsync(() => setUpContainer(store)))!;
    Object? error;
    await tester.runAsync(() async {
      try {
        await c.read(cloudSyncProvider.notifier).enable();
      } on Object catch (e) {
        error = e;
      }
    });
    expect(error, isA<CloudConnectException>());
    expect((error! as CloudConnectException).detail, 'Account reauth failed.');
    expect(c.read(cloudSyncProvider).enabled, isFalse);
  });

  /// An Apple device (iCloud first, Google Drive second) with both clouds
  /// in memory, and the saved preferences kept for a «restart».
  Future<(ProviderContainer, UserDatabase, SharedPreferences)> setUpApple({
    required CloudStore icloud,
    required CloudStore drive,
    SharedPreferences? prefs,
    String os = 'ios',
  }) async {
    if (prefs == null) SharedPreferences.setMockInitialValues({});
    final p = prefs ?? await SharedPreferences.getInstance();
    final db = UserDatabase(NativeDatabase.memory());
    final c = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(p),
        userDatabaseProvider.overrideWithValue(db),
        syncPlatformProvider.overrideWithValue(os),
        icloudStoreProvider.overrideWithValue(icloud),
        googleDriveStoreProvider.overrideWithValue(drive),
      ],
    );
    addTearDown(() async {
      c.dispose();
      await db.close();
    });
    return (c, db, p);
  }

  testWidgets('Apple: choosing Google Drive keeps iCloud and uploads there', (
    tester,
  ) async {
    final icloud = MemoryCloudStore(kind: 'icloud');
    final drive = MemoryCloudStore(kind: 'gdrive');
    final (c, db, prefs) = (await tester.runAsync(
      () => setUpApple(icloud: icloud, drive: drive),
    ))!;
    await tester.runAsync(() async {
      await db.addBookmarkSet(
        name: 'الكهف',
        color: 1,
        surah: 18,
        ayah: 1,
        page: 293,
      );
      expect(c.read(syncProviderProvider), SyncProvider.icloud);
      expect(await c.read(cloudSyncProvider.notifier).enable(), isTrue);
      await c.read(cloudSyncProvider.notifier).syncNow();
      expect(icloud.files, hasLength(1));

      // The preview counts both sides without touching either.
      final preview = await c
          .read(cloudSyncProvider.notifier)
          .previewSwitch(SyncProvider.gdrive);
      expect(preview.from, SyncProvider.icloud);
      expect(preview.to, SyncProvider.gdrive);
      expect(preview.fromDevices, 1);
      expect(preview.toDevices, 0);
      expect(icloud.files, hasLength(1));

      expect(
        await c
            .read(cloudSyncProvider.notifier)
            .connectProvider(SyncProvider.gdrive),
        isTrue,
      );
      await c
          .read(cloudSyncProvider.notifier)
          .selectProvider(SyncProvider.gdrive);
      await c.read(cloudSyncProvider.notifier).syncNow();
    });
    expect(c.read(syncProviderProvider), SyncProvider.gdrive);
    expect(c.read(cloudSyncProvider).kind, 'gdrive');
    expect(prefs.getString('sync.cloud.provider'), 'gdrive');
    // iCloud keeps its copy; Google Drive gets this device's file.
    expect(icloud.files, hasLength(1));
    expect(drive.files.keys.single, startsWith('tibyan-sync-'));

    // A later start keeps the reader's choice.
    final (c2, _, _) = (await tester.runAsync(
      () => setUpApple(icloud: icloud, drive: drive, prefs: prefs),
    ))!;
    expect(c2.read(syncProviderProvider), SyncProvider.gdrive);
  });

  testWidgets('Apple: a failed Google sign-in leaves the provider as it was', (
    tester,
  ) async {
    final icloud = MemoryCloudStore(kind: 'icloud');
    final drive = _FailingConnect(kind: 'gdrive');
    final (c, _, _) = (await tester.runAsync(
      () => setUpApple(icloud: icloud, drive: drive),
    ))!;
    Object? error;
    await tester.runAsync(() async {
      try {
        await c
            .read(cloudSyncProvider.notifier)
            .connectProvider(SyncProvider.gdrive);
      } on Object catch (e) {
        error = e;
      }
    });
    expect(error, isA<CloudConnectException>());
    expect(c.read(syncProviderProvider), SyncProvider.icloud);
    expect(c.read(cloudSyncProvider).kind, 'icloud');
  });

  test('Google sign-in errors keep their reason', () {
    final closed = cloudConnectError(
      const GoogleSignInException(code: GoogleSignInExceptionCode.canceled),
    );
    expect(closed.cancelled, isTrue);
    expect(closed.detail, isNull);
    final failed = cloudConnectError(
      const GoogleSignInException(
        code: GoogleSignInExceptionCode.canceled,
        description: '[16] Account reauth failed.',
      ),
    );
    expect(failed.detail, '[16] Account reauth failed.');
    // The picker closed: Google's «Cancelled by user» is not a reason.
    final byReader = cloudConnectError(
      const GoogleSignInException(
        code: GoogleSignInExceptionCode.canceled,
        description: '[16] Cancelled by user.',
      ),
    );
    expect(byReader.cancelled, isTrue);
    expect(byReader.detail, isNull);
    final config = cloudConnectError(
      const GoogleSignInException(
        code: GoogleSignInExceptionCode.clientConfigurationError,
      ),
    );
    expect(config.cancelled, isFalse);
    expect(config.detail, 'clientConfigurationError');
  });
}

class _FailingConnect extends MemoryCloudStore {
  _FailingConnect({super.kind});

  @override
  Future<bool> connect() async => throw const CloudConnectException(
    cancelled: true,
    detail: 'Account reauth failed.',
  );
}
