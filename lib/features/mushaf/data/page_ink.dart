import 'dart:async';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/foundation.dart' show visibleForTesting;

import 'ink_cue.dart';
import 'ink_cuts.dart';
import 'ink_fixes.dart';
import 'pack_ink_fixes.dart';
import 'svg_contours.dart';
import 'svg_words.dart';

/// Which printed mark belongs to which word, for hiding a page's words
/// (memorization mode, recitation mode, the hifz test, the tasmee).
///
/// A word's box says where its letters are, not which ink is its own: marks
/// of the words around reach into it, and some of its own (a pause sign, a
/// dagger alif over the next word, a tail under the line) can lie outside
/// it. So the page's ink is read once, when hiding begins: the outlines of
/// an SVG page's text, or the connected pieces of ink of a page image. Each
/// is given to the word that holds it, else to the word nearest it. The
/// artwork is only read; nothing here changes it.

/// What is hidden or shown as one: a word, or (where an edition has no word
/// boxes for a verse) one line of a verse, with [word] 0.
typedef InkUnit = ({int surah, int ayah, int word, List<Rect> rects});

/// The lines of a page, as its layout draws them (edition units).
class InkLines {
  const InkLines({
    required this.tops,
    required this.bottoms,
    this.whole = false,
    this.overflow = const [],
  });

  final List<double> tops;
  final List<double> bottoms;

  /// An opening page: scaled as a whole, its text off the line grid.
  final bool whole;

  /// Marks that cross a cut between two lines, by the line they are drawn
  /// with.
  final List<(int, Rect)> overflow;

  /// How high a line of the page is: the one in the middle, for the first of
  /// an opening page can hold the surah's header too.
  double get height {
    final all = [for (final (j, t) in tops.indexed) bottoms[j] - t]..sort();
    return all[all.length ~/ 2];
  }

  /// Whether ink with these [bounds] is the thin line printed over the words
  /// of a prostration: no letter, though it goes with one of the words.
  bool isOverline(Rect bounds) =>
      // As these two say together, and most ink is not.
      bounds.height < bounds.width * 0.2 &&
      bounds.width > height * 0.5 &&
      bounds.height < height * 0.1;

  int lineOf(double y) {
    var j = 0;
    while (j < bottoms.length - 1 && y > bottoms[j]) {
      j++;
    }
    return j;
  }

  /// The line a mark with these [bounds] is drawn with. A slanted mark is
  /// held in [overflow] as several boxes, which together span it.
  int lineOfMark(Rect bounds) {
    final near = bounds.inflate(2);
    final spans = <int, Rect>{};
    for (final (line, r) in overflow) {
      if (r.inflate(0.5).contains(bounds.center) &&
          bounds.height <= r.height + 2 &&
          bounds.width <= r.width + 2) {
        return line;
      }
      if (r.left < near.left ||
          r.top < near.top ||
          r.right > near.right ||
          r.bottom > near.bottom) {
        continue;
      }
      spans[line] = spans[line]?.expandToInclude(r) ?? r;
    }
    for (final MapEntry(key: line, value: r) in spans.entries) {
      if (r.width >= bounds.width * 0.6 && r.height >= bounds.height * 0.6) {
        return line;
      }
    }
    return lineOf(bounds.center.dy);
  }

  /// The lines that draw the verse-end marker at [centre]: its ring and its
  /// number can be held in [overflow], with a line other than its place's.
  Set<int> linesOfMarker(Offset centre) {
    var ring = false;
    final held = <int>{};
    for (final (line, r) in overflow) {
      final off = (r.center - centre).distance;
      // As far off its middle as the last digit of three.
      if (off >= 8) continue;
      held.add(line);
      ring = ring || off < 3 && r.width > 10;
    }
    return {...held, if (!ring) lineOf(centre.dy)};
  }
}

/// One piece of a page's ink: an outline of an SVG page, or a connected
/// piece of a page image as the rows of pixels it covers.
class InkPart {
  InkPart(this.unit, this.line, this.bounds, {this.contour, this.runs});

  /// [unit] of ink that is no word's: a surah's header, its basmala.
  static const fixed = -1;

  /// [unit] of a verse-end marker printed in a page image.
  static const marker = -2;

  /// Its word's index in [PageInk.units], or [fixed] or [marker].
  final int unit;
  final int line;
  final Rect bounds;
  final ContourGeometry? contour;

  /// Left, top, right, bottom of each run of pixels.
  final Float32List? runs;

