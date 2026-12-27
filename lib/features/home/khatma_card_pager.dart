import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/interface_style.dart';
import '../../core/ui/responsive.dart';
import '../../l10n/app_localizations.dart';
import '../khatma/khatma_providers.dart';
import '../mushaf/presentation/widgets/illuminated_frame.dart'
    show NumberFormatter;

/// The home's khatma cards when two or more are being read: one card each,
/// side by side, the next one's edge showing, with dots under them. The
/// primary khatma is first when the home opens. Swiping only looks: a
/// khatma becomes the primary one when its card is tapped ([card]'s own
/// tap), as it does from the switcher.
class KhatmaCardPager extends StatefulWidget {
  const KhatmaCardPager({
    super.key,
    required this.statuses,
    required this.card,
    required this.onSwitch,
    this.scale = 1,
    this.bleed = 0,
  });

  /// The khatmas being read, two or more, the primary one first.
  final List<KhatmaStatus> statuses;

  /// A khatma's card; `place` says which of them it is, for a screen reader.
  /// A tap on a card that only peeks calls `bringIn` instead of opening it;
  /// null: it is the one shown.
  final Widget Function(KhatmaStatus s, String place, VoidCallback? bringIn)
  card;

  /// All the khatmas, the paused ones too.
  final Future<void> Function() onSwitch;
  final double scale;

  /// The page's margin, which the cards at either side run on into.
  final double bleed;

  @override
  State<KhatmaCardPager> createState() => _KhatmaCardPagerState();
}

