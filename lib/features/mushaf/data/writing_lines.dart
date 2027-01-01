import 'dart:math' as math;
import 'dart:ui';

import 'page_ink.dart';

/// What is in the place of a page's hidden words.
enum HiddenPlace {
  /// Nothing at all.
  blank,

  /// One faint line for each row of the text, broken at the verse markers.
  lines,

  /// The text itself, very faint, to write over.
  faint,
}

/// How strong the ink of [HiddenPlace.faint] is.
const faintInk = 0.2;

/// How far below the middle of its row's markers a writing line runs, in
/// line pitches; and how far these are below the row's own middle, on a page
/// that has none.
const _drop = 0.12, _markerDrop = 0.075;

/// A line to write on: its row (a line of the page, or on an opening page
/// the row's number) and its ends, right to left, in edition units.
typedef WritingLine = ({int row, Offset from, Offset to});

/// The lines to write a page's hidden words on: one for each row of text,
/// as wide as the row, broken at the verse-end markers and at the words
/// still shown. A row with no hidden word (a surah's header, its basmala)
/// has none.
///
/// [centres] are the middles of the page's lines, [pitch] apart. An opening
/// page ([InkLines.whole]) is off that grid: its rows are found from its
/// words. [hidden] says which of [units] are, and [cues] holds what is left
/// of those that keep a cue. [markers] are the verse-end markers' boxes.
/// [ink], once it is read, says where each word is printed: a few words' boxes
/// take in a neighbour, or miss a letter of their own.
List<WritingLine> writingLines({
  required List<InkUnit> units,
  required bool Function(int unit) hidden,
  required InkLines lines,
  required List<double> centres,
  required double pitch,
  required Iterable<Rect> markers,
  Iterable<Rect> cues = const [],
  bool regularGrid = false,
  PageInk? ink,
}) {
  final boxes = [
    for (final (i, u) in units.indexed)
      for (final r in u.rects) (r, hidden(i)),
  ];
  if (!boxes.any((e) => e.$2)) return const [];

  // Each piece's row, and the rows' middles.
  final rowMiddles = lines.whole
      ? _rowsOf([for (final (r, _) in boxes) r], pitch)
      : centres;
  // An opening page's rows are closer than its page's grid.
  final apart = lines.whole && rowMiddles.length > 1
      ? (rowMiddles.last - rowMiddles.first) / (rowMiddles.length - 1)
      : pitch;
  int rowOf(Rect r) {
    if (!lines.whole) return lines.lineOf(r.center.dy);
    var best = 0;
    for (var i = 1; i < rowMiddles.length; i++) {
      if ((rowMiddles[i] - r.center.dy).abs() <
          (rowMiddles[best] - r.center.dy).abs()) {
        best = i;
      }
    }
    return best;
  }

  // The letters of each word on each row, by the outlines; a speck is none.
  // An image's ink holds the signs of the page's divisions too, coloured or
  // in its margin, with the word beside them: there the boxes say.
  final letters = <(int, int), Rect>{};
  final amount = <(int, int), double>{};
  if (ink != null && !lines.whole) {
    for (final p in ink.parts) {
      if (p.contour == null || p.unit < 0 || !_isLetter(p.bounds, pitch)) {
        continue;
      }
      final at = (p.unit, p.line);
      letters[at] = letters[at]?.expandToInclude(p.inkBounds) ?? p.inkBounds;
      amount[at] = (amount[at] ?? 0) + p.bounds.width * p.bounds.height;
    }
    // A word is on one row: a high mark of it can reach the one above (the
    // basmala's, Warsh page 604). A verse is on the rows its boxes cover.
    letters.removeWhere((at, _) {
      final (unit, row) = at;
      if (units[unit].word > 0) {
        return amount.entries.any(
          (e) => e.key.$1 == unit && e.key.$2 != row && e.value > amount[at]!,
        );
      }
      final y = rowMiddles[row];
      return !units[unit].rects.any((r) => r.top < y && y < r.bottom);
    });
  }
  final inked = {for (final (unit, _) in letters.keys) unit};
  final all = <({int unit, int row, Rect at, bool hidden})>[
    for (final MapEntry(key: (unit, row), value: r) in letters.entries)
      (unit: unit, row: row, at: r, hidden: hidden(unit)),
    for (final (i, u) in units.indexed)
      for (final r in u.rects)
        if (!inked.contains(i) ||
            (regularGrid && u.word > 0 && !letters.containsKey((i, rowOf(r)))))
          (unit: i, row: rowOf(r), at: r, hidden: hidden(i)),
  ];

  // Beside a word shown a line ends at its letters, on an image too: a few
  // boxes there are beside the word (Shamarly, page 42).
  var words = all;
  if (ink != null && letters.isEmpty) {
    final biggest = <int, InkPart>{};
    for (final p in ink.parts) {
      if (p.unit < 0 ||
          units[p.unit].word == 0 ||
          !_isLetter(p.bounds, pitch)) {
        continue;
      }
      final b = biggest[p.unit];
      if (b == null || p.bounds.longestSide > b.bounds.longestSide) {
        biggest[p.unit] = p;
      }
    }
    final on = {
      for (final MapEntry(key: unit, value: p) in biggest.entries)
        unit: (
          unit: unit,
          row: rowOf(p.bounds),
          at: p.bounds,
          hidden: hidden(unit),
        ),
    };
    for (final p in ink.parts) {
      final w = on[p.unit];
      if (w == null ||
          !_isLetter(p.bounds, pitch) ||
          rowOf(p.bounds) != w.row) {
        continue;
      }
      on[p.unit] = (
        unit: p.unit,
        row: w.row,
        at: w.at.expandToInclude(p.bounds),
        hidden: w.hidden,
      );
    }
    words = [
      ...on.values,
      for (final (i, u) in units.indexed)
        if (!on.containsKey(i))
          for (final r in u.rects)
            (unit: i, row: rowOf(r), at: r, hidden: hidden(i)),
    ];
  }

  final rows = <int, Rect>{};
  void widen(int row, Rect r) => rows[row] = rows[row]?.expandToInclude(r) ?? r;
  for (final w in all) {
    widen(w.row, w.at);
  }
  // A marker at the end of a row is part of it, but never makes one.
  for (final m in markers) {
    final row = rowOf(m);
    if (rows.containsKey(row)) widen(row, m);
  }
  // Rows that fill the text block share its edges.
  final left = rows.values.map((r) => r.left).reduce(math.min);
  final right = rows.values.map((r) => r.right).reduce(math.max);
  final near = lines.whole ? 0.0 : pitch * 0.6;

  // A row can be off the page's even grid (after a surah's header): its
  // markers say where it is printed; a row without any is between those
  // above and below it that have.
  final printed = <int, List<double>>{};
  for (final m in markers) {
    final row = rowOf(m);
    (printed[row] ??= []).add(m.center.dy - rowMiddles[row]);
  }
  final known = printed.keys.toList()..sort();
  double mean(int r) =>
      printed[r]!.reduce((a, b) => a + b) / printed[r]!.length;
  // A marker printed off its row on an image (Shamarly pages 2 and 29) is not
  // the row's height: the rows beside it say so. An outlined page's markers
  // are on their rows, and a row under a header can be alone in its height.
  double at(int row) {
    final own = mean(row);
    if (letters.isNotEmpty) return own;
    final i = known.indexOf(row);
    final from = math.max(0, math.min(i - 1, known.length - 3));
    final beside = [for (final r in known.skip(from).take(3)) mean(r)]..sort();
    if (beside.length < 3) return own;
    return (own - beside[1]).abs() > apart * 0.1 ? beside[1] : own;
  }

  // On the regular SVG grid, an unusually high marker must not pull its
  // row (and the rows interpolated around it) away from the writing grid.
  final gridOffsets = regularGrid && !lines.whole
      ? ([for (final row in known) mean(row)]..sort())
      : const <double>[];
  double offset(int row) {
    if (gridOffsets.isNotEmpty) return gridOffsets[gridOffsets.length ~/ 2];
    if (known.isEmpty) return apart * _markerDrop;
    final above = known.lastWhere((r) => r <= row, orElse: () => known.first);
    final below = known.firstWhere((r) => r >= row, orElse: () => known.last);
    if (above >= below) return at(above == row ? row : below);
    return at(above) +
        (at(below) - at(above)) * (row - above) / (below - above);
  }

  // A marker with the ring the page prints for it, which its stored middle
  // can be off: the line keeps clear of both.
  Rect ringed(Rect m) => (ink?.rings ?? const <Rect>[])
      .where((r) => (r.center - m.center).distance < m.width * 0.3)
      .fold(m, (at, r) => at.expandToInclude(r));

  final out = <WritingLine>[];
  for (final row in rows.keys.toList()..sort()) {
    if (!all.any((w) => w.hidden && w.row == row)) continue;
    final extent = rows[row]!;
    final y = rowMiddles[row] + offset(row) + apart * _drop;
    final first = out.length;
    // What of each word's ink is at the line's height: small letters as well,
    // which its extent above does not have.
    final crossing = <int, List<(double, double)>>{};
    for (final p in ink?.parts ?? const <InkPart>[]) {
      if (p.unit < 0 || p.bounds.longestSide < pitch * 0.1) continue;
      if (p.across(y - apart * 0.1, y + apart * 0.1) case final ends?) {
        (crossing[p.unit] ??= []).add(ends);
      }
    }
    final here = [
      for (final w in words)
        if (w.row == row)
          (
            at: [if (units[w.unit].word > 0) ...?crossing[w.unit]]
                .fold(w.at, (r, e) {
                  return Rect.fromLTRB(
                    math.min(r.left, e.$1),
                    r.top,
                    math.max(r.right, e.$2),
                    r.bottom,
                  );
                }),
            hidden: w.hidden,
          ),
    ];
    final gaps = <(double, double)>[
      for (final m in markers)
        if (rowOf(m) == row)
          if (ringed(m) case final r)
            (r.left - pitch * 0.1, r.right + pitch * 0.1),
      for (final w in here)
        if (!w.hidden) (w.at.left, w.at.right),
      for (final MapEntry(key: unit, value: ends) in crossing.entries)
        if (!hidden(unit))
          for (final (l, r) in ends) (l - pitch * 0.03, r + pitch * 0.03),
      for (final r in cues)
        if (rowOf(r) == row) (r.left - pitch * 0.05, r.right),
      // What stays beside the text: a scan's quarter mark, half of it in the
      // margin (Shamarly, page 143).
      for (final p in ink?.parts ?? const <InkPart>[])
        if (p.unit == InkPart.fixed)
          if (p.across(y - apart * 0.1, y + apart * 0.1) case (
            final l,
            final r,
          ))
            (l - pitch * 0.05, r + pitch * 0.05),
    ]..sort((a, b) => b.$2.compareTo(a.$2));
    // A row can begin or end with letters too small for its extent: «ءَا»
    // after a quarter's mark (al-Susi, 67:16).
    var (rowLeft, rowRight) = (extent.left, extent.right);
    if (letters.isNotEmpty) {
      for (final w in here) {
        rowLeft = math.min(rowLeft, w.at.left);
        rowRight = math.max(rowRight, w.at.right);
      }
    }
    final start = right - rowRight <= near ? right : rowRight;
    final end = rowLeft - left <= near ? left : rowLeft;
    void add(double from, double to) {
      // As short as a small word beside a marker (1405, page 596).
      if (from - to < pitch * 0.15) return;
      // Between two words shown there is nothing to write.
      final writes = here.any(
        (w) =>
            w.hidden &&
            math.min(w.at.right, from) - math.max(w.at.left, to) > pitch * 0.1,
      );
      if (writes) out.add((row: row, from: Offset(from, y), to: Offset(to, y)));
    }

    var at = start;
    for (final (l, r) in gaps) {
      if (r < at) add(at, math.max(r, end));
      at = math.min(at, l);
    }
    add(at, end);
    if (ink == null) continue;

    // A small word between two shown whose letters reach over it, as «ما»
    // after a long tail: its line goes as far as their ink at its height.
    final top = y - apart * 0.2, bottom = y + apart * 0.12;
    for (final w in here) {
      if (!w.hidden) continue;
      if (out
          .skip(first)
          .any(
            (l) =>
                math.min(l.from.dx, w.at.right) - math.max(l.to.dx, w.at.left) >
                0,
          )) {
        continue;
      }
      // Clear of the ink around, or, over the deep tail of the word before
      // it (15:55 in the Shamarly), in the tail's hollow.
      for (final hollow in [false, true]) {
        var parts = [(w.at.left, w.at.right)];
        for (final (l, r) in [
          for (final m in markers)
            if (rowOf(m) == row)
              if (ringed(m) case final r)
                (r.left - pitch * 0.1, r.right + pitch * 0.1),
          for (final p in ink.parts)
            if (p.unit >= 0 && !hidden(p.unit))
              if (hollow) ...[
                for (var k = -2; k <= 2; k++)
                  for (final (l, r) in p.crossedAt(y + apart * 0.02 * k))
                    (l - pitch * 0.03, r + pitch * 0.03),
              ] else if (p.across(top, bottom) case (final l, final r))
                (l - pitch * 0.03, r + pitch * 0.03),
          for (final r in cues)
            if (rowOf(r) == row) (r.left - pitch * 0.05, r.right),
        ]) {
          parts = [
            for (final (a, b) in parts) ...[
              if (a < math.min(b, l)) (a, math.min(b, l)),
              if (math.max(a, r) < b) (math.max(a, r), b),
            ],
          ];
        }
        if (parts.isEmpty) continue;
        final (l, r) = parts.reduce(
          (a, b) => a.$2 - a.$1 >= b.$2 - b.$1 ? a : b,
        );
        // «لو» between two such words has a dash (68:33, Warsh and Qalun).
        if (r - l > pitch * 0.04) {
          out.add((row: row, from: Offset(r, y), to: Offset(l, y)));
          break;
        }
      }
    }
  }
  return out;
}

