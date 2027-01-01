import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/settings/settings_controller.dart';
import 'prayer_tracker_screen.dart' show prayerTrackerLocation;
import '../../../core/theme/interface_style.dart' show UiLookX;

import 'package:go_router/go_router.dart';

import '../../../core/ui/swipe_pager.dart';
import '../../../l10n/app_localizations.dart';
import '../../home/next_prayer_card.dart' show PrayerIconPainter, SkyPainter;
import '../data/prayer_log_repository.dart';
import '../domain/prayed_prompt.dart';
import '../domain/prayer_settings.dart';
import '../prayer_providers.dart' show iqamaProvider, prayerSettingsProvider;
import '../services/prayer_alarms.dart' show dayPrayerName;

/// The clock «هل صليت؟» reads (tests move it).
final prayedPromptClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// The app's minute: bumped every minute while the app is open, so an ask
/// that comes due shows without the reader having to leave the screen.
final _minuteTickProvider = StreamProvider<int>((ref) {
  return Stream<int>.periodic(const Duration(minutes: 1), (i) => i);
});

/// The asks the reader closed with «×», by [DueAsk.key]. They stay closed
/// for the rest of the prayer day and open again when it turns over.
///
/// Kept as one plain preference (`day|key,key,…`), pruned on read.
class PrayedClosed extends Notifier<Set<String>> {
  static const _prefKey = 'prayer.prayed.closed';

  @override
  Set<String> build() {
    final raw = ref.read(sharedPreferencesProvider).getString(_prefKey);
    if (raw == null || raw.isEmpty) return const {};
    final bar = raw.indexOf('|');
    if (bar <= 0) return const {};
    final day = _tagOf(
      prayerDayStart(
        ref.read(prayedPromptClockProvider)(),
        ref.read(settingsProvider).dayStartHour,
      ),
    );
    // Another prayer day: yesterday's closes do not count.
    if (raw.substring(0, bar) != day) return const {};
    return {
      for (final k in raw.substring(bar + 1).split(','))
        if (k.isNotEmpty) k,
    };
  }

  void close(String askKey, {required DateTime dayStart}) {
    if (state.contains(askKey)) return;
    state = {...state, askKey};
    unawaited(
      ref
          .read(sharedPreferencesProvider)
          .setString(_prefKey, '${_tagOf(dayStart)}|${state.join(',')}'),
    );
  }
}

final prayedClosedProvider = NotifierProvider<PrayedClosed, Set<String>>(
  PrayedClosed.new,
);

/// Every «هل صليت؟» still unanswered for the reader's prayer day: newest
/// first, the logged and the closed left out. Empty without a place.
final dueAsksProvider = FutureProvider<List<DueAsk>>((ref) async {
  final s = ref.watch(prayerSettingsProvider);
  if (s.place == null) return const [];
  // Read each minute: a prayer's ask time arrives while the app is open.
  ref.watch(_minuteTickProvider);
  final iqama = ref.watch(iqamaProvider);
  final now = ref.watch(prayedPromptClockProvider)();
  final startHour = ref.watch(settingsProvider).dayStartHour;
  final List<DueAsk> asks;
  try {
    asks = dueAsks(
      settings: s,
      iqama: iqama,
      now: now,
      dayStartHour: startHour,
    );
  } catch (_) {
    // No time zone data, or a place the calculation cannot use: the ask
    // stays quiet rather than breaking the screen it sits on.
    return const [];
  }
  if (asks.isEmpty) return const [];
  // What was already answered: an ask never returns for a logged prayer.
  // A failed read counts as nothing logged, so the ask still shows.
  final logged = <String>{};
  final repo = ref.watch(prayerLogRepositoryProvider);
  final days = {for (final a in asks) a.day};
  // Watched before any await: a «نعم، صليت» from the notification (or
  // another device's sync) takes its ask off home at once, not in a minute.
  for (final day in days) {
    ref.watch(dayMarksProvider(day));
  }
  try {
    for (final day in days) {
      final d = DateTime.tryParse(day);
      if (d == null) continue;
      final marks = await repo.dayMarks(d);
      for (final p in marks.keys) {
        logged.add('$day:${p.name}');
      }
    }
  } catch (_) {}
  final closed = ref.watch(prayedClosedProvider);
  return unanswered(asks, logged: logged, closed: closed);
});

