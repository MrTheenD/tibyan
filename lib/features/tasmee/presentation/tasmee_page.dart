import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/settings/app_settings.dart';
import '../../../core/theme/app_theme.dart';
import '../../mushaf/mushaf_providers.dart';
import '../../mushaf/presentation/widgets/illuminated_frame.dart';
import '../../mushaf/presentation/widgets/mushaf_page.dart';
import '../../mushaf/presentation/widgets/old_mushaf_page.dart';
import '../../mushaf/presentation/widgets/page_interaction.dart';
import '../../mushaf/presentation/widgets/shamarly_page.dart';
import '../data/tasmee_words_repository.dart' show tasmeeEditionOf;
import '../domain/alignment_engine.dart';
import '../domain/expected_words.dart';
import '../domain/recitation_engine.dart';
import 'tasmee_style.dart';

/// What the page shows of the session: each word's state, the words shown
/// by a hint, the word the reader is on.
class TasmeePageState {
  const TasmeePageState({
    required this.statusOf,
    this.hinted = const {},
    this.pronunciationMistakes = const {},
    this.dueOmissions = const {},
    this.cursor,
    this.waitingAt,
    this.revealAll = false,
  });

  final WordStatus Function(int index) statusOf;
  final Set<int> hinted;

  /// Tilawa v5 pronunciation / Tajweed slips keyed by word index (amber marker).
  final Map<int, RecitationMistake> pronunciationMistakes;

  /// Early `due: true` suspected omissions keyed by word index.
  final Set<int> dueOmissions;

  /// The next word to read (a caret before it); null when not listening.
  final int? cursor;

  /// Stop to correct: the wrong word waited on (ringed).
  final int? waitingAt;

  /// The session is over: words never reached are shown too, faded.
  final bool revealAll;
}

/// One page of the new Madina edition (1441) as the session sees it: the
/// range's words covered in place until they are recited, each shown word
/// in its state's colour on its own letters, and the rest of the page
/// faded. The page artwork is the app's own, unchanged.
class TasmeePage extends ConsumerWidget {
  const TasmeePage({
    super.key,
    required this.page,
    required this.words,
    required this.state,
    this.onWordTap,
  });

  final int page;

  /// The session's words printed on [page], in order.
  final List<ExpectedWord> words;
  final TasmeePageState state;

  /// Invoked when the reader taps a revealed/flagged word on the page.
  final ValueChanged<ExpectedWord>? onWordTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final readingEdition = ref.watch(editionProvider);
    final edition = tasmeeEditionOf(readingEdition);
    final boxes = ref
        .watch(
          edition == readingEdition
              ? pageWordBoxesProvider(page)
              : pageWordBoxesForProvider((edition, page)),
        )
        .value;
    final t = context.tokens.colors;
    final c = context.tasmeeColors;
    final s = state;

    final hidden = <VerseKey>{};
    final hiddenWords = <VerseKey, List<Rect>>{};
    final revealedWords = <VerseKey, List<Rect>>{};
    final tints = <Color, List<Rect>>{};
    final marks = <(_Mark, Rect)>[];
    final inRange = <VerseKey>{};

    void tint(Color colour, List<Rect> rects) =>
        (tints[colour] ??= []).addAll(rects);

