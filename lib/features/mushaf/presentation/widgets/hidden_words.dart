import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';

import '../../../hifz/domain/memorize_session.dart';
import '../../data/ink_cue.dart';
import '../../data/page_ink.dart';
import '../../data/writing_lines.dart';
import 'page_interaction.dart';
import 'mushaf_page.dart' show VerseKey;

/// How a page's layout places its lines, for erasing hidden words from its
/// ink: the edition units of one line drawn where that line is drawn.
abstract interface class LinePlaces {
  /// Pixels to an edition unit (the smaller of the two directions).
  double get pixels;

  /// The band of line [j], as wide as the page (edition units).
  Rect bandOf(int j);

  /// Where [p] (edition units) is on screen, as line [line] is placed.
  Offset toScreen(Offset p, {int? line});

  /// Runs [draw] in edition units, placed as line [j] is, unclipped.
  void atLine(Canvas canvas, int j, void Function(Canvas) draw);
}

/// How one unit of a page's text is drawn.
enum UnitState { shown, hidden, cue }

/// The units of a page's text: its words, and the lines ([pieces]) of each
/// verse that has no word boxes.
List<InkUnit> inkUnitsOf(
  Map<MemoWord, List<Rect>> words,
  Iterable<(VerseKey, Rect)> pieces,
) {
  final withWords = {for (final (s, a, _) in words.keys) (surah: s, ayah: a)};
  return [
    for (final MapEntry(key: (s, a, w), value: rects) in words.entries)
      if (rects.isNotEmpty) (surah: s, ayah: a, word: w, rects: rects),
    for (final (v, r) in pieces)
      if (!withWords.contains(v))
        (surah: v.surah, ayah: v.ayah, word: 0, rects: [r]),
  ];
}

/// What [x] does to each of [units]; null when it hides none of them.
List<UnitState>? unitStates(PageInteraction x, List<InkUnit> units) {
  if (x.hidden == null && x.coveredWords.isEmpty) return null;
  // The verses of a test shown word by word, against those (without word
  // boxes in this edition) shown line by line.
  final byWord = <VerseKey>{};
  for (final u in units) {
    final v = (surah: u.surah, ayah: u.ayah);
    if (x.revealedWords[v]?.contains(u.rects.first) ?? false) byWord.add(v);
  }
  var any = false;
  final out = [
    for (final u in units)
      () {
        final v = (surah: u.surah, ayah: u.ayah);
        final word = (u.surah, u.ayah, u.word);
        final UnitState state;
        if (x.coveredWords.contains(word)) {
          state = x.cueWords.contains(word) ? UnitState.cue : UnitState.hidden;
        } else if (x.hidden?.contains(v) ?? false) {
          final shown = x.revealedWords[v] ?? const <Rect>[];
          state =
              (byWord.contains(v)
                  ? shown.contains(u.rects.first)
                  : shown.any((r) => r.contains(u.rects.first.center)))
              ? UnitState.shown
              : UnitState.hidden;
        } else {
          state = UnitState.shown;
        }
        any = any || state != UnitState.shown;
        return state;
      }(),
  ];
  return any ? out : null;
}

/// The ink of a first word left as its cue: the pieces that stay [whole], and
/// those [cut] at [edge] (their left goes).
class CueInk {
  const CueInk(this.edge, this.whole, [this.cut = const {}]);

  final double edge;
  final Set<InkPart> whole, cut;

  /// Where this ink stands: as wide as all of it, as high as its letter (the
  /// marks of a word can reach towards the next line). [box], the word's own,
  /// stands for it when there is none.
  Rect boundsOr(Rect box) {
    final all = [...whole, ...cut];
    if (all.isEmpty) return cueRect([box]);
    final letter = all.reduce(
      (a, b) => a.bounds.longestSide >= b.bounds.longestSide ? a : b,
    );
    var left = double.infinity, right = double.negativeInfinity;
    for (final p in whole) {
      left = math.min(left, p.bounds.left);
      right = math.max(right, p.bounds.right);
    }
    for (final p in cut) {
      left = math.min(left, math.max(p.bounds.left, edge));
      right = math.max(right, p.bounds.right);
    }
    return Rect.fromLTRB(left, letter.bounds.top, right, letter.bounds.bottom);
  }
}

/// One place on the page where a piece of ink is drawn.
class _Place {
  _Place(
    this.part,
    this.places,
    this.line,
    this.bounds,
    this.clip, {
    this.own = false,
  }) : on = _onScreen(places, line, clip?.intersect(bounds) ?? bounds);

  final InkPart part;
  final LinePlaces places;
  final int line;

  /// Around it (edition units), and what is drawn of it on [line].
  final Rect bounds;
  final Rect? clip;

  /// Whether this is its own line, not one it reaches into.
  final bool own;

  /// On screen.
  final Rect on;

