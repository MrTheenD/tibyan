// Store screenshots (Play, App Store, AppGallery, Microsoft Store): the
// app's main screens on a real device or simulator, in the language given
// by --dart-define=SHOTS_LANG=ar|en (Arabic by default), the «مخطوطة» look
// and the light mode.
//
//   flutter test integration_test/store_shots_test.dart -d <device> \
//     --dart-define=SHOTS_LANG=ar,en \
//     [--dart-define=SHOTS_SIZE=raw-tab10=1600x2560+48]
//
// It changes the device's own app data (settings, reading place, prayer
// place): run it on a simulator or a test install made for it. Each
// picture is printed as base64 lines «PNG:<name>:<chunk>» and
// «PNGEND:<name>»; tools/store/join_shots.py joins them into files.
import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';

import 'package:tibyan/app.dart';
import 'package:tibyan/features/mushaf/mushaf_providers.dart'
    show userDatabaseProvider;
import 'package:tibyan/core/router/app_router.dart';
import 'package:tibyan/core/settings/app_settings.dart';
import 'package:tibyan/core/settings/settings_controller.dart';
import 'package:tibyan/core/theme/interface_style.dart';
import 'package:tibyan/features/adhkar/presentation/adhkar_screen.dart';
import 'package:tibyan/features/audio/ayah_repeat_sheet.dart';
import 'package:tibyan/features/audio/recitation.dart';
import 'package:tibyan/features/hifz/data/memorize_prefs.dart';
import 'package:tibyan/features/khatm_dua/khatm_dua.dart';
import 'package:tibyan/features/khatma/domain/day.dart';
import 'package:tibyan/features/khatma/domain/khatmah.dart' show Khatmah;
import 'package:tibyan/features/khatma/khatma_providers.dart'
    show khatmahBookProvider;
import 'package:tibyan/features/hifz/domain/memorize_session.dart';
import 'package:tibyan/features/mushaf/presentation/navigation.dart';
import 'package:tibyan/features/mushaf/presentation/study_preview.dart'
    show showStudyPreview;
import 'package:tibyan/features/prayer/data/prayer_log_repository.dart';
import 'package:tibyan/features/prayer/domain/prayer_settings.dart';
import 'package:tibyan/features/prayer/prayer_providers.dart';
import 'package:tibyan/features/prayer/presentation/prayer_times_screen.dart';
import 'package:tibyan/features/prayer/presentation/prayer_tracker_screen.dart';
import 'package:tibyan/features/prayer/presentation/qibla_screen.dart';
import 'package:tibyan/features/suggestions/domain/suggestion.dart'
    show SuggestionKind;
import 'package:tibyan/features/suggestions/suggestion_providers.dart';
import 'package:tibyan/features/tasbih/presentation/styles/misbaha_view.dart';
import 'package:tibyan/features/tasbih/presentation/tasbih_screen.dart';
import 'package:tibyan/features/tasbih/tasbih_settings.dart';
import 'package:tibyan/features/share_image/share_preview_screen.dart';
import 'package:tibyan/features/word_study/word_study_sheet.dart';
import 'package:tibyan/main.dart' as app;

import '../test/tools/render_hifz_progress_test.dart' show seed;

// One or more languages, comma-separated.
const _langs = String.fromEnvironment('SHOTS_LANG', defaultValue: 'ar');
var _lang = 'ar';

// Windows drawn off screen on any device at 2 pixels per point, each
// `<folder>=<width>x<height>+<status bar pixels>`, comma-separated, e.g.
// `raw-desktop=2880x1800+0,raw-tab10=1600x2560+48`. The pictures of each go
// to its folder. Empty: the device's own screen, in the folder itself.
const _sizes = String.fromEnvironment('SHOTS_SIZE');
var _folder = '';

// Only these pictures (comma-separated names, e.g. 09-qibla). Empty: all.
const _only = String.fromEnvironment('SHOTS_ONLY');

/// [name] is wanted: SHOTS_ONLY lists whole names or their numbers.
bool _wanted(String name) =>
    _only.isEmpty ||
    _only.split(',').any((o) => o == name || o == name.split('-').first);

Future<void> pumpFor(WidgetTester t, Duration d) async {
  final end = DateTime.now().add(d);
  while (DateTime.now().isBefore(end)) {
    await t.pump(const Duration(milliseconds: 16));
  }
}

