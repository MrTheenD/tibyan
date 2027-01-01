import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tibyan/core/db/content_database.dart';
import 'package:tibyan/core/settings/app_settings.dart';
import 'package:tibyan/core/router/app_router.dart';
import 'package:tibyan/core/ui/look_kit.dart';
import 'package:tibyan/features/audio/recitation.dart';
import 'package:tibyan/features/mushaf/data/riwaya_data.dart';
import 'package:tibyan/features/mushaf/mushaf_providers.dart';
import 'package:tibyan/features/mushaf/presentation/mushaf_screen.dart';
import 'package:tibyan/features/mushaf/presentation/verse_tajweed.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/mushaf_page.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/verse_services.dart';
import 'package:tibyan/features/search/search_engine.dart';
import 'package:tibyan/features/search/search_screen.dart';
import 'package:tibyan/features/tafsir/tafsir_screen.dart';
import 'package:tibyan/l10n/app_localizations.dart';

import '../tasmee/tasmee_test_env.dart';

class _RecordingRecitation extends RecitationController {
  (int, int?)? played;

  @override
  RecitationState build() => const RecitationState();

  @override
  Future<void> play(
    int surah, {
    int? from,
    int? to,
    int? rangeFrom,
    int? repeat,
    int? verseRepeat,
    Duration? silence,
    bool start = true,
    bool nearSpeech = false,
    int? word,
    ReciterRow? reciter,
  }) async {
    played = (surah, from);
  }
}

