import 'dart:io';

import 'package:drift/drift.dart' show BooleanExpressionOperators;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tibyan/core/db/content_database.dart';
import 'package:tibyan/core/flags/feature_flags.dart';
import 'package:tibyan/core/settings/app_settings.dart';
import 'package:tibyan/core/settings/settings_controller.dart';
import 'package:tibyan/core/theme/app_theme.dart';
import 'package:tibyan/core/theme/theme_registry.dart';
import 'package:tibyan/core/theme/theme_tokens.dart';
import 'package:tibyan/features/books/books_providers.dart';
import 'package:tibyan/features/books/data/book_pack.dart';
import 'package:tibyan/features/mushaf/data/riwaya_data.dart';
import 'package:tibyan/features/mushaf/data/mushaf_repository.dart';
import 'package:tibyan/features/mushaf/mushaf_providers.dart';
import 'package:tibyan/features/word_study/data/word_grammar.dart';
import 'package:tibyan/features/word_study/data/word_study_repository.dart';
import 'package:tibyan/features/word_study/word_study_sheet.dart';
import 'package:tibyan/l10n/app_localizations.dart';

import '../books/fake_pack.dart';

/// The sheets, drawn from the real bundled database.
void main() {
  late ContentDatabase db;

  setUpAll(() {
    db = ContentDatabase(
      NativeDatabase(
        File('assets/db/content.db'),
        setup: (raw) => raw.execute('PRAGMA query_only = ON'),
      ),
    );
  });
  tearDownAll(() => db.close());

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    bool wujuh = false,
    List<BookPack> packs = const [],
    RiwayaData? riwaya,
    bool riwayaFont = true,
    Size size = const Size(420, 2400),
    double textScale = 1,
    ThemeModeId mode = ThemeModeId.light,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await tester.runAsync(SharedPreferences.getInstance);
    final registry = (await tester.runAsync(
      () => ThemeRegistry.load(rootBundle),
    ))!;
    // The view, and not the surface alone: MediaQuery reads the view.
    tester.view.physicalSize = size * tester.view.devicePixelRatio;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          contentDatabaseProvider.overrideWithValue(db),
          themeRegistryProvider.overrideWithValue(registry),
          sharedPreferencesProvider.overrideWithValue(prefs!),
          featureFlagsProvider.overrideWithValue(
            FeatureFlags({Feature.wujuhNazair.key: wujuh}),
          ),
          installedBookPacksProvider.overrideWithValue(packs),
          editionProvider.overrideWithValue(
            riwaya == null ? MushafEdition.madina1441 : MushafEdition.warsh,
          ),
          riwayaDataProvider.overrideWith((ref) async => riwaya),
          riwayaFontProvider.overrideWithValue(
            riwaya == null || !riwayaFont ? null : 'KFGQPC_warsh',
          ),
        ],
        child: MaterialApp(
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildTheme(
            style: registry.byId(registry.defaultStyleId),
            mode: mode,
            uiFont: UiFont.plex,
          ),
          builder: (context, app) => MediaQuery.withClampedTextScaling(
            minScaleFactor: textScale,
            maxScaleFactor: textScale,
            child: app!,
          ),
          home: Scaffold(body: child),
        ),
      ),
    );
    // The queries run on the database's own isolate, off the test clock.
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
    }
  }

  /// The book's entries for a verse, read straight from the database.
  Future<List<GharibRow>> entries(WidgetTester tester, int s, int a) async =>
      (await tester.runAsync(
        () => WordStudyRepository(db).gharibOfVerse(s, a),
      ))!;

  testWidgets('al-Rahman: meaning, root, lemma and where the root occurs', (
    tester,
  ) async {
    await pump(tester, const WordStudySheet(surah: 1, ayah: 1, word: 3));

    expect(find.text('دراسة الكلمة'), findsOneWidget);
    // The book's entry, verbatim, with its source.
    final rahman = (await entries(tester, 1, 1))[1];
    expect((rahman.wordFrom, rahman.wordTo), (3, 3));
    expect(
      find.textContaining(rahman.body, findRichText: true),
      findsOneWidget,
    );
    expect(find.textContaining('نقاية'), findsOneWidget);
    // The corpus's root and lemma, with its source.
    expect(find.byKey(const ValueKey('root')), findsOneWidget);
    expect(find.text('ر ح م'), findsOneWidget);
    expect(
      find.textContaining(
        '\u0631\u0651\u064e\u062d\u0652\u0645\u064e\u0670\u0646',
        findRichText: true,
      ),
      findsOneWidget,
    );
    expect(find.textContaining('corpus.quran.com'), findsOneWidget);
    // Where the root occurs: its count, then the verses (1:1 first).
    // 339 words of ر ح م in 313 verses.
    expect(find.text('الكلمات: ٣٣٩، الآيات: ٣١٣'), findsOneWidget);
    // The header and the first verse where the root occurs.
    expect(find.text('سورة الفاتحة، الآية ١'), findsNWidgets(2));
  });

  testWidgets('choosing another word of the verse studies it', (tester) async {
    await pump(tester, const WordStudySheet(surah: 1, ayah: 1));
    expect(find.text('اختر كلمة من كلمات الآية'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('word-2')));
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
    }
    expect(find.text('أ ل ه'), findsOneWidget);
    // The book's first entry covers words 1 and 2 (bismi-llahi).
    final first = (await entries(tester, 1, 1)).first;
    expect(find.textContaining(first.body, findRichText: true), findsOneWidget);
  });

  testWidgets('a word without an entry shows none', (tester) async {
    // لِلَّهِ in 1:2: the book explains ٱلۡحَمۡدُ and ٱلۡعَٰلَمِينَ only.
    await pump(tester, const WordStudySheet(surah: 1, ayah: 2, word: 2));
    expect(
      find.text('لا شرح لهذه الكلمة في «الميسر في غريب القرآن».'),
      findsOneWidget,
    );
    final hamd = (await entries(tester, 1, 2)).first;
    expect(hamd.wordFrom, 1);
    expect(find.textContaining(hamd.body, findRichText: true), findsNothing);
  });

  testWidgets('word meanings of a verse list the book\'s entries', (
    tester,
  ) async {
    await pump(tester, const VerseMeaningsSheet(verses: [(surah: 1, ayah: 7)]));
    expect(find.text('معاني الكلمات'), findsOneWidget);
    for (final e in await entries(tester, 1, 7)) {
      expect(find.textContaining(e.body, findRichText: true), findsOneWidget);
    }
    expect(find.textContaining('نقاية'), findsOneWidget);
  });

  group('i\'rab and sarf', () {
    Future<WordGrammar> entry(WidgetTester t, int s, int a, int w) async {
      final words = verseWords(
        (await t.runAsync(
          () => (db.select(
            db.ayah,
          )..where((x) => x.surah.equals(s) & x.number.equals(a))).getSingle(),
        ))!,
      );
      final g = (await t.runAsync(() => SurahGrammar.load(s)))!;
      return g.of(a, w, words: words.length)!;
    }

    final irab = find.byKey(const ValueKey('irab'));
    final sarf = find.byKey(const ValueKey('sarf'));

    testWidgets('both verbatim, with the source credited', (tester) async {
      await pump(tester, const WordStudySheet(surah: 1, ayah: 1, word: 3));
      expect(find.text('الإعراب'), findsOneWidget);
      expect(find.text('الصرف'), findsOneWidget);
      final e = await entry(tester, 1, 1, 3);
      expect(e.irab, startsWith('نَعْتٌ مَجْرُورٌ'));
      expect(e.sarf, endsWith('(رحم).'));
      expect(find.text(e.irab!, findRichText: true), findsOneWidget);
      expect(find.text(e.sarf!, findRichText: true), findsOneWidget);
      expect(
        find.textContaining(
          'Tafsir Center for Quranic Studies (https://tafsir.net)',
        ),
        findsOneWidget,
      );
    });

    testWidgets('a word the source splits says there is no entry', (
      tester,
    ) async {
      await pump(tester, const WordStudySheet(surah: 27, ayah: 20, word: 4));
      expect(find.text('لا إعراب لهذه الكلمة في المصدر.'), findsOneWidget);
      expect(find.text('لا صرف لهذه الكلمة في المصدر.'), findsOneWidget);
      expect(irab, findsNothing);
      expect(sarf, findsNothing);
      expect(find.textContaining('tafsir.net'), findsNothing);
    });

    testWidgets('the longest entry fits a small screen, large text, dark', (
      tester,
    ) async {
      await pump(
        tester,
        const WordStudySheet(surah: 22, ayah: 4, word: 7),
        size: const Size(320, 640),
        textScale: 2,
        mode: ThemeModeId.night,
      );
      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(
        sarf,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.takeException(), isNull);
      expect(sarf, findsOneWidget);
    });

    group('on Warsh\'s pages', () {
      final warsh = RiwayaData.parse(
        File('test/fixtures/riwaya_warsh_sample.json').readAsStringSync(),
      );

      testWidgets('a word read as in Hafs: shown, and said to be Hafs\'s', (
        tester,
      ) async {
        await pump(
          tester,
          const WordStudySheet(surah: 1, ayah: 2, word: 4),
          riwaya: warsh,
        );
        final e = await entry(tester, 1, 2, 4);
        expect(find.text(e.irab!, findRichText: true), findsOneWidget);
        expect(find.text(e.sarf!, findRichText: true), findsOneWidget);
        expect(
          find.textContaining('المصدر على رواية حفص عن عاصم'),
          findsOneWidget,
        );
      });

      testWidgets('a word read as in Hafs, in a verse with one that is not: '
          'the sarf, and why there is no i\'rab', (tester) async {
        // Warsh reads مَلِكِ يَوْمِ اِ۬لدِّينِ.
        await pump(
          tester,
          const WordStudySheet(surah: 1, ayah: 4, word: 2),
          riwaya: warsh,
        );
        final e = await entry(tester, 1, 4, 2);
        expect(irab, findsNothing);
        expect(
          find.textContaining(
            'وليست كلمات هذه الآية وما يتصل بها كلها مطابقة لها يقينًا',
          ),
          findsOneWidget,
        );
        expect(find.text(e.sarf!, findRichText: true), findsOneWidget);
      });

      testWidgets('a verse read as in Hafs, after one that is not: the sarf, '
          "and why there is no i'rab", (tester) async {
        // 1:5 is the same; its i'rab rests on 1:4.
        final (g, words) = (await tester.runAsync(
          () async => (
            await SurahGrammar.load(1),
            verseWords(await MushafRepository(db).ayah(1, 5)),
          ),
        ))!;
        expect(g.restsOn(5), contains(4));
        expect(warsh.irabHolds(1, 5, words), isTrue);
        await pump(
          tester,
          const WordStudySheet(surah: 1, ayah: 5, word: 2),
          riwaya: warsh,
        );
        final e = await entry(tester, 1, 5, 2);
        expect(irab, findsNothing);
        expect(find.textContaining('وما يتصل بها'), findsOneWidget);
        expect(find.text(e.sarf!, findRichText: true), findsOneWidget);
      });

      testWidgets('a word read otherwise, also when chosen in the sheet: a '
          'note only', (tester) async {
        await pump(
          tester,
          const WordStudySheet(surah: 1, ayah: 4, word: 2),
          riwaya: warsh,
        );
        // Warsh reads مَلِكِ.
        await tester.tap(find.byKey(const ValueKey('word-1')));
        for (var i = 0; i < 6; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 100)),
          );
          await tester.pump();
        }
        expect(irab, findsNothing);
        expect(sarf, findsNothing);
        expect(find.textContaining('فلا يُعرض منها شيء هنا'), findsOneWidget);
        // Nor the meaning, the root and its places.
        expect(find.byKey(const ValueKey('root')), findsNothing);
        expect(find.text('المعنى'), findsNothing);
        expect(find.text('مواضع الجذر'), findsNothing);
      });

      /// The words of the row, and the font they are in.
      List<(String, String?)> row(WidgetTester tester) => [
        for (final chip in tester.widgetList<ChoiceChip>(
          find.byType(ChoiceChip),
        ))
          ((chip.label as Text).data!, (chip.label as Text).style?.fontFamily),
      ];

      testWidgets("the row and the heading are Warsh's own words, in its font "
          'and under its number', (tester) async {
        await pump(
          tester,
          const WordStudySheet(surah: 1, ayah: 4, word: 1),
          riwaya: warsh,
        );
        final own = warsh.words(1, 3);
        expect(own.first, isNot(contains('\u0670')));
        expect(row(tester), [for (final w in own) (w, 'KFGQPC_warsh')]);
        expect(find.text(own.first), findsNWidgets(2));
        expect(find.text('سورة الفاتحة، الآية ٣'), findsOneWidget);
        expect(
          find.textContaining('كلمات الآية هنا على رواية حفص'),
          findsNothing,
        );
      });

      testWidgets('a verse that is two in Warsh: the words of both, and no '
          "Hafs word taken for one of them", (tester) async {
        await pump(
          tester,
          const WordStudySheet(surah: 1, ayah: 7, word: 5),
          riwaya: warsh,
        );
        expect(row(tester).map((w) => w.$1), [
          ...warsh.words(1, 6),
          ...warsh.words(1, 7),
        ]);
        expect(find.text('سورة الفاتحة، الآية ٦–٧'), findsOneWidget);
        expect(
          tester
              .widgetList<ChoiceChip>(find.byType(ChoiceChip))
              .where((c) => c.selected),
          isEmpty,
        );
        expect(find.byKey(const ValueKey('root')), findsNothing);
      });

      testWidgets("the root's verses are said to be Hafs's", (tester) async {
        await pump(
          tester,
          const WordStudySheet(surah: 1, ayah: 2, word: 4),
          riwaya: warsh,
        );
        expect(find.byKey(const ValueKey('root')), findsOneWidget);
        expect(
          find.textContaining('الآيات الآتية بنصها وعدّها'),
          findsOneWidget,
        );
      });

      testWidgets('«معاني الكلمات»: only the entries whose words Warsh reads '
          'as Hafs does, and why the others are missing', (tester) async {
        const withheld = 'فلا يُعرض هنا';
        await pump(
          tester,
          const VerseMeaningsSheet(verses: [(surah: 1, ayah: 4)]),
          riwaya: warsh,
        );
        // يَوۡمِ ٱلدِّينِ: both the same, though مَلِكِ is not; and Warsh's number.
        final day = (await entries(tester, 1, 4)).single;
        expect(
          find.textContaining(day.body, findRichText: true),
          findsOneWidget,
        );
        expect(find.textContaining(withheld), findsNothing);
        expect(find.text('سورة الفاتحة، الآية ٣'), findsOneWidget);

        // 1:7 is two verses in Warsh: no word of it is taken as certain.
        await pump(
          tester,
          const VerseMeaningsSheet(verses: [(surah: 1, ayah: 7)]),
          riwaya: warsh,
        );
        for (final e in await entries(tester, 1, 7)) {
          expect(find.textContaining(e.body, findRichText: true), findsNothing);
        }
        expect(find.textContaining(withheld), findsOneWidget);

        // A Hafs edition has them all, and no note.
        await pump(
          tester,
          const VerseMeaningsSheet(verses: [(surah: 1, ayah: 7)]),
        );
        expect(find.textContaining(withheld), findsNothing);
      });

      for (final (why, ayah, font) in [
        ('without its font', 4, false),
        ('for the basmala it does not count', 1, true),
      ]) {
        testWidgets("$why: Hafs's words, and the sheet says so", (
          tester,
        ) async {
          await pump(
            tester,
            WordStudySheet(surah: 1, ayah: ayah, word: 1),
            riwaya: warsh,
            riwayaFont: font,
          );
          expect(row(tester).map((w) => w.$2).toSet(), {'UthmanicHafs'});
          expect(
            find.textContaining('كلمات الآية هنا على رواية حفص'),
            findsOneWidget,
          );
        });
      }

      testWidgets('a Hafs edition has none of these notes', (tester) async {
        await pump(tester, const WordStudySheet(surah: 1, ayah: 4, word: 1));
        final words = verseWords(
          (await tester.runAsync(() => MushafRepository(db).ayah(1, 4)))!,
        );
        expect(row(tester), [for (final w in words) (w, 'UthmanicHafs')]);
        expect(find.textContaining('رواية حفص'), findsNothing);
        expect(find.byKey(const ValueKey('root')), findsOneWidget);
      });
    });
  });

  test('every word of the mushaf has its place in the i\'rab and sarf, and '
      'only three have no entry', () async {
    final rows = await db.select(db.ayah).get();
    final none = <(int, int, int)>[];
    var count = 0;
    SurahGrammar? g;
    for (final (i, a) in rows.indexed) {
      if (i == 0 || rows[i - 1].surah != a.surah) {
        g = await SurahGrammar.load(a.surah);
      }
      final n = verseWords(a).length;
      expect(g!.wordCount(a.number), n, reason: '${a.surah}:${a.number}');
      for (var w = 1; w <= n; w++) {
        count++;
        final e = g.of(a.number, w, words: n)!;
        if (e.irab == null || e.sarf == null) {
          none.add((a.surah, a.number, w));
        }
      }
      // Aligned with another number of words: nothing.
      expect(g.of(a.number, 1, words: n + 1), isNull);
    }
    expect(count, 77430);
    // فَٱدَّٰرَٰءۡتُمۡ, without its second small alif in the source; مَالِيَ and
    // وَمَالِيَ, two words there.
    expect(none, [(2, 72, 4), (27, 20, 4), (36, 22, 1)]);
    // The words after the split keep their own entry.
    final naml = await SurahGrammar.load(27);
    expect(naml.of(20, 5, words: 11)!.sarf, startsWith('{لَا}'));
    expect(naml.of(20, 7, words: 11)!.sarf, startsWith('{الْهُدْهُدَ}'));
  });

  group('al-Damghani\'s senses of the word (wujuh)', () {
    late BookPack pack;
    setUp(() => pack = BookPack(fakeBooksPackDb()));
    tearDown(() => pack.close());

    testWidgets('the senses linked to this word, under their word header', (
      tester,
    ) async {
      await pump(
        tester,
        const WordStudySheet(surah: 1, ayah: 1, word: 3),
        wujuh: true,
        packs: [pack],
      );
      expect(find.text('الوجوه والنظائر'), findsOneWidget);
      // The header once, verbatim, then each sense verbatim.
      expect(find.text(fakeWordText, findRichText: true), findsOneWidget);
      expect(find.text(fakeWajh1, findRichText: true), findsOneWidget);
      expect(find.text(fakeWajh2, findRichText: true), findsOneWidget);
      expect(
        find.text('«كتاب وجوه تجريبي»، مؤلف تجريبي، تحقيق محقق تجريبي، ص ٧'),
        findsNWidgets(2),
      );
      expect(find.textContaining('ص ٨'), findsOneWidget);
    });

    testWidgets('a sense tied to another word is not shown', (tester) async {
      await pump(
        tester,
        const WordStudySheet(surah: 1, ayah: 1, word: 2),
        wujuh: true,
        packs: [pack],
      );
      expect(find.text(fakeWajh1, findRichText: true), findsNothing);
      expect(find.text(fakeWajh2, findRichText: true), findsOneWidget);
    });

    testWidgets('a sense whose header is not reviewed shows without one', (
      tester,
    ) async {
      await pump(
        tester,
        const WordStudySheet(surah: 1, ayah: 2, word: 1),
        wujuh: true,
        packs: [pack],
      );
      expect(find.text(fakeWajhOrphan, findRichText: true), findsOneWidget);
      // Its own heading (the book's), not another word's header text.
      expect(
        find.text('كلمة أخرى على وجهين', findRichText: true),
        findsOneWidget,
      );
      expect(find.textContaining(fakeWordText), findsNothing);
    });

    testWidgets('nothing when the flag is off, without a pack, or for a '
        'verse without senses', (tester) async {
      await pump(
        tester,
        const WordStudySheet(surah: 1, ayah: 1, word: 3),
        packs: [pack],
      );
      expect(find.text('الوجوه والنظائر'), findsNothing);
      await pump(
        tester,
        const WordStudySheet(surah: 1, ayah: 1, word: 3),
        wujuh: true,
      );
      expect(find.text('الوجوه والنظائر'), findsNothing);
      await pump(
        tester,
        const WordStudySheet(surah: 1, ayah: 3, word: 1),
        wujuh: true,
        packs: [pack],
      );
      expect(find.text('الوجوه والنظائر'), findsNothing);
    });
  });
}