Future<void> snap(
  WidgetTester t,
  String name, {
  Duration wait = const Duration(seconds: 3),
}) async {
  if (!_wanted(name)) {
    await pumpFor(t, const Duration(milliseconds: 300));
    return;
  }
  await pumpFor(t, wait);
  final view = t.binding.renderViews.first;
  final layer = view.debugLayer! as OffsetLayer;
  final px = view.flutterView.physicalSize;
  final image = await layer.toImage(Offset.zero & px, pixelRatio: 1);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  final b64 = base64Encode(bytes!.buffer.asUint8List());
  for (var i = 0; i < b64.length; i += 2000) {
    // ignore: avoid_print
    print(
      'PNG:$_folder$_lang-$name:${b64.substring(i, (i + 2000).clamp(0, b64.length))}',
    );
    if (i % 200000 == 0) await Future<void>.delayed(Duration.zero);
  }
  // ignore: avoid_print
  print('PNGEND:$_folder$_lang-$name');
}

/// Starts the app and sets it for the pictures: «مخطوطة», light, Surah
/// Al-Kahf, Cairo, a reader with some history. [compass] feeds the heading.
Future<ProviderContainer> startStoreApp(
  WidgetTester t, {
  void Function(MockStreamHandlerEventSink sink) compass = _facingQibla,
}) async {
  // Simulators have no compass: a phone in Cairo turned to the qibla.
  t.binding.defaultBinaryMessenger.setMockStreamHandler(
    const EventChannel('hemanthraj/flutter_compass'),
    MockStreamHandler.inline(onListen: (_, sink) => compass(sink)),
  );
  unawaited(app.main());
  while (find.byType(TibyanApp).evaluate().isEmpty) {
    await t.pump(const Duration(milliseconds: 100));
  }
  await pumpFor(t, const Duration(seconds: 3));
  final skip = find.byKey(const ValueKey('onboarding-skip-all'));
  if (skip.evaluate().isNotEmpty) {
    await t.tap(skip);
    await pumpFor(t, const Duration(seconds: 2));
  }
  final c = ProviderScope.containerOf(t.element(find.byType(TibyanApp)));
  final s = c.read(settingsProvider.notifier);

  await s.setInterfaceStyle(InterfaceStyle.makhtuta);
  await s.setMode(ModeSetting.light);
  await s.setEdition(MushafEdition.madina1441);
  // The «تبيان» heritage page frame.
  await s.setStyle('zakhrafa');
  // «هل صليت؟» shows in its own picture only.
  await s.setHomeCard(HomeCard.prayed, false);
  final db = c.read(userDatabaseProvider);
  // A reader with some memorization and a khatma under way.
  if ((await db.select(db.recitationSessions).get()).isEmpty) {
    await seed(db);
    final today = Day.today();
    final book = await c.read(khatmahBookProvider.future);
    await book.create(
      Khatmah(
        uuid: '5f0c7a52-1d6e-4a3b-9c11-7a2e4b8d9f10',
        title: 'ختمة',
        startDate: today,
        targetDate: today.add(29),
        isPrimary: true,
      ),
    );
  }
  // A week of logged prayers.
  final log = c.read(prayerLogRepositoryProvider);
  final now = DateTime.now();
  for (var d = 0; d < 7; d++) {
    final day = DateTime(now.year, now.month, now.day - d);
    for (final p in obligatoryPrayers) {
      // Today: only the prayers that are past at any hour of a working day.
      if (d == 0 && p != PrayerKind.fajr) continue;
      await log.mark(
        day,
        p,
        (d + p.index) % 3 == 0 ? PrayedHow.jamaah : PrayedHow.onTime,
      );
    }
  }
  // Reading Surah Al-Kahf, so home shows where the reader stopped.
  await db.savePosition(
    edition: 'madina1441',
    view: 'page',
    surah: 18,
    ayah: 1,
    page: 293,
  );
  // Prayer times (and the qibla) for Cairo.
  await c
      .read(prayerSettingsProvider.notifier)
      .update(
        (x) => x.copyWith(
          enabled: true,
          place: const PrayerPlace(
            name: 'Cairo',
            arabicName: 'القاهرة',
            country: 'EG',
            lat: 30.0444,
            lon: 31.2357,
            timeZone: 'Africa/Cairo',
          ),
        ),
      );
  final ts = c.read(tasbihSettingsProvider.notifier);
  await ts.setStyle(TasbihStyle.misbaha);
  await ts.setRender(MisbahaRender.real);
  await ts.setMaterial(BeadMaterial.amber);
  return c;
}