  /// [bounds] without what a curve's control points add to it.
  late final Rect inkBounds = contour == null || contour!.points.isEmpty
      ? bounds
      : contour!.inkBounds;

  /// The ends, left and right, of what of it is between [top] and [bottom].
  (double, double)? across(double top, double bottom) {
    final runs = this.runs;
    if (runs == null) return contour?.across(top, bottom);
    var l = double.infinity, r = -double.infinity;
    for (var i = 0; i < runs.length; i += 4) {
      if (runs[i + 3] <= top || runs[i + 1] >= bottom) continue;
      l = math.min(l, runs[i]);
      r = math.max(r, runs[i + 2]);
    }
    return l > r ? null : (l, r);
  }

  /// The stretches of it that a level line at [y] crosses.
  List<(double, double)> crossedAt(double y) {
    final runs = this.runs;
    if (runs == null) return contour?.crossedAt(y) ?? const [];
    return [
      for (var i = 0; i < runs.length; i += 4)
        if (runs[i + 1] <= y && y < runs[i + 3]) (runs[i], runs[i + 2]),
    ];
  }

  late final Path _path = contour!.toPath();
  late final Float32List _corners = contour!.corners;

  /// Draws it with [paint], grown by [by] all round (edition units), so no
  /// antialiased rim of it is missed; past its sharp [tips] too.
  void draw(Canvas canvas, Paint paint, double by, {bool tips = true}) {
    final runs = this.runs;
    if (runs == null) {
      canvas.drawPath(_path, paint);
      final edge = Paint()
        ..color = paint.color
        ..blendMode = paint.blendMode
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round;
      // The wide stroke can leave a pinhole at a sharp tip: narrower ones
      // fill it, and a dot at each corner.
      for (final width in [by * 2, by * 1.4, by * 0.7]) {
        canvas.drawPath(_path, edge..strokeWidth = width);
      }
      if (!tips) return;
      canvas.drawRawPoints(
        PointMode.points,
        _corners,
        edge
          ..strokeWidth = by * 2
          ..strokeCap = StrokeCap.round,
      );
      // And past the tip, which the outline's chords cut short.
      canvas.drawPath(
        _path,
        edge
          ..strokeWidth = by
          ..strokeJoin = StrokeJoin.miter,
      );
      return;
    }
    final path = Path();
    for (var i = 0; i < runs.length; i += 4) {
      path.addRect(
        Rect.fromLTRB(
          runs[i] - by,
          runs[i + 1] - by,
          runs[i + 2] + by,
          runs[i + 3] + by,
        ),
      );
    }
    canvas.drawPath(path, paint);
  }
}

/// A page's ink, each piece with the word it belongs to.
class PageInk {
  const PageInk(
    this.units,
    this.parts, {
    this.rings = const [],
    this.cues = const {},
    this.fixed = true,
  });

  final List<InkUnit> units;
  final List<InkPart> parts;

  /// Where an SVG page prints the rings of its verse-end markers, their
  /// stored middles being up to two units off them.
  final List<Rect> rings;

  /// What the cue of each verse's first word can show, by its unit.
  final Map<int, InkCue> cues;

  /// False when the page's fixes were left out: made for other shares.
  final bool fixed;
}

/// Pages whose ink is being read now: a test waits for none before it looks.
@visibleForTesting
int debugInkReads = 0;

/// The page's ink last read, for a test to check the drawing against.
@visibleForTesting
PageInk? debugLastInk;

Future<PageInk> _read(FutureOr<PageInk Function()> work) async {
  debugInkReads++;
  try {
    final ink = await Isolate.run(await work, debugName: 'page ink');
    assert(() {
      debugLastInk = ink;
      return true;
    }());
    return ink;
  } finally {
    debugInkReads--;
  }
}

/// Reads the ink of an SVG page from its text, on a worker isolate.
/// [page] is its name, edition/page.
Future<PageInk> readSvgInk(
  Future<String> svg,
  List<InkUnit> units,
  InkLines lines, {
  required String page,
}) => _read(
  svg.then((text) => _svgWork(text, units, lines, page, packInkOf(page))),
);

/// Apart, so that nothing but these goes to the isolate.
PageInk Function() _svgWork(
  String svg,
  List<InkUnit> units,
  InkLines lines,
  String page,
  PackInk pack,
) =>
    () => svgInk(svg, units, lines, page: page, pack: pack);

