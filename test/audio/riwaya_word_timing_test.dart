import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/core/db/content_database.dart';
import 'package:tibyan/core/settings/app_settings.dart';
import 'package:tibyan/features/audio/recitation.dart';
import 'package:tibyan/features/audio/timing_updates.dart';
import 'package:tibyan/features/audio/word_timing_packs.dart';
import 'package:tibyan/features/mushaf/data/mushaf_repository.dart';
import 'package:tibyan/features/mushaf/data/riwaya_data.dart';
import 'package:tibyan/features/mushaf/mushaf_providers.dart';
import 'package:tibyan/features/mushaf/presentation/mushaf_page_recitation.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/page_interaction.dart';

/// Al-Duri 'an Abi 'Amr (reciter 121): what the app has and what it needs
/// to highlight one word at a time.
///
/// The pack sample is al-Fatiha from the douri pack the app downloads
/// (built by tools/build_riwaya_packs.py and
/// tools/build_riwaya_word_boxes.py).
String _douri() =>
    File('test/fixtures/riwaya_douri_sample.json').readAsStringSync();

String _douriWords() =>
    File('test/fixtures/riwaya_douri_words_sample.json').readAsStringSync();

/// A timing pack for reciter 121 with words for every verse of al-Fatiha,
/// numbered as the riwaya's words are. Word k of verse a plays at
/// [t0] + k * 1000, 800 ms long.
List<int> _pack(RiwayaData data) {
  final surahs = <String, dynamic>{};
  final verses = <dynamic>[];
  for (var a = 1; a <= 7; a++) {
    final n = data.words(1, a).length;
    final t0 = 10000 + a * 10000;
    verses.add([
      a,
      t0,
      t0 + n * 1000,
      [
        for (var k = 1; k <= n; k++)
          [k, t0 + (k - 1) * 1000, t0 + (k - 1) * 1000 + 800],
      ],
    ]);
  }
  surahs['1'] = verses;
  return gzip.encode(
    utf8.encode(
      jsonEncode({
        'format': 1,
        'slug': 'douri-husary-121',
        'reciter_id': 121,
        'folder_url':
            'https://server13.mp3quran.net/husr/Rewayat-Aldori-A-n-Abi-Amr/',
        'version': 1,
        'surahs': surahs,
      }),
    ),
  );
}

class _Pack implements TimingOverrides {
  _Pack(this.pack);
  final TimingPack pack;

  @override
  Future<TimingPack?> packFor(int reciter, int surah) async =>
      reciter == 121 && pack.has(surah) ? pack : null;
}

class _Recitation extends RecitationController {
  _Recitation(this.initial);
  final RecitationState initial;

  @override
  RecitationState build() => initial;

