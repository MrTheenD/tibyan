import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tibyan/core/crash/crash_consent.dart';
import 'package:tibyan/core/db/content_database.dart' show ReciterRow;
import 'package:tibyan/core/privacy/store_privacy_prompt.dart';
import 'package:tibyan/core/router/app_router.dart' show linkArrivedProvider;
import 'package:tibyan/core/router/cover_observer.dart';
import 'package:tibyan/core/settings/settings_controller.dart';
import 'package:tibyan/core/theme/app_theme.dart';
import 'package:tibyan/core/theme/interface_style.dart';
import 'package:tibyan/core/theme/theme_registry.dart';
import 'package:tibyan/core/theme/theme_tokens.dart';
import 'package:tibyan/features/audio/recitation.dart';
import 'package:tibyan/features/audio/reciter_avatar.dart';
import 'package:tibyan/features/home/whats_new.dart';
import 'package:tibyan/features/home/whats_new_host.dart';
import 'package:tibyan/features/prayer/domain/prayed_prompt.dart';
import 'package:tibyan/features/prayer/domain/prayer_settings.dart'
    show PrayerKind;
import 'package:tibyan/features/prayer/presentation/prayed_card.dart';
import 'package:tibyan/features/prayer/services/adhan_presenter.dart';
import 'package:tibyan/l10n/app_localizations.dart';

