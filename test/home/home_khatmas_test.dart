import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tibyan/core/db/content_database.dart';
import 'package:tibyan/core/db/user_database.dart';
import 'package:tibyan/core/settings/app_settings.dart';
import 'package:tibyan/core/settings/settings_controller.dart';
import 'package:tibyan/core/theme/app_theme.dart';
import 'package:tibyan/core/theme/interface_style.dart';
import 'package:tibyan/core/theme/theme_registry.dart';
import 'package:tibyan/core/theme/theme_tokens.dart';
import 'package:tibyan/core/ui/responsive.dart';
import 'package:tibyan/features/hifz/hifz_providers.dart';
import 'package:tibyan/features/home/home_screen.dart';
import 'package:tibyan/features/home/whats_new.dart';
import 'package:tibyan/features/khatma/data/khatmah_book.dart';
import 'package:tibyan/features/khatma/data/khatmah_store.dart';
import 'package:tibyan/features/khatma/domain/day.dart';
import 'package:tibyan/features/khatma/domain/interval_set.dart';
import 'package:tibyan/features/khatma/domain/khatmah.dart';
import 'package:tibyan/features/khatma/domain/quran_index.dart';
import 'package:tibyan/features/mushaf/mushaf_providers.dart';
import 'package:tibyan/features/suggestions/presentation/home_plans_card.dart';
import 'package:tibyan/features/suggestions/suggestion_providers.dart';
import 'package:tibyan/l10n/app_localizations.dart';

import '../khatma/support.dart';

