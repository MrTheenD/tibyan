import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

/// One contour of a page's text as plain data: its drawing commands and
/// their points, already in page (viewBox) units. Built without dart:ui,
/// so a worker isolate can read a page's contours; [toPath] makes the
/// [Path] on the main isolate, which costs little next to reading the SVG.
class ContourGeometry {
  ContourGeometry(this.verbs, this.points);

  /// [moveVerb], [lineVerb], [quadVerb], [cubicVerb] or [closeVerb].
  final Uint8List verbs;

  /// The points of [verbs], x then y: one point for a move or a line, two
  /// for a quadratic curve, three for a cubic one, none for a close.
  final Float64List points;

  static const moveVerb = 0;
  static const lineVerb = 1;
  static const quadVerb = 2;
  static const cubicVerb = 3;
  static const closeVerb = 4;

  /// The bounds of all the points, control points included (what
  /// [Path.getBounds] gives for the same contour).
  Rect get bounds {
    if (points.isEmpty) return Rect.zero;
    var l = points[0], r = points[0], t = points[1], b = points[1];
    for (var i = 2; i < points.length; i += 2) {
      final x = points[i], y = points[i + 1];
      if (x < l) l = x;
      if (x > r) r = x;
      if (y < t) t = y;
      if (y > b) b = y;
    }
    return Rect.fromLTRB(l, t, r, b);
  }

  /// The bounds of what it draws: a curve's control points can stand well
  /// past it.
  Rect get inkBounds {
    if (points.isEmpty) return Rect.zero;
    var l = double.infinity, r = -double.infinity;
    var t = double.infinity, b = -double.infinity;
    void at(double x, double y) {
      l = math.min(l, x);
      r = math.max(r, x);
      t = math.min(t, y);
      b = math.max(b, y);
    }

    var k = 0;
    for (final v in verbs) {
      if (v == closeVerb) continue;
      final n = v == cubicVerb
          ? 3
          : v == quadVerb
          ? 2
          : 1;
      // From the point before; its turns lie between.
      if (n > 1) {
        for (var axis = 0; axis < 2; axis++) {
          final p = [for (var i = -1; i < n; i++) points[k + 2 * i + axis]];
          for (final u in _turns(p)) {
            if (u <= 0 || u >= 1) continue;
            double on(int axis) {
              final q = [for (var i = -1; i < n; i++) points[k + 2 * i + axis]];
              for (var m = n; m > 0; m--) {
                for (var i = 0; i < m; i++) {
                  q[i] += (q[i + 1] - q[i]) * u;
                }
              }
              return q[0];
            }

            at(on(0), on(1));
          }
        }
      }
      k += 2 * n;
      at(points[k - 2], points[k - 1]);
    }
    return Rect.fromLTRB(l, t, r, b);
  }

  /// The ends, left and right, of its outline between [top] and [bottom];
  /// null when none of it is there.
  (double, double)? across(double top, double bottom) {
    if (_reach.$2 < top || _reach.$1 > bottom) return null;
    var l = double.infinity, r = -double.infinity;
    // The piece of a straight line that is between the two.
    void line(double x0, double y0, double x1, double y1) {
      if (y0 < top && y1 < top || y0 > bottom && y1 > bottom) return;
      double at(double y) => y0 == y1
          ? x0
          : x0 + (x1 - x0) * ((y - y0) / (y1 - y0)).clamp(0.0, 1.0);
      for (final x in [
        if (y0 >= top && y0 <= bottom) x0,
        if (y1 >= top && y1 <= bottom) x1,
        if ((y0 < top) != (y1 < top)) at(top),
        if ((y0 > bottom) != (y1 > bottom)) at(bottom),
      ]) {
        l = math.min(l, x);
        r = math.max(r, x);
      }
    }

    _walk(line, top, bottom);
    return l > r ? null : (l, r);
  }

  /// The stretches of it, left to right, that a level line at [y] crosses:
  /// not what is between them, as the hollow of a deep tail is.
  List<(double, double)> crossedAt(double y) {
    if (_reach.$2 < y || _reach.$1 > y) return const [];
    final at = <double>[];
    _walk(
      (x0, y0, x1, y1) {
        if ((y0 <= y) != (y1 <= y)) {
          at.add(x0 + (x1 - x0) * (y - y0) / (y1 - y0));
        }
      },
      y,
      y,
    );
    at.sort();
    return [for (var i = 0; i + 1 < at.length; i += 2) (at[i], at[i + 1])];
  }

