import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart' show TextField;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tibyan/app.dart';
import 'package:tibyan/core/db/content_database.dart';
import 'package:tibyan/core/db/user_database.dart';
import 'package:tibyan/core/flags/feature_flags.dart';
import 'package:tibyan/core/router/app_router.dart';
import 'package:tibyan/core/settings/settings_controller.dart';
import 'package:tibyan/core/theme/theme_registry.dart';
import 'package:tibyan/features/home/whats_new.dart';
import 'package:tibyan/features/khatma/domain/khatmah.dart' show EntryPoint;
import 'package:tibyan/features/mushaf/mushaf_providers.dart';
import 'package:tibyan/features/mushaf/presentation/index_screen.dart';
import 'package:tibyan/features/mushaf/presentation/index_warm.dart';
import 'package:tibyan/features/mushaf/presentation/mushaf_screen.dart';
import 'package:tibyan/features/mushaf/presentation/navigation.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/mushaf_page.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/verse_glow.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/verse_services.dart';

import '../testing/bundled_pages.dart';

void main() {
  late ContentDatabase db;
  late Directory root;
  setUpAll(() {
    db = ContentDatabase(
      NativeDatabase(
        File('assets/db/content.db'),
        setup: (raw) => raw.execute('PRAGMA query_only = ON'),
      ),
    );
    root = Directory.systemTemp.createTempSync('indexjump');
    final dir = Directory(p.join(root.path, 'packs', 'pages-hafs-1441-v1'))
      ..createSync(recursive: true);
    final zip = bundledPagesArchive();
    for (final name in ['597.svg.xz', '603.svg.xz', '604.svg.xz']) {
      final entry = zip.findFile(name)!;
      File(p.join(dir.path, entry.name)).writeAsBytesSync(entry.content);
    }
    File(p.join(dir.path, '.installed')).writeAsStringSync('test');
  });
  tearDownAll(() => db.close());

  Future<ProviderContainer> start(WidgetTester tester) async {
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
      whatsNewSeenKey: whatsNewId,
    });
    final registry = (await tester.runAsync(
      () => ThemeRegistry.load(rootBundle),
    ))!;
    final flags = (await tester.runAsync(() => FeatureFlags.load(rootBundle)))!;
    final prefs = await SharedPreferences.getInstance();
    final user = UserDatabase(NativeDatabase.memory());
    addTearDown(() => tester.runAsync(user.close));
    // Wide enough for the tools' bar in the test font.
    await tester.binding.setSurfaceSize(const Size(600, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final container = ProviderContainer(
      overrides: [
        themeRegistryProvider.overrideWithValue(registry),
        featureFlagsProvider.overrideWithValue(flags),
        sharedPreferencesProvider.overrideWithValue(prefs),
        contentDatabaseProvider.overrideWithValue(db),
        userDatabaseProvider.overrideWithValue(user),
        packRootProvider.overrideWithValue(root),
        readingPositionProvider.overrideWith((ref) => Stream.value(null)),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const TibyanApp()),
    );
    await tester.pump(const Duration(seconds: 2));
    container.read(appRouterProvider).go('/mushaf?page=604');
    return container;
  }

  Future<void> settle(WidgetTester tester, [Finder? until]) async {
    for (var i = 0; i < 40; i++) {
      if (until != null && until.evaluate().isNotEmpty) return;
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  bool showing(int page) => find
      .byWidgetPredicate((w) => w is MushafPage && w.page == page)
      .evaluate()
      .isNotEmpty;

  test('the page view keeps its identity across page jumps', () {
    final a = mushafSessionOf(Uri.parse(mushafLocation(10)));
    final b = mushafSessionOf(
      Uri.parse(mushafLocation(400, entry: EntryPoint.home)),
    );
    expect(a, b);
    expect(a, mushafSessionOf(Uri.parse('/mushaf/index?tab=juz')));
    // A verse to outline on the page is a jump like any other.
    expect(
      mushafSessionOf(
        Uri.parse(mushafLocation(10, surah: 2, ayah: 5, visit: true)),
      ),
      a,
    );
    // Memorization, listening (and the verse it starts at): opened anew.
    expect(
      mushafSessionOf(Uri.parse('/mushaf?s=2&a=5&listen=1')),
      isNot(mushafSessionOf(Uri.parse('/mushaf?s=2&a=6&listen=1'))),
    );
    expect(mushafSessionOf(Uri.parse('/mushaf?page=10&memorize=1')), isNot(a));
    expect(mushafSessionOf(Uri.parse('/mushaf?listen=1')), isNot(a));
  });

  testWidgets('a jump from the index turns the open page view', (tester) async {
    final container = await start(tester);
    await settle(tester, find.byType(MushafPage));
    expect(showing(604), isTrue);
    final before = tester.state(find.byType(MushafScreen));
    final router = container.read(appRouterProvider);

    // The index over the page, then a surah in it.
    unawaited(router.push('/mushaf/index'));
    await settle(tester);
    router.go(mushafLocation(603));
    await settle(
      tester,
      find.byWidgetPredicate((w) => w is MushafPage && w.page == 603),
    );
    expect(showing(603), isTrue);
    // The same reader, its pager turned: not built again.
    expect(tester.state(find.byType(MushafScreen)), same(before));
    // The index is gone; nothing left to go back to on the page view.
    expect(router.canPop(), isFalse);

    // The same page again (a new visit) from the home screen's card.
    router.go(mushafLocation(604, entry: EntryPoint.home));
    await settle(
      tester,
      find.byWidgetPredicate((w) => w is MushafPage && w.page == 604),
    );
    expect(showing(604), isTrue);
    expect(tester.state(find.byType(MushafScreen)), same(before));

    // A fasil's verse: the same reader, with the verse outlined and no
    // services opened on it.
    router.go(mushafLocation(603, surah: 110, ayah: 1));
    await settle(tester);
    expect(tester.state(find.byType(MushafScreen)), same(before));
    expect(showing(603), isTrue);
    expect(find.byType(VerseGlow), findsOneWidget);
    expect(find.byType(VerseServicesPanel), findsNothing);
  });

  testWidgets('an old link to the reading-marks tab opens the fawasil tab', (
    tester,
  ) async {
    final container = await start(tester);
    await settle(tester, find.byType(MushafPage));
    unawaited(
      container.read(appRouterProvider).push('/mushaf/index?tab=marks'),
    );
    await settle(tester, find.byType(IndexScreen));
    expect(
      tester.widget<IndexScreen>(find.byType(IndexScreen)).tab,
      IndexTab.fawasil,
    );
    // One fawasil tab only: the old reading-marks tab is gone.
    expect(find.text('فواصل القراءة'), findsNothing);
    expect(IndexTab.values.map((t) => t.name), isNot(contains('marks')));
  });

  testWidgets('a touch on an index row warms its page, a tap lands on it', (
    tester,
  ) async {
    final container = await start(tester);
    await settle(tester, find.byType(MushafPage));
    expect(showing(604), isTrue);
    final router = container.read(appRouterProvider);
    unawaited(router.push('/mushaf/index'));
    await settle(tester, find.byType(TextField));
    // A page number typed in the search: its row opens page 597.
    await tester.enterText(find.byType(TextField), '597');
    final rows = find.byWidgetPredicate(
      (w) => w is IndexWarmRow && w.page == 597,
    );
    await settle(tester, rows);
    final cell = rows.last;
    final warmer = IndexWarmScope.maybeOf(tester.element(cell))!;

    final gesture = await tester.startGesture(tester.getCenter(cell));
    expect(warmer.target, 597);
    warmer.cancel();
    await gesture.up();
    await settle(
      tester,
      find.byWidgetPredicate((w) => w is MushafPage && w.page == 597),
    );
    expect(showing(597), isTrue);
    await tester.pump(const Duration(milliseconds: 300)); // the fade out
    expect(find.byType(IndexScreen), findsNothing);
    expect(router.canPop(), isFalse);
  });
}