class _KhatmaCardPagerState extends State<KhatmaCardPager>
    with AutomaticKeepAliveClientMixin {
  // Opens at the primary khatma, not where it was scrolled to before.
  final _scroll = ScrollController(keepScrollOffset: false);

  /// The order the cards stand in, by uuid: kept while the home is looked
  /// at, though the primary khatma changes.
  late List<String> _order = [for (final s in widget.statuses) s.khatmah.uuid];
  var _at = 0;

  /// From one card's start to the next one's.
  double _step = 0;

  /// The switcher was opened: the khatma chosen there is brought first.
  bool _choosing = false;

  @override
  bool get wantKeepAlive => true;

  static String? _primaryOf(List<KhatmaStatus> l) =>
      l.where((s) => s.khatmah.isPrimary).firstOrNull?.khatmah.uuid;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_moved);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(KhatmaCardPager old) {
    super.didUpdateWidget(old);
    final now = [for (final s in widget.statuses) s.khatmah.uuid];
    final primary = _primaryOf(widget.statuses);
    // Changed in another screen, or in the switcher: as when the home
    // opens. By a tap on a card here (or by a sync): the cards stay put.
    if (primary != null &&
        primary != _primaryOf(old.statuses) &&
        (_choosing || !(ModalRoute.of(context)?.isCurrent ?? true))) {
      _choosing = false;
      _order = now;
      _at = 0;
      _settleAfterFrame();
      return;
    }
    final shown = _order[_at];
    final order = [
      for (final id in _order)
        if (now.contains(id)) id,
      for (final id in now)
        if (!_order.contains(id)) id,
    ];
    if (order.length == _order.length && order.indexOf(shown) == _at) {
      _order = order;
      return;
    }
    _order = order;
    final i = order.indexOf(shown);
    _at = i >= 0 ? i : math.min(_at, order.length - 1);
    _settleAfterFrame();
  }

  void _settleAfterFrame() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted && _scroll.hasClients) _scroll.jumpTo(_offsetOf(_at));
  });

  /// The last card stands at the end, its neighbour's edge before it.
  double _offsetOf(int i) =>
      math.min(i * _step, _scroll.position.maxScrollExtent);

  void _moved() {
    final p = _scroll.position.pixels;
    var at = 0;
    for (var i = 1; i < _order.length; i++) {
      if ((_offsetOf(i) - p).abs() < (_offsetOf(at) - p).abs()) at = i;
    }
    if (at != _at) setState(() => _at = at);
  }

  void _goTo(int i) {
    if (!_scroll.hasClients || i < 0 || i >= _order.length) return;
    final to = _offsetOf(i);
    if (MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(to);
    } else {
      _scroll.animateTo(
        to,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _switch() async {
    _choosing = true;
    try {
      await widget.onSwitch();
    } finally {
      // The change comes with the khatmas read again, a moment later.
      Future<void>.delayed(const Duration(seconds: 1), () => _choosing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l = AppLocalizations.of(context);
    final digits = NumberFormatter(Localizations.localeOf(context));
    final look = context.look;
    final n = _order.length;
    final byId = {for (final s in widget.statuses) s.khatmah.uuid: s};
    String place(int i) => l.khatmaCardOf(digits(i + 1), digits(n));
    const gap = 12.0;
    final peek = 24 * widget.scale;
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth - gap - peek;
        final step = wide + gap;
        if (step != _step) {
          if (_step != 0) _settleAfterFrame();
          _step = step;
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Their shadows are drawn whole.
            ClipRect(
              clipper: _Bleed(widget.bleed, 32),
              child: SingleChildScrollView(
                key: const ValueKey('khatma-cards'),
                controller: _scroll,
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                physics: _CardPhysics(step),
                // Every card as tall as the tallest.
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, id) in _order.indexed) ...[
                        if (i > 0) const SizedBox(width: gap),
                        SizedBox(
                          key: ValueKey(id),
                          width: wide,
                          // Reached with the keyboard: brought in whole.
                          child: Focus(
                            canRequestFocus: false,
                            skipTraversal: true,
                            onFocusChange: (on) {
                              if (on) _goTo(i);
                            },
                            child: widget.card(
                              byId[id]!,
                              place(i),
                              i == _at ? null : () => _goTo(i),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                // As wide as the switcher's button: the dots are centred.
                const SizedBox(width: 48),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (isDesktopPlatform)
                        IconButton(
                          tooltip: l.khatmaCardPrevious,
                          onPressed: _at == 0 ? null : () => _goTo(_at - 1),
                          icon: const Icon(Icons.chevron_left),
                          color: look.sub,
                        ),
                      Flexible(
                        child: _Dots(
                          count: n,
                          at: _at,
                          label: place,
                          onPick: _goTo,
                        ),
                      ),
                      if (isDesktopPlatform)
                        IconButton(
                          tooltip: l.khatmaCardNext,
                          onPressed: _at == n - 1 ? null : () => _goTo(_at + 1),
                          icon: const Icon(Icons.chevron_right),
                          color: look.sub,
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: l.khatmaSwitch,
                  onPressed: _switch,
                  icon: Icon(Icons.swap_vert, color: look.sub),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// A dot for each card, the one shown wide. With more than fit, those
/// around it, smaller at an end that goes on.
class _Dots extends StatelessWidget {
  const _Dots({
    required this.count,
    required this.at,
    required this.label,
    required this.onPick,
  });

  final int count;
  final int at;
  final String Function(int) label;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    return LayoutBuilder(
      builder: (context, box) {
        final most = math.max(1, math.min(7, box.maxWidth ~/ 28));
        final n = math.min(count, most);
        final from = (at - n ~/ 2).clamp(0, count - n);
        final each = math.min(36.0, box.maxWidth / n);
        double small(int i) =>
            i == from && from > 0 || i == from + n - 1 && from + n < count
            ? 4
            : 7;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = from; i < from + n; i++)
              Semantics(
                button: true,
                selected: i == at,
                label: label(i),
                child: InkResponse(
                  key: ValueKey('khatma-dot-$i'),
                  radius: 20,
                  onTap: () => onPick(i),
                  child: SizedBox(
                    width: each,
                    height: 48,
                    child: Center(
                      child: AnimatedContainer(
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 200),
                        width: i == at ? 18 : small(i),
                        height: i == at ? 7 : small(i),
                        decoration: BoxDecoration(
                          color: i == at
                              ? look.accent
                              : look.sub.withValues(alpha: .4),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Comes to rest at a card's start, at most one card on from a fling.
class _CardPhysics extends ScrollPhysics {
  const _CardPhysics(this.step, {super.parent});

  final double step;

  @override
  _CardPhysics applyTo(ScrollPhysics? ancestor) =>
      _CardPhysics(step, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(ScrollMetrics p, double velocity) {
    if (p.outOfRange || step <= 0) {
      return super.createBallisticSimulation(p, velocity);
    }
    final tolerance = toleranceFor(p);
    var at = p.pixels / step;
    if (velocity < -tolerance.velocity) at -= .5;
    if (velocity > tolerance.velocity) at += .5;
    final to = (at.roundToDouble() * step).clamp(
      p.minScrollExtent,
      p.maxScrollExtent,
    );
    if ((to - p.pixels).abs() < tolerance.distance) return null;
    return ScrollSpringSimulation(
      spring,
      p.pixels,
      to,
      velocity,
      tolerance: tolerance,
    );
  }
}

/// Clips [x] past the sides and [y] past the top and the bottom.
class _Bleed extends CustomClipper<Rect> {
  const _Bleed(this.x, this.y);

  final double x, y;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(-x, -y, size.width + x, size.height + y);

  @override
  bool shouldReclip(_Bleed old) => old.x != x || old.y != y;
}
