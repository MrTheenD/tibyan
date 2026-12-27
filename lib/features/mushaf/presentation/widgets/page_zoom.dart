import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/ui/responsive.dart';
import '../../../../core/ui/size_reporter.dart';
import '../../../../l10n/app_localizations.dart';
import '../fit_width_scroll.dart';
import 'page_text_scope.dart';

/// A zoom asked for by the keyboard or the Mac's menu.
enum PageZoomCommand { zoomIn, zoomOut, reset }

/// Where the buttons stand at the foot of the page, the first that is free
/// of its text: the end corner, between two facing pages, the start corner.
enum _PillSpot {
  end(1),
  gutter(0),
  start(-1);

  const _PillSpot(this.x);

  final double x;
}

/// Zooms the entire page layer, including its paint overlays and hit targets.
class MushafPageZoom extends StatefulWidget {
  const MushafPageZoom({
    super.key,
    required this.resetToken,
    required this.onZoomChanged,
    required this.child,
    this.spread = false,
    this.fitWidthHeight,
    this.fitWidthStorageKey,
    this.initialScale,
    this.initialOffset,
    this.onTransform,
    this.controls = true,
    this.layout,
    this.isCurrent,
  });

  final Object resetToken;
  final ValueChanged<bool> onZoomChanged;
  final Widget child;
  final bool spread;
  final double? fitWidthHeight;
  final PageStorageKey<String>? fitWidthStorageKey;

  /// A remembered zoom of this page: the scale and the pan as fractions
  /// of the viewport, restored when the page first lays out.
  final double? initialScale;
  final Offset? initialOffset;

  /// Every change of the zoom and the pan (the pan as fractions of the
  /// viewport), for the screen to remember for this page.
  final void Function(double scale, Offset normalized)? onTransform;

  /// The buttons over the page, on a computer or a tablet.
  final bool controls;

  /// What the page's layout follows besides its size (the mushaf, focus
  /// mode): pages alike in it have the buttons in one place, so they do not
  /// move as the pages turn.
  final Object? layout;

  /// Whether this is the page on screen (the pager builds its neighbours
  /// too): the keyboard zooms that one.
  final bool Function()? isCurrent;

  /// Zooms the page on screen; false when no page is.
  static bool send(PageZoomCommand command) {
    for (final s in _MushafPageZoomState._mounted) {
      if (s._onScreen) {
        s._run(command);
        return true;
      }
    }
    return false;
  }

  @override
  State<MushafPageZoom> createState() => _MushafPageZoomState();
}

class _MushafPageZoomState extends State<MushafPageZoom> {
  static const _maxScale = 4.0;
  static const _factor = 1.4;
  double _scale = 1;
  Offset _offset = Offset.zero;
  Offset? _hover;
  bool _needsRestore = true;
  final _fitScroll = GlobalKey<FitWidthScrollState>();
  bool get _zoomed => _scale > 1;

  static final _mounted = <_MushafPageZoomState>{};
  Size? _size;

  static const _pillInset = 8.0;

  /// The least room between the buttons and the text.
  static const _pillGap = 6.0;

  /// The last place found for the buttons: the next page opens with it.
  static ({Object key, _PillSpot spot, double room})? _lastPlace;

  final _pageKey = GlobalKey();
  final _texts = <BuildContext, Rect>{};
  Size? _pill;
  var _spot = _PillSpot.end;

  /// Room kept under the page for the buttons, where its text leaves none
  /// anywhere; and the layout it was measured at.
  double _room = 0;
  Object? _roomKey;
  Object? _placeKey;
  bool _placing = false;

  void _onText(BuildContext from, Rect? rect) {
    if (rect == null ? _texts.remove(from) == null : _texts[from] == rect) {
      return;
    }
    if (rect != null) _texts[from] = rect;
    _placeLater();
  }

  /// Once the frame's pages have all told where their text is.
  void _placeLater() {
    if (_placing) return;
    _placing = true;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => scheduleMicrotask(() {
        _placing = false;
        if (mounted) _placePill();
      }),
    );
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  Rect _pillRect(_PillSpot spot, Size size, Size pill, TextDirection dir) {
    final right = spot.x * (dir == TextDirection.rtl ? -1 : 1);
    final free = size.width - 2 * _pillInset - pill.width;
    return Rect.fromLTWH(
      _pillInset + free * (right + 1) / 2,
      size.height - _pillInset - pill.height,
      pill.width,
      pill.height,
    );
  }