  static Rect _onScreen(LinePlaces places, int line, Rect r) => Rect.fromPoints(
    places.toScreen(r.topLeft, line: line),
    places.toScreen(r.bottomRight, line: line),
  );

  void box(Canvas canvas, Paint paint) => canvas.drawRect(on, paint);

  void ink(Canvas canvas, Paint paint, double by, {bool tips = true}) =>
      places.atLine(canvas, line, (c) {
        if (clip case final r?) {
          c
            ..save()
            ..clipRect(r);
        }
        part.draw(c, paint, by, tips: tips);
        if (clip != null) c.restore();
      });
}

/// The hidden words of a page as one picture that erases them from the ink
/// it is drawn over (in a layer of its own). Made when what is hidden
/// changes, not every frame.
class HiddenWordsMask {
  ui.Picture? _picture;
  (Object, List<UnitState>, PageInk?)? _key;

  void dispose() {
    _picture?.dispose();
    _picture = null;
    _key = null;
  }

  /// Erases, in [canvas]'s layer, what [states] hides. [place] says when
  /// the layout is another. Without [ink] (still being read, a moment) the
  /// words' boxes and the marks known to cross lines stand for it. [left]
  /// is how much of the hidden ink stays: none, or [faintInk].
  void erase(
    Canvas canvas, {
    required Object place,
    required LinePlaces places,
    required InkLines lines,
    required List<InkUnit> units,
    required List<UnitState> states,
    required PageInk? ink,
    double left = 0,
  }) {
    place = (place, left);
    final key = _key;
    if (_picture == null ||
        key == null ||
        key.$1 != place ||
        !identical(key.$3, ink) ||
        !listEquals(key.$2, states)) {
      _picture?.dispose();
      final recorder = ui.PictureRecorder();
      _paint(Canvas(recorder), places, lines, units, states, ink, left);
      _picture = recorder.endRecording();
      _key = (place, states, ink);
    }
    canvas.drawPicture(_picture!);
  }

  static void _paint(
    Canvas canvas,
    LinePlaces places,
    InkLines lines,
    List<InkUnit> units,
    List<UnitState> states,
    PageInk? ink,
    double left,
  ) {
    // The antialiased rim of a mark: about a pixel; and what its outline,
    // drawn as chords, leaves of its curves.
    final rim = 1.1 / places.pixels + 0.3;
    final solid = Paint();
    final clear = Paint()..blendMode = BlendMode.clear;
    final hiding = <int>{
      if (!lines.whole)
        for (final (i, u) in units.indexed)
          if (states[i] != UnitState.shown)
            for (final r in u.rects) lines.lineOf(r.center.dy),
    };
    // And the lines next to them: specks of their ink reach there.
    final covered = {
      for (var j = 0; j < lines.tops.length; j++)
        if (hiding.any((h) => (h - j).abs() <= 1)) j,
    };
    canvas.saveLayer(
      null,
      Paint()
        ..blendMode = BlendMode.dstOut
        ..color = Color.from(alpha: 1 - left, red: 0, green: 0, blue: 0),
    );
    // These lines whole: nothing on them is left, whether or not a word is
    // known to own it, but what is put back below.
    for (final j in covered) {
      final b = places.bandOf(j);
      places.atLine(
        canvas,
        j,
        (c) => c.drawRect(
          Rect.fromLTRB(b.left, b.top - rim, b.right, b.bottom + rim),
          solid,
        ),
      );
    }
    final parts =
        ink?.parts ??
        [
          for (final (i, u) in units.indexed)
            for (final r in u.rects) _box(i, lines, r),
          for (final (line, r) in lines.overflow)
            if (covered.contains(line)) _box(_nearest(r, units), lines, r),
        ];
    // What is left of a first word as its cue.
    final cues = <int, CueInk>{
      for (final (i, u) in units.indexed)
        if (states[i] == UnitState.cue) i: cueInk(i, u, lines, ink),
    };
    // Where each piece of ink is drawn: on its line; and, cut between two
    // lines or in the box of a mark of another one, there too, clipped (with
    // specks of it left where it is clipped away).
    // [grow] is what is taken round it; [share], the only part of it meant.
    Iterable<_Place> placesOf(InkPart p, double grow, {Rect? share}) sync* {
      final box = p.bounds.inflate(rim);
      yield _Place(p, places, p.line, box, share, own: true);
      if (lines.whole) return;
      // Held whole with its own line: no other's band draws it.
      final held =
          grow == 0 &&
          lines.overflow.any(
            (o) => o.$1 == p.line && _holds(o.$2.inflate(0.5), p.bounds),
          );
      for (var j = 0; j < lines.tops.length; j++) {
        if (j == p.line) continue;
        for (final b in [
          if (!held) places.bandOf(j).inflate(grow),
          for (final (line, r) in lines.overflow)
            if (line == j) r.inflate(grow),
        ]) {
          final at = share == null ? b : b.intersect(share);
          if (at.overlaps(box)) yield _Place(p, places, j, box, at);
        }
      }
    }

    final hidden = <_Place>[], shown = <_Place>[];
    for (final p in parts) {
      // The artwork has outlines of a single point, which draw nothing.
      if (p.bounds.longestSide < 0.2) continue;
      if (ink != null && p.unit >= 0 && lines.isOverline(p.bounds)) {
        for (final (stays, share) in overline(
          p,
          lines,
          ink,
          (i) => states[i] == UnitState.shown,
        )) {
          stays
              ? shown.addAll(placesOf(p, 0, share: share))
              : hidden.addAll(placesOf(p, rim, share: share));
        }
        continue;
      }
      final state = p.unit < 0 ? UnitState.shown : states[p.unit];
      final cue = cues[p.unit];
      if (state == UnitState.shown || (cue?.whole.contains(p) ?? false)) {
        shown.addAll(placesOf(p, 0));
      } else if (cue != null &&
          (cue.cut.contains(p) || ink == null) &&
          p.bounds.right > cue.edge) {
        // A letter joined to the next ones: its share of them.
        const far = 1e5;
        final edge = cue.edge;
        shown.addAll(
          placesOf(p, 0, share: Rect.fromLTRB(edge, -far, far, far)),
        );
        hidden.addAll(
          placesOf(p, rim, share: Rect.fromLTRB(-far, -far, edge, far)),
        );
      } else {
        hidden.addAll(placesOf(p, rim));
      }
    }
    // Only what is over or beside hidden words was taken with them.
    shown.removeWhere(
      (s) => !lines.whole && !covered.any((j) => (j - s.line).abs() <= 1),
    );

    // The boxes of the hidden ink, so nothing of an edge is left; then those
    // of the ink shown, back; then the hidden ink that lies among it.
    for (final h in hidden) {
      h.box(canvas, solid);
    }
    for (final s in shown) {
      if (s.own) s.box(canvas, clear);
    }
    final among = [
      for (final h in hidden)
        if (shown.any((s) => s.own && s.on.overlaps(h.on))) h,
    ];
    for (final h in among) {
      // Of a clipped one all: its specks can be anywhere in it.
      h.own ? h.ink(canvas, solid, rim) : h.box(canvas, solid);
    }
    // Where a hidden letter crosses a shown one, the ink is the shown one's.
    if (ink != null) {
      for (final s in shown) {
        if (among.any((h) => h.on.overlaps(s.on))) {
          // Not past its tips, where a hidden mark can begin.
          s.ink(canvas, clear, rim * 0.3, tips: false);
        }
      }
    }
    canvas.restore();
  }

