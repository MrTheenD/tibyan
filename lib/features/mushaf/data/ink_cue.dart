import 'dart:math' as math;
import 'dart:ui';

import 'ink_cues.dart';
import 'page_ink.dart';

/// The ink a first word's cue shows: its first joined piece of letters, and
/// the marks that are that piece's own. Each is its outline and, of a drawn
/// page, the holes in it, which are outlines too.
class InkCue {
  const InkCue(this.letter, this.marks, {required this.alone});

  final List<InkPart> letter;
  final List<List<InkPart>> marks;

  /// Whether the whole word is that one piece: all of it is never shown.
  final bool alone;
}

/// The cue of the first word of each verse, by its unit. A mark goes with the
/// letters nearest it; where the word's text says otherwise, as [inkCues]
/// has it for [page] (edition/page) and the very [owners] it was made for, or
/// [packCues], those of the riwaya's pack, for a page the app has none for.
Map<int, InkCue> inkCuesOf(
  List<InkUnit> units,
  List<InkPart> parts,
  InkLines lines, {
  String page = '',
  String owners = '',
  String? packCues,
}) {
  final of = <int, List<int>>{};
  for (final (i, p) in parts.indexed) {
    if (p.unit >= 0 && units[p.unit].word == 1 && p.bounds.longestSide >= 0.2) {
      (of[p.unit] ??= []).add(i);
    }
  }
  final fixes = <int, (bool, List<int>)>{};
  if ((inkCues[page] ?? packCues)?.split(' ') case final f?
      when f.first == owners) {
    for (final w in f.skip(1)) {
      final [unit, pieces] = w.split(RegExp('[:!]'));
      fixes[int.parse(unit, radix: 36)] = (
        w.contains('!'),
        [for (final i in pieces.split(',')) int.parse(i, radix: 36)],
      );
    }
  }
  return {
    for (final MapEntry(key: unit, value: own) in of.entries)
      unit: ?_cueOf(own, parts, lines, fixes[unit]),
  };
}

/// [known]: whether the letter's piece is the whole word; its index, then its
/// marks'.
InkCue? _cueOf(
  List<int> own,
  List<InkPart> parts,
  InkLines lines,
  (bool, List<int>)? known,
) {
  final within = holesOf(own, parts, lines);
  List<InkPart> withHoles(int i) => [
    parts[i],
    for (final MapEntry(:key, :value) in within.entries)
      if (value == i) parts[key],
  ];
  final solid = [
    for (final i in own)
      if (!within.containsKey(i) && !lines.isOverline(parts[i].bounds)) i,
  ];
  if (known != null) {
    final (alone, [letter, ...marks]) = known;
    return InkCue(withHoles(letter), [
      for (final i in marks) withHoles(i),
    ], alone: alone);
  }
  final letters = letterPieces([for (final i in solid) (i, parts[i])], lines);
  if (letters.isEmpty) return null;
  double middle(int i) => parts[i].bounds.center.dx;
  final first = letters.reduce((a, b) => middle(a) >= middle(b) ? a : b);
  final points = {for (final i in letters) i: edgePoints(parts[i])};
  double far(int mark, int letter) {
    final b = parts[mark].bounds;
    var least = double.infinity;
    for (final p in points[letter]!) {
      final dx = math.max(0.0, math.max(b.left - p.dx, p.dx - b.right)) * 2;
      final dy = math.max(0.0, math.max(b.top - p.dy, p.dy - b.bottom));
      final d =
          math.sqrt(dx * dx + dy * dy) + 0.15 * (p.dx - b.center.dx).abs();
      if (d < least) least = d;
    }
    return least;
  }

  // What sits over or beside the piece: a mark owned far from it (a speck
  // that fell to it) is no mark of its cue, and would stretch the cue's box.
  final piece = parts[first].bounds, beside = lines.height * 0.25;
  bool over(int i) {
    final b = parts[i].bounds;
    return b.left < piece.right + beside && b.right > piece.left - beside;
  }

  return InkCue(withHoles(first), [
    for (final i in solid)
      if (!letters.contains(i) && over(i))
        if (far(i, first) case final d
            when letters.every((j) => j == first || far(i, j) >= d))
          withHoles(i),
  ], alone: letters.length == 1);
}

/// The outlines among a word's [own] that are the hole of another (a letter's
/// or a mark's), each with that one.
Map<int, int> holesOf(List<int> own, List<InkPart> parts, InkLines lines) {
  final within = <int, int>{};
  for (final i in own) {
    final b = parts[i].bounds;
    if (parts[i].contour == null) continue;
    int? least;
    for (final j in own) {
      final box = parts[j].bounds.inflate(0.1);
      if (i != j &&
          box.contains(b.topLeft) &&
          box.contains(b.bottomRight) &&
          (least == null ||
              parts[j].bounds.longestSide < parts[least].bounds.longestSide) &&
          _inside(parts[i], parts[j])) {
        least = j;
      }
    }
    if (least != null) within[i] = least;
  }
  return within;
}

