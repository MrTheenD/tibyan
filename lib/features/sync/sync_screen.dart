import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import '../../core/sync/cloud/cloud_store.dart';
import '../../core/sync/cloud/sync_providers.dart';
import '../../core/theme/interface_style.dart';
import '../../core/ui/app_toast.dart';
import '../../core/ui/look_kit.dart';
import '../../core/ui/responsive.dart';
import '../../l10n/app_localizations.dart';
import 'sync_controller.dart';

/// «المزامنة»: the switch, where the data goes, the status and last sync,
/// «زامن الآن», and stopping with the cloud data deleted.
class SyncScreen extends ConsumerStatefulWidget {
  const SyncScreen({super.key});

  @override
  ConsumerState<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends ConsumerState<SyncScreen> {
  bool _busy = false;

  /// Whether the other cloud (Apple: Google Drive, or iCloud when Drive is
  /// the one in use) can be offered as a second choice in this build.
  bool _otherOffered = false;

  @override
  void initState() {
    super.initState();
    unawaited(ref.read(cloudSyncProvider.notifier).refresh());
    unawaited(_checkOther());
  }

  Future<void> _checkOther() async {
    final why = await ref.read(cloudSyncProvider.notifier).otherAvailability();
    final offered = why == null || why == CloudUnavailable.noAccount;
    if (mounted) setState(() => _otherOffered = offered);
  }

  Future<void> _toggle(bool on) async {
    final c = ref.read(cloudSyncProvider.notifier);
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      on ? await c.enable() : await c.disable();
    } on CloudConnectException catch (e) {
      final why = e.detail;
      messenger.showSnackBar(
        appToast(
          content: Text(
            e.cancelled && why == null
                ? l.syncSignInCancelled
                : l.syncSignInFailed(why ?? ''),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// The other cloud: signs in to it, shows what each side has, and
  /// switches only after the reader agrees. Nothing is deleted anywhere.
  Future<void> _switchProvider(SyncProvider to) async {
    final l = AppLocalizations.of(context);
    final c = ref.read(cloudSyncProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      debugPrint('sync switch: connecting to ${to.id}');
      final ok = await c.connectProvider(to);
      if (!ok) {
        await c.refresh();
        messenger.showSnackBar(
          appToast(content: Text(l.syncConnectFailed(_providerName(to)))),
        );
        return;
      }
      final preview = await c.previewSwitch(to);
      debugPrint(
        'sync switch: preview ${preview.from.id}=${preview.fromDevices} '
        '-> ${preview.to.id}=${preview.toDevices}',
      );
      if (!mounted) return;
      final agreed = await showDialog<bool>(
        context: context,
        builder: (_) => LookTheme(
          child: Builder(
            builder: (context) => AlertDialog(
              title: Text(l.syncSwitchTitle(_providerName(to))),
              content: Text(
                l.syncSwitchBody(
                  _providerName(preview.from),
                  preview.fromDevices,
                  _providerName(preview.to),
                  preview.toDevices,
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(l.cancel),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(l.syncSwitchConfirm),
                ),
              ],
            ),
          ),
        ),
      );
      if (agreed != true) return;
      debugPrint('sync switch: confirmed, switching to ${to.id}');
      await c.selectProvider(to);
      if (mounted) {
        unawaited(_checkOther());
        messenger.showSnackBar(
          appToast(content: Text(l.syncSwitched(_providerName(to)))),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  static String _providerName(SyncProvider p) => switch (p) {
    SyncProvider.icloud => 'iCloud',
    SyncProvider.gdrive => 'Google Drive',
  };

  /// The provider's own mark: Google's «G» for Drive, the Apple logo for
  /// iCloud.
  static Widget _providerLogo(BuildContext context, SyncProvider p) {
    if (p == SyncProvider.gdrive) {
      return SvgPicture.asset(
        'assets/brand/google_g.svg',
        width: 20,
        height: 20,
      );
    }
    final color = IconTheme.of(context).color ?? context.look.sub;
    return SvgPicture.asset(
      'assets/brand/apple_logo.svg',
      width: 17,
      height: 17,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
  }

  Future<void> _deleteCloud() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => LookTheme(
        child: Builder(
          builder: (context) => AlertDialog(
            title: Text(l.syncDeleteConfirmTitle),
            content: Text(l.syncDeleteConfirmBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(l.delete),
              ),
            ],
          ),
        ),
      ),
    );
    if (ok != true) return;
    setState(() => _busy = true);
    try {
      await ref.read(cloudSyncProvider.notifier).disableAndDeleteCloud();
      messenger.showSnackBar(appToast(content: Text(l.syncDeleted)));
    } on Object {
      messenger.showSnackBar(appToast(content: Text(l.syncDeleteFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(cloudSyncProvider);
    final muted = TextStyle(color: context.look.sub);
    final notInBuild =
        s.kind == null ||
        s.unavailable == CloudUnavailable.notInThisBuild ||
        s.unavailable == CloudUnavailable.unsupported ||
        s.unavailable == CloudUnavailable.noGoogleServices;
    final unavailableText = switch (s.unavailable) {
      null => null,
      CloudUnavailable.notInThisBuild => l.syncNotInBuild,
      CloudUnavailable.unsupported => l.syncUnsupported,
      CloudUnavailable.noGoogleServices => l.syncNoGoogleServices,
      CloudUnavailable.noAccount =>
        s.kind == 'icloud' ? l.syncNoAccountICloud : l.syncNoAccountDrive,
    };
    final locale = Localizations.localeOf(context).toLanguageTag();
    final last = s.lastSync;
    // Apple devices: the cloud in use is iCloud, and Google Drive is a
    // second choice under it (or the other way round once it is chosen).
    final active =
        ref.watch(syncProviderProvider) ??
        SyncProviders.resolve(os: ref.watch(syncPlatformProvider));
    final offered = SyncProviders.forPlatform(ref.watch(syncPlatformProvider));
    SyncProvider? other;
    for (final p in offered) {
      if (p != active) other = p;
    }
    final status = switch (s.phase) {
      SyncPhase.syncing => l.syncRunning,
      SyncPhase.failed when s.unavailable == null => l.syncFailed,
      _ =>
        last == null
            ? l.syncNever
            : l.syncLast(DateFormat.yMMMd(locale).add_jm().format(last)),
    };

    return LookScaffold(
      maxWidth: ContentWidth.text,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            LookTopBar(title: l.syncTitle),
            Expanded(
              child: ListView(
                children: [
                  SwitchListTile(
                    secondary: active == null
                        ? const Icon(Icons.sync)
                        : _providerLogo(context, active),
                    title: Text(l.syncSwitch),
                    subtitle: Text(
                      s.kind == null
                          ? l.syncUnsupported
                          : s.unavailable == CloudUnavailable.noGoogleServices
                          ? l.syncNoGoogleServices
                          : notInBuild
                          ? l.syncNotInBuild
                          : s.kind == 'icloud'
                          ? l.syncViaICloud
                          : l.syncViaDrive,
                      style: muted,
                    ),
                    value: s.enabled,
                    onChanged: _busy || (notInBuild && !s.enabled)
                        ? null
                        : _toggle,
                  ),
                  if (other != null && _otherOffered)
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        16,
                        0,
                        16,
                        8,
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton.icon(
                          onPressed: _busy
                              ? null
                              : () => unawaited(_switchProvider(other!)),
                          icon: _providerLogo(context, other),
                          label: Text(
                            other == SyncProvider.gdrive
                                ? l.syncUseDrive
                                : l.syncUseICloud,
                          ),
                        ),
                      ),
                    ),
                  if (unavailableText != null && !notInBuild)
                    ListTile(
                      leading: const Icon(Icons.cloud_off_outlined),
                      title: Text(unavailableText),
                    ),
                  if (s.enabled) ...[
                    Semantics(
                      liveRegion: true,
                      child: ListTile(
                        leading: s.phase == SyncPhase.syncing
                            ? const SizedBox.square(
                                dimension: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Icon(
                                s.phase == SyncPhase.failed
                                    ? Icons.sync_problem
                                    : Icons.cloud_done_outlined,
                              ),
                        title: Text(status),
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.sync),
                      title: Text(l.syncNow),
                      enabled: !_busy && s.phase != SyncPhase.syncing,
                      onTap: () => unawaited(
                        ref.read(cloudSyncProvider.notifier).syncNow(),
                      ),
                    ),
                  ],
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: Text(l.syncWhat, style: muted),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: Text(l.syncPrivacy, style: muted),
                  ),
                  if (!notInBuild)
                    ListTile(
                      leading: Icon(
                        Icons.delete_outline,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      title: Text(
                        l.syncDeleteCloud,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                      enabled: !_busy,
                      onTap: _deleteCloud,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
