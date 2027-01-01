import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

/// The checks of the writing lines, the faint text and the printed pages,
/// on pictures alone: nothing here asks the app where it drew. For the audit
/// of every page (test/tools/print_audit_test.dart).

/// A picture as ink: how far each pixel is from the ground, 0 to 255.
class Ink {
  Ink(this.at, this.width) : height = at.length ~/ width;

  final Uint8List at;
  final int width;
  final int height;

  /// From a picture drawn on a light ground, its first pixel.
  factory Ink.ofRgba(ByteData px, int width) {
    int light(int i) =>
        299 * px.getUint8(i) +
        587 * px.getUint8(i + 1) +
        114 * px.getUint8(i + 2);
    final ground = light(0);
    final out = Uint8List(px.lengthInBytes ~/ 4);
    for (var i = 0; i < out.length; i++) {
      out[i] = ((ground - light(i * 4)).abs() ~/ 1000).clamp(0, 255);
    }
    return Ink(out, width);
  }

  /// Each [n] by [n] pixels brought to one, their mean.
  Ink smaller(int n) {
    final w = width ~/ n, h = height ~/ n;
    final out = Uint8List(w * h);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        var sum = 0;
        for (var j = 0; j < n; j++) {
          final from = (y * n + j) * width + x * n;
          for (var i = from; i < from + n; i++) {
            sum += at[i];
          }
        }
        out[y * w + x] = (sum / (n * n)).round();
      }
    }
    return Ink(out, w);
  }

  /// From a grey picture on white (a PGM file's bytes).
  factory Ink.ofPgm(Uint8List file) {
    var at = 0;
    String word() {
      while (file[at] <= 32) {
        at++;
      }
      // A comment, as Ghostscript writes: to the end of its line.
      while (file[at] == 0x23) {
        at = file.indexOf(10, at) + 1;
      }
      final from = at;
      while (file[at] > 32) {
        at++;
      }
      return String.fromCharCodes(file, from, at);
    }

    if (word() != 'P5') throw const FormatException('not a PGM');
    final width = int.parse(word());
    word();
    if (word() != '255') throw const FormatException('not 8 bits');
    final px = Uint8List.sublistView(file, at + 1);
    final out = Uint8List(px.length);
    for (var i = 0; i < out.length; i++) {
      out[i] = 255 - px[i];
    }
    return Ink(out, width);
  }
}

/// A line of the page on a picture: its band, and whether it is one of the
/// page's text (not a surah's header or a basmala), by the verses on it.
typedef PageRow = ({Rect band, bool text});

/// What a check found wrong, in words; empty when all is well.
typedef Faults = List<String>;

String _at(num x, num y) => '(${x.round()},${y.round()})';

