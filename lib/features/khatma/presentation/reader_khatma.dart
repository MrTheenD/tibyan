import 'dart:async';

import '../../../core/ui/app_toast.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/settings/settings_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../mushaf/presentation/widgets/illuminated_frame.dart'
    show NumberFormatter;
import '../domain/day.dart';
import '../domain/khatmah.dart' show CountingMode, EntryPoint;
import '../domain/khatmah_engine.dart' show PendingCredit;
import '../khatma_providers.dart';

/// Today's portion of [s] in the pages of the edition being read: how many
/// of its pages are read (plan 5: «ورد اليوم · 18 / 20»). Null on a rest
/// day, while paused, or once the khatma is complete.
({int read, int total})? wirdPagesOf(KhatmaStatus s) {
  final w = s.wird;
  if (w == null || s.complete || !s.khatmah.isActive) return null;
  final pages = {
    for (final r in w.ranges.ranges) ...s.pages.pagesOf(r.from, r.to),
  };
  if (pages.isEmpty) return null;
  return (read: pages.intersection(s.read).length, total: pages.length);
}

/// The last page of today's portion in the edition being read.
int? lastWirdPageOf(KhatmaStatus s) {
  final w = s.wird;
  if (w == null || s.complete || !s.khatmah.isActive) return null;
  final pages = {
    for (final r in w.ranges.ranges) ...s.pages.pagesOf(r.from, r.to),
  };
  return pages.isEmpty ? null : pages.reduce((a, b) => a > b ? a : b);
}

/// The primary khatma's portion for the reader's indicator, when the
/// indicator is on (settings: «إظهار مؤشر الورد»).
final readerWirdProvider =
    Provider<({KhatmaStatus status, int read, int total})?>((ref) {
      if (!ref.watch(settingsProvider.select((s) => s.showWirdIndicator))) {
        return null;
      }
      final s = ref.watch(readerKhatmaStatusProvider).value;
      if (s == null) return null;
      final pages = wirdPagesOf(s);
      if (pages == null) return null;
      return (status: s, read: pages.read, total: pages.total);
    });

/// «متابعة ختمتي»: the first unread verse of [uuid], in its own mushaf;
/// it becomes the primary khatma.
Future<void> continueKhatmah(
  BuildContext context,
  WidgetRef ref,
  String uuid,
) async {
  final route = await ref
      .read(khatmaServiceProvider)
      .routeFor(
        Uri(scheme: 'tibyan', host: 'khatmah', path: '/$uuid/continue'),
        entry: EntryPoint.khatmahContinue,
      );
  if (context.mounted) context.go(route);
}

/// The reader's «ورد اليوم · 18 / 20»: a tap continues the khatma from its
/// first unread verse. Nothing when there is no portion today.
class WirdIndicator extends ConsumerWidget {
  const WirdIndicator({super.key, this.dense = false});