  /// The highest and the lowest of its points: its ink is between them.
  late final (double, double) _reach = () {
    var top = double.infinity, bottom = -double.infinity;
    for (var i = 1; i < points.length; i += 2) {
      top = math.min(top, points[i]);
      bottom = math.max(bottom, points[i]);
    }
    return (top, bottom);
  }();

  /// Its outline as straight lines, each given to [line]; not of a curve that
  /// is all above [top] or all below [bottom].
  void _walk(
    void Function(double x0, double y0, double x1, double y1) line,
    double top,
    double bottom,
  ) {
    var k = 0, x = 0.0, y = 0.0, startX = 0.0, startY = 0.0;
    for (final v in verbs) {
      if (v == closeVerb) {
        line(x, y, startX, startY);
        continue;
      }
      final n = v == cubicVerb
          ? 3
          : v == quadVerb
          ? 2
          : 1;
      final endX = points[k + 2 * n - 2], endY = points[k + 2 * n - 1];
      if (v == moveVerb) {
        startX = endX;
        startY = endY;
      } else if (n == 1) {
        line(x, y, endX, endY);
      } else {
        const steps = 12;
        // A curve stays between its points.
        var high = y, low = y;
        for (var i = 0; i < n; i++) {
          high = math.min(high, points[k + 2 * i + 1]);
          low = math.max(low, points[k + 2 * i + 1]);
        }
        final beside = low < top || high > bottom;
        var px = x, py = y;
        for (var s = 1; !beside && s <= steps; s++) {
          final qx = [x, for (var i = 0; i < n; i++) points[k + 2 * i]];
          final qy = [y, for (var i = 0; i < n; i++) points[k + 2 * i + 1]];
          for (var m = n; m > 0; m--) {
            for (var i = 0; i < m; i++) {
              qx[i] += (qx[i + 1] - qx[i]) * s / steps;
              qy[i] += (qy[i + 1] - qy[i]) * s / steps;
            }
          }
          line(px, py, qx[0], qy[0]);
          px = qx[0];
          py = qy[0];
        }
      }
      k += 2 * n;
      x = endX;
      y = endY;
    }
  }

  /// Where on a curve of these control points (one axis) it turns back.
  static List<double> _turns(List<double> p) {
    if (p.length == 3) {
      final d = p[0] - 2 * p[1] + p[2];
      return [if (d != 0) (p[0] - p[1]) / d];
    }
    final a = p[3] - 3 * p[2] + 3 * p[1] - p[0];
    final b = 2 * (p[2] - 2 * p[1] + p[0]), c = p[1] - p[0];
    if (a.abs() < 1e-9) return [if (b != 0) -c / b];
    final d = b * b - 4 * a * c;
    if (d < 0) return const [];
    final s = math.sqrt(d);
    return [(-b - s) / (2 * a), (-b + s) / (2 * a)];
  }

  /// Where its lines and curves meet, x then y, as [Canvas.drawRawPoints]
  /// takes them.
  Float32List get corners {
    final out = <double>[];
    var k = 0;
    for (final v in verbs) {
      if (v == closeVerb) continue;
      // The curves' control points come before their end.
      k += v == cubicVerb
          ? 4
          : v == quadVerb
          ? 2
          : 0;
      out
        ..add(points[k])
        ..add(points[k + 1]);
      k += 2;
    }
    return Float32List.fromList(out);
  }

  Path toPath() {
    final p = Path();
    var k = 0;
    for (final v in verbs) {
      switch (v) {
        case moveVerb:
          p.moveTo(points[k], points[k + 1]);
          k += 2;
        case lineVerb:
          p.lineTo(points[k], points[k + 1]);
          k += 2;
        case quadVerb:
          p.quadraticBezierTo(
            points[k],
            points[k + 1],
            points[k + 2],
            points[k + 3],
          );
          k += 4;
        case cubicVerb:
          p.cubicTo(
            points[k],
            points[k + 1],
            points[k + 2],
            points[k + 3],
            points[k + 4],
            points[k + 5],
          );
          k += 6;
        default:
          p.close();
      }
    }
    return p;
  }
}

/// The contours of a new-edition page's text: one [Path] per moveto of the
/// text paths inside `<g id="content">` (verse outlines left out), in
/// document order and in page (viewBox) units. The same order as
/// tools/build_word_boxes.py `read_page`, so the contour numbers in
/// content.db (`tajweed_page`) point at the same shapes.
///
/// The artwork is only read: nothing here changes or redraws the page.
///
/// [wanted] limits the paths built to those contour numbers (all others
/// are still read, to keep the numbering).
Map<int, Path> pageContours(String svg, {Set<int>? wanted}) => {
  for (final MapEntry(:key, :value) in pageContourGeometry(
    svg,
    wanted: wanted,
  ).entries)
    key: value.toPath(),
};

