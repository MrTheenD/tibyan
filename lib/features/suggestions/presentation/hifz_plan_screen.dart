import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/interface_style.dart';
import '../../../core/ui/look_kit.dart';
import '../../../core/ui/responsive.dart';
import '../../../l10n/app_localizations.dart';
import '../../hifz/domain/recitation_record.dart' show VerseState;
import '../../hifz/hifz_providers.dart';
import '../../mushaf/mushaf_providers.dart';
import '../../mushaf/presentation/mushaf_screen.dart' show surahName;
import '../../mushaf/presentation/widgets/illuminated_frame.dart'
    show NumberFormatter;
import '../domain/hifz_plan.dart';
import '../domain/suggestion_routes.dart';
import '../suggestion_providers.dart';

/// The plan from the reader's own records.
final hifzPlanProvider = FutureProvider<HifzPlan>((ref) async {
  final now = ref.watch(suggestionClockProvider)();
  final reader = await ref.watch(signalsReaderProvider.future);
  final recs = await reader.recitations(
    since: now.subtract(const Duration(days: 42)),
  );
  final strengths = await ref.watch(verseStrengthsProvider.future);
  var weak = 0;
  try {
    final p = await ref.watch(hifzProgressProvider.future);
    weak = p.states.values.where((s) => s == VerseState.needsReview).length;
  } catch (_) {}
  return buildHifzPlan(
    now: now,
    sessions: [
      for (final r in recs)
        if (r.accuracy != null) (at: r.endedAt, accuracy: r.accuracy!),
    ],
    memorized: strengths.keys.toSet(),
    surahAyahs: reader.verses.ayahs,
    due: await reader.due(),
    weakVerses: weak,
  );
});

/// «خطة الحفظ»: today's new verses, sized by last week's retention, and
/// the review that comes before them.
class HifzPlanScreen extends ConsumerWidget {
  const HifzPlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final plan = ref.watch(hifzPlanProvider).value;
    return LookScaffold(
      maxWidth: ContentWidth.text,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            LookTopBar(title: l.hpTitle),
            Expanded(
              child: plan == null
                  ? const Center(child: CircularProgressIndicator())
                  : HifzPlanView(plan: plan),
            ),
          ],
        ),
      ),
    );
  }
}

class HifzPlanView extends ConsumerWidget {
  const HifzPlanView({super.key, required this.plan});

  final HifzPlan plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final look = context.look;
    final digits = NumberFormatter(Localizations.localeOf(context));
    final surahs = ref.watch(surahsProvider).value;
    String surah(int id) => surahs == null || id < 1 || id > surahs.length
        ? digits(id)
        : surahName(context, surahs[id - 1]);
    String percent(double r) {
      final n = digits((r * 100).round());
      return l.localeName == 'ar' ? '$n٪' : '$n%';
    }

    final p = plan;
    final explain = switch (p.change) {
      PlanChange.lowered => l.hpLowered(digits(p.base), percent(p.retention!)),
      PlanChange.raised => l.hpRaised(digits(p.base), percent(p.retention!)),
      PlanChange.kept => l.hpKept(percent(p.retention!)),
      PlanChange.noData => l.hpNoData(digits(p.base)),
    };
    final review = p.due.isEmpty
        ? null
        : tasmeeRoute(
            p.due.first.from.surah,
            p.due.first.from.ayah,
            p.due.first.to.surah,
            p.due.first.to.ayah,
          );
    final memorize = Uri(
      path: '/mushaf',
      queryParameters: {
        's': '${p.from.surah}',
        'a': '${p.from.ayah}',
        'memorize': '1',
        'from': '${p.from.surah}:${p.from.ayah}',
        'to': '${p.to.surah}:${p.to.ayah}',
        'entry': 'home',
        'jump': '1',
      },
    ).toString();

    Widget card(List<Widget> children) => Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: look.surface,
        borderRadius: BorderRadius.circular(look.radius),
        border: Border.all(color: look.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );

    Widget row(String k, String v) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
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

    final maxBar = 64.0;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        card([
          Text(l.hpNewToday, style: TextStyle(fontSize: 13, color: look.sub)),
          const SizedBox(height: 6),
          Text(
            p.complete
                ? l.hpDone
                : l.hpNewAmount(
                    l.ayahCount(p.amount, digits(p.amount)),
                    surah(p.from.surah),
                  ),
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: look.accent,
            ),
          ),
          const SizedBox(height: 6),
          Text(explain, style: TextStyle(color: look.sub)),
          const SizedBox(height: 16),
          SizedBox(
            height: maxBar + 4,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final (i, w) in p.weeks.indexed)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Semantics(
                        label: w == null ? '—' : percent(w),
                        child: Container(
                          height: w == null ? 4 : 4 + (maxBar - 4) * w,
                          decoration: BoxDecoration(
                            color: i == p.weeks.length - 1
                                ? look.gold
                                : (w == null ? look.line : look.accent),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 16,
            children: [
              _Legend(color: look.accent, label: l.hpWeekly),
              _Legend(color: look.gold, label: l.hpThisWeek),
            ],
          ),
          const SizedBox(height: 16),
          Text(l.hpReviewNote, style: TextStyle(fontSize: 12, color: look.sub)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (review != null)
                FilledButton(
                  key: const ValueKey('hp-review'),
                  onPressed: () => context.push(review),
                  child: Text(l.hpReviewFirst),
                ),
              if (!p.complete)
                review == null
                    ? FilledButton(
                        key: const ValueKey('hp-start'),
                        onPressed: () => context.push(memorize),
                        child: Text(l.hpStart),
                      )
                    : OutlinedButton(
                        key: const ValueKey('hp-start'),
                        onPressed: () => context.push(memorize),
                        child: Text(l.hpStart),
                      ),
            ],
          ),
        ]),
        card([
          row(
            l.hpReviewToday,
            p.due.isEmpty
                ? l.hpNothingDue
                : {for (final d in p.due) surah(d.from.surah)}.join('، '),
          ),
          Divider(color: look.line, height: 1),
          row(l.hpWeakVerses, digits(p.weakVerses)),
          Divider(color: look.line, height: 1),
          row(l.hpPace, l.hpPaceValue(digits(p.pace.$1), digits(p.pace.$2))),
        ]),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(width: 10, height: 10, color: color),
      const SizedBox(width: 6),
      Flexible(
        child: Text(
          label,
          style: TextStyle(fontSize: 12, color: context.look.sub),
        ),
      ),
    ],
  );
}