PageInk svgInk(
  String svg,
  List<InkUnit> units,
  InkLines lines, {
  String page = '',
  PackInk pack = noPackInk,
}) {
  final raw = [
    for (final c in pageContourGeometry(svg).values)
      if (c.points.isNotEmpty) (c, c.bounds),
  ];
  // As the word boxes were made; by the boxes alone where that cannot be.
  final known = svgWords(svg, [for (final (c, _) in raw) c], units, page: page);
  final owner =
      known?.owners ??
      _owners([for (final (_, b) in raw) b], units, lines, 0.3);
  // On a few pages a marker's number is printed with the text. Inside the
  // ring's round, not the corners of its box: a word's own mark can fall
  // there beside a marker (Hisham, page 143).
  final rings = _markerRings(svg);
  for (final (i, (_, b)) in raw.indexed) {
    if (b.longestSide < 7.5 &&
        rings.any((r) => (b.center - r.center).distance < r.width * 0.3)) {
      owner[i] = InkPart.fixed;
    }
  }
  final fixed = fixOwners(owner, page, pack.fixes);
  final parts = [
    for (final (i, (c, b)) in raw.indexed)
      InkPart(owner[i], lines.lineOfMark(b), b, contour: c),
  ];
  return PageInk(
    units,
    parts,
    rings: rings,
    cues: inkCuesOf(
      units,
      parts,
      lines,
      page: page,
      owners: ownersMark(owner),
      packCues: pack.cues,
    ),
    fixed: fixed,
  );
}

/// Where the rings of an SVG page's verse-end markers are, less the ornament
/// over them and under them.
List<Rect> _markerRings(String svg) {
  final group = svg.indexOf('<g id="ayah_markers"');
  final text = svg.indexOf('<g id="content"');
  if (group < 0 || text < group) return const [];
  final outlines = pageContourGeometry(
    '${svg.substring(0, group)}<g id="content">'
    '${svg.substring(group, text)}',
  ).values;
  return [
    for (final c in outlines)
      if (c.points.isNotEmpty)
        if (c.bounds case final b when b.shortestSide > 9)
          Rect.fromCenter(center: b.center, width: b.width, height: b.width),
  ];
}

/// Reads the ink of a page image on a worker isolate. [alphaInk] as in
/// `ImagePageData`; [markers] are its verse-end markers (image px), [page]
/// its name, edition/page.
Future<PageInk> readImageInk(
  Image image,
  List<InkUnit> units,
  InkLines lines, {
  required List<Rect> markers,
  required bool alphaInk,
  required String page,
}) async {
  final width = image.width;
  debugInkReads++;
  final ByteData? data;
  try {
    data = await image.toByteData();
  } finally {
    debugInkReads--;
  }
  final sent = TransferableTypedData.fromList([data!.buffer.asUint8List()]);
  return _read(
    () => imageInk(
      sent.materialize().asUint8List(),
      width,
      units,
      lines,
      markers: markers,
      alphaInk: alphaInk,
      page: page,
    ),
  );
}

/// [readImageInk] from the image's RGBA bytes.
PageInk imageInk(
  Uint8List rgba,
  int width,
  List<InkUnit> units,
  InkLines lines, {
  required List<Rect> markers,
  required bool alphaInk,
  String page = '',
}) {
  final pieces = [
    for (final runs in _pieces(
      rgba,
      width,
      alphaInk,
      inkCuts[page] ?? const [],
    ))
      ..._offFrame(runs, width),
  ];
  final split = <List<_Run>>[];
  final markerParts = <(List<_Run>, int)>[];
  for (final runs in pieces) {
    final b = _boundsOf(runs);
    // A verse-end marker, also one a letter touches.
    final at = markers.where((m) => m.overlaps(b)).toList();
    var rest = runs;
    for (final m in at) {
      final (inside, outside) = _offRing(_cutOval(rest, m.inflate(1.5)));
      if (inside.isEmpty) continue;
      if (m.inflate(5).contains(b.topLeft) &&
          m.inflate(5).contains(b.bottomRight) &&
          m.contains(b.center)) {
        markerParts.add((rest, InkPart.marker));
        rest = const [];
        break;
      }
      markerParts.add((inside, InkPart.marker));
      rest = outside;
    }
    if (rest.isEmpty) continue;
    split.addAll(_cutWords(rest, units));
  }
  final bounds = [for (final r in split) _boundsOf(r)];
  final owner = _owners(bounds, units, lines, 3);
  // The print's quarter mark in the margin, a line along the page's edge.
  for (final (i, b) in bounds.indexed) {
    if (atSide(b, width.toDouble())) owner[i] = InkPart.fixed;
  }
  final fixed = fixOwners(owner, page);
  InkPart part(List<_Run> runs, Rect b, int unit) {
    final out = Float32List(runs.length * 4);
    for (final (i, (y, x0, x1)) in runs.indexed) {
      out[i * 4] = x0.toDouble();
      out[i * 4 + 1] = y.toDouble();
      out[i * 4 + 2] = x1.toDouble();
      out[i * 4 + 3] = y + 1.0;
    }
    return InkPart(unit, lines.lineOfMark(b), b, runs: out);
  }

  final parts = [
    for (final (i, runs) in split.indexed) part(runs, bounds[i], owner[i]),
    for (final (runs, unit) in markerParts) part(runs, _boundsOf(runs), unit),
  ];
  return PageInk(
    units,
    parts,
    cues: inkCuesOf(units, parts, lines, page: page, owners: ownersMark(owner)),
    fixed: fixed,
  );
}