/// [pageContours] as plain data, without dart:ui: what a worker isolate
/// can build.
Map<int, ContourGeometry> pageContourGeometry(String svg, {Set<int>? wanted}) {
  final out = <int, ContourGeometry>{};
  var next = 0;
  final stack = <(_Matrix, bool)>[(_Matrix.identity, false)];
  for (final m in _tag.allMatches(svg)) {
    final closing = m[1] == '/';
    final name = m[2]!;
    final attrs = m[3]!;
    final selfClosing = m[4] == '/';
    if (closing) {
      if (name == 'g' && stack.length > 1) stack.removeLast();
      continue;
    }
    final (parent, parentInContent) = stack.last;
    final matrix = parent.times(_parseTransform(_attr(attrs, 'transform')));
    final inContent = parentInContent || _attr(attrs, 'id') == 'content';
    if (name == 'path') {
      if (inContent && _attr(attrs, 'class') != 'ayahPolygon') {
        final d = _attr(attrs, 'd');
        if (d != null) {
          final first = next;
          // Paths none of whose contours are wanted are only counted.
          final moves = _moves(d);
          if (wanted == null ||
              wanted.any((c) => c >= first && c < first + moves)) {
            for (final (k, g) in _subpathGeometry(
              d,
              wanted == null ? null : (k) => wanted.contains(first + k),
              matrix,
            )) {
              out[first + k] = g;
            }
          }
          next += moves;
        }
      }
      if (!selfClosing) stack.add((matrix, inContent));
    } else if (name == 'g' && !selfClosing) {
      stack.add((matrix, inContent));
    }
  }
  return out;
}

/// The page's printed verse-end markers alone, as the page's content; empty
/// when it has none.
String svgMarkersAsContent(String svg) {
  final group = svg.indexOf('<g id="ayah_markers"');
  final text = svg.indexOf('<g id="content"');
  if (group < 0 || text < group) return '';
  return '${svg.substring(0, group)}<g id="content">'
      '${svg.substring(group, text)}';
}

/// The boxes of the printed verse-end markers, as they are read: row by row,
/// right to left. Each is a ring with its ornament and number inside.
List<Rect> svgMarkerBoxes(String svg) {
  final outlines = [
    for (final c in pageContourGeometry(svgMarkersAsContent(svg)).values)
      c.bounds,
  ]..sort((a, b) => b.longestSide.compareTo(a.longestSide));
  final rings = <Rect>[];
  for (final o in outlines) {
    final i = rings.indexWhere((r) => r.inflate(1).contains(o.center));
    i < 0 ? rings.add(o) : rings[i] = rings[i].expandToInclude(o);
  }
  rings.sort((a, b) {
    final row = a.center.dy - b.center.dy;
    return row.abs() > a.height / 2
        ? row.sign.toInt()
        : b.center.dx.compareTo(a.center.dx);
  });
  return rings;
}

/// The path elements that hold the contours of [pageContourGeometry]: each
/// one's first contour, how many it has, and whether it is filled by the
/// even-odd rule. Contours fill together only with those of their path.
List<({int first, int count, bool evenOdd})> pageContourPaths(String svg) {
  final classes = <String>{
    for (final m in RegExp(
      r'\.([\w-]+)\s*\{[^}]*fill-rule:\s*evenodd',
    ).allMatches(svg))
      m[1]!,
  };
  final out = <({int first, int count, bool evenOdd})>[];
  final stack = <bool>[false];
  var next = 0;
  for (final m in _tag.allMatches(svg)) {
    if (m[1] == '/') {
      if (m[2] == 'g' && stack.length > 1) stack.removeLast();
      continue;
    }
    final attrs = m[3]!;
    final inContent = stack.last || _attr(attrs, 'id') == 'content';
    if (m[2] == 'g') {
      if (m[4] != '/') stack.add(inContent);
      continue;
    }
    final name = _attr(attrs, 'class');
    final d = _attr(attrs, 'd');
    if (inContent && name != 'ayahPolygon' && d != null) {
      final count = _moves(d);
      out.add((
        first: next,
        count: count,
        evenOdd:
            _attr(attrs, 'fill-rule') == 'evenodd' ||
            (_attr(attrs, 'style') ?? '').contains(
              RegExp(r'fill-rule:\s*evenodd'),
            ) ||
            classes.contains(name),
      ));
      next += count;
    }
  }
  return out;
}

