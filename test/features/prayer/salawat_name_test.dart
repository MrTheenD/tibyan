import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/features/adhkar/domain/adhkar_settings.dart';
import 'package:tibyan/features/adhkar/services/adhkar_reminders.dart';
import 'package:tibyan/features/prayer/data/adhan_catalog.dart';
import 'package:tibyan/features/prayer/domain/prayer_settings.dart';
import 'package:tibyan/l10n/app_localizations.dart';

void main() {
  group('an unknown stored reciter id', () {
    test('is normalized to the default when settings are read', () {
      final s = PrayerSettings.decode('{"salawatReciter": "azkar_fashny"}');
      expect(s.salawatReciter, salawatSlug);
    });

    test('is never named as another sheikh', () {
      // Before the fix an unknown id fell back to the first library reciter
      // (Fashni) for the name while its file was Minshawi's.
      expect(
        salawatReciterOf('azkar_fashny').slug,
        salawatReciterOf(salawatSlug).slug,
      );
      expect(salawatReciterOf('azkar_fashny').arabic, 'محمد صديق المنشاوي');
      expect(normalizeSalawatReciter('azkar_fashny'), salawatSlug);
      expect(normalizeSalawatReciter(null), salawatSlug);
    });

    test('keeps a known library reciter as chosen', () {
      expect(normalizeSalawatReciter('dhikr_fashni'), 'dhikr_fashni');
      final s = PrayerSettings.decode('{"salawatReciter": "dhikr_fashni"}');
      expect(s.salawatReciter, 'dhikr_fashni');
    });
  });

  group('choosing Taha al-Fashni', () {
    test('is named in Arabic and English', () {
      final ar = lookupAppLocalizations(const Locale('ar'));
      final en = lookupAppLocalizations(const Locale('en'));
      expect(salawatReciterName(ar, 'dhikr_fashni', true), 'طه الفشني');
      expect(salawatReciterName(en, 'dhikr_fashni', false), 'Taha al-Fashni');
      expect(
        ar.salawatAudioName(salawatReciterName(ar, 'dhikr_fashni', true)),
        'الصلاة على النبي — طه الفشني',
      );
    });
  });

  group('changing the reciter after scheduling', () {
    test('the next plan names the new reciter with the same ids', () {
      final ar = lookupAppLocalizations(const Locale('ar'));
      const s = AdhkarSettings(salawatOn: true);
      final now = DateTime(2026, 12, 29, 10);
      final before = salawatNatives(
        s,
        const PrayerSettings(),
        ar,
        '/x/salawat_minshawi.m4a',
        now: now,
      );
      final after = salawatNatives(
        s,
        const PrayerSettings().copyWith(salawatReciter: 'dhikr_fashni'),
        ar,
        '/x/fashni/short.m4a',
        now: now,
      );
      expect(before, isNotEmpty);
      expect(after.map((a) => a.id).toList(), before.map((a) => a.id).toList());
      expect(before.first.body, contains('محمد صديق المنشاوي'));
      expect(after.first.body, contains('طه الفشني'));
      expect(after.first.body, isNot(contains('المنشاوي')));
      expect(after.first.files, ['/x/fashni/short.m4a']);
    });
  });
}