/// Whether [b], on an image [width] wide, is the page's own ink at its side:
/// no letter reaches the image's edge (specks there go with the text).
bool atSide(Rect b, double width) =>
    (b.left <= 0 || b.right >= width) && b.longestSide >= 8;

/// Puts right the [owner]s that the rules give wrongly on [page]
/// (edition/page), from [inkFixes]: only where the rules gave the very
/// shares it was made for (the same artwork, words and rules). [packFixes]
/// are the ones that came in the riwaya's pack ([packInkOf]), for a page
/// the app itself has none for. False when it has fixes, for other shares.
bool fixOwners(List<int> owner, String page, [String? packFixes]) {
  final fixes = (inkFixes[page] ?? packFixes)?.split(' ');
  if (fixes == null) return true;
  if (fixes.first != ownersMark(owner)) return false;
  for (final f in fixes.skip(1)) {
    final at = f.indexOf(':');
    owner[int.parse(f.substring(0, at), radix: 36)] = int.parse(
      f.substring(at + 1),
      radix: 36,
    );
  }
  return true;
}

/// How [inkFixes] knows the shares it was made for.
String ownersMark(List<int> owner) {
  var sum = 0;
  for (final (i, o) in owner.indexed) {
    sum = (sum + (i + 1) * (o + 3)) % 60466176; // 36^5
  }
  return '${owner.length}/${sum.toRadixString(36)}';
}

// -- whose is it ------------------------------------------------------------

/// Marks join letters above or below them far more than beside them.
const _acrossWeight = 6.0;

double _far(Rect a, Rect b) {
  final dx =
      math.max(0.0, math.max(a.left - b.right, b.left - a.right)) *
      _acrossWeight;
  final dy = math.max(0.0, math.max(a.top - b.bottom, b.top - a.bottom));
  return dx * dx + dy * dy;
}

/// Whether the small mark [b], on a line of a surah's header or basmala, is
/// not the header's but of the text next to it: above the frame of the one,
/// or below all the letters of the other. Of the basmala's own marks only
/// the kasra of its first letter can hang as low.
bool _pastHeader(
  Rect b,
  List<Rect> header,
  InkLines lines,
  double small, {
  required bool inText,
}) {
  final j = lines.lineOf(b.center.dy);
  final on = {lines.lineOfMark(b), j, if (inText) j - 1};
  Rect? all;
  var framed = false;
  for (final r in header) {
    if (!on.contains(lines.lineOf(r.center.dy))) continue;
    all = all?.expandToInclude(r) ?? r;
    framed = framed || r.width > small * 16 && r.height > small * 1.2;
  }
  if (all == null) return false;
  if (framed) return b.center.dy < all.top || b.center.dy > all.bottom;
  final kasra =
      b.left > all.right - small * 1.6 &&
      b.width < small * 0.6 &&
      b.width > b.height * 1.9;
  return !kasra && b.center.dy > all.bottom + small * 0.05;
}

