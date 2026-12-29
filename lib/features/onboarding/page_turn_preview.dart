import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../core/settings/app_settings.dart';
import '../mushaf/presentation/widgets/page_turn_effect.dart';

/// A tiny open mushaf whose page turns, over and over, with [effect]: the
/// first-run chooser and «إعدادات المصحف» show each page-turn effect with
/// one of these.
///
/// It follows the reader's page-turn effect on a spread (two facing pages,
/// right to left): the earlier spread's right page stays, its left page is
/// the leaf, and the later spread lies under it. The same geometry draws
/// each effect: the flat turn, the leaf hinged at the spine in perspective
/// with its light and shadow, the fold and the curling roll from the free
/// edge, and the fade. With animations turned off
/// (MediaQuery.disableAnimations) it stands still.
class PageTurnPreview extends StatefulWidget {
  const PageTurnPreview({
    super.key,
    required this.effect,
    required this.paper,
    required this.ink,
    required this.accent,
    this.width = 120,
  });

  final PageTurn effect;
  final Color paper;
  final Color ink;
  final Color accent;
  final double width;

  /// One loop: rest, turn, rest, turn back.
  static const period = Duration(milliseconds: 3200);

  @override
  State<PageTurnPreview> createState() => _PageTurnPreviewState();
}

class _PageTurnPreviewState extends State<PageTurnPreview>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: PageTurnPreview.period,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c
        ..stop()
        ..value = 0.35;
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// 0 → 1 → 0 over a loop, resting at each end.
  static double _progress(double t) {
    double turn(double x) => Curves.easeInOut.transform(x.clamp(0.0, 1.0));
    if (t < .2) return 0;
    if (t < .45) return turn((t - .2) / .25);
    if (t < .7) return 1;
    if (t < .95) return 1 - turn((t - .7) / .25);
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.width;
    final h = w * .72;
    return ExcludeSemantics(
      child: SizedBox(
        width: w,
        height: h,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => CustomPaint(
            painter: _SpreadPainter(
              effect: widget.effect,
              t: _progress(_c.value),
              paper: widget.paper,
              ink: widget.ink,
              accent: widget.accent,
            ),
          ),
        ),
      ),
    );
  }
}

/// The little spread, drawn for one frame.
class _SpreadPainter extends CustomPainter {
  _SpreadPainter({
    required this.effect,
    required this.t,
    required this.paper,
    required this.ink,
    required this.accent,
  });

  final PageTurn effect;

  /// Turn progress (0 at the earlier spread, 1 at the later one).
  final double t;
  final Color paper;
  final Color ink;
  final Color accent;

  /// The earlier spread's lines, and the later spread's (its right page
  /// carries the gold band so the turn is easy to follow).
  static const _earlierSeed = 5;
  static const _laterSeed = 23;

