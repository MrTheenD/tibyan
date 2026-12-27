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
import 'package:tibyan/features/home/home_screen.dart';
import 'package:tibyan/features/home/whats_new.dart';
import 'package:tibyan/features/home/whats_new_host.dart';
import 'package:tibyan/features/khatma/khatma_providers.dart';
import 'package:tibyan/features/mushaf/mushaf_providers.dart';
import 'package:tibyan/features/suggestions/suggestion_providers.dart';
import 'package:tibyan/features/suggestions/presentation/home_plans_card.dart';
import 'package:tibyan/l10n/app_localizations.dart';

import 'package:tibyan/features/suggestions/domain/suggestion.dart';
import 'package:tibyan/features/suggestions/presentation/suggestion_card.dart';

const _samples = [
  Suggestion(
    kind: SuggestionKind.tafsir,
    subject: '12:30',
    route: '/mushaf/tafsir?s=12&a=30',
    score: .5,
    args: {'surah': 12, 'ayah': 30},
    reasons: [SuggestionReason(ReasonId.meaningSearch)],
  ),
  Suggestion(
    kind: SuggestionKind.reflectVerses,
    subject: '3:8',
    route: '/mushaf?s=3&a=8&study=1&entry=home',
    secondaryRoute: '/mushaf?s=3&a=8&entry=home',
    score: .6,
    args: {'surah': 3, 'ayah': 8},
    reasons: [SuggestionReason(ReasonId.meaningSearch)],
  ),
];

/// Elderly mode's home shows the suggestion card too, with its buttons.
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
    String seen = whatsNewId,
  }) async {
    SharedPreferences.setMockInitialValues({
      'settings.onboardingDone': true,
      whatsNewSeenKey: seen,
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
          suggestionsProvider.overrideWith((ref) async => _samples),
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
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('the elderly home shows the suggestions with their buttons', (
    tester,
  ) async {
    await pump(
      tester,
      size: const Size(412, 2400),
      scale: 1,
      style: InterfaceStyle.values.first,
      elderly: true,
      english: false,
    );
    await tester.scrollUntilVisible(
      find.byType(SuggestionCarousel),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byType(SuggestionCarousel), findsOneWidget);
    expect(find.byKey(const ValueKey('suggestion-action')), findsOneWidget);
    expect(find.byKey(const ValueKey('suggestion-why')), findsOneWidget);
    expect(find.bySemanticsLabel('2/2'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  for (final elderly in [true, false]) {
    testWidgets('after an update «ما الجديد» opens over the '
        '${elderly ? 'elderly' : 'usual'} home', (tester) async {
      await pump(
        tester,
        size: const Size(390, 844),
        scale: elderly ? 1.25 : 1,
        style: InterfaceStyle.values.first,
        elderly: elderly,
        english: false,
        seen: 'build-42b',
      );
      await tester.pump(whatsNewDelay);
      // The home may keep moving (the countdown): no settling.
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final done = find.byKey(const Key('whatsNewDone'));
      expect(done.hitTestable(), findsOneWidget);
      expect(
        tester.getSize(done).height,
        greaterThanOrEqualTo(elderly ? 56 : 48),
      );
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(whatsNewSeenKey), whatsNewId);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