    final byVerse = <VerseKey, List<ExpectedWord>>{};
    for (final w in words) {
      (byVerse[(surah: w.surah, ayah: w.ayah)] ??= []).add(w);
    }
    if (boxes == null) {
      for (final MapEntry(key: v, value: ws) in byVerse.entries) {
        inRange.add(v);
        final anyHidden = ws.any(
          (w) =>
              s.statusOf(w.index) == WordStatus.hidden &&
              !s.hinted.contains(w.index) &&
              !s.revealAll,
        );
        if (anyHidden) hidden.add(v);
      }
    } else {
      for (final MapEntry(key: v, value: ws) in byVerse.entries) {
        inRange.add(v);
        final covered = <Rect>[];
        final shown = <Rect>[];
        var anyHidden = false;
        var hasWordBoxes = false;
        for (final w in ws) {
          final rects = boxes[(w.surah, w.ayah, w.word)] ?? const <Rect>[];
          if (rects.isNotEmpty) hasWordBoxes = true;
          final status = s.statusOf(w.index);
          final hint = s.hinted.contains(w.index);
          if (status == WordStatus.hidden && !hint && !s.revealAll) {
            anyHidden = true;
            covered.addAll(rects);
            if (w.index == s.cursor && rects.isNotEmpty) {
              marks.add((_Mark.caret, _union(rects)));
            }
            continue;
          }
          shown.addAll(rects);
          if (hint) {
            tint(c.hint, rects);
            if (rects.isNotEmpty) marks.add((_Mark.hint, _union(rects)));
            continue;
          }
          final tajweed = s.pronunciationMistakes[w.index];
          if (tajweed != null && rects.isNotEmpty) {
            tint(const Color(0xFFD97706), rects);
            marks.add((_Mark.tajweed, _union(rects)));
          }
          switch (status) {
            case WordStatus.correct:
              break;
            case WordStatus.wrong:
              tint(c.wrong, rects);
              if (w.index == s.waitingAt && rects.isNotEmpty) {
                marks.add((_Mark.ring, _union(rects)));
              }
            case WordStatus.skipped:
              tint(c.skipped, rects);
              if (rects.isNotEmpty) marks.add((_Mark.dashed, _union(rects)));
            case WordStatus.correctedAfterError:
              tint(c.corrected, rects);
            case WordStatus.doubtful:
              tint(c.doubtful, rects);
              if (rects.isNotEmpty) marks.add((_Mark.dotted, _union(rects)));
            case WordStatus.hidden:
              // Never reached; the session is over.
              tint(t.muted.withValues(alpha: 0.55), rects);
          }
        }
        if (covered.isNotEmpty) {
          hidden.add(v);
          hiddenWords[v] = covered;
          if (shown.isNotEmpty) revealedWords[v] = shown;
        } else if (!hasWordBoxes && anyHidden) {
          // Editions without per-word boxes for this verse (e.g. a classic
          // 1405 or unreviewed Shamarly verse) hide and reveal the verse as
          // a whole via ImagePage's verse cover.
          hidden.add(v);
        }
      }
      // The rest of the page, outside the range, is faded.
      for (final MapEntry(key: (surah, ayah, _), value: rects)
          in boxes.entries) {
        if (!inRange.contains((surah: surah, ayah: ayah))) {
          tint(t.muted.withValues(alpha: 0.5), rects);
        }
      }
    }

    final interaction = PageInteraction(
      selection: const {},
      marks: const {},
      onTap: () {},
      onVerseLongPress: (_) {},
      onMarkerTap: (_) {},
      onHandleDrag: (_, _) {},
      onPick: onWordTap == null || boxes == null
          ? null
          : (point, _) {
              for (final w in words) {
                final rects = boxes[(w.surah, w.ayah, w.word)];
                if (rects == null || rects.isEmpty) continue;
                for (final r in rects) {
                  if (r.inflate(4).contains(point)) {
                    onWordTap!(w);
                    return;
                  }
                }
              }
            },
      hidden: hidden,
      hiddenWords: hiddenWords,
      revealedWords: revealedWords,
      wordTints: tints,
      wordOverlay: marks.isEmpty
          ? null
          : (canvas, toScreen) =>
                _paintMarks(canvas, marks, toScreen, c, t.goldText, t.paper),
    );
    // The stock mushaf look: the illuminated frame and page proportions
    // of the reading screen, on the theme's paper. Hidden words are
    // covered in the paper colour in place — blank, no placeholder bars.
    return Semantics(
      container: true,
      label: _pageLabel(context, s),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 14, 4, 0),
        child: PageGround(
          color: t.paper,
          child: IlluminatedFrame(
            info: _frameInfo(ref, edition, readingEdition),
            child: switch (edition) {
              MushafEdition.madina1405 => OldMushafPage(
                key: ValueKey('tasmee/madina1405/$page'),
                page: page,
                interaction: interaction,
              ),
              MushafEdition.shamarly => ShamarlyMushafPage(
                key: ValueKey('tasmee/shamarly/$page'),
                page: page,
                interaction: interaction,
              ),
              _ => MushafPage(
                key: ValueKey('tasmee/${edition.name}/$page'),
                page: page,
                interaction: interaction,
                edition: edition == readingEdition ? null : edition,
              ),
            },
          ),
        ),
      ),
    );
  }

  /// The page's frame, naming the session's surah: a page can open with
  /// the tail of the surah before (Al-Insan begins at the foot of the
  /// page Al-Qiyamah ends on), and the session must not present as that
  /// surah.
  FrameInfo? _frameInfo(
    WidgetRef ref,
    MushafEdition edition,
    MushafEdition readingEdition,
  ) {
    final info = ref
        .watch(
          edition == readingEdition
              ? frameInfoProvider(page)
              : frameInfoForProvider((edition, page)),
        )
        .value;
    final surahs = ref.watch(surahsProvider).value;
    if (info == null || surahs == null || words.isEmpty) return info;
    return info.copyWith(surahName: surahs[words.first.surah - 1].nameAr);
  }

  String? _pageLabel(BuildContext context, TasmeePageState s) {
    final shown = words
        .where((w) => s.statusOf(w.index) != WordStatus.hidden || s.revealAll)
        .map((w) => w.display);
    return shown.isEmpty ? null : shown.join(' ');
  }

  static Rect _union(List<Rect> rects) =>
      rects.reduce((a, b) => a.expandToInclude(b));
}

