import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import '../../../core/ui/settings_guide.dart';
import '../../../core/ui/settings_guides.dart';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import 'qibla_screen.dart' show KaabaBadge, qiblaOk;

/// Half the horizontal field of view of a phone's back camera held upright,
/// degrees (about 60° across).
const qiblaCameraHalfFov = 30.0;

/// Where the Kaaba sits across the view (−1 left edge … 1 right edge) for a
/// signed [turn] to it, or null when it is out of view.
double? kaabaInView(double turn) =>
    turn.abs() > qiblaCameraHalfFov ? null : turn / qiblaCameraHalfFov;

/// The camera view: opened by the user (the permission is asked only now),
/// with a line on the ground toward the Qibla and the Kaaba drawn when it
/// is in view. Denied or unavailable: a note and a way back.
class QiblaCameraView extends StatefulWidget {
  const QiblaCameraView({
    super.key,
    required this.turn,
    required this.aligned,
    required this.onClose,
    this.onCapture,
  });

  /// The signed turn from where the phone points to the Qibla, degrees.
  final double turn;
  final bool aligned;
  final VoidCallback onClose;

  /// «التقط صورة» («أماكني»): the camera's picture and the view's overlay
  /// (the line and the Kaaba as drawn now), to make the room's photo.
  /// Null: no capture button.
  final Future<void> Function(Uint8List picture, ui.Image overlay)? onCapture;

  @override
  State<QiblaCameraView> createState() => _QiblaCameraViewState();
}

enum _Cam { starting, ready, denied, failed }