/// The writing lines of a page: [lines] is the picture with them, [kept] the
/// same page with only what stays (headers, basmala, markers), [all] the
/// whole page. [pitch] is the height of a line, [markers] the verse-end
/// markers' boxes, both on the picture.
///
/// - what is kept is as it is on the whole page, no darker;
/// - [lines] is [kept] and level strokes, nothing else;
/// - one stroke level for each row of text, none for any other;
/// - it lies a little under the middle of the row's ink, as much in every
///   row of the page;
/// - it runs from the row's first ink to its last, no farther than the
///   page's text, and is broken only at markers;
/// - it stays clear of the markers and of what is kept.
///
/// [signs] are the boxes of coloured signs of the page's divisions, on the
/// picture: nothing in them is text to be written.
Faults checkWritingLines({
  List<Rect> signs = const [],
  required Ink all,
  required Ink kept,
  required Ink lines,
  required List<PageRow> rows,
  required List<Rect> markers,
  required double pitch,
  required bool opening,
}) {
  final w = all.width, h = all.height;
  final faults = <String>[];

  var dark = 0, darkAt = 0;
  for (var i = 0; i < all.at.length; i++) {
    if (kept.at[i] > all.at[i] + 24 && dark++ == 0) darkAt = i;
  }
  if (dark > 0) {
    faults.add('kept ink darker: $dark px at ${_at(darkAt % w, darkAt ~/ w)}');
  }

  // -- strokes, and nothing else ------------------------------------------
  final stroke = Uint8List(w * h);
  final onRow = Int32List(h);
  var lost = 0, lostAt = 0;
  for (var i = 0; i < stroke.length; i++) {
    final d = lines.at[i] - kept.at[i];
    if (d > 12) {
      stroke[i] = 1;
      onRow[i ~/ w]++;
    } else if (d < -24) {
      if (lost++ == 0) lostAt = i;
    }
  }
  if (lost > 0) {
    faults.add('kept ink gone: $lost px at ${_at(lostAt % w, lostAt ~/ w)}');
  }
  final levels = <(int, int)>[];
  for (var y = 0; y < h; y++) {
    if (onRow[y] == 0) continue;
    final from = y;
    while (y < h && onRow[y] > 0) {
      y++;
    }
    levels.add((from, y));
  }

  // -- the rows of text, by their ink ---------------------------------------
  bool text(int i) =>
      all.at[i] - kept.at[i] > 60 &&
      !signs.any((r) => r.contains(Offset(i % w + 0.5, i ~/ w + 0.5)));
  final found =
      <({Rect band, double middle, int left, int right, int from, int to})>[];
  for (final (n, row) in rows.indexed) {
    final y0 = math.max(0, row.band.top.round());
    final y1 = math.min(h, row.band.bottom.round());
    // The letters' bodies: marks of the rows above and below reach in.
    final c0 = math.max(y0, (row.band.center.dy - pitch * 0.3).round());
    final c1 = math.min(y1, (row.band.center.dy + pitch * 0.3).round());
    var left = w, right = -1, columns = 0;
    for (var x = 0; x < w; x++) {
      for (var y = c0; y < c1; y++) {
        if (text(y * w + x)) {
          left = math.min(left, x);
          right = x;
          columns++;
          break;
        }
      }
    }
    final inked = columns > pitch * 0.3;
    if (inked != row.text) {
      faults.add(
        'row $n: the verses say ${row.text ? 'text' : 'no text'}, '
        'its ink $columns columns',
      );
    }
    if (!inked) continue;
    // From end to end the tails count too, which the middle does not have.
    final low = math.min(y1, (row.band.center.dy + pitch * 0.45).round());
    var from = left, to = right;
    for (var y = c0; y < low; y++) {
      for (var x = 0; x < w; x++) {
        if ((x < from || x > to) && text(y * w + x)) {
          from = math.min(from, x);
          to = math.max(to, x);
        }
      }
    }
    var sum = 0, at = 0.0;
    for (var y = y0; y < y1; y++) {
      for (var x = left; x <= right; x++) {
        final i = y * w + x;
        if (text(i)) {
          final v = all.at[i] - kept.at[i];
          sum += v;
          at += v * (y + 0.5);
        }
      }
    }
    found.add((
      band: row.band,
      middle: at / sum,
      left: left,
      right: right,
      from: from,
      to: to,
    ));
  }
  if (found.isEmpty) return faults..add('no row of text');

  // -- one level for each -----------------------------------------------------
  final own = List.filled(found.length, -1);
  for (final (n, (y0, y1)) in levels.indexed) {
    if (y1 - y0 > math.max(3, pitch * 0.05)) {
      faults.add('a stroke ${y1 - y0} px high at y $y0');
    }
    final y = (y0 + y1) / 2;
    final r = found.indexWhere((f) => f.band.top <= y && y < f.band.bottom);
    if (r < 0) {
      faults.add('a line at y $y0, not on a row of text');
    } else if (own[r] >= 0) {
      faults.add('a second line on the row at y ${found[r].middle.round()}');
    } else {
      own[r] = n;
    }
  }
  final drops = <double>[];
  for (final (r, f) in found.indexed) {
    if (own[r] < 0) {
      faults.add('no line on the row at y ${f.middle.round()}');
      continue;
    }
    final (y0, y1) = levels[own[r]];
    drops.add(((y0 + y1) / 2 - f.middle) / pitch);
  }
  if (drops.isEmpty) return faults;
  final usual = ([...drops]..sort())[drops.length ~/ 2];
  if (usual < 0 || usual > 0.3) {
    faults.add('the lines lie ${usual.toStringAsFixed(2)} of a row under it');
  }
  for (final d in drops) {
    if ((d - usual).abs() > 0.15) {
      faults.add(
        'a line ${d.toStringAsFixed(2)} of a row under its row, the page\'s '
        '${usual.toStringAsFixed(2)}',
      );
    }
  }

  // -- from the first ink of the row to the last ------------------------------
  List<Rect> markersOf(Rect band) => [
    for (final m in markers)
      if (band.top <= m.center.dy && m.center.dy < band.bottom) m,
  ];
  var blockLeft = double.infinity, blockRight = 0.0;
  for (final f in found) {
    for (final m in markersOf(f.band)) {
      blockLeft = math.min(blockLeft, m.left);
      blockRight = math.max(blockRight, m.right);
    }
    // All the text's ink: a mark can be the outermost of a row.
    for (var y = f.band.top.round(); y < f.band.bottom.round(); y++) {
      if (y < 0 || y >= h) continue;
      for (var x = 0; x < w && x < blockLeft; x++) {
        if (text(y * w + x)) blockLeft = x.toDouble();
      }
      for (var x = w - 1; x >= 0 && x + 1 > blockRight; x--) {
        if (text(y * w + x)) blockRight = x + 1.0;
      }
    }
  }
  for (final (r, f) in found.indexed) {
    if (own[r] < 0) continue;
    final name = 'row at y ${f.middle.round()}';
    final (y0, y1) = levels[own[r]];
    final on = markersOf(f.band);
    bool drawn(int x) {
      for (var y = y0; y < y1; y++) {
        if (stroke[y * w + x] != 0) return true;
      }
      return false;
    }

    final parts = <(int, int)>[];
    for (var x = 0; x < w; x++) {
      if (!drawn(x)) continue;
      final from = x;
      while (x < w && drawn(x)) {
        x++;
      }
      parts.add((from, x));
    }
    final first = parts.first.$1, last = parts.last.$2;
    final rowLeft = on.fold(f.from.toDouble(), (a, m) => math.min(a, m.left));
    final rowRight = on.fold(f.to + 1.0, (a, m) => math.max(a, m.right));
    // On a page of full lines a row that all but fills the page is given its
    // whole width; a centred or a short one its own.
    final past = opening ? pitch * 0.15 : pitch * 0.65;
    if (first < rowLeft - past || last > rowRight + past) {
      faults.add('$name: past its text, $first-$last of $rowLeft-$rowRight');
    }
    if (first < blockLeft - pitch * 0.1 || last > blockRight + pitch * 0.1) {
      faults.add('$name: past the page\'s text, $first-$last');
    }
    for (var i = 1; i < parts.length; i++) {
      final a = parts[i - 1].$2, b = parts[i].$1;
      final within = on.where((m) => m.center.dx > a && m.center.dx < b);
      final room = within.fold(0.0, (s, m) => s + m.width);
      if (within.isEmpty || b - a > room + pitch * 0.45 * within.length) {
        faults.add('$name: broken at $a-$b, markers ${within.length}');
      }
    }
    // Every letter of the row has the line under it, or beside it when it
    // is squeezed in by a marker.
    final near = (pitch * 0.3).round();
    final c0 = math.max(0, (f.band.center.dy - pitch * 0.3).round());
    final c1 = math.min(h, (f.band.center.dy + pitch * 0.3).round());
    for (var x = f.left; x <= f.right; x++) {
      var letter = false;
      for (var y = c0; y < c1 && !letter; y++) {
        letter = text(y * w + x);
      }
      if (!letter) continue;
      if (parts.any((p) => x >= p.$1 - near && x < p.$2 + near)) continue;
      if (on.any(
        (m) => x >= m.left - pitch * 0.25 && x <= m.right + pitch * 0.25,
      )) {
        continue;
      }
      faults.add('$name: no line under its text at x $x');
      break;
    }
    // Clear of the markers, all their width, and of the ink kept.
    for (final m in on) {
      if (parts.any((p) => p.$1 < m.right + 1 && p.$2 > m.left - 1)) {
        faults.add('$name: the line touches the marker at ${_at(m.left, y0)}');
      }
    }
    touch:
    for (var y = math.max(1, y0); y < math.min(h - 1, y1); y++) {
      for (var x = math.max(1, first); x < math.min(w - 1, last); x++) {
        if (stroke[y * w + x] == 0) continue;
        for (final i in [
          y * w + x - 1,
          y * w + x + 1,
          (y - 1) * w + x,
          (y + 1) * w + x,
        ]) {
          if (kept.at[i] > 60) {
            faults.add('$name: the line touches kept ink at ${_at(x, y)}');
            break touch;
          }
        }
      }
    }
  }
  return faults;
}

