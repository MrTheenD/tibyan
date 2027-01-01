import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/features/search/voice_ayah_matcher.dart';

void main() {
  late VoiceAyahMatcher matcher;

  setUp(() {
    matcher = VoiceAyahMatcher([
      VoiceAyahEntry(
        surah: 2,
        ayah: 183,
        surahNameAr: 'البقرة',
        surahNameEn: 'Al-Baqarah',
        ayahText: 'يَا أَيُّهَا الَّذِينَ آمَنُوا كُتِبَ عَلَيْكُمُ الصِّيَامُ',
        page: 28,
        searchableText: 'يا أيها الذين آمنوا كتب عليكم الصيام',
      ),
      VoiceAyahEntry(
        surah: 2,
        ayah: 184,
        surahNameAr: 'البقرة',
        surahNameEn: 'Al-Baqarah',
        ayahText: 'أَيَّامًا مَّعْدُودَاتٍ فَمَن كَانَ مِنكُم مَّرِيضًا',
        page: 28,
        searchableText: 'أياما معدودات فمن كان منكم مريضا',
      ),
      VoiceAyahEntry(
        surah: 5,
        ayah: 1,
        surahNameAr: 'المائدة',
        surahNameEn: 'Al-Ma\'idah',
        ayahText: 'يَا أَيُّهَا الَّذِينَ آمَنُوا أَوْفُوا بِالْعُقُودِ',
        page: 106,
        searchableText: 'يا أيها الذين آمنوا أوفوا بالعقود',
      ),
      VoiceAyahEntry(
        surah: 49,
        ayah: 11,
        surahNameAr: 'الحجرات',
        surahNameEn: 'Al-Hujurat',
        ayahText:
            'يَا أَيُّهَا الَّذِينَ آمَنُوا لَا يَسْخَرْ قَوْمٌ مِّن قَوْمٍ',
        page: 516,
        searchableText: 'يا أيها الذين آمنوا لا يسخر قوم من قوم',
      ),
    ]);
  });

  test('returns all ayahs sharing the same opening 3-4 words', () {
    final hits = matcher.matchTranscript('يا أيها الذين آمنوا');
    expect(hits.length, 3);
    expect(hits.map((c) => (c.surah, c.ayah)).toList(), [
      (2, 183),
      (5, 1),
      (49, 11),
    ]);
    expect(hits[0].page, 28);
    expect(hits[1].page, 106);
    expect(hits[2].page, 516);
  });

  test('narrows to 1 unique ayah once diverging words are recited', () {
    final hits = matcher.matchTranscript('يا أيها الذين آمنوا أوفوا بالعقود');
    expect(hits.length, 1);
    expect(hits.single.surah, 5);
    expect(hits.single.ayah, 1);
    expect(hits.single.surahNameAr, 'المائدة');
    expect(hits.single.page, 106);
  });

  test('expands Tilawa position at shared prefix to all matching ayahs', () {
    final shortHits = matcher.expandTilawaPosition(
      word: (surah: 2, ayah: 183, word: 4),
    );
    expect(shortHits.length, 3);
    expect(shortHits.first.surah, 2);
    expect(shortHits.first.ayah, 183);

    final divergedHits = matcher.expandTilawaPosition(
      word: (surah: 2, ayah: 183, word: 6),
    );
    expect(divergedHits.length, 1);
    expect(divergedHits.single.surah, 2);
    expect(divergedHits.single.ayah, 183);
  });

  test('continuation matching advances smoothly to next ayah in surah', () {
    final next = matcher.matchContinuation(
      transcript: 'أياما معدودات فمن كان',
      currentSurah: 2,
      currentAyah: 183,
    );
    expect(next, isNotNull);
    expect(next!.surah, 2);
    expect(next.ayah, 184);
  });
}