  /// Focus mode's thin bar: text only, in the bar's own style.
  final bool dense;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wird = ref.watch(readerWirdProvider);
    if (wird == null) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    final digits = NumberFormatter(Localizations.localeOf(context));
    final done = wird.read >= wird.total;
    final label = l.wirdIndicator(digits(wird.read), digits(wird.total));
    final text = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: dense
          ? null
          : TextStyle(
              color: t.ink,
              fontWeight: FontWeight.w600,
              fontSize: context.tokens.elderly ? 17 : 14,
            ),
    );
    void open() =>
        unawaited(continueKhatmah(context, ref, wird.status.khatmah.uuid));
    return Semantics(
      button: true,
      label: '$label. ${l.khatmaContinueMine}',
      excludeSemantics: true,
      onTap: open,
      child: dense
          ? InkWell(
              onTap: open,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: text,
              ),
            )
          : Material(
              color: t.paper,
              shape: StadiumBorder(side: BorderSide(color: t.border)),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: open,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: context.tokens.elderly ? 56 : 40,
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 16, 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          done
                              ? Icons.check_circle_outline
                              : Icons.auto_stories_outlined,
                          size: 18,
                          color: done ? t.control : t.goldText,
                        ),
                        const SizedBox(width: 8),
                        Flexible(child: text),
                        const SizedBox(width: 10),
                        Text(
                          done ? l.wirdCompletedToday : l.khatmaContinueMine,
                          style: TextStyle(
                            color: t.control,
                            fontWeight: FontWeight.w600,
                            fontSize: context.tokens.elderly ? 17 : 13,
                          ),
                        ),
                        // Only a khatma counted by confirmation asks for it:
                        // the others count the reading on their own.
                        if (!done &&
                            wird.status.khatmah.counting ==
                                CountingMode.wirdConfirm) ...[
                          const SizedBox(width: 10),
                          InkWell(
                            onTap: () async {
                              await ref
                                  .read(khatmaServiceProvider)
                                  .markTodayRead(
                                    uuid: wird.status.khatmah.uuid,
                                  );
                              if (context.mounted) {
                                showWirdCompleted(context, seconds: 3);
                              }
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: t.goldText.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: t.goldText.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.check,
                                    size: 14,
                                    color: t.goldText,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    l.wirdConfirmDone,
                                    style: TextStyle(
                                      color: t.goldText,
                                      fontWeight: FontWeight.w700,
                                      fontSize: context.tokens.elderly
                                          ? 14
                                          : 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

/// The pending decision the reader's «ask» line shows: the latest reading
/// of a session that has ended ([current] is the one still going), for a
/// khatma in `ask` mode.
PendingCredit? latestEndedPending(
  Iterable<PendingCredit> pending,
  String? current, {
  Set<(String, String)> dismissed = const {},
}) {
  PendingCredit? latest;
  for (final p in pending) {
    if (p.sessionUuid == current) continue;
    if (dismissed.contains((p.sessionUuid, p.khatmaUuid))) continue;
    if (latest == null || p.at.isAfter(latest.at)) latest = p;
  }
  return latest;
}

/// «ask» (plan 4.3): a calm line at the foot of the reader once a session
/// has ended with reading that a khatma in `ask` mode could take. It goes
/// by itself after [timeout]; unanswered, nothing is counted and the
/// reading stays in the khatma's details.
class AskCreditLine extends ConsumerStatefulWidget {
  const AskCreditLine({
    super.key,
    required this.currentSession,
    required this.allowed,
    this.timeout = const Duration(seconds: 15),
  });

  /// The reader's session still going: its reading is asked about once it
  /// ends.
  final String? Function() currentSession;

  /// False while something else holds the foot of the screen (the menus,
  /// the player, the sajdah card, a hifz test).
  final bool allowed;
  final Duration timeout;

  @override
  ConsumerState<AskCreditLine> createState() => _AskCreditLineState();
}

class _AskCreditLineState extends ConsumerState<AskCreditLine> {
  final _dismissed = <(String, String)>{};
  (String, String)? _shown;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// The ended sessions [p]'s khatma still waits on: one answer covers
  /// them all, so the line never comes back with the same words.
  List<PendingCredit> _sameKhatma(PendingCredit p) => [
    for (final q
        in ref.read(pendingCreditsProvider).value ?? const <PendingCredit>[])
      if (q.khatmaUuid == p.khatmaUuid &&
          q.sessionUuid != widget.currentSession() &&
          !_dismissed.contains((q.sessionUuid, q.khatmaUuid)))
        q,
    if (!_dismissed.contains((p.sessionUuid, p.khatmaUuid))) p,
  ];

  List<PendingCredit> _dismiss(PendingCredit p) {
    _timer?.cancel();
    final all = {
      for (final q in _sameKhatma(p)) (q.sessionUuid, q.khatmaUuid): q,
    }.values.toList();
    setState(() {
      for (final q in all) {
        _dismissed.add((q.sessionUuid, q.khatmaUuid));
      }
    });
    return all;
  }

  @override
  Widget build(BuildContext context) {
    final pending = ref.watch(pendingCreditsProvider).value ?? const [];
    final p = widget.allowed
        ? latestEndedPending(
            pending,
            widget.currentSession(),
            dismissed: _dismissed,
          )
        : null;
    final plans = ref.watch(khatmaStatusesProvider).value ?? const [];
    final title = p == null
        ? null
        : plans
              .where((s) => s.khatmah.uuid == p.khatmaUuid)
              .firstOrNull
              ?.row
              .title;
    if (p == null || title == null) return const SizedBox.shrink();
    final key = (p.sessionUuid, p.khatmaUuid);
    if (_shown != key) {
      _shown = key;
      _timer?.cancel();
      _timer = Timer(widget.timeout, () {
        if (mounted) _dismiss(p);
      });
    }
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    final service = ref.read(khatmaServiceProvider);
    final question = Text(
      l.askCreditLine(title),
      style: TextStyle(color: t.ink, height: 1.4),
    );
    final answers = [
      TextButton(
        onPressed: () {
          final all = _dismiss(p);
          unawaited(() async {
            for (final q in all) {
              await service.declinePending(q);
            }
          }());
        },
        child: Text(l.askCreditNo),
      ),
      FilledButton(
        onPressed: () {
          final all = _dismiss(p);
          unawaited(() async {
            for (final q in all) {
              await service.acceptPending(q);
            }
          }());
        },
        child: Text(l.askCreditCount),
      ),
    ];
    // Larger text: the answers go under the question.
    final large = MediaQuery.textScalerOf(context).scale(100) > 130;
    return SafeArea(
      top: false,
      child: Material(
        color: t.paper,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: t.border),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
          child: large
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    question,
                    OverflowBar(
                      alignment: MainAxisAlignment.end,
                      children: answers,
                    ),
                  ],
                )
              : Row(
                  children: [
                    Expanded(child: question),
                    ...answers,
                  ],
                ),
        ),
      ),
    );
  }
}

