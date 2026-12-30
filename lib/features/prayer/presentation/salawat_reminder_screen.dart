import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/reveal.dart' show reduceMotion;
import '../../../core/ui/app_toast.dart';
import '../../../l10n/app_localizations.dart';
import '../data/adhan_catalog.dart';
import '../data/adhan_downloads.dart';
import '../prayer_providers.dart';
import '../services/prayer_native.dart';
import '../services/prayer_runtime.dart' show prayerNativeProvider;
import 'adhan_portrait.dart';
import 'prayer_times_screen.dart' show prayerTimesLocation;

/// The fraction of the clip played, from the player's position and length
/// (ms). Null while the length is unknown: the bar then waits, it does not
/// guess.
double? salawatReminderFraction({required int pos, required int dur}) {
  if (dur <= 0) return null;
  return (pos / dur).clamp(0.0, 1.0).toDouble();
}

/// «تذكير الصلاة على النبي»: the reminder's clip as it plays, opened from
/// its notification at the point it has reached. It never starts the clip
/// by itself: a clip that ended says so, with a button to play it again.
class SalawatReminderScreen extends ConsumerStatefulWidget {
  const SalawatReminderScreen({super.key});

  static const _gold = Color(0xFFF9D77E);
  static const _goldButton = Color(0xFFFCC45E);
  static const _poll = Duration(milliseconds: 500);

  @override
  ConsumerState<SalawatReminderScreen> createState() =>
      _SalawatReminderScreenState();
}