  /// The line [p] printed over the words of a prostration, cut where a word
  /// that is [shown] whole is beside one that is not, and whether each part
  /// stays: over a word shown it does, over a hidden one (or one with only its
  /// cue left) it goes. A word it covers less than half of has no part of it,
  /// which would be a dash (the «لَا» of 84:21).
  static List<(bool, Rect)> overline(
    InkPart p,
    InkLines lines,
    PageInk ink,
    bool Function(int unit) shown,
  ) {
    final line = p.bounds, high = lines.height;
    final words = <int, Rect>{};
    for (final q in ink.parts) {
      final b = q.bounds;
      final under = b.center.dy - line.bottom;
      if (q.unit < 0 ||
          under <= 0 ||
          under > high * 0.75 ||
          b.height < high * 0.1 ||
          b.longestSide < high / 4) {
        continue;
      }
      words[q.unit] = words[q.unit]?.expandToInclude(b) ?? b;
    }
    words.removeWhere((_, w) {
      final over = math.min(w.right, line.right) - math.max(w.left, line.left);
      return over < math.min(w.width, line.width) * 0.5;
    });
    final row = words.entries.toList()
      ..sort((a, b) => b.value.center.dx.compareTo(a.value.center.dx));
    const far = 1e5;
    final parts = <(bool, Rect)>[];
    var right = far;
    for (final (k, MapEntry(key: unit, value: w)) in row.indexed) {
      final left = k + 1 < row.length
          ? (w.left + row[k + 1].value.right) / 2
          : -far;
      final stays = shown(unit);
      final from = parts.isNotEmpty && parts.last.$1 == stays
          ? parts.removeLast().$2.right
          : right;
      parts.add((stays, Rect.fromLTRB(left, -far, from, far)));
      right = left;
    }
    return parts.isNotEmpty
        ? parts
        : [(shown(p.unit), const Rect.fromLTRB(-far, -far, far, far))];
  }

