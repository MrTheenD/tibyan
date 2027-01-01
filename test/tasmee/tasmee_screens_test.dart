import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tibyan/core/settings/app_settings.dart';
import 'package:tibyan/core/settings/settings_controller.dart';
import 'package:tibyan/core/theme/app_theme.dart';
import 'package:tibyan/core/theme/theme_tokens.dart';
import 'package:tibyan/features/mushaf/mushaf_providers.dart';
import 'package:tibyan/features/mushaf/presentation/about_mushaf_screen.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/illuminated_frame.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/mushaf_page.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/old_mushaf_page.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/page_interaction.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/shamarly_page.dart';
import 'package:tibyan/features/print/print_page.dart';
import 'package:tibyan/features/print/print_screen.dart';
import 'package:tibyan/features/tasmee/data/model_auto_updater.dart';
import 'package:tibyan/features/tasmee/data/model_update_checker.dart';
import 'package:tibyan/features/tasmee/data/tasmee_backend.dart';
import 'package:tibyan/features/tasmee/data/tasmee_settings.dart';
import 'package:tibyan/features/tasmee/data/tasmee_words_repository.dart';
import 'package:tibyan/features/tasmee/data/tilawa_model_manager.dart';
import 'package:tibyan/features/tasmee/domain/alignment_engine.dart';
import 'package:tibyan/features/tasmee/domain/expected_words.dart';
import 'package:tibyan/features/tasmee/domain/recitation_range.dart';
import 'package:tibyan/features/tasmee/domain/tasmee_session_request.dart';
import 'package:tibyan/features/tasmee/presentation/tasmee_page.dart';
import 'package:tibyan/features/tasmee/presentation/tasmee_session_screen.dart';
import 'package:tibyan/features/tasmee/presentation/tasmee_settings_screen.dart';
import 'package:tibyan/features/tasmee/presentation/tasmee_setup_screen.dart';
import 'package:tibyan/features/tasmee/presentation/tasmee_train_card.dart';
import 'package:tibyan/l10n/app_localizations.dart';

import 'tasmee_fakes.dart';
import 'tasmee_test_env.dart';
import '../support/meta_finders.dart';

