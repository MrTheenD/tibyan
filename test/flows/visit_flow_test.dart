import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tibyan/app.dart';
import 'package:tibyan/core/db/ayahinfo_database.dart';
import 'package:tibyan/core/db/content_database.dart';
import 'package:tibyan/core/db/user_database.dart';
import 'package:tibyan/core/flags/feature_flags.dart';
import 'package:tibyan/core/router/app_router.dart';
import 'package:tibyan/core/settings/app_settings.dart';
import 'package:tibyan/core/settings/settings_controller.dart';
import 'package:tibyan/core/theme/theme_registry.dart';
import 'package:tibyan/features/audio/recitation.dart';
import 'package:tibyan/features/home/whats_new.dart';
import 'package:tibyan/features/khatma/domain/khatmah.dart' show EntryPoint;
import 'package:tibyan/features/mushaf/data/page_pack.dart';
import 'package:tibyan/features/mushaf/data/riwaya_data.dart';
import 'package:tibyan/features/mushaf/mushaf_providers.dart';
import 'package:tibyan/features/mushaf/presentation/mushaf_screen.dart';
import 'package:tibyan/features/mushaf/presentation/navigation.dart';
import 'package:tibyan/features/mushaf/presentation/reading_place.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/image_page.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/mushaf_page.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/verse_glow.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/verse_services.dart';
import 'package:tibyan/features/reading/continuous_screen.dart';
import 'package:tibyan/features/reading/one_verse_screen.dart';
import 'package:tibyan/features/search/search_screen.dart';

import '../testing/bundled_pages.dart';

/// A 1×1 transparent picture: the image editions' pages take their lines
/// and touch areas from the data, not from the picture.
final _blank = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6'
  'kgAAAABJRU5ErkJggg==',
);

/// A recitation at a verse the test sets.
class _Reciting extends RecitationController {
  _Reciting(this.surah, this.ayah);

  final int surah;
  final int ayah;

  @override
  RecitationState build() => RecitationState(
    active: true,
    playing: true,
    surah: surah,
    ayah: ayah,
    timed: true,
  );

  void at(int ayah) => state = RecitationState(
    active: true,
    playing: true,
    surah: surah,
    ayah: ayah,
    timed: true,
  );
}