/// The unit of each piece of ink with [bounds], or [InkPart.fixed].
List<int> _owners(
  List<Rect> bounds,
  List<InkUnit> units,
  InkLines lines,
  double tolerance,
) {
  final owner = List.filled(bounds.length, InkPart.fixed);
  if (units.isEmpty) return owner;
  // The lines (or, on an opening page, the block) that hold words.
  final textLines = <int>{};
  // The top of each such line's words.
  final wordTops = <int, double>{};
  var top = double.infinity, bottom = double.negativeInfinity;
  var left = double.infinity, right = double.negativeInfinity;
  for (final u in units) {
    for (final r in u.rects) {
      final j = lines.lineOf(r.center.dy);
      textLines.add(j);
      wordTops[j] = math.min(wordTops[j] ?? r.top, r.top);
      top = math.min(top, r.top);
      bottom = math.max(bottom, r.bottom);
      left = math.min(left, r.left);
      right = math.max(right, r.right);
    }
  }
  // On an opening page the frame stands beside the words too.
  final aside = (bottom - top) * 0.04;
  final boxes = [
    for (final u in units) [for (final r in u.rects) r.inflate(tolerance)],
  ];
  // Whether [b] is where a header or a basmala is: on a line without words,
  // or over the words of the line below one (cut through the basmala).
  bool atHeader(Rect b) {
    final j = lines.lineOf(b.center.dy);
    return !textLines.contains(j) ||
        j > 0 && !textLines.contains(j - 1) && b.center.dy < wordTops[j]!;
  }

  // A word's box can reach into the next line for a mark that is not its
  // own (it was drawn round the ink nearest it), so the line comes first:
  // the box's middle's, and any other it covers most of.
  final onLine = [
    for (final u in units)
      {
        for (final r in u.rects) ...[
          lines.lineOf(r.center.dy),
          for (var j = 0; j < lines.tops.length; j++)
            if (math.min(r.bottom, lines.bottoms[j]) -
                    math.max(r.top, lines.tops[j]) >
                (lines.bottoms[j] - lines.tops[j]) * 0.6)
              j,
        ],
      },
  ];
  // A mark, not a letter's body: what the line decides. A letter is where
  // its word's box is, whatever line it is held with.
  final n = lines.tops.length;
  final small = n < 3
      ? 0.0
      : (lines.tops.last - lines.tops[1]) / (n - 2) * 0.45;
  bool near(int u, Rect b, int line) =>
      lines.whole || b.longestSide >= small || onLine[u].contains(line);
  // What lies in one word's box only is that word's, and the letters the
  // rest is measured against.
  final anchors = List.generate(units.length, (_) => <Rect>[]);
  final open = <(int, List<int>)>[];
  // On an opening page, the ink above and below the words (the header, a
  // basmala that is no verse), and the marks just past them, which can be
  // either's.
  final apart = <Rect>[];
  final edge = <int>[];
  for (final (i, b) in bounds.indexed) {
    final line = lines.lineOfMark(b);
    final holding = [
      for (var u = 0; u < boxes.length; u++)
        if (boxes[u].any(
          (r) =>
              r.left <= b.left &&
              r.top <= b.top &&
              r.right >= b.right &&
              r.bottom >= b.bottom,
        ))
          u,
    ];
    final own = [
      for (final u in holding)
        if (near(u, b, line)) u,
    ];
    // Held by no word of its line but by one of the next: a mark above
    // that word, cut on the wrong side of the two lines.
    final inside = own.isNotEmpty
        ? own
        : [
            for (final u in holding)
              if (onLine[u].contains(line + 1) ||
                  // A line of the text the page's cuts give no word.
                  !textLines.contains(line) && onLine[u].contains(line - 1))
                u,
          ];
    if (inside.length == 1) {
      owner[i] = inside.single;
      anchors[inside.single].add(b);
      continue;
    }
    if (inside.isEmpty) {
      if (lines.whole && (b.right < left - aside || b.left > right + aside)) {
        continue;
      }
      final text = lines.whole
          ? b.center.dy >= top && b.center.dy <= bottom
          // A header's letters can be held with the text's first line.
          : textLines.contains(line) && !atHeader(b);
      if (!text) {
        if (lines.whole) {
          b.height > (bottom - top) * 0.04 ? apart.add(b) : edge.add(i);
        } else {
          b.longestSide >= small ? apart.add(b) : edge.add(i);
        }
        continue;
      }
    }
    open.add((i, inside));
  }
  for (final i in edge) {
    double gap(Iterable<Rect> to) =>
        to.fold(double.infinity, (d, r) => math.min(d, _far(r, bounds[i])));
    if (!lines.whole) {
      final b = bounds[i];
      final inText = textLines.contains(lines.lineOf(b.center.dy));
      if (_pastHeader(b, apart, lines, small, inText: inText) ||
          // Held with the text, and nearer to it.
          textLines.contains(lines.lineOfMark(b)) &&
              gap(anchors.expand((a) => a)) < gap(apart) * (inText ? 9 : 1)) {
        open.add((i, const []));
      }
      continue;
    }
    if (gap(anchors.expand((a) => a)) < gap(apart)) open.add((i, const []));
  }
  // The largest first: letters before their marks.
  open.sort((a, b) {
    double area(int i) => bounds[i].width * bounds[i].height;
    return area(b.$1).compareTo(area(a.$1));
  });
  final signs = <(Rect, int)>[];
  for (final (i, inside) in open) {
    final b = bounds[i];
    // The dots inside a pause sign, a shadda under its fatha, go with it.
    int? best = signs
        .where((s) => s.$1.contains(b.topLeft) && s.$1.contains(b.bottomRight))
        .firstOrNull
        ?.$2;
    // A word's box ends where its outermost ink does: ink that reaches an
    // edge of one box that nothing else of that word reaches is its own.
    for (final u in best == null ? inside : const <int>[]) {
      final r = units[u].rects.length == 1 ? units[u].rects.single : null;
      if (r == null) continue;
      final edge = tolerance / 2;
      bool lone(bool Function(Rect) touches) =>
          touches(b) && !anchors[u].any(touches);
      if (lone((x) => x.left - r.left < edge) ||
          lone((x) => r.right - x.right < edge) ||
          lone((x) => x.top - r.top < edge) ||
          lone((x) => r.bottom - x.bottom < edge)) {
        best = u;
        break;
      }
    }
    // Ink that reaches past its word's box into the gap beside it: the word
    // whose box holds much of it, and no other nearly as much.
    if (best == null && inside.isEmpty) {
      final line = lines.lineOfMark(b);
      var most = b.width * b.height * 0.3, second = 0.0;
      for (final (u, rects) in boxes.indexed) {
        if (!near(u, b, line)) continue;
        for (final r in rects) {
          final i = r.intersect(b);
          if (i.width <= 0 || i.height <= 0) continue;
          final share = i.width * i.height;
          if (share > most) {
            if (best != null) second = most;
            most = share;
            best = u;
          } else if (share > second) {
            second = share;
          }
        }
      }
      if (second * 2 > most) best = null;
    }
    if (best == null) {
      var least = double.infinity, middle = double.infinity;
      final line = lines.lineOfMark(b);
      for (final u
          in inside.isEmpty ? Iterable<int>.generate(units.length) : inside) {
        final own = near(u, b, line);
        for (final a in anchors[u].isEmpty ? units[u].rects : anchors[u]) {
          var d = _far(a, b);
          // A word of another line, only when the mark is right at it and
          // far from the words of its own.
          if (!own) d = math.pow(math.sqrt(d) * 2 + 2, 2).toDouble();
          if (d > least) continue;
          final m = (a.center - b.center).distanceSquared;
          if (d < least || m < middle) {
            least = d;
            middle = m;
            best = u;
          }
        }
      }
    }
    owner[i] = best!;
    anchors[best].add(b);
    if (b.longestSide < small) signs.add((b.inflate(tolerance), best));
  }
  return owner;
}

