import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tibyan/core/db/content_database.dart';
import 'package:tibyan/core/db/user_database.dart';
import 'package:tibyan/core/settings/settings_controller.dart';
import 'package:tibyan/core/theme/app_theme.dart';
import 'package:tibyan/core/theme/interface_style.dart';
import 'package:tibyan/core/theme/theme_registry.dart';
import 'package:tibyan/core/theme/theme_tokens.dart';
import 'package:tibyan/features/hifz/hifz_providers.dart';
import 'package:tibyan/core/ui/look_kit.dart';
import 'package:tibyan/core/ui/responsive.dart';
import 'package:tibyan/core/ui/surah_name.dart';
import 'package:tibyan/features/home/home_screen.dart';
import 'package:tibyan/features/home/next_prayer_card.dart';
import 'package:tibyan/features/home/whats_new_seen.dart';
import 'package:tibyan/features/khatma/khatma_providers.dart';
import 'package:tibyan/features/mushaf/mushaf_providers.dart';
import 'package:tibyan/features/suggestions/suggestion_providers.dart';
import 'package:tibyan/features/suggestions/presentation/home_plans_card.dart';
import 'package:tibyan/l10n/app_localizations.dart';

/// The home screen lays out without a RenderFlex overflow on tablets and
/// desktop windows (portrait and landscape), at larger text, in every
/// interface style, in elderly mode, ar and en.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ContentDatabase db;
  late Directory root;
  late ThemeRegistry registry;
  setUpAll(() async {
    db = ContentDatabase(
      NativeDatabase(
        File('assets/db/content.db'),
        setup: (raw) => raw.execute('PRAGMA query_only = ON'),
      ),
    );
    root = Directory.systemTemp.createTempSync('home_tablet');
    registry = await ThemeRegistry.load(rootBundle);
  });
  tearDownAll(() => db.close());

  Future<void> pump(
    WidgetTester tester, {
    required Size size,
    required double scale,
    required InterfaceStyle style,
    required bool elderly,
    required bool english,
  }) async {
    SharedPreferences.setMockInitialValues({
      'settings.onboardingDone': true,
      whatsNewSeenKey: whatsNewId,
      'settings.interfaceStyle': style.name,
      'settings.elderlyMode': elderly,
    });
    final sp = await SharedPreferences.getInstance();
    final user = UserDatabase(NativeDatabase.memory());
    addTearDown(() => tester.runAsync(user.close));
    // The view's size (what MediaQuery reports), not just the surface's:
    // the screen picks its layout from MediaQuery.
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          contentDatabaseProvider.overrideWithValue(db),
          userDatabaseProvider.overrideWithValue(user),
          themeRegistryProvider.overrideWithValue(registry),
          sharedPreferencesProvider.overrideWithValue(sp),
          packRootProvider.overrideWithValue(root),
          readingPositionProvider.overrideWith((ref) => Stream.value(null)),
          khatmaStatusProvider.overrideWith((ref) async => null),
          srsItemsProvider.overrideWith((ref) => Stream.value(const [])),
          journeyProvider.overrideWithValue((memorized: 0, mastered: 0)),
          juzLadderProvider.overrideWithValue((
            memorized: List.filled(30, 0.0),
            mastered: List.filled(30, 0.0),
          )),
          bookmarkSetsProvider.overrideWith((ref) => Stream.value(const [])),
          suggestionsProvider.overrideWith((ref) async => const []),
          homePlansProvider.overrideWith((ref, s) async => const HomePlans()),
        ],
        child: MaterialApp(
          // The app's own: scrollbars on tablets too.
          scrollBehavior: const AppScrollBehavior(),
          locale: Locale(english ? 'en' : 'ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildTheme(
            style: registry.byId(registry.defaultStyleId),
            mode: ThemeModeId.light,
            uiFont: UiFont.changa,
            interfaceStyle: style,
            elderly: elderly,
          ),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: const HomeScreen(),
        ),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump();
    }
  }

  for (final size in const [
    Size(768, 1024),
    Size(1024, 768),
    Size(820, 1180),
    Size(1180, 820),
    Size(1024, 1366),
    Size(1366, 1024),
    Size(1440, 900),
  ]) {
    for (final scale in const [1.0, 1.3]) {
      for (final english in [false, true]) {
        for (final elderly in [false, true]) {
          final tag =
              '${size.width.toInt()}x${size.height.toInt()} '
              'x$scale ${english ? 'en' : 'ar'}${elderly ? ' elderly' : ''}';
          testWidgets('home fits a tablet: $tag', (tester) async {
            for (final style in InterfaceStyle.values) {
              await pump(
                tester,
                size: size,
                scale: scale,
                style: style,
                elderly: elderly,
                english: english,
              );
              expect(
                tester.takeException(),
                isNull,
                reason: '${style.name} $tag',
              );
              // Scroll through the whole list so every tile is laid out.
              final list = find.byType(Scrollable).first;
              await tester.drag(
                list,
                const Offset(0, -3000),
                warnIfMissed: false,
              );
              await tester.pump();
              expect(
                tester.takeException(),
                isNull,
                reason: '${style.name} $tag (scrolled)',
              );
            }
          });
        }
      }
    }
  }

  // A tablet shows the side rail beside the page. On Android and iOS a
  // vertical scroll view without its own controller takes the screen's
  // PrimaryScrollController, so only one of the two may: the tablet
  // scrollbar asserts on a controller attached to two scroll views as soon
  // as the page scrolls.
  for (final size in const [Size(600, 960), Size(1376, 1032)]) {
    final tag = '${size.width.toInt()}x${size.height.toInt()}';
    testWidgets('tablet: the rail and the page keep apart scrolling: $tag', (
      tester,
    ) async {
      await pump(
        tester,
        size: size,
        scale: 1,
        style: InterfaceStyle.handasi,
        elderly: false,
        english: false,
      );
      final rail = find.byKey(const ValueKey('rail-list'));
      expect(rail, findsOneWidget);
      final primary = PrimaryScrollController.maybeOf(tester.element(rail));
      expect(primary?.positions.length ?? 0, lessThanOrEqualTo(1));
      final page = find
          .descendant(
            of: find.byType(HomeScreen),
            matching: find.byType(ListView),
          )
          .first;
      await tester.drag(page, const Offset(0, -400), warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
    });
  }

  // The desktop's default window (1280×820, less its title bar): under the
  // sections' mosaic sit the next prayer and the journey, and the journey
  // ends level with the reading column beside it.
  testWidgets('wide home: the sections end level with the reading column', (
    tester,
  ) async {
    for (final style in InterfaceStyle.values) {
      await tester.pumpWidget(const SizedBox());
      await pump(
        tester,
        size: const Size(1280, 790),
        scale: 1,
        style: style,
        elderly: false,
        english: false,
      );
      final grid = tester.getRect(find.byKey(const ValueKey('home-sections')));
      final prayer = tester.getRect(find.byType(NextPrayerCard));
      final journey = tester.getRect(
        find.byKey(const ValueKey('home-journey')),
      );
      final plans = tester.getRect(find.byKey(const ValueKey('home-plans')));
      expect(
        (prayer.top - grid.bottom - 16).abs(),
        lessThan(1),
        reason: '${style.name} prayer under sections',
      );
      expect(
        (journey.top - prayer.bottom - 16).abs(),
        lessThan(1),
        reason: '${style.name} journey under prayer',
      );
      expect(
        journey.bottom,
        greaterThanOrEqualTo(plans.bottom - 1),
        reason: '${style.name} journey reaches the reading column',
      );
    }
  });

  for (final size in const [Size(1440, 900), Size(1280, 800)]) {
    for (final scale in const [1.0, 1.5]) {
      final tag = '${size.width.toInt()}x${size.height.toInt()} x$scale';
      testWidgets('wide home: the reading column reaches the sections: $tag', (
        tester,
      ) async {
        for (final style in InterfaceStyle.values) {
          // A fresh ProviderScope per style.
          await tester.pumpWidget(const SizedBox());
          await pump(
            tester,
            size: size,
            scale: scale,
            style: style,
            elderly: false,
            english: false,
          );
          expect(tester.takeException(), isNull, reason: '${style.name} $tag');
          if (scale != 1.0) continue;
          final grid = tester.getRect(
            find.byKey(const ValueKey('home-sections')),
          );
          final prayer = tester.getRect(find.byType(NextPrayerCard));
          final journey = tester.getRect(
            find.byKey(const ValueKey('home-journey')),
          );
          final plans = tester.getRect(
            find.byKey(const ValueKey('home-plans')),
          );
          // Never a gap under the reading column beside the sections: the
          // mosaic takes the room left over the next prayer and the journey.
          expect(
            prayer.top,
            greaterThanOrEqualTo(grid.bottom),
            reason: '${style.name} $tag prayer under sections',
          );
          expect(
            journey.bottom,
            greaterThanOrEqualTo(plans.bottom - 1),
            reason: '${style.name} $tag bottom',
          );
          if (style != InterfaceStyle.makhtuta) {
            final arch = tester.getRect(find.byType(HeroArch).first);
            expect(
              (arch.top - grid.top).abs(),
              lessThan(1),
              reason: '${style.name} $tag top',
            );
            // The arch keeps the reading column's full width.
            expect(
              (arch.width - plans.width).abs(),
              lessThan(1),
              reason: '${style.name} arch full width',
            );
            // The button under the surah, both centred in the arch.
            final button = tester.getRect(
              find.byKey(const ValueKey('home-continue-button')),
            );
            final name = tester.getRect(find.byType(SurahNameText).first);
            expect(button.top, greaterThan(name.bottom), reason: style.name);
            expect(
              (button.center.dx - arch.center.dx).abs(),
              lessThan(2),
              reason: '${style.name} button centred',
            );
            expect(
              (name.center.dx - arch.center.dx).abs(),
              lessThan(2),
              reason: '${style.name} surah centred',
            );
          }
        }
      });
    }
  }
}