/// A jump (the search, a link, the index …) is a visit: the saved reading
/// position stays, however far the reader looks around, until «تابع من هنا».
void main() {
  late ContentDatabase db;
  late Directory root;
  late RiwayaData warsh;
  setUpAll(() {
    db = ContentDatabase(
      NativeDatabase(
        File('assets/db/content.db'),
        setup: (raw) => raw.execute('PRAGMA query_only = ON'),
      ),
    );
    warsh = RiwayaData.parse(
      File('test/fixtures/riwaya_warsh_sample.json').readAsStringSync(),
      File('test/fixtures/riwaya_warsh_words_sample.json').readAsStringSync(),
    );
    root = Directory.systemTemp.createTempSync('visits');
    Directory pack(String id) {
      final dir = Directory(p.join(root.path, 'packs', id))
        ..createSync(recursive: true);
      File(p.join(dir.path, '.installed')).writeAsStringSync('test');
      return dir;
    }

    final zip = bundledPagesArchive();
    for (final id in [PagePackSpec.madina1441.id, PagePackSpec.warsh.id]) {
      final dir = pack(id);
      for (final f in zip.files) {
        File(p.join(dir.path, f.name)).writeAsBytesSync(f.content);
      }
    }
    final old = pack(PagePackSpec.madina1405.id);
    final shamarly = pack(PagePackSpec.shamarly.id);
    for (var i = 1; i <= 604; i++) {
      final n = i.toString().padLeft(3, '0');
      File(p.join(old.path, 'p$n.png')).writeAsBytesSync(_blank);
      File(p.join(shamarly.path, '$n.png')).writeAsBytesSync(_blank);
    }
  });
  tearDownAll(() async {
    await db.close();
    root.deleteSync(recursive: true);
  });

  late UserDatabase user;

  /// The pages on screen (not those kept ready either side), with where
  /// each lies.
  Map<int, Rect> shown(WidgetTester tester) {
    final width = tester.view.physicalSize.width;
    final out = <int, Rect>{};
    for (final e
        in find
            .byWidgetPredicate((w) => w is MushafPage || w is ImageMushafPage)
            .evaluate()) {
      final rect = tester.getRect(find.byElementPredicate((x) => x == e));
      final page = switch (e.widget) {
        MushafPage(:final page) => page,
        ImageMushafPage(:final page) => page,
        _ => 0,
      };
      if (rect.center.dx > 0 && rect.center.dx < width) out[page] = rect;
    }
    return out;
  }

  late bool Function(int page) showing;

  Future<ProviderContainer> start(
    WidgetTester tester, {
    MushafEdition edition = MushafEdition.madina1441,
    ({int surah, int ayah, int page})? saved = (surah: 2, ayah: 30, page: 6),
    Size size = const Size(600, 1000),
    RecitationController Function()? recitation,
    Map<String, Object> prefs = const {},
  }) async {
    for (final m in ['toggle', 'isEnabled']) {
      tester.binding.defaultBinaryMessenger.setMockMessageHandler(
        'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.$m',
        (_) async => const StandardMessageCodec().encodeMessage(<Object?>[
          m == 'isEnabled' ? false : null,
        ]),
      );
    }
    SharedPreferences.setMockInitialValues({
      'settings.onboardingDone': true,
      'settings.language': 'ar',
      'settings.edition': edition.name,
      whatsNewSeenKey: whatsNewId,
      ...prefs,
    });
    final registry = (await tester.runAsync(
      () => ThemeRegistry.load(rootBundle),
    ))!;
    final flags = (await tester.runAsync(() => FeatureFlags.load(rootBundle)))!;
    final sp = await SharedPreferences.getInstance();
    user = UserDatabase(NativeDatabase.memory());
    addTearDown(() => tester.runAsync(user.close));
    if (saved != null) {
      await tester.runAsync(
        () => user.savePosition(
          edition: edition.name,
          view: 'page',
          surah: saved.surah,
          ayah: saved.ayah,
          page: saved.page,
        ),
      );
    }
    final glyphs = AyahInfoDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute(
            'CREATE TABLE glyphs (glyph_id INTEGER PRIMARY KEY, page_number '
            'INTEGER, line_number INTEGER, sura_number INTEGER, ayah_number '
            'INTEGER, position INTEGER, min_x INTEGER, max_x INTEGER, min_y '
            'INTEGER, max_y INTEGER)',
          );
          // Al-Falaq's five verses on page 604, one to a line.
          for (var a = 1; a <= 5; a++) {
            raw.execute(
              'INSERT INTO glyphs VALUES ($a, 604, ${a + 7}, 113, $a, 1, 200, '
              '800, ${500 + a * 90}, ${570 + a * 90})',
            );
          }
        },
      ),
    );
    addTearDown(() => tester.runAsync(glyphs.close));
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    showing = (page) => shown(tester).keys.contains(page);
    final container = ProviderContainer(
      overrides: [
        themeRegistryProvider.overrideWithValue(registry),
        featureFlagsProvider.overrideWithValue(flags),
        sharedPreferencesProvider.overrideWithValue(sp),
        contentDatabaseProvider.overrideWithValue(db),
        userDatabaseProvider.overrideWithValue(user),
        packRootProvider.overrideWithValue(root),
        ayahInfoDatabaseProvider.overrideWithValue(glyphs),
        readingPositionProvider.overrideWith((ref) => Stream.value(null)),
        riwayaDataProvider.overrideWith(
          (ref) async => ref.watch(editionProvider).isRiwaya ? warsh : null,
        ),
        if (recitation != null) recitationProvider.overrideWith(recitation),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const TibyanApp()),
    );
    await tester.pump(const Duration(seconds: 2));
    return container;
  }

  Future<void> settle(WidgetTester tester, [Finder? until]) async {
    for (var i = 0; i < 24; i++) {
      if (until != null && until.evaluate().isNotEmpty) return;
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 80));
    }
  }

  Future<ReadingPositionRow?> position(WidgetTester tester) =>
      tester.runAsync<ReadingPositionRow?>(() => user.position());

  GoRouter routerOf(ProviderContainer c) => c.read(appRouterProvider);

  Future<void> turn(WidgetTester tester, {bool back = false}) async {
    await tester.sendKeyEvent(
      back ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft,
    );
    await settle(tester);
  }

  final bar = find.byType(VisitBar);
  final back = find.text('ارجع لموضعي');
  final here = find.text('تابع من هنا');

  Future<void> visit(
    WidgetTester tester,
    ProviderContainer c,
    int surah,
    int ayah, {
    EntryPoint entry = EntryPoint.search,
  }) async {
    final page = (await tester.runAsync(
      () => c.read(versePageProvider((surah, ayah)).future),
    ))!;
    unawaited(
      routerOf(c).push(
        mushafLocation(
          page,
          surah: surah,
          ayah: ayah,
          entry: entry,
          visit: true,
        ),
      ),
    );
    await settle(tester);
  }

  // The verse found, the page the edition has it on, and the verse saved.
  for (final (edition, surah, ayah, page, saved) in [
    (MushafEdition.madina1441, 112, 2, 604, (surah: 2, ayah: 30, page: 6)),
    (MushafEdition.madina1405, 113, 3, 604, (surah: 2, ayah: 30, page: 6)),
    // Runs over the foot of page 4.
    (MushafEdition.shamarly, 2, 16, 4, (surah: 18, ayah: 1, page: 250)),
    // Hafs 11:83 is the end of Warsh 11:82.
    (MushafEdition.warsh, 11, 83, 231, (surah: 2, ayah: 3, page: 2)),
  ]) {
    testWidgets('${edition.name}: a visit leaves the saved position', (
      tester,
    ) async {
      final c = await start(tester, edition: edition, saved: saved);
      await visit(tester, c, surah, ayah);
      expect(c.read(editionProvider), edition);
      expect(showing(page), isTrue);
      // The verse is outlined; its services are not opened.
      expect(tester.widget<VerseGlow>(find.byType(VerseGlow)).rows, isNotEmpty);
      expect(find.byType(VerseServicesPanel), findsNothing);
      expect(bar, findsOneWidget);
      // Nothing of the bar lies over the page.
      expect(
        shown(tester)[page]!.bottom,
        lessThanOrEqualTo(tester.getRect(bar).top),
      );

      // Turning pages: still a visit, and the outline is gone.
      final last = page == edition.pageCount;
      await turn(tester, back: last);
      expect(showing(last ? page - 1 : page + 1), isTrue);
      expect(find.byType(VerseGlow), findsNothing);
      expect((await position(tester))!.page, saved.page);
      expect(bar, findsOneWidget);

      await tester.tap(back);
      await settle(tester);
      expect(bar, findsNothing);
      expect(showing(saved.page), isTrue);
      // The very verse, not the first of its page.
      final kept = (await position(tester))!;
      expect(
        (kept.surah, kept.ayah, kept.page),
        (saved.surah, saved.ayah, saved.page),
      );

      // Reading goes on from there.
      await turn(tester);
      expect((await position(tester))!.page, saved.page + 1);
    });
  }

  testWidgets('«تابع من هنا» saves this page once, and reading goes on', (
    tester,
  ) async {
    final c = await start(tester);
    await visit(tester, c, 18, 10);
    expect((await position(tester))!.page, 6);
    await tester.tap(here);
    await settle(tester);
    expect(bar, findsNothing);
    final now = (await position(tester))!;
    expect(showing(now.page), isTrue);
    expect(now.surah, 18);
    await turn(tester);
    expect((await position(tester))!.page, now.page + 1);
  });

  testWidgets('from the search: no services, and Back returns to the results', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final c = await start(tester);
    final router = routerOf(c)..go('/mushaf?entry=home');
    await settle(tester);
    expect(showing(6), isTrue);
    unawaited(router.push('/search'));
    await settle(tester, find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'قل اعوذ برب الفلق');
    final hit = find.descendant(
      of: find.byType(SearchScreen),
      matching: find.textContaining('الفلق', findRichText: true),
    );
    await settle(tester);
    await tester.tap(hit.last);
    await settle(tester);
    expect(showing(604), isTrue);
    expect(find.byType(VerseGlow), findsOneWidget);
    expect(find.byType(VerseServicesPanel), findsNothing);
    expect(bar, findsOneWidget);
    expect((await position(tester))!.page, 6);

    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byType(SearchScreen).hitTestable(), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      'قل اعوذ برب الفلق',
    );
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(showing(6), isTrue);
    expect(bar, findsNothing);
    expect((await position(tester))!.page, 6);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('read on from a visit opened over the page: the page under it '
      'follows', (tester) async {
    final c = await start(tester);
    routerOf(c).go('/mushaf?entry=home');
    await settle(tester);
    await visit(tester, c, 112, 2);
    await tester.tap(here);
    await settle(tester);
    routerOf(c).pop();
    await settle(tester);
    expect(showing(604), isTrue);
    expect(bar, findsNothing);
    expect((await position(tester))!.page, 604);
  });

  testWidgets('a jump while the mushaf is open: the page left is kept', (
    tester,
  ) async {
    final c = await start(tester);
    final router = routerOf(c);
    // Opened by the khatma, no page turned yet: page 50 is where he reads.
    router.go(mushafLocation(50, entry: EntryPoint.khatmahContinue));
    await settle(tester);
    expect(bar, findsNothing);
    final screen = tester.state(find.byType(MushafScreen));
    // The index's jump.
    router.go(mushafLocation(300, visit: true));
    await settle(tester);
    expect(tester.state(find.byType(MushafScreen)), same(screen));
    expect(showing(300), isTrue);
    expect(find.byType(VerseGlow), findsNothing);
    expect(bar, findsOneWidget);
    expect((await position(tester))!.page, 50);
    // Another from there: the same visit.
    router.go(mushafLocation(400, visit: true));
    await settle(tester);
    expect((await position(tester))!.page, 50);
    // «متابعة القراءة» goes back.
    router.go('/mushaf?entry=home');
    await settle(tester);
    expect(showing(50), isTrue);
    expect(bar, findsNothing);
  });

  testWidgets('the khatma\'s «متابعة» is reading, not a visit', (tester) async {
    final c = await start(tester);
    routerOf(c).go(mushafLocation(50, entry: EntryPoint.khatmahContinue));
    await settle(tester);
    expect(bar, findsNothing);
    await turn(tester);
    expect((await position(tester))!.page, 51);
  });

  testWidgets('nothing saved yet: a jump is saved as before', (tester) async {
    final c = await start(tester, saved: null);
    await visit(tester, c, 18, 10);
    expect(bar, findsNothing);
    expect(find.byType(VerseGlow), findsOneWidget);
    await turn(tester);
    expect((await position(tester))!.surah, 18);
  });

  testWidgets('landing on the saved page is ordinary reading', (tester) async {
    final c = await start(tester);
    await visit(tester, c, 2, 31);
    expect(showing(6), isTrue);
    expect(bar, findsNothing);
    expect(find.byType(VerseGlow), findsOneWidget);
    expect((await position(tester))!.ayah, 30);
    await turn(tester);
    expect((await position(tester))!.page, 7);
  });

  testWidgets('the outline pulses, calms down, and goes with a touch', (
    tester,
  ) async {
    final c = await start(tester);
    // Page 2: one of the two opening pages, with no line grid.
    await visit(tester, c, 2, 3, entry: EntryPoint.other);
    expect(showing(2), isTrue);
    await tester.pump(VerseGlow.duration);
    await tester.pump();
    final glow = tester.state<VerseGlowState>(find.byType(VerseGlow));
    expect(glow.glowing, isFalse);
    expect(tester.widget<VerseGlow>(find.byType(VerseGlow)).rows, isNotEmpty);
    await tester.tapAt(const Offset(300, 4));
    await tester.pump();
    expect(find.byType(VerseGlow), findsNothing);
  });

  // Elsewhere, on the next page (built ready), and on the page itself.
  for (final from in [6, 603, 604]) {
    testWidgets('a page left enlarged is whole for the verse looked for, '
        'from page $from', (tester) async {
      final c = await start(
        tester,
        saved: (surah: from == 6 ? 2 : 112, ayah: 1, page: from),
        prefs: {
          'mushaf.zoom.v1': '{"madina1441:604":{"s":2.5,"x":-0.7,"y":-0.7}}',
        },
      );
      double width() => tester
          .getRect(
            find.byWidgetPredicate((w) => w is MushafPage && w.page == 604),
          )
          .width;
      routerOf(c).go('/mushaf?page=$from');
      await settle(tester);
      if (from == 604) expect(width(), greaterThan(1200));
      routerOf(c).go(
        mushafLocation(
          604,
          surah: 112,
          ayah: 2,
          entry: EntryPoint.search,
          visit: true,
        ),
      );
      await settle(tester);
      expect(showing(604), isTrue);
      expect(find.byType(VerseGlow), findsOneWidget);
      expect(width(), lessThanOrEqualTo(600));
      // The pager turns: it is not held as it is for an enlarged page.
      await tester.fling(
        find.byType(PageView).last,
        const Offset(-400, 0),
        1500,
      );
      await settle(tester);
      expect(showing(603), isTrue);
    });
  }

  testWidgets('with less motion the outline is still', (tester) async {
    final c = await start(tester, prefs: {'settings.forceReduceMotion': true});
    await visit(tester, c, 112, 2);
    final glow = tester.state<VerseGlowState>(find.byType(VerseGlow));
    expect(glow.glowing, isFalse);
  });

  // The test framework fails a test that ends with a timer pending.
  testWidgets('a page closed while it waits to be drawn leaves no timer', (
    tester,
  ) async {
    MushafPage.clearBaked();
    addTearDown(() => MushafPage.turning.value = false);
    final c = await start(tester);
    MushafPage.turning.value = true;
    await visit(tester, c, 112, 2);
    expect(find.byType(MushafPage), findsWidgets);
    await tester.pumpWidget(const SizedBox());
    // The turn ends after the page has gone.
    MushafPage.turning.value = false;
    await tester.pump();
  });

  testWidgets('a recitation elsewhere neither moves the page nor the place', (
    tester,
  ) async {
    final reciting = _Reciting(113, 1);
    final c = await start(tester, recitation: () => reciting);
    await visit(tester, c, 18, 10);
    final landed = tester.widget<MushafScreen>(find.byType(MushafScreen));
    reciting.at(2);
    await settle(tester);
    expect(showing(landed.initialPage!), isTrue);
    expect((await position(tester))!.page, 6);
    await tester.tap(back);
    await settle(tester);
    reciting.at(3);
    await settle(tester);
    expect(showing(6), isTrue);
    expect((await position(tester))!.ayah, 30);
  });

  testWidgets('«آية آية» and back carry the visit', (tester) async {
    final c = await start(tester);
    final router = routerOf(c)..go('/search');
    await settle(tester);
    await visit(tester, c, 18, 10);
    await tester.tapAt(const Offset(300, 4));
    await settle(tester);
    await tester.tap(find.byIcon(Icons.screen_rotation_outlined).first);
    tester.view.physicalSize = const Size(900, 700);
    await settle(tester);
    // At the verse looked for, still a visit.
    final one = tester.widget<OneVerseScreen>(find.byType(OneVerseScreen));
    expect((one.surah, one.ayah), (18, 10));
    expect(find.byType(VerseGlow), findsOneWidget);
    expect(bar, findsOneWidget);
    await turn(tester);
    expect((await position(tester))!.page, 6);
    // Out of it: the page, still a visit, over the results.
    await tester.tap(find.byIcon(Icons.close));
    await settle(tester);
    expect(find.byType(MushafScreen), findsOneWidget);
    expect(bar, findsOneWidget);
    expect((await position(tester))!.page, 6);
    expect(router.canPop(), isTrue);
  });

  testWidgets('«آية آية»: return and continue', (tester) async {
    final c = await start(tester, size: const Size(900, 700));
    routerOf(c).go('/verse?s=18&a=10&jump=1');
    await settle(tester);
    await tester.tap(back);
    await settle(tester);
    expect(bar, findsNothing);
    var at = (await position(tester))!;
    expect((at.surah, at.ayah), (2, 30));
    await turn(tester);
    at = (await position(tester))!;
    expect((at.surah, at.ayah), (2, 31));

    routerOf(c).go('/');
    await settle(tester);
    routerOf(c).go('/verse?s=18&a=10&jump=1');
    await settle(tester);
    await tester.tap(here);
    await settle(tester);
    at = (await position(tester))!;
    expect((at.surah, at.ayah), (18, 10));
  });

  group('«أغلق»', () {
    final close = find.descendant(
      of: bar,
      matching: find.widgetWithText(FilledButton, 'أغلق'),
    );
    Future<(int, int, int)> place(WidgetTester tester) async {
      final at = (await position(tester))!;
      return (at.surah, at.ayah, at.page);
    }

    for (final (edition, surah, ayah, lands) in [
      (MushafEdition.madina1441, 18, 10, 294),
      (MushafEdition.madina1405, 113, 3, 604),
      (MushafEdition.shamarly, 2, 16, 4),
      (MushafEdition.warsh, 11, 83, 231),
    ]) {
      testWidgets('${edition.name}: only the bar goes; still a visit', (
        tester,
      ) async {
        final saved = lands < 10
            ? (surah: 18, ayah: 1, page: 250)
            : (surah: 2, ayah: 3, page: 2);
        final kept = (saved.surah, saved.ayah, saved.page);
        final c = await start(tester, edition: edition, saved: saved);
        await visit(tester, c, surah, ayah);
        final page = shown(tester).keys.single;
        final before = shown(tester)[page]!;
        await tester.tap(close);
        await settle(tester);
        expect(bar, findsNothing);
        // The page stays, and has the bar's room again.
        expect(showing(page), isTrue);
        expect(shown(tester)[page]!.bottom, greaterThan(before.bottom + 40));
        expect(await place(tester), kept);

        final last = page == edition.pageCount;
        await turn(tester, back: last);
        await turn(tester, back: last);
        expect(showing(last ? page - 2 : page + 2), isTrue);
        expect(bar, findsNothing);
        expect(await place(tester), kept);

        // Rebuilt, turned on its side, in the dark, left and come back to.
        await tester.runAsync(
          () => c.read(settingsProvider.notifier).setMode(ModeSetting.night),
        );
        await settle(tester);
        tester.view.physicalSize = const Size(1000, 600);
        await settle(tester);
        for (final s in [
          AppLifecycleState.inactive,
          AppLifecycleState.hidden,
          AppLifecycleState.paused,
          AppLifecycleState.hidden,
          AppLifecycleState.inactive,
          AppLifecycleState.resumed,
        ]) {
          tester.binding.handleAppLifecycleStateChanged(s);
        }
        await settle(tester);
        expect(bar, findsNothing);
        expect(await place(tester), kept);
      });
    }

    testWidgets('a new jump shows it again', (tester) async {
      final c = await start(tester);
      routerOf(c).go(mushafLocation(300, visit: true));
      await settle(tester);
      await tester.tap(close);
      await settle(tester);
      expect(bar, findsNothing);
      // In the same screen (the index, a bookmark) …
      routerOf(c).go(mushafLocation(400, visit: true));
      await settle(tester);
      expect(bar, findsOneWidget);
      expect((await position(tester))!.page, 6);
      await tester.tap(close);
      await settle(tester);
      // … and over it (the search).
      await visit(tester, c, 112, 2);
      expect(bar, findsOneWidget);
      expect((await position(tester))!.page, 6);
    });

    testWidgets('«آية آية» and back: it stays closed', (tester) async {
      final c = await start(tester);
      routerOf(c).go('/search');
      await settle(tester);
      await visit(tester, c, 18, 10);
      await tester.tap(close);
      await settle(tester);
      await tester.tapAt(const Offset(300, 4));
      await settle(tester);
      await tester.tap(find.byIcon(Icons.screen_rotation_outlined).first);
      tester.view.physicalSize = const Size(900, 700);
      await settle(tester);
      expect(find.byType(OneVerseScreen), findsOneWidget);
      expect(bar, findsNothing);
      await turn(tester);
      expect((await position(tester))!.page, 6);
      await tester.tap(find.byIcon(Icons.close));
      await settle(tester);
      expect(find.byType(MushafScreen), findsOneWidget);
      expect(bar, findsNothing);
      await turn(tester);
      expect((await position(tester))!.page, 6);
    });

    testWidgets('closed in «آية آية» itself', (tester) async {
      final c = await start(tester, size: const Size(900, 700));
      routerOf(c).go('/verse?s=18&a=10&jump=1');
      await settle(tester);
      await tester.tap(close);
      await settle(tester);
      expect(bar, findsNothing);
      await turn(tester);
      expect(bar, findsNothing);
      expect(await place(tester), (2, 30, 6));
    });

    testWidgets('closed in the continuous view: in the page under it too', (
      tester,
    ) async {
      final c = await start(tester);
      await visit(tester, c, 18, 10);
      await tester.tapAt(const Offset(300, 4));
      await settle(tester);
      await tester.tap(find.byIcon(Icons.view_agenda_outlined).first);
      await settle(tester);
      expect(find.byType(ContinuousScreen), findsOneWidget);
      await tester.tap(close.last);
      await settle(tester);
      expect(bar, findsNothing);
      await tester.drag(
        find.byType(CustomScrollView).last,
        const Offset(0, -900),
      );
      await settle(tester);
      expect(bar, findsNothing);
      expect(await place(tester), (2, 30, 6));
      routerOf(c).pop();
      await settle(tester);
      expect(find.byType(MushafScreen), findsOneWidget);
      expect(bar, findsNothing);
      await turn(tester);
      expect(await place(tester), (2, 30, 6));
    });

    for (final language in ['ar', 'en']) {
      for (final (scale, elderly) in [
        (1.0, false),
        (1.3, false),
        (2.0, false),
        (1.0, true),
        (2.0, true),
      ]) {
        testWidgets('360 wide, $language, text ×$scale, elderly $elderly: '
            'three whole buttons', (tester) async {
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          final c = await start(
            tester,
            size: const Size(360, 780),
            prefs: {
              'settings.language': language,
              'settings.elderlyMode': elderly,
            },
          );
          final handle = tester.ensureSemantics();
          await visit(tester, c, 18, 10);
          expect(tester.takeException(), isNull);
          expect(bar, findsOneWidget);
          final labels = language == 'ar'
              ? ['ارجع لموضعي', 'تابع من هنا', 'أغلق']
              : ['Back to my place', 'Continue from here', 'Close'];
          final taken = <Rect>[];
          for (final label in labels) {
            final text = find.descendant(of: bar, matching: find.text(label));
            final button = find.ancestor(
              of: text,
              matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
            );
            final node = tester.getSemantics(button);
            final said = node.getSemanticsData();
            expect((said.label, said.hint.isEmpty), (label, false));
            expect(node.rect.width, greaterThanOrEqualTo(48));
            expect(node.rect.height, greaterThanOrEqualTo(48));
            final rect = tester.getRect(button);
            expect(rect.left, greaterThanOrEqualTo(0));
            expect(rect.right, lessThanOrEqualTo(360));
            for (final other in taken) {
              expect(rect.overlaps(other), isFalse);
            }
            taken.add(rect);
            // At its full size (not scaled down to fit), and not cut.
            final p = tester.renderObject<RenderParagraph>(
              find.descendant(of: text, matching: find.byType(RichText)),
            );
            expect(p.didExceedMaxLines, isFalse);
            expect(p.size.width, tester.getSize(text).width);
            expect(
              tester.getRect(text).width,
              closeTo(p.size.width, .1),
              reason: 'scaled',
            );
            expect(
              rect.inflate(.5).contains(tester.getRect(text).topLeft),
              isTrue,
            );
          }
          handle.dispose();
        });
      }
    }
  });

  testWidgets('the continuous view carries the visit', (tester) async {
    final c = await start(tester);
    await visit(tester, c, 18, 10);
    unawaited(routerOf(c).push('/read?s=18&a=10&jump=1&glow=1'));
    await settle(tester);
    expect(find.byType(ContinuousScreen), findsOneWidget);
    expect(find.byType(VerseGlow), findsOneWidget);
    await tester.drag(
      find.byType(CustomScrollView).last,
      const Offset(0, -400),
    );
    await settle(tester);
    expect(find.byType(VerseGlow), findsNothing);
    expect((await position(tester))!.page, 6);

    await tester.tap(back.last);
    await settle(tester);
    final view = tester.widget<ContinuousScreen>(find.byType(ContinuousScreen));
    expect((view.surah, view.ayah), (2, 30));
    expect((await position(tester))!.ayah, 30);
    // And the page under it is back there too.
    routerOf(c).pop();
    await settle(tester);
    expect(showing(6), isTrue);
    expect(bar, findsNothing);
  });

  testWidgets('another edition: still a visit, at the same verse', (
    tester,
  ) async {
    final c = await start(tester);
    await visit(tester, c, 2, 16);
    expect(showing(3), isTrue);
    await tester.runAsync(
      () =>
          c.read(settingsProvider.notifier).setEdition(MushafEdition.shamarly),
    );
    await settle(tester);
    expect(showing(4), isTrue);
    expect(find.byType(VerseGlow), findsOneWidget);
    expect(bar, findsOneWidget);
    final kept = (await position(tester))!;
    expect((kept.edition, kept.page), ('madina1441', 6));
    await tester.tap(back);
    await settle(tester);
    // Hafs 2:30 is on the Shamarly's page 6.
    expect(showing(6), isTrue);
    expect((await position(tester))!.ayah, 30);
  });

  testWidgets('a verse over two pages glows on both, side by side', (
    tester,
  ) async {
    final c = await start(
      tester,
      edition: MushafEdition.shamarly,
      saved: (surah: 18, ayah: 1, page: 250),
      size: const Size(1200, 800),
      prefs: {'settings.twoPageSpread': true},
    );
    await visit(tester, c, 2, 16);
    expect(find.byType(VerseGlow), findsNWidgets(2));
  });

  testWidgets('the verse services lift a verse they would cover', (
    tester,
  ) async {
    final c = await start(tester, size: const Size(360, 640));
    routerOf(c).go('/mushaf?entry=home');
    await settle(tester);
    // Low on the page.
    await tester.longPressAt(const Offset(180, 560));
    await settle(tester);
    final sheet = tester.getRect(find.byType(VerseServicesPanel));
    expect(sheet.height, lessThanOrEqualTo(640 * .7));
    // Lifted: the page's top is above where it lies.
    expect(shown(tester)[6]!.top, lessThan(0));
    await tester.tapAt(const Offset(180, 200));
    await settle(tester);
    expect(find.byType(VerseServicesPanel), findsNothing);
    expect(shown(tester)[6]!.top, greaterThanOrEqualTo(0));
  });
}
