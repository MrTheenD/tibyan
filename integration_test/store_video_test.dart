// The app's scenes for the store videos and the site's hero. Each scene is
// drawn, photographed frame by frame and sent to tools/store/frame_server.py
// (tools/store/record.sh runs both).
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:tibyan/core/router/app_router.dart';
import 'package:tibyan/core/settings/app_settings.dart';
import 'package:tibyan/core/settings/settings_controller.dart';
import 'package:tibyan/features/audio/recitation.dart';
import 'package:tibyan/features/hifz/data/memorize_prefs.dart';
import 'package:tibyan/features/hifz/domain/memorize_session.dart';
import 'package:tibyan/features/mushaf/presentation/navigation.dart';
import 'package:tibyan/features/prayer/presentation/adhan_screen.dart';
import 'package:tibyan/features/prayer/presentation/prayer_times_screen.dart';
import 'package:tibyan/features/prayer/presentation/qibla_screen.dart';
import 'package:tibyan/features/suggestions/domain/suggestion.dart'
    show SuggestionKind;
import 'package:tibyan/features/suggestions/suggestion_providers.dart';
import 'package:tibyan/features/tasbih/presentation/styles/misbaha_view.dart';
import 'package:tibyan/features/tasbih/presentation/tasbih_screen.dart';

import 'store_shots_test.dart' show pumpFor, startStoreApp;

const _lang = String.fromEnvironment('SHOTS_LANG', defaultValue: 'ar');

// Where tools/store/frame_server.py listens (10.0.2.2 from the emulator),
// and the width of the pictures sent to it.
const _host = String.fromEnvironment('SHOTS_HOST', defaultValue: '127.0.0.1');
const _port = int.fromEnvironment('SHOTS_PORT', defaultValue: 8765);
const _width = int.fromEnvironment('SHOTS_WIDTH', defaultValue: 886);

// The scenes to film, all when empty.
const _only = String.fromEnvironment('SHOTS_ONLY');