enum _Mark { caret, ring, dashed, dotted, hint, tajweed }

void _paintMarks(
  Canvas canvas,
  List<(_Mark, Rect)> marks,
  Rect Function(Rect) toScreen,
  TasmeeStateColors c,
  Color gold,
  Color paper,
) {
  for (final (kind, box) in marks) {
    final r = toScreen(box);
    switch (kind) {
      case _Mark.caret:
        // A soft caret at the start (right) of the next word, and a faint
        // baseline where it will appear.
        final y = r.center.dy;
        canvas
          ..drawLine(
            Offset(r.right + 2, y - r.height * 0.32),
            Offset(r.right + 2, y + r.height * 0.32),
            Paint()
              ..color = gold
              ..strokeWidth = 2
              ..strokeCap = StrokeCap.round,
          )
          ..drawLine(
            Offset(r.right - 2, r.bottom + 1),
            Offset(r.right - r.width * 0.6, r.bottom + 1),
            Paint()
              ..color = gold.withValues(alpha: 0.35)
              ..strokeWidth = 2
              ..strokeCap = StrokeCap.round,
          );
      case _Mark.ring:
        final rr = RRect.fromRectAndRadius(
          r.inflate(3),
          const Radius.circular(6),
        );
        canvas
          ..drawRRect(rr, Paint()..color = c.wrong.withValues(alpha: 0.10))
          ..drawRRect(
            rr,
            Paint()
              ..color = c.wrong
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.4,
          );
      case _Mark.dashed:
        final path = Path()
          ..addRRect(
            RRect.fromRectAndRadius(r.inflate(2), const Radius.circular(5)),
          );
        final paint = Paint()
          ..color = c.skipped
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3;
        for (final metric in path.computeMetrics()) {
          for (var d = 0.0; d < metric.length; d += 6) {
            canvas.drawPath(metric.extractPath(d, d + 3.5), paint);
          }
        }
      case _Mark.dotted:
        final p = Paint()..color = c.doubtful;
        for (var x = r.left; x < r.right; x += 4.5) {
          canvas.drawCircle(Offset(x + 1, r.bottom + 3), 1.1, p);
        }
      case _Mark.hint:
        final radius = math.max(4.0, math.min(6.5, r.height * 0.22));
        final centre = Offset(r.center.dx, r.top - radius * 0.6);
        canvas.drawCircle(centre, radius, Paint()..color = c.hint);
        final icon = TextPainter(
          text: TextSpan(
            text: String.fromCharCode(Icons.lightbulb.codePoint),
            style: TextStyle(
              fontFamily: Icons.lightbulb.fontFamily,
              package: Icons.lightbulb.fontPackage,
              fontSize: radius * 1.5,
              color: paper,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        icon.paint(canvas, centre - Offset(icon.width / 2, icon.height / 2));
      case _Mark.tajweed:
        // Amber/orange underline distinguishing Tilawa v5 Tajweed/pronunciation
        // slips from red memorization mistakes.
        canvas.drawLine(
          Offset(r.left, r.bottom + 2.5),
          Offset(r.right, r.bottom + 2.5),
          Paint()
            ..color = const Color(0xFFD97706)
            ..strokeWidth = 2.2
            ..strokeCap = StrokeCap.round,
        );
    }
  }
}