void main() {
  late TasmeeTestData data;
  setUpAll(() => data = TasmeeTestData.open(pages: [604]));
  tearDownAll(() => data.close());

  const ikhlas = SurahRange(112);
  const seen = {'tasmee.firstUseSeen': true};

  Future<TasmeeSessionRequest> request(
    WidgetTester tester, {
    TasmeeMode mode = TasmeeMode.continuous,
    ErrorBehavior? onError,
  }) async {
    final words = (await tester.runAsync(
      () => TasmeeWordsRepository(data.db).expectedWords(ikhlas),
    ))!;
    return TasmeeSessionRequest(
      range: ikhlas,
      words: words,
      mode: mode,
      onError: onError,
    );
  }

  /// The app's router around [start], with the routes the tasmee uses.
  Future<(ProviderContainer, FakeBackend, GoRouter)> pumpScreen(
    WidgetTester tester,
    Widget Function(BuildContext context) start, {
    Map<String, Object> prefs = seen,
    FakeBackend? backend,
    Size size = const Size(400, 860),
    String lang = 'ar',
    bool elderly = false,
    ThemeModeId mode = ThemeModeId.light,
    List overrides = const [],
  }) async {
    final fake = backend ?? FakeBackend();
    final container = await tasmeeContainer(
      tester,
      data,
      // The fake backend is the legacy Sherpa engine; Tilawa is the
      // default now and hides its model UI, so pin Sherpa unless a test
      // asks for the default engine explicitly.
      prefs: {TilawaModelManager.kEnginePref: 'sherpa', ...prefs},
      overrides: [tasmeeBackendProvider.overrideWithValue(fake), ...overrides],
    );
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Builder(builder: start),
          routes: [
            GoRoute(
              path: 'touch',
              builder: (_, _) => const Scaffold(body: Text('touch test')),
            ),
          ],
        ),
        GoRoute(
          path: '/tasmee/session',
          builder: (_, state) => TasmeeSessionScreen(
            request: state.extra! as TasmeeSessionRequest,
          ),
        ),
        GoRoute(
          path: '/mushaf',
          builder: (_, _) => const Scaffold(body: Text('mushaf')),
          routes: [
            GoRoute(
              path: 'about',
              builder: (_, _) => const AboutMushafScreen(),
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
          locale: Locale(lang),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: tasmeeTheme(container, mode: mode, elderly: elderly),
        ),
      ),
    );
    await settle(tester, rounds: 6);
    return (container, fake, router);
  }

  Future<(ProviderContainer, FakeBackend, GoRouter)> pumpSession(
    WidgetTester tester, {
    TasmeeMode mode = TasmeeMode.continuous,
    ErrorBehavior? onError,
    Map<String, Object> prefs = seen,
    FakeBackend? backend,
    Size size = const Size(400, 860),
    String lang = 'ar',
    bool elderly = false,
    List overrides = const [],
  }) async {
    final r = await request(tester, mode: mode, onError: onError);
    final out = await pumpScreen(
      tester,
      (_) => const Scaffold(body: Text('home')),
      prefs: prefs,
      backend: backend,
      size: size,
      lang: lang,
      elderly: elderly,
      overrides: overrides,
    );
    unawaited(out.$3.push('/tasmee/session', extra: r));
    await settle(tester, rounds: 8);
    return out;
  }

  Future<void> tapMain(WidgetTester tester) async {
    final main = find.byKey(const ValueKey('tasmee-main'));
    await tester.ensureVisible(main);
    await tester.tap(main);
    await settle(tester, rounds: 4);
  }

  Future<void> say(WidgetTester tester, FakeBackend b, String text) async {
    b.recognizer0.say(text);
    await settle(tester, rounds: 4);
  }

  /// Lets the session settle its last words and show the summary.
  Future<void> finish(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    await settle(tester, rounds: 4);
  }

  group('setup sheet', () {
    testWidgets('eight kinds, a live summary, defaults from the settings', (
      tester,
    ) async {
      TasmeeSessionRequest? started;
      await pumpScreen(
        tester,
        (_) => Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: TasmeeSetupSheet(
              onStart: (r) => started = r,
              onClose: () {},
            ),
          ),
        ),
        prefs: {
          ...seen,
          'tasmee.mode': 'verseByVerse',
          'tasmee.onError': 'stopToCorrect',
        },
      );
      for (final kind in [
        'سورة',
        'جزء',
        'حزب',
        'نصف حزب',
        'ربع حزب',
        '٣ أرباع حزب',
        'صفحات',
        'آيات',
      ]) {
        expect(find.text(kind), findsOneWidget, reason: kind);
      }
      // Al-Fatiha by default: 7 verses, 29 words, page 1.
      expect(findMetaContaining('٧ آيات · ٢٩ كلمة'), findsOneWidget);

      await tester.tap(find.text('جزء'));
      await settle(tester);
      expect(find.text('الجزء'), findsWidgets);
      expect(findMetaContaining('آية ·'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const ValueKey('tasmee-start')));
      await tester.tap(find.byKey(const ValueKey('tasmee-start')));
      await tester.pump();
      expect(started, isNotNull);
      expect(started!.range, const JuzRange(1));
      expect(started!.mode, TasmeeMode.verseByVerse);
      expect(started!.onError, ErrorBehavior.stopToCorrect);
    });

    testWidgets('the last session can be continued from the next verse', (
      tester,
    ) async {
      TasmeeSessionRequest? started;
      await pumpScreen(
        tester,
        (_) => Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: TasmeeSetupSheet(
              onStart: (r) => started = r,
              onClose: () {},
            ),
          ),
        ),
        prefs: {
          ...seen,
          'tasmee.last':
              '{"from":[2,6],"to":[2,16],"reached":[2,9],"accuracy":96}',
        },
      );
      expect(findMetaContaining('آخر تسميع: البقرة ٦–١٦ · ٩٦٪'), findsOne);
      await tester.tap(find.byKey(const ValueKey('tasmee-resume')));
      await settle(tester);
      expect(
        started!.range,
        const VerseRange(fromSurah: 2, fromAyah: 10, toSurah: 2, toAyah: 16),
      );
    });
  });

  group('model update', () {
    Widget setup(BuildContext _) => Scaffold(
      body: Align(
        alignment: Alignment.bottomCenter,
        child: TasmeeSetupSheet(onStart: (_) {}, onClose: () {}),
      ),
    );

    testWidgets('a newer model is offered calmly on opening the tasmee', (
      tester,
    ) async {
      final b = FakeBackend(mirrorVersion: '2');
      await pumpScreen(tester, setup, backend: b);
      expect(b.manifestFetches, 1);
      final row = find.byKey(const ValueKey('tasmee-model-update'));
      expect(row, findsOneWidget);
      expect(find.text('تحديث لنموذج التسميع متاح (١٢٦ م.ب)'), findsOneWidget);

      await tester.tap(row);
      await settle(tester);
      // The size and the Wi‑Fi note first; the model in use keeps working.
      expect(find.text('تحديث نموذج التسميع'), findsOneWidget);
      expect(find.textContaining('يبقى النموذج الحالي يعمل'), findsOneWidget);
      expect(find.textContaining('Wi‑Fi'), findsOneWidget);
      expect(b.downloads, isEmpty);
      await tester.tap(find.byKey(const ValueKey('tasmee-model-download')));
      await settle(tester);
      expect(b.downloads.single.version, '2');
      expect(b.installedVersion, '2');
      expect(row, findsNothing);
    });

    testWidgets('no offer when the model is current', (tester) async {
      await pumpScreen(tester, setup);
      expect(find.byKey(const ValueKey('tasmee-model-update')), findsNothing);
    });

    testWidgets('a newer model is fetched on Wi‑Fi without asking', (
      tester,
    ) async {
      final b = FakeBackend(mirrorVersion: '2');
      await pumpScreen(tester, setup, backend: b);
      // Let the real file work of the update run.
      for (var i = 0; i < 20 && b.wifiFetches.isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
      // The Wi‑Fi-only fetch was tried (it fails here: the calm offer with
      // its size stays, for mobile data).
      expect(b.wifiFetches, isNotEmpty);
      expect(find.byKey(const ValueKey('tasmee-model-update')), findsOneWidget);
    });

    testWidgets('the setting off: no automatic fetch, the offer stays', (
      tester,
    ) async {
      final b = FakeBackend(mirrorVersion: '2');
      await pumpScreen(
        tester,
        setup,
        backend: b,
        prefs: {...seen, TasmeeSettingsController.kAutoUpdateModel: false},
      );
      expect(b.wifiFetches, isEmpty);
      expect(find.byKey(const ValueKey('tasmee-model-update')), findsOneWidget);
    });

    testWidgets('after a switch, the new version is announced once', (
      tester,
    ) async {
      final (container, _, _) = await pumpScreen(
        tester,
        setup,
        prefs: {...seen, ModelAutoUpdater.kUpdatedNotice: '2'},
      );
      expect(find.text('تم تحديث نموذج التسميع إلى الإصدار ٢'), findsOneWidget);
      expect(
        container
            .read(sharedPreferencesProvider)
            .getString(ModelAutoUpdater.kUpdatedNotice),
        isNull,
      );
    });

    testWidgets('offline: quietly no offer', (tester) async {
      final b = FakeBackend(mirrorVersion: null);
      await pumpScreen(tester, setup, backend: b);
      expect(b.manifestFetches, 1);
      expect(find.byKey(const ValueKey('tasmee-model-update')), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('checked at most once a day', (tester) async {
      final b = FakeBackend(mirrorVersion: '2');
      final (container, _, _) = await pumpScreen(tester, setup, backend: b);
      container.invalidate(tasmeeModelUpdateProvider);
      await settle(tester);
      expect(b.manifestFetches, 1);
      expect(find.byKey(const ValueKey('tasmee-model-update')), findsOneWidget);
    });

    testWidgets('Tasmee settings offer the update too', (tester) async {
      final b = FakeBackend(mirrorVersion: '2');
      await pumpScreen(tester, (_) => const TasmeeSettingsScreen(), backend: b);
      final tile = find.byKey(const ValueKey('tasmee-model-update'));
      await tester.scrollUntilVisible(tile, 200);
      await tester.ensureVisible(tile);
      await tester.pumpAndSettle();
      expect(find.text('تحديث لنموذج التسميع متاح (١٢٦ م.ب)'), findsOneWidget);
      await tester.tap(tile);
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('tasmee-model-download')));
      await settle(tester);
      expect(b.downloads.single.version, '2');
      expect(b.deleted, 0);
    });
  });

  group('training card', () {
    testWidgets('closes the tasmee settings and explains the platform', (
      tester,
    ) async {
      await pumpScreen(tester, (_) => const TasmeeSettingsScreen());
      final card = find.byKey(const ValueKey('tasmee-train-card'));
      await tester.scrollUntilVisible(card, 300);
      await tester.pumpAndSettle();
      expect(
        find.text('ساعدنا في تحسين النموذج وتدريبه بتسجيلاتك'),
        findsOneWidget,
      );
      expect(find.textContaining('الخصوصية:'), findsOneWidget);
      // The steps open on demand.
      expect(find.textContaining('أنشئ حسابًا'), findsNothing);
      await tester.tap(find.text('كيف تشارك؟'));
      await tester.pumpAndSettle();
      expect(find.textContaining('أنشئ حسابًا ببريدك'), findsOneWidget);
      expect(find.text('٤'), findsOneWidget);
    });

    for (final (lang, elderly, size, mode) in [
      ('ar', true, const Size(360, 740), ThemeModeId.night),
      ('en', false, const Size(1440, 900), ThemeModeId.white),
    ]) {
      testWidgets('opens train.altibyan.app ($lang, elderly: $elderly)', (
        tester,
      ) async {
        final opened = <Uri>[];
        await pumpScreen(
          tester,
          (_) => Scaffold(
            body: ListView(
              children: [
                TasmeeTrainCard(
                  open: (u) async {
                    opened.add(u);
                    return true;
                  },
                ),
              ],
            ),
          ),
          lang: lang,
          elderly: elderly,
          size: size,
          mode: mode,
        );
        await tester.tap(find.byKey(const ValueKey('tasmee-train-how')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final button = find.byKey(const ValueKey('tasmee-train-open'));
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pump();
        expect(opened, [Uri.parse('https://train.altibyan.app')]);
      });
    }

    testWidgets('says so when the browser does not open', (tester) async {
      await pumpScreen(
        tester,
        (_) => Scaffold(
          body: ListView(children: [TasmeeTrainCard(open: (_) async => false)]),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('tasmee-train-open')));
      await tester.pump();
      expect(find.textContaining('تعذّر فتح المتصفح'), findsOneWidget);
    });
  });

  group('session', () {
    testWidgets('the first-use notice says it checks memorisation only', (
      tester,
    ) async {
      final (container, _, _) = await pumpSession(tester, prefs: const {});
      expect(find.text('التسميع يختبر حفظك، لا تجويدك'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('tasmee-notice-ok')));
      await settle(tester);
      expect(container.read(tasmeeSettingsProvider).firstUseSeen, isTrue);
      expect(find.text('التسميع يختبر حفظك، لا تجويدك'), findsNothing);
    });

    testWidgets('the page and the panel: the panel never covers the page', (
      tester,
    ) async {
      final (_, b, _) = await pumpSession(tester);
      final page = tester.getRect(find.byKey(const ValueKey('tasmee-page')));
      final panel = tester.getRect(find.byKey(const ValueKey('tasmee-panel')));
      expect(panel.top, greaterThanOrEqualTo(page.bottom - 0.5));
      expect(find.byType(MushafPage), findsOneWidget);
      expect(tester.widget<TasmeePage>(find.byType(TasmeePage)).page, 604);

      await tapMain(tester);
      expect(b.microphone0.running, isTrue);
      expect(find.text('أستمع إليك'), findsOneWidget);
      expect(find.text('إيقاف مؤقت'), findsOneWidget);
      final panel2 = tester.getRect(find.byKey(const ValueKey('tasmee-panel')));
      expect(panel2.top, greaterThanOrEqualTo(page.bottom - 0.5));
    });

    testWidgets('prints the displayed page when the microphone is idle', (
      tester,
    ) async {
      await pumpSession(tester, prefs: {...seen, 'recite.lines': true});
      final print = find.byTooltip('خيارات الطباعة');
      expect(print, findsOneWidget);
      await tester.tap(print);
      await settle(tester);
      final screen = tester.widget<PrintScreen>(find.byType(PrintScreen));
      expect(screen.page, 604);
      expect(screen.scope.number, 604);
      expect(screen.content, PrintContent.lines);
      expect(screen.start, isFalse);
    });

    testWidgets('words shown as recited; pause, resume, end, summary', (
      tester,
    ) async {
      final (container, b, router) = await pumpSession(tester);
      await tapMain(tester);
      await say(tester, b, 'قل هو الله أحد');
      final page = tester.widget<TasmeePage>(find.byType(TasmeePage));
      expect(page.state.statusOf(0), WordStatus.correct);
      expect(page.state.statusOf(4), WordStatus.hidden);
      // Verse 1 is done: its result shows in the panel.
      expect(findMetaContaining('الآية ١ · ١٠٠٪'), findsOneWidget);

      await tapMain(tester); // pause
      expect(b.microphone0.running, isFalse);
      expect(find.text('متابعة'), findsOneWidget);
      await tapMain(tester); // resume
      expect(b.microphone0.running, isTrue);

      await say(tester, b, 'الله الصمد لم يلد');
      final end = find.byKey(const ValueKey('tasmee-end'));
      await tester.ensureVisible(end);
      await tester.tap(end);
      await finish(tester);
      // The summary waits on the record save (real database work), so
      // wait for its sheet instead of assuming the fixed pumps above
      // were enough on a slow runner.
      final done = find.byKey(const ValueKey('tasmee-summary-done'));
      for (var i = 0; i < 40 && done.evaluate().isEmpty; i++) {
        await settle(tester, rounds: 2);
      }
      expect(done, findsOne);
      expect(find.text('انتهى التسميع'), findsWidgets);
      expect(find.text('آيات تحتاج مراجعة'), findsOneWidget);
      expect(find.byKey(const ValueKey('tasmee-summary-again')), findsOne);
      expect(b.recognizer0.disposed, isTrue);
      final last = container.read(tasmeeSettingsProvider).last!;
      expect((last.reachedSurah, last.reachedAyah), (112, 3));

      await tester.ensureVisible(done);
      await settle(tester, rounds: 2);
      await tester.tap(done);
      await settle(tester);
      expect(router.state.uri.path, '/');
    });

    PageInteraction pageInteractionOf(
      WidgetTester tester,
      MushafEdition edition,
    ) => switch (tasmeeEditionOf(edition)) {
      MushafEdition.madina1405 =>
        tester.widget<OldMushafPage>(find.byType(OldMushafPage)).interaction,
      MushafEdition.shamarly =>
        tester
            .widget<ShamarlyMushafPage>(find.byType(ShamarlyMushafPage))
            .interaction,
      _ => tester.widget<MushafPage>(find.byType(MushafPage)).interaction,
    };

    // Unpeek works natively on all three Hafs editions (1441, classic 1405,
    // and Shamarly) and falls back cleanly to 1441 for non-Hafs riwayat.
    for (final edition in MushafEdition.values) {
      testWidgets(
        'unpeek works with the ${edition.name} edition chosen for reading',
        (tester) async {
          final (container, b, _) = await pumpSession(
            tester,
            prefs: {...seen, 'settings.edition': edition.name},
            overrides: [
              availableEditionsProvider.overrideWithValue(
                MushafEdition.values.toSet(),
              ),
              installedEditionsProvider.overrideWithValue(
                MushafEdition.values.toSet(),
              ),
            ],
          );
          expect(container.read(editionProvider), edition);
          final effective = tasmeeEditionOf(edition);
          if (effective == MushafEdition.madina1405) {
            expect(find.byType(OldMushafPage), findsOneWidget);
          } else if (effective == MushafEdition.shamarly) {
            expect(find.byType(ShamarlyMushafPage), findsOneWidget);
          } else {
            expect(find.byType(MushafPage), findsOneWidget);
            for (var i = 0; i < 40; i++) {
              if (find
                  .bySemanticsLabel(RegExp('تُحمَّل الصفحة'))
                  .evaluate()
                  .isEmpty) {
                break;
              }
              await settle(tester, rounds: 2);
            }
            expect(
              find.bySemanticsLabel(RegExp('تُحمَّل الصفحة')),
              findsNothing,
              reason: 'the session page art loaded, not blank',
            );
          }
          var interaction = pageInteractionOf(tester, edition);
          expect(interaction.hidden, contains((surah: 112, ayah: 1)));

          await tapMain(tester);
          await say(tester, b, 'قل هو الله أحد');
          final page = tester.widget<TasmeePage>(find.byType(TasmeePage));
          expect(page.state.statusOf(0), WordStatus.correct);
          interaction = pageInteractionOf(tester, edition);
          expect(
            interaction.hidden,
            isNot(contains((surah: 112, ayah: 1))),
            reason: 'the recited verse is unpeeked on the page',
          );
          expect(interaction.hidden, contains((surah: 112, ayah: 2)));
        },
      );
    }

    testWidgets('skipping ahead reveals nothing on the classic edition', (
      tester,
    ) async {
      final (_, b, _) = await pumpSession(
        tester,
        prefs: {...seen, 'settings.edition': MushafEdition.madina1405.name},
        overrides: [
          installedEditionsProvider.overrideWithValue(
            MushafEdition.values.toSet(),
          ),
        ],
      );
      await tapMain(tester);
      // The third verse first: the two skipped verses stay covered.
      await say(tester, b, 'لم يلد ولم يولد');
      final page = tester.widget<TasmeePage>(find.byType(TasmeePage));
      expect(page.state.statusOf(0), WordStatus.hidden);
      final interaction = pageInteractionOf(tester, MushafEdition.madina1405);
      expect(interaction.hidden, contains((surah: 112, ayah: 1)));
      expect(interaction.hidden, contains((surah: 112, ayah: 2)));
    });

    testWidgets('the frame names the session surah, not the page opener', (
      tester,
    ) async {
      // Al-Insan 1-5 sit at the foot of page 578, which opens with
      // Al-Qiyamah 75:20; a session on Al-Insan must not present as
      // Al-Qiyamah.
      final container = await tasmeeContainer(tester, data, prefs: seen);
      await tester.pumpWidget(
        tasmeeApp(
          container,
          Scaffold(
            body: TasmeePage(
              page: 578,
              words: const [
                ExpectedWord(
                  index: 0,
                  verseId: 5625,
                  surah: 76,
                  ayah: 1,
                  word: 1,
                  page: 578,
                  display: 'هَلْ',
                  matching: 'هل',
                  isLastInVerse: false,
                  opensSurah: true,
                ),
              ],
              state: TasmeePageState(statusOf: (_) => WordStatus.hidden),
            ),
          ),
          theme: tasmeeTheme(container),
        ),
      );
      for (var i = 0; i < 40; i++) {
        final f = tester.widget<IlluminatedFrame>(
          find.byType(IlluminatedFrame),
        );
        if (f.info != null) break;
        await settle(tester, rounds: 2);
      }
      final frame = tester.widget<IlluminatedFrame>(
        find.byType(IlluminatedFrame),
      );
      expect(frame.info?.surahName, 'الانسان');
    });

    testWidgets('stop to correct: the wrong word waits, or is skipped', (
      tester,
    ) async {
      final (_, b, _) = await pumpSession(
        tester,
        onError: ErrorBehavior.stopToCorrect,
      );
      await tapMain(tester);
      await say(tester, b, 'قل هو الرحمن أحد');
      expect(find.text('أعد قراءة الكلمة المعلّمة بالأحمر'), findsOneWidget);
      var page = tester.widget<TasmeePage>(find.byType(TasmeePage));
      expect(page.state.waitingAt, 2);
      await tester.tap(find.text('تجاوزها'));
      await settle(tester);
      expect(find.text('أعد قراءة الكلمة المعلّمة بالأحمر'), findsNothing);
      page = tester.widget<TasmeePage>(find.byType(TasmeePage));
      expect(page.state.waitingAt, isNull);
      expect(page.state.statusOf(2), WordStatus.wrong);
    });

    testWidgets('the hint shows the next word, counted apart', (tester) async {
      final (_, b, _) = await pumpSession(tester);
      await tapMain(tester);
      await say(tester, b, 'قل هو');
      await tester.tap(find.byKey(const ValueKey('tasmee-hint')));
      await settle(tester);
      final page = tester.widget<TasmeePage>(find.byType(TasmeePage));
      expect(page.state.hinted, {2});
    });

    testWidgets('verse by verse: one verse, its result, then the next', (
      tester,
    ) async {
      final (_, b, _) = await pumpSession(
        tester,
        mode: TasmeeMode.verseByVerse,
        prefs: {...seen, 'tasmee.toastSeconds': 10},
      );
      expect(find.text('الآية ١ من ٤: اضغط وسمّعها'), findsOneWidget);
      await tapMain(tester);
      expect(find.text('الآية ١: أستمع إليك'), findsOneWidget);
      await say(tester, b, 'قل هو الله');
      await tester.tap(find.byKey(const ValueKey('tasmee-main'))); // done
      await finish(tester);
      // The verse's last word was not read: skipped.
      final page = tester.widget<TasmeePage>(find.byType(TasmeePage));
      expect(page.state.statusOf(3), WordStatus.skipped);
      expect(findMetaContaining('الآية ١ ·'), findsOneWidget);
      expect(find.text('سمّع الآية'), findsOneWidget);
    });

    testWidgets('microphone refused: settings, or the test by touch', (
      tester,
    ) async {
      final (_, b, _) = await pumpSession(
        tester,
        backend: FakeBackend(micDenied: true),
      );
      await tapMain(tester);
      expect(find.byKey(const ValueKey('tasmee-mic-denied')), findsOneWidget);
      expect(find.text('الميكروفون غير مسموح'), findsOneWidget);
      await tester.tap(find.text('افتح إعدادات الجهاز'));
      await settle(tester);
      expect(b.settingsOpened, 1);
      expect(find.text('اختبر حفظك باللمس بدلا من ذلك'), findsOneWidget);
    });

    testWidgets('model consent: size and offline, no credit on the sheet', (
      tester,
    ) async {
      final backend = FakeBackend(installed: false);
      await pumpSession(tester, backend: backend);
      expect(find.text('نموذج التسميع'), findsOneWidget);
      expect(find.textContaining('١٢٦ م.ب'), findsWidgets);
      expect(find.text('يعمل بعدها بلا إنترنت'), findsOneWidget);
      expect(find.textContaining('Wi‑Fi'), findsOneWidget);
      expect(find.textContaining('NVIDIA'), findsNothing);
      expect(find.textContaining('CC BY'), findsNothing);
      expect(find.textContaining('عن المصحف'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('tasmee-model-download')));
      await settle(tester);
      expect(backend.installed, isTrue);
      expect(find.text('نموذج التسميع'), findsNothing);
      expect(find.text('اضغط للبدء واقرأ من حفظك'), findsOneWidget);
    });

    testWidgets('default engine: Tilawa status row and download sheet', (
      tester,
    ) async {
      // No engine pin: Tilawa is the default and its model is not
      // installed here, so the setup sheet offers its one-time download
      // instead of the legacy model-update row.
      await pumpScreen(
        tester,
        (_) => Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: TasmeeSetupSheet(onStart: (_) {}, onClose: () {}),
          ),
        ),
        prefs: {...seen, TilawaModelManager.kEnginePref: 'tilawa'},
      );
      expect(
        find.byKey(const ValueKey('tasmee-tilawa-status')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('tasmee-model-update')), findsNothing);
      expect(find.textContaining('تلاوة v5'), findsOneWidget);
    });

    testWidgets('default engine: session asks for the Tilawa download', (
      tester,
    ) async {
      // A session on the default engine asks for the Tilawa download,
      // not the legacy model sheet.
      await pumpSession(
        tester,
        prefs: {...seen, TilawaModelManager.kEnginePref: 'tilawa'},
      );
      expect(
        find.text('تحميل محرك تلاوة (Tilawa v5) للعمل دون إنترنت'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('tasmee-model-download')), findsNothing);
    });

    testWidgets('elderly mode: larger controls', (tester) async {
      await pumpSession(tester, elderly: true, size: const Size(480, 900));
      final main = tester.getSize(
        find.descendant(
          of: find.byKey(const ValueKey('tasmee-main')),
          matching: find.byType(Material),
        ),
      );
      expect(main.width, 72);
    });

    testWidgets('English: left to right, English labels', (tester) async {
      await pumpSession(tester, lang: 'en');
      expect(findMeta('Tasmee · Al-Ikhlaas'), findsOneWidget);
      expect(find.text('Start'), findsOneWidget);
      final dir = Directionality.of(
        tester.element(find.byKey(const ValueKey('tasmee-panel'))),
      );
      expect(dir, TextDirection.ltr);
    });

    testWidgets('laptop: the panel beside the page', (tester) async {
      await pumpSession(tester, size: const Size(1440, 900));
      final page = tester.getRect(find.byKey(const ValueKey('tasmee-page')));
      final panel = tester.getRect(find.byKey(const ValueKey('tasmee-panel')));
      // Side by side (the page first, on the right in Arabic).
      expect(panel.right, lessThanOrEqualTo(page.left));
      expect(find.text('الآيات'), findsOneWidget);
    });
  });

  testWidgets('About › Sources credits the recognition model', (tester) async {
    await pumpScreen(tester, (_) => const AboutMushafScreen());
    final title = find.text(
      'نموذج التعرف على الكلام للتسميع (FastConformer العربي)',
    );
    await tester.scrollUntilVisible(title, 300);
    // More sources (a new reciter) leave the title at the bottom edge: bring
    // it fully into view before tapping.
    await tester.ensureVisible(title);
    await settle(tester);
    await tester.tap(title);
    await settle(tester);
    expect(find.textContaining('CC BY 4.0'), findsWidgets);
    // The installed model's own version and published credit.
    expect(find.text('الإصدار المثبّت: 1'), findsOneWidget);
    expect(find.textContaining('quantised to int8 by Tibyan.'), findsOneWidget);
    expect(
      find.text(
        'https://huggingface.co/nvidia/stt_ar_fastconformer_hybrid_large_pcd_v1.0',
      ),
      findsOneWidget,
    );
  });

  testWidgets('settings: defaults, model and history', (tester) async {
    final (container, b, _) = await pumpScreen(
      tester,
      (_) => const TasmeeSettingsScreen(),
      prefs: {
        ...seen,
        'tasmee.last':
            '{"from":[112,1],"to":[112,4],"reached":[112,4],"accuracy":100}',
      },
    );
    await tester.scrollUntilVisible(find.text('آية بآية'), 200);
    await tester.ensureVisible(find.text('آية بآية'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('آية بآية'));
    await tester.pump();
    expect(
      container.read(tasmeeSettingsProvider).mode,
      TasmeeMode.verseByVerse,
    );
    await tester.scrollUntilVisible(find.text('توقّف للتصحيح'), 200);
    await tester.ensureVisible(find.text('توقّف للتصحيح'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('توقّف للتصحيح'));
    await tester.pump();
    expect(
      container.read(tasmeeSettingsProvider).onError,
      ErrorBehavior.stopToCorrect,
    );
    // The Tilawa card above carries a space line of its own; scroll to
    // the legacy model's exact line.
    await tester.scrollUntilVisible(
      find.textContaining('المساحة المستخدمة: ١٢٦ م.ب'),
      200,
    );
    expect(find.textContaining('المساحة المستخدمة: ١٢٦ م.ب'), findsOneWidget);
    final auto = find.byKey(const ValueKey('tasmee-model-auto-update'));
    await tester.scrollUntilVisible(auto, 200);
    expect(find.text('تحديث النموذج تلقائيًا على الواي فاي'), findsOneWidget);
    expect(container.read(tasmeeSettingsProvider).autoUpdateModel, isTrue);
    await tester.ensureVisible(auto);
    await tester.pump();
    await tester.tap(auto);
    await tester.pump();
    expect(container.read(tasmeeSettingsProvider).autoUpdateModel, isFalse);

    await tester.scrollUntilVisible(find.text('حذف النموذج'), 200);
    await tester.ensureVisible(find.text('حذف النموذج'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف النموذج'));
    await settle(tester);
    // The shared «حذف «X»؟» dialog.
    expect(find.text('حذف «نموذج التسميع»؟'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'احذف'));
    await settle(tester);
    expect(b.deleted, 1);

    await tester.scrollUntilVisible(find.text('مسح سجل التسميع'), 200);
    await tester.ensureVisible(find.text('مسح سجل التسميع'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('مسح سجل التسميع'));
    await settle(tester);
    await tester.tap(find.text('تأكيد'));
    await settle(tester);
    expect(container.read(tasmeeSettingsProvider).last, isNull);
  });

  testWidgets('elderly theme: stock plain frame, covers the ground colour', (
    tester,
  ) async {
    final (container, _, _) = await pumpSession(
      tester,
      elderly: true,
      size: const Size(480, 900),
    );
    final t = tasmeeTheme(
      container,
      elderly: true,
    ).extension<TibyanTokens>()!.colors;
    final ground = tester.widget<ColoredBox>(
      find
          .ancestor(
            of: find.byType(MushafPage),
            matching: find.byType(ColoredBox),
          )
          .first,
    );
    expect(ground.color, t.paper);
  });
}
