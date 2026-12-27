import '../../core/ui/meta_separator.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/interface_style.dart';
import '../../l10n/app_localizations.dart';
import '../mushaf/presentation/widgets/illuminated_frame.dart'
    show NumberFormatter;
import '../prayer/data/hijri_online.dart';
import '../prayer/domain/countdown_occasions.dart';
import '../prayer/domain/prayer_calc.dart' show hijriOf, placeToday;
import '../prayer/presentation/hijri_calendar_screen.dart'
    show hijriCalendarLocation;
import '../prayer/prayer_providers.dart';
import '../prayer/services/occasion_reminders.dart' show hijriMonthName;
import 'occasion_icons.dart';

/// The moment every chip shows (screenshots and tests).
@visibleForTesting
DateTime? debugHijriChipNow;

/// The occasion's name in the interface language.
String countdownName(AppLocalizations l, CountdownOccasion o) => switch (o) {
  CountdownOccasion.newYear => l.occasionNewYear,
  CountdownOccasion.ashura => l.occasionAshura,
  CountdownOccasion.isra => l.occasionIsra,
  CountdownOccasion.qiblaChange => l.occasionQiblaChange,
  CountdownOccasion.ramadan => l.occasionRamadan,
  CountdownOccasion.lastTen => l.occasionLastTen,
  CountdownOccasion.eidFitr => l.occasionEidFitr,
  CountdownOccasion.shawwalSix => l.occasionShawwalSix,
  CountdownOccasion.firstTen => l.occasionFirstTen,
  CountdownOccasion.arafah => l.occasionArafah,
  CountdownOccasion.eidAdha => l.occasionEidAdha,
};

/// The home bar's small chip: today's Hijri date and the days left to the
/// next occasion, with its own mark. [compact]: one line (the bar
/// scrolled). Opens the Hijri calendar.
class HijriChip extends ConsumerWidget {
  const HijriChip({super.key, this.compact = false, this.now});

  final bool compact;

  /// The moment shown (tests and screenshots); now by default.
  final DateTime? now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final look = context.look;
    final s = ref.watch(prayerSettingsProvider);
    final offset = chipOffsetNow(s, ref.watch(hijriChipOffsetProvider));
    final at = now ?? debugHijriChipNow ?? DateTime.now();
    final place = s.place;
    final today = place == null ? at : placeToday(place, at);
    final h = hijriOf(today, offset);
    final digits = NumberFormatter(Locale(l.localeName));
    final month = hijriMonthName(l, h.hMonth);
    final date = compact
        ? '${digits(h.hDay)} $month'
        : '${digits(h.hDay)} $month ${digits.decimal('${h.hYear}')}';
    final next = nextCountdown(today, offset);
    final name = countdownName(l, next.occasion);
    // Its first day: «اليوم: …»; from the next day, the following one.
    final left = next.days == 0
        ? l.occasionTodayLabel(name)
        : l.occasionNameIn(next.days, name, digits(next.days));
    final ink = look.ink;
    final sub = look.sub;
    final icon = OccasionIcon(
      next.occasion,
      size: compact ? 14 : 16,
      color: look.accent,
    );
    final radius = BorderRadius.circular(compact ? 14 : 16);
    return Semantics(
      button: true,
      label: spokenMeta('$date · $left'),
      excludeSemantics: true,
      child: Material(
        color: look.surface.withValues(alpha: .85),
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: look.line),
        ),
        child: InkWell(
          key: const ValueKey('hijri-chip'),
          borderRadius: radius,
          // Over home, with back.
          onTap: () => context.push(hijriCalendarLocation),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 10,
              vertical: compact ? 3 : 4,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: compact
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        icon,
                        const SizedBox(width: 6),
                        MetaText(
                          '$date · $left',
                          style: TextStyle(color: ink, fontSize: 12),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          date,
                          style: TextStyle(
                            color: ink,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            icon,
                            const SizedBox(width: 5),
                            Text(
                              left,
                              style: TextStyle(
                                color: sub,
                                fontSize: 11,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