/// The faint text: [faint] is [all] at [strength], but [kept] as it is.
/// Every pixel is asked for, within [off] of what it must be: so no piece is
/// missing, moved, or darker than the rest.
Faults checkFaint({
  required Ink all,
  required Ink kept,
  required Ink faint,
  required double strength,
  int off = 10,
}) {
  var wrong = 0, worst = 0, at = 0;
  for (var i = 0; i < all.at.length; i++) {
    final a = all.at[i], k = kept.at[i], f = faint.at[i];
    // What is kept, and what of the pixel the words add to it, weak.
    // Where the two touch a printer shows both; the screen, at a marker's own
    // edge, the marker alone, which is so no darker for them.
    final least = k > 0 ? k.toDouble() : a * strength;
    final most = k + math.max(0, a - k) * strength;
    final miss = math.max(least - f, f - most).ceil();
    if (miss > off) {
      wrong++;
      if (miss > worst) {
        worst = miss;
        at = i;
      }
    }
  }
  final w = all.width;
  return [
    if (wrong > 0)
      'faint text: $wrong px not as they must be, by $worst at '
          '${_at(at % w, at ~/ w)}',
  ];
}

/// What of a page printed with its words faint is the page's own ink: [faint]
/// is that and [strength] of what [all] has besides. A word left too dark
/// shows in it, where the page printed with lines has nothing.
Ink keptOf(Ink all, Ink faint, double strength) {
  final out = Uint8List(all.at.length);
  for (var i = 0; i < out.length; i++) {
    out[i] = ((faint.at[i] - strength * all.at[i]) / (1 - strength))
        .round()
        .clamp(0, 255);
  }
  return Ink(out, all.width);
}