// -- the pieces of ink of an image ------------------------------------------

/// A run of inked pixels: row, first column, column after the last.
typedef _Run = (int, int, int);

Rect _boundsOf(List<_Run> runs) {
  var l = 1 << 30, r = 0, t = 1 << 30, b = 0;
  for (final (y, x0, x1) in runs) {
    l = math.min(l, x0);
    r = math.max(r, x1);
    t = math.min(t, y);
    b = math.max(b, y + 1);
  }
  return Rect.fromLTRB(l.toDouble(), t.toDouble(), r.toDouble(), b.toDouble());
}

/// The connected pieces of ink (corners touch too), each as its runs, parted
/// at [cuts] (as in [inkCuts]).
List<List<_Run>> _pieces(
  Uint8List rgba,
  int width,
  bool alphaInk,
  List<(int, int, int, int)> cuts,
) {
  final upright = [
    for (final c in cuts)
      if (c.$1 == c.$3) c,
  ];
  // Whether run [a] and run [b] in the row under it, row [y], are parted.
  bool parted(_Run a, int b0, int b1, int y) => cuts.any(
    (c) => c.$2 == c.$4
        ? y == c.$2 && math.max(a.$2, b0) >= c.$1 && math.min(a.$3, b1) <= c.$3
        : y >= c.$2 &&
              y <= c.$4 &&
              (a.$3 <= c.$1 && b0 >= c.$1 || b1 <= c.$1 && a.$2 >= c.$1),
  );
  final height = rgba.length ~/ 4 ~/ width;
  final runs = <_Run>[];
  final parent = <int>[];
  int find(int i) {
    while (parent[i] != i) {
      i = parent[i] = parent[parent[i]];
    }
    return i;
  }

  // As `inkFilter` draws an opaque scan: ink where it is dark.
  bool inked(int i) => alphaInk
      ? rgba[i + 3] > 8
      : 299 * rgba[i] + 587 * rgba[i + 1] + 114 * rgba[i + 2] < 221000;

  var above = 0; // the first run of the row above
  for (var y = 0; y < height; y++) {
    final first = runs.length;
    var k = above;
    var x = 0;
    while (x < width) {
      if (!inked((y * width + x) * 4)) {
        x++;
        continue;
      }
      final x0 = x;
      do {
        x++;
      } while (x < width &&
          inked((y * width + x) * 4) &&
          !upright.any((c) => c.$1 == x && y >= c.$2 && y < c.$4));
      final id = runs.length;
      runs.add((y, x0, x));
      parent.add(id);
      while (k < first && runs[k].$3 < x0) {
        k++;
      }
      for (var m = k; m < first && runs[m].$2 <= x; m++) {
        if (cuts.isNotEmpty && parted(runs[m], x0, x, y)) {
          continue;
        }
        parent[find(m)] = find(id);
      }
    }
    above = first;
  }
  final out = <int, List<_Run>>{};
  for (var i = 0; i < runs.length; i++) {
    (out[find(i)] ??= []).add(runs[i]);
  }
  return out.values.toList();
}