  /// What stays of [u], the first word of its verse and the [i]th unit: its
  /// first joined piece of letters with that piece's own marks, and nothing of
  /// the next one. A long piece is cut where [cueRect] ends; then those of its
  /// marks stay, whole, whose middle is before the cut. Without [ink] the
  /// word's box stands for its letters. (A ۞ before it stays with it.)
  static CueInk cueInk(int i, InkUnit u, InkLines lines, PageInk? ink) {
    final cue = ink?.cues[i];
    if (cue == null) {
      final first = u.rects.reduce((a, b) => a.right >= b.right ? a : b);
      final edge = cueRect([first]).left;
      return CueInk(edge, {
        for (final p in ink?.parts ?? const <InkPart>[])
          if (p.unit == i && p.bounds.left >= edge) p,
      });
    }
    final letter = cue.letter.first.bounds;
    final all = letterPieces([
      for (final (k, p) in ink!.parts.indexed)
        if (p.unit == i && !lines.isOverline(p.bounds)) (k, p),
    ], lines);
    final others = [
      for (final k in all)
        if (!cue.letter.contains(ink.parts[k])) ink.parts[k].bounds,
    ].where((b) => !_holds(letter, b));
    final edge = cueRect([others.fold(letter, (a, b) => a.expandToInclude(b))])
        .left;
    // Of «هَٰذَا» the first piece leaves an alif only: cut too.
    double boxesOf(Iterable<InkPart> of) => [
      for (final p in of)
        if (p.unit == i && p.bounds.height >= lines.height * 0.1)
          p.bounds.width * p.bounds.height,
    ].fold(0, (a, b) => a + b);
    final most =
        boxesOf([...cue.letter, for (final m in cue.marks) ...m]) >
        boxesOf(ink.parts) * 0.75;
    // Of the alif of «أَمۡ» the cut leaves a hair, no letter to know: it stays,
    // and without its marks when they are most of the word.
    final hair = letter.right - edge < lines.height * 0.05;
    final fits =
        letter.left >= edge ||
        !cue.alone &&
            !most &&
            others.isNotEmpty &&
            letter.width <= lines.height * 0.5 ||
        hair;
    return CueInk(
      edge,
      {
        if (fits) ...cue.letter,
        for (final mark in cue.marks)
          if (!(hair && most) && (fits || mark.first.bounds.center.dx >= edge))
            ...mark,
      },
      {if (!fits) ...cue.letter},
    );
  }

  static bool _holds(Rect r, Rect b) =>
      r.left <= b.left &&
      r.top <= b.top &&
      r.right >= b.right &&
      r.bottom >= b.bottom;

  static InkPart _box(int unit, InkLines lines, Rect r) => InkPart(
    unit,
    lines.lineOfMark(r),
    r,
    runs: Float32List.fromList([r.left, r.top, r.right, r.bottom]),
  );

  static int _nearest(Rect r, List<InkUnit> units) {
    var best = InkPart.fixed;
    var least = double.infinity;
    for (final (i, u) in units.indexed) {
      for (final b in u.rects) {
        final d = (b.center - r.center).distanceSquared;
        if (d < least) {
          least = d;
          best = i;
        }
      }
    }
    return best;
  }
}

/// The writing lines of a page as they were last worked out: a rebuild that
/// changes neither what is hidden nor the page's ink ([of]) takes them again.
class WritingLinesMemo {
  Object? _of;
  List<UnitState> _states = const [];
  List<WritingLine> _lines = const [];

  List<WritingLine> call(
    Object of,
    List<UnitState> states,
    List<WritingLine> Function() work,
  ) {
    if (_of != of || !listEquals(_states, states)) {
      _lines = work();
      _of = of;
      _states = states;
    }
    return _lines;
  }
}

/// [writingLines] for the words [states] hides.
List<WritingLine> writingLinesOn({
  required List<InkUnit> units,
  required List<UnitState> states,
  required InkLines lines,
  required List<double> centres,
  required double pitch,
  required Iterable<Rect> markers,
  PageInk? ink,
  bool regularGrid = false,
}) => writingLines(
  ink: ink,
  regularGrid: regularGrid,
  units: units,
  hidden: (i) => states[i] != UnitState.shown,
  lines: lines,
  centres: centres,
  pitch: pitch,
  markers: markers,
  cues: [
    for (final (i, u) in units.indexed)
      if (states[i] == UnitState.cue)
        HiddenWordsMask.cueInk(
          i,
          u,
          lines,
          ink,
        ).boundsOr(u.rects.reduce((a, b) => a.right >= b.right ? a : b)),
  ],
);

/// Draws writing lines, their ends on screen.
void paintWritingLines(
  Canvas canvas,
  Iterable<(Offset, Offset)> lines,
  Color color,
) {
  final stroke = Paint()
    ..color = color
    ..strokeWidth = 1.2;
  for (final (a, b) in lines) {
    canvas.drawLine(a, b, stroke);
  }
}
