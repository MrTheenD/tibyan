import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../hifz/data/recitation_service.dart';
import '../../../hifz/data/tilawa_analytics_repository.dart';
import '../../../khatma/khatma_providers.dart' show quranIndexProvider;
import '../../../tasmee/data/tasmee_settings.dart';
import '../../../tasmee/domain/alignment_engine.dart';
import '../../../tasmee/domain/expected_words.dart';
import '../../../tasmee/domain/recitation_engine.dart';
import '../../../tasmee/domain/tasmee_record.dart';
import '../../../tasmee/domain/tasmee_session_request.dart';
import '../../../tasmee/presentation/tasmee_session_controller.dart';
import '../../../tasmee/presentation/tasmee_style.dart';
import '../../mushaf_providers.dart';
import 'mushaf_page.dart' show VerseKey;

/// Page-level visual overlay state for word-by-word hiding, revealing, error
/// tinting, and mark painting on [MushafScreen].
class MushafTasmeeOverlayData {
  const MushafTasmeeOverlayData({
    required this.hidden,
    required this.revealedWords,
    required this.wordTints,
    required this.wordOverlay,
  });

  final Set<VerseKey>? hidden;
  final Map<VerseKey, List<Rect>> revealedWords;
  final Map<Color, List<Rect>> wordTints;
  final void Function(Canvas canvas, Rect Function(Rect box) toScreen)?
  wordOverlay;
}

enum _InlineMark { caret, ring, dashed, dotted, hint, tajweed }

Rect _unionRects(List<Rect> rects) =>
    rects.reduce((a, b) => a.expandToInclude(b));

/// Builds the exact Tasmee word-by-word hiding, error tinting, and overlay
/// marks for [page] during an active inline Tasmee session on [MushafScreen].
MushafTasmeeOverlayData buildInlineTasmeeOverlayForPage({
  required List<ExpectedWord> pageWords,
  required Map<(int, int, int), List<Rect>>? boxes,
  required TasmeeSessionController session,
  required bool peekAll,
  required TasmeeStateColors tasmeeColors,
  required Color gold,
  required Color paper,
  required Color muted,
}) {
  if (peekAll) {
    // User temporarily peeked the page: show all words cleanly while keeping
    // error/hint tints visible.
    return const MushafTasmeeOverlayData(
      hidden: null,
      revealedWords: {},
      wordTints: {},
      wordOverlay: null,
    );
  }

  final hidden = <VerseKey>{};
  final revealedWords = <VerseKey, List<Rect>>{};
  final tints = <Color, List<Rect>>{};
  final marks = <(_InlineMark, Rect)>[];
  final byVerse = <VerseKey, List<ExpectedWord>>{};

  void tint(Color colour, List<Rect> rects) =>
      (tints[colour] ??= []).addAll(rects);

  for (final w in pageWords) {
    (byVerse[(surah: w.surah, ayah: w.ayah)] ??= []).add(w);
  }

  final revealAll = session.phase == TasmeePhase.finished;
  final cursor = session.cursorWord;
  final waitingAt = session.engine.waitingAt;

  if (boxes == null) {
    for (final MapEntry(key: v, value: ws) in byVerse.entries) {
      final anyHidden = ws.any(
        (w) =>
            session.engine.statusOf(w.index) == WordStatus.hidden &&
            !session.hinted.contains(w.index) &&
            !revealAll,
      );
      if (anyHidden) hidden.add(v);
    }
  } else {
    for (final MapEntry(key: v, value: ws) in byVerse.entries) {
      var covered = false;
      final shown = <Rect>[];
      var anyHidden = false;
      var hasWordBoxes = false;
      for (final w in ws) {
        final rects = boxes[(w.surah, w.ayah, w.word)] ?? const <Rect>[];
        if (rects.isNotEmpty) hasWordBoxes = true;
        final status = session.engine.statusOf(w.index);
        final hint = session.hinted.contains(w.index);
        if (status == WordStatus.hidden && !hint && !revealAll) {
          anyHidden = true;
          covered = true;
          if (w.index == cursor && rects.isNotEmpty) {
            marks.add((_InlineMark.caret, _unionRects(rects)));
          }
          continue;
        }
        shown.addAll(rects);
        if (hint) {
          tint(tasmeeColors.hint, rects);
          if (rects.isNotEmpty) {
            marks.add((_InlineMark.hint, _unionRects(rects)));
          }
          continue;
        }
        final tajweed = session.pronunciationMistakes[w.index];
        if (tajweed != null && rects.isNotEmpty) {
          tint(const Color(0xFFD97706), rects);
          marks.add((_InlineMark.tajweed, _unionRects(rects)));
        }
        switch (status) {
          case WordStatus.correct:
            break;
          case WordStatus.wrong:
            tint(tasmeeColors.wrong, rects);
            if (w.index == waitingAt && rects.isNotEmpty) {
              marks.add((_InlineMark.ring, _unionRects(rects)));
            }
          case WordStatus.skipped:
            tint(tasmeeColors.skipped, rects);
            if (rects.isNotEmpty) {
              marks.add((_InlineMark.dashed, _unionRects(rects)));
            }
          case WordStatus.correctedAfterError:
            tint(tasmeeColors.corrected, rects);
          case WordStatus.doubtful:
            tint(tasmeeColors.doubtful, rects);
            if (rects.isNotEmpty) {
              marks.add((_InlineMark.dotted, _unionRects(rects)));
            }
          case WordStatus.hidden:
            tint(muted.withValues(alpha: 0.55), rects);
        }
      }
      if (covered) {
        hidden.add(v);
        if (shown.isNotEmpty) revealedWords[v] = shown;
      } else if (!hasWordBoxes && anyHidden) {
        hidden.add(v);
      }
    }
  }

  return MushafTasmeeOverlayData(
    hidden: hidden.isEmpty ? null : hidden,
    revealedWords: revealedWords,
    wordTints: tints,
    wordOverlay: marks.isEmpty
        ? null
        : (canvas, toScreen) => _paintInlineMarks(
            canvas,
            marks,
            toScreen,
            tasmeeColors,
            gold,
            paper,
          ),
  );
}