void main() {
  late TasmeeTestData data;
  setUpAll(() => data = TasmeeTestData.open(pages: [1, 2, 3]));
  tearDownAll(() => data.close());

  final field = find.byType(TextField);
  final panel = find.byType(VerseServicesPanel);
  final first = find.byKey(const ValueKey('search-result-1:4'));

  Future<GoRouter> open(
    WidgetTester tester, {
    bool warsh = false,
    double scale = 1,
    bool many = false,
    bool reader = false,
  }) async {
    tester.view
      ..physicalSize = Size(reader ? 600 : 360, 800)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    if (reader) {
      final messenger = tester.binding.defaultBinaryMessenger;
      const channel =
          'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle';
      messenger.setMockMessageHandler(
        channel,
        (_) async => const StandardMessageCodec().encodeMessage([null]),
      );
      addTearDown(() => messenger.setMockMessageHandler(channel, null));
    }
    final audio = _RecordingRecitation();
    final container = await tasmeeContainer(
      tester,
      data,
      prefs: const {'settings.keepScreenOn': false},
      overrides: [
        searchVersesProvider.overrideWith(
          (ref) async => [
            SearchVerse(1, 4, 'هدف', juz: 1),
            if (many)
              for (var ayah = 1; ayah <= 35; ayah++)
                SearchVerse(2, ayah, 'هدف', juz: 1),
          ],
        ),
        recitationProvider.overrideWith(() => audio),
        if (warsh) ...[
          editionProvider.overrideWith((ref) => MushafEdition.warsh),
          riwayaDataProvider.overrideWith(
            (ref) async => RiwayaData(
              id: 'warsh',
              nameAr: 'ورش',
              nameEn: 'Warsh',
              pageCount: 1,
              firstLine: 0,
              pitch: 1,
              openingInk: [],
              openingBody: [],
              fontFile: '',
              surahCounts: [7],
              surahStartPages: [1],
              verses: const [
                RiwayaVerse(
                  surah: 1,
                  ayah: 3,
                  page: 1,
                  juz: 1,
                  hafsFrom: 3,
                  hafsTo: 4,
                  text: '',
                ),
              ],
              polygonsByPage: {},
              linesByPage: {},
            ),
          ),
        ],
      ],
    );
    final router = reader
        ? (container.read(appRouterProvider)..go('/search'))
        : GoRouter(
            initialLocation: '/search',
            routes: [
              GoRoute(
                path: '/search',
                builder: (_, _) => const LookTheme(child: SearchScreen()),
              ),
            ],
          );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('ar'),
          theme: tasmeeTheme(container),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await settle(tester);
    await tester.enterText(field, 'هدف');
    await tester.pump(const Duration(milliseconds: 350));
    await settle(tester);
    return router;
  }

  testWidgets('long press opens the verse and preserves the scrolled results', (
    tester,
  ) async {
    final router = await open(tester, many: true);
    final scope = find.byKey(const ValueKey('search-scope'));
    await tester.tap(scope);
    await settle(tester);
    await tester.tap(find.widgetWithText(ChoiceChip, '١'));
    await settle(tester);
    final scopeLabel = tester.widget<IconButton>(scope).tooltip;
    final list = find.byType(ListView).first;
    final scroll = find
        .descendant(of: list, matching: find.byType(Scrollable))
        .first;
    await tester.drag(list, const Offset(0, -360));
    await settle(tester);
    final position = tester.state<ScrollableState>(scroll).position;
    final pixels = position.pixels;
    expect(pixels, greaterThan(0));
    final result = find
        .byWidgetPredicate((widget) {
          final key = widget.key;
          return key is ValueKey<String> &&
              key.value.startsWith('search-result-2:');
        })
        .hitTestable()
        .first;
    final label = (tester.widget(result).key! as ValueKey<String>).value;
    final ayah = int.parse(label.split(':').last);
    await tester.longPress(result);
    await settle(tester);
    expect(tester.widget<VerseServicesPanel>(panel).verses, [
      (surah: 2, ayah: ayah),
    ]);
    router.pop();
    await settle(tester);
    expect(panel, findsNothing);
    expect(position.pixels, pixels);
    expect(tester.widget<IconButton>(scope).tooltip, scopeLabel);
    expect(tester.widget<TextField>(field).controller!.text, 'هدف');
  });

  testWidgets(
    'tap opens the reader and each reader service returns to search',
    (tester) async {
      final router = await open(tester, reader: true);
      final mushaf = find.byType(MushafScreen);
      Map<String, String> params() =>
          GoRouterState.of(tester.element(mushaf)).uri.queryParameters;
      await tester.tap(first);
      await settle(tester);
      expect(params(), containsPair('a', '4'));
      final page = params()['page'];
      expect(page, isNotNull);
      router.pop();
      await settle(tester);

      // The verse's tajweed rules, and back to the results.
      await tester.longPress(first);
      await settle(tester);
      // Each rule with how many places it has.
      List<String> counts(Type inside) => [
        for (final chip in tester.widgetList<TajweedCountChip>(
          find.descendant(
            of: find.byType(inside),
            matching: find.byType(TajweedCountChip),
          ),
        ))
          chip.count,
      ];
      final onCard = counts(VerseTajweedCard);
      expect(onCard, isNotEmpty);
      await tester.tap(find.byType(VerseTajweedCard));
      await settle(tester);
      expect(counts(VerseTajweedScreen), onCard);
      final rules = tester.widget<VerseTajweedScreen>(
        find.byType(VerseTajweedScreen),
      );
      expect((rules.surah, rules.ayah), (1, 4));
      router.pop();
      await settle(tester);
      if (panel.evaluate().isNotEmpty) {
        router.pop();
        await settle(tester);
      }
      expect(first, findsOneWidget);

      for (final action in ['wordStudy', 'multiSelect', 'memorize']) {
        await tester.longPress(first);
        await settle(tester);
        final labels = AppLocalizations.of(tester.element(panel));
        if (action != 'multiSelect') {
          await tester.tap(find.text(labels.servicesMore));
          await settle(tester);
        }
        final control = find.text(switch (action) {
          'wordStudy' => labels.wordStudy,
          'multiSelect' => labels.multiSelect,
          _ => labels.servicesMemorize,
        });
        await tester.ensureVisible(control);
        await tester.tap(control);
        await settle(tester);
        expect(params(), containsPair('page', page));
        expect(params(), containsPair('a', '4'));
        final currentPage = tester.widget<MushafPage>(
          find
              .byWidgetPredicate(
                (widget) =>
                    widget is MushafPage && widget.page.toString() == page,
              )
              .hitTestable(),
        );
        final l = AppLocalizations.of(tester.element(mushaf));
        if (action == 'memorize') {
          expect(params(), containsPair('memorize', '1'));
          expect(params(), containsPair('from', '1:4'));
          expect(params(), containsPair('to', '1:4'));
          expect(currentPage.interaction.coveredWords, isNotEmpty);
          expect(
            find.text(l.memorizeRevealVerse).hitTestable(),
            findsOneWidget,
          );
        } else {
          expect(params(), containsPair('verseAction', action));
          if (action == 'wordStudy') {
            expect(find.text(l.wordPickHint).hitTestable(), findsOneWidget);
            expect(currentPage.interaction.onPick, isNotNull);
          } else {
            expect(currentPage.interaction.showHandles, isTrue);
            expect(currentPage.interaction.selection, {(surah: 1, ayah: 4)});
          }
        }
        router.pop();
        await settle(tester);
        expect(first, findsOneWidget);
        expect(tester.widget<TextField>(field).controller!.text, 'هدف');
      }
    },
  );

  testWidgets('screen readers can find and invoke the named verse action', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      await open(tester);
      final l = AppLocalizations.of(tester.element(first));
      final node = tester.getSemantics(first);
      final data = node.getSemanticsData();
      expect(data.hasAction(SemanticsAction.longPress), isTrue);
      final actions = data.customSemanticsActionIds!.map(
        CustomSemanticsAction.getAction,
      );
      expect(
        actions.where(
          (action) =>
              action?.action == SemanticsAction.longPress &&
              action?.hint == l.searchOpenVerseServices,
        ),
        hasLength(1),
      );
      node.owner!.performAction(node.id, SemanticsAction.longPress);
      await settle(tester);
      expect(tester.widget<VerseServicesPanel>(panel).verses, [
        (surah: 1, ayah: 4),
      ]);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('right click opens the same panel at 200% on width 360', (
    tester,
  ) async {
    await open(tester, scale: 2);
    final mouse = await tester.createGesture(
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryMouseButton,
    );
    await mouse.down(tester.getCenter(first));
    await mouse.up();
    await settle(tester);
    expect(tester.widget<VerseServicesPanel>(panel).verses, [
      (surah: 1, ayah: 4),
    ]);
    expect(
      tester.getSize(panel).height,
      lessThanOrEqualTo(800 * VerseServicesPanel.maxHeightShare),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Warsh listens with its number and opens tafsir with the exact Hafs result',
    (tester) async {
      await open(tester, warsh: true);
      await tester.longPress(first);
      await settle(tester);
      final services = tester.widget<VerseServicesPanel>(panel);
      expect(services.verses, [(surah: 1, ayah: 3)]);
      expect(services.onCopy, isNull);
      // No tajweed data but of Hafs.
      expect(services.tajweed, isNull);
      expect(services.onShareText, isNull);
      final audio = ProviderScope.containerOf(
        tester.element(first),
      ).read(recitationProvider.notifier) as _RecordingRecitation;
      services.onListen();
      await settle(tester);
      expect(audio.played, (1, 3));
      await tester.longPress(first);
      await settle(tester);
      tester.widget<VerseServicesPanel>(panel).onTafsir();
      await settle(tester);
      final tafsir = tester.widget<TafsirScreen>(find.byType(TafsirScreen));
      expect(tafsir.ayah, 4);
      expect(tafsir.riwayaAyah, 3);
    },
  );
}