/// The home with several khatmas: a card each, swiped between.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ContentDatabase db;
  late Directory root;
  late ThemeRegistry registry;
  late QuranIndex index;
  setUpAll(() async {
    db = ContentDatabase(
      NativeDatabase(
        File('assets/db/content.db'),
        setup: (raw) => raw.execute('PRAGMA query_only = ON'),
      ),
    );
    root = Directory.systemTemp.createTempSync('home_khatmas');
    registry = await ThemeRegistry.load(rootBundle);
    index = await realIndex();
  });
  tearDownAll(() => db.close());

  late UserDatabase user;
  late KhatmahBook book;
  late List<Uri> opened;
  late GoRouter router;

  final pager = find.byKey(const ValueKey('home-khatmas'));
  Finder card(String id) =>
      find.descendant(of: pager, matching: find.byKey(ValueKey(id)));

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// [names] khatmas k0, k1 …, k0 the primary one, `done` with today's
  /// portion read, `paused` paused.
  Future<void> pump(
    WidgetTester tester,
    List<String> names, {
    Set<int> done = const {},
    Set<int> paused = const {},
    int primary = 0,
    Size size = const Size(393, 852),
    double scale = 1,
    InterfaceStyle style = InterfaceStyle.handasi,
    ThemeModeId mode = ThemeModeId.light,
    bool english = false,
    bool elderly = false,
    bool still = false,
  }) async {
    SharedPreferences.setMockInitialValues({
      'settings.onboardingDone': true,
      whatsNewSeenKey: whatsNewId,
      'crash.consentAsked': true,
      'settings.interfaceStyle': style.name,
      'settings.elderlyMode': elderly,
    });
    final sp = await SharedPreferences.getInstance();
    user = UserDatabase(NativeDatabase.memory());
    addTearDown(() => tester.runAsync(user.close));
    book = KhatmahBook(store: KhatmahStore(user), index: index);
    final today = Day.today();
    await tester.runAsync(() async {
      for (final (i, name) in names.indexed) {
        final k = await book.create(
          Khatmah(
            uuid: 'k$i',
            title: name,
            startDate: today,
            targetDate: today.add(29),
            isPrimary: i == primary,
            createdAt: DateTime(2026, 1, 1 + i),
            counting: CountingMode.manual,
          ),
        );
        if (done.contains(i)) {
          await book.markRead(k, IntervalSet.range(1, 500));
        }
        if (paused.contains(i)) await book.pause('k$i');
      }
      await book.setPrimary('k$primary');
    });
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    opened = [];
    router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
        GoRoute(path: '/khatma', builder: (_, _) => const Text('khatma')),
        GoRoute(
          path: '/mushaf',
          builder: (_, state) {
            opened.add(state.uri);
            return const Text('mushaf');
          },
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          contentDatabaseProvider.overrideWithValue(db),
          userDatabaseProvider.overrideWithValue(user),
          themeRegistryProvider.overrideWithValue(registry),
          sharedPreferencesProvider.overrideWithValue(sp),
          packRootProvider.overrideWithValue(root),
          installedEditionsProvider.overrideWithValue(const {
            MushafEdition.madina1441,
          }),
          readingPositionProvider.overrideWith((ref) => Stream.value(null)),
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
        child: MaterialApp.router(
          routerConfig: router,
          scrollBehavior: const AppScrollBehavior(),
          locale: Locale(english ? 'en' : 'ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildTheme(
            style: registry.byId(registry.defaultStyleId),
            mode: mode,
            uiFont: UiFont.changa,
            interfaceStyle: style,
            elderly: elderly,
          ),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(scale),
              disableAnimations: still,
            ),
            child: child!,
          ),
        ),
      ),
    );
    await settle(tester);
    // Far down the list with large text: built once scrolled to.
    for (var i = 0; i < 6 && pager.evaluate().isEmpty; i++) {
      if (names.length - paused.length < 2 || elderly) return;
      await tester.drag(find.byType(ListView).last, const Offset(0, -300));
      await tester.pump();
    }
    if (pager.evaluate().isEmpty) return;
    await Scrollable.ensureVisible(tester.element(pager), alignment: .5);
    await tester.pump();
  }

  Future<String?> primary(WidgetTester tester) =>
      tester.runAsync<String?>(() async => (await book.primary())?.uuid);

  /// The card whose middle is on the pager.
  String shown(WidgetTester tester, int count) {
    final box = tester.getRect(pager);
    return [
      for (var i = 0; i < count; i++)
        if (box.contains(tester.getCenter(card('k$i')))) 'k$i',
    ].single;
  }

  const three = ['ختمة الشهر', 'ختمة العائلة', 'سورة البقرة'];

  testWidgets('one khatma, or one and a paused one: the card as it was', (
    tester,
  ) async {
    await pump(tester, ['ختمتي']);
    expect(pager, findsNothing);
    expect(find.text('اليوم'), findsOneWidget);
    expect(find.byIcon(Icons.swap_vert), findsNothing);
    await pump(tester, ['ختمتي', 'أخرى'], paused: {1});
    expect(pager, findsNothing);
    expect(find.text('اليوم: ختمتي'), findsOneWidget);
    expect(find.byIcon(Icons.swap_vert), findsOneWidget);
  });

  testWidgets('a card each, the primary one first, the next one peeking; '
      'swiping changes nothing; a tap continues that khatma', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await pump(
      tester,
      [...three, 'متوقفة'],
      primary: 1,
      done: {2},
      paused: {3},
    );
    expect(card('k3'), findsNothing);
    expect(shown(tester, 3), 'k1');
    final box = tester.getRect(pager);
    // Right to left: the next one shows at the left edge.
    final first = tester.getRect(card('k1')), next = tester.getRect(card('k0'));
    expect(first.right, moreOrLessEquals(box.right));
    expect(next.right, inExclusiveRange(box.left + 10, first.left));
    expect(
      find.descendant(of: card('k2'), matching: find.text('ورد اليوم مقروء')),
      findsOneWidget,
    );
    expect({
      for (var i = 0; i < 3; i++) tester.getSize(card('k$i')).height,
    }, hasLength(1));

    // A short nudge springs back; a drag turns one card.
    await tester.drag(pager, const Offset(40, 0));
    await tester.pumpAndSettle();
    expect(shown(tester, 3), 'k1');
    await tester.fling(card('k1'), const Offset(120, 0), 900);
    await tester.pumpAndSettle();
    expect(shown(tester, 3), 'k0');
    await tester.fling(card('k0'), const Offset(120, 0), 900);
    await tester.pumpAndSettle();
    expect(shown(tester, 3), 'k2');
    expect(tester.getRect(card('k2')).left, moreOrLessEquals(box.left));
    await tester.fling(card('k2'), const Offset(-120, 0), 900);
    await tester.pumpAndSettle();
    expect(shown(tester, 3), 'k0');
    expect(await primary(tester), 'k1');
    expect(opened, isEmpty);

    // Up and down over the cards scrolls the home.
    final before = tester.getTopLeft(pager).dy;
    await tester.drag(pager, const Offset(0, -60));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(pager).dy, isNot(before));
    expect(shown(tester, 3), 'k0');

    await tester.tap(card('k0'));
    // While the page opens the cards stay where they are.
    for (var i = 0; i < 12 && pager.evaluate().isNotEmpty; i++) {
      expect(shown(tester, 3), 'k0');
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }
    await settle(tester);
    expect(opened, isNotEmpty);
    expect(opened.last.queryParameters['page'], '1');
    expect(await primary(tester), 'k0');
    // Home again: it is first.
    router.go('/');
    await settle(tester);
    await Scrollable.ensureVisible(tester.element(pager), alignment: .5);
    await tester.pump();
    expect(shown(tester, 3), 'k0');
    expect(
      tester.getRect(card('k0')).right,
      moreOrLessEquals(tester.getRect(pager).right),
    );
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('made primary while the cards are looked at: they stay put', (
    tester,
  ) async {
    await pump(tester, three);
    await tester.tap(find.byKey(const ValueKey('khatma-dot-1')));
    await tester.pumpAndSettle();
    expect(shown(tester, 3), 'k1');
    final at = tester.getRect(card('k1'));
    await tester.runAsync(() => book.setPrimary('k2'));
    await settle(tester);
    expect(tester.getRect(card('k1')), at);
    // One before it paused elsewhere: the one shown stays shown.
    await tester.runAsync(() => book.pause('k0'));
    await settle(tester);
    expect(card('k0'), findsNothing);
    expect(
      tester.getRect(pager).contains(tester.getCenter(card('k1'))),
      isTrue,
    );
  });

  testWidgets('the switcher: all of them, and the one chosen comes first', (
    tester,
  ) async {
    await pump(tester, [...three, 'متوقفة'], paused: {3});
    await tester.tap(find.byIcon(Icons.swap_vert));
    await settle(tester);
    expect(find.byType(RadioListTile<String>), findsNWidgets(4));
    await tester.tap(find.widgetWithText(RadioListTile<String>, 'سورة البقرة'));
    await settle(tester);
    expect(await primary(tester), 'k2');
    expect(shown(tester, 3), 'k2');
    expect(
      tester.getRect(card('k2')).right,
      moreOrLessEquals(tester.getRect(pager).right),
    );
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('English: left to right', (tester) async {
    await pump(tester, ['Month', 'Family', 'Baqarah'], english: true);
    final box = tester.getRect(pager);
    expect(tester.getRect(card('k0')).left, moreOrLessEquals(box.left));
    expect(tester.getRect(card('k1')).left, lessThan(box.right - 10));
    await tester.fling(card('k0'), const Offset(-120, 0), 900);
    await tester.pumpAndSettle();
    expect(shown(tester, 3), 'k1');
  });

  testWidgets('a mouse and a keyboard: arrows, dots and Tab', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    await pump(tester, three, size: const Size(1440, 900));
    await tester.tap(find.byTooltip('الختمة التالية'));
    await tester.pumpAndSettle();
    expect(shown(tester, 3), 'k1');
    await tester.tap(find.byTooltip('الختمة السابقة'));
    await tester.pumpAndSettle();
    expect(shown(tester, 3), 'k0');
    await tester.tap(
      find.byKey(const ValueKey('khatma-dot-2')),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(shown(tester, 3), 'k2');
    // A click on the edge that shows brings it in, and opens nothing.
    final box = tester.getRect(pager);
    await tester.tapAt(
      Offset(box.right - 8, tester.getCenter(card('k2')).dy),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(shown(tester, 3), 'k1');
    expect(opened, isEmpty);
    // With Tab: the card the focus goes to is brought in whole.
    final ink = find.descendant(of: card('k0'), matching: find.byType(InkWell));
    Focus.of(
      tester.element(
        find.descendant(of: ink, matching: find.byType(Row)).first,
      ),
    ).requestFocus();
    await tester.pumpAndSettle();
    expect(shown(tester, 3), 'k0');
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(shown(tester, 3), 'k1');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester);
    expect(opened, hasLength(greaterThan(0)));
    expect(await primary(tester), 'k1');
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('less motion: a dot turns at once', (tester) async {
    await pump(tester, three, still: true);
    await tester.tap(find.byKey(const ValueKey('khatma-dot-1')));
    await tester.pump();
    expect(shown(tester, 3), 'k1');
  });

  testWidgets('a screen reader hears which card it is', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, three);
    expect(
      find.bySemanticsLabel(RegExp(r'ختمة العائلة.*الختمة ٢ من ٣$')),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('الختمة ٣ من ٣'), findsOneWidget);
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('elderly mode: one large button, for the primary khatma', (
    tester,
  ) async {
    await pump(tester, three, elderly: true);
    expect(pager, findsNothing);
    expect(find.text('اليوم: ختمة الشهر'), findsOneWidget);
    expect(find.textContaining('ختمة العائلة'), findsNothing);
  });

  const long = 'ختمة المراجعة السنوية مع أفراد العائلة والأصدقاء في رمضان';
  for (final style in InterfaceStyle.values) {
    for (final (size, scale) in const [
      (Size(320, 640), 1.0),
      (Size(360, 780), 2.0),
      (Size(393, 852), 1.3),
      (Size(780, 1100), 1.5),
      (Size(1440, 900), 1.0),
    ]) {
      testWidgets('fits: ${style.name}, ${size.width.toInt()}, ×$scale', (
        tester,
      ) async {
        for (final (names, english, mode) in [
          ([long, 'قصيرة'], false, ThemeModeId.light),
          ([for (var i = 0; i < 12; i++) '$long $i'], false, ThemeModeId.night),
          (
            ['Short', 'A long name for a yearly review'],
            true,
            ThemeModeId.light,
          ),
        ]) {
          await pump(
            tester,
            names,
            done: {1},
            size: size,
            scale: scale,
            style: style,
            english: english,
            mode: mode,
          );
          expect(tester.takeException(), isNull);
          final heights = {
            for (var i = 0; i < names.length; i++)
              tester.getSize(card('k$i')).height,
          };
          expect(heights, hasLength(1));
          // To the last one, dot by dot: always the one shown among them.
          for (var i = 1; i < names.length; i++) {
            await tester.tap(find.byKey(ValueKey('khatma-dot-$i')));
            await tester.pumpAndSettle();
            expect(shown(tester, names.length), 'k$i');
          }
          final box = tester.getRect(pager);
          for (final e
              in find
                  .byWidgetPredicate(
                    (w) =>
                        w.key is ValueKey<String> &&
                        (w.key! as ValueKey<String>).value.startsWith(
                          'khatma-dot',
                        ),
                  )
                  .evaluate()) {
            final r = tester.getRect(find.byElementPredicate((x) => x == e));
            expect(r.left, greaterThanOrEqualTo(box.left));
            expect(r.right, lessThanOrEqualTo(box.right));
          }
          expect(tester.takeException(), isNull);
        }
      });
    }
  }
}