String _tagOf(DateTime local) =>
    '${local.year.toString().padLeft(4, '0')}-'
    '${local.month.toString().padLeft(2, '0')}-'
    '${local.day.toString().padLeft(2, '0')}';

/// Answers [ask]: records [how] in «صلواتي» and takes the ask off home.
Future<void> answerAsk(WidgetRef ref, DueAsk ask, PrayedHow how) async {
  final day = DateTime.tryParse(ask.day);
  if (day == null) return;
  // Marking it can take the question, and the card that asked, off the
  // screen before this goes on.
  final app = ref.container;
  await app.read(prayerLogRepositoryProvider).mark(day, ask.prayer, how);
  app.invalidate(dueAsksProvider);
}

/// «×» on an ask: it stays closed for the rest of the prayer day.
void closeAsk(WidgetRef ref, DueAsk ask) {
  final now = ref.read(prayedPromptClockProvider)();
  final hour = ref.read(settingsProvider).dayStartHour;
  ref
      .read(prayedClosedProvider.notifier)
      .close(ask.key, dayStart: prayerDayStart(now, hour));
  ref.invalidate(dueAsksProvider);
}

/// One «هل صليت X؟» card: the prayer's own sky, the line «بعد إقامة X»,
/// «هل صليت X؟», and the four answers — «جماعة» the prominent one.
class PrayedAskCard extends ConsumerWidget {
  const PrayedAskCard({
    super.key,
    required this.ask,
    this.onAnswered,
    this.dots,
    required this.radius,
  });

  final DueAsk ask;
  final ValueChanged<PrayedHow>? onAnswered;

  /// The pager's dots, drawn inside the card's sky under the answers.
  final Widget? dots;