/// A surah header's frame, and each letter of the text next to it that
/// touches its top or bottom rule; any other piece is given back whole.
List<List<_Run>> _offFrame(List<_Run> runs, int width) {
  final rules = [
    for (final (y, x0, x1) in runs)
      if (x1 - x0 > width / 2) y,
  ];
  if (rules.isEmpty) return [runs];
  final top = rules.reduce(math.min), bottom = rules.reduce(math.max);
  if (bottom - top < width / 20) return [runs];
  final letters = <List<_Run>>[];
  for (final r in runs) {
    if (r.$1 >= top && r.$1 <= bottom) continue;
    // Joined to the pieces it touches (few and small).
    final met = [
      for (final l in letters)
        if (l.any(
          (o) => (o.$1 - r.$1).abs() <= 1 && o.$2 <= r.$3 && r.$2 <= o.$3,
        ))
          l,
    ];
    letters
      ..removeWhere(met.contains)
      ..add([for (final l in met) ...l, r]);
  }
  if (letters.isEmpty) return [runs];
  return [
    [
      for (final r in runs)
        if (r.$1 >= top && r.$1 <= bottom) r,
    ],
    ...letters,
  ];
}

/// [runs] inside the oval in [box], and outside it.
(List<_Run>, List<_Run>) _cutOval(List<_Run> runs, Rect box) {
  final inside = <_Run>[], outside = <_Run>[];
  for (final (y, x0, x1) in runs) {
    final dy = (y + 0.5 - box.center.dy) / (box.height / 2);
    if (dy.abs() >= 1) {
      outside.add((y, x0, x1));
      continue;
    }
    final half = box.width / 2 * math.sqrt(1 - dy * dy);
    final a = (box.center.dx - half).round().clamp(x0, x1);
    final b = (box.center.dx + half).round().clamp(x0, x1);
    if (a > x0) outside.add((y, x0, a));
    if (b > a) inside.add((y, a, b));
    if (x1 > b) outside.add((y, b, x1));
  }
  return (inside, outside);
}

/// A marker's ring and the letters that touch it, [cut] by its oval: a
/// letter's tip that is inside goes to the letter, a bit of the ring that is
/// outside to the ring.
(List<_Run>, List<_Run>) _offRing((List<_Run>, List<_Run>) cut) {
  final (inside, outside) = cut;
  if (inside.isEmpty || outside.isEmpty) return cut;
  final ring = _joined(inside)..sort((a, b) => b.length.compareTo(a.length));
  final tips = [
    for (final t in ring.skip(1))
      if (_contact(t, outside) != (0, 0)) t,
  ];
  final bits = [
    for (final o in _joined(outside))
      if (_boundsOf(o) case final b
          when b.longestSide < 8 && _isSlice(b, _contact(o, ring.first)))
        o,
  ];
  return (
    [
      for (final r in ring)
        if (!tips.contains(r)) ...r,
      for (final b in bits) ...b,
    ],
    [
      for (final r in outside)
        if (!bits.any((b) => b.contains(r))) r,
      for (final t in tips) ...t,
    ],
  );
}

