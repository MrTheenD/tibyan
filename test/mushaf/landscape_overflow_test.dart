import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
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
import 'package:tibyan/features/mushaf/mushaf_providers.dart';
import 'package:tibyan/core/settings/app_settings.dart';

import '../testing/bundled_pages.dart';

/// A phone held sideways: the mushaf screen (every edition, with and
/// without its frame, menus shown) and the screens around it lay out
/// without overflowing.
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
    root = Directory.systemTemp.createTempSync('landscape');
    final dir = Directory(p.join(root.path, 'packs', 'pages-hafs-1441-v1'))
      ..createSync(recursive: true);
    final zip = bundledPagesArchive();
    for (final entry in zip.files) {
      File(p.join(dir.path, entry.name)).writeAsBytesSync(entry.content);
    }
    File(p.join(dir.path, '.installed')).writeAsStringSync('test');
  });
  tearDownAll(() => db.close());

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 30; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<ProviderContainer> open(
    WidgetTester tester,
    Size size,
    int page, {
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
      whatsNewSeenKey: whatsNewId,
      ...prefs,
    });
    final registry = (await tester.runAsync(
      () => ThemeRegistry.load(rootBundle),
    ))!;
    final flags = (await tester.runAsync(() => FeatureFlags.load(rootBundle)))!;
    final sp = await SharedPreferences.getInstance();
    final user = UserDatabase(NativeDatabase.memory());
    addTearDown(() => tester.runAsync(user.close));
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
        readingPositionProvider.overrideWith((ref) => Stream.value(null)),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const TibyanApp()),
    );
    await tester.pump(const Duration(seconds: 2));
    container.read(appRouterProvider).go('/mushaf?page=$page');
    await settle(tester);
    return container;
  }

  bool chromeShown() => find
      .byWidgetPredicate((w) => w.runtimeType.toString() == '_BottomControls')
      .evaluate()
      .isNotEmpty;

  testWidgets('page actions use three columns or wrap to fit the viewport', (
    tester,
  ) async {
    await open(tester, const Size(1440, 900), 50);
    if (!chromeShown()) {
      await tester.tapAt(const Offset(720, 4));
      await settle(tester);
    }

    final actions = find.byKey(const ValueKey('mushaf-page-actions'));
    Finder inside(Finder finder) =>
        find.descendant(of: actions, matching: finder);
    final jump = find.ancestor(
      of: inside(find.text('انتقال إلى صفحة')),
      matching: find.byWidgetPredicate((widget) => widget is FilledButton),
    );
    final modes = inside(find.byIcon(Icons.headphones_outlined));
    final views = inside(find.byIcon(Icons.screen_rotation_outlined));

    for (final size in [const Size(1440, 900), const Size(740, 360)]) {
      tester.view.physicalSize = size;
      await tester.pump();
      final bar = tester.getRect(actions);
      final center = tester.getCenter(jump);
      expect(center.dx, closeTo(bar.center.dx, 1));
      expect(tester.getCenter(modes).dx, greaterThan(center.dx));
      expect(tester.getCenter(views).dx, lessThan(center.dx));
      expect(tester.takeException(), isNull);
    }

    tester.view.physicalSize = const Size(320, 640);
    await tester.pump();
    expect(inside(find.byTooltip('انتقال إلى صفحة')), findsOneWidget);
    final autoScroll = inside(find.byIcon(Icons.keyboard_double_arrow_down));
    expect(
      tester.getCenter(modes).dy,
      lessThan(tester.getCenter(autoScroll).dy),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('auto-scroll sideways shows the page as wide as the screen', (
    tester,
  ) async {
    await open(tester, const Size(390, 844), 50);
    if (!chromeShown()) {
      await tester.tapAt(const Offset(195, 4));
      await settle(tester);
    }
    await tester.tap(find.byIcon(Icons.keyboard_double_arrow_down).first);
    await tester.pump(const Duration(milliseconds: 100));

    final list = find.byWidgetPredicate(
      (w) => w is ListView && w.itemExtent != null,
    );
    double extent() => tester.widget<ListView>(list).itemExtent!;
    double at() => tester.widget<ListView>(list).controller!.offset / extent();
    expect(extent(), tester.getSize(list).height);
    final start = at();
    expect(start, closeTo(start.roundToDouble(), 0.1));
    // Into the page, then the phone is turned: the same place in it.
    for (var i = 0; i < 100; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    final upright = at();
    expect(upright, greaterThan(start + 0.1));
    tester.view.physicalSize = const Size(844, 390);
    await tester.pump();
    final box = tester.getSize(list);
    expect(extent(), closeTo(box.width * 1.45, 1));
    expect(at(), closeTo(upright, 0.02));
    // And it goes on.
    final before = at();
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(at(), greaterThan(before));
    expect(tester.takeException(), isNull);
  });

  // Phones held sideways, tallest to shortest.
  const sizes = [Size(915, 412), Size(844, 390), Size(740, 360)];
  const looks = {
    'ornate frame': {'settings.style': 'hijazi'},
    'plain frame': {'settings.style': 'simple'},
    'no frame (focus)': {'settings.focusMode': true},
  };
  for (final edition in MushafEdition.values) {
    for (final MapEntry(key: look, value: prefs) in looks.entries) {
      for (final size in sizes) {
        testWidgets('${edition.name}, $look, $size: no overflow', (
          tester,
        ) async {
          final errors = <FlutterErrorDetails>[];
          final old = FlutterError.onError;
          FlutterError.onError = errors.add;
          addTearDown(() => FlutterError.onError = old);
          await open(
            tester,
            size,
            50,
            prefs: {'settings.edition': edition.name, ...prefs},
          );
          // The menus and the information bars over the page.
          if (!chromeShown()) {
            await tester.tapAt(Offset(size.width / 2, 4));
            await settle(tester);
          }
          FlutterError.onError = old;
          expect(
            errors.map((e) => e.exceptionAsString()),
            isEmpty,
            reason: 'layout errors on the mushaf screen',
          );
        });
      }
    }
  }
}
