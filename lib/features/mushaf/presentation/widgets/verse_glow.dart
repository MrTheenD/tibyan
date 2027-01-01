import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/reveal.dart';

/// One outline around a verse that takes [rows] (one box per line, on
/// screen): the boxes of neighbouring lines are joined, so a verse over
/// several lines is one shape. Lines with nothing above one another (a
/// verse that ends one line and starts the next at the other side) stay
/// apart.
Path verseOutline(List<Rect> rows, {double radius = 6, double inflate = 2}) {
  if (rows.isEmpty) return Path();
  final sorted = [...rows]..sort((a, b) => a.center.dy.compareTo(b.center.dy));
  // Edges a few pixels apart (letters end where they end) are one edge.
  final snap = sorted.first.height * .3;
  final minLeft = sorted.map((r) => r.left).reduce(math.min);
  final maxRight = sorted.map((r) => r.right).reduce(math.max);
  final lines = [
    for (final r in sorted)
      Rect.fromLTRB(
        (r.left - minLeft < snap ? minLeft : r.left) - inflate,
        r.top,
        (maxRight - r.right < snap ? maxRight : r.right) + inflate,
        r.bottom,
      ),
  ];
  // Runs of lines that touch: next to each other, with some width shared.
  final runs = <List<Rect>>[
    [lines.first],
  ];
  for (final r in lines.skip(1)) {
    final last = runs.last.last;
    final near = r.top - last.bottom < math.max(r.height, last.height) * .9;
    final shared = math.min(r.right, last.right) - math.max(r.left, last.left);
    near && shared > radius * 2 ? runs.last.add(r) : runs.add([r]);
  }
  final path = Path();
  for (final run in runs) {
    // Where each line ends downward: halfway to the next.
    double edge(int i) => i == 0
        ? run.first.top - inflate
        : i == run.length
        ? run.last.bottom + inflate
        : (run[i - 1].bottom + run[i].top) / 2;
    final points = <Offset>[];
    for (var i = 0; i < run.length; i++) {
      points
        ..add(Offset(run[i].right, edge(i)))
        ..add(Offset(run[i].right, edge(i + 1)));
    }
    for (var i = run.length - 1; i >= 0; i--) {
      points
        ..add(Offset(run[i].left, edge(i + 1)))
        ..add(Offset(run[i].left, edge(i)));
    }
    _addRounded(path, _corners(points), radius);
  }
  return path;
}

/// [points] without the ones a straight edge passes through.
List<Offset> _corners(List<Offset> points) {
  final n = points.length;
  bool flat(Offset a, Offset b, Offset c) =>
      (a.dx - b.dx).abs() < .01 && (b.dx - c.dx).abs() < .01 ||
      (a.dy - b.dy).abs() < .01 && (b.dy - c.dy).abs() < .01;
  final unique = [
    for (var i = 0; i < n; i++)
      if ((points[i] - points[(i + 1) % n]).distance > .01) points[i],
  ];
  final m = unique.length;
  return [
    for (var i = 0; i < m; i++)
      if (!flat(unique[(i - 1 + m) % m], unique[i], unique[(i + 1) % m]))
        unique[i],
  ];
}

void _addRounded(Path path, List<Offset> p, double radius) {
  final n = p.length;
  if (n < 3) return;
  for (var i = 0; i < n; i++) {
    final a = p[(i - 1 + n) % n], b = p[i], c = p[(i + 1) % n];
    final r = math.min(
      radius,
      math.min((a - b).distance, (c - b).distance) / 2,
    );
    final from = b + (a - b) / (a - b).distance * r;
    final to = b + (c - b) / (c - b).distance * r;
    i == 0 ? path.moveTo(from.dx, from.dy) : path.lineTo(from.dx, from.dy);
    path.quadraticBezierTo(b.dx, b.dy, to.dx, to.dy);
  }
  path.close();
}

/// The verse a search (or a link) landed on: a gold outline that glows
/// three times, then stays as a light one until it is taken away. With
/// less motion asked for it is still from the start. It lies in a layer of
/// its own, so the page under it is not drawn again as it glows, and takes
/// no touches.
class VerseGlow extends StatefulWidget {
  /// Around [rows], the verse's lines on screen.
  const VerseGlow({super.key, required List<Rect> this.rows});

  /// Around the whole of the widget it fills.
  const VerseGlow.box({super.key}) : rows = null;

  final List<Rect>? rows;

  static const duration = Duration(milliseconds: 3500);
  static const pulses = 3;

  @override
  State<VerseGlow> createState() => VerseGlowState();
}

class VerseGlowState extends State<VerseGlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _run = AnimationController(
    vsync: this,
    duration: VerseGlow.duration,
  );

  /// Whether it is glowing now (tests).
  @visibleForTesting
  bool get glowing => _run.isAnimating;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      _run.value = 1;
    } else if (_run.value == 0 && !_run.isAnimating) {
      _run.forward();
    }
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _GlowPainter(
          run: _run,
          rows: widget.rows,
          gold: context.tokens.mode.isLight
              ? const Color(0xFFB87A08)
              : const Color(0xFFF0C24B),
        ),
      ),
    ),
  );
}

class _GlowPainter extends CustomPainter {
  _GlowPainter({required this.run, required this.rows, required this.gold})
    : super(repaint: run);

  final Animation<double> run;
  final List<Rect>? rows;
  final Color gold;

  @override
  void paint(Canvas canvas, Size size) {
    final path = verseOutline(
      rows ?? [(Offset.zero & size).deflate(4)],
      radius: rows == null ? 12 : 6,
    );
    // 0 … 1 … 0, three times, then the calm outline.
    final wave = run.value >= 1
        ? 0.0
        : (1 - math.cos(run.value * VerseGlow.pulses * 2 * math.pi)) / 2;
    // The first moment is already visible; the last pulse dies into calm.
    void stroke(double width, double alpha) => canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = width
        ..color = gold.withValues(alpha: alpha),
    );

    // Wide, faint strokes for the light around it: no blur filter, which
    // costs a pass of its own on every frame.
    if (wave > 0) {
      canvas.drawPath(
        path,
        Paint()..color = gold.withValues(alpha: .10 * wave),
      );
      stroke(14, .10 * wave);
      stroke(10, .14 * wave);
      stroke(6, .22 * wave);
    }
    stroke(1.6 + .9 * wave, .6 + .4 * wave);
  }

  @override
  bool shouldRepaint(_GlowPainter old) => old.rows != rows || old.gold != gold;
}