// Another screen's layout, a tablet's or a desktop window's, instead of the
// device's own: `<width>x<height>[x<pixels a point>[x<top padding>]]`.
const _view = String.fromEnvironment('SHOTS_VIEW');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('store video scenes', (t) async {
    // The phone turns slowly until it faces the qibla.
    var heading = 60.0;
    final c = await startStoreApp(
      t,
      compass: (sink) {
        Timer.periodic(const Duration(milliseconds: 40), (_) {
          heading += (136 - heading) * .025;
          sink.success(<double>[heading, heading, 5]);
        });
      },
    );
    final router = c.read(appRouterProvider);
    await c
        .read(settingsProvider.notifier)
        .setLanguage(_lang == 'en' ? LanguageSetting.en : LanguageSetting.ar);
    if (_view.isNotEmpty) {
      final [w, h, ...more] = _view.split('x').map(double.parse).toList();
      final ratio = more.firstOrNull ?? 2.0;
      final pad = more.length > 1 ? more[1] : 0.0;
      t.view.physicalSize = Size(w, h);
      t.view.devicePixelRatio = ratio;
      t.view.padding = FakeViewPadding(top: pad);
      t.view.viewPadding = FakeViewPadding(top: pad);
      await pumpFor(t, const Duration(seconds: 1));
    }
    final size = t.view.physicalSize / t.view.devicePixelRatio;
    Offset at(double x, double y) => Offset(size.width * x, size.height * y);

    // While a scene is filmed, each frame goes to frame_server.py.
    Socket? film;
    var pending = 0;
    Future<void> frame() async {
      await t.pump(const Duration(milliseconds: 16));
      final to = film;
      if (to == null || pending > 3) return;
      final view = t.binding.renderViews.first;
      final layer = view.debugLayer! as OffsetLayer;
      final px = view.flutterView.physicalSize;
      final at = DateTime.now().millisecondsSinceEpoch;
      final image = layer.toImageSync(
        Offset.zero & px,
        pixelRatio: _width / px.width,
      );
      pending++;
      final bytes = await image.toByteData();
      image.dispose();
      to
        ..add((ByteData(8)..setInt64(0, at)).buffer.asUint8List())
        ..add(bytes!.buffer.asUint8List());
      await to.flush();
      pending--;
    }

    Future<void> wait(int ms) async {
      final sw = Stopwatch()..start();
      while (sw.elapsedMilliseconds < ms) {
        await frame();
      }
    }

    Future<void> scene(
      String name,
      String location,
      Future<void> Function() act, {
      int settle = 3000,
    }) async {
      if (_only.isNotEmpty && !_only.split(',').contains(name)) return;
      router.go(location);
      await wait(settle);
      final px = t.view.physicalSize;
      final w = (px.width * (_width / px.width)).ceil();
      final h = (px.height * (_width / px.width)).ceil();
      final to = await Socket.connect(_host, _port);
      to.write('$name $w $h\n');
      film = to;
      try {
        await act();
        // A real prayer time during the filming opens the adhan over the scene.
        if (name != 'adhan' && find.byType(AdhanScreen).evaluate().isNotEmpty) {
          throw StateError('the adhan came on: film it again');
        }
      } catch (e) {
        debugPrint('SCENEFAIL:$name:$e');
      }
      film = null;
      await to.flush();
      await to.close();
      debugPrint('SCENE:$name');
    }

    // Touches go in as the device's own: the test's are drawn on the picture.
    final live = t.binding as LiveTestWidgetsFlutterBinding
      ..shouldPropagateDevicePointerEvents = true;
    void finger(PointerEvent e) => live.handlePointerEvent(e);
    void tapAt(Offset p) {
      finger(PointerAddedEvent(position: p));
      finger(PointerDownEvent(position: p));
      finger(PointerUpEvent(position: p));
      finger(PointerRemovedEvent(position: p));
    }

    // A finger moving from one point to another, in [ms].
    Future<void> drag(
      Offset from,
      Offset to,
      int ms, {
      Curve curve = Curves.easeInOut,
    }) async {
      finger(PointerAddedEvent(position: from));
      finger(PointerDownEvent(position: from));
      var last = from;
      final sw = Stopwatch()..start();
      while (sw.elapsedMilliseconds < ms) {
        final p = curve.transform(sw.elapsedMilliseconds / ms);
        final next = Offset.lerp(from, to, p)!;
        finger(
          PointerMoveEvent(
            position: next,
            delta: next - last,
            timeStamp: sw.elapsed,
          ),
        );
        last = next;
        await frame();
      }
      finger(PointerUpEvent(position: last, timeStamp: sw.elapsed));
      finger(PointerRemovedEvent(position: last));
    }

    await scene('home', '/', () async {
      await wait(1200);
      await drag(at(.5, .75), at(.5, .3), 1400);
      await wait(1600);
    });
    for (final k in SuggestionKind.values) {
      if (k == SuggestionKind.memoryReview) continue;
      await c.read(suggestionStoreProvider).setKindEnabled(k, false);
    }
    c.read(suggestionsRefreshProvider.notifier).bump();
    // The home scene left the page scrolled: back to the suggestion card.
    router.go('/');
    await wait(1000);
    await drag(at(.5, .3), at(.5, .9), 500);
    await wait(1500);
    await scene('suggest', '/', () async {
      await wait(900);
      tapAt(t.getCenter(find.byKey(const ValueKey('suggestion-why')).first));
      await wait(3200);
    });
    await scene('mushaf', mushafLocation(293), () async {
      await wait(1000);
      await drag(at(.12, .5), at(.9, .5), 600, curve: Curves.easeIn);
      await wait(1500);
      await drag(at(.12, .5), at(.9, .5), 600, curve: Curves.easeIn);
      await wait(1500);
    });
    final rec = c.read(recitationProvider.notifier);
    unawaited(rec.play(18, from: 1));
    await scene('listen', mushafLocation(293), () => wait(6500), settle: 5000);
    await rec.stop();
    await scene('tafsir', '/mushaf/tafsir?s=18&a=10', () async {
      await wait(1500);
      await drag(at(.5, .8), at(.5, .35), 1600);
      await wait(1500);
    });
    await c.read(memorizePrefsProvider.notifier).setStyle(MaskStyle.firstWord);
    await scene('memorize', '/mushaf?page=293&memorize=1&n=1', () async {
      await wait(1200);
      for (var i = 0; i < 3; i++) {
        final b = find.text(_lang == 'en' ? 'Reveal verse' : 'اكشف الآية');
        if (b.evaluate().isNotEmpty) tapAt(t.getCenter(b.first));
        await wait(1000);
      }
    });
    await scene('prayer', prayerTimesLocation, () => wait(3000));
    await scene(
      'adhan',
      '$prayerTimesLocation/adhan?p=maghrib',
      () => wait(4500),
    );
    await scene('adhkar', '$prayerTimesLocation/adhkar-library', () async {
      await wait(1200);
      await drag(at(.5, .75), at(.5, .5), 1200);
      await wait(1300);
    }, settle: 5000);
    heading = 60;
    await scene('qibla', qiblaLocation, () => wait(5000), settle: 1500);
    await scene('tasbih', tasbihLocation, () async {
      final centre = t.getCenter(find.byType(MisbahaView).first);
      for (var i = 0; i < 9; i++) {
        tapAt(centre);
        await wait(480);
      }
    }, settle: 4000);
    live.shouldPropagateDevicePointerEvents = false;
    final end = await Socket.connect(_host, _port);
    end.write('end 0 0\n');
    await end.flush();
    await end.close();
  });
}
