import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/settings/app_settings.dart';
import '../../../core/theme/interface_style.dart';
import '../../../core/ui/look_kit.dart';
import '../../../core/ui/responsive.dart';
import '../../../l10n/app_localizations.dart';
import '../../khatma/domain/day.dart';
import '../../khatma/domain/khatma_plan.dart' show PortionUnit;
import '../../khatma/khatma_providers.dart';
import '../../mushaf/mushaf_providers.dart';
import '../../mushaf/presentation/widgets/illuminated_frame.dart'
    show NumberFormatter;
import '../../prayer/data/hijri_online.dart';
import '../../prayer/domain/prayer_calc.dart' show computeDay, hijriOf;
import '../../prayer/domain/prayer_settings.dart' show PrayerKind;
import '../../prayer/prayer_providers.dart';
import '../data/signals_reader.dart';
import '../domain/ramadan_plan.dart';
import '../suggestion_providers.dart';
import '../../../core/ui/app_toast.dart';

/// The plan's window (two weeks before Ramadan, or during it), by the app's
/// Hijri engine; with [preview], the current window if there is one, else
/// the next Ramadan seen from two weeks before.
final ramadanAheadProvider = FutureProvider.family<RamadanWindow?, bool>((
  ref,
  preview,
) async {
  final s = ref.watch(prayerSettingsProvider);
  final offset = chipOffsetNow(s, ref.watch(hijriChipOffsetProvider));
  ({int month, int day, int year}) h(DateTime d) {
    final x = hijriOf(d, offset);
    return (month: x.hMonth, day: x.hDay, year: x.hYear);
  }

  final now = ref.watch(suggestionClockProvider)();
  final real = ramadanAhead(now, h);
  if (!preview || real != null) return real;
  // The preview: the next 1 Ramadan in a year, seen 14 days before.
  final d0 = DateTime(now.year, now.month, now.day);
  for (var d = 1; d < 400; d++) {
    final day = d0.add(Duration(days: d));
    final x = h(day);
    if (x.month == 9 && x.day == 1) {
      return ramadanAhead(day.subtract(const Duration(days: ramadanLead)), h);
    }
  }
  return null;
});

final _speedProvider = FutureProvider<double?>((ref) async {
  final reader = await ref.watch(signalsReaderProvider.future);
  final now = ref.watch(suggestionClockProvider)();
  return SignalsReader.minutesPerPage(
    await reader.sessionsSince(now.subtract(const Duration(days: 60))),
  );
});

/// «خطة رمضان»: one or two khatmas from the reader's real speed and the
/// prayer times; «اعتمد الخطة» creates the khatma(s) and reminders. The
/// last ten nights are for review.
class RamadanPlanScreen extends ConsumerStatefulWidget {
  const RamadanPlanScreen({super.key, this.preview = false});

  /// A test date: the next Ramadan seen from two weeks before.
  final bool preview;

  @override
  ConsumerState<RamadanPlanScreen> createState() => _RamadanPlanScreenState();
}