/// The page [lines] without its writing lines: where it has more than [kept],
/// that. In the [places] of what is kept there is no line, and what is there
/// is its own but for the ends of one; anywhere else even the light rim of a
/// stroke is the line's.
Ink withoutLines(Ink lines, Ink kept, Iterable<Rect> places) {
  final own = _inside(lines, places);
  return Ink(
    Uint8List.fromList([
      for (final (i, v) in lines.at.indexed)
        v > kept.at[i] + (own[i] == 1 ? 12 : 0) ? kept.at[i] : v,
    ]),
    lines.width,
  );
}

/// 1 for each pixel of [ink] in one of [places], or a pixel or two beside it.
Uint8List _inside(Ink ink, Iterable<Rect> places) {
  final w = ink.width;
  final out = Uint8List(ink.at.length);
  for (final r in places) {
    final x0 = math.max(0, (r.left - 2).floor());
    final x1 = math.min(w, (r.right + 2).ceil());
    if (x1 <= x0) continue;
    for (
      var y = math.max(0, (r.top - 2).floor());
      y < math.min(ink.height, (r.bottom + 2).ceil());
      y++
    ) {
      out.fillRange(y * w + x0, y * w + x1, 1);
    }
  }
  return out;
}

/// The ink of [kept] outside [places] (headers, basmala, markers), beyond
/// a pixel or two of rim: letters that should have been hidden.
Faults checkKeptPlaces(Ink kept, List<Rect> places) {
  final w = kept.width;
  final in_ = _inside(kept, places);
  var n = 0, at = 0;
  for (var i = 0; i < in_.length; i++) {
    if (in_[i] == 0 && kept.at[i] > 40) {
      if (n++ == 0) at = i;
    }
  }
  return [if (n > 0) 'text left: $n px at ${_at(at % w, at ~/ w)}'];
}

