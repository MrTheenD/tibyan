import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/reveal.dart' show reduceMotion;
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

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(SalawatReminderScreen._poll, (_) => _refresh());
    unawaited(_refresh());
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
    _light.dispose();
    super.dispose();
  }

  /// Where the clip is now (Android reports it; elsewhere it is unknown
  /// and the playing flag stands alone).
  Future<void> _refresh() async {
    final p = await ref.read(prayerNativeProvider).playbackProgress();
    if (mounted) setState(() => _progress = p);
  }

  /// Whether a clip sounds now, by the service's events or its position.
  bool get _playing =>
      ref.read(prayerNativeProvider).playing.value || _progress != null;

  /// Leaves the screen. The clip keeps playing.
  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(prayerTimesLocation);
    }
  }

  /// Ends the clip; the screen then says it ended.
  Future<void> _stop() async {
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
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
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
                          const SizedBox(height: 28),
                          Semantics(
                            header: true,
                            child: Text(
                              l.salawatNoticeTitle,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: SalawatReminderScreen._gold,
                                fontSize: 44,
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
                              fontSize: 19,
                            ),
                          ),
                          const SizedBox(height: 22),
                          // The sheikh's photo, from the same reciter as his
                          // name above: the shadow lifts it off the sky.
                          DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: .55),
                                  blurRadius: 30,
                                  spreadRadius: 2,
                                  offset: const Offset(0, 14),
                                ),
                              ],
                            ),
                            child: AdhanPortrait(
                              key: const ValueKey('salawat-portrait'),
                              kind: AdhanPartKind.salawat,
                              size: 170,
                            ),
                          ),
                          const SizedBox(height: 26),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 320),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(3),
                              child: LinearProgressIndicator(
                                key: const ValueKey('salawat-progress'),
                                value: playing ? fraction : 0,
                                minHeight: 6,
                                color: SalawatReminderScreen._gold,
                                backgroundColor: Colors.white.withValues(
                                  alpha: .2,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 28),
                          if (playing) ...[
                            FilledButton(
                              key: const ValueKey('salawat-stop'),
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(58),
                                backgroundColor:
                                    SalawatReminderScreen._goldButton,
                                foregroundColor: const Color(0xFF17130C),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              onPressed: _stop,
                              child: Text(
                                l.salawatReminderStop,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton(
                              key: const ValueKey('salawat-mute'),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(52),
                                foregroundColor: Colors.white,
                                side: BorderSide(
                                  color: Colors.white.withValues(alpha: .55),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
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

/// The night courtyard: a sky with a crescent, three arches over a low
/// wall, and a golden light from the left door. Every shape is drawn from
/// the size given, so it fits any width. [light] (0..1) is the door's glow.
class SalawatCourtyardPainter extends CustomPainter {
  const SalawatCourtyardPainter({required this.light});

  final double light;

  static const _stars = [
    Offset(.10, .12),
    Offset(.28, .22),
    Offset(.46, .10),
    Offset(.63, .26),
    Offset(.20, .40),
    Offset(.92, .30),
    Offset(.55, .42),
    Offset(.78, .50),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Sky: a deep blue gradient.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0A1640), Color(0xFF13306A), Color(0xFF1B3D7E)],
          stops: [0, .6, 1],
        ).createShader(Offset.zero & size),
    );

    // Stars: a few small points.
    final star = Paint()..color = Colors.white.withValues(alpha: .85);
    for (final s in _stars) {
      canvas.drawCircle(Offset(s.dx * w, s.dy * h * .6), 1.4, star);
    }

    // Crescent: a gold disc with a sky-coloured bite, as one path.
    final moon = Offset(w * .87, h * .66);
    final r = w * .03;
    final crescent = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: moon, radius: r)),
      Path()..addOval(
        Rect.fromCircle(
          center: moon + Offset(r * .55, -r * .35),
          radius: r * .9,
        ),
      ),
    );
    canvas.drawPath(crescent, Paint()..color = const Color(0xFFF6D77A));

    // The wall, sloping from left to right.
    final wall = Path()
      ..moveTo(0, h * .68)
      ..lineTo(w, h * .76)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(wall, Paint()..color = const Color(0xFF15306B));

    // Three arches: the left door lit, the middle one dark, the right one
    // open on a dusk horizon.
    final archW = w * .22;
    final archBottom = h * .93;
    final archTop = h * .74;
    final centers = [w * .19, w * .5, w * .81];
    for (var i = 0; i < centers.length; i++) {
      final rect = Rect.fromLTRB(
        centers[i] - archW / 2,
        archTop,
        centers[i] + archW / 2,
        archBottom,
      );
      final shape = _arch(rect);
      final Paint fill;
      if (i == 0) {
        fill = Paint()
          ..shader = RadialGradient(
            center: Alignment.bottomCenter,
            radius: 1.1,
            colors: [
              Color.lerp(
                const Color(0xFF0A1A44),
                const Color(0xFFFFD27A),
                .9 * light.clamp(0.0, 1.0),
              )!,
              const Color(0xFF0A1A44),
            ],
          ).createShader(rect);
      } else if (i == 2) {
        fill = Paint()
          ..shader = const LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Color(0xFFF3B36B), Color(0xFF2C5E9A)],
          ).createShader(rect);
      } else {
        fill = Paint()..color = const Color(0xFF0A1A44);
      }
      canvas.drawPath(shape, fill);
    }

    // The horizon hills seen through the right arch.
    final hills = Path()
      ..moveTo(centers[2] - archW / 2, archBottom - h * .05)
      ..quadraticBezierTo(
        centers[2],
        archBottom - h * .09,
        centers[2] + archW / 2,
        archBottom - h * .04,
      )
      ..lineTo(centers[2] + archW / 2, archBottom)
      ..lineTo(centers[2] - archW / 2, archBottom)
      ..close();
    canvas.drawPath(hills, Paint()..color = const Color(0xFF0E2456));

    // The ground: the courtyard floor, with the door's light spilling on it.
    canvas.drawRect(
      Rect.fromLTRB(0, archBottom, w, h),
      Paint()..color = const Color(0xFF0E2456),
    );
    canvas.drawRect(
      Rect.fromLTRB(0, archBottom, w * .45, h),
      Paint()..color = Color.fromRGBO(255, 210, 122, .08 + .1 * light),
    );
  }

  /// A Moorish arch: straight sides, a rounded top that rises to a point.
  Path _arch(Rect r) => Path()
    ..moveTo(r.left, r.bottom)
    ..lineTo(r.left, r.top + r.width * .5)
    ..quadraticBezierTo(r.left, r.top, r.center.dx, r.top)
    ..quadraticBezierTo(r.right, r.top, r.right, r.top + r.width * .5)
    ..lineTo(r.right, r.bottom)
    ..close();

  @override
  bool shouldRepaint(SalawatCourtyardPainter old) => old.light != light;
}