final _tag = RegExp(r'<(/?)(g|path)\b([^>]*?)(/?)>');

String? _attr(String attrs, String name) =>
    RegExp('(?:^|\\s)$name="([^"]*)"').firstMatch(attrs)?[1];

final _num = r'[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?';

/// Number of subpaths (movetos) in path data.
int _moves(String d) {
  var n = 0;
  for (var i = 0; i < d.length; i++) {
    final c = d.codeUnitAt(i);
    if (c == 0x4D || c == 0x6D) n++;
  }
  return n;
}

/// SVG path data split at each moveto: (subpath number, path) for each
/// subpath [keep] accepts (all when null).
List<(int, Path)> subpaths(String d, {bool Function(int)? keep}) => [
  for (final (n, g) in subpathGeometry(d, keep: keep)) (n, g.toPath()),
];

bool _isDigit(int c) => c >= 0x30 && c <= 0x39;

/// The tokens of path data, as `[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?`
/// or one of the command letters reads them (anything else is skipped):
/// a command letter's code in [kinds], or 0 and the number in [values].
({List<int> kinds, List<double> values}) _tokens(String d) {
  final kinds = <int>[];
  final values = <double>[];
  final n = d.length;
  int at(int i) => i < n ? d.codeUnitAt(i) : -1;
  var i = 0;
  while (i < n) {
    final c = d.codeUnitAt(i);
    if (_commands.contains(c)) {
      kinds.add(c);
      values.add(0);
      i++;
      continue;
    }
    var j = i;
    if (c == 0x2B || c == 0x2D) j++; // + -
    if (_isDigit(at(j))) {
      while (_isDigit(at(j))) {
        j++;
      }
      if (at(j) == 0x2E) {
        j++;
        while (_isDigit(at(j))) {
          j++;
        }
      }
    } else if (at(j) == 0x2E && _isDigit(at(j + 1))) {
      j += 2;
      while (_isDigit(at(j))) {
        j++;
      }
    } else {
      i++;
      continue;
    }
    if (at(j) == 0x45 || at(j) == 0x65) {
      var k = j + 1;
      if (at(k) == 0x2B || at(k) == 0x2D) k++;
      if (_isDigit(at(k))) {
        while (_isDigit(at(k))) {
          k++;
        }
        j = k;
      }
    }
    kinds.add(0);
    values.add(double.parse(d.substring(i, j)));
    i = j;
  }
  return (kinds: kinds, values: values);
}

/// MmLlHhVvCcSsQqTtZz.
final _commands = {for (final c in 'MmLlHhVvCcSsQqTtZz'.codeUnits) c};

/// [subpaths] as plain data.
List<(int, ContourGeometry)> subpathGeometry(
  String d, {
  bool Function(int)? keep,
}) => _subpathGeometry(d, keep, _Matrix.identity);

