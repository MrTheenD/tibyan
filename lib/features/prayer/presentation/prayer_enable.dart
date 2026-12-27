import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/app_toast.dart';
import '../../../core/ui/settings_guide.dart';
import '../../../core/ui/settings_guides.dart';
import '../../../l10n/app_localizations.dart';
import '../../khatma/khatma_providers.dart' show reminderSchedulerProvider;
import '../../settings/desktop_background.dart';
import '../data/adhan_catalog.dart';
import '../data/adhan_downloads.dart';
import '../domain/prayer_settings.dart';
import '../prayer_providers.dart';
import '../services/prayer_desktop.dart';
import '../services/prayer_runtime.dart';
import 'city_picker.dart';

/// «حدّد موقعي»: one coarse fix, named after the nearest city (whose time
/// zone it takes). Null when refused or unavailable.
Future<PrayerPlace?> locateMe(WidgetRef ref) async {
  final fix = await ref.read(prayerNativeProvider).locate();
  // The city list closed while waiting for the fix: nobody asks any more.
  if (fix == null || !ref.context.mounted) return null;
  final cities = await ref.read(cityListProvider.future);
  final near = cities.nearest(fix.lat, fix.lon);
  if (near == null) return null;
  return PrayerPlace(
    name: near.name,
    arabicName: near.arabicName,
    country: near.country,
    lat: double.parse(fix.lat.toStringAsFixed(3)),
    lon: double.parse(fix.lon.toStringAsFixed(3)),
    timeZone: near.timeZone,
  );
}

/// Asks where the reader is: «حدّد موقعي» or the city list.
Future<PrayerPlace?> choosePlace(BuildContext context, WidgetRef ref) =>
    Navigator.of(context).push<PrayerPlace>(
      MaterialPageRoute(builder: (_) => const CityPickerScreen()),
    );

/// Switches prayer times on: the place first (asked when missing), the
/// notification permission, the default adhan's download, the exact-alarm
/// permission on Android, and on the desktops the tray question.
Future<void> enablePrayerTimes(BuildContext context, WidgetRef ref) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.maybeOf(context);
  // Everything this needs from [ref] is read before the first await: the
  // calling screen may rebuild or go away meanwhile (the onboarding step
  // does when the place is saved), and its ref then throws.
  final ctrl = ref.read(prayerSettingsProvider.notifier);
  final reminders = ref.read(reminderSchedulerProvider);
  final adhan = ref.read(adhanDownloadsProvider);
  final native = ref.read(prayerNativeProvider);
  final askOnClose =
      ref.read(desktopBackgroundProvider).close == CloseAction.ask;
  var s = ref.read(prayerSettingsProvider);
  if (s.place == null) {
    final place = await choosePlace(context, ref);
    if (place == null || !context.mounted) return;
    await ctrl.update((x) => x.copyWith(place: place));
    s = s.copyWith(place: place);
  }
  final granted = await reminders.requestPermission();
  if (!granted && !PrayerDesktop.supported) {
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
  await ctrl.update((x) => x.copyWith(enabled: true));
  // The default muezzin downloads now, quietly (no notification, no
  // toast); until it is in, the gentle tone.
  if (!adhan.isInstalled(s.muezzin)) {
    unawaited(
      adhan
          .ensure(
            s.muezzin,
            label: muezzinOf(s.muezzin).name(l.localeName == 'ar'),
          )
          .catchError((_) {}),
    );
  }
  if (!context.mounted) return;
  if (Platform.isAndroid) {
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
    // Android 14+: the full-screen adhan over the lock screen needs the
    // reader's leave too (Settings › full-screen notifications).
    if (!await native.canFullScreen() && context.mounted) {
      final open = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l.prayerFullScreenTitle),
          content: Text(l.prayerFullScreenBody),
          actions: [
            SettingsGuideButton(
              guide: (context) => buildSettingsGuide(
                context,
                GuideTopic.fullScreen,
                open: native.requestFullScreen,
                isFixed: native.canFullScreen,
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
      if (open == true) await native.requestFullScreen();
    }
  }
  // The desktop: keep the app in the tray so the full adhan plays (the
  // general «البقاء في الخلفية»; asked here once, unless already chosen).
  if (PrayerDesktop.supported &&
      !s.desktopAsked &&
      askOnClose &&
      context.mounted) {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.prayerDesktopAskTitle),
        content: Text(l.prayerDesktopAskBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.prayerDesktopNo),
          ),
          FilledButton(
            autofocus: true,
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.prayerDesktopYes),
          ),
        ],
      ),
    );
    await ctrl.update((x) => x.copyWith(desktopAsked: true));
    // «ليس الآن»: asked again the first time the window is closed.
    if (yes == true) {
      await ref
          .read(desktopBackgroundProvider.notifier)
          .choose(CloseAction.background);
    }
  }
}