/// Builds word-by-word hidden/peeked overlay for [page] when the user has
/// toggled Unpeek on [MushafScreen] without an active voice Tasmee session.
///
/// Mirrors Tasmee's word-by-word reveal instead of unmasking full ayahs at once.
MushafTasmeeOverlayData buildWordPeekOverlayForPage({
  required Iterable<VerseKey> pageKeys,
  required Map<(int, int, int), List<Rect>>? boxes,
  required Map<VerseKey, int> peekedWordCounts,
}) {
  final hidden = <VerseKey>{};
  final revealedWords = <VerseKey, List<Rect>>{};

  if (boxes == null || boxes.isEmpty) {
    // Editions without per-word boxes fall back to verse-level toggle.
    for (final v in pageKeys) {
      if ((peekedWordCounts[v] ?? 0) <= 0) {
        hidden.add(v);
      }
    }
    return MushafTasmeeOverlayData(
      hidden: hidden.isEmpty ? null : hidden,
      revealedWords: const {},
      wordTints: const {},
      wordOverlay: null,
    );
  }

  final wordsByVerse = <VerseKey, List<int>>{};
  for (final key in boxes.keys) {
    final v = (surah: key.$1, ayah: key.$2);
    (wordsByVerse[v] ??= []).add(key.$3);
  }
  for (final list in wordsByVerse.values) {
    list.sort();
  }

  for (final v in pageKeys) {
    final wordNums = wordsByVerse[v];
    final peeked = peekedWordCounts[v] ?? 0;
    if (wordNums == null || wordNums.isEmpty) {
      if (peeked <= 0) hidden.add(v);
      continue;
    }
    if (peeked >= wordNums.length) {
      // All words of this verse on this page have been peeked.
      continue;
    }
    hidden.add(v);
    if (peeked > 0) {
      final rects = <Rect>[];
      for (var i = 0; i < peeked && i < wordNums.length; i++) {
        final r = boxes[(v.surah, v.ayah, wordNums[i])];
        if (r != null) rects.addAll(r);
      }
      if (rects.isNotEmpty) revealedWords[v] = rects;
    }
  }

  return MushafTasmeeOverlayData(
    hidden: hidden.isEmpty ? null : hidden,
    revealedWords: revealedWords,
    wordTints: const {},
    wordOverlay: null,
  );
}