class _RamadanPlanScreenState extends ConsumerState<RamadanPlanScreen> {
  int? _khatmas;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final digits = NumberFormatter(Localizations.localeOf(context));
    final ahead = ref.watch(ramadanAheadProvider(widget.preview));
    final speed = ref.watch(_speedProvider).value;
    final edition = ref.watch(editionProvider);
    final at = ahead.value;
    RamadanPlan plan(int k) => buildRamadanPlan(
      khatmas: k,
      start: at!.start,
      daysBefore: at.days,
      hijriYear: at.year,
      minutesPerPage: speed,
      pages: edition.pageCount,
      readingDays: at.readingDays,
    );
    // Two when the day's reading stays near two hours at the reader's pace.
    final k =
        _khatmas ??
        (at == null || plan(2).pagesPerDay * plan(2).minutesPerPage <= 130
            ? 2
            : 1);
    return LookScaffold(
      maxWidth: ContentWidth.text,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            LookTopBar(title: l.rmTitle(at == null ? '' : digits(at.year))),
            Expanded(
              child: ahead.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : at == null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(l.rmNotYet, textAlign: TextAlign.center),
                      ),
                    )
                  : RamadanPlanView(
                      plan: plan(k),
                      preview: widget.preview,
                      busy: _busy,
                      onToggle: () => setState(() => _khatmas = k == 2 ? 1 : 2),
                      onAdopt: () => _adopt(plan(k)),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _adopt(RamadanPlan p) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final digits = NumberFormatter(Localizations.localeOf(context));
    setState(() => _busy = true);
    try {
      final service = ref.read(khatmaServiceProvider);
      final edition = ref.read(editionProvider);
      // The reminder after isha, from the city's prayer times.
      var minutes = 21 * 60;
      final ps = ref.read(prayerSettingsProvider);
      final place = ps.place;
      if (ps.enabled && place != null) {
        try {
          final isha = computeDay(
            place,
            p.start,
            ps,
          )[PrayerKind.isha].toLocal();
          minutes = isha.hour * 60 + isha.minute + 20;
        } catch (_) {}
      }
      final per = p.readingDays ~/ p.khatmas;
      for (var i = 0; i < p.khatmas; i++) {
        final from = p.start.add(Duration(days: i * per));
        final to = from.add(Duration(days: per - 1));
        final title = p.khatmas == 1
            ? l.rmKhatmaTitle(digits(p.hijriYear))
            : '${l.rmKhatmaTitle(digits(p.hijriYear))} (${digits(i + 1)})';
        Future<void> make(int? reminder) => service.create(
          title: title,
          edition: edition,
          unit: PortionUnit.page,
          start: Day.of(from),
          target: Day.of(to),
          reminderTime: reminder,
          // The second one waits for its days.
          primary: i == 0,
        );
        try {
          await make(minutes);
        } on Exception {
          // The most khatmas with reminders are already set: this one
          // goes without its own.
          await make(null);
        }
      }
      messenger?.showSnackBar(appToast(content: Text(l.rmAdopted)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class RamadanPlanView extends StatelessWidget {
  const RamadanPlanView({
    super.key,
    required this.plan,
    this.preview = false,
    this.busy = false,
    this.onToggle,
    this.onAdopt,
  });

  final RamadanPlan plan;
  final bool preview;
  final bool busy;
  final VoidCallback? onToggle;
  final VoidCallback? onAdopt;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final look = context.look;
    final digits = NumberFormatter(Localizations.localeOf(context));
    final p = plan;
    String pages(int n) => l.sgPages(n, digits(n));
    String minutes(num n) => l.sgMinutes(n.round(), digits(n.round()));
    Widget row(String k, String v) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(k, style: TextStyle(color: look.ink)),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              v,
              textAlign: TextAlign.end,
              style: TextStyle(fontWeight: FontWeight.w700, color: look.accent),
            ),
          ),
        ],
      ),
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: look.surface,
            borderRadius: BorderRadius.circular(look.radius),
            border: Border.all(color: look.accent),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                p.during
                    ? l.rmDaysLeft(p.readingDays, digits(p.readingDays))
                    : l.rmBefore(
                        l.sgDaysBy(p.daysBefore, digits(p.daysBefore)),
                      ),
                style: TextStyle(fontSize: 12, color: look.accent),
              ),
              const SizedBox(height: 6),
              Text(
                p.khatmas == 2 ? l.rmHeadlineTwo : l.rmHeadlineOne,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: look.ink,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l.rmBody(
                  minutes(p.minutesPerPage),
                  l.sgPagesObl(p.pagesPerDay, digits(p.pagesPerDay)),
                  pages(p.perPrayer),
                  minutes(p.minutesEach),
                ),
                style: TextStyle(color: look.sub),
              ),
              if (preview) ...[
                const SizedBox(height: 6),
                Text(
                  l.rmPreviewNote,
                  style: TextStyle(fontSize: 12, color: look.gold),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: look.surface,
            borderRadius: BorderRadius.circular(look.radius),
            border: Border.all(color: look.line),
          ),
          child: Column(
            children: [
              row(l.rmAfterFajr, pages(p.pagesAt(RamadanSlot.fajr))),
              Divider(color: look.line, height: 1),
              row(l.rmAfterDhuhrAsr, pages(p.pagesAt(RamadanSlot.dhuhrAsr))),
              Divider(color: look.line, height: 1),
              row(
                l.rmAfterMaghribIsha,
                pages(p.pagesAt(RamadanSlot.maghribIsha)),
              ),
              if (!p.during) ...[
                Divider(color: look.line, height: 1),
                row(l.rmLastTen, l.rmLastTenValue),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(l.rmTimesNote, style: TextStyle(fontSize: 12, color: look.sub)),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton(
              key: const ValueKey('rm-adopt'),
              onPressed: busy ? null : onAdopt,
              child: Text(l.rmAdopt),
            ),
            OutlinedButton(
              key: const ValueKey('rm-toggle'),
              onPressed: busy ? null : onToggle,
              child: Text(p.khatmas == 2 ? l.rmOne : l.rmTwo),
            ),
          ],
        ),
      ],
    );
  }
}