/// Those of a word's [pieces] that are letters, not marks: big ones on the
/// line of its biggest, and short ones as low as they are, at either end. A
/// slanted stroke that is long and low is a vowel.
Set<int> letterPieces(List<(int, InkPart)> pieces, InkLines lines) {
  if (pieces.isEmpty) return const {};
  final high = lines.height;
  final some = [
    for (final p in pieces)
      if (!isLowStroke(p.$2, high) && !isStar(p.$2, high / 4)) p,
  ];
  if (some.isEmpty) return const {};
  final big = some
      .reduce(
        (a, b) => a.$2.bounds.longestSide >= b.$2.bounds.longestSide ? a : b,
      )
      .$2;
  var size = high / 4;
  if (big.bounds.longestSide < size) size *= 0.7;
  final letters = {
    for (final (i, p) in some)
      if (p.bounds.longestSide >= size && (lines.whole || p.line == big.line))
        i: p.bounds,
  };
  if (letters.isEmpty) return const {};
  final word = letters.values.reduce((a, b) => a.expandToInclude(b));
  return {
    ...letters.keys,
    for (final (i, p) in some)
      if (p.bounds case final b
          when b.longestSide < size &&
              b.width >= size * 0.5 &&
              b.height >= size * 0.6 &&
              b.center.dy > word.center.dy &&
              b.center.dy < word.bottom &&
              (b.right > word.right || b.left < word.left))
        i,
  };
}

/// Whether [p] is a low mark, or a long straight stroke that slants as a
/// vowel does.
bool isLowStroke(InkPart p, double high) {
  final b = p.bounds;
  if (b.height < high * 0.17 && b.width > b.height * 1.15) return true;
  if (b.longestSide > high * 0.45 || b.width <= b.height) return false;
  final points = edgePoints(p);
  var mx = 0.0, my = 0.0;
  for (final q in points) {
    mx += q.dx / points.length;
    my += q.dy / points.length;
  }
  var xx = 0.0, yy = 0.0, xy = 0.0;
  for (final q in points) {
    xx += (q.dx - mx) * (q.dx - mx);
    yy += (q.dy - my) * (q.dy - my);
    xy += (q.dx - mx) * (q.dy - my);
  }
  // How far it spreads along its length and across it.
  final half = math.sqrt((xx - yy) * (xx - yy) / 4 + xy * xy);
  final along = (xx + yy) / 2 + half, across = (xx + yy) / 2 - half;
  return xy < 0 && across < along * 0.05;
}

/// Whether [p] is the ۞ of a page image: smaller than most letters, full of
/// ink for its [size], and inked in its middle, where a short letter is open.
bool isStar(InkPart p, double size) {
  final runs = p.runs, b = p.bounds;
  if (runs == null ||
      b.shortestSide < size * 0.7 ||
      b.longestSide > size * 0.87) {
    return false;
  }
  var ink = 0.0, middle = false;
  for (var i = 0; i < runs.length; i += 4) {
    final r = Rect.fromLTRB(runs[i], runs[i + 1], runs[i + 2], runs[i + 3]);
    ink += r.width * r.height;
    middle |= r.contains(b.center);
  }
  return middle && ink >= b.width * b.height * 0.45;
}

/// Points along the edge of [p], or in its rows of pixels.
List<Offset> edgePoints(InkPart p) {
  final runs = p.runs, contour = p.contour;
  if (runs != null) {
    return [
      for (var i = 0; i < runs.length; i += 4)
        for (var x = runs[i]; x < runs[i + 2]; x += 2)
          Offset(x + 0.5, runs[i + 1] + 0.5),
    ];
  }
  final c = contour?.corners;
  if (c == null || c.isEmpty) {
    final b = p.bounds;
    return [b.topLeft, b.topRight, b.center, b.bottomLeft, b.bottomRight];
  }
  return [
    for (var i = 0; i < c.length; i += 2)
      for (final t in const [0.0, 0.25, 0.5, 0.75])
        Offset(
          c[i] + (c[(i + 2) % c.length] - c[i]) * t,
          c[i + 1] + (c[(i + 3) % c.length] - c[i + 1]) * t,
        ),
  ];
}

/// Whether the outline [p] begins inside the outline [q].
bool _inside(InkPart p, InkPart q) {
  final a = p.contour!.corners, c = q.contour?.corners;
  if (c == null || a.isEmpty) return false;
  final x = a[0], y = a[1];
  var odd = false;
  for (var i = 0, j = c.length - 2; i < c.length; j = i, i += 2) {
    if (c[i + 1] > y != c[j + 1] > y &&
        x < (c[j] - c[i]) * (y - c[i + 1]) / (c[j + 1] - c[i + 1]) + c[i]) {
      odd = !odd;
    }
  }
  return odd;
}