void _paintInlineMarks(
  Canvas canvas,
  List<(_InlineMark, Rect)> marks,
  Rect Function(Rect) toScreen,
  TasmeeStateColors c,
  Color gold,
  Color paper,
) {
  for (final (kind, box) in marks) {
    final r = toScreen(box);
    switch (kind) {
      case _InlineMark.caret:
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
      case _InlineMark.ring:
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
      case _InlineMark.dashed:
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
      case _InlineMark.dotted:
        final p = Paint()..color = c.doubtful;
        for (var x = r.left; x < r.right; x += 4.5) {
          canvas.drawCircle(Offset(x + 1, r.bottom + 3), 1.1, p);
        }
      case _InlineMark.hint:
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
      case _InlineMark.tajweed:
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

/// Saves a completed inline Tasmee session to the Tasmee / Hifz recitation
/// journal, Tilawa analytics repository, and last-session preferences.
Future<({int verses, int? accuracy})> recordInlineTasmeeSession(
  WidgetRef ref,
  TasmeeSessionController session,
) async {
  try {
    final report = session.report;
    if (report.verses.isEmpty) return (verses: 0, accuracy: null);
    final now = DateTime.now();
    final db = ref.read(userDatabaseProvider);
    final analytics = ref.read(tilawaAnalyticsRepositoryProvider);
    final strictness = ref.read(tasmeeSettingsProvider).strictness;
    final words = session.words;
    final index = await ref.read(quranIndexProvider.future);

    await recordRecitation(
      db,
      index,
      tasmeeRecord(
        report: report,
        engine: session.engine,
        words: words,
        hinted: session.hinted,
        startedAt: now.subtract(session.elapsed),
        endedAt: now,
        sensitivity: strictness.name,
      ),
    );

    final acc = report.accuracy;
    final accPct = acc == null ? null : (acc * 100).round();

    if (words.isNotEmpty) {
      await ref
          .read(tasmeeSettingsProvider.notifier)
          .setLast(
            LastTasmee(
              fromSurah: words.first.surah,
              fromAyah: words.first.ayah,
              toSurah: report.verses.last.surah,
              toAyah: report.verses.last.ayah,
              reachedSurah: report.verses.last.surah,
              reachedAyah: report.verses.last.ayah,
              accuracy: accPct,
            ),
          );
    }

    if (session.usesTilawa && words.isNotEmpty) {
      try {
        final reachedWords = report.verses.fold<int>(
          0,
          (sum, v) => sum + v.reached,
        );
        final wordTexts = <RecitationWordRef, String>{
          for (final w in words)
            (surah: w.surah, ayah: w.ayah, word: w.word): w.display,
        };
        await analytics.saveRecitationSession(
          startedAt: now.subtract(session.elapsed),
          endedAt: now,
          mode: session.mode.name,
          surahStart: report.verses.first.surah,
          ayahStart: report.verses.first.ayah,
          surahEnd: report.verses.last.surah,
          ayahEnd: report.verses.last.ayah,
          versesRecited: report.verses.length,
          wordsRecited: reachedWords,
          mistakes: session.tilawaMistakes,
          wordTexts: wordTexts,
          audioFilePath: session.recordedAudioPath,
        );
      } catch (_) {
        // Best-effort analytics persistence.
      }
    }

    return (verses: report.verses.length, accuracy: accPct);
  } catch (_) {
    return (verses: 0, accuracy: null);
  }
}

/// On-screen floating buttons for Unpeek/Peek and Unified Mic (Voice Search
/// when ayahs are visible; Dynamic Tasmee when ayahs are hidden).
///
/// Positioned directly on the Mushaf screen and hidden/shown along with the
/// rest of the Mushaf UI chrome.
class MushafFloatingControls extends StatelessWidget {
  const MushafFloatingControls({
    super.key,
    required this.hidden,
    required this.onToggleHide,
    required this.onMicTap,
  });

  final bool hidden;
  final VoidCallback onToggleHide;
  final VoidCallback onMicTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens.colors;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final peekTitle = hidden
        ? (isAr ? 'إظهار الآيات' : 'Peek')
        : (isAr ? 'إخفاء الآيات' : 'Unpeek');
    final peekSubtitle = hidden
        ? (isAr ? 'كشف الصفحة' : 'Reveal page')
        : (isAr ? 'للتسميع' : 'Hide for Tasmee');
    final micTitle = hidden
        ? (isAr ? 'بدء التسميع' : 'Start Tasmee')
        : (isAr ? 'بحث صوتي' : 'Voice Search');
    final micSubtitle = hidden
        ? (isAr ? 'تسميع وتصحيح' : 'Live error check')
        : (isAr ? 'ابحث بالصوت' : 'Recite to find');

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _FloatingMushafButton(
          key: const ValueKey('mushaf-peek-toggle'),
          title: peekTitle,
          subtitle: peekSubtitle,
          icon: hidden
              ? Icons.visibility_rounded
              : Icons.visibility_off_rounded,
          backgroundColor: hidden
              ? t.goldText
              : t.paper.withValues(alpha: 0.96),
          foregroundColor: hidden ? t.paper : t.ink,
          subtitleColor: hidden ? t.paper.withValues(alpha: 0.85) : t.muted,
          borderColor: hidden ? t.goldText : t.ink.withValues(alpha: 0.16),
          onTap: onToggleHide,
        ),
        const SizedBox(height: 10),
        _FloatingMushafButton(
          key: const ValueKey('mushaf-mic-button'),
          title: micTitle,
          subtitle: micSubtitle,
          icon: hidden ? Icons.graphic_eq_rounded : Icons.mic_rounded,
          backgroundColor: hidden
              ? t.goldText
              : t.paper.withValues(alpha: 0.96),
          foregroundColor: hidden ? t.paper : t.goldText,
          subtitleColor: hidden ? t.paper.withValues(alpha: 0.85) : t.muted,
          borderColor: t.goldText.withValues(alpha: hidden ? 1.0 : 0.48),
          onTap: onMicTap,
        ),
      ],
    );
  }
}

