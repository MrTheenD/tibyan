import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/interface_style.dart';
import '../../l10n/app_localizations.dart';
import '../prayer/domain/prayer_calc.dart';
import '../prayer/presentation/prayer_enable.dart';
import '../prayer/prayer_providers.dart';
import '../prayer/services/prayer_alarms.dart'
    show dayPrayerName, formatPrayerTime;
import 'onboarding_frame.dart';
import '../../core/ui/meta_separator.dart';

/// First launch, the step before the recitation model: prayer times. The
/// city first («اختر المدينة», whose list has «حدّد موقعي»), then the next
/// prayer there as a check, and «فعّل مواقيت الصلاة» switches the alerts
/// on as the settings do (notifications, the default adhan, and on a
/// computer the tray question). «تخطَّ» leaves them off.
class OnboardingPrayerScreen extends ConsumerWidget {
  const OnboardingPrayerScreen({super.key, this.clock});

  /// The time source, for tests.
  final DateTime Function()? clock;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final look = context.look;
    final s = ref.watch(prayerSettingsProvider);
    final place = s.place;

    void next() => context.go(OnboardingStep.prayer.next!.location);

    Future<void> choose() async {
      final chosen = await choosePlace(context, ref);
      if (chosen == null) return;
      await ref
          .read(prayerSettingsProvider.notifier)
          .update((x) => x.copyWith(place: chosen));
    }

    Future<void> enable() async {
      await enablePrayerTimes(context, ref);
      if (context.mounted && ref.read(prayerSettingsProvider).enabled) next();
    }

    final upcoming = place == null
        ? null
        : nextPrayer(place, (clock ?? DateTime.now)(), s);

    return OnboardingFrame(
      step: OnboardingStep.prayer,
      title: l.onbPrayerTitle,
      hint: l.prayerEnableBody,
      nextLabel: place == null
          ? l.prayerChooseCity
          : s.enabled
          ? null
          : l.prayerEnableTitle,
      onNext: place == null
          ? choose
          : s.enabled
          ? next
          : enable,
      secondary: s.enabled
          ? null
          : TextButton(
              key: const ValueKey('onboarding-skip-step'),
              onPressed: next,
              child: Text(l.onbSkip),
            ),
      child: place == null
          ? Padding(
              padding: const EdgeInsets.only(top: 24),
              child: Icon(
                Icons.mosque_outlined,
                size: 96,
                color: look.goldText.withValues(alpha: .55),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  key: const ValueKey('onb-prayer-place'),
                  child: ListTile(
                    leading: Icon(
                      Icons.location_on_outlined,
                      color: look.goldText,
                    ),
                    title: Text(
                      place.label(l.localeName == 'ar'),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: look.ink,
                      ),
                    ),
                    subtitle: upcoming == null
                        ? null
                        : MetaText(
                            '${l.nextPrayerLabel}: '
                            '${dayPrayerName(l, upcoming.prayer, upcoming.at, place)} · '
                            // The time and its «ص/م» stay together.
                            '${l.nextPrayerAdhanAt(formatPrayerTime(l, upcoming.at, place).replaceAll(' ', ' '))}',
                            style: TextStyle(color: look.sub),
                          ),
                    trailing: TextButton(
                      key: const ValueKey('onb-prayer-change'),
                      onPressed: choose,
                      child: Text(l.prayerChangePlace),
                    ),
                  ),
                ),
                if (s.enabled) ...[
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle, size: 18, color: look.goldText),
                      const SizedBox(width: 6),
                      Text(l.onbPrayerOn, style: TextStyle(color: look.sub)),
                    ],
                  ),
                ],
              ],
            ),
    );
  }
}