class _SalawatReminderScreenState extends ConsumerState<SalawatReminderScreen>
    with SingleTickerProviderStateMixin {
  /// The light of the open door: breathes slowly, unless less motion is asked.
  late final AnimationController _light = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );
  Timer? _timer;
  ({int pos, int dur})? _progress;
  bool _reduce = false;

  /// The clip sounded since the screen opened, and the reader has not
  /// stopped it themselves: a player that reports it ended closes the
  /// screen, as the adhan screen does. Opened after the clip had already
  /// ended (the «play» state), it stays until the reader acts.
  bool _heard = false;

  /// The previous poll's position, to tell a clip that ran out (its
  /// position vanished) from one that never started.
  ({int pos, int dur})? _seen;
  bool _stoppedByReader = false;
  bool _closing = false;
  ValueNotifier<bool>? _playingNotifier;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(SalawatReminderScreen._poll, (_) => _refresh());
    final native = ref.read(prayerNativeProvider);
    _playingNotifier = native.playing..addListener(_onPlaying);
    _heard = native.playing.value;
    unawaited(_refresh());
  }

  /// The player's state changed: when a clip that sounded is no longer
  /// playing (and the reader did not press «إيقاف»), the clip ended. The
  /// screen closes on its own, like the adhan screen.
  void _onPlaying() {
    final playing = _playingNotifier?.value ?? false;
    if (playing) {
      _heard = true;
      return;
    }
    if (_heard && !_stoppedByReader) {
      _heard = false;
      unawaited(_finishAndClose());
    }
  }

  /// The clip ran to its end: close the screen (nothing left to stop).
  Future<void> _finishAndClose() async {
    if (_closing || !mounted) return;
    _closing = true;
    _timer?.cancel();
    if (mounted) _leave();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = reduceMotion(context);
    if (reduce == _reduce) return;
    _reduce = reduce;
    if (reduce) {
      _light.stop();
      _light.value = .5;
    } else {
      unawaited(_light.repeat(reverse: true));
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _playingNotifier?.removeListener(_onPlaying);
    _light.dispose();
    super.dispose();
  }

  /// Where the clip is now (Android reports it; elsewhere it is unknown
  /// and the playing flag stands alone).
  Future<void> _refresh() async {
    final p = await ref.read(prayerNativeProvider).playbackProgress();
    if (!mounted) return;
    final was = _seen;
    setState(() {
      _progress = p;
      _seen = p;
      if (p != null) _heard = true;
    });
    // The position vanished after a clip sounded: it ran to its end (this
    // player may only tell through the position). Close, as the adhan does.
    if (p == null && was != null && !_stoppedByReader) {
      final playing = ref.read(prayerNativeProvider).playing.value;
      if (!playing) {
        _heard = false;
        unawaited(_finishAndClose());
      }
    }
  }

  /// Whether a clip sounds now, by the service's events or its position.
  bool get _playing =>
      ref.read(prayerNativeProvider).playing.value || _progress != null;

  /// The reader closed the screen with «X»: the clip stops and its notice
  /// goes with it, then the screen leaves.
  Future<void> _close() async {
    if (_closing) return;
    _closing = true;
    _timer?.cancel();
    _stoppedByReader = true;
    final native = ref.read(prayerNativeProvider);
    try {
      await native.stop().timeout(const Duration(seconds: 2));
    } catch (_) {}
    if (mounted) _leave();
    _closing = false;
  }

  /// Pops, or goes to the prayer times when the screen is the root (the
  /// reminder is shown over home).
  void _leave() {
    final nav = Navigator.maybeOf(context);
    if (nav != null && nav.canPop()) {
      nav.pop();
      return;
    }
    if (GoRouter.maybeOf(context) != null) context.go(prayerTimesLocation);
  }

  /// Ends the clip; the screen then says it ended.
  Future<void> _stop() async {
    _stoppedByReader = true;
    await ref.read(prayerNativeProvider).stop();
    if (mounted) setState(() => _progress = null);
  }

  /// Plays the reminder's clip again, on the reader's own tap.
  Future<void> _playAgain() async {
    final s = ref.read(prayerSettingsProvider);
    final reciter = s.salawatReciter;
    final l = AppLocalizations.of(context);
    final adhan = ref.read(adhanDownloadsProvider);
    if (!adhan.isInstalled(reciter)) {
      unawaited(
        adhan.download(
          reciter,
          label: salawatReciterName(l, reciter, l.localeName == 'ar'),
        ),
      );
      _toast(l.salawatReminderNotLoaded);
      return;
    }
    final file = await adhan.fileOf(reciter, salawatFileName(reciter));
    if (!mounted) return;
    await ref
        .read(prayerNativeProvider)
        .play(
          [file.path],
          title: l.salawatNoticeTitle,
          body: l.salawatAudioName(
            salawatReciterName(l, reciter, l.localeName == 'ar'),
          ),
          volume: s.adhanVolume,
          quiet: true,
        );
  }

  void _toast(String text) {
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(appToast(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final arabic = l.localeName == 'ar';
    final native = ref.watch(prayerNativeProvider);
    final reciter = ref.watch(
      prayerSettingsProvider.select((s) => s.salawatReciter),
    );
    final name = salawatReciterName(l, reciter, arabic);
    return Scaffold(
      backgroundColor: const Color(0xFF0A1640),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // The courtyard: drawn from separate shapes, so it fits any width.
          AnimatedBuilder(
            animation: _light,
            builder: (context, _) => CustomPaint(
              key: const ValueKey('salawat-scene'),
              painter: SalawatCourtyardPainter(light: _light.value),
            ),
          ),
          SafeArea(
            child: ListenableBuilder(
              listenable: Listenable.merge([native.playing, native.muted]),
              builder: (context, _) {
                final playing = _playing;
                final fraction = _progress == null
                    ? null
                    : salawatReminderFraction(
                        pos: _progress!.pos,
                        dur: _progress!.dur,
                      );
                return LayoutBuilder(
                  builder: (context, box) => SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: box.maxHeight - 32,
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              IconButton(
                                key: const ValueKey('salawat-close'),
                                tooltip: l.salawatReminderClose,
                                color: Colors.white,
                                icon: const Icon(Icons.close),
                                onPressed: _close,
                              ),
                              Expanded(
                                child: Text(
                                  l.salawatReminderHeader,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              // Balances the close button, so the title centres.
                              const SizedBox(width: 48),
                            ],
                          ),
                          const SizedBox(height: 40),
                          Semantics(
                            header: true,
                            child: Text(
                              l.salawatNoticeTitle,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: SalawatReminderScreen._gold,
                                fontSize: 42,
                                height: 1.2,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            key: const ValueKey('salawat-reciter-line'),
                            l.adhanByMuezzin(name),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 24),
                          // The sheikh's photo, from the same reciter as his
                          // name above: the shadow lifts it off the sky.
                          DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: .5),
                                  blurRadius: 26,
                                  spreadRadius: 1,
                                  offset: const Offset(0, 12),
                                ),
                              ],
                            ),
                            child: AdhanPortrait(
                              key: const ValueKey('salawat-portrait'),
                              kind: AdhanPartKind.salawat,
                              size: 136,
                            ),
                          ),
                          const SizedBox(height: 30),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 300),
                            // The bar fills from the start of the text
                            // direction (right, in Arabic), as the design
                            // draws it.
                            child: Directionality(
                              textDirection: TextDirection.ltr,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(3),
                                child: LinearProgressIndicator(
                                  key: const ValueKey('salawat-progress'),
                                  value: playing ? fraction : 0,
                                  minHeight: 6,
                                  color: SalawatReminderScreen._gold,
                                  backgroundColor: const Color(0xFF2A5284),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 30),
                          if (playing) ...[
                            FilledButton(
                              key: const ValueKey('salawat-stop'),
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(62),
                                backgroundColor:
                                    SalawatReminderScreen._goldButton,
                                foregroundColor: const Color(0xFF0B0A08),
                                shape: const StadiumBorder(),
                              ),
                              onPressed: _stop,
                              child: Text(
                                l.salawatReminderStop,
                                style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton(
                              key: const ValueKey('salawat-mute'),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(58),
                                foregroundColor: Colors.white,
                                side: BorderSide(
                                  color: Colors.white.withValues(alpha: .65),
                                  width: 1.2,
                                ),
                                shape: const StadiumBorder(),
                              ),
                              onPressed: () => native.toggleMute(),
                              child: Text(
                                native.muted.value
                                    ? l.salawatReminderUnmute
                                    : l.salawatReminderMute,
                              ),
                            ),
                          ] else ...[
                            Text(
                              key: const ValueKey('salawat-ended'),
                              l.salawatReminderEnded,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 16),
                            FilledButton(
                              key: const ValueKey('salawat-play-now'),
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(58),
                                backgroundColor:
                                    SalawatReminderScreen._goldButton,
                                foregroundColor: const Color(0xFF17130C),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              onPressed: _playAgain,
                              child: Text(
                                l.salawatPlay,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// The night courtyard, as in the reminder's design: a navy-blue sky that
/// brightens toward the horizon, three small stars, a gold crescent at the
/// upper right, a dark building block on the far left, a slanted arcade
/// wall with three large pointed arches in the lower third — the left one
/// holding a lit doorway spilling gold across the floor, the middle one
/// dark with a lit inner reveal, the right one open on a sunset horizon
/// with hills — a dark return wall on the far right, and a dark blue
/// perspective floor. Every shape is drawn from the size given, so it fits
/// any width. [light] (0..1) is the doorway's glow.
class SalawatCourtyardPainter extends CustomPainter {
  const SalawatCourtyardPainter({required this.light});

  final double light;

  /// Small points of light in the sky (fractions of width and height).
  static const _stars = [
    (x: .256, y: .654, r: 1.4),
    (x: .701, y: .683, r: 1.3),
    (x: .498, y: .699, r: 1.5),
  ];

  /// The arcade roof band: top and bottom edges slope down from left to
  /// right. Height fractions.
  static const _roofTopLeft = .697;
  static const _roofSlope = .085;
  static const _roofThick = .019;

  /// The wall face's top edge (just under the roof band) and the floor line.
  static const _faceLeft = .716;
  static const _faceSlope = .077;
  static const _floor = .940;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Sky: deep navy up top, brightening to a hazy blue at the horizon.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF052B5A),
            Color(0xFF072F5D),
            Color(0xFF083664),
            Color(0xFF0B3F6F),
            Color(0xFF0F4474),
            Color(0xFF145080),
            Color(0xFF175586),
            Color(0xFF185886),
          ],
          stops: [0, .55, .63, .69, .71, .74, .77, 1],
        ).createShader(Offset.zero & size),
    );

    // Stars: tiny soft points.
    for (final s in _stars) {
      final p = Offset(s.x * w, s.y * h);
      canvas.drawCircle(
        p,
        s.r * 2.4,
        Paint()..color = Colors.white.withValues(alpha: .07),
      );
      canvas.drawCircle(p, s.r, Paint()..color = const Color(0xFFF5EED6));
    }

    // Crescent: a gold disc with a sky-coloured bite at its upper right,
    // as one path.
    final moon = Offset(w * .894, h * .667);
    final r = w * .024;
    final crescent = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: moon, radius: r)),
      Path()..addOval(
        Rect.fromCircle(
          center: moon + Offset(r * .62, -r * .18),
          radius: r * .92,
        ),
      ),
    );
    canvas.drawPath(crescent, Paint()..color = const Color(0xFFF8E3A1));

    // The dark building block on the far left, with its small cornice.
    final leftBlockTop = Path()
      ..moveTo(0, h * .669)
      ..lineTo(w * .088, h * .675)
      ..lineTo(w * .088, h * .957)
      ..lineTo(0, h * .957)
      ..close();
    canvas.drawPath(leftBlockTop, Paint()..color = const Color(0xFF0A1635));
    canvas.drawRect(
      Rect.fromLTRB(0, h * .675, w * .102, h * .688),
      Paint()..color = const Color(0xFF0A1635),
    );

    // The arcade: dark roof band, then the lighter wall face.
    final roof = Path()
      ..moveTo(w * .088, h * (_roofTopLeft + _roofSlope * (.088 - .09)))
      ..lineTo(w, h * (_roofTopLeft + _roofSlope * (1 - .09)))
      ..lineTo(w, h * (_roofTopLeft + _roofSlope * (1 - .09) + _roofThick))
      ..lineTo(
        w * .088,
        h * (_roofTopLeft + _roofSlope * (.088 - .09) + _roofThick),
      )
      ..close();
    canvas.drawPath(roof, Paint()..color = const Color(0xFF0A1635));

    final facePath = Path()
      ..moveTo(w * .088, h * (_faceLeft + _faceSlope * (.088 - .09)))
      ..lineTo(w, h * (_faceLeft + _faceSlope * (1 - .09)))
      ..lineTo(w, h * _floor)
      ..lineTo(w * .088, h * _floor)
      ..close();
    canvas.drawPath(
      facePath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF12234E), Color(0xFF142A56), Color(0xFF16305F)],
        ).createShader(Offset.zero & size),
    );

    // The right return wall: a darker slab at the far right.
    canvas.drawPath(
      Path()
        ..moveTo(w * .939, h * .782)
        ..lineTo(w, h * .768)
        ..lineTo(w, h * _floor)
        ..lineTo(w * .939, h * _floor)
        ..close(),
      Paint()..color = const Color(0xFF0C1D42),
    );

    // ---- Arch 0 (left): dark interior, lit doorway inside. ----
    final a0 = Rect.fromLTRB(w * .106, h * .744, w * .369, h * _floor);
    final arch0 = _domeArch(a0, springY: h * .830);
    canvas.drawPath(arch0, Paint()..color = const Color(0xFF0A1533));
    // The inner recess on the doorway's right, a touch lighter.
    canvas.save();
    canvas.clipPath(arch0);
    canvas.drawRect(
      Rect.fromLTRB(w * .239, h * .846, w * .369, h * _floor),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF1C1D36), Color(0xFF101835), Color(0xFF0E1734)],
        ).createShader(Rect.fromLTRB(w * .239, h * .846, w * .369, h * _floor)),
    );
    // The doorway's dim frame (its pointed top is taller than the gold).
    final frame = _pointedArch(
      Rect.fromLTRB(w * .162, h * .840, w * .240, h * _floor),
    );
    canvas.drawPath(
      frame,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF3C3A4D), Color(0xFF4F444A), Color(0xFF6C5043)],
        ).createShader(Rect.fromLTRB(w * .162, h * .840, w * .240, h * _floor)),
    );
    // The gold door: the left half of the doorway, bright with light.
    final glow = (.55 + .45 * light.clamp(0.0, 1.0)).clamp(0.0, 1.0);
    final doorRect = Rect.fromLTRB(w * .162, h * .850, w * .206, h * _floor);
    final door = _pointedArch(doorRect);
    canvas.drawPath(
      door,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(const Color(0xFFC98438), const Color(0xFFF9BB4E), glow)!,
            Color.lerp(const Color(0xFFD08D40), const Color(0xFFFEC24C), glow)!,
          ],
        ).createShader(doorRect),
    );
    canvas.restore();

    // ---- Arch 1 (middle): dark interior with a lit inner reveal. ----
    final a1 = Rect.fromLTRB(w * .415, h * .765, w * .646, h * _floor);
    final arch1 = _domeArch(a1, springY: h * .825);
    canvas.drawPath(arch1, Paint()..color = const Color(0xFF091432));
    canvas.save();
    canvas.clipPath(arch1);
    // The reveal: a curved band at the right of the opening, lit dusk blue.
    final reveal = Path()
      ..moveTo(w * .633, h * .792)
      ..lineTo(w * .633, h * _floor)
      ..lineTo(w * .547, h * _floor)
      ..cubicTo(w * .548, h * .860, w * .578, h * .816, w * .633, h * .792)
      ..close();
    canvas.drawPath(
      reveal,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF11305A), Color(0xFF11345D), Color(0xFF12375F)],
        ).createShader(a1),
    );
    // The narrow shadow strip between the reveal and the wall face.
    canvas.drawRect(
      Rect.fromLTRB(w * .633, h * .770, w * .646, h * _floor),
      Paint()..color = const Color(0xFF0B1532),
    );
    canvas.restore();

    // ---- Arch 2 (right): open on the sunset horizon and the hills. ----
    final a2 = Rect.fromLTRB(w * .688, h * .793, w * .925, h * _floor);
    final arch2 = _domeArch(a2, springY: h * .845);
    // The dark reveal rim on the right of the opening.
    canvas.drawPath(arch2, Paint()..color = const Color(0xFF0B1837));
    // The opening itself, shifted a touch left of the rim.
    final open = Rect.fromLTRB(w * .688, h * .800, w * .894, h * _floor);
    final openPath = _domeArch(open, springY: h * .850);
    canvas.save();
    canvas.clipPath(openPath);
    canvas.drawRect(
      open,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const [
            Color(0xFF2A709F),
            Color(0xFF357DA8),
            Color(0xFF4F8DAA),
            Color(0xFF86A0A2),
            Color(0xFFC9B78A),
            Color(0xFFE9C37B),
            Color(0xFFFDD073),
            Color(0xFFF4C877),
          ],
          stops: const [0, .14, .28, .50, .70, .82, .93, 1],
        ).createShader(open),
    );
    // The far, lighter hill ridge.
    final farHill = Path()
      ..moveTo(open.left, h * .906)
      ..quadraticBezierTo(w * .73, h * .901, w * .78, h * .907)
      ..quadraticBezierTo(w * .83, h * .912, open.right, h * .906)
      ..lineTo(open.right, h * _floor)
      ..lineTo(open.left, h * _floor)
      ..close();
    canvas.drawPath(farHill, Paint()..color = const Color(0xFF215574));
    // The near, darker hill.
    final nearHill = Path()
      ..moveTo(open.left, h * .918)
      ..quadraticBezierTo(w * .74, h * .914, w * .80, h * .920)
      ..quadraticBezierTo(w * .85, h * .916, open.right, h * .918)
      ..lineTo(open.right, h * _floor)
      ..lineTo(open.left, h * _floor)
      ..close();
    canvas.drawPath(nearHill, Paint()..color = const Color(0xFF032543));
    canvas.restore();

    // ---- Floor ----
    final floorTop = _floor * h;
    canvas.drawRect(
      Rect.fromLTRB(0, floorTop, w, h),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF16335B),
            Color(0xFF10294F),
            Color(0xFF0D244B),
            Color(0xFF0C2247),
          ],
          stops: [0, .14, .42, 1],
        ).createShader(Rect.fromLTRB(0, floorTop, w, h)),
    );
    // The lighter plinth strip at the wall's foot, right of the doorway.
    canvas.drawRect(
      Rect.fromLTRB(w * .37, floorTop, w * .939, h * .949),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: const [
            Color(0xFF142F55),
            Color(0xFF153B64),
            Color(0xFF16406A),
            Color(0xFF143A63),
          ],
        ).createShader(Rect.fromLTRB(w * .37, floorTop, w * .939, h * .949)),
    );
    // The dark block's foot sits on the floor in front of everything.
    canvas.drawRect(
      Rect.fromLTRB(0, floorTop, w * .088, h * .957),
      Paint()..color = const Color(0xFF0A1635),
    );

    // ---- The doorway's light on the floor ----
    final doorL = w * .162;
    final doorR = w * .206;
    final spill = Path()
      ..moveTo(doorL, floorTop)
      ..lineTo(doorR, floorTop)
      ..lineTo(w * .640, h * .965)
      ..lineTo(w * .560, h * .982)
      ..lineTo(w * .300, h * .961)
      ..lineTo(w * .236, h * .950)
      ..close();
    canvas.drawPath(
      spill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color.fromRGBO(255, 204, 84, .98 * glow),
            Color.fromRGBO(236, 168, 74, .82 * glow),
            Color.fromRGBO(150, 114, 76, .58 * glow),
            Color.fromRGBO(70, 82, 104, .38 * glow),
          ],
          stops: const [0, .18, .52, 1],
        ).createShader(Rect.fromLTRB(doorL, floorTop, w * .64, h * .985)),
    );
    // A faint cool sheen beside the beam.
    canvas.drawPath(
      Path()
        ..moveTo(doorR, floorTop)
        ..lineTo(w * .640, h * .965)
        ..lineTo(w * .78, h * .972)
        ..lineTo(w * .46, h * .995)
        ..lineTo(w * .300, h * .961)
        ..close(),
      Paint()..color = Color.fromRGBO(60, 82, 112, .16 * glow),
    );
    // The threshold: a golden bar at the door's foot.
    canvas.drawRect(
      Rect.fromLTRB(
        doorL - w * .01,
        floorTop - h * .003,
        doorR + w * .03,
        floorTop + h * .010,
      ),
      Paint()..color = Color.fromRGBO(255, 190, 85, .85 * glow),
    );
  }

  /// A pointed arch (dome) with straight jambs down to the rect's bottom.
  /// [springY] is where the jambs meet the curved dome.
  Path _domeArch(Rect r, {required double springY}) {
    final cx = r.center.dx;
    final top = r.top;
    return Path()
      ..moveTo(r.left, r.bottom)
      ..lineTo(r.left, springY)
      ..quadraticBezierTo(r.left, top + (springY - top) * .22, cx, top)
      ..quadraticBezierTo(
        r.right,
        top + (springY - top) * .22,
        r.right,
        springY,
      )
      ..lineTo(r.right, r.bottom)
      ..close();
  }

  /// A small pointed doorway: straight sides and a pointed top.
  Path _pointedArch(Rect r) {
    final cx = r.center.dx;
    final spring = r.top + r.height * .38;
    return Path()
      ..moveTo(r.left, r.bottom)
      ..lineTo(r.left, spring)
      ..quadraticBezierTo(r.left, r.top + r.height * .06, cx, r.top)
      ..quadraticBezierTo(r.right, r.top + r.height * .06, r.right, spring)
      ..lineTo(r.right, r.bottom)
      ..close();
  }

  @override
  bool shouldRepaint(SalawatCourtyardPainter old) => old.light != light;
}