  /// The same corner radius «الصلاة القادمة» is drawn with, so the two
  /// cards read as one family in every look.
  final double radius;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final prayer = dayPrayerName(
      l,
      ask.prayer,
      ask.at,
      ref.read(prayerSettingsProvider).place,
    );
    final night =
        ask.prayer == PrayerKind.isha || ask.prayer == PrayerKind.fajr;
    return Semantics(
      container: true,
      label: l.prayedAskTitle(prayer),
      child: ClipRRect(
        key: ValueKey('prayed-card:${ask.key}'),
        borderRadius: BorderRadius.circular(radius),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: SkyPainter(
                  prayer: ask.prayer,
                  twinkle: _stillTwinkle,
                  still: true,
                  rtl: Directionality.of(context) == TextDirection.rtl,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      ExcludeSemantics(
                        child: SizedBox.square(
                          dimension: 34,
                          child: CustomPaint(
                            painter: PrayerIconPainter(ask.prayer),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l.prayedAfterIqama(prayer),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Colors.white.withValues(alpha: .92),
                            shadows: _shadow,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      // The mockup's small translucent ×, not a button with
                      // a large tap halo over the sky.
                      Semantics(
                        button: true,
                        label: l.prayedClose,
                        child: InkResponse(
                          key: const ValueKey('prayed-card-close'),
                          onTap: () => closeAsk(ref, ask),
                          radius: 16,
                          child: Container(
                            width: 26,
                            height: 26,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: .18),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              size: 15,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l.prayedAskTitle(prayer),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      shadows: _shadow,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _Answers(
                    onPick: (how) {
                      unawaited(answerAsk(ref, ask, how));
                      onAnswered?.call(how);
                    },
                    night: night,
                  ),
                  if (dots case final d?) ...[const SizedBox(height: 2), d],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const _shadow = [
  Shadow(color: Color(0x59000000), blurRadius: 12, offset: Offset(0, 2)),
];

/// A still animation for the sky painter (the card draws no twinkle).
final _stillTwinkle = _StillAnimation();

class _StillAnimation extends Animation<double> {
  @override
  void addListener(VoidCallback listener) {}
  @override
  void removeListener(VoidCallback listener) {}
  @override
  void addStatusListener(AnimationStatusListener listener) {}
  @override
  void removeStatusListener(AnimationStatusListener listener) {}
  @override
  AnimationStatus get status => AnimationStatus.completed;
  @override
  double get value => .5;
}

/// The four answers in a row: «جماعة» filled and most prominent, «في وقتها»
/// and «متأخر» glassy, «لم أصلِّ» outlined.
class _Answers extends StatelessWidget {
  const _Answers({required this.onPick, required this.night});

  final ValueChanged<PrayedHow> onPick;
  final bool night;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fg = night ? Colors.white : const Color(0xFF0D2A4D);
    Widget button(String label, PrayedHow how, _AnswerStyle style) {
      void onTap() => onPick(how);
      final base = EdgeInsets.symmetric(horizontal: 6, vertical: 9);
      final text = FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          maxLines: 1,
          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
        ),
      );
      final child = switch (style) {
        _AnswerStyle.filled => FilledButton(
          key: ValueKey('prayed-answer-${how.name}'),
          onPressed: onTap,
          style: FilledButton.styleFrom(
            backgroundColor: night ? Colors.white : const Color(0xFF0D2A4D),
            foregroundColor: night ? const Color(0xFF1C2A4A) : Colors.white,
            padding: base,
            minimumSize: const Size(0, 38),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: text,
        ),
        _AnswerStyle.glassy => OutlinedButton(
          key: ValueKey('prayed-answer-${how.name}'),
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            foregroundColor: fg,
            backgroundColor: Colors.white.withValues(alpha: .15),
            side: BorderSide(color: fg.withValues(alpha: .34)),
            padding: base,
            minimumSize: const Size(0, 38),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: text,
        ),
        _AnswerStyle.ghost => OutlinedButton(
          key: ValueKey('prayed-answer-${how.name}'),
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            foregroundColor: fg,
            backgroundColor: Colors.transparent,
            side: BorderSide(color: fg.withValues(alpha: .34)),
            padding: base,
            minimumSize: const Size(0, 38),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: text,
        ),
      };
      return Expanded(child: child);
    }

    return Row(
      spacing: 7,
      children: [
        button(l.prayedCardJamaah, PrayedHow.jamaah, _AnswerStyle.filled),
        button(l.prayedCardOnTime, PrayedHow.onTime, _AnswerStyle.glassy),
        button(l.prayedCardLate, PrayedHow.late, _AnswerStyle.glassy),
        button(l.prayedCardMissed, PrayedHow.missed, _AnswerStyle.ghost),
      ],
    );
  }
}

enum _AnswerStyle { filled, glassy, ghost }

/// Home's «هل صليت؟» card: ONE card that pages between every unanswered
/// ask of the prayer day (newest first), like the suggestions card, with
/// dots underneath. Nothing when the group's own switch is off or nothing
/// is due. The reader asked (14 Dec) that unanswered asks never pile up as
/// separate cards.
///
/// Like «الصلاة القادمة», the card IS its own sky: no frame around it, and
/// the pager dots sit inside the card, under its answers.
class PrayedAskPager extends ConsumerStatefulWidget {
  const PrayedAskPager({super.key, this.radius = 18});

  /// The home's card radius (see «الصلاة القادمة»).
  final double radius;

  @override
  ConsumerState<PrayedAskPager> createState() => _PrayedAskPagerState();
}

class _PrayedAskPagerState extends ConsumerState<PrayedAskPager> {
  final _pager = GlobalKey<SwipePagerState>();

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(settingsProvider.select((s) => s.homePrayed))) {
      return const SizedBox.shrink();
    }
    final asks = ref.watch(dueAsksProvider).asData?.value ?? const [];
    if (asks.isEmpty) return const SizedBox.shrink();
    final radius = widget.radius;
    // The same soft shadow «الصلاة القادمة» sits in, so the two read as a
    // pair of cards on the home.
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          boxShadow: context.look.cardShadows,
        ),
        child: RepaintBoundary(
          child: SwipePager(
            key: _pager,
            count: asks.length,
            identity: (i) => asks[i].key,
            itemBuilder: (context, i) => PrayedAskCard(
              key: ValueKey('prayed:${asks[i].key}'),
              ask: asks[i],
              radius: radius,
              dots: PagerDots(
                count: asks.length,
                at: i,
                onPick: (j) => _pager.currentState?.goTo(j),
                accent: Colors.white,
                idle: Colors.white.withValues(alpha: .38),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Puts the «هل صليت؟» bar over every screen but the mushaf. It reads the
/// route itself, so a screen opening or closing needs no wiring.
class PrayedAskHost extends StatefulWidget {
  const PrayedAskHost({super.key, required this.router, required this.child});

  final GoRouter router;
  final Widget child;

  @override
  State<PrayedAskHost> createState() => _PrayedAskHostState();
}

class _PrayedAskHostState extends State<PrayedAskHost> {
  late String _path = _read();

  /// The top screen's path. The route information alone goes stale after a
  /// pushed screen is popped — it still names the popped one — which showed
  /// this bar over the home that already carries the card.
  String _read() {
    try {
      return widget.router.state.uri.path;
    } catch (_) {
      return widget.router.routeInformationProvider.value.uri.path;
    }
  }

  void _changed() {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final path = _read();
      if (mounted && path != _path) setState(() => _path = path);
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  void initState() {
    super.initState();
    widget.router.routeInformationProvider.addListener(_changed);
    widget.router.routerDelegate.addListener(_changed);
  }

  @override
  void dispose() {
    widget.router.routeInformationProvider.removeListener(_changed);
    widget.router.routerDelegate.removeListener(_changed);
    super.dispose();
  }

  /// Whether [path] is a screen the bar belongs on. It floats over the
  /// app's inner screens only: home says it with its own card, the mushaf
  /// is being read, and the settings landing and «صلواتي» are screens the
  /// reader is already working in.
  static bool _takesBar(String path) {
    if (path.isEmpty || path == '/') return false;
    if (path.startsWith('/mushaf') || path.startsWith('/onboarding')) {
      return false;
    }
    // Every settings screen, and «صلواتي»: the reader is already there.
    if (path.startsWith('/settings')) return false;
    if (path.startsWith(prayerTrackerLocation)) return false;
    return !path.startsWith('/splash');
  }

  @override
  Widget build(BuildContext context) {
    // The app's tree is untouched: the bar floats above it instead of
    // taking a strip at the top, so nothing shifts when it comes or goes.
    return Stack(
      children: [
        widget.child,
        if (_takesBar(_path))
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(bottom: false, child: const PrayedAskBar()),
          ),
      ],
    );
  }
}

/// The «هل صليت؟» bar floating over the app's inner screens: a slim row for
/// the newest unanswered ask, its answers on the line under it, and «×».
/// It lies over the screen like a modal rather than taking a strip at the
/// top, so nothing shifts when it comes or goes.
class PrayedAskBar extends ConsumerWidget {
  const PrayedAskBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(settingsProvider.select((s) => s.homePrayed))) {
      return const SizedBox.shrink();
    }
    final asks = ref.watch(dueAsksProvider).asData?.value ?? const [];
    if (asks.isEmpty) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final look = context.look;
    final ask = asks.first;
    final prayer = dayPrayerName(
      l,
      ask.prayer,
      ask.at,
      ref.read(prayerSettingsProvider).place,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          boxShadow: look.cardShadows,
        ),
        child: Material(
          key: const ValueKey('prayed-bar'),
          color: look.surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: look.line),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 6, 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(Icons.mosque_outlined, size: 18, color: look.accent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l.prayedAskTitle(prayer),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: look.ink,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      key: const ValueKey('prayed-bar-close'),
                      onPressed: () => closeAsk(ref, ask),
                      // No tooltip: this bar is above the navigator, where
                      // there is no overlay to show one (hovering it threw).
                      icon: Icon(
                        Icons.close,
                        size: 18,
                        semanticLabel: l.prayedClose,
                      ),
                      visualDensity: VisualDensity.compact,
                      style: IconButton.styleFrom(
                        minimumSize: const Size(30, 30),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        foregroundColor: look.sub,
                      ),
                    ),
                  ],
                ),
                // The four answers on their own line: they never squeeze the
                // title, and each gets an equal share of any width.
                Row(
                  children: [
                    for (final (label, how) in [
                      (l.prayedCardJamaah, PrayedHow.jamaah),
                      (l.prayedCardOnTime, PrayedHow.onTime),
                      (l.prayedCardLate, PrayedHow.late),
                      (l.prayedCardMissed, PrayedHow.missed),
                    ])
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: TextButton(
                            key: ValueKey('prayed-bar-${how.name}'),
                            // Answering takes the ask away at once; a toast on
                            // top of that only covers the screen the reader
                            // just came back to.
                            onPressed: () =>
                                unawaited(answerAsk(ref, ask, how)),
                            style: TextButton.styleFrom(
                              foregroundColor: look.accent,
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(0, 32),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                label,
                                maxLines: 1,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
