import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'page_ink.dart' show InkUnit;
import 'svg_contours.dart';

/// Which word each outline of an SVG page belongs to, as
/// tools/build_word_boxes.py shared them when it made the word boxes: the
/// page's own verse outlines say which verse an outline is of (one in none
/// is a surah's header or its basmala), the boxes which of the verse's
/// pieces of joined letters are which word's, and a mark goes with the
/// piece nearest it. The share is right when the outlines of each word give
/// back exactly its box, and that is checked here.

/// [SvgWords.owners] of an outline in no verse.
const noVerse = -1;

/// ۞, which is no word: hidden and shown with the word after it.
const _sign = -1;

class SvgWords {
  const SvgWords(this.owners, this.wrong);

  /// The unit of each outline, or [noVerse].
  final List<int> owners;

  /// Units whose outlines do not give their box.
  final Set<int> wrong;
}

typedef _Verse = ({int surah, int ayah, List<List<Offset>> outline});

/// A run of joined letters on the line: its left and right there, and the
/// outlines in it.
class _Piece {
  _Piece(this.left, this.right, this.parts);
  double left;
  double right;
  final List<int> parts;
}

class _Line {
  _Line(this.at, this.pieces, this.all);
  final int at;
  final List<_Piece> pieces;
  final List<int> all;
}

/// The tolerance of a box: they are kept in tenths.
const _tenth = 0.12;

/// The tool's own figures.
const _merge = 0.3;
const _across = 6.0;

/// Ink outside every verse outline that is not whose [_reaches] says, page by
/// page (edition/page), by its middle; each looked at on the page: true, a
/// mark of the text (a pause sign over the first line, a shadda); false, the
/// header's or the basmala's own (its last kasra, reaching into the text).
const _strays = <String, List<(double, double, bool)>>{
  'warsh/187': [(148.0, 40.85, false)],
  'warsh/396': [(309.5, 329.7, true), (311.05, 329.05, true)],
  'warsh/534': [(119.4, 294.25, true), (121.1, 293.8, true)],
  'warsh/566': [(149.25, 397.05, false)],
  'warsh/600': [(222.9, 189.7, true), (224.45, 189.05, true)],
  'warsh/601': [(228.8, 227.75, true)],
  'warsh/604': [(150.3, 79.9, false)],
  'qalun/50': [(149.1, 81.2, false)],
  'qalun/255': [(157.35, 155.35, false)],
  'qalun/411': [(156.3, 81.2, false)],
  'qalun/415': [(156.35, 81.25, false)],
  'qalun/566': [(149.25, 397.05, false)],
  'qalun/600': [(223.05, 189.7, true), (224.5, 189.0, true)],
  'qalun/604': [(150.2, 80.0, false)],
  'shubah/2': [(200.95, 176.25, true)],
};

/// The editions whose words the app's own table of ink fixes puts right
/// (ink_fixes.dart): it was made for the shares without [_nearest], and is
/// left out on a page whose shares are others.
const _withoutNearest = {'madina1441', 'warsh', 'qalun', 'douri', 'shubah'};

/// Null when the page has no verse outlines or [units] are not its words
/// (a verse without word boxes: its lines, word 0). [page]
/// (edition/page) finds its [_strays].
SvgWords? svgWords(
  String svg,
  List<ContourGeometry> contours,
  List<InkUnit> units, {
  String page = '',
}) {
  final verses = _verseOutlines(svg);
  if (verses.isEmpty || contours.isEmpty) return null;
  final byVerse = <(int, int), List<int>>{};
  for (final (i, u) in units.indexed) {
    if (u.rects.length != 1) return null;
    (byVerse[(u.surah, u.ayah)] ??= []).add(i);
  }
  final bounds = [for (final c in contours) c.bounds];
  final nearest =
      page.isNotEmpty && !_withoutNearest.contains(page.split('/').first);
  final owners = List.filled(contours.length, noVerse);
  final wrong = <int>{};
  for (final MapEntry(key: v, value: lines) in _lines(
    contours,
    bounds,
    verses,
  ).entries) {
    final words = [...?byVerse[v]]
      ..sort((a, b) => units[a].word.compareTo(units[b].word));
    if (words.isEmpty) return null;
    if (units[words.first].word == 0) {
      // A verse without word boxes: its lines.
      for (final line in lines) {
        for (final i in line.all) {
          owners[i] = _onRow(bounds[i], words, units);
        }
      }
      continue;
    }
    final (share, bad) = _share(lines, bounds, [
      for (final w in words) units[w].rects.single,
    ], nearest: nearest);
    _byInk(lines, contours, bounds, share);
    wrong.addAll([for (final k in bad) words[k]]);
    for (final MapEntry(key: i, value: k) in share.entries) {
      owners[i] = words[k];
    }
  }
  _takeStrays(owners, bounds, verses, _strays[page] ?? const []);
  return SvgWords(owners, wrong);
}

