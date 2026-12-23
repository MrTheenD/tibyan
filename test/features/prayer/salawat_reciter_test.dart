import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/features/prayer/data/adhan_catalog.dart';
import 'package:tibyan/features/prayer/domain/prayer_settings.dart';
import 'package:tibyan/features/prayer/services/prayer_native.dart';

void main() {
  test('the salawat reciter defaults to Minshawi and is kept', () {
    expect(const PrayerSettings().salawatReciter, salawatSlug);
    final s = const PrayerSettings().copyWith(salawatReciter: 'dhikr_omran');
    expect(PrayerSettings.decode(s.encode()).salawatReciter, 'dhikr_omran');
  });

  test('a broken or missing reciter falls back to the default', () {
    final s = PrayerSettings.decode('{"salawatReciter": 7}');
    expect(s.salawatReciter, salawatSlug);
  });

  test('the dua is never offered as the salawat reciter', () {
    expect(salawatReciterSlugs, isNot(contains(duaSlug)));
    expect(salawatReciterSlugs.first, salawatSlug);
    expect(salawatReciterSlugs.length, 1 + dhikrReciters.length);
  });

  test('a library reciter plays its ≤30 s clip, Minshawi his own', () {
    expect(salawatFileName('dhikr_fashni'), 'short.m4a');
    expect(salawatAppleFileName('dhikr_fashni'), 'short.caf');
    expect(salawatFileName(salawatSlug), 'salawat_minshawi.m4a');
    expect(salawatAppleFileName(salawatSlug), 'salawat_minshawi.caf');
  });

  test(
    'library reciters live on the adhkar mirror, under their own folder',
    () {
      expect(baseUrlOf('dhikr_dosari'), adhkarBaseUrl);
      expect(serverFolderOf('dhikr_dosari'), 'dosari');
      expect(baseUrlOf(muezzins.first.slug), adhanBaseUrl);
    },
  );

  test('a library reciter clip is a salawat, never the adhan', () {
    expect(
      adhanPartKindOf('/x/adhan-downloads/dhikr_fashni/short.m4a'),
      AdhanPartKind.salawat,
    );
    expect(adhanPartKindOf('/x/adhan/fashni/short.m4a'), AdhanPartKind.adhan);
  });
}
