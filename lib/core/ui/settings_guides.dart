import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import 'settings_guide.dart';

/// What a «كيف؟» guide walks through. New cases are data: a topic here and
/// its steps in [guideSteps].
enum GuideTopic {
  notifications,
  adhanChannel,
  adhkarChannel,
  exactAlarms,
  fullScreen,
  battery,
  location,
  microphone,
  camera,
}

/// Phone makers whose settings name the battery page differently.
enum GuideOem { aosp, samsung, xiaomi, huawei }

enum GuidePlatform { android, ios, macos, windows, linux }

GuideOem oemOf(String manufacturer) {
  final m = manufacturer.toLowerCase();
  if (m.contains('samsung')) return GuideOem.samsung;
  if (m.contains('xiaomi') || m.contains('redmi') || m.contains('poco')) {
    return GuideOem.xiaomi;
  }
  if (m.contains('huawei') || m.contains('honor')) return GuideOem.huawei;
  return GuideOem.aosp;
}

const _channel = MethodChannel('app.tibyan/settings');

GuidePlatform get currentGuidePlatform {
  if (kIsWeb) return GuidePlatform.android;
  if (Platform.isIOS) return GuidePlatform.ios;
  if (Platform.isMacOS) return GuidePlatform.macos;
  if (Platform.isWindows) return GuidePlatform.windows;
  if (Platform.isLinux) return GuidePlatform.linux;
  return GuidePlatform.android;
}

/// This phone's maker (Android); AOSP wording elsewhere or when unknown.
Future<GuideOem> deviceOem() async {
  if (currentGuidePlatform != GuidePlatform.android) return GuideOem.aosp;
  try {
    return oemOf(await _channel.invokeMethod<String>('manufacturer') ?? '');
  } on Exception {
    return GuideOem.aosp;
  }
}

/// Opens the app's own page in the system settings; false where the
/// platform cannot.
Future<bool> openAppSystemSettings() async {
  try {
    return await _channel.invokeMethod<bool>('openAppSettings') ?? false;
  } on Exception {
    return false;
  }
}

/// A guide for [topic] on this device.
Future<SettingsGuide> buildSettingsGuide(
  BuildContext context,
  GuideTopic topic, {
  required Future<void> Function() open,
  Future<bool> Function()? isFixed,
}) async {
  final l = AppLocalizations.of(context);
  final oem = await deviceOem();
  return SettingsGuide(
    steps: guideSteps(l, topic, platform: currentGuidePlatform, oem: oem),
    open: open,
    isFixed: isFixed,
  );
}