  /// Finds the buttons a place off the text, at the page's own size.
  void _placePill() {
    final size = _size;
    final pill = _pill;
    final key = _placeKey;
    final page = _pageKey.currentContext?.findRenderObject();
    if (size == null || pill == null || key == null || _zoomed) return;
    if (page is! RenderBox || !page.hasSize) return;
    final texts = <Rect>[];
    for (final MapEntry(key: from, value: rect) in _texts.entries) {
      final box = from.mounted ? from.findRenderObject() : null;
      if (box is! RenderBox || !box.attached || !box.hasSize) continue;
      texts.add(MatrixUtils.transformRect(box.getTransformTo(page), rect));
    }
    if (texts.isEmpty) return;
    final dir = Directionality.of(context);
    double over(_PillSpot spot, List<Rect> texts) {
      final box = _pillRect(spot, size, pill, dir).inflate(_pillGap);
      return [
        for (final t in texts)
          if (t.overlaps(box)) t.bottom - box.top,
      ].fold(0, math.max);
    }

    final spots = [
      _spot,
      for (final s in _PillSpot.values)
        if (s != _spot && (widget.spread || s != _PillSpot.gutter)) s,
    ];
    _PillSpot? free(List<Rect> texts) =>
        spots.where((s) => over(s, texts) <= 0).firstOrNull;

    var spot = _spot;
    var room = _room;
    // The window changed: the text as it would be without the room kept.
    final whole = room > 0 && _roomKey != key
        ? free([
            for (final t in texts)
              Rect.fromLTRB(
                t.left - room,
                t.top,
                t.right + room,
                t.bottom + room,
              ),
          ])
        : null;
    if (whole != null) {
      spot = whole;
      room = 0;
    } else if (free(texts) case final s?) {
      spot = s;
    } else {
      spot = spots.reduce((a, b) => over(b, texts) < over(a, texts) ? b : a);
      room = math.min(
        ((room + over(spot, texts)) / 4).ceil() * 4,
        _pillInset + pill.height + _pillGap,
      );
    }
    _roomKey = key;
    if (widget.layout != null) _lastPlace = (key: key, spot: spot, room: room);
    if (spot == _spot && room == _room) return;
    setState(() {
      _spot = spot;
      _room = room;
    });
  }

  @override
  void initState() {
    super.initState();
    if (_mounted.isEmpty) HardwareKeyboard.instance.addHandler(_onKey);
    _mounted.add(this);
  }

  @override
  void dispose() {
    _mounted.remove(this);
    if (_mounted.isEmpty) HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  bool get _onScreen =>
      _size != null &&
      (ModalRoute.isCurrentOf(context) ?? true) &&
      TickerMode.valuesOf(context).enabled &&
      (widget.isCurrent?.call() ?? true);

  /// ⌘ (Ctrl elsewhere) with +, − or 0. By the key's place as well as its
  /// character: an Arabic keyboard gives other characters.
  static bool _onKey(KeyEvent event) {
    if (event is KeyUpEvent) return false;
    final keys = HardwareKeyboard.instance;
    final apple =
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.iOS;
    if (keys.isAltPressed ||
        keys.isMetaPressed != apple ||
        keys.isControlPressed == apple) {
      return false;
    }
    final command = switch ((event.physicalKey, event.logicalKey)) {
      (PhysicalKeyboardKey.equal || PhysicalKeyboardKey.numpadAdd, _) ||
      (
        _,
        LogicalKeyboardKey.add ||
            LogicalKeyboardKey.equal ||
            LogicalKeyboardKey.numpadAdd,
      ) => PageZoomCommand.zoomIn,
      (PhysicalKeyboardKey.minus || PhysicalKeyboardKey.numpadSubtract, _) ||
      (
        _,
        LogicalKeyboardKey.minus || LogicalKeyboardKey.numpadSubtract,
      ) => PageZoomCommand.zoomOut,
      (PhysicalKeyboardKey.digit0 || PhysicalKeyboardKey.numpad0, _) ||
      (
        _,
        LogicalKeyboardKey.digit0 || LogicalKeyboardKey.numpad0,
      ) => PageZoomCommand.reset,
      _ => null,
    };
    return command != null && MushafPageZoom.send(command);
  }

  void _run(PageZoomCommand command) => switch (command) {
    PageZoomCommand.zoomIn => _step(_factor),
    PageZoomCommand.zoomOut => _step(1 / _factor),
    PageZoomCommand.reset => _transform(1, Offset.zero, Offset.zero, _size!),
  };

  void _step(double factor) {
    final size = _size!;
    final anchor =
        _hover ??
        Offset(size.width * (widget.spread ? .75 : .5), size.height / 2);
    _transform(_scale * factor, anchor, anchor, size);
  }

  @override
  void didUpdateWidget(MushafPageZoom oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.resetToken != widget.resetToken) {
      _scale = 1;
      _offset = Offset.zero;
      _hover = null;
      _needsRestore = false;
    }
  }

