import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tibyan/core/db/content_database.dart';
import 'package:tibyan/core/settings/app_settings.dart';
import 'package:tibyan/core/settings/settings_controller.dart';
import 'package:tibyan/core/theme/theme_registry.dart';
import 'package:tibyan/features/audio/recitation.dart';
import 'package:tibyan/features/mushaf/data/page_pack.dart';
import 'package:tibyan/features/mushaf/data/riwaya_data.dart';
import 'package:tibyan/features/mushaf/mushaf_providers.dart';
import 'package:tibyan/features/mushaf/presentation/study_preview.dart';

/// Pages 1-3 and 230-231 of the Warsh pack's `riwaya.json`, as built by
/// tools/build_riwaya_packs.py (verses, verse map, outlines, line cuts).
String _sample() =>
    File('test/fixtures/riwaya_warsh_sample.json').readAsStringSync();

/// The same verses' word boxes from the Warsh pack's `words.json`, as
/// built by tools/build_riwaya_word_boxes.py (geometry only).
String _words() =>
    File('test/fixtures/riwaya_warsh_words_sample.json').readAsStringSync();

ReciterRow _reciter(int id, String riwaya) => ReciterRow(
  id: id,
  nameAr: 'قارئ $id',
  nameEn: 'Reciter $id',
  style: 'murattal',
  folderUrl: 'https://server.mp3quran.net/r$id/',
  sourceId: 10,
  riwaya: riwaya,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('verse map between Warsh and Hafs', () {
    final data = RiwayaData.parse(_sample());

    test('verses keep the riwaya\'s own numbers and pages', () {
      expect(data.id, 'warsh');
      expect(data.surahCounts[0], 7);
      expect(data.surahCounts[1], 285); // Hafs counts 286
      expect(data.surahCounts[10], 121); // Hud: Hafs counts 123
      expect(data.surahStartPages.take(2), [1, 2]);
      expect(data.versesOnPage(1).map((v) => v.ayah), [1, 2, 3, 4, 5, 6, 7]);
      expect(data.ayahsOnPage(1).first.number, 1);
      expect(data.pageOf(11, 82), 231);
    });

    test('al-Fatiha: the basmala is Hafs 1:1 and not a Warsh verse', () {
      expect(data.toHafs(1, 1), [(surah: 1, ayah: 2)]);
      // Hafs 1:7 is split in two in Warsh (1:6 and 1:7).
      expect(data.toHafs(1, 6), [(surah: 1, ayah: 7)]);
      expect(data.toHafs(1, 7), [(surah: 1, ayah: 7)]);
      expect(data.fromHafs(1, 7), (surah: 1, ayah: 6));
      // A Hafs verse the riwaya does not count opens the next one.
      expect(data.fromHafs(1, 1), (surah: 1, ayah: 1));
      expect(data.firstHafs(1, 1), (surah: 1, ayah: 2));
    });

    test('al-Baqarah: alif lam mim is part of the first Warsh verse', () {
      expect(data.toHafs(2, 1), [(surah: 2, ayah: 1), (surah: 2, ayah: 2)]);
      expect(data.fromHafs(2, 2), (surah: 2, ayah: 1));
      expect(data.fromHafs(2, 3), (surah: 2, ayah: 2));
    });

    test('Hud 82: a Warsh verse that covers the end of one Hafs verse and '
        'the next (KFGQPC texts and Quranpedia agree)', () {
      expect(data.toHafs(11, 81), [(surah: 11, ayah: 82)]);
      expect(data.toHafs(11, 82), [
        (surah: 11, ayah: 82),
        (surah: 11, ayah: 83),
      ]);
      expect(data.fromHafs(11, 83), (surah: 11, ayah: 82));
      expect(data.fromHafs(11, 84), (surah: 11, ayah: 83));
    });

    test('outlines, line cuts and the measured grid', () {
      expect(data.polygons(1).length, 7);
      expect(data.lines(3).cuts.length, 14);
      expect(data.pitch, closeTo(35.2, 0.5));
      expect(data.fontFile, endsWith('.ttf'));
    });
  });

  group('word boxes of a riwaya pack', () {
    final old = RiwayaData.parse(_sample());
    final data = RiwayaData.parse(_sample(), _words());

    test('a pack without words.json (v1) has none', () {
      expect(old.hasWordBoxes, isFalse);
      expect(old.wordBoxes(1), isEmpty);
    });

    test('one box per word of each verse, in page units', () {
      expect(data.hasWordBoxes, isTrue);
      final page1 = data.wordBoxes(1);
      for (var a = 1; a <= 7; a++) {
        final n = data.words(1, a).length;
        expect(n, greaterThan(0));
        for (var w = 1; w <= n; w++) {
          final box = page1[(1, a, w)];
          expect(box, isNotNull, reason: '1:$a word $w');
          expect(box!.left, greaterThanOrEqualTo(-6));
          expect(box.right, lessThanOrEqualTo(345));
          expect(box.width, greaterThan(0));
        }
        expect(page1[(1, a, n + 1)], isNull);
      }
      // Words run right to left on a line.
      expect(page1[(1, 1, 1)]!.left, greaterThan(page1[(1, 1, 2)]!.left));
    });

    test('a verse whose box count differs from its words is left out', () {
      final d = jsonDecode(_words()) as Map<String, dynamic>;
      final verses = d['verses'] as List<dynamic>;
      final first = verses.first as List<dynamic>;
      first[3] = (first[3] as int) + 1;
      final boxes = RiwayaData.parseWordBoxes(jsonEncode(d), old);
      expect(boxes[1]!.keys.where((k) => k.$1 == 1 && k.$2 == 1), isEmpty);
      expect(boxes[1]!.keys.where((k) => k.$1 == 1 && k.$2 == 2), isNotEmpty);
      // A format this version does not know: no boxes.
      d['format'] = 2;
      expect(RiwayaData.parseWordBoxes(jsonEncode(d), old), isEmpty);
    });

    test('words: split at spaces, without the number and ۞', () {
      // Made-up letters, not verse text.
      expect(RiwayaData.riwayaWords('سس  اس ﰀ'), ['سس', 'اس']);
      expect(RiwayaData.riwayaWords('سس اسﰀ'), ['سس', 'اس']);
      expect(RiwayaData.riwayaWords('سس اس ٢٨٦'), ['سس', 'اس']);
      expect(RiwayaData.riwayaWords('۞ سس اس ﰀ'), ['سس', 'اس']);
    });

    test('a riwaya word is studied as a Hafs word only when certain', () {
      // Hafs 1:2 in the KFGQPC Hafs text, verbatim.
      const hafs = ['ٱلۡحَمۡدُ', 'لِلَّهِ', 'رَبِّ', 'ٱلۡعَٰلَمِينَ'];
      // Warsh 1:1 is Hafs 1:2: same words, letters equal (ٱ is an alif).
      expect(data.hafsWord(1, 1, 1, hafs), (1, 2, 1));
      expect(data.hafsWord(1, 1, 4, hafs), (1, 2, 4));
      // Another word count, or another Hafs verse's words: no match.
      expect(data.hafsWord(1, 1, 1, hafs.sublist(1)), isNull);
      expect(data.hafsWord(1, 1, 2, [...hafs.reversed]), isNull);
      // Warsh 1:6 and 1:7 share Hafs 1:7: never matched word by word.
      expect(data.hafsWord(1, 6, 1, hafs), isNull);
      // Warsh 2:1 covers Hafs 2:1 and 2:2.
      expect(data.hafsWord(2, 1, 1, hafs), isNull);
    });

    test('read the same: signs of the Maghribi script set aside, vowels '
        'kept', () {
      for (final (hafs, warsh) in [
        ('ٱلۡحَمۡدُ', 'اِ۬لْحَمْدُ'),
        ('لِلَّهِ', 'لِلهِ'),
        ('ٱلدِّينِ', 'اِ۬لدِّينِۖ'),
        ('مَرَضٗاۖ', 'مَرَضاٗۖ'),
        ('فِي', 'فِے'),
        ('مَن', 'مَنْ'),
        ('يَقُولُ', 'يَّقُولُ'),
        ('ٱلَّذِينَ', 'اَ۬لذِينَ'),
        // A hamza put after its seat, or without one, and below or above.
        ('شِئۡتُمَا', 'شِئْتُمَاۖ'),
        ('شَيۡـٔٗا', 'شَئْاٗ'),
        ('خَٰسِـِٔينَ', 'خَٰسِـِٕينَۖ'),
        // The alif drawn as a yeh, and the tanwin put on the alif.
        ('فَسَوَّىٰهُنَّ', 'فَسَوَّيٰهُنَّ'),
        ('أَبَدَۢا', 'أَبَداَۢ'),
        // A doubled lam without its signs.
        ('ٱلَّيۡلِ', 'اِ۬ليْلِ'),
      ]) {
        expect(RiwayaData.sameReading(warsh, hafs), isTrue, reason: hafs);
      }
      for (final (hafs, other) in [
        ('مَٰلِكِ', 'مَلِكِ'),
        ('ٱلۡبِرَّ', 'اَ۬لْبِرُّ'),
        ('يُوصَىٰ', 'يُوصِے'),
        ('عَلَىٰٓ', 'عَلَيَّ'),
        ('وَهُوَ', 'وَهْوَ'),
        ('إِنِّيٓ', 'إِنِّيَ'),
        ('وَأَرۡجُلَكُمۡ', 'وَأَرۡجُلِكُمۡ'),
        ('يَكۡذِبُونَ', 'يُكَذِّبُونَ'),
        // One hamza eased or two read: the madd over the alif tells them.
        ('ءَا۬عۡجَمِيّٞ', 'ءَآعْجَمِيّٞ'),
        ('ءَامَنتُم', 'ءَاٰ۬مَنتُم'),
      ]) {
        expect(RiwayaData.sameReading(other, hafs), isFalse, reason: hafs);
      }
    });

    test('the words of a Hafs verse a riwaya reads the same', () {
      expect(
        data.wordsReadAsHafs(1, 2, [
          'ٱلۡحَمۡدُ',
          'لِلَّهِ',
          'رَبِّ',
          'ٱلۡعَٰلَمِينَ',
        ]),
        {1, 2, 3, 4},
      );
      // Warsh reads مَلِكِ: same letters, another word.
      expect(data.wordsReadAsHafs(1, 4, ['مَٰلِكِ', 'يَوۡمِ', 'ٱلدِّينِ']), {
        2,
        3,
      });
      // The basmala is no Warsh verse, and 2:1 is joined to 2:2 there.
      expect(data.wordsReadAsHafs(1, 1, ['بِسۡمِ']), isEmpty);
      expect(data.wordsReadAsHafs(2, 1, ['الٓمٓ']), isEmpty);
    });

    test('the i\'rab of a verse stands only when no word of it is another '
        'word', () {
      const hamd = ['ٱلۡحَمۡدُ', 'لِلَّهِ', 'رَبِّ', 'ٱلۡعَٰلَمِينَ'];
      expect(data.irabHolds(1, 2, hamd), isTrue);
      expect(data.irabHolds(1, 4, ['مَٰلِكِ', 'يَوۡمِ', 'ٱلدِّينِ']), isFalse);
      // Another count, and verses not one to one.
      expect(data.irabHolds(1, 2, hamd.sublist(1)), isFalse);
      expect(data.irabHolds(2, 1, ['الٓمٓ']), isFalse);
      // Words of the KFGQPC texts, verbatim, and the place of the one
      // looked at.
      for (final (hafs, own, w) in [
        // A hamza dropped, and its vowel given to the word before.
        (['وَإِذۡ', 'أَخَذۡنَا'], ['وَإِذَ', 'اَخَذْنَا'], 0),
        (['وَإِذۡ', 'أَخَذۡنَا'], ['وَإِذَ', 'اَخَذْنَا'], 1),
        (['خَلَوۡاْ', 'إِلَىٰ'], ['خَلَوِاْ', 'اِلَىٰ'], 0),
        (['خَلَوۡاْ', 'إِلَىٰ'], ['خَلَوِاْ', 'اِلَىٰ'], 1),
        (['وَمَتَٰعٌ', 'إِلَىٰ'], ['وَمَتَٰعٌ', 'اِلَىٰ'], 1),
        (['فَإِنۡ', 'أُحۡصِرۡتُمۡ'], ['فَإِنُ', 'ا۟حْصِرْتُمْ'], 1),
        (['أَلَمۡ', 'تَعۡلَمۡ'], ['اَلَمْ', 'تَعْلَمَ'], 0),
        (['وَإِذۡ', 'ءَاتَيۡنَا'], ['وَإِذَ', 'اٰتَيْنَا'], 0),
        (['وَإِذۡ', 'ءَاتَيۡنَا'], ['وَإِذَ', 'اٰتَيْنَا'], 1),
        // After the lam of the article.
        (['ٱلۡأَرۡضِ'], ['اِ۬لَارْضِ'], 0),
        (['وَبِٱلۡأٓخِرَةِ'], ['وَبِالَاخِرَةِ'], 0),
        // Eased after another hamza.
        (['ٱلسُّفَهَآءُۗ', 'أَلَآ'], ['اَ۬لسُّفَهَآءُۖ', 'اَ۬لَآ'], 1),
        (['شُهَدَآءَ', 'إِذۡ'], ['شُهَدَآءَ', 'ا۪ذْ'], 1),
        // A long vowel, or a waw or a ya, in its place.
        (['يُؤۡمِنُونَ'], ['يُومِنُونَ'], 0),
        (['فَأۡتُواْ'], ['فَاتُواْ'], 0),
        (['بِئۡسَمَا'], ['بِيسَمَا'], 0),
        (['يُؤَاخِذُكُمُ'], ['يُوَ۬اخِذُكُمُ'], 0),
        (['لِئَلَّا'], ['لِيَ۬لَّا'], 0),
        // The plural mim, the speaker's ya, a tilted fatha, and هۡوَ.
        (['عَلَيۡهِمۡ'], ['عَلَيْهِمُۥٓ'], 0),
        (['إِنِّيٓ', 'أَعۡلَمُ'], ['إِنِّيَ', 'أَعْلَمُ'], 0),
        (['ٱلنَّاسِ'], ['اَ۬لنّ۪اسِ'], 0),
        (['وَهُوَ'], ['وَهْوَ'], 0),
        // The mim before a hamzat wasl, ذ joined into the ta, and the alif of
        // أَنَا۠.
        (['بِهِمُ', 'ٱلۡأَسۡبَابُ'], ['بِهِمِ', 'اِ۬لۡأَسۡبَابُ'], 0),
        (['ٱتَّخَذۡتُمُ'], ['اَ۪تَّخَذتُّمُ'], 0),
        (['أَنَا۠'], ['أَنَا'], 0),
      ]) {
        expect(
          RiwayaData.sameButPronounced(own, hafs, w),
          isTrue,
          reason: '$hafs $w',
        );
        expect(RiwayaData.sameReading(own[w], hafs[w]), isFalse);
      }
      for (final (hafs, own, w) in [
        // Another vowel, another word.
        (['ٱلۡبِرَّ', 'أَن'], ['اَ۬لۡبِرُّ', 'أَن'], 0),
        (['وَأَنَّهُۥ'], ['وَإِنَّهُۥ'], 0),
        (['صَدَّقَ'], ['صَدَقَ'], 0),
        (['أَفَمَنۡ', 'أَسَّسَ'], ['أَفَمَنُ', 'ا۟سِّسَ'], 1),
        // أَوۡ أَمِنَ, and not a dropped hamza: the waw has its own vowel.
        (['أَوَأَمِنَ', 'أَهۡلُ'], ['أَوَاَمِنَ', 'أَهْلُ'], 0),
        // لِيَهَبَ, and not an eased hamza.
        (['لِأَهَبَ'], ['لِاَ۬هَبَ'], 0),
        (['لِأَهَبَ'], ['لِاَهَبَ'], 0),
        (['حَمِئَةٖ'], ['حَٰمِيَةٖ'], 0),
        // A hamzat wasl.
        (['فَأَسۡرِ'], ['فَاسْرِ'], 0),
        (['أَتَّخَذۡنَٰهُمۡ'], ['اِ۪تَّخَذۡنَٰهُمۡ'], 0),
        // Dropped, but the word before it ends in a vowel in Hafs.
        (['قَٰلَ', 'أَوَلَوۡ'], ['قُلَ', 'اَوَلَوْ'], 1),
        (['بَٰلِغُ', 'أَمۡرِهِۦۚ'], ['بَٰلِغٌ', 'اَمْرَهُۥۖ'], 1),
        // Doubled, but not for the letter before.
        (['تَعۡدُواْ'], ['تَع۬دُّواْ'], 0),
        // A verb in another mood, not the speaker's ya.
        (['فَيُوحِيَ', 'بِإِذۡنِهِۦ'], ['فَيُوحِے', 'بِإِذْنِهِۦ'], 0),
        // Nothing after it gives the word before its vowel.
        (['مِنۡ', 'سس'], ['مِنَ', 'سس'], 0),
        (['مِنۡ', 'أَهۡلِ'], ['مِنَ', 'أَهْلِ'], 0),
        (['مِنۡ', 'أَهۡلِ'], ['مِنِ', 'اَهْلِ'], 0),
        (['بِهِمُ', 'سس'], ['بِهِمِ', 'سس'], 0),
        (['سسَ', 'ءَامَنَ'], ['سسَ', 'اٰمَنَ'], 1),
      ]) {
        expect(
          RiwayaData.sameButPronounced(own, hafs, w),
          isFalse,
          reason: '$hafs $w',
        );
      }
    });

    test('letters compared: marks dropped, hamza seats kept', () {
      expect(
        RiwayaData.wordLetters('يُومِنُونَ'),
        isNot(RiwayaData.wordLetters('يُؤۡمِنُونَ')),
      );
      expect(RiwayaData.wordLetters('اِ۬لْحَمْدُ'), 'الحمد');
      expect(RiwayaData.wordLetters('ٱلۡحَمۡدُ'), 'الحمد');
      // One letter in two characters, and two letters.
      expect(RiwayaData.wordLetters('شِي\u0654ْتُمْ'), 'شئتم');
      expect(RiwayaData.wordLetters('شَيْ\u0654اٗ'), 'شيا');
    });
  });

  group('riwaya editions', () {
    test('five riwayat, each its own pack on the mirror', () {
      final riwayat = [
        for (final e in MushafEdition.values)
          if (e.isRiwaya && !e.fromServer) e,
      ];
      expect(riwayat.map((e) => e.riwaya.name), [
        'warsh',
        'qalun',
        'douri',
        'sousi',
        'shubah',
      ]);
      for (final e in riwayat) {
        final spec = PagePackSpec.of(e);
        expect(
          spec.id,
          'pages-${e.riwaya.name}-v${e == MushafEdition.sousi ? 3 : 4}',
        );
        expect(spec.url, startsWith('https://altibyan.app/mirror/'));
        expect(spec.sha256, hasLength(64));
        expect(spec.format, PackFormat.svgXz);
        expect(e.pageCount, 604);
        expect(e.isSvg, isTrue);
      }
      expect(MushafEdition.madina1405.isRiwaya, isFalse);
    });

    test(
      'switching to Warsh reads its pages, numbers and recitations',
      () async {
        SharedPreferences.setMockInitialValues({
          'settings.edition': 'madina1441',
        });
        final root = Directory.systemTemp.createTempSync('packs');
        void install(PagePackSpec spec, [void Function(Directory)? fill]) {
          final dir = Directory(p.join(root.path, 'packs', spec.id))
            ..createSync(recursive: true);
          fill?.call(dir);
          File(p.join(dir.path, '.installed')).writeAsStringSync('x');
        }

        install(PagePackSpec.madina1441);
        final db = ContentDatabase(
          NativeDatabase(
            File('assets/db/content.db'),
            setup: (raw) => raw.execute('PRAGMA query_only = ON'),
          ),
        );
        addTearDown(db.close);
        final container = ProviderContainer(
          overrides: [
            contentDatabaseProvider.overrideWithValue(db),
            themeRegistryProvider.overrideWithValue(
              await ThemeRegistry.load(rootBundle),
            ),
            sharedPreferencesProvider.overrideWithValue(
              await SharedPreferences.getInstance(),
            ),
            packRootProvider.overrideWithValue(root),
            allRecitersProvider.overrideWith(
              (ref) async => [
                _reciter(1, 'hafs'),
                _reciter(2, 'hafs'),
                _reciter(101, 'warsh'),
                _reciter(102, 'warsh'),
                _reciter(111, 'qalun'),
              ],
            ),
          ],
        );
        addTearDown(container.dispose);

        expect(await container.read(riwayaDataProvider.future), isNull);
        expect(
          (await container.read(recitersProvider.future)).map((r) => r.id),
          [1, 2],
        );

        await container
            .read(settingsProvider.notifier)
            .setEdition(MushafEdition.warsh);
        // Not on the device yet: the new Madina edition is read meanwhile.
        expect(container.read(editionProvider), MushafEdition.madina1441);

        install(PagePackSpec.warsh, (dir) {
          final json = utf8.encode(_sample());
          File(p.join(dir.path, 'riwaya.json.xz'))
              .writeAsBytesSync(XZEncoder().encode(json));
        });
        container.read(packInstallsProvider.notifier).changed();
        expect(container.read(editionProvider), MushafEdition.warsh);

        final data = await container.read(riwayaDataProvider.future);
        expect(data?.id, 'warsh');
        final page1 = await container.read(pageAyahsProvider(1).future);
        expect(page1.length, 7);
        expect(page1.first.displayText, startsWith('اِ۬لْحَمْدُ'));
        // A Hafs verse (bookmark, search result) opens the Warsh page.
        expect(await container.read(versePageProvider((11, 83)).future), 231);
        expect(editionKeyOf(data, 11, 83), (surah: 11, ayah: 82));
        expect(hafsKeyOf(data, (surah: 2, ayah: 1)), (surah: 2, ayah: 1));
        expect(await container.read(surahAyahCountProvider(2).future), 285);

        // Only Warsh's recitations; the Hafs choice is kept apart.
        expect(
          (await container.read(recitersProvider.future)).map((r) => r.id),
          [101, 102],
        );
        expect((await container.read(currentReciterProvider.future))?.id, 101);
        await container
            .read(settingsProvider.notifier)
            .setReciter(102, riwaya: Riwaya.warsh);
        expect((await container.read(currentReciterProvider.future))?.id, 102);
        expect(container.read(settingsProvider).reciterId, 1);

        // The frame shows the riwaya's own juz and hizb.
        final frame = await container.read(frameInfoProvider(3).future);
        expect(frame?.juz, 1);
        expect(frame?.hizb, 1);
        expect(frame?.quarter, 1);

        // A v1 pack has no word boxes: no words, no divine names.
        expect(await container.read(pageWordBoxesProvider(1).future), isEmpty);
        expect(await container.read(divineNameBoxesProvider(1).future), []);

        // A pack with words.json.xz (v2): words and divine names, in the
        // riwaya's count.
        final dir = container.read(pageInstallerProvider).dir;
        File(p.join(dir.path, 'words.json.xz'))
            .writeAsBytesSync(XZEncoder().encode(utf8.encode(_words())));
        container.invalidate(riwayaDataProvider);
        final withWords = await container.read(riwayaDataProvider.future);
        expect(withWords?.hasWordBoxes, isTrue);
        final boxes = await container.read(pageWordBoxesProvider(1).future);
        expect(boxes[(1, 1, 1)], hasLength(1));
        expect(boxes[(1, 7, 1)], isNotNull);
        // Warsh 1:1: «لِلهِ» and «رَبِّ».
        final names = await container.read(divineNameBoxesProvider(1).future);
        expect(names, [boxes[(1, 1, 2)]!.single, boxes[(1, 1, 3)]!.single]);
      },
    );
  });

  test('qiraat lab: Warsh is found on the device once its pack is installed, '
      'and only for an exact verse match', () async {
    final packs = Directory.systemTemp.createTempSync('packs');
    addTearDown(() => packs.deleteSync(recursive: true));
    // Not installed yet: nothing to compare.
    expect(await exactRiwayaVerse(packs, MushafEdition.warsh, 1, 2), isNull);

    final dir = Directory(p.join(packs.path, PagePackSpec.warsh.id))
      ..createSync(recursive: true);
    File(p.join(dir.path, 'riwaya.json.xz'))
        .writeAsBytesSync(XZEncoder().encode(utf8.encode(_sample())));
    File(p.join(dir.path, '.installed')).writeAsStringSync('x');

    // Hafs 1:2 is Warsh 1:1, one to one.
    final match = await exactRiwayaVerse(packs, MushafEdition.warsh, 1, 2);
    expect(match?.$1.key, (surah: 1, ayah: 1));
    expect(match?.$3.path, dir.path);
    // Hafs 1:7 is split in Warsh, 2:1 is merged with 2:2, and the
    // basmala (1:1) is not a Warsh verse: no reliable match.
    expect(await exactRiwayaVerse(packs, MushafEdition.warsh, 1, 7), isNull);
    expect(await exactRiwayaVerse(packs, MushafEdition.warsh, 2, 1), isNull);
    expect(await exactRiwayaVerse(packs, MushafEdition.warsh, 1, 1), isNull);
  });
}