/// Which of [rows] (a verse's lines) holds the most of [b], or is nearest.
int _onRow(Rect b, List<int> rows, List<InkUnit> units) {
  double far(int u) {
    final r = units[u].rects.single;
    return math.max(r.top - b.bottom, b.top - r.bottom);
  }

  return rows.reduce((a, o) => far(o) < far(a) ? o : a);
}

/// Gives the text its marks that stand just outside its verse outlines (a
/// fatha or a pause sign over a first line): with the outline nearest them.
void _takeStrays(
  List<int> owners,
  List<Rect> bounds,
  List<_Verse> verses,
  List<(double, double, bool)> known,
) {
  final outside = [
    for (final (i, o) in owners.indexed)
      if (o == noVerse) i,
  ];
  if (outside.isEmpty) return;
  // A page without a header or a basmala.
  final plain = outside.every((i) => bounds[i].longestSide < 12);
  final text = <int>[];
  for (final i in outside) {
    final b = bounds[i];
    final listed = known
        .where(
          (k) =>
              (k.$1 - b.center.dx).abs() < 0.4 &&
              (k.$2 - b.center.dy).abs() < 0.4,
        )
        .firstOrNull;
    if (listed?.$3 ?? plain || b.longestSide < 12 && _reaches(b, verses)) {
      text.add(i);
    }
  }
  // The inside of a sign (its counter) with the sign.
  for (final i in outside) {
    if (text.contains(i) || bounds[i].longestSide >= 12) continue;
    final hole = bounds[i].deflate(0.05);
    if (text.any(
      (t) =>
          bounds[t].contains(hole.topLeft) &&
          bounds[t].contains(hole.bottomRight),
    )) {
      text.add(i);
    }
  }
  for (final i in text) {
    final b = bounds[i];
    var least = double.infinity;
    var best = noVerse;
    for (final (n, o) in owners.indexed) {
      if (o == noVerse || text.contains(n)) continue;
      final r = bounds[n];
      final dx =
          math.max(0.0, math.max(r.left - b.right, b.left - r.right)) * _across;
      final dy = math.max(0.0, math.max(r.top - b.bottom, b.top - r.bottom));
      final d = dx * dx + dy * dy;
      if (d < least) {
        least = d;
        best = o;
      }
    }
    owners[i] = best;
  }
}

/// Whether a corner of [b], or the middle of its top or bottom, is in a
/// verse outline.
bool _reaches(Rect b, List<_Verse> verses) => [
  b.topLeft,
  b.topCenter,
  b.topRight,
  b.bottomLeft,
  b.bottomCenter,
  b.bottomRight,
].any((p) => verses.any((v) => v.outline.any((o) => _inside(p, o))));

/// How much farther a letter beside a mark is than one above or below it.
const _beside = 4.0;

/// Gives each mark to the word whose letters' ink is nearest it. (The boxes
/// were made by the nearest letter's *box*, and the long stroke of a kaf has
/// the next word's marks in its box.)
void _byInk(
  List<_Line> lines,
  List<ContourGeometry> contours,
  List<Rect> bounds,
  Map<int, int> share,
) {
  for (final line in lines) {
    final letters = [
      for (final p in line.pieces)
        for (final i in p.parts) (share[i]!, bounds[i], _dots(contours[i])),
    ];
    final own = {for (final p in line.pieces) ...p.parts};
    if (letters.isEmpty) continue;
    for (final i in line.all) {
      if (own.contains(i)) continue;
      final b = bounds[i];
      final l = b.left + b.width * 0.35, r = b.right - b.width * 0.35;
      var least = double.infinity;
      for (final (k, box, dots) in letters) {
        final far =
            math.max(0.0, math.max(box.left - r, l - box.right)) * _beside;
        if (far * far >= least) continue;
        for (var n = 0; n < dots.length; n += 2) {
          final x = dots[n], y = dots[n + 1];
          final dx = (x < l ? l - x : (x > r ? x - r : 0.0)) * _beside;
          final dy = y < b.top ? b.top - y : (y > b.bottom ? y - b.bottom : 0);
          final d = dx * dx + dy * dy;
          if (d < least) {
            least = d;
            share[i] = k;
          }
        }
      }
    }
  }
}