/// A focused card that appears at the bottom of the reader when the reader
/// lands on the final page of today's wird and the portion is not yet complete.
class WirdCompletionBanner extends ConsumerStatefulWidget {
  const WirdCompletionBanner({
    super.key,
    required this.shownPages,
    required this.allowed,
  });

  final List<int> shownPages;
  final bool allowed;

  @override
  ConsumerState<WirdCompletionBanner> createState() =>
      _WirdCompletionBannerState();
}

class _WirdCompletionBannerState extends ConsumerState<WirdCompletionBanner> {
  /// The khatmas the banner was put away for that day («لاحقاً» or the
  /// confirmation), kept across launches: it does not come back for any of
  /// them that day, whichever is read next. `uuid_day`, joined by `|`.
  static const dismissedKey = 'khatma.wirdBannerDismissed';

  List<String> get _dismissed =>
      (ref.read(sharedPreferencesProvider).getString(dismissedKey) ?? '').split(
        '|',
      );

  void _dismiss(String key, Day day) {
    final keys = {
      for (final k in _dismissed)
        if (k.endsWith('_${day.key}')) k,
      key,
    };
    setState(() {});
    unawaited(
      ref
          .read(sharedPreferencesProvider)
          .setString(dismissedKey, keys.join('|')),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.allowed) return const SizedBox.shrink();
    final wird = ref.watch(readerWirdProvider);
    if (wird == null) return const SizedBox.shrink();
    final status = wird.status;
    final w = status.wird;
    if (w == null || w.done) return const SizedBox.shrink();

    final lastPage = lastWirdPageOf(status);
    if (lastPage == null || !widget.shownPages.contains(lastPage)) {
      return const SizedBox.shrink();
    }

    final key = '${status.khatmah.uuid}_${w.day.key}';
    if (_dismissed.contains(key)) return const SizedBox.shrink();

    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;

    return SafeArea(
      top: false,
      child: Material(
        color: t.paper,
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: t.goldText.withValues(alpha: 0.5)),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
          child: Row(
            children: [
              Icon(Icons.stars_outlined, color: t.goldText, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.wirdEndOfPortion,
                      style: TextStyle(
                        color: t.ink,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      l.wirdEndOfPortionQuestion,
                      style: TextStyle(color: t.control, fontSize: 11),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => _dismiss(key, w.day),
                child: Text(l.wirdLater),
              ),
              FilledButton.icon(
                onPressed: () async {
                  _dismiss(key, w.day);
                  await ref
                      .read(khatmaServiceProvider)
                      .markTodayRead(uuid: status.khatmah.uuid);
                  if (context.mounted) showWirdCompleted(context, seconds: 4);
                },
                icon: const Icon(Icons.check, size: 16),
                label: Text(l.wirdConfirmDone),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// «مبارك! سُجِّل إتمام ورد اليوم», with a leaf drawn as an icon.
void showWirdCompleted(BuildContext context, {int seconds = 3}) {
  final l = AppLocalizations.of(context);
  ScaffoldMessenger.of(context).showSnackBar(
    appToast(
      content: Row(
        children: [
          Icon(
            Icons.eco_outlined,
            size: 20,
            color: Theme.of(context).colorScheme.onInverseSurface,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(l.wirdCompletedCelebration)),
        ],
      ),
      duration: Duration(seconds: seconds),
    ),
  );
}
