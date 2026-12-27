import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/settings_guide.dart';
import '../../../core/ui/settings_guides.dart';
import '../../prayer/data/adhan_downloads.dart';
import '../../prayer/services/prayer_native.dart';
import '../../prayer/prayer_providers.dart' show prayerSettingsProvider;
import '../../prayer/services/prayer_runtime.dart' show prayerNativeProvider;
import '../domain/signals.dart';
import '../suggestion_providers.dart';

/// «الأذان»: the one system page that fixes [p].
/// [AdhanProblem.audio] has no system page: the recording downloads.
Future<void> fixAdhanProblem(
  PrayerNative native,
  AdhanProblem p, {
  Future<void> Function()? download,
}) {
  return switch (p) {
    AdhanProblem.notifications => native.openNotificationSettings(),
    AdhanProblem.exact => native.requestExact(),
    AdhanProblem.channel => native.openChannelSettings(),
    AdhanProblem.fullScreen => native.requestFullScreen(),
    AdhanProblem.battery => native.openBatterySettings(),
    AdhanProblem.audio => download?.call() ?? Future<void>.value(),
  };
}

/// «حمِّل»: the muezzins an alert can play, downloaded now (with the
/// download notification), then the check runs again.
Future<void> downloadSelectedAdhan(WidgetRef ref) async {
  final app = ref.container;
  final adhan = app.read(adhanDownloadsProvider);
  for (final slug in app.read(prayerSettingsProvider).adhanMuezzins) {
    if (!adhan.isInstalled(slug)) await adhan.download(slug);
  }
  app.invalidate(adhanHealthProvider);
}

GuideTopic? adhanGuideTopic(AdhanProblem p) => switch (p) {
  AdhanProblem.notifications => GuideTopic.notifications,
  AdhanProblem.exact => GuideTopic.exactAlarms,
  AdhanProblem.channel => GuideTopic.adhanChannel,
  AdhanProblem.fullScreen => GuideTopic.fullScreen,
  AdhanProblem.battery => GuideTopic.battery,
  AdhanProblem.audio => null,
};

/// Whether [p] is still there, read again from the system.
Future<bool> adhanProblemFixed(WidgetRef ref, AdhanProblem p) async {
  final h = await ref.refresh(adhanHealthProvider.future);
  if (h == null) return true;
  return switch (p) {
    AdhanProblem.notifications => h.notifications,
    AdhanProblem.exact => h.exact,
    AdhanProblem.channel => h.channel,
    AdhanProblem.fullScreen => h.fullScreen,
    AdhanProblem.battery => h.battery,
    AdhanProblem.audio => h.audio,
  };
}

/// «كيف؟» for an adhan problem: the guide, its «افتح الإعداد» the same
/// link as the card's button.
class AdhanGuideButton extends ConsumerWidget {
  const AdhanGuideButton({super.key, required this.problem});

  final AdhanProblem problem;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final topic = adhanGuideTopic(problem);
    if (topic == null) return const SizedBox.shrink();
    return SettingsGuideButton(
      guide: (context) => buildSettingsGuide(
        context,
        topic,
        open: () => fixAdhanProblem(
          ref.read(prayerNativeProvider),
          problem,
          download: () => downloadSelectedAdhan(ref),
        ),
        isFixed: () => adhanProblemFixed(ref, problem),
      ),
    );
  }
}