/// «What's new» over home: once after an update, when home is calm, and
/// never lost to whatever else came first.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ThemeRegistry registry;
  setUpAll(() async => registry = await ThemeRegistry.load(rootBundle));

  final sheet = find.byKey(const Key('whatsNewList'));
  final done = find.byKey(const Key('whatsNewDone'));
  const updated = <String, Object>{
    'settings.onboardingDone': true,
    whatsNewSeenKey: 'build-42b',
  };

  /// Two reciters of the fixture's database; the second has a long name
  /// and no photo.
  ReciterRow reciter(int id, String ar, String en) => ReciterRow(
    id: id,
    nameAr: ar,
    nameEn: en,
    style: 'murattal',
    folderUrl: 'https://example.com/',
    sourceId: 1,
    riwaya: 'hafs',
  );
  final reciters = [
    reciter(1, 'قارئ أول', 'First Reciter'),
    reciter(
      9999,
      'قارئ ثانٍ طويل الاسم جدًا بن عبد الرحمن بن عبد الحكم',
      'Second Reciter of a Very Long Name ibn Abdulrahman',
    ),
  ];

  late SharedPreferences prefs;
  late ProviderContainer container;
  late GoRouter router;

  /// A start of the app at home. [saved]: what is on the device; null keeps
  /// what the run before left (a restart).
  Future<void> start(
    WidgetTester tester, {
    Map<String, Object>? saved,
    bool privacy = false,
    List<DueAsk> asks = const [],
    DateTime? link,
    Size size = const Size(390, 844),
    double scale = 1,
    String locale = 'ar',
    InterfaceStyle style = InterfaceStyle.makhtuta,
  }) async {
    await tester.pumpWidget(const SizedBox());
    if (saved != null) SharedPreferences.setMockInitialValues(saved);
    prefs = await SharedPreferences.getInstance();
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        themeRegistryProvider.overrideWithValue(registry),
        storePrivacyPromptProvider.overrideWithValue(privacy),
        dueAsksProvider.overrideWith((ref) async => asks),
        allRecitersProvider.overrideWith((ref) async => reciters),
      ],
    );
    addTearDown(container.dispose);
    container.read(linkArrivedProvider).value = link;
    Widget screen(String name) => Scaffold(body: Center(child: Text(name)));
    router = GoRouter(
      observers: [coverObserver],
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => WhatsNewHost(child: screen('home')),
        ),
        GoRoute(path: '/khatma', builder: (_, _) => screen('khatma')),
        GoRoute(path: '/search', builder: (_, _) => screen('search')),
        GoRoute(
          path: '/mushaf',
          builder: (_, _) => screen('mushaf'),
          routes: [
            GoRoute(
              path: 'audio',
              builder: (_, s) =>
                  screen('listen ${s.uri.queryParameters['reciter']}'),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
          locale: Locale(locale),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildTheme(
            style: registry.byId(registry.defaultStyleId),
            mode: ThemeModeId.light,
            uiFont: UiFont.changa,
            interfaceStyle: style,
          ),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
        ),
      ),
    );
    await tester.pump();
  }

  /// Home left alone long enough, and whatever opened, opened.
  Future<void> calm(WidgetTester tester) async {
    await tester.pump(whatsNewDelay);
    // The frame that shows home again may start the wait anew.
    await tester.pump(whatsNewDelay);
    await tester.pumpAndSettle();
  }

  BuildContext home(WidgetTester tester) => tester.element(find.text('home'));
  bool seen() => prefs.getString(whatsNewSeenKey) == whatsNewId;

  testWidgets('after an update: once, and not after a restart', (tester) async {
    await start(tester, saved: updated);
    expect(sheet, findsNothing);
    expect(seen(), isFalse);
    await calm(tester);
    expect(sheet, findsOneWidget);
    expect(seen(), isTrue);
    await tester.tap(done);
    await tester.pumpAndSettle();
    expect(sheet, findsNothing);

    // Neither on the next visit nor on the next start.
    unawaited(router.push('/khatma'));
    await tester.pumpAndSettle();
    router.pop();
    await calm(tester);
    expect(sheet, findsNothing);
    await start(tester);
    await calm(tester);
    expect(sheet, findsNothing);
  });

  testWidgets('a first install never sees it', (tester) async {
    await start(tester, saved: {});
    await calm(tester);
    expect(sheet, findsNothing);
    // As the first run ends ([SettingsController.completeOnboarding]).
    await container.read(settingsProvider.notifier).completeOnboarding();
    await start(tester);
    await calm(tester);
    expect(sheet, findsNothing);
  });

  testWidgets('stopped right after opening: seen, so not again', (
    tester,
  ) async {
    await start(tester, saved: updated);
    await tester.pump(whatsNewDelay);
    // Built, still below the edge of the screen: not shown yet.
    await tester.pump();
    expect(sheet, findsOneWidget);
    expect(seen(), isFalse);
    // Its first visible frame.
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 16));
    expect(seen(), isTrue);
    await start(tester);
    await calm(tester);
    expect(sheet, findsNothing);
  });

  testWidgets('home left before it opened: kept for the next visit', (
    tester,
  ) async {
    await start(tester, saved: updated);
    await tester.pump(const Duration(milliseconds: 300));
    unawaited(router.push('/khatma'));
    await calm(tester);
    expect(sheet, findsNothing);
    expect(seen(), isFalse);
    router.pop();
    await calm(tester);
    expect(sheet, findsOneWidget);
  });

  testWidgets('the mushaf replaces home: kept until home opens again', (
    tester,
  ) async {
    await start(tester, saved: updated);
    router.go('/mushaf');
    await calm(tester);
    expect(sheet, findsNothing);
    expect(seen(), isFalse);
    router.go('/');
    await tester.pump();
    await calm(tester);
    expect(sheet, findsOneWidget);
  });

  testWidgets('the crash reports\' question first: this visit is its own', (
    tester,
  ) async {
    await start(tester, saved: updated);
    unawaited(showCrashConsent(home(tester), suggestAgree: false));
    await calm(tester);
    expect(find.byKey(const Key('crashConsentDecline')), findsOneWidget);
    expect(sheet, findsNothing);
    await tester.tap(find.byKey(const Key('crashConsentDecline')));
    await calm(tester);
    expect(sheet, findsNothing, reason: 'not on the heels of another sheet');
    expect(seen(), isFalse);
    unawaited(router.push('/khatma'));
    await tester.pumpAndSettle();
    router.pop();
    await calm(tester);
    expect(sheet, findsOneWidget);
  });

  testWidgets('the store\'s privacy notice not accepted yet: it waits', (
    tester,
  ) async {
    await start(tester, saved: updated, privacy: true);
    await calm(tester);
    expect(sheet, findsNothing);
    expect(seen(), isFalse);
    await StorePrivacyPrompt.accept(prefs);
    await start(tester, privacy: true);
    await calm(tester);
    expect(sheet, findsOneWidget);
  });

  testWidgets('the adhan on its way: it waits', (tester) async {
    final presenter = AdhanPresenter(show: (_) async {});
    AdhanPresenter.instance = presenter;
    addTearDown(() => AdhanPresenter.instance = null);
    await start(tester, saved: updated);
    await presenter.present('/prayer/adhan', PrayerKind.asr, null);
    await calm(tester);
    expect(sheet, findsNothing);
    expect(seen(), isFalse);
    presenter.closed(null);
    await start(tester);
    await calm(tester);
    expect(sheet, findsOneWidget);
  });

  testWidgets('«هل صليت؟» just asked holds it; an old card does not', (
    tester,
  ) async {
    DueAsk ask(Duration ago) => DueAsk(
      prayer: PrayerKind.asr,
      day: '2026-12-24',
      at: DateTime.now().subtract(ago),
      nextAt: DateTime.now().add(const Duration(hours: 2)),
    );
    await start(
      tester,
      saved: updated,
      asks: [ask(const Duration(minutes: 5))],
    );
    container.listen(dueAsksProvider, (_, _) {});
    await tester.pump();
    await calm(tester);
    expect(sheet, findsNothing);
    expect(seen(), isFalse);

    await start(tester, asks: [ask(const Duration(hours: 3))]);
    container.listen(dueAsksProvider, (_, _) {});
    await tester.pump();
    await calm(tester);
    expect(sheet, findsOneWidget);
  });

  testWidgets('opened for a notification: its screen first, then home', (
    tester,
  ) async {
    await start(tester, saved: updated, link: DateTime.now());
    // The link's own screen is slow to be known.
    await calm(tester);
    expect(sheet, findsNothing);
    unawaited(router.push('/khatma'));
    await tester.pumpAndSettle();
    expect(find.text('khatma'), findsOneWidget);
    expect(seen(), isFalse);
    router.pop();
    await calm(tester);
    expect(sheet, findsOneWidget);
  });

  testWidgets('a link that comes while home waits takes the visit', (
    tester,
  ) async {
    await start(tester, saved: updated);
    await tester.pump(const Duration(milliseconds: 300));
    container.read(linkArrivedProvider).value = DateTime.now();
    await calm(tester);
    expect(sheet, findsNothing);
    expect(seen(), isFalse);
  });

  testWidgets('a screen that comes over the open sheet does not lose it', (
    tester,
  ) async {
    await start(tester, saved: updated);
    await calm(tester);
    unawaited(router.push('/khatma'));
    await tester.pumpAndSettle();
    expect(find.text('khatma'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    expect(sheet, findsOneWidget);
  });

  testWidgets('a screen opened in the same moment: seen once it is left', (
    tester,
  ) async {
    await start(tester, saved: {});
    var shown = 0;
    unawaited(showWhatsNew(home(tester), onShown: () => shown++));
    unawaited(router.push('/khatma'));
    await tester.pumpAndSettle();
    expect(find.text('khatma'), findsOneWidget);
    expect(shown, 0);
    router.pop();
    await tester.pumpAndSettle();
    expect(sheet, findsOneWidget);
    expect(shown, 1);
  });

  testWidgets('the app left for the background: it opens on the return', (
    tester,
  ) async {
    void to(List<AppLifecycleState> states) =>
        states.forEach(tester.binding.handleAppLifecycleStateChanged);
    await start(tester, saved: updated);
    to([
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]);
    await tester.pump(const Duration(seconds: 3));
    expect(sheet, findsNothing);
    expect(seen(), isFalse);
    to([
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]);
    await calm(tester);
    expect(sheet, findsOneWidget);
  });

  for (final destination in ['khatma', 'search']) {
    testWidgets('«جرّبها» closes the sheet and opens $destination', (
      tester,
    ) async {
      await start(tester, saved: updated);
      await calm(tester);
      final l = AppLocalizations.of(home(tester));
      final title = destination == 'search'
          ? l.wn210SearchServices
          : l.wn210Khatmas;
      final button = find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            widget.semanticsLabel == '${l.whatsNewTry}: $title',
      );
      await tester.scrollUntilVisible(
        button,
        200,
        scrollable: find
            .descendant(of: sheet, matching: find.byType(Scrollable))
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(find.text(destination), findsOneWidget);
      router.pop();
      await calm(tester);
      expect(sheet, findsNothing);
    });
  }

  testWidgets('new reciters: hidden until their ids are set and exist', (
    tester,
  ) async {
    expect(whatsNewReciters, [18, 19]);
    await start(tester, saved: {});
    final l = AppLocalizations.of(home(tester));
    for (final (ids, shown) in const [
      (whatsNewReciters, <int>[]),
      ([123456], <int>[]),
      ([9999, 123456], [9999]),
      ([9999, 1], [9999, 1]),
    ]) {
      unawaited(showWhatsNew(home(tester), reciters: ids));
      await tester.pumpAndSettle();
      // The card sits below the 2.2.0 notes in the list.
      final scrollable = find
          .descendant(of: sheet, matching: find.byType(Scrollable))
          .first;
      if (shown.isNotEmpty) {
        await tester.scrollUntilVisible(
          find.text(l.wn210RecitersTitle(shown.length)),
          200,
          scrollable: scrollable,
        );
      } else {
        await tester.scrollUntilVisible(
          find.text(l.wn210AutoScroll),
          200,
          scrollable: scrollable,
        );
      }
      await tester.pumpAndSettle();
      final avatars = tester.widgetList<ReciterAvatar>(
        find.byType(ReciterAvatar),
      );
      expect([for (final a in avatars) a.id], shown);
      expect(
        find.text(l.wn210RecitersTitle(shown.length)),
        shown.isEmpty ? findsNothing : findsOneWidget,
      );
      expect(find.text(l.wn210RecitersListen), findsNWidgets(shown.length));
      await tester.tap(done);
      await tester.pumpAndSettle();
    }
  });

  testWidgets('«استمع الآن» opens the listening screen on its reciter; back '
      'is home', (tester) async {
    await start(tester, saved: {});
    for (final (at, r) in reciters.indexed) {
      unawaited(showWhatsNew(home(tester), reciters: const [1, 9999]));
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(home(tester));
      await tester.scrollUntilVisible(
        find.text(l.wn210RecitersTitle(2)),
        200,
        scrollable: find
            .descendant(of: sheet, matching: find.byType(Scrollable))
            .first,
      );
      await tester.pumpAndSettle();
      final button = find.text(l.wn210RecitersListen).at(at);
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(find.text('listen ${r.id}'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);
      expect(sheet, findsNothing);
    }
  });

  testWidgets('a swipe down and Escape close it', (tester) async {
    await start(tester, saved: updated);
    await calm(tester);
    await tester.fling(sheet, const Offset(0, 300), 1500);
    await tester.pumpAndSettle();
    expect(sheet, findsNothing);

    unawaited(showWhatsNew(home(tester)));
    await tester.pumpAndSettle();
    expect(sheet, findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(sheet, findsNothing);
  });

  for (final style in InterfaceStyle.values) {
    for (final locale in ['ar', 'en']) {
      for (final (size, scale) in const [
        (Size(360, 640), 2.0),
        (Size(740, 360), 2.0),
        (Size(320, 568), 1.0),
        (Size(1280, 800), 1.0),
      ]) {
        testWidgets(
          'fits ${size.width.toInt()}×${size.height.toInt()} at $scale× in '
          '${style.name} ($locale), the button always in reach',
          (tester) async {
            await start(
              tester,
              saved: {},
              size: size,
              scale: scale,
              locale: locale,
              style: style,
            );
            unawaited(
              showWhatsNew(
                home(tester),
                riwayat: WhatsNewRiwaya.values,
                reciters: const [1, 9999],
              ),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            final screen = Offset.zero & size;
            void inReach() {
              final button = tester.getRect(done);
              expect(screen.expandToInclude(button), screen);
              expect(button.width, lessThanOrEqualTo(560));
              expect(done.hitTestable(), findsOneWidget);
            }

            inReach();
            for (var i = 0; i < 12; i++) {
              await tester.drag(sheet, const Offset(0, -400));
              await tester.pumpAndSettle();
            }
            expect(tester.takeException(), isNull);
            inReach();
          },
        );
      }
    }
  }
}
