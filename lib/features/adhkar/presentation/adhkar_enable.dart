import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/ui/app_toast.dart';
import '../../../core/ui/settings_guide.dart';
import '../../../core/ui/settings_guides.dart';
import '../../../l10n/app_localizations.dart';
import '../../khatma/khatma_providers.dart' show reminderSchedulerProvider;
import '../../prayer/data/adhan_catalog.dart';
import '../../prayer/data/adhan_downloads.dart' show adhanDownloadsProvider;
import '../../prayer/prayer_providers.dart';
import '../../prayer/services/prayer_runtime.dart' show prayerNativeProvider;
import '../adhkar_providers.dart';
import '../domain/adhkar_health.dart';

/// Switches the adhkar reminders on, the same way the settings do: the
/// notification permission (with «كيف؟» when refused), the morning and
/// evening reminders, and the salawat reminder with the chosen reciter's
/// clip downloaded (quietly) and, on Android, the exact-alarm permission
/// it needs. Returns whether the permission was granted.
Future<bool> enableAdhkar(
  BuildContext context,
  WidgetRef ref, {
  bool salawat = true,
}) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.maybeOf(context);
  // Read what is needed before the first await: the onboarding step may
  // go away while the system dialog is up.
  final ctrl = ref.read(adhkarSettingsProvider.notifier);
  final reminders = ref.read(reminderSchedulerProvider);
  final adhan = ref.read(adhanDownloadsProvider);
  final native = ref.read(prayerNativeProvider);
  final prayer = ref.read(prayerSettingsProvider);
  final reciter = prayer.salawatReciter;
  final name = salawatReciterName(l, reciter, l.localeName == 'ar');
  final withSalawat = salawat && salawatSupported;
  final granted = await reminders.requestPermission();
  if (!granted && context.mounted) {
    messenger?.showSnackBar(
      appToast(
        content: Text(l.prayerNotifDenied),
        action: SnackBarAction(
          label: l.guideHow,
          onPressed: () async {
            if (!context.mounted) return;
            final g = await buildSettingsGuide(
              context,
              GuideTopic.notifications,
              open: native.openNotificationSettings,
              isFixed: reminders.requestPermission,
            );
            if (context.mounted) await showSettingsGuide(context, g);
          },
        ),
      ),
    );
  }
  await ctrl.update(
    (x) => x.copyWith(
      morningOn: true,
      eveningOn: true,
      salawatOn: withSalawat ? true : x.salawatOn,
    ),
  );
  // The reciter's clip downloads now, quietly; until it is in, the salawat
  // reminder has no sound to schedule.
  if (withSalawat && !adhan.isInstalled(reciter)) {
    unawaited(adhan.ensure(reciter, label: name).catchError((_) {}));
  }
  // Android: the salawat reminder is an exact alarm; without the permission
  // the system may delay it.
  if (withSalawat && Platform.isAndroid && context.mounted) {
    if (!await native.canScheduleExact() && context.mounted) {
      final open = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l.prayerExactTitle),
          content: Text(l.prayerExactBody),
          actions: [
            SettingsGuideButton(
              guide: (context) => buildSettingsGuide(
                context,
                GuideTopic.exactAlarms,
                open: native.requestExact,
                isFixed: native.canScheduleExact,
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l.prayerDesktopNo),
            ),
            FilledButton(
              autofocus: true,
              onPressed: () => Navigator.pop(context, true),
              child: Text(l.prayerExactOpen),
            ),
          ],
        ),
      );
      if (open == true) await native.requestExact();
    }
  }
  return granted;
}

/// «صحة تذكيرات الأذكار» at the top of «إعدادات الأذكار»: the same
/// problem as the notification (and the battery warning), with its one
/// button and «كيف؟». Hidden when all is fine; read again on resume.
class AdhkarHealthRow extends ConsumerWidget {
  const AdhkarHealthRow({super.key, this.enabled = true});

  /// False hides the row (the platforms without the salawat reminder, the
  /// web and the desktops).
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!enabled) return const SizedBox.shrink();
    final p = ref.watch(adhkarHealthProvider).value?.first;
    if (p == null) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    final text = adhkarProblemText(l, p);
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Material(
        key: const ValueKey('adhkar-health'),
        color: t.goldText.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 12, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: t.goldText),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      text.title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(text.body),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  FilledButton(
                    key: const ValueKey('adhkar-health-fix'),
                    onPressed: () => fixAdhkarProblem(
                      ref.read(prayerNativeProvider),
                      p,
                      download: () => downloadSelectedSalawat(ref, l),
                    ),
                    child: Text(text.action),
                  ),
                  if (adhkarGuideTopic(p) case final topic?)
                    SettingsGuideButton(
                      guide: (context) => buildSettingsGuide(
                        context,
                        topic,
                        open: () => fixAdhkarProblem(
                          ref.read(prayerNativeProvider),
                          p,
                          download: () => downloadSelectedSalawat(ref, l),
                        ),
                        isFixed: () => adhkarProblemFixed(ref, p),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// «حمِّل»: the chosen reciter's salawat clip, downloaded now (with the
/// download notification), then the check runs again.
Future<void> downloadSelectedSalawat(WidgetRef ref, AppLocalizations l) async {
  final app = ref.container;
  final adhan = app.read(adhanDownloadsProvider);
  final reciter = app.read(prayerSettingsProvider).salawatReciter;
  if (!adhan.isInstalled(reciter)) {
    await adhan.download(
      reciter,
      label: salawatReciterName(l, reciter, l.localeName == 'ar'),
    );
  }
  app.invalidate(adhkarHealthProvider);
}

/// «كيف؟»'s topic for [p], or null where there is no system guide.
GuideTopic? adhkarGuideTopic(AdhkarProblem p) => switch (p) {
  AdhkarProblem.notifications => GuideTopic.notifications,
  AdhkarProblem.channel => GuideTopic.adhkarChannel,
  AdhkarProblem.exact => GuideTopic.exactAlarms,
  AdhkarProblem.battery => GuideTopic.battery,
  AdhkarProblem.audio => null,
};

/// «تذكير الأذكار»'s words: the exact problem, its words and its one
/// button.
({String title, String body, String action}) adhkarProblemText(
  AppLocalizations l,
  AdhkarProblem p,
) => switch (p) {
  AdhkarProblem.notifications => (
    title: l.sgAdhkarNotifTitle,
    body: l.sgAdhkarNotifBody,
    action: l.sgAdhkarNotifAction,
  ),
  AdhkarProblem.channel => (
    title: l.sgAdhkarChannelTitle,
    body: l.sgAdhkarChannelBody,
    action: l.sgAdhkarChannelAction,
  ),
  AdhkarProblem.exact => (
    title: l.sgAdhkarExactTitle,
    body: l.sgAdhkarExactBody,
    action: l.sgAdhkarExactAction,
  ),
  AdhkarProblem.audio => (
    title: l.sgAdhkarAudioTitle,
    body: l.sgAdhkarAudioBody,
    action: l.sgAdhkarAudioAction,
  ),
  AdhkarProblem.battery => (
    title: l.sgAdhkarBatteryTitle,
    body: l.sgAdhkarBatteryBody,
    action: l.sgAdhkarBatteryAction,
  ),
};
