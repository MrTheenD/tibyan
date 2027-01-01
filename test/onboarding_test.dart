import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tibyan/app.dart';
import 'package:tibyan/core/db/content_database.dart';
import 'package:tibyan/core/db/user_database.dart';
import 'package:tibyan/core/flags/feature_flags.dart';
import 'package:tibyan/core/platform/desktop_shortcut.dart';
import 'package:tibyan/core/router/app_router.dart';
import 'package:tibyan/core/settings/app_settings.dart';
import 'package:tibyan/core/settings/settings_controller.dart';
import 'package:tibyan/core/theme/interface_style.dart';
import 'package:tibyan/core/theme/theme_registry.dart';
import 'package:tibyan/features/adhkar/adhkar_providers.dart';
import 'package:tibyan/features/adhkar/domain/adhkar_health.dart'
    show salawatSupported;
import 'package:tibyan/features/home/whats_new.dart';
import 'package:tibyan/features/home/whats_new_host.dart';
import 'package:tibyan/features/mushaf/mushaf_providers.dart';
import 'package:tibyan/features/onboarding/onboarding_frame.dart';
import 'package:tibyan/features/prayer/domain/prayer_settings.dart';
import 'package:tibyan/features/prayer/prayer_providers.dart';
import 'package:timezone/data/latest.dart' as tzdata;

