import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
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
import 'package:tibyan/features/audio/player_bar.dart';
import 'package:tibyan/features/audio/recitation.dart';
import 'package:tibyan/features/home/whats_new.dart';
import 'package:tibyan/features/khatma/data/khatmah_book.dart';
import 'package:tibyan/features/khatma/data/khatmah_store.dart';
import 'package:tibyan/features/khatma/domain/day.dart';
import 'package:tibyan/features/khatma/domain/interval_set.dart';
import 'package:tibyan/features/khatma/domain/khatmah.dart';
import 'package:tibyan/features/khatma/domain/khatmah_engine.dart';
import 'package:tibyan/features/khatma/khatma_providers.dart';
import 'package:tibyan/features/khatma/presentation/reader_khatma.dart';
import 'package:tibyan/features/mushaf/data/page_pack.dart';
import 'package:tibyan/features/mushaf/data/riwaya_data.dart';
import 'package:tibyan/features/mushaf/mushaf_providers.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/image_page.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/mushaf_page.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/reading_bar.dart';

import '../khatma/support.dart';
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

  void end() => state = const RecitationState();
}

/// «أتُحتسب لها؟» at the foot of the mushaf: the page and its tools keep
/// clear of it, in every mushaf, at every size of window and text.
/// A khatma of al-Baqara that asks before it counts.
Future<KhatmaStatus> _asking() async {
  final index = await realIndex();
  final db = UserDatabase(NativeDatabase.memory());
  try {
    final today = Day.today();
    final book = KhatmahBook(store: KhatmahStore(db), index: index);
    final k = await book.create(
      Khatmah(
        uuid: 'asking',
        title: 'سورة البقرة مع العائلة',
        startDate: today,
        targetDate: today.add(29),
        counting: CountingMode.ask,
      ),
    );
    return (await statusOf(
      book,
      today,
      MushafEdition.madina1441,
      index.madina1441,
      khatmah: k,
    ))!;
  } finally {
    await db.close();
  }
}

void main() {
  late ContentDatabase db;
  late Directory root;
  late RiwayaData warsh;
  late KhatmaStatus asking;
  setUpAll(() async {
    asking = await _asking();
    // The app's own fonts: the question is measured as it is read.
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
    root = Directory.systemTemp.createTempSync('visits');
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
        khatmaStatusesProvider.overrideWith((ref) async => [asking]),
        pendingCreditsProvider.overrideWith(
          (ref) async => [
            PendingCredit(
              sessionUuid: 'ended',
              khatmaUuid: asking.khatmah.uuid,
              ranges: IntervalSet.range(8, 30),
              newWeight: 3,
              day: asking.today,
              at: DateTime.now(),
            ),
          ],
        ),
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

  final line = find.descendant(
    of: find.byType(AskCreditLine),
    matching: find.byType(Material),
  );
  final tools = find.byType(ReadingBar);

  /// The question is on screen, and its box meets neither the page nor the
  /// tools under it.
  void clear(WidgetTester tester, String reason, {required bool focus}) {
    expect(line, findsWidgets, reason: reason);
    expect(
      tester.widget<Opacity>(find.byKey(const ValueKey('khatma-foot'))).opacity,
      1,
      reason: reason,
    );
    final box = tester.getRect(line.first);
    final window = tester.view.physicalSize;
    expect(box.bottom, lessThanOrEqualTo(window.height), reason: reason);
    // What is seen of the page: it is cut at the pager's edge.
    final pager = tester.getRect(find.byType(PageView));
    expect(pager.height, greaterThan(60), reason: reason);
    expect(pager.bottom, lessThan(box.top), reason: reason);
    final pages = shown(tester);
    expect(pages, isNotEmpty, reason: reason);
    // Taller than wide, a page is whole in the pager (else it may scroll).
    if (pager.height > pager.width) {
      for (final page in pages.values) {
        expect(page.bottom, lessThan(box.top), reason: reason);
      }
    }
    expect(tools, focus ? findsNothing : findsOneWidget, reason: reason);
    if (!focus) {
      expect(tester.getRect(tools).bottom, lessThan(box.top), reason: reason);
    }
    expect(tester.takeException(), isNull, reason: reason);
  }

  for (final edition in MushafEdition.values) {
    for (final focus in [false, true]) {
      testWidgets('${edition.name}, focus mode ${focus ? 'on' : 'off'}: the '
          'question lies over neither the page nor its tools', (tester) async {
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final c = await start(
          tester,
          edition: edition,
          size: const Size(360, 640),
          prefs: {'settings.focusMode': focus},
        );
        routerOf(c).go('/mushaf?entry=home');
        await settle(tester, until: line);
        for (final scale in [1.0, 1.3, 2.0]) {
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          for (final size in const [
            Size(360, 640),
            Size(393, 852),
            Size(800, 1280),
            Size(1440, 900),
          ]) {
            tester.view
              ..physicalSize = size
              ..padding = const FakeViewPadding(bottom: 34)
              ..viewPadding = const FakeViewPadding(bottom: 34);
            await settle(tester, rounds: 6);
            clear(tester, '$size, text x$scale', focus: focus);
          }
        }
        // Answered: the page has the room back.
        final before = tester.getRect(find.byType(PageView)).height;
        await tester.tap(find.text('لا'));
        await settle(tester, rounds: 6);
        expect(line, findsNothing);
        expect(
          tester.getRect(find.byType(PageView)).height,
          greaterThan(before),
        );
      });
    }
  }

  testWidgets('with the player bar up it waits, and comes once it goes', (
    tester,
  ) async {
    final reciting = _Reciting(2, 30);
    final c = await start(
      tester,
      size: const Size(393, 852),
      recitation: () => reciting,
    );
    routerOf(c).go('/mushaf?entry=home');
    await settle(tester);
    expect(find.byType(PlayerBar), findsOneWidget);
    expect(line, findsNothing);
    final bar = tester.getRect(find.byType(PlayerBar));
    expect(tester.getRect(tools).bottom, lessThan(bar.top));
    reciting.end();
    await settle(tester, rounds: 8);
    expect(find.byType(PlayerBar), findsNothing);
    clear(tester, 'after the player', focus: false);
  });
}