  @override
  void paint(Canvas canvas, Size size) {
    final half = size.width / 2;
    final left = Rect.fromLTWH(0, 0, half, size.height);
    final right = Rect.fromLTWH(half, 0, half, size.height);
    final full = Offset.zero & size;
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(full, const Radius.circular(4)));
    // The spine, under the pages.
    canvas.drawLine(
      Offset(half, 0),
      Offset(half, size.height),
      Paint()
        ..color = ink.withValues(alpha: .25)
        ..strokeWidth = .8,
    );
    switch (effect) {
      case PageTurn.fade:
        _fade(canvas, left, right);
      case PageTurn.normal:
        _turn(canvas, size, left, right, flat: true);
      case PageTurn.curl:
        _turn(canvas, size, left, right, flat: false);
      case PageTurn.fold:
        _fold(canvas, size, left, right, bend: false);
      case PageTurn.bend:
        _fold(canvas, size, left, right, bend: true);
    }
    canvas.restore();
  }

  /// One mini page: paper and right-aligned lines; the later spread's
  /// right page opens on a gold band.
  void _page(Canvas canvas, Rect r, {required int seed, bool band = false}) {
    canvas.drawRect(r, Paint()..color = paper);
    final pad = r.width * .14;
    final line = Paint()
      ..color = ink.withValues(alpha: .38)
      ..strokeWidth = math.max(1.0, r.height * .022)
      ..strokeCap = StrokeCap.round;
    const rows = 7;
    final top = r.top + r.height * .14;
    final step = (r.height - 2 * r.height * .14) / (rows - 1);
    for (var i = 0; i < rows; i++) {
      final y = top + step * i;
      if (band && i == 1) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(
              r.left + pad,
              y - step * .35,
              r.right - pad,
              y + step * .35,
            ),
            Radius.circular(step * .2),
          ),
          Paint()..color = accent.withValues(alpha: .55),
        );
        continue;
      }
      final short = (i * 37 + seed) % 5 == 0;
      final start = r.left + (short ? r.width * .42 : pad);
      canvas.drawLine(Offset(start, y), Offset(r.right - pad, y), line);
    }
  }

  /// Draws [draw] clipped to [clip], at [alpha].
  void _withAlpha(Canvas canvas, Rect clip, double alpha, VoidCallback draw) {
    if (alpha <= 0) return;
    canvas.save();
    canvas.clipRect(clip);
    final layered = alpha < 1;
    if (layered) {
      canvas.saveLayer(
        clip,
        Paint()..color = Color.fromARGB((255 * alpha).round(), 0, 0, 0),
      );
    }
    draw();
    if (layered) canvas.restore();
    canvas.restore();
  }

  /// «تلاشي»: the later spread fades in, its left page over the first half
  /// of the turn and its right page over the second (as on a spread).
  void _fade(Canvas canvas, Rect left, Rect right) {
    final a = (2 * t).clamp(0.0, 1.0);
    final b = (2 * t - 1).clamp(0.0, 1.0);
    _page(canvas, left, seed: _laterSeed);
    _page(canvas, right, seed: _laterSeed, band: true);
    _withAlpha(
      canvas,
      left,
      1 - a,
      () => _page(canvas, left, seed: _earlierSeed),
    );
    _withAlpha(
      canvas,
      right,
      1 - b,
      () => _page(canvas, right, seed: _earlierSeed),
    );
  }

  /// «عادي» ([flat]) and «قلب ثلاثي الأبعاد»: one leaf hinged at the
  /// spine. Its first half lifts the earlier spread's left page (free edge
  /// rising toward the reader) uncovering the later spread's left page; its
  /// second half lays the later spread's right page down over the earlier
  /// spread's right page. The 3D turn adds light at the free edge and a
  /// shadow on the page under it; the flat turn adds neither.
  void _turn(
    Canvas canvas,
    Size size,
    Rect left,
    Rect right, {
    required bool flat,
  }) {
    final lifting = t < .5;
    final angle = lifting ? -t * math.pi : (1 - t) * math.pi;
    final lift = flat ? 0.0 : math.sin(t * math.pi);
    _page(canvas, left, seed: _laterSeed);
    if (lifting) {
      if (lift > 0) _shadeAtSpine(canvas, left, lift, leftHalf: true);
      _leaf(
        canvas,
        size,
        leafRect: left,
        angle: angle,
        lift: lift,
        flat: flat,
        seed: _earlierSeed,
        lifting: true,
      );
      return;
    }
    _page(canvas, right, seed: _earlierSeed);
    if (lift > 0) _shadeAtSpine(canvas, right, lift, leftHalf: false);
    _leaf(
      canvas,
      size,
      leafRect: right,
      angle: angle,
      lift: lift,
      flat: flat,
      seed: _laterSeed,
      band: true,
      lifting: false,
    );
  }

  /// One half turned about the spine by [angle] in perspective (as
  /// [PageTurnEffect.spreadLeafTransform] does), with the leaf's own light:
  /// dark in the bend at the spine, lit at its free edge.
  void _leaf(
    Canvas canvas,
    Size size, {
    required Rect leafRect,
    required double angle,
    required double lift,
    required bool flat,
    required int seed,
    required bool lifting,
    bool band = false,
  }) {
    canvas.save();
    canvas.transform(
      PageTurnEffect.spreadLeafTransform(angle, size, flat: flat).storage,
    );
    canvas.clipRect(leafRect);
    _page(canvas, leafRect, seed: seed, band: band);
    if (!flat && lift > 0) {
      canvas.drawRect(
        leafRect,
        Paint()
          ..shader = LinearGradient(
            begin: lifting ? Alignment.centerRight : Alignment.centerLeft,
            end: lifting ? Alignment.centerLeft : Alignment.centerRight,
            colors: [
              Color.fromRGBO(0, 0, 0, 0.25 * lift),
              const Color(0x00000000),
              Color.fromRGBO(255, 255, 255, 0.15 * lift),
            ],
            stops: const [0, 0.4, 1],
          ).createShader(leafRect),
      );
    }
    canvas.restore();
  }

  /// The lifted leaf's shadow on the still half, deepest at the spine.
  void _shadeAtSpine(
    Canvas canvas,
    Rect half,
    double lift, {
    required bool leftHalf,
  }) {
    final from = Offset(leftHalf ? half.right : half.left, 0);
    final far = Offset(leftHalf ? half.left : half.right, 0);
    canvas.drawRect(
      half,
      Paint()
        ..shader = ui.Gradient.linear(
          from,
          far,
          [Color.fromRGBO(0, 0, 0, 0.28 * lift), const Color(0x00000000)],
          [0, 0.15 + 0.25 * lift],
        ),
    );
  }

  /// «انحناء خفيف» and «انحناء الورقة»: the earlier spread's left page
  /// folds or rolls from its free edge (the left) over the right page; the
  /// fold line is slanted mid-turn, as a page held by its lower corner is.
  /// The lifted part uncovers the later spread's left page, and the flap
  /// shows the later spread's right page where it will lie, shaded where it
  /// bends, with its shadow on the page under it.
  void _fold(
    Canvas canvas,
    Size size,
    Rect left,
    Rect right, {
    required bool bend,
  }) {
    final full = Offset.zero & size;
    final fold = Fold(t, Size(left.width, size.height), true);
    // The later spread, underneath.
    _page(canvas, left, seed: _laterSeed);
    _page(canvas, right, seed: _laterSeed, band: true);
    if (fold.t <= 0) return;
    // The earlier spread, everywhere the fold has not lifted it.
    canvas.save();
    canvas.clipPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(full),
        Path.combine(PathOperation.union, fold.lifted, fold.flap),
      ),
    );
    _page(canvas, left, seed: _earlierSeed);
    _page(canvas, right, seed: _earlierSeed);
    canvas.restore();
    // The fold's shade on the uncovered page, deepest at the fold.
    final from = fold.top + (fold.bottom - fold.top) / 2;
    final reach =
        (bend ? 0.22 : 0.16) *
            left.width *
            math.sin(fold.t.clamp(0.0, 1.0) * math.pi) +
        4;
    canvas.save();
    canvas.clipPath(fold.lifted);
    canvas.drawRect(
      left,
      Paint()
        ..shader = ui.Gradient.linear(from, from - fold.across * reach, const [
          Color(0x4D000000),
          Color(0x00000000),
        ]),
    );
    canvas.restore();
    // The flap's shadow beyond it.
    canvas.save();
    canvas.clipPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(full),
        Path.combine(PathOperation.union, fold.flap, fold.lifted),
      ),
    );
    canvas.drawPath(
      fold.flap.shift(fold.across * 3),
      Paint()
        ..color = const Color(0x40000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.restore();
    // The flap: the paper's back, showing the later spread's right page
    // mirrored across the fold, as it lies when the fold reaches the spine.
    canvas.save();
    canvas.clipPath(fold.flap);
    canvas.drawRect(full, Paint()..color = paper);
    final mirror = Matrix4.translationValues(2 * left.width, 0, 0)
      ..multiply(Matrix4.diagonal3Values(-1, 1, 1));
    canvas.transform((fold.reflection..multiply(mirror)).storage);
    _page(canvas, right, seed: _laterSeed, band: true);
    canvas.restore();
    // The bend: dark at the fold, a light band along the roll, lighter at
    // its edge.
    final flapReach = fold.t * left.width;
    canvas.save();
    canvas.clipPath(fold.flap);
    canvas.drawRect(
      full,
      Paint()
        ..shader = ui.Gradient.linear(
          from,
          from + fold.across * flapReach,
          bend
              ? const [
                  Color(0x4D000000),
                  Color(0x1FFFFFFF),
                  Color(0x00000000),
                  Color(0x1AFFFFFF),
                ]
              : const [Color(0x33000000), Color(0x00000000), Color(0x22FFFFFF)],
          bend ? const [0, 0.3, 0.65, 1] : const [0, 0.45, 1],
        ),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SpreadPainter old) =>
      old.effect != effect ||
      old.t != t ||
      old.paper != paper ||
      old.ink != ink ||
      old.accent != accent;
}