class _FloatingMushafButton extends StatelessWidget {
  const _FloatingMushafButton({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.subtitleColor,
    required this.borderColor,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color subtitleColor;
  final Color borderColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: '$title — $subtitle',
      child: Material(
        color: backgroundColor,
        elevation: 4,
        shadowColor: Colors.black.withValues(alpha: 0.22),
        shape: StadiumBorder(side: BorderSide(color: borderColor, width: 1.2)),
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 21, color: foregroundColor),
                const SizedBox(width: 8),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        height: 1.15,
                        color: foregroundColor,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 10.5,
                        height: 1.15,
                        color: subtitleColor,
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

/// A single stock action entry inside [MushafStockToolsFab].
class MushafStockToolItem {
  const MushafStockToolItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;
}

/// Floating morphing button on the opposite side of [MushafFloatingControls]
/// that holds all stock Mushaf reading tools and morphs them out smoothly
/// when tapped.
class MushafStockToolsFab extends StatefulWidget {
  const MushafStockToolsFab({
    super.key,
    required this.chromeVisible,
    required this.items,
  });

  final bool chromeVisible;
  final List<MushafStockToolItem> items;

  @override
  State<MushafStockToolsFab> createState() => _MushafStockToolsFabState();
}

class _MushafStockToolsFabState extends State<MushafStockToolsFab> {
  bool _expanded = false;

  @override
  void didUpdateWidget(covariant MushafStockToolsFab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.chromeVisible && _expanded) {
      _expanded = false;
    }
  }

  void _toggle() => setState(() => _expanded = !_expanded);

  void _select(MushafStockToolItem item) {
    setState(() => _expanded = false);
    item.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens.colors;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final anyActive = widget.items.any((i) => i.active);

    return AnimatedSize(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      alignment: AlignmentDirectional.bottomStart,
      child: Material(
        color: _expanded
            ? t.paper.withValues(alpha: 0.98)
            : (anyActive ? t.goldText : t.paper.withValues(alpha: 0.96)),
        elevation: _expanded ? 8 : 4,
        shadowColor: Colors.black.withValues(alpha: 0.25),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_expanded ? 22 : 28),
          side: BorderSide(
            color: _expanded || anyActive
                ? t.goldText.withValues(alpha: 0.55)
                : t.ink.withValues(alpha: 0.16),
            width: 1.2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: _expanded
            ? ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 230,
                  maxHeight: MediaQuery.sizeOf(context).height * 0.55,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final item in widget.items)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Material(
                                  color: item.active
                                      ? t.goldText.withValues(alpha: 0.14)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(14),
                                  child: InkWell(
                                    onTap: () => _select(item),
                                    borderRadius: BorderRadius.circular(14),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 9,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            item.icon,
                                            size: 19,
                                            color: item.active
                                                ? t.goldText
                                                : t.ink,
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              item.label,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 13.5,
                                                fontWeight: item.active
                                                    ? FontWeight.w700
                                                    : FontWeight.w600,
                                                color: item.active
                                                    ? t.goldText
                                                    : t.ink,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    Divider(height: 1, color: t.ink.withValues(alpha: 0.1)),
                    InkWell(
                      onTap: _toggle,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.close_rounded, size: 18, color: t.muted),
                            const SizedBox(width: 6),
                            Text(
                              isAr ? 'إغلاق الأدوات' : 'Close tools',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: t.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : InkWell(
                key: const ValueKey('mushaf-stock-tools-fab'),
                onTap: _toggle,
                borderRadius: BorderRadius.circular(28),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.apps_rounded,
                        size: 21,
                        color: anyActive ? t.paper : t.ink,
                      ),
                      const SizedBox(width: 8),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isAr ? 'الأدوات' : 'Tools',
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              height: 1.15,
                              color: anyActive ? t.paper : t.ink,
                            ),
                          ),
                          Text(
                            isAr ? 'خيارات المصحف' : 'Mushaf options',
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: 10.5,
                              height: 1.15,
                              color: anyActive
                                  ? t.paper.withValues(alpha: 0.85)
                                  : t.muted,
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

/// Compact live Tasmee control bar shown on the Mushaf screen while inline
/// Tasmee is running: displays live soundwaves, error/stop-to-correct status,
/// peek, hint, pause/resume, and a prominent Stop Tasmee button that saves
/// stats to the Tasmee journal.
class MushafInlineTasmeeBar extends StatelessWidget {
  const MushafInlineTasmeeBar({
    super.key,
    required this.session,
    required this.peeking,
    required this.saving,
    required this.onTogglePeek,
    required this.onHint,
    required this.onToggleListen,
    required this.onSkipWaiting,
    required this.onStopAndSave,
  });

  final TasmeeSessionController session;
  final bool peeking;
  final bool saving;
  final VoidCallback onTogglePeek;
  final VoidCallback onHint;
  final VoidCallback onToggleListen;
  final VoidCallback onSkipWaiting;
  final VoidCallback onStopAndSave;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens.colors;
    final c = context.tasmeeColors;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final phase = session.phase;
    final isListening = phase == TasmeePhase.listening;
    final isFinishing = phase == TasmeePhase.finishing || saving;
    final stopToCorrect = session.stopToCorrect;
    final toast = session.toast;
    final acc = session.currentAccuracy;

    String statusText;
    Color statusColor = t.ink;
    if (isFinishing) {
      statusText = isAr ? 'جاري حفظ التسميع...' : 'Saving session...';
      statusColor = t.muted;
    } else if (phase == TasmeePhase.loading) {
      statusText = isAr ? 'جاري تجهيز التسميع...' : 'Preparing Tasmee...';
      statusColor = t.muted;
    } else if (phase == TasmeePhase.micDenied) {
      statusText = isAr ? 'الميكروفون غير مسموح' : 'Microphone denied';
      statusColor = c.wrong;
    } else if (phase == TasmeePhase.needsModel) {
      statusText = isAr
          ? 'يلزم تحميل نموذج التسميع من الإعدادات'
          : 'Download Tasmee model in Settings';
      statusColor = c.wrong;
    } else if (session.error != null) {
      statusText = session.error!;
      statusColor = c.wrong;
    } else if (stopToCorrect) {
      statusText = isAr ? 'صحّح الكلمة للمتابعة' : 'Correct word to continue';
      statusColor = c.wrong;
    } else if (toast != null && toast.accuracy != null) {
      final pct = (toast.accuracy! * 100).round();
      statusText = isAr ? 'دقة الآية: $pct٪' : 'Verse accuracy: $pct%';
      statusColor = toast.needsReview ? c.wrong : t.goldText;
    } else if (isListening) {
      statusText = acc != null
          ? (isAr ? 'أستمع إليك · $acc٪' : 'Listening · $acc%')
          : (isAr ? 'أستمع إليك...' : 'Listening...');
    } else {
      statusText = isAr ? 'متوقف مؤقتاً' : 'Paused';
      statusColor = t.muted;
    }

    return Material(
      color: t.paper.withValues(alpha: 0.96),
      elevation: 8,
      shadowColor: Colors.black.withValues(alpha: 0.22),
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: stopToCorrect
                ? c.wrong.withValues(alpha: 0.5)
                : t.goldText.withValues(alpha: 0.35),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                _MiniSpectrumBars(
                  bands: session.bands,
                  active: isListening,
                  color: stopToCorrect ? c.wrong : t.goldText,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    statusText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
                if (stopToCorrect)
                  TextButton(
                    onPressed: onSkipWaiting,
                    style: TextButton.styleFrom(
                      foregroundColor: t.goldText,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(0, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      isAr ? 'تخطي' : 'Skip',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                IconButton(
                  tooltip: peeking
                      ? (isAr ? 'إخفاء' : 'Unpeek')
                      : (isAr ? 'إظهار مؤقت' : 'Peek'),
                  onPressed: isFinishing ? null : onTogglePeek,
                  icon: Icon(
                    peeking
                        ? Icons.visibility_rounded
                        : Icons.visibility_off_rounded,
                    size: 20,
                    color: peeking ? t.goldText : t.ink,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
                IconButton(
                  tooltip: isAr ? 'تلميح (كلمة)' : 'Hint (word)',
                  onPressed: isFinishing ? null : onHint,
                  icon: Icon(
                    Icons.lightbulb_outline_rounded,
                    size: 20,
                    color: t.ink,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
                IconButton(
                  tooltip: isListening
                      ? (session.mode == TasmeeMode.verseByVerse
                            ? (isAr ? 'إنهاء الآية' : 'Finish verse')
                            : (isAr ? 'إيقاف مؤقت' : 'Pause'))
                      : (isAr ? 'متابعة' : 'Resume'),
                  onPressed: isFinishing ? null : onToggleListen,
                  icon: Icon(
                    isListening
                        ? (session.mode == TasmeeMode.verseByVerse
                              ? Icons.check_circle_outline_rounded
                              : Icons.pause_circle_outline_rounded)
                        : Icons.play_circle_outline_rounded,
                    size: 22,
                    color: t.goldText,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
                const Spacer(),
                FilledButton.icon(
                  key: const ValueKey('mushaf-tasmee-stop'),
                  onPressed: isFinishing ? null : onStopAndSave,
                  style: FilledButton.styleFrom(
                    backgroundColor: c.wrong,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    minimumSize: const Size(0, 36),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  icon: isFinishing
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.stop_rounded, size: 18),
                  label: Text(
                    isAr ? 'إيقاف التسميع' : 'Stop Tasmee',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniSpectrumBars extends StatelessWidget {
  const _MiniSpectrumBars({
    required this.bands,
    required this.active,
    required this.color,
  });

  final ValueNotifier<List<double>> bands;
  final bool active;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<double>>(
      valueListenable: bands,
      builder: (context, levels, _) {
        return SizedBox(
          width: 34,
          height: 20,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: List.generate(6, (i) {
              final idx = (i * 3).clamp(0, levels.length - 1);
              final v = active ? levels[idx].clamp(0.0, 1.0) : 0.0;
              final h = 4.0 + v * 15.0;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 70),
                width: 3.5,
                height: h,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: active ? 0.9 : 0.35),
                  borderRadius: BorderRadius.circular(2),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