void main() {
  setUpAll(tzdata.initializeTimeZones);
  // Some steps keep a spinner or a download going: pump a while instead
  // of waiting for stillness.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<ProviderContainer> launch(
    WidgetTester tester, [
    Map<String, Object> prefs = const {},
    List<Override> extra = const [],
  ]) async {
    SharedPreferences.setMockInitialValues(prefs);
    final (registry, flags, sp) = (await tester.runAsync(
      () async => (
        await ThemeRegistry.load(rootBundle),
        await FeatureFlags.load(rootBundle),
        await SharedPreferences.getInstance(),
      ),
    ))!;
    final user = UserDatabase(NativeDatabase.memory());
    final content = ContentDatabase(
      NativeDatabase(
        File('assets/db/content.db'),
        setup: (raw) => raw.execute('PRAGMA query_only = ON'),
      ),
    );
    addTearDown(
      () => tester.runAsync(() async {
        await user.close();
        await content.close();
      }),
    );
    final container = ProviderContainer(
      overrides: [
        userDatabaseProvider.overrideWithValue(user),
        contentDatabaseProvider.overrideWithValue(content),
        themeRegistryProvider.overrideWithValue(registry),
        featureFlagsProvider.overrideWithValue(flags),
        sharedPreferencesProvider.overrideWithValue(sp),
        // No edition is on this fresh device.
        packRootProvider.overrideWithValue(
          Directory.systemTemp.createTempSync('packs'),
        ),
        ...extra,
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const TibyanApp()),
    );
    // Past the splash screen.
    await tester.pump(const Duration(seconds: 2));
    await settle(tester);
    return container;
  }

  Future<void> next(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('onboarding-next')));
    await settle(tester);
  }

  String location(WidgetTester tester) => GoRouterLocation.of(tester);

  testWidgets('fresh install: nine steps, then the app', (tester) async {
    final container = await launch(tester);

    // Defaults: the «مخطوطة» interface, the plain page, light, new edition.
    final settings = container.read(settingsProvider);
    expect(settings.interfaceStyle, InterfaceStyle.makhtuta);
    expect(settings.styleId, 'simple');
    expect(settings.mode, ModeSetting.light);
    expect(settings.edition, MushafEdition.madina1441);

    // Step 1: language, titled in both languages.
    expect(location(tester), OnboardingStep.language.location);
    expect(find.textContaining('Choose your language'), findsOneWidget);
    expect(find.bySemanticsLabel('الخطوة ١ من ٩'), findsOneWidget);
    await tester.tap(find.text('English'));
    await settle(tester);
    expect(container.read(settingsProvider).language, LanguageSetting.en);
    expect(find.text('Skip all'), findsOneWidget);
    await tester.tap(find.text('العربية'));
    await settle(tester);
    await next(tester);

    // Step 2: interface style and light, elderly mode.
    expect(location(tester), OnboardingStep.style.location);
    expect(find.text('تخطَّ الكل'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('interfaceStyle.layli')));
    await settle(tester);
    expect(
      container.read(settingsProvider).interfaceStyle,
      InterfaceStyle.layli,
    );
    await next(tester);

    // Step 3: the page look.
    expect(location(tester), OnboardingStep.page.location);
    await next(tester);

    // Step 4: the page turn, the normal turn unless another is chosen.
    expect(location(tester), OnboardingStep.pageTurn.location);
    expect(container.read(settingsProvider).pageTurn, PageTurn.normal);
    for (final effect in PageTurn.values) {
      expect(find.byKey(ValueKey('onb-page-turn-${effect.name}')), findsOne);
    }
    final curl = find.byKey(const ValueKey('onb-page-turn-curl'));
    await tester.ensureVisible(curl);
    await tester.tap(curl);
    await tester.pump(const Duration(milliseconds: 100));
    expect(container.read(settingsProvider).pageTurn, PageTurn.curl);
    await next(tester);

    // Step 5: the edition.
    expect(location(tester), OnboardingStep.edition.location);
    final old = find.text('مصحف المدينة: الطبعة القديمة');
    await tester.ensureVisible(old);
    await settle(tester);
    await tester.tap(old);
    await settle(tester);
    expect(container.read(settingsProvider).edition, MushafEdition.madina1405);
    await next(tester);

    // Step 6: a reciter, skipped; streaming needs no download.
    expect(location(tester), OnboardingStep.reciter.location);
    expect(
      find.text('يمكنك الاستماع إلى أي قارئ عبر الإنترنت دون تحميل'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('onboarding-skip-step')));
    await settle(tester);

    // Step 7: prayer times, skipped: they stay off.
    expect(location(tester), OnboardingStep.prayer.location);
    expect(find.text('مواقيت الصلاة والأذان'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('onboarding-skip-step')));
    await settle(tester);
    expect(container.read(prayerSettingsProvider).enabled, isFalse);

    // Step 8: the adhkar reminders, skipped: they stay off.
    expect(location(tester), OnboardingStep.adhkar.location);
    expect(find.text('أذكار الصباح والمساء'), findsOneWidget);
    expect(find.byKey(const ValueKey('onb-adhkar-morning')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('onb-adhkar-salawat')),
      salawatSupported ? findsOneWidget : findsNothing,
    );
    await tester.tap(find.byKey(const ValueKey('onboarding-skip-step')));
    await settle(tester);
    final adhkar = container.read(adhkarSettingsProvider);
    expect(adhkar.morningOn, isFalse);
    expect(adhkar.eveningOn, isFalse);
    expect(adhkar.salawatOn, isFalse);

    // Step 9: the recitation model, skipped: the first run is over.
    expect(location(tester), OnboardingStep.tasmee.location);
    expect(
      find.text('المصدر والرخصة في «عن المصحف» › المصادر'),
      findsOneWidget,
    );
    expect(container.read(settingsProvider).onboardingDone, isFalse);
    await tester.tap(find.byKey(const ValueKey('onboarding-skip-step')));
    await settle(tester);
    expect(container.read(settingsProvider).onboardingDone, isTrue);
    // No «what's new» for a new reader.
    expect(
      container.read(sharedPreferencesProvider).getString(whatsNewSeenKey),
      whatsNewId,
    );
    expect(location(tester), isNot(startsWith('/onboarding')));
    await tester.pump(whatsNewDelay);
    await settle(tester);
    expect(find.byKey(const Key('whatsNewList')), findsNothing);
  });

  testWidgets('prayer times: the chosen city and its next prayer', (
    tester,
  ) async {
    const cairo = PrayerPlace(
      name: 'Cairo',
      arabicName: 'القاهرة',
      country: 'EG',
      lat: 30.044,
      lon: 31.236,
      timeZone: 'Africa/Cairo',
    );
    final container = await launch(tester, {
      prayerSettingsKey: const PrayerSettings(
        place: cairo,
        enabled: true,
      ).encode(),
    });
    container.read(appRouterProvider).go(OnboardingStep.prayer.location);
    await settle(tester);
    expect(find.byKey(const ValueKey('onb-prayer-place')), findsOneWidget);
    expect(find.text('القاهرة'), findsOneWidget);
    expect(find.textContaining('الصلاة القادمة: '), findsOneWidget);
    expect(find.byKey(const ValueKey('onb-prayer-change')), findsOneWidget);
    // Already on: nothing to skip, «متابعة» goes on.
    expect(find.text('تنبيهات الصلاة مفعّلة'), findsOneWidget);
    expect(find.byKey(const ValueKey('onboarding-skip-step')), findsNothing);
    await next(tester);
    // The adhkar step follows the prayer times.
    expect(location(tester), OnboardingStep.adhkar.location);
    await tester.tap(find.byKey(const ValueKey('onboarding-skip-step')));
    await settle(tester);
    expect(location(tester), OnboardingStep.tasmee.location);
  });

  testWidgets('adhkar step switches the reminders on with the same steps', (
    tester,
  ) async {
    final container = await launch(tester);
    container.read(appRouterProvider).go(OnboardingStep.adhkar.location);
    await settle(tester);
    expect(find.text('فعّل التذكيرات'), findsOneWidget);
    if (salawatSupported) {
      expect(find.byKey(const ValueKey('onb-adhkar-salawat')), findsOneWidget);
    }
    await tester.tap(find.byKey(const ValueKey('onb-adhkar-morning')));
    await settle(tester);
    expect(container.read(adhkarSettingsProvider).morningOn, isTrue);
    expect(location(tester), OnboardingStep.adhkar.location);
    // Any reminder on: «متابعة» goes on.
    await next(tester);
    expect(location(tester), OnboardingStep.tasmee.location);
  });

  testWidgets('adhkar step: «فعّل التذكيرات» turns them all on, then goes on', (
    tester,
  ) async {
    final container = await launch(tester);
    container.read(appRouterProvider).go(OnboardingStep.adhkar.location);
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('onboarding-next')));
    await settle(tester);
    final a = container.read(adhkarSettingsProvider);
    expect(a.morningOn, isTrue);
    expect(a.eveningOn, isTrue);
    expect(location(tester), OnboardingStep.tasmee.location);
  });

  testWidgets('prayer times with no city: the main button asks for it', (
    tester,
  ) async {
    final container = await launch(tester);
    container.read(appRouterProvider).go(OnboardingStep.prayer.location);
    await settle(tester);
    expect(find.byKey(const ValueKey('onb-prayer-place')), findsNothing);
    expect(find.text('اختر المدينة'), findsOneWidget);
    expect(find.byKey(const ValueKey('onboarding-skip-step')), findsOneWidget);
  });

  testWidgets('«skip all» from the first step keeps the defaults', (
    tester,
  ) async {
    final container = await launch(tester);
    await tester.tap(find.byKey(const ValueKey('onboarding-skip-all')));
    await settle(tester);
    final s = container.read(settingsProvider);
    expect(s.onboardingDone, isTrue);
    expect(s.interfaceStyle, InterfaceStyle.makhtuta);
    expect(s.styleId, 'simple');
    expect(s.edition, MushafEdition.madina1441);
    expect(location(tester), isNot(startsWith('/onboarding')));
  });

  testWidgets('an upgrading reader who finished it never sees it again', (
    tester,
  ) async {
    await launch(tester, {
      'settings.onboardingDone': true,
      whatsNewSeenKey: whatsNewId,
    });
    expect(location(tester), '/');
    expect(find.byType(OnboardingFrame), findsNothing);
  });

  testWidgets('a reader from before the flag (has seen «what\'s new») is '
      'not walked through it', (tester) async {
    final container = await launch(tester, {whatsNewSeenKey: 'older'});
    expect(container.read(settingsProvider).onboardingDone, isTrue);
    expect(find.byType(OnboardingFrame), findsNothing);
    // Theirs is an update: «what's new» opens, through the splash and all.
    await tester.pump(whatsNewDelay);
    await settle(tester);
    expect(find.byKey(const Key('whatsNewList')), findsOneWidget);
  });

  group('the desktop shortcut', () {
    final shortcut = find.byKey(const ValueKey('onboarding-desktop-shortcut'));

    Future<(ProviderContainer, _FakeShortcut)> store(
      WidgetTester tester,
    ) async {
      final fake = _FakeShortcut();
      final container = await launch(tester, const {}, [
        desktopShortcutAtFirstRunProvider.overrideWithValue(true),
        desktopShortcutProvider.overrideWithValue(fake),
      ]);
      return (container, fake);
    }

    Future<void> toLastStep(WidgetTester tester, ProviderContainer c) async {
      c.read(appRouterProvider).go(OnboardingStep.tasmee.location);
      await settle(tester);
    }

    testWidgets('the Store\'s Windows build ticks it on the last step', (
      tester,
    ) async {
      final (container, fake) = await store(tester);
      expect(shortcut, findsNothing);
      await toLastStep(tester, container);
      expect(tester.widget<CheckboxListTile>(shortcut).value, isTrue);
      await tester.tap(find.byKey(const ValueKey('onboarding-skip-step')));
      await settle(tester);
      expect(fake.names, ['تبيان']);
    });

    testWidgets('untaken, there is none', (tester) async {
      final (container, fake) = await store(tester);
      await toLastStep(tester, container);
      await tester.tap(shortcut);
      await settle(tester);
      expect(tester.widget<CheckboxListTile>(shortcut).value, isFalse);
      await tester.tap(find.byKey(const ValueKey('onboarding-skip-step')));
      await settle(tester);
      expect(container.read(settingsProvider).onboardingDone, isTrue);
      expect(fake.names, isEmpty);
    });

    testWidgets('«skip all» keeps the tick', (tester) async {
      final (_, fake) = await store(tester);
      await tester.tap(find.byKey(const ValueKey('onboarding-skip-all')));
      await settle(tester);
      expect(fake.names, ['تبيان']);
    });

    testWidgets('elsewhere it is not offered', (tester) async {
      final fake = _FakeShortcut();
      final container = await launch(tester, const {}, [
        desktopShortcutProvider.overrideWithValue(fake),
      ]);
      await toLastStep(tester, container);
      expect(shortcut, findsNothing);
      await tester.tap(find.byKey(const ValueKey('onboarding-skip-step')));
      await settle(tester);
      expect(fake.names, isEmpty);
    });
  });
}

class _FakeShortcut extends DesktopShortcut {
  final names = <String>[];

  @override
  Future<bool> create(String name) async {
    names.add(name);
    return true;
  }
}

/// The router's current location, read from the app's [MaterialApp].
abstract final class GoRouterLocation {
  static String of(WidgetTester tester) {
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp).first);
    final config = app.routerConfig! as dynamic;
    final String at = config.routerDelegate.currentConfiguration.uri.toString();
    return at;
  }
}