  /// Restores this page's remembered zoom the first time it lays out.
  void _restore(Size size) {
    _needsRestore = false;
    final s = (widget.initialScale ?? 1).clamp(1.0, _maxScale);
    if (s <= 1) return;
    _scale = s;
    final n = widget.initialOffset;
    _offset = n == null
        ? Offset.zero
        : _bounded(Offset(n.dx * size.width, n.dy * size.height), s, size);
    if (_zoomed) {
      // After the frame: the screen updates its own state on this.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onZoomChanged(_zoomed);
      });
    }
  }

  void _notifyTransform(Size size) {
    final onTransform = widget.onTransform;
    if (onTransform == null) return;
    final offset = _bounded(_offset, _scale, size);
    onTransform(
      _scale,
      Offset(
        size.width == 0 ? 0 : offset.dx / size.width,
        size.height == 0 ? 0 : offset.dy / size.height,
      ),
    );
  }

  Offset _bounded(Offset offset, double scale, Size size) => Offset(
    offset.dx.clamp(size.width * (1 - scale), 0.0),
    offset.dy.clamp(size.height * (1 - scale), 0.0),
  );

  void _transform(double scale, Offset from, Offset to, Size size) {
    final wasZoomed = _zoomed;
    final clamped = scale.clamp(1.0, _maxScale);
    final offset = _bounded(_offset, _scale, size);
    setState(() {
      _offset = _bounded(
        to - (from - offset) * (clamped / _scale),
        clamped,
        size,
      );
      _scale = clamped;
    });
    _notifyTransform(size);
    if (wasZoomed != _zoomed) widget.onZoomChanged(_zoomed);
  }

  void _pan(Offset delta, Size size) {
    final previous = _bounded(_offset, _scale, size);
    _transform(_scale, Offset.zero, delta, size);
    final remainder = delta.dy - (_offset.dy - previous.dy);
    // In landscape the page continues below the fit-width viewport. Once
    // the enlarged viewport reaches its edge, continue through the page.
    _fitScroll.currentState?.panBy(-remainder / _scale);
  }

  Widget _page({required double room}) {
    final height = widget.fitWidthHeight;
    if (height == null) {
      return PageTextScope(
        report: _onText,
        child: Padding(
          padding: EdgeInsets.only(bottom: room),
          child: widget.child,
        ),
      );
    }
    return KeyedSubtree(
      key: widget.fitWidthStorageKey,
      child: FitWidthScroll(
        key: _fitScroll,
        zoomed: _zoomed,
        child: SizedBox(height: height, child: widget.child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final desktop = switch (Theme.of(context).platform) {
      TargetPlatform.macOS ||
      TargetPlatform.windows ||
      TargetPlatform.linux => true,
      _ => false,
    };
    final large = context.isLargeDevice;
    final l = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        if (_needsRestore) _restore(size);
        _size = size;
        final buttons = large && widget.controls;
        if (buttons) {
          final key = (size, widget.spread, widget.layout);
          if (key != _placeKey) {
            _placeKey = key;
            final last = _lastPlace;
            if (last != null && widget.layout != null && last.key == key) {
              _spot = last.spot;
              _room = last.room;
              _roomKey = key;
            } else if (!widget.spread && _spot == _PillSpot.gutter) {
              _spot = _PillSpot.end;
            }
          }
          _placeLater();
        }
        return Stack(
          fit: StackFit.expand,
          children: [
            MouseRegion(
              onHover: desktop ? (event) => _hover = event.localPosition : null,
              child: Listener(
                onPointerSignal: _zoomed
                    ? (event) {
                        if (event is PointerScrollEvent) {
                          GestureBinding.instance.pointerSignalResolver
                              .register(
                                event,
                                (_) => _pan(-event.scrollDelta, size),
                              );
                        }
                      }
                    : null,
                child: RawGestureDetector(
                  behavior: HitTestBehavior.opaque,
                  gestures: {
                    _PagePinch:
                        GestureRecognizerFactoryWithHandlers<_PagePinch>(
                          _PagePinch.new,
                          (recognizer) =>
                              recognizer.onUpdate = (ratio, from, to) =>
                                  _transform(_scale * ratio, from, to, size),
                        ),
                  },
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    dragStartBehavior: DragStartBehavior.down,
                    onPanUpdate: _zoomed
                        ? (details) => _pan(details.delta, size)
                        : null,
                    // Double tap anywhere while zoomed: back to the fit-width
                    // page at once. Only while zoomed, so a verse tap at 1x
                    // is not delayed by the double-tap timeout.
                    onDoubleTap: _zoomed
                        ? () => _transform(1, Offset.zero, Offset.zero, size)
                        : null,
                    child: ClipRect(
                      child: Transform.translate(
                        offset: _bounded(_offset, _scale, size),
                        child: Transform.scale(
                          scale: _scale,
                          alignment: Alignment.topLeft,
                          child: SizedBox.expand(
                            key: _pageKey,
                            child: _page(room: buttons ? _room : 0),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (large ? widget.controls : _zoomed)
              Positioned(
                left: _pillInset,
                right: _pillInset,
                bottom: _pillInset,
                child: Align(
                  alignment: AlignmentDirectional(large ? _spot.x : 1, 1),
                  heightFactor: 1,
                  child: SizeReporter(
                    onSize: (s) {
                      _pill = s;
                      if (large) _placeLater();
                    },
                    child: _GlassPill(
                      children: [
                        if (large) ...[
                          IconButton(
                            tooltip: l.mapZoomOut,
                            onPressed: _zoomed
                                ? () => _step(1 / _factor)
                                : null,
                            icon: const Icon(Icons.remove),
                          ),
                          IconButton(
                            tooltip: l.mapZoomIn,
                            onPressed: _scale < _maxScale
                                ? () => _step(_factor)
                                : null,
                            icon: const Icon(Icons.add),
                          ),
                        ],
                        IconButton(
                          tooltip: l.mushafResetZoom,
                          onPressed: _zoomed
                              ? () => _transform(
                                  1,
                                  Offset.zero,
                                  Offset.zero,
                                  size,
                                )
                              : null,
                          icon: const Icon(Icons.fit_screen_outlined),
                        ),
                      ],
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

/// A strip of clear glass: the page shows through, softened just enough for
/// the buttons to be read over its text.
class _GlassPill extends StatelessWidget {
  const _GlassPill({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    // Asked for more contrast: nearly solid.
    final solid = MediaQuery.highContrastOf(context);
    final radius = BorderRadius.circular(28);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .10),
            blurRadius: 12,
            blurStyle: BlurStyle.outer,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  colors.surface.withValues(alpha: solid ? .95 : .34),
                  colors.surface.withValues(alpha: solid ? .95 : .16),
                ],
              ),
              border: Border.all(
                color: colors.onSurface.withValues(alpha: solid ? .6 : .14),
              ),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: IconTheme.merge(
                data: IconThemeData(color: colors.onSurface),
                child: Row(mainAxisSize: MainAxisSize.min, children: children),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Joins the gesture arena without claiming a single finger. The second
/// finger claims both pointers before either can turn the page or tap a verse.
class _PagePinch extends OneSequenceGestureRecognizer {
  _PagePinch() : super(supportedDevices: {PointerDeviceKind.touch});

  final _points = <int, Offset>{};
  late void Function(double ratio, Offset from, Offset to) onUpdate;

  @override
  String get debugDescription => 'mushaf pinch';

  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      _points.length < 2 && super.isPointerAllowed(event);

  @override
  void handleNonAllowedPointer(PointerDownEvent event) {}

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    _points[event.pointer] = event.localPosition;
    if (_points.length == 2) resolve(GestureDisposition.accepted);
  }

  @override
  void handleEvent(PointerEvent event) {
    if (event is PointerMoveEvent) {
      final old = _points[event.pointer]!;
      _points[event.pointer] = event.localPosition;
      if (_points.length != 2) return;
      final other = _points.entries
          .firstWhere((e) => e.key != event.pointer)
          .value;
      final distance = (old - other).distance;
      if (distance == 0) return;
      onUpdate(
        (event.localPosition - other).distance / distance,
        (old + other) / 2,
        (event.localPosition + other) / 2,
      );
    } else if (event is PointerUpEvent || event is PointerCancelEvent) {
      resolvePointer(event.pointer, GestureDisposition.rejected);
      _points.remove(event.pointer);
      stopTrackingPointer(event.pointer);
    }
  }

  @override
  void rejectGesture(int pointer) {
    resolvePointer(pointer, GestureDisposition.rejected);
    _points.remove(pointer);
    stopTrackingPointer(pointer);
  }

  @override
  void didStopTrackingLastPointer(int pointer) {}
}