/// [subpathGeometry], each point through [m].
List<(int, ContourGeometry)> _subpathGeometry(
  String d,
  bool Function(int)? keep,
  _Matrix m,
) {
  final (:kinds, :values) = _tokens(d);
  final out = <(int, ContourGeometry)>[];
  // The subpath being built, null when it is not kept.
  List<int>? verbs;
  List<double>? points;
  void finish() {
    if (verbs != null) {
      out.last = (
        out.last.$1,
        ContourGeometry(
          Uint8List.fromList(verbs),
          Float64List.fromList(points!),
        ),
      );
    }
  }

  void add(int verb, List<double> xy) {
    if (verbs == null) return;
    verbs.add(verb);
    for (var k = 0; k < xy.length; k += 2) {
      points!
        ..add(m.a * xy[k] + m.c * xy[k + 1] + m.e)
        ..add(m.b * xy[k] + m.d * xy[k + 1] + m.f);
    }
  }

  var n = -1;
  var i = 0;
  int? cmd;
  var x = 0.0, y = 0.0, sx = 0.0, sy = 0.0;
  // Last control point, for the smooth curve commands.
  var cx = 0.0, cy = 0.0;
  int? last;
  double num() {
    if (kinds[i] != 0) {
      throw FormatException('a number expected in path data', d);
    }
    return values[i++];
  }

  const z = 0x5A, bigM = 0x4D, bigL = 0x4C, bigH = 0x48, bigV = 0x56;
  const bigC = 0x43, bigS = 0x53, bigQ = 0x51, bigT = 0x54;
  while (i < kinds.length) {
    if (kinds[i] != 0) {
      cmd = kinds[i++];
      if (cmd == z || cmd == 0x7A) {
        add(ContourGeometry.closeVerb, const []);
        x = sx;
        y = sy;
        last = z;
        continue;
      }
    }
    if (cmd == null) break;
    // Lower case letters are 0x20 above their capitals.
    final rel = cmd >= 0x61;
    final c = rel ? cmd - 0x20 : cmd;
    double ax(double v) => rel ? x + v : v;
    double ay(double v) => rel ? y + v : v;
    switch (c) {
      case bigM:
        final nx = ax(num()), ny = ay(num());
        x = sx = nx;
        y = sy = ny;
        n++;
        finish();
        if (keep == null || keep(n)) {
          verbs = [];
          points = [];
          out.add((n, ContourGeometry(Uint8List(0), Float64List(0))));
          add(ContourGeometry.moveVerb, [x, y]);
        } else {
          verbs = null;
          points = null;
        }
        cmd = rel ? 0x6C : bigL;
      case bigL:
        final nx = ax(num()), ny = ay(num());
        x = nx;
        y = ny;
        add(ContourGeometry.lineVerb, [x, y]);
      case bigH:
        x = ax(num());
        add(ContourGeometry.lineVerb, [x, y]);
      case bigV:
        y = ay(num());
        add(ContourGeometry.lineVerb, [x, y]);
      case bigC:
        final x1 = ax(num()), y1 = ay(num());
        final x2 = ax(num()), y2 = ay(num());
        final nx = ax(num()), ny = ay(num());
        add(ContourGeometry.cubicVerb, [x1, y1, x2, y2, nx, ny]);
        cx = x2;
        cy = y2;
        x = nx;
        y = ny;
      case bigS:
        final smooth = last == bigC || last == bigS;
        final x1 = smooth ? 2 * x - cx : x, y1 = smooth ? 2 * y - cy : y;
        final x2 = ax(num()), y2 = ay(num());
        final nx = ax(num()), ny = ay(num());
        add(ContourGeometry.cubicVerb, [x1, y1, x2, y2, nx, ny]);
        cx = x2;
        cy = y2;
        x = nx;
        y = ny;
      case bigQ:
        final x1 = ax(num()), y1 = ay(num());
        final nx = ax(num()), ny = ay(num());
        add(ContourGeometry.quadVerb, [x1, y1, nx, ny]);
        cx = x1;
        cy = y1;
        x = nx;
        y = ny;
      case bigT:
        final smooth = last == bigQ || last == bigT;
        final x1 = smooth ? 2 * x - cx : x, y1 = smooth ? 2 * y - cy : y;
        final nx = ax(num()), ny = ay(num());
        add(ContourGeometry.quadVerb, [x1, y1, nx, ny]);
        cx = x1;
        cy = y1;
        x = nx;
        y = ny;
      default:
        i++;
    }
    last = c;
  }
  finish();
  return out;
}

/// A 2D affine transform (SVG `matrix(a b c d e f)`).
class _Matrix {
  const _Matrix(this.a, this.b, this.c, this.d, this.e, this.f);

  static const identity = _Matrix(1, 0, 0, 1, 0, 0);

  final double a, b, c, d, e, f;

  _Matrix times(_Matrix n) => _Matrix(
    a * n.a + c * n.b,
    b * n.a + d * n.b,
    a * n.c + c * n.d,
    b * n.c + d * n.d,
    a * n.e + c * n.f + e,
    b * n.e + d * n.f + f,
  );

  Float64List get storage =>
      Float64List.fromList([a, b, 0, 0, c, d, 0, 0, 0, 0, 1, 0, e, f, 0, 1]);
}

_Matrix _parseTransform(String? text) {
  var m = _Matrix.identity;
  if (text == null) return m;
  for (final t in RegExp(r'(\w+)\(([^)]*)\)').allMatches(text)) {
    final v = [
      for (final n in RegExp(_num).allMatches(t[2]!)) double.parse(n[0]!),
    ];
    final n = switch (t[1]) {
      'matrix' => _Matrix(v[0], v[1], v[2], v[3], v[4], v[5]),
      'translate' => _Matrix(1, 0, 0, 1, v[0], v.length > 1 ? v[1] : 0),
      'scale' => _Matrix(v[0], 0, 0, v.length > 1 ? v[1] : v[0], 0, 0),
      _ => _Matrix.identity,
    };
    m = m.times(n);
  }
  return m;
}