class _QiblaCameraViewState extends State<QiblaCameraView>
    with WidgetsBindingObserver {
  CameraController? _controller;
  _Cam _state = _Cam.starting;
  final _overlay = GlobalKey();
  bool _shooting = false;

  /// The overlay as it goes into the photo: the green arrow and the Kaaba.
  bool _photo = false;

  /// The overlay as drawn now and the camera's picture, to [onCapture].
  Future<void> _shoot() async {
    final c = _controller;
    final box =
        _overlay.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (c == null || box == null || _shooting) return;
    setState(() {
      _shooting = true;
      _photo = true;
    });
    try {
      await WidgetsBinding.instance.endOfFrame;
      final overlay = await box.toImage(
        pixelRatio: 1280 / math.max(box.size.height, 1),
      );
      if (mounted) setState(() => _photo = false);
      final shot = await c.takePicture();
      final bytes = await shot.readAsBytes();
      unawaited(File(shot.path).delete().then((_) {}, onError: (_) {}));
      await widget.onCapture!(bytes, overlay);
    } on Object catch (e) {
      debugPrint('qibla capture: $e');
    } finally {
      if (mounted) {
        setState(() {
          _shooting = false;
          _photo = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_start());
  }

  Future<void> _start() async {
    try {
      final cams = await availableCameras();
      if (cams.isEmpty) throw CameraException('NoCamera', null);
      final back = cams.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cams.first,
      );
      final c = CameraController(
        back,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await c.initialize();
      if (!mounted) {
        await _release(c);
        return;
      }
      setState(() {
        _controller = c;
        _state = _Cam.ready;
      });
    } on CameraException catch (e) {
      if (!mounted) return;
      setState(
        () => _state = e.code.startsWith('CameraAccess')
            ? _Cam.denied
            : _Cam.failed,
      );
    } catch (_) {
      if (mounted) setState(() => _state = _Cam.failed);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    // The camera is released when the app goes to the background (not on
    // inactive: the permission prompt makes the app inactive).
    if (s == AppLifecycleState.paused && _state == _Cam.ready) {
      widget.onClose();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_controller case final c?) unawaited(_release(c));
    super.dispose();
  }

  /// Closed before its first picture, the Android camera refuses to release
  /// a surface it never had: nothing is left to free.
  static Future<void> _release(CameraController c) async {
    try {
      await c.dispose();
    } on PlatformException catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    final close = OutlinedButton.icon(
      key: const ValueKey('qibla-close-camera'),
      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
      onPressed: widget.onClose,
      icon: const Icon(Icons.explore_outlined),
      label: Text(l.qiblaCloseCamera),
    );
    final Widget body;
    switch (_state) {
      case _Cam.starting:
        body = const SizedBox(
          height: 240,
          child: Center(child: CircularProgressIndicator()),
        );
      case _Cam.denied:
      case _Cam.failed:
        body = Container(
          key: const ValueKey('qibla-camera-denied'),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _state == _Cam.denied
                    ? l.qiblaCameraDenied
                    : l.qiblaCameraUnavailable,
                style: const TextStyle(height: 1.6),
              ),
              if (_state == _Cam.denied)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: SettingsGuideButton(
                    guide: (context) => buildSettingsGuide(
                      context,
                      GuideTopic.camera,
                      open: openAppSystemSettings,
                    ),
                  ),
                ),
            ],
          ),
        );
      case _Cam.ready:
        final c = _controller!;
        final x = kaabaInView(widget.turn);
        body = Semantics(
          label: l.qiblaCameraLabel,
          image: true,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: AspectRatio(
              aspectRatio: 3 / 4,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  FittedBox(
                    fit: BoxFit.cover,
                    clipBehavior: Clip.hardEdge,
                    child: SizedBox(
                      width: c.value.previewSize?.height ?? 300,
                      height: c.value.previewSize?.width ?? 400,
                      child: CameraPreview(c),
                    ),
                  ),
                  // The overlay alone (no camera texture): it goes into the
                  // room's photo as drawn here.
                  RepaintBoundary(
                    key: _overlay,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CustomPaint(
                          painter: QiblaGroundPainter(
                            turn: widget.turn,
                            color: widget.aligned || _photo
                                ? qiblaOk(context)
                                : t.goldText,
                            width: _photo
                                ? 18
                                : widget.aligned
                                ? 12
                                : 8,
                            photo: _photo,
                          ),
                        ),
                        // In the photo the Kaaba always marks the arrow's
                        // end (at the edge when out of view).
                        if (x != null || _photo)
                          Align(
                            alignment: Alignment(
                              x ?? widget.turn.sign * .9,
                              -.25,
                            ),
                            child: KaabaBadge(
                              key: const ValueKey('qibla-camera-kaaba'),
                              size: widget.aligned || _photo ? 96 : 68,
                              plate: Colors.white.withValues(alpha: .9),
                              ring: widget.aligned || _photo
                                  ? qiblaOk(context)
                                  : t.goldText,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        body,
        if (_state == _Cam.ready) ...[
          const SizedBox(height: 8),
          Text(
            l.qiblaCameraHint,
            textAlign: TextAlign.center,
            style: TextStyle(color: t.muted, height: 1.5),
          ),
          if (widget.onCapture != null) ...[
            const SizedBox(height: 8),
            FilledButton.icon(
              key: const ValueKey('qibla-capture'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: _shooting ? null : _shoot,
              icon: _shooting
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.camera_alt_outlined),
              label: Text(l.qiblaTakePhoto),
            ),
          ],
        ],
        const SizedBox(height: 8),
        close,
      ],
    );
  }
}

/// A path on the ground from the bottom centre toward the Qibla on the
/// horizon; out of view, it bends to the edge the user should turn to.
/// [photo]: the arrow saved in a room's photo, solid and edged in white
/// so it reads on any floor.
class QiblaGroundPainter extends CustomPainter {
  QiblaGroundPainter({
    required this.turn,
    required this.color,
    required this.width,
    this.photo = false,
  });

  final double turn;
  final Color color;
  final double width;
  final bool photo;

  @override
  void paint(Canvas canvas, Size size) {
    final x = (turn / qiblaCameraHalfFov).clamp(-1.0, 1.0);
    final start = Offset(size.width / 2, size.height);
    // In the photo the head stops just under the Kaaba drawn above it.
    final end = Offset(
      size.width / 2 + x * size.width / 2 * .9,
      size.height * (photo ? .53 : .42),
    );
    final a = math.atan2(end.dy - start.dy, end.dx - start.dx);
    final head = photo ? width * 3.2 : 34.0;
    Offset at(double da, double len) =>
        end - Offset(math.cos(a + da), math.sin(a + da)) * len;
    final arrow = Path()
      ..moveTo(end.dx, end.dy)
      ..lineTo(at(.5, head).dx, at(.5, head).dy)
      ..lineTo(at(-.5, head).dx, at(-.5, head).dy)
      ..close();
    if (photo) {
      // One solid shaft to the head's base, then the head; white under it.
      final base = end - Offset(math.cos(a), math.sin(a)) * head * .8;
      final edge = Paint()
        ..color = Colors.white
        ..strokeWidth = width + 10
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      final shadow = Paint()
        ..color = Colors.black.withValues(alpha: .3)
        ..strokeWidth = width + 22
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawLine(start, base, shadow);
      canvas.drawLine(start, base, edge);
      canvas.drawPath(
        arrow,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.drawLine(
        start,
        base,
        Paint()
          ..color = color
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawPath(arrow, Paint()..color = color);
      return;
    }
    final halo = Paint()
      ..color = Colors.black.withValues(alpha: .35)
      ..strokeWidth = width + 8
      ..strokeCap = StrokeCap.round;
    final line = Paint()
      ..color = color
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    // Dashed: 4 on, 3 off, in units of the line width.
    final total = (end - start).distance;
    final dir = (end - start) / total;
    final on = width * 2.4, off = width * 1.8;
    for (var d = 0.0; d < total; d += on + off) {
      final p = start + dir * d;
      final q = start + dir * math.min(d + on, total);
      canvas.drawLine(p, q, halo);
      canvas.drawLine(p, q, line);
    }
    // The arrow head at the far end.
    canvas.drawPath(arrow, Paint()..color = color);
  }

  @override
  bool shouldRepaint(QiblaGroundPainter o) =>
      o.turn != turn ||
      o.color != color ||
      o.width != width ||
      o.photo != photo;
}