  void move({required int? ayah, required int? word}) {
    state = RecitationState(
      active: true,
      playing: true,
      surah: 1,
      ayah: ayah,
      word: word,
      timed: true,
      reciterId: 121,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final data = RiwayaData.parse(_douri(), _douriWords());
  final pack = TimingPack.decode(_pack(data));

  test('the sample has a box for every word of al-Fatiha, in order', () {
    for (var a = 1; a <= 7; a++) {
      final words = data.words(1, a);
      expect(words.length, greaterThan(0));
      for (var k = 1; k <= words.length; k++) {
        expect(
          data.wordBoxes(1).containsKey((1, a, k)),
          isTrue,
          reason: 'verse $a word $k',
        );
      }
    }
  });

  test('a timing pack gives reciter 121 his word timings', () async {
    final db = ContentDatabase(
      NativeDatabase(
        File('assets/db/content.db'),
        setup: (raw) => raw.execute('PRAGMA query_only = ON'),
      ),
    );
    addTearDown(db.close);
    final repo = MushafRepository(db, _Pack(pack));
    final rows = await repo.wordTimings(121, 1);
    expect(rows, isNotEmpty);
    expect(rows.map((r) => r.reciter).toSet(), {121});
    // Every word numbered as the mushaf's words, and with a box of its own.
    for (final r in rows) {
      expect(r.word, inInclusiveRange(1, data.words(1, r.ayah).length));
      expect(
        data.wordBoxes(1).containsKey((1, r.ayah, r.word)),
        isTrue,
        reason: 'verse ${r.ayah} word ${r.word}',
      );
    }
    // Without a pack, the shipped douri has no word timings at all.
    final plain = MushafRepository(db, const NoTimingOverrides());
    expect(await plain.timings(121, 1), isNotEmpty);
    expect(await plain.wordTimings(121, 1), isEmpty);
  });

  for (final (reciter, slug) in [
    (101, 'warsh-husary-101'),
    (102, 'warsh-yasin-102'),
    (103, 'warsh-koushi-103'),
    (104, 'warsh-qazabri-104'),
    (106, 'warsh-abdulbasit-106'),
    (111, 'qalun-husary-111'),
    (112, 'qalun-hudhaifi-112'),
    (113, 'qalun-dokali-113'),
    (121, 'douri-husary-121'),
    (122, 'douri-noreen-122'),
    (131, 'shubah-hudhaifi-131'),
  ]) {
    test('$slug download preserves the published timings', () {
      final spec = wordTimingSpecs[reciter]!;
      final bytes = File('data/word_timing_packs/${spec.file}')
          .readAsBytesSync();
      expect(bytes, hasLength(spec.bytes));
      expect(sha256.convert(bytes).toString(), spec.sha256);
      final decoded = jsonDecode(utf8.decode(gzip.decode(bytes))) as Map;
      expect(decoded['reciter_id'], reciter);
      final surahs = decoded['surahs'] as Map;
      expect(surahs, hasLength(114));
      var timedVerses = 0;
      for (var surah = 1; surah <= 114; surah++) {
        final number = surah.toString().padLeft(3, '0');
        final source = jsonDecode(
          File('data/timing/$slug/$number.json').readAsStringSync(),
        ) as Map;
        final verses = surahs['$surah'] as List;
        expect(verses, source['verses'], reason: 'surah $surah');
        timedVerses += verses.where((v) => (v[3] as List).isNotEmpty).length;
      }
      expect(timedVerses, greaterThan(5000));
    });
  }

  test('wordAt gives the word being recited at each time', () {
    final rows = pack.wordRows(1);
    for (final r in rows) {
      expect(wordAt(rows, r.startMs), (r.ayah, r.word));
      expect(wordAt(rows, r.startMs + 400), (r.ayah, r.word));
      expect(wordAt(rows, r.endMs), (r.ayah, r.word));
    }
    // In the pause after a verse's last word, nothing is being recited.
    final lastOfFirst = rows.lastWhere((r) => r.ayah == 1);
    expect(wordAt(rows, lastOfFirst.endMs + 401), isNull);
  });

  testWidgets(
    'one word at a time: the recited word of reciter 121 is its box on the '
    'douri page',
    (tester) async {
      final rows = pack.wordRows(1);
      final recitation = _Recitation(
        RecitationState(
          active: true,
          playing: true,
          surah: 1,
          ayah: 1,
          word: 1,
          timed: true,
          reciterId: 121,
        ),
      );
      PageInteraction? shown;
      final container = ProviderContainer(
        overrides: [
          editionProvider.overrideWithValue(MushafEdition.douri),
          riwayaDataProvider.overrideWith((ref) async => data),
          recitationProvider.overrideWith(() => recitation),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: RecitedPage(
            page: 1,
            followVerse: false,
            interaction: PageInteraction(
              selection: const {},
              marks: const {},
              onTap: () {},
              onVerseLongPress: (_) {},
              onMarkerTap: (_) {},
              onHandleDrag: (_, _) {},
            ),
            builder: (i) {
              shown = i;
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(shown, isNotNull);

      // Every word of the surah, at its start time: its own box, nothing else.
      for (final r in rows) {
        final (ayah, word) = wordAt(rows, r.startMs)!;
        recitation.move(ayah: ayah, word: word);
        await tester.pump();
        expect(shown!.activeWord, data.wordBoxes(1)[(1, ayah, word)]);
      }
      // Between verses: no word, the verse as a whole stays followed.
      recitation.move(ayah: 2, word: null);
      await tester.pump();
      expect(shown!.activeWord, isNull);
      final verse = [
        for (final e in data.wordBoxes(1).entries)
          if (e.key.$1 == 1 && e.key.$2 == 2) e.value,
      ].reduce((a, b) => a.expandToInclude(b));
      expect(shown!.follow, verse);
    },
  );
}
