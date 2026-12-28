import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart' show Icons, SnackBar, Switch;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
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
import 'package:tibyan/features/mushaf/data/writing_lines.dart';
import 'package:tibyan/features/mushaf/mushaf_providers.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/mushaf_page.dart';
import 'package:tibyan/features/print/print_page.dart';
import 'package:tibyan/features/print/print_scope.dart';
import 'package:tibyan/features/print/print_screen.dart';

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
    root = Directory.systemTemp.createTempSync('recitelines');
    final dir = Directory(p.join(root.path, 'packs', 'pages-hafs-1441-v1'))
      ..createSync(recursive: true);
    final zip = bundledPagesArchive();
    for (final name in ['597.svg.xz', '603.svg.xz', '604.svg.xz']) {
      final entry = zip.findFile(name)!;
      File(p.join(dir.path, entry.name)).writeAsBytesSync(entry.content);
    }
    File(p.join(dir.path, '.installed')).writeAsStringSync('test');
  });
  tearDownAll(
    () => db.close().timeout(const Duration(seconds: 5), onTimeout: () {}),
  );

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

  for (final toggle in [false, true]) {
    testWidgets(
      'recitation page print follows the writing lines switch: $toggle',
      (tester) async {
        final container = await start(tester);
        await settle(tester, find.byType(MushafPage));
        HiddenPlace place() => tester
            .widget<MushafPage>(
              find.byWidgetPredicate((w) => w is MushafPage && w.page == 604),
            )
            .interaction
            .hiddenPlace;
        final button = find.byIcon(Icons.visibility_off_outlined).first;
        if (button.evaluate().isEmpty) {
          await tester.tapAt(const Offset(300, 60));
          await settle(tester, button);
        }
        await tester.tap(button);
        await settle(tester, find.byType(Switch));
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.byType(Switch), findsOneWidget);
        expect(place(), HiddenPlace.blank);
        if (toggle) {
          await tester.tap(find.byType(Switch));
          await tester.pump();
          expect(place(), HiddenPlace.lines);
          expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
          expect(
            container.read(sharedPreferencesProvider).getBool('recite.lines'),
            isTrue,
          );
        }
        await tester.binding.setSurfaceSize(Size(toggle ? 360 : 412, 900));
        await tester.pump(const Duration(milliseconds: 250));
        final toast = find.byType(SnackBar);
        final print = find.descendant(
          of: toast,
          matching: find.byIcon(Icons.print_outlined),
        );
        final close = find.descendant(
          of: toast,
          matching: find.byIcon(Icons.close),
        );
        final title = find.descendant(
          of: toast,
          matching: find.text('أسطر للكتابة'),
        );
        final center = tester.getCenter(print).dy;
        for (final widget in [find.byType(Switch), close, title]) {
          expect(tester.getCenter(widget).dy, closeTo(center, 1));
        }
        expect(tester.takeException(), isNull);
        await tester.tap(print);
        await settle(tester, find.byType(PrintScreen));
        final screen = tester.widget<PrintScreen>(find.byType(PrintScreen));
        expect(screen.page, 604);
        expect(screen.scope.kind, PrintScopeKind.page);
        expect(screen.scope.number, 604);
        expect(
          screen.content,
          toggle ? PrintContent.lines : PrintContent.hidden,
        );
        expect(screen.start, isFalse);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 10));
        // What the app still asks of the database is answered before it closes.
        await settle(tester);
      },
    );
  }
}