/// The verse-end [markers] of [all] are in [kept], full and in full strength:
/// what is inside each one's ring, clear of a letter that touches it.
/// Where [letter] says that one reaches in is not looked at, as long as that
/// is no more than its tip: a twentieth of the marker's ink.
Faults checkMarkers(
  Ink all,
  Ink kept,
  Iterable<Rect> markers, {
  bool Function(Rect marker, int x, int y)? letter,
}) {
  final faults = <String>[];
  for (final m in markers) {
    final rx = m.width * 0.4, ry = m.height * 0.4;
    var ink = 0, weak = 0, tip = 0;
    for (var y = (m.center.dy - ry).ceil(); y < m.center.dy + ry; y++) {
      for (var x = (m.center.dx - rx).ceil(); x < m.center.dx + rx; x++) {
        final dx = (x + 0.5 - m.center.dx) / rx;
        final dy = (y + 0.5 - m.center.dy) / ry;
        if (dx * dx + dy * dy > 1) continue;
        final i = y * all.width + x;
        if (all.at[i] > 60) ink++;
        if (all.at[i] - kept.at[i] <= 24) continue;
        if (letter?.call(m, x, y) ?? false) {
          tip++;
        } else {
          weak++;
        }
      }
    }
    final at = _at(m.center.dx, m.center.dy);
    if (ink == 0) faults.add('no marker at $at');
    if (tip * 20 > ink) weak += tip;
    if (weak > 0) faults.add('marker weak at $at: $weak px');
  }
  return faults;
}

/// Two pictures of one page drawn by two programs, whose edges are smoothed
/// each in its own way: every pixel of each is within [off] of the darkest
/// and the lightest that the other has there or right beside it.
Faults checkSame(Ink a, Ink b, String what, {int off = 40}) {
  if (a.width != b.width || a.height != b.height) {
    return ['$what: ${a.width}x${a.height} against ${b.width}x${b.height}'];
  }
  final w = a.width, h = a.height;
  var wrong = 0, worst = 0, at = 0;
  void against(Uint8List p, Uint8List q) {
    for (var y = 1; y < h - 1; y++) {
      for (var i = y * w + 1; i < y * w + w - 1; i++) {
        final v = p[i];
        if ((v - q[i]).abs() <= off) continue;
        var lo = 255, hi = 0;
        for (final j in [i - w, i, i + w]) {
          for (var k = j - 1; k <= j + 1; k++) {
            final o = q[k];
            if (o < lo) lo = o;
            if (o > hi) hi = o;
          }
        }
        final miss = math.max(lo - v, v - hi);
        if (miss > off) {
          wrong++;
          if (miss > worst) {
            worst = miss;
            at = i;
          }
        }
      }
    }
  }

  against(a.at, b.at);
  against(b.at, a.at);
  return [
    if (wrong > 0)
      '$what: $wrong px differ, by $worst at ${_at(at % w, at ~/ w)}',
  ];
}