/// Whether a piece in [b] that meets another so ([_contact]), along half its
/// width or height, is a slice of it.
bool _isSlice(Rect b, (int, int) contact) =>
    contact.$1 >= b.width / 2 || contact.$2 >= b.height / 2;

/// Ink of several words that touch each other, cut between their boxes, each
/// piece apart; ink of one word is given back whole.
List<List<_Run>> _cutWords(List<_Run> runs, List<InkUnit> units) {
  final b = _boundsOf(runs);
  final near = <(int, Rect)>[];
  for (final (u, unit) in units.indexed) {
    for (final r in unit.rects) {
      if (r.inflate(4).contains(b.topLeft) &&
          r.inflate(4).contains(b.bottomRight)) {
        return [runs];
      }
      final i = r.intersect(b);
      // Only words with letters in it, not those it brushes, nor one of the
      // next line that a tail of it reaches.
      if (i.width >= 6 &&
          i.height >= 6 &&
          i.height >= math.min(r.height, b.height) * 0.4) {
        near.add((u, r));
      }
    }
  }
  if ({for (final (u, _) in near) u}.length < 2) return [runs];
  final out = <int, List<_Run>>{};
  for (final (y, x0, x1) in runs) {
    final on = [
      for (final n in near)
        if (y >= n.$2.top - 2 && y <= n.$2.bottom + 2) n,
    ];
    // Of two words one over the other, the one whose middle is nearer.
    on.removeWhere(
      (a) => on.any((o) {
        final across =
            math.min(a.$2.right, o.$2.right) - math.max(a.$2.left, o.$2.left);
        return across > math.min(a.$2.width, o.$2.width) * 0.5 &&
            (o.$2.center.dy - y).abs() < (a.$2.center.dy - y).abs();
      }),
    );
    if (on.isEmpty) {
      final c = Rect.fromLTRB(x0.toDouble(), y.toDouble(), x1 + 0.0, y + 1.0);
      final u = near.reduce((a, o) => _far(o.$2, c) < _far(a.$2, c) ? o : a).$1;
      (out[u] ??= []).add((y, x0, x1));
      continue;
    }
    on.sort((a, o) => a.$2.center.dx.compareTo(o.$2.center.dx));
    var from = x0;
    for (final (i, n) in on.indexed) {
      final to = i == on.length - 1
          ? x1
          : ((n.$2.right + on[i + 1].$2.left) / 2).round().clamp(from, x1);
      if (to > from) (out[n.$1] ??= []).add((y, from, to));
      from = to;
    }
  }
  return _joinSlices([for (final o in out.values) ..._joined(o)]);
}

/// Whether [a] and [b] touch, and along how many pixels: over each other,
/// and side by side.
(int, int) _contact(List<_Run> a, List<_Run> b) {
  var over = 0, beside = 0;
  for (final (y, x0, x1) in a) {
    for (final (v, u0, u1) in b) {
      if (v == y) {
        if (u0 == x1 || u1 == x0) beside++;
      } else if ((v - y).abs() == 1) {
        over += math.max(0, math.min(x1, u1) - math.max(x0, u0));
      }
    }
  }
  return (over, beside);
}

/// The connected pieces of [runs].
List<List<_Run>> _joined(List<_Run> runs) {
  final pieces = <List<_Run>>[];
  for (final r in runs) {
    final met = [
      for (final l in pieces)
        if (_contact([r], l) != (0, 0)) l,
    ];
    pieces
      ..removeWhere(met.contains)
      ..add([for (final l in met) ...l, r]);
  }
  return pieces;
}

/// A cut can go through a mark: a small piece that meets another along half
/// its width or height is a slice of it, and goes back to it.
List<List<_Run>> _joinSlices(List<List<_Run>> pieces) {
  int area(List<_Run> p) => p.fold(0, (n, r) => n + r.$3 - r.$2);
  final all = [...pieces]..sort((a, b) => area(a).compareTo(area(b)));
  for (var i = 0; i < all.length - 1; i++) {
    final b = _boundsOf(all[i]);
    if (b.longestSide >= 30) continue;
    List<_Run>? to;
    var most = 0.5;
    for (final o in all.skip(i + 1)) {
      final (over, beside) = _contact(all[i], o);
      final part = math.max(over / b.width, beside / b.height);
      if (part >= most) {
        most = part;
        to = o;
      }
    }
    if (to != null) {
      to.addAll(all[i]);
      all[i] = const [];
    }
  }
  return [
    for (final p in all)
      if (p.isNotEmpty) p,
  ];
}