/// Whether ink of this size is a letter's: not a speck, nor the thin line over
/// the words of a prostration, which goes with one word and is over others.
bool _isLetter(Rect b, double pitch) =>
    b.longestSide >= pitch * 0.2 &&
    // Or the thin line a tajweed print draws under a verse (Hisham, 55:12):
    // wider than half a line and under a fifth of one high.
    !(b.width > pitch * 0.5 && b.height < pitch * 0.2);

/// The middles of the rows of [rects] on a page without a line grid, top to
/// bottom. They are printed evenly, while the middle of a row's words moves
/// with the marks it happens to have: so they are put on the even steps that
/// fit them best.
List<double> _rowsOf(List<Rect> rects, double pitch) {
  final middles = [for (final r in rects) r.center.dy]..sort();
  final rows = <List<double>>[];
  for (final y in middles) {
    if (rows.isEmpty || y - rows.last.last > pitch * 0.3) {
      rows.add([y]);
    } else {
      rows.last.add(y);
    }
  }
  final found = [for (final r in rows) r[r.length ~/ 2]];
  if (found.length < 3) return found;
  final steps = [
    for (var i = 0; i < found.length; i++)
      for (var j = i + 1; j < found.length; j++)
        (found[j] - found[i]) / (j - i),
  ]..sort();
  final step = steps[steps.length ~/ 2];
  final starts = [for (final (i, y) in found.indexed) y - step * i]..sort();
  final start = starts[starts.length ~/ 2];
  return [for (var i = 0; i < found.length; i++) start + step * i];
}
