import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/features/mushaf/data/riwaya_data.dart';
import 'package:tibyan/features/mushaf/data/riwaya_quarters.dart';

void main() {
  const ids = ['warsh', 'qalun', 'douri', 'sousi', 'shubah'];

  test('each riwaya has its 240 quarters, in order', () {
    for (final id in ids) {
      final starts = riwayaQuarterStarts(id)!;
      expect(starts, hasLength(240), reason: id);
      expect(starts.first, (1, 1));
      for (var i = 1; i < 240; i++) {
        final (a, b) = (starts[i - 1], starts[i]);
        expect(a.$1 < b.$1 || (a.$1 == b.$1 && a.$2 < b.$2), isTrue);
      }
    }
    expect(riwayaQuarterStarts('hafs'), isNull);
    // Where the printed mushafs differ from Hafs, whose second quarter
    // starts at 2:26.
    expect(riwayaQuarterStarts('warsh')![1], (2, 25));
    expect(riwayaQuarterStarts('shubah')![1], (2, 26));
  });

  // The juz starts of the packs already on users' phones (the `jozz` field
  // of the KFGQPC data files) where they are not at the printed sign.
  const wrongInPack = {
    'douri': {11: (9, 93), 26: (45, 32)},
    'qalun': {20: (27, 58), 22: (33, 31)},
  };

  bool before((int, int) a, (int, int) b) =>
      a.$1 < b.$1 || (a.$1 == b.$1 && a.$2 < b.$2);

  test("the 30 juz start at every 8th printed quarter, whatever the pack's "
      'own juz numbers', () {
    for (final id in ids) {
      final quarters = riwayaQuarterStarts(id)!;
      final printed = [for (var i = 0; i < 240; i += 8) quarters[i]];
      final inPack = [
        for (var j = 1; j <= 30; j++) wrongInPack[id]?[j] ?? printed[j - 1],
      ];
      final keys = {...quarters, ...inPack}.toList()
        ..sort((a, b) => before(a, b) ? -1 : 1);
      final data = RiwayaData(
        id: id,
        nameAr: '',
        nameEn: '',
        pageCount: 604,
        firstLine: 0,
        pitch: 1,
        openingInk: const [],
        openingBody: const [],
        fontFile: '',
        surahCounts: const [],
        surahStartPages: const [],
        verses: [
          for (final k in keys)
            RiwayaVerse(
              surah: k.$1,
              ayah: k.$2,
              page: 1,
              juz: inPack.where((s) => !before(k, s)).length,
              hafsFrom: 0,
              hafsTo: 0,
              text: '',
            ),
        ],
        polygonsByPage: const {},
        linesByPage: const {},
      );
      final starts = data.juzStarts();
      expect([for (final v in starts) (v.surah, v.ayah)], printed, reason: id);
      expect(
        [for (final v in starts) v.juz],
        [for (var j = 1; j <= 30; j++) j],
        reason: id,
      );
      for (final v in data.verses) {
        expect(data.row(v).juz, (data.row(v).hizbQuarter - 1) ~/ 8 + 1);
      }
    }
    // As printed: «الجزء ١١» and «الجزء ٢٦» in al-Duri's margins, and the
    // sign of hizb 39 and 43 in Qalun's.
    expect(riwayaQuarterStarts('douri')![80], (9, 95));
    expect(riwayaQuarterStarts('douri')![200], (46, 1));
    expect(riwayaQuarterStarts('qalun')![152], (27, 61));
    expect(riwayaQuarterStarts('qalun')![168], (33, 35));
  });

  // `RIWAYA_PACKS=<dir>` with <riwaya>/riwaya.json.xz of the page packs:
  // every quarter starts at a sign of the text, a surah, or a verse whose
  // sign the text leaves out though the print has it (Qalun).
  final packs = Platform.environment['RIWAYA_PACKS'];
  test('the quarters are at the printed signs', () async {
    for (final id in ids) {
      final data = await RiwayaData.load(Directory('$packs/$id'));
      final bare = [
        for (final (surah, ayah) in riwayaQuarterStarts(id)!)
          if (ayah != 1 && !data.verse(surah, ayah)!.text.contains('۞'))
            (surah, ayah),
      ];
      expect(
        bare,
        id == 'qalun' ? [(39, 50), (55, 59), (65, 12), (81, 15)] : isEmpty,
        reason: id,
      );
      expect(data.hizbStarts(), hasLength(60), reason: id);
      final quarters = riwayaQuarterStarts(id)!;
      expect(
        [for (final v in data.juzStarts()) (v.surah, v.ayah)],
        [for (var i = 0; i < 240; i += 8) quarters[i]],
        reason: id,
      );
      expect({
        for (final v in data.verses) data.quarterOf(v.surah, v.ayah),
      }, hasLength(240));
    }
  }, skip: packs == null);
}