/// Points along the outline, x then y, at most about a unit apart.
Float64List _dots(ContourGeometry c) {
  final p = c.points;
  final out = <double>[];
  for (var i = 0; i < p.length; i += 2) {
    final j = i + 2 == p.length ? 0 : i + 2;
    final dx = p[j] - p[i], dy = p[j + 1] - p[i + 1];
    final n = math.max(1, math.sqrt(dx * dx + dy * dy).ceil());
    for (var k = 0; k < n; k++) {
      out
        ..add(p[i] + dx * k / n)
        ..add(p[i + 1] + dy * k / n);
    }
  }
  return Float64List.fromList(out);
}

final _outline = RegExp(r'<path\b[^>]*\bclass="ayahPolygon"[^>]*>');
final _number = RegExp(r'-?\d+(?:\.\d+)?');

List<_Verse> _verseOutlines(String svg) => [
  for (final m in _outline.allMatches(svg))
    (
      surah: int.parse(RegExp(r'\ssurah="(\d+)"').firstMatch(m[0]!)![1]!),
      ayah: int.parse(RegExp(r'\sayah="(\d+)"').firstMatch(m[0]!)![1]!),
      outline: [
        for (final part in RegExp(
          r'\sd="([^"]*)"',
        ).firstMatch(m[0]!)![1]!.split('M'))
          if (part.trim().isNotEmpty)
            () {
              final n = [
                for (final x in _number.allMatches(part)) double.parse(x[0]!),
              ];
              return [
                for (var i = 0; i + 1 < n.length; i += 2)
                  Offset(n[i], n[i + 1]),
              ];
            }(),
      ],
    ),
];

bool _inside(Offset p, List<Offset> poly) {
  var hit = false;
  for (var i = 0, j = poly.length - 1; i < poly.length; j = i++) {
    final a = poly[i], b = poly[j];
    if ((a.dy > p.dy) != (b.dy > p.dy) &&
        p.dx < (b.dx - a.dx) * (p.dy - a.dy) / (b.dy - a.dy) + a.dx) {
      hit = !hit;
    }
  }
  return hit;
}

/// Where the row [y] is inside the outline: left, right, left, right.
List<double> _crossings(ContourGeometry c, double y) {
  final p = c.points, xs = <double>[];
  for (var i = 0; i < p.length; i += 2) {
    final j = i + 2 == p.length ? 0 : i + 2;
    final y1 = p[i + 1], y2 = p[j + 1];
    if ((y1 > y) != (y2 > y)) {
      xs.add(p[i] + (y - y1) * (p[j] - p[i]) / (y2 - y1));
    }
  }
  xs.sort();
  if (xs.length.isOdd) xs.removeLast();
  return xs;
}

