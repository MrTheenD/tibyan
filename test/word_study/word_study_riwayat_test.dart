import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tibyan/core/db/content_database.dart';
import 'package:tibyan/core/flags/feature_flags.dart';
import 'package:tibyan/core/settings/app_settings.dart';
import 'package:tibyan/core/settings/settings_controller.dart';
import 'package:tibyan/core/theme/app_theme.dart';
import 'package:tibyan/core/theme/theme_registry.dart';
import 'package:tibyan/core/theme/theme_tokens.dart';
import 'package:tibyan/features/books/books_providers.dart';
import 'package:tibyan/features/mushaf/data/page_pack.dart';
import 'package:tibyan/features/mushaf/data/riwaya_data.dart';
import 'package:tibyan/features/mushaf/mushaf_providers.dart';
import 'package:tibyan/features/word_study/data/word_study_repository.dart';
import 'package:tibyan/features/word_study/word_study_providers.dart';
import 'package:tibyan/features/word_study/word_study_sheet.dart';
import 'package:tibyan/l10n/app_localizations.dart';

/// The word study on the pages of the four riwayat, with their real text and
/// fonts. Needs the installed packs; writes pictures and a list of the words
/// where asked:
///   `TIBYAN_PACKS=<folder with packs/pages-…> TIBYAN_SHEETS_OUT=<folder>`
///   `flutter test test/word_study/word_study_riwayat_test.dart`
void main() {
  test('meaning ranges fail closed without complete evidence', () {
    GharibRow entry(int? from, int? to) => GharibRow(
      surah: 1,
      ayah: 1,
      ord: 1,
      wordFrom: from,
      wordTo: to,
      phrase: '',
      body: '',
    );
    const partial = (words: {1, 3}, whole: false);
    const whole = (words: {1, 2, 3}, whole: true);
    expect(meaningHolds(entry(1, 1), null), isFalse);
    expect(meaningHolds(entry(1, 1), partial), isTrue);
    expect(meaningHolds(entry(1, 3), partial), isFalse);
    expect(meaningHolds(entry(null, null), partial), isFalse);
    expect(meaningHolds(entry(null, null), whole), isTrue);
    for (final (from, to) in [(1, null), (null, 1), (0, 1), (3, 2), (1, 4)]) {
      expect(meaningHolds(entry(from, to), whole), isFalse);
    }
  });

  final packs = Platform.environment['TIBYAN_PACKS'];
  final out = Platform.environment['TIBYAN_SHEETS_OUT'];
  final skip = packs == null; // needs the installed packs

  late ContentDatabase db;
  final riwayat = <MushafEdition, RiwayaData>{};
  final specs = {
    MushafEdition.warsh: PagePackSpec.warsh,
    MushafEdition.qalun: PagePackSpec.qalun,
    MushafEdition.douri: PagePackSpec.douri,
    MushafEdition.shubah: PagePackSpec.shubah,
  };

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    db = ContentDatabase(
      NativeDatabase(
        File('assets/db/content.db'),
        setup: (raw) => raw.execute('PRAGMA query_only = ON'),
      ),
    );
    if (packs == null) return;
    final fonts =
        jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
    for (final f in fonts.cast<Map<String, dynamic>>()) {
      final loader = FontLoader(f['family'] as String);
      for (final a in (f['fonts'] as List).cast<Map<String, dynamic>>()) {
        loader.addFont(rootBundle.load(Uri.decodeFull(a['asset'] as String)));
      }
      await loader.load();
    }
    for (final MapEntry(key: e, value: spec) in specs.entries) {
      final dir = Directory(p.join(packs, 'packs', spec.id));
      final data = riwayat[e] = await RiwayaData.load(dir);
      final bytes = File(p.join(dir.path, data.fontFile)).readAsBytesSync();
      await (FontLoader(
        riwayaFontFamily(e.riwaya),
      )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });
  tearDownAll(() => db.close());

  for (final e in specs.keys) {
    test(
      '${e.name}: every verse gives its own words, and every word its own '
      'place',
      () async {
        final data = riwayat[e]!;
        final c = ProviderContainer(
          overrides: [
            contentDatabaseProvider.overrideWithValue(db),
            editionProvider.overrideWithValue(e),
            riwayaDataProvider.overrideWith((ref) async => data),
            riwayaFontProvider.overrideWithValue(riwayaFontFamily(e.riwaya)),
          ],
        );
        addTearDown(c.dispose);
        final rows = await db.select(db.ayah).get();
        final seen = <(int, int)>{};
        final without = <String>[], unpaired = <String>[];
        var words = 0, same = 0, meanings = 0, meaningsWithheld = 0;
        for (final a in rows) {
          final ref = (surah: a.surah, ayah: a.number);
          final asked = riwayaVerseWordsProvider(ref);
          final kept = c.listen(asked, (_, _) {});
          final own = await c.read(asked.future);
          kept.close();
          final hafs = verseWords(a);
          final alike = data.wordsReadAsHafs(a.surah, a.number, hafs);
          if (own == null) {
            without.add('${a.surah}:${a.number}');
            expect(alike, isEmpty);
            continue;
          }
          expect(own.words, [
            for (var v = own.from; v <= own.to; v++) ...data.words(a.surah, v),
          ]);
          expect(own.words, isNotEmpty);
          for (var v = own.from; v <= own.to; v++) {
            if (seen.add((a.surah, v))) words += data.words(a.surah, v).length;
          }
          if (!own.paired) {
            unpaired.add('${a.surah}:${a.number}');
            expect(alike, isEmpty);
          }
          for (final w in alike) {
            // What is studied is the word at that place, read the same.
            expect(
              RiwayaData.sameReading(own.words[w - 1], hafs[w - 1]),
              isTrue,
            );
          }
          same += alike.length;
          for (final g in await WordStudyRepository(
            db,
          ).gharibOfVerse(a.surah, a.number)) {
            if (g.wordFrom == null) continue;
            final all = alike.containsAll([
              for (var w = g.wordFrom!; w <= g.wordTo!; w++) w,
            ]);
            all ? meanings++ : meaningsWithheld++;
          }
        }
        expect(seen.length, data.verses.length);
        debugPrint(
          '${e.name}: $words own words of ${seen.length} verses; $same may show '
          'meaning and root; entries of meanings $meanings shown, '
          '$meaningsWithheld withheld; without a text here $without; '
          'unpaired ${unpaired.length}',
        );
      },
      skip: skip,
      timeout: const Timeout(Duration(minutes: 5)),
    );

    test(
      '${e.name}: every entry of the meanings is shown only where all its '
      'words are read as in Hafs',
      () async {
        final data = riwayat[e]!;
        final c = ProviderContainer(
          overrides: [
            contentDatabaseProvider.overrideWithValue(db),
            editionProvider.overrideWithValue(e),
            riwayaDataProvider.overrideWith((ref) async => data),
            riwayaFontProvider.overrideWithValue(riwayaFontFamily(e.riwaya)),
          ],
        );
        addTearDown(c.dispose);
        var shown = 0, withheld = 0, verseOnly = 0;
        for (final a in await db.select(db.ayah).get()) {
          final ref = (surah: a.surah, ayah: a.number);
          final entries = await WordStudyRepository(db)
              .gharibOfVerse(a.surah, a.number);
          if (entries.isEmpty) continue;
          final asked = hafsWordMatchesProvider(ref);
          final kept = c.listen(asked, (_, _) {});
          final asHafs = await c.read(asked.future);
          kept.close();
          final hafs = verseWords(a);
          final v = data.fromHafs(a.surah, a.number);
          final own = data.words(v.surah, v.ayah);
          for (final g in entries) {
            if (!meaningHolds(g, asHafs)) {
              withheld++;
              continue;
            }
            shown++;
            if (g.wordFrom == null) verseOnly++;
            expect(own.length, hafs.length);
            for (var w = g.wordFrom ?? 1; w <= (g.wordTo ?? hafs.length); w++) {
              expect(
                RiwayaData.sameReading(own[w - 1], hafs[w - 1]),
                isTrue,
                reason: '${a.surah}:${a.number}:$w',
              );
            }
          }
        }
        expect(shown, greaterThan(5000));
        debugPrint(
          '${e.name}: «معاني الكلمات» $shown entries shown ($verseOnly of them '
          'tied to no word), $withheld withheld',
        );
      },
      skip: skip,
      timeout: const Timeout(Duration(minutes: 5)),
    );

    testWidgets('${e.name}: changed words, on the sheet', (tester) async {
      final data = riwayat[e]!;
      SharedPreferences.setMockInitialValues({});
      final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
      final registry = (await tester.runAsync(
        () => ThemeRegistry.load(rootBundle),
      ))!;
      tester.view
        ..physicalSize = const Size(412, 915) * 2
        ..devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final rows = (await tester.runAsync(() => db.select(db.ayah).get()))!;
      // Words with the letters of Hafs's, read otherwise: the first, and
      // others through the mushaf; for Warsh also 1:4.
      final changed = <(int, int, int)>[];
      for (final a in rows) {
        final hafs = verseWords(a);
        final alike = data.wordsReadAsHafs(a.surah, a.number, hafs);
        final v = data.fromHafs(a.surah, a.number);
        for (var w = 1; w <= hafs.length; w++) {
          if (!alike.contains(w) &&
              data.hafsWord(v.surah, v.ayah, w, hafs) ==
                  (a.surah, a.number, w)) {
            changed.add((a.surah, a.number, w));
          }
        }
      }
      final n = changed.length;
      for (final (surah, ayah, word) in {
        for (var i = 0; i < 12; i++) changed[n * i ~/ 12],
      }) {
        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              contentDatabaseProvider.overrideWithValue(db),
              themeRegistryProvider.overrideWithValue(registry),
              sharedPreferencesProvider.overrideWithValue(prefs),
              featureFlagsProvider.overrideWithValue(const FeatureFlags({})),
              installedBookPacksProvider.overrideWithValue(const []),
              editionProvider.overrideWithValue(e),
              riwayaDataProvider.overrideWith((ref) async => data),
              riwayaFontProvider.overrideWithValue(riwayaFontFamily(e.riwaya)),
            ],
            child: MaterialApp(
              locale: const Locale('ar'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: buildTheme(
                style: registry.byId(registry.defaultStyleId),
                mode: ThemeModeId.light,
                uiFont: UiFont.plex,
              ),
              home: Scaffold(
                body: WordStudySheet(surah: surah, ayah: ayah, word: word),
              ),
            ),
          ),
        );
        for (var i = 0; i < 6; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 60)),
          );
          await tester.pump();
        }
        final reason = '${e.name} $surah:$ayah:$word';
        final v = data.fromHafs(surah, ayah);
        final own = data.words(v.surah, v.ayah);
        final chips = tester
            .widgetList<ChoiceChip>(find.byType(ChoiceChip))
            .toList();
        expect(
          [for (final c in chips) (c.label as Text).data],
          own,
          reason: reason,
        );
        expect(chips.indexWhere((c) => c.selected), word - 1, reason: reason);
        final heading = tester.widget<Text>(
          find.byWidgetPredicate((w) => w is Text && w.style?.fontSize == 38),
        );
        expect(
          (heading.data, heading.style?.fontFamily),
          (own[word - 1], riwayaFontFamily(e.riwaya)),
          reason: reason,
        );
        expect(
          find.textContaining('فلا يُعرض منها شيء هنا', skipOffstage: false),
          findsOneWidget,
          reason: reason,
        );
        for (final key in ['root', 'irab', 'sarf']) {
          expect(find.byKey(ValueKey(key)), findsNothing, reason: reason);
        }
        if (out == null) continue;
        await tester.runAsync(() async {
          final shot = await captureImage(
            tester.element(find.byType(MaterialApp)),
          );
          final data = await shot.toByteData(format: ui.ImageByteFormat.png);
          Directory(out).createSync(recursive: true);
          File(p.join(out, '${e.name}-$surah-$ayah-$word.png'))
              .writeAsBytesSync(data!.buffer.asUint8List());
        });
      }
    }, skip: skip);
  }
}
