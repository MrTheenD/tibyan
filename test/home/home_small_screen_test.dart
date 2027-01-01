import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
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
import 'package:tibyan/features/home/home_screen.dart';
import 'package:tibyan/features/home/whats_new_seen.dart';
import 'package:tibyan/features/khatma/khatma_providers.dart';
import 'package:tibyan/features/mushaf/mushaf_providers.dart';
import 'package:tibyan/features/suggestions/suggestion_providers.dart';
import 'package:tibyan/features/suggestions/presentation/home_plans_card.dart';
import 'package:tibyan/l10n/app_localizations.dart';

/// The home screen lays out without a RenderFlex overflow on small phones,
/// at larger text, in every interface style, in elderly mode, ar and en.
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
    root = Directory.systemTemp.createTempSync('home_small');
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

  for (final size in const [Size(320, 568), Size(360, 640)]) {
    for (final scale in const [1.0, 1.3]) {
      for (final english in [false, true]) {
        for (final elderly in [false, true]) {
          final tag =
              '${size.width.toInt()}x${size.height.toInt()} '
              'x$scale ${english ? 'en' : 'ar'}${elderly ? ' elderly' : ''}';
          testWidgets('home fits a small phone: $tag', (tester) async {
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

  testWidgets('the desktop Hijri chip is centered in the top bar', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    for (final size in const [Size(640, 800), Size(1280, 800)]) {
      for (final english in [false, true]) {
        await tester.pumpWidget(const SizedBox());
        await pump(
          tester,
          size: size,
          scale: 1.3,
          style: InterfaceStyle.makhtuta,
          elderly: false,
          english: english,
        );
        final bar = find.byKey(const ValueKey('home-wide-top-bar'));
        final chip = find.byKey(const ValueKey('hijri-chip'));
        expect(tester.getCenter(chip), tester.getCenter(bar));
        final labels = find.descendant(of: chip, matching: find.byType(Text));
        expect(labels, findsNWidgets(2));
        expect(
          tester.getCenter(labels.first).dx,
          closeTo(tester.getCenter(chip).dx, .01),
        );
        expect(tester.takeException(), isNull);
      }
    }
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('the phone bar stays pinned, gets a shadow and shrinks once '
      'scrolled; at once with reduce motion', (tester) async {
    for (final still in [false, true]) {
      await tester.pumpWidget(const SizedBox());
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(disableAnimations: still);
      await pump(
        tester,
        size: const Size(390, 844),
        scale: 1,
        style: InterfaceStyle.handasi,
        elderly: false,
        english: false,
      );
      final bar = find.byKey(const ValueKey('home-top-bar'));
      final top = tester.getRect(bar);
      expect(top.height, closeTo(72, 1)); // 60 + its padding
      final shadow = find.byKey(const ValueKey('home-top-bar-shadow'));
      expect(shadow, findsNothing);
      final list = find
          .descendant(
            of: find.byType(PinnedHomeBar),
            matching: find.byType(ListView),
          )
          .first;
      final pos = tester
          .state<ScrollableState>(
            find.descendant(of: list, matching: find.byType(Scrollable)).first,
          )
          .position;
      // (A first-use sheet covers the page here: scrolled directly.)
      pos.jumpTo(300);
      await tester.pump();
      if (!still) await tester.pump(const Duration(milliseconds: 300));
      final scrolled = tester.getRect(bar);
      expect(scrolled.top, top.top);
      expect(scrolled.height, closeTo(50, 1)); // 46 + its padding
      final shadowRect = tester.getRect(shadow);
      expect(shadowRect.top, scrolled.bottom);
      expect(shadowRect.height, 10);
      expect(
        tester.widget<IconButton>(find.byType(IconButton).first).iconSize,
        20,
      );
    }
    tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
  });
}