void _facingQibla(MockStreamHandlerEventSink sink) =>
    sink.success(<double>[136, 136, 5]);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('store screenshots', (t) async {
    final c = await startStoreApp(t);
    final s = c.read(settingsProvider.notifier);
    final router = c.read(appRouterProvider);
    for (final size in _sizes.split(',')) {
      if (size.isNotEmpty) {
        final m = RegExp(r'^([\w-]+)=(\d+)x(\d+)\+(\d+)$').firstMatch(size)!;
        _folder = '${m[1]}/';
        t.view.physicalSize = Size(double.parse(m[2]!), double.parse(m[3]!));
        t.view.devicePixelRatio = 2;
        final pad = FakeViewPadding(top: double.parse(m[4]!));
        t.view.padding = pad;
        t.view.viewPadding = pad;
      }
      for (_lang in _langs.split(',')) {
        await s.setLanguage(
          _lang == 'en' ? LanguageSetting.en : LanguageSetting.ar,
        );
        await _pictures(t, c, router);
      }
    }
  });
}

/// Every picture, in the language and the size set.
Future<void> _pictures(
  WidgetTester t,
  ProviderContainer c,
  GoRouter router,
) async {
  final s = c.read(settingsProvider.notifier);
  BuildContext nav() => router.routerDelegate.navigatorKey.currentContext!;
  // A picture that fails is reported and skipped, the rest go on.
  Future<void> shot(
    String name,
    Future<void> Function() open, {
    int wait = 4,
  }) async {
    if (!_wanted(name)) return;
    try {
      await open();
      await snap(t, name, wait: Duration(seconds: wait));
    } catch (e) {
      // ignore: avoid_print
      print('SHOTFAIL:$name:$e');
    }
  }

  Future<void> go(String loc) async => router.go(loc);
  Future<void> sheet(String loc, Future<void> Function() show) async {
    router.go(loc);
    await pumpFor(t, const Duration(seconds: 4));
    unawaited(show());
  }

  await shot('01-home', () => go('/'), wait: 6);
  await shot('02-home-sections', () async {
    router.go('/');
    await pumpFor(t, const Duration(seconds: 2));
    await t.drag(find.byType(Scrollable).first, const Offset(0, -900));
  });
  await shot('03-mushaf', () => go(mushafLocation(293)), wait: 6);

  // The recitation with the verse lit, then stopped.
  final rec = c.read(recitationProvider.notifier);
  await shot('04-listen', () async {
    unawaited(rec.play(18, from: 1));
    router.go(mushafLocation(293));
  }, wait: 12);
  await rec.stop();

  await shot('05-tafsir', () => go('/mushaf/tafsir?s=18&a=10'));
  // Memorization: the words hidden but the first of each verse.
  await c.read(memorizePrefsProvider.notifier).setStyle(MaskStyle.firstWord);
  await shot('06-memorize', () => go('/mushaf?page=293&memorize=1&n=1'));
  await shot('07-prayer-times', () => go(prayerTimesLocation));
  await shot(
    '08-adhan',
    () => go('$prayerTimesLocation/adhan?p=maghrib'),
    wait: 6,
  );
  await shot('09-qibla', () async {
    router.go(qiblaLocation);
    await pumpFor(t, const Duration(seconds: 4));
    // The card that offers to save this place would cover the compass.
    final later = find.text(_lang == 'en' ? 'Not now' : 'ليس الآن');
    if (later.evaluate().isNotEmpty) await t.tap(later.first);
  });
  await shot('10-tasbih', () async {
    router.go(tasbihLocation);
    await pumpFor(t, const Duration(seconds: 4));
    // Some beads counted already.
    for (var i = 0; i < 7; i++) {
      await t.tapAt(t.getCenter(find.byType(MisbahaView).first));
      await pumpFor(t, const Duration(milliseconds: 450));
    }
  });
  await shot('11-adhkar', () => go('$adhkarLocation?tab=morning'));
  await shot('12-my-prayers', () => go(prayerTrackerLocation));
  await shot('13-settings', () => go('/settings'));
  await shot(
    '17-study',
    () => sheet(
      mushafLocation(293),
      () => showStudyPreview(
        nav(),
        reference: _lang == 'en' ? 'Al-Kahf · Verse 1' : 'الكهف · الآية ١',
      ),
    ),
  );
  Future<void> onlyReview(bool only) async {
    for (final k in SuggestionKind.values) {
      if (k == SuggestionKind.memoryReview) continue;
      await c.read(suggestionStoreProvider).setKindEnabled(k, !only);
    }
    c.read(suggestionsRefreshProvider.notifier).bump();
  }

  // A suggestion with the reasons it was made from («لماذا؟»).
  await shot('19-suggestions', () async {
    // Only the spaced review's: it shows what was learned.
    await onlyReview(true);
    router.go('/');
    await pumpFor(t, const Duration(seconds: 6));
    await t.tap(find.byKey(const ValueKey('suggestion-why')).first);
  });
  // Left open, the sheet would cover the next shot of the home screen.
  final root = router.routerDelegate.navigatorKey;
  while (find.byType(BottomSheet).evaluate().isNotEmpty) {
    root.currentState!.pop();
    await pumpFor(t, const Duration(seconds: 1));
  }
  await onlyReview(false);
  await shot('18-suggestion-kinds', () => go('/settings/suggestions'));
  await shot('20-khatm', () => go(khatmDuaLocation));
  await shot(
    '21-adhkar-library',
    () => go('$prayerTimesLocation/adhkar-library'),
    wait: 8,
  );
  await shot('22-muezzins', () => go('$prayerTimesLocation/library'), wait: 8);
  await s.setHomeCard(HomeCard.prayed, true);
  await shot('23-prayed', () => go('/'), wait: 5);
  await s.setHomeCard(HomeCard.prayed, false);
  await shot('24-tasmee', () => go('/tasmee'));
  await shot('25-hifz', () => go('/hifz'));
  await shot('26-hifz-map', () async {
    router.go('/hifz/map');
    await pumpFor(t, const Duration(seconds: 3));
    // The memorized pages of this reader are in the last juz.
    await t.fling(find.byType(Scrollable).last, const Offset(0, -9000), 9000);
  });
  await shot('27-khatma', () => go('/khatma'));
  await shot('28-khatma-new', () => go('/khatma/new'));
  await shot('29-group', () => go('/khatma/group'));
  await shot('30-hijri', () => go('$prayerTimesLocation/hijri'));
  await shot('31-mushaf-map', () => go('/map'));
  await shot('32-journey', () => go('/journey?s=18'));
  await shot('33-downloads', () => go('/downloads'));
  await shot('34-sync', () => go('/settings/sync'));
  await shot('35-appearance', () => go('/settings/appearance'));
  await shot('36-audio', () => go('/mushaf/audio'), wait: 7);
  await shot('37-index', () => go('/mushaf/index'));
  await shot('38-search', () async {
    router.go('/search');
    await pumpFor(t, const Duration(seconds: 2));
    await t.enterText(find.byType(TextField).first, 'الصبر');
    FocusManager.instance.primaryFocus?.unfocus();
  }, wait: 6);
  await shot('39-word', () async {
    await sheet(
      mushafLocation(293),
      () => showWordStudy(nav(), surah: 18, ayah: 1, word: 11),
    );
  }, wait: 5);
  await shot('40-share', () async {
    await sheet(
      mushafLocation(293),
      () => showSharePreview(nav(), const [(surah: 18, ayah: 10)]),
    );
  }, wait: 5);
  await shot('41-tajweed', () => go('/assistant/tajweed'));
  await shot('42-ayah-repeat', () async {
    await sheet(
      mushafLocation(293),
      () => showAyahRepeatSheet(nav(), surah: 18, from: 1, to: 4),
    );
  }, wait: 5);
  await shot('43-widgets', () async {
    router.go('/settings/section/appearance');
    await pumpFor(t, const Duration(seconds: 2));
    await t.fling(find.byType(Scrollable).last, const Offset(0, -6000), 6000);
  });

  // The home in the two other interface styles.
  for (final (style, tag) in [
    (InterfaceStyle.handasi, '14-home-handasi'),
    (InterfaceStyle.layli, '15-home-layli'),
  ]) {
    await s.setInterfaceStyle(style);
    await shot(tag, () => go('/'));
  }
  await s.setInterfaceStyle(InterfaceStyle.makhtuta);
}