/// Each verse's outlines, line by line, with its pieces right to left.
Map<(int, int), List<_Line>> _lines(
  List<ContourGeometry> contours,
  List<Rect> bounds,
  List<_Verse> verses,
) {
  final ys = [
    for (final b in bounds)
      if (b.height > 8) b.center.dy,
  ]..sort();
  if (ys.isEmpty) return const {};
  final groups = [
    [ys.first],
  ];
  for (final y in ys.skip(1)) {
    y - groups.last.last < 6 ? groups.last.add(y) : groups.add([y]);
  }
  final found = [
    for (final g in groups)
      if (g.length >= 3)
        (
          y: g.length.isOdd
              ? g[g.length ~/ 2]
              : (g[g.length ~/ 2 - 1] + g[g.length ~/ 2]) / 2,
          n: g.length,
        ),
  ];
  if (found.isEmpty) return const {};
  // A row's tall strokes can part into two groups (a letter's middle high, a
  // tail low, more than 6 apart): centres closer than half the usual step
  // between rows are one line (Hisham, page 91).
  final gaps = [
    for (var i = 1; i < found.length; i++) found[i].y - found[i - 1].y,
  ]..sort();
  final step = gaps[gaps.length ~/ 2];
  final merged = <(double, int)>[];
  for (final f in found) {
    if (merged.isNotEmpty && f.y - merged.last.$1 < step * 0.5) {
      final (y, n) = merged.removeLast();
      final m = n + f.n;
      merged.add(((y * n + f.y * f.n) / m, m));
    } else {
      merged.add((f.y, f.n));
    }
  }
  final centres = [for (final (y, _) in merged) y];
  final onLine = List.generate(centres.length, (_) => <(int, (int, int))>[]);
  for (final (i, b) in bounds.indexed) {
    var line = 0;
    for (var j = 1; j < centres.length; j++) {
      if ((centres[j] - b.center.dy).abs() <
          (centres[line] - b.center.dy).abs()) {
        line = j;
      }
    }
    for (final v in verses) {
      if (!v.outline.any((o) => _inside(b.center, o))) continue;
      onLine[line].add((i, (v.surah, v.ayah)));
      break;
    }
  }
  final out = <(int, int), List<_Line>>{};
  for (final (j, line) in onLine.indexed) {
    final big = [
      for (final (i, _) in line)
        if (bounds[i].height > 8) i,
    ];
    if (big.isEmpty) continue;
    // The row with the most ink.
    var most = -1.0, base = centres[j];
    for (var k = 0; k <= 128; k++) {
      final y = centres[j] - 16 + k * 0.25;
      var ink = 0.0;
      for (final i in big) {
        if (bounds[i].top > y || bounds[i].bottom < y) continue;
        final xs = _crossings(contours[i], y);
        for (var x = 0; x < xs.length; x += 2) {
          ink += xs[x + 1] - xs[x];
        }
      }
      if (ink > most) {
        most = ink;
        base = y;
      }
    }
    final byVerse = <(int, int), List<int>>{};
    for (final (i, v) in line) {
      (byVerse[v] ??= []).add(i);
    }
    for (final MapEntry(key: v, value: all) in byVerse.entries) {
      final cores = <_Piece>[];
      for (final i in all) {
        final b = bounds[i];
        if (b.height < 2.5 || b.top > base + 1 || b.bottom < base - 1) {
          continue;
        }
        final xs = [
          for (final dy in const [-1.0, 0.0, 1.0])
            ..._crossings(contours[i], base + dy),
        ];
        if (xs.isEmpty) continue;
        cores.add(_Piece(xs.reduce(math.min), xs.reduce(math.max), [i]));
      }
      // As the tool's stable sort leaves equals: in the page's order.
      final order = List.generate(cores.length, (i) => i)
        ..sort((a, b) {
          final d = (cores[b].left + cores[b].right).compareTo(
            cores[a].left + cores[a].right,
          );
          return d != 0 ? d : a.compareTo(b);
        });
      final pieces = <_Piece>[];
      for (final c in order.map((i) => cores[i])) {
        if (pieces.isNotEmpty) {
          final p = pieces.last;
          final both = math.min(p.right, c.right) - math.max(p.left, c.left);
          if (both > 0 &&
              both >= _merge * math.min(p.right - p.left, c.right - c.left)) {
            p
              ..left = math.min(p.left, c.left)
              ..right = math.max(p.right, c.right)
              ..parts.addAll(c.parts);
            continue;
          }
        }
        pieces.add(_Piece(c.left, c.right, [...c.parts]));
      }
      (out[v] ??= []).add(_Line(j, pieces, all));
    }
  }
  return out;
}

/// The word of each of [pieces] where no share gives back every box (they
/// were made another way, or a mark was given to another word): the words
/// still follow each other, and a piece goes where it reaches least outside
/// the box. So one box that is not as expected cannot move the words after
/// it. [share], the best that was found, is kept unless it is clearly worse.
List<int> _nearest(
  List<_Piece> pieces,
  List<Rect> bounds,
  List<Rect> boxes,
  List<int> share,
) {
  // What it costs to leave a word without a piece, and to take a piece for ۞.
  const none = 8.0, sign = 14.0, clearly = 20.0;
  double off(_Piece p, Rect r) {
    var sum = 0.0;
    for (final i in p.parts) {
      final b = bounds[i];
      sum +=
          math.max(0.0, r.left - b.left) +
          math.max(0.0, b.right - r.right) +
          math.max(0.0, r.top - b.top) +
          math.max(0.0, b.bottom - r.bottom);
    }
    return sum;
  }

  var cost = 0.0, last = -1;
  for (final (n, k) in share.indexed) {
    if (k == _sign) {
      cost += sign;
      continue;
    }
    cost += off(pieces[n], boxes[k]) + math.max(0, k - last - 1) * none;
    last = k;
  }
  cost += (boxes.length - 1 - last) * none;

  final m = boxes.length;
  // least[k + 1]: the pieces so far, the last word begun being k.
  var least = [0.0, for (var k = 0; k < m; k++) double.infinity];
  final from = <List<int>>[];
  for (final p in pieces) {
    final next = List.filled(m + 1, double.infinity);
    final back = List.filled(m + 1, 0);
    var before = double.infinity, at = 0;
    for (var k = 0; k <= m; k++) {
      // As ۞: the last word stays.
      next[k] = least[k] + sign;
      back[k] = -1 - k;
      if (k > 0) {
        // [before]: from an earlier word, each one between left out.
        before += none;
        if (least[k - 1] < before) {
          before = least[k - 1];
          at = k - 1;
        }
        final here = off(p, boxes[k - 1]);
        if (least[k] <= before) {
          if (least[k] + here < next[k]) {
            next[k] = least[k] + here;
            back[k] = k;
          }
        } else if (before + here < next[k]) {
          next[k] = before + here;
          back[k] = at;
        }
      }
    }
    least = next;
    from.add(back);
  }
  var k = 0;
  for (var j = 1; j <= m; j++) {
    if (least[j] + (m - j) * none < least[k] + (m - k) * none) k = j;
  }
  if (cost <= least[k] + (m - k) * none + clearly) return share;
  final out = List.filled(pieces.length, _sign);
  for (var n = pieces.length - 1; n >= 0; n--) {
    final b = from[n][k];
    if (b < 0) {
      k = -1 - b;
    } else {
      out[n] = k - 1;
      k = b;
    }
  }
  return out;
}

