import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../fit_width_scroll.dart';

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

  @override
  State<MushafPageZoom> createState() => _MushafPageZoomState();
}

class _MushafPageZoomState extends State<MushafPageZoom> {
  static const _maxScale = 4.0;
  static const _step = 1.4;
  double _scale = 1;
  Offset _offset = Offset.zero;
  Offset? _hover;
  bool _needsRestore = true;
  final _fitScroll = GlobalKey<FitWidthScrollState>();
  bool get _zoomed => _scale > 1;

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

  Widget _page() {
    final height = widget.fitWidthHeight;
    if (height == null) return widget.child;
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
    final l = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        if (_needsRestore) _restore(size);
        void step(double factor) {
          final anchor =
              _hover ??
              Offset(size.width * (widget.spread ? .75 : .5), size.height / 2);
          _transform(_scale * factor, anchor, anchor, size);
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
                          child: _page(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (desktop || _zoomed)
              PositionedDirectional(
                end: 8,
                bottom: 8,
                child: Material(
                  color: Theme.of(context).colorScheme.surface,
                  elevation: 2,
                  borderRadius: BorderRadius.circular(28),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (desktop) ...[
                        IconButton(
                          tooltip: l.mapZoomOut,
                          onPressed: _zoomed ? () => step(1 / _step) : null,
                          icon: const Icon(Icons.remove),
                        ),
                        IconButton(
                          tooltip: l.mapZoomIn,
                          onPressed: _scale < _maxScale
                              ? () => step(_step)
                              : null,
                          icon: const Icon(Icons.add),
                        ),
                      ],
                      IconButton(
                        tooltip: l.mushafResetZoom,
                        onPressed: _zoomed
                            ? () =>
                                  _transform(1, Offset.zero, Offset.zero, size)
                            : null,
                        icon: const Icon(Icons.fit_screen_outlined),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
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