/// The steps of [topic] on [platform] (and the Android [oem]).
List<GuideStep> guideSteps(
  AppLocalizations l,
  GuideTopic topic, {
  GuidePlatform platform = GuidePlatform.android,
  GuideOem oem = GuideOem.aosp,
}) {
  const toggle = GuideControl.toggle;
  const radio = GuideControl.radio;
  GuideRow on(String s) => GuideRow(s, control: toggle, on: true);
  GuideRow pick(String s, {bool on = false}) =>
      GuideRow(s, control: radio, on: on);
  final app = l.appTitle;

  String permissionName(GuideTopic t) => switch (t) {
    GuideTopic.location => l.gmLocation,
    GuideTopic.microphone => l.gmMicrophone,
    _ => l.gmCamera,
  };
  final permissions = [l.gmLocation, l.gmMicrophone, l.gmCamera];

  switch (platform) {
    case GuidePlatform.ios:
      return switch (topic) {
        GuideTopic.location => [
          GuideStep(
            screen: app,
            rows: [GuideRow(l.gmLocation), GuideRow(l.gmNotifications)],
            highlight: 0,
            text: l.guideTap(l.gmLocation),
          ),
          GuideStep(
            screen: l.gmLocation,
            rows: [pick(l.gmNever), pick(l.gmWhileUsing, on: true)],
            highlight: 1,
            text: l.guideChoose(l.gmWhileUsing),
          ),
        ],
        GuideTopic.microphone || GuideTopic.camera => [
          GuideStep(
            screen: app,
            rows: [
              on(l.gmMicrophone),
              on(l.gmCamera),
              GuideRow(l.gmNotifications),
            ],
            highlight: topic == GuideTopic.microphone ? 0 : 1,
            text: l.guideTurnOn(permissionName(topic)),
          ),
        ],
        _ => [
          GuideStep(
            screen: app,
            rows: [GuideRow(l.gmLocation), GuideRow(l.gmNotifications)],
            highlight: 1,
            text: l.guideTap(l.gmNotifications),
          ),
          GuideStep(
            screen: l.gmNotifications,
            rows: [on(l.gmAllowNotifications)],
            highlight: 0,
            text: l.guideTurnOn(l.gmAllowNotifications),
          ),
        ],
      };
    case GuidePlatform.macos:
    case GuidePlatform.windows:
    case GuidePlatform.linux:
      final first = platform == GuidePlatform.windows
          ? l.gmSystem
          : l.gmSettings;
      return switch (topic) {
        GuideTopic.location || GuideTopic.microphone || GuideTopic.camera => [
          GuideStep(
            screen: l.gmPrivacy,
            rows: [for (final p in permissions) GuideRow(p)],
            highlight: permissions.indexOf(permissionName(topic)),
            text: l.guideTap(permissionName(topic)),
          ),
          GuideStep(
            screen: permissionName(topic),
            rows: [on(app)],
            highlight: 0,
            text: l.guideTurnOn(app),
          ),
        ],
        _ => [
          GuideStep(
            screen: first,
            rows: [GuideRow(l.gmNotifications), GuideRow(l.gmPrivacy)],
            highlight: 0,
            text: l.guideTap(l.gmNotifications),
          ),
          GuideStep(
            screen: l.gmNotifications,
            rows: [on(app)],
            highlight: 0,
            text: l.guideTurnOn(app),
          ),
        ],
      };
    case GuidePlatform.android:
      break;
  }

  // Android: the app's details page, as the phone maker names its rows.
  final batteryRow = switch (oem) {
    GuideOem.samsung => l.gmBattery,
    GuideOem.xiaomi => l.gmBatterySaver,
    GuideOem.huawei => l.gmAppLaunch,
    GuideOem.aosp => l.gmBatteryUsage,
  };
  GuideStep details(int highlight) {
    final rows = [l.gmNotifications, l.gmPermissions, l.gmStorage, batteryRow];
    return GuideStep(
      screen: l.gmAppInfo,
      rows: [for (final r in rows) GuideRow(r)],
      highlight: highlight,
      text: '${l.guideOpens} ${l.guideTap(rows[highlight])}',
    );
  }

  return switch (topic) {
    GuideTopic.notifications => [
      GuideStep(
        screen: l.gmNotifications,
        rows: [on(l.gmAllowNotifications), GuideRow(l.gmAdhanChannel)],
        highlight: 0,
        text: l.guideTurnOn(l.gmAllowNotifications),
      ),
    ],
    GuideTopic.adhanChannel => [
      GuideStep(
        screen: l.gmAdhanChannel,
        rows: [on(l.gmAllowNotifications)],
        highlight: 0,
        text: l.guideTurnOn(l.gmAllowNotifications),
      ),
    ],
    GuideTopic.adhkarChannel => [
      GuideStep(
        screen: l.gmAdhkarChannel,
        rows: [on(l.gmAllowNotifications)],
        highlight: 0,
        text: l.guideTurnOn(l.gmAllowNotifications),
      ),
    ],
    GuideTopic.exactAlarms => [
      GuideStep(
        screen: l.gmAlarms,
        rows: [on(l.gmAllowAlarms)],
        highlight: 0,
        text: l.guideTurnOn(l.gmAllowAlarms),
      ),
    ],
    GuideTopic.fullScreen => [
      GuideStep(
        screen: l.gmFullScreen,
        rows: [on(l.gmAllowFullScreen)],
        highlight: 0,
        text: l.guideTurnOn(l.gmAllowFullScreen),
      ),
    ],
    GuideTopic.battery => switch (oem) {
      GuideOem.aosp => [
        details(3),
        GuideStep(
          screen: l.gmBatteryUsage,
          rows: [GuideRow(l.gmBackgroundUsage)],
          highlight: 0,
          text: l.guideTap(l.gmBackgroundUsage),
        ),
        GuideStep(
          screen: l.gmBackgroundUsage,
          rows: [
            pick(l.gmUnrestricted, on: true),
            pick(l.gmOptimized),
            pick(l.gmRestricted),
          ],
          highlight: 0,
          text: l.guideChoose(l.gmUnrestricted),
        ),
      ],
      GuideOem.samsung => [
        details(3),
        GuideStep(
          screen: l.gmBattery,
          rows: [
            pick(l.gmUnrestricted, on: true),
            pick(l.gmOptimized),
            pick(l.gmRestricted),
          ],
          highlight: 0,
          text: l.guideChoose(l.gmUnrestricted),
        ),
      ],
      GuideOem.xiaomi => [
        details(3),
        GuideStep(
          screen: l.gmBatterySaver,
          rows: [pick(l.gmNoRestrictions, on: true), pick(l.gmRestricted)],
          highlight: 0,
          text: l.guideChoose(l.gmNoRestrictions),
        ),
      ],
      GuideOem.huawei => [
        details(3),
        GuideStep(
          screen: l.gmAppLaunch,
          rows: [pick(l.gmManageAuto), pick(l.gmManageManually, on: true)],
          highlight: 1,
          text: l.guideChoose(l.gmManageManually),
        ),
      ],
    },
    GuideTopic.location || GuideTopic.microphone || GuideTopic.camera => [
      details(1),
      GuideStep(
        screen: l.gmPermissions,
        rows: [for (final p in permissions) GuideRow(p)],
        highlight: permissions.indexOf(permissionName(topic)),
        text: l.guideTap(permissionName(topic)),
      ),
      GuideStep(
        screen: permissionName(topic),
        rows: [pick(l.gmAllowWhileUsing, on: true), pick(l.gmDontAllow)],
        highlight: 0,
        text: l.guideChoose(l.gmAllowWhileUsing),
      ),
    ],
  };
}

/// The location guide (prayer times, Qibla), opening the app's page.
Future<void> showLocationGuide(BuildContext context) async {
  if (!context.mounted) return;
  final g = await buildSettingsGuide(
    context,
    GuideTopic.location,
    open: openAppSystemSettings,
  );
  if (context.mounted) await showSettingsGuide(context, g);
}