/// The word (its place in [boxes]) of each outline of a verse, and the
/// words whose outlines do not give their box.
(Map<int, int>, List<int>) _share(
  List<_Line> lines,
  List<Rect> bounds,
  List<Rect> boxes, {
  required bool nearest,
}) {
  final pieces = [for (final l in lines) ...l.pieces];
  final all = [for (final l in lines) ...l.all];
  bool holds(Rect r, Rect b) =>
      b.left >= r.left - _tenth &&
      b.top >= r.top - _tenth &&
      b.right <= r.right + _tenth &&
      b.bottom <= r.bottom + _tenth;
  final can = [
    for (final p in pieces)
      [
        for (final (k, r) in boxes.indexed)
          if (p.parts.every((i) => holds(r, bounds[i]))) k,
      ],
  ];
  // The piece each mark goes with does not depend on the words.
  final pieceOf = <int, int>{
    for (final (n, p) in pieces.indexed)
      for (final i in p.parts) i: n,
  };
  for (final i in all) {
    if (pieceOf.containsKey(i) || pieces.isEmpty) continue;
    final b = bounds[i];
    var least = double.infinity, best = 0;
    for (final (n, p) in pieces.indexed) {
      for (final o in p.parts) {
        final r = bounds[o];
        final dx =
            math.max(0.0, math.max(r.left - b.right, b.left - r.right)) *
            _across;
        final dy = math.max(0.0, math.max(r.top - b.bottom, b.top - r.bottom));
        final d = dx * dx + dy * dy;
        if (d < least) {
          least = d;
          best = n;
        }
      }
    }
    pieceOf[i] = best;
  }
  final extent = List<Rect?>.filled(pieces.length, null);
  for (final MapEntry(key: i, value: n) in pieceOf.entries) {
    extent[n] = extent[n]?.expandToInclude(bounds[i]) ?? bounds[i];
  }

  List<int>? best;
  var bad = List.generate(boxes.length, (i) => i);
  var tries = 6000;
  final at = List.filled(pieces.length, _sign);
  void judge() {
    final got = List<Rect?>.filled(boxes.length, null);
    for (final (n, k) in at.indexed) {
      if (k >= 0) got[k] = got[k]?.expandToInclude(extent[n]!) ?? extent[n];
    }
    final wrong = [
      for (final (k, r) in boxes.indexed)
        if (got[k] == null || !holds(r, got[k]!) || !holds(got[k]!, r)) k,
    ];
    if (best == null || wrong.length < bad.length) {
      best = [...at];
      bad = wrong;
    }
  }

  // The words follow each other; the first share that gives every box.
  void place(int n, int last) {
    if (tries-- < 0 || best != null && bad.isEmpty) return;
    if (n == pieces.length) return judge();
    final on = [
      for (final k in can[n])
        if (k == last || k == last + 1) k,
    ];
    for (final k in on) {
      at[n] = k;
      place(n + 1, k);
    }
    // ۞ can happen to lie in the box of a word of the next line.
    if (on.isEmpty || n == 0) {
      at[n] = _sign;
      place(n + 1, last);
    }
  }

  place(0, -1);
  final share = nearest && bad.isNotEmpty
      ? _nearest(pieces, bounds, boxes, best ?? at)
      : best ?? at;
  // ۞ goes with the word after it (or the last one).
  for (var n = pieces.length - 1; n >= 0; n--) {
    if (share[n] == _sign) {
      share[n] = n + 1 < pieces.length ? share[n + 1] : boxes.length - 1;
    }
  }
  return (
    {
      for (final MapEntry(key: i, value: n) in pieceOf.entries) i: share[n],
      if (pieces.isEmpty)
        for (final i in all) i: 0,
    },
    bad,
  );
}
