import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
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
import 'package:tibyan/features/home/whats_new.dart';
import 'package:tibyan/features/mushaf/data/page_pack.dart';
import 'package:tibyan/features/mushaf/data/riwaya_data.dart';
import 'package:tibyan/features/mushaf/mushaf_providers.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/fasil_bookmarks.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/page_zoom.dart';

import '../testing/bundled_pages.dart';

/// A 1×1 transparent picture: the image editions' pages take their lines
/// and touch areas from the data, not from the picture.
final _blank = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6'
  'kgAAAABJRU5ErkJggg==',
);

/// The zoom buttons keep off the text at the page's own size, in every
/// mushaf, on tablets and in windows of many sizes.
void main() {
  late ContentDatabase db;
  late Directory root;
  late RiwayaData warsh;
  setUpAll(() async {
    // The app's own fonts: the bars are as tall as they are read.
    final manifest =
        jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
    for (final f in manifest.cast<Map<String, dynamic>>()) {
      final loader = FontLoader(f['family'] as String);
      for (final a in (f['fonts'] as List).cast<Map<String, dynamic>>()) {
        loader.addFont(rootBundle.load(Uri.decodeFull(a['asset'] as String)));
      }
      await loader.load();
    }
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
    root = Directory.systemTemp.createTempSync('zoom_place');
    Directory pack(String id) {
      final dir = Directory(p.join(root.path, 'packs', id))
        ..createSync(recursive: true);
      File(p.join(dir.path, '.installed')).writeAsStringSync('test');
      return dir;
    }

    final zip = bundledPagesArchive();
    for (final id in [
      PagePackSpec.madina1441.id,
      PagePackSpec.warsh.id,
      PagePackSpec.qalun.id,
      PagePackSpec.douri.id,
      PagePackSpec.shubah.id,
    ]) {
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

  Future<ProviderContainer> start(
    WidgetTester tester, {
    MushafEdition edition = MushafEdition.madina1441,
    ({int surah, int ayah, int page})? saved = (surah: 2, ayah: 30, page: 6),
    Size size = const Size(600, 1000),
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
          // Fifteen full lines on the pages these tests show.
          var id = 0;
          for (var page = 1; page <= 20; page++) {
            for (var line = 1; line <= 15; line++) {
              raw.execute(
                'INSERT INTO glyphs VALUES (${id++}, $page, $line, 2, '
                '${page * 15 + line}, 1, 40, 980, ${line * 105 - 75}, '
                '${line * 105 + 10})',
              );
            }
          }
        },
      ),
    );
    addTearDown(() => tester.runAsync(glyphs.close));
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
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
        // The riwayat are drawn from the bundled artwork here (their packs
        // are not in the repo), so its own places go with it.
        svgPageGeometryProvider.overrideWith((ref, page) async {
          final repo = ref.watch(mushafRepositoryProvider);
          return SvgPageGeometry(
            polygons: await repo.polygons(page),
            cuts: await repo.lineCuts('madina1441', page),
            overflow: [
              for (final o in await repo.lineOverflow(page)) (o.line, o.path),
            ],
          );
        }),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const TibyanApp()),
    );
    await tester.pump(const Duration(seconds: 2));
    return container;
  }

  Future<void> settle(
    WidgetTester tester, {
    int rounds = 24,
    Finder? until,
  }) async {
    for (var i = 0; i < rounds; i++) {
      if (until != null && until.evaluate().isNotEmpty) return;
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 80));
    }
  }

  GoRouter routerOf(ProviderContainer c) => c.read(appRouterProvider);

  final pill = find.ancestor(
    of: find.byIcon(Icons.fit_screen_outlined),
    matching: find.byType(BackdropFilter),
  );

  bool onScreen(WidgetTester tester, Rect r) =>
      r.center.dx > 0 && r.center.dx < tester.view.physicalSize.width;

  /// The buttons of the page on screen.
  Rect? buttons(WidgetTester tester) => [
    for (final e in pill.evaluate())
      tester.getRect(find.byElementPredicate((x) => x == e)),
  ].where((r) => onScreen(tester, r)).firstOrNull;

  /// The text on screen, one block for each page, its markers with it.
  List<Rect> texts(WidgetTester tester) => [
    for (final e in find.byType(FasilTextBlock).evaluate())
      if ((e.widget as FasilTextBlock).rect case final r?)
        r.shift((e.renderObject! as RenderBox).localToGlobal(Offset.zero)),
  ].where((r) => onScreen(tester, r)).toList();

  /// The room given up under the page for the buttons.
  double room(WidgetTester tester) {
    final zoom = find.byType(MushafPageZoom).evaluate().firstWhere((e) {
      final r = tester.getRect(find.byElementPredicate((x) => x == e));
      return onScreen(tester, r);
    });
    final page = find.descendant(
      of: find.byElementPredicate((x) => x == zoom),
      matching: find.byWidget((zoom.widget as MushafPageZoom).child),
    );
    return tester.getRect(find.byElementPredicate((x) => x == zoom)).bottom -
        tester.getRect(page).bottom;
  }

  void clear(WidgetTester tester, String reason, {required int pages}) {
    final box = buttons(tester);
    expect(box, isNotNull, reason: reason);
    final blocks = texts(tester);
    expect(blocks, hasLength(pages), reason: reason);
    for (final t in blocks) {
      expect(t.overlaps(box!), isFalse, reason: '$reason: $t, $box');
    }
    // Whole, and as large as ever.
    expect(box!.size, const Size(144, 48), reason: reason);
    expect(
      (Offset.zero & tester.view.physicalSize).expandToInclude(box).size,
      tester.view.physicalSize,
      reason: reason,
    );
    expect(tester.takeException(), isNull, reason: reason);
  }

  const tablets = [
    Size(600, 960),
    Size(768, 1024),
    Size(800, 1280),
    Size(1024, 768),
    Size(1280, 800),
  ];
  const windows = [
    Size(500, 900),
    Size(1000, 640),
    Size(1440, 900),
    Size(1440, 1300),
    Size(1920, 1080),
    Size(2560, 1080),
  ];

  for (final edition in MushafEdition.values) {
    testWidgets('${edition.name}: the zoom buttons lie over no text and no '
        'verse marker', (tester) async {
      final c = await start(tester, edition: edition, size: tablets.first);
      routerOf(c).go('/mushaf?entry=home');
      await settle(tester, until: find.byType(FasilTextBlock));
      for (final focus in [false, true]) {
        await c.read(settingsProvider.notifier).setFocusMode(focus);
        for (final size in [...tablets, ...windows]) {
          // The window is large on a computer whatever its size.
          debugDefaultTargetPlatformOverride = windows.contains(size)
              ? TargetPlatform.linux
              : null;
          for (final two in [true, false]) {
            await c.read(settingsProvider.notifier).setTwoPageSpread(two);
            tester.view.physicalSize = size;
            final pages = two && size.width > size.height ? 2 : 1;
            await settle(tester, rounds: 2);
            // The pages are read and drawn first.
            for (var i = 0; i < 40 && texts(tester).length != pages; i++) {
              await settle(tester, rounds: 1);
            }
            await settle(tester, rounds: 4);
            final reason = '${edition.name} focus:$focus $size, $pages page(s)';
            debugPrint('$reason: room ${room(tester)}');
            clear(tester, reason, pages: pages);
          }
        }
      }
      debugDefaultTargetPlatformOverride = null;
      // What the page read set going ends before its databases close.
      await tester.pumpWidget(const SizedBox());
      await settle(tester, rounds: 10);
    });
  }

  testWidgets('turning the pages, the buttons stay in one place', (
    tester,
  ) async {
    final c = await start(
      tester,
      size: const Size(1440, 900),
      prefs: {'settings.focusMode': true},
    );
    routerOf(c).go('/mushaf?entry=home');
    await settle(tester, until: find.byType(FasilTextBlock));
    await settle(tester, rounds: 6);
    final first = buttons(tester);
    for (var i = 0; i < 4; i++) {
      await tester.drag(find.byType(PageView), const Offset(900, 0));
      await settle(tester, rounds: 12);
      clear(tester, 'turn $i', pages: 2);
      expect(buttons(tester), first);
    }
  });

  testWidgets('hidden in the settings: no buttons, and no room kept', (
    tester,
  ) async {
    final c = await start(
      tester,
      size: const Size(800, 1280),
      prefs: {'settings.focusMode': true, 'settings.zoomControls': false},
    );
    routerOf(c).go('/mushaf?entry=home');
    await settle(tester, until: find.byType(FasilTextBlock));
    await settle(tester, rounds: 6);
    expect(pill, findsNothing);
    expect(room(tester), 0);
  });

  testWidgets('zoomed in, the buttons float over the page where they were', (
    tester,
  ) async {
    final c = await start(tester, size: const Size(1440, 900));
    routerOf(c).go('/mushaf?entry=home');
    await settle(tester, until: find.byType(FasilTextBlock));
    await settle(tester, rounds: 6);
    final before = buttons(tester)!;
    final add = find.byIcon(Icons.add).hitTestable();
    await tester.tap(add.first);
    await settle(tester, rounds: 6);
    expect(buttons(tester), before);
  });
}
