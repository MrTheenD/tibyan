import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../prayer/data/adhan_downloads.dart';
import '../../prayer/prayer_providers.dart' show prayerSettingsProvider;
import '../../prayer/services/prayer_native.dart';
import '../../prayer/services/prayer_runtime.dart' show prayerNativeProvider;
import '../adhkar_providers.dart';

/// Whether the salawat reminder can sound here: Android (the adhan service)
/// and the Apple platforms (the notification's own sound).
bool get salawatSupported =>
    !kIsWeb && (Platform.isAndroid || Platform.isIOS || Platform.isMacOS);

/// What can stop the adhkar reminders (Android), each true when fine.
class AdhkarHealth {
  const AdhkarHealth({
    this.notifications = true,
    this.channel = true,
    this.exact = true,
    this.battery = true,
    this.audio = true,
  });

  final bool notifications;

  /// «تذكير الأذكار» (app.tibyan.adhkar) is on, and not lowered.
  final bool channel;

  /// Exact alarms: the salawat reminder is one.
  final bool exact;

  /// A soft warning only: never raises the row by itself.
  final bool battery;

  /// The chosen reciter's salawat recording is on the device.
  final bool audio;

  /// The first problem that stops the reminders, in the order they are
  /// fixed.
  AdhkarProblem? get blocking => !notifications
      ? AdhkarProblem.notifications
      : !channel
      ? AdhkarProblem.channel
      : !exact
      ? AdhkarProblem.exact
      : !audio
      ? AdhkarProblem.audio
      : null;

  /// [blocking], or the battery warning.
  AdhkarProblem? get first =>
      blocking ?? (battery ? null : AdhkarProblem.battery);
}

enum AdhkarProblem { notifications, channel, exact, audio, battery }

/// Null when no reminder is on, the platform has no salawat reminder to
/// check, or nothing can be checked.
final adhkarHealthProvider = FutureProvider<AdhkarHealth?>((ref) async {
  final s = ref.watch(adhkarSettingsProvider);
  if (!s.morningOn && !s.eveningOn && !s.salawatOn) return null;
  if (!salawatSupported) return null;
  final reciter = ref.watch(
    prayerSettingsProvider.select((x) => x.salawatReciter),
  );
  final adhan = ref.watch(adhanDownloadsProvider);
  // A download ending (the quiet one after first setup too) reads the
  // audio check again, so «التسجيل غير محمَّل» goes by itself.
  bool? audioNow;
  void onChange() {
    final ready = adhan.isInstalled(reciter);
    if (audioNow != null && ready != audioNow) ref.invalidateSelf();
  }

  adhan.changes.addListener(onChange);
  ref.onDispose(() => adhan.changes.removeListener(onChange));
  audioNow = adhan.isInstalled(reciter);
  final m = await ref.watch(prayerNativeProvider).adhkarHealth();
  if (m == null) return null;
  return AdhkarHealth(
    notifications: m['notifications'] ?? true,
    channel: m['channel'] ?? true,
    exact: m['exact'] ?? true,
    battery: m['battery'] ?? true,
    audio: !s.salawatOn || audioNow,
  );
});

/// Fixes [p]: its system page, or the reciter's clip downloaded.
Future<void> fixAdhkarProblem(
  PrayerNative native,
  AdhkarProblem p, {
  Future<void> Function()? download,
}) => switch (p) {
  AdhkarProblem.notifications => native.openNotificationSettings(),
  AdhkarProblem.channel => native.openAdhkarChannelSettings(),
  AdhkarProblem.exact => native.requestExact(),
  AdhkarProblem.battery => native.openBatterySettings(),
  AdhkarProblem.audio => download?.call() ?? Future<void>.value(),
};

/// Whether [p] is gone, read again from the system and the downloads.
Future<bool> adhkarProblemFixed(WidgetRef ref, AdhkarProblem p) async {
  final h = await ref.refresh(adhkarHealthProvider.future);
  if (h == null) return true;
  return switch (p) {
    AdhkarProblem.notifications => h.notifications,
    AdhkarProblem.channel => h.channel,
    AdhkarProblem.exact => h.exact,
    AdhkarProblem.audio => h.audio,
    AdhkarProblem.battery => h.battery,
  };
}
