import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/features/prayer/domain/prayer_plan.dart';
import 'package:tibyan/features/prayer/domain/prayer_settings.dart';
import 'package:tibyan/features/prayer/services/prayer_alarms.dart';
import 'package:tibyan/l10n/app_localizations.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import 'prayer_calc_test.dart' show cairo;

void main() {
  setUpAll(tzdata.initializeTimeZones);
  final ar = lookupAppLocalizations(const Locale('ar'));
  final en = lookupAppLocalizations(const Locale('en'));
  // 16:59 Cairo (UTC+2 in November).
  final maghrib = DateTime.utc(2026, 11, 19, 14, 59);

  PlannedAlert alert(AlertKind kind, {int minutes = 0, bool ramadan = false}) =>
      PlannedAlert(
        id: prayerIdBase,
        at: maghrib.subtract(Duration(minutes: minutes)),
        prayer: PrayerKind.maghrib,
        kind: kind,
        sound: AlertSound.adhan,
        prayerAt: maghrib,
        minutes: minutes,
        ramadan: ramadan,
      );

  test('the noon adhan on Friday is the Jumu\'ah adhan', () {
    // Friday 20 Nov 2026, 13:50 in Cairo (the noon adhan).
    final friday = DateTime.utc(2026, 11, 20, 11, 50);
    final fridayAlert = PlannedAlert(
      id: prayerIdBase,
      at: friday,
      prayer: PrayerKind.dhuhr,
      kind: AlertKind.atTime,
      sound: AlertSound.adhan,
      prayerAt: friday,
      minutes: 0,
      ramadan: false,
    );
    expect(
      alertTexts(ar, fridayAlert, cairo).title,
      'حان الآن موعد أذان الجمعة',
    );
    expect(
      alertTexts(en, fridayAlert, cairo).title,
      'It is time for the Jumu\'ah adhan',
    );
    final beforeFriday = PlannedAlert(
      id: prayerIdBase,
      at: friday.subtract(const Duration(minutes: 10)),
      prayer: PrayerKind.dhuhr,
      kind: AlertKind.before,
      sound: AlertSound.adhan,
      prayerAt: friday,
      minutes: 10,
      ramadan: false,
    );
    expect(
      alertTexts(ar, beforeFriday, cairo).title,
      'بقي ١٠ دقائق على أذان الجمعة',
    );
  });

  test('the noon adhan on other days keeps the Dhuhr name', () {
    // Thursday 19 Nov 2026, 13:50 in Cairo.
    final thursday = DateTime.utc(2026, 11, 19, 11, 50);
    final dhuhr = PlannedAlert(
      id: prayerIdBase,
      at: thursday,
      prayer: PrayerKind.dhuhr,
      kind: AlertKind.atTime,
      sound: AlertSound.adhan,
      prayerAt: thursday,
      minutes: 0,
      ramadan: false,
    );
    expect(alertTexts(ar, dhuhr, cairo).title, 'حان الآن موعد أذان الظهر');
  });

  test(
    'a time on its own day: Friday noon is الجمعة, the rest keep their names',
    () {
      final friday = DateTime.utc(2026, 11, 20, 11, 50);
      final thursday = DateTime.utc(2026, 11, 19, 11, 50);
      expect(dayPrayerName(ar, PrayerKind.dhuhr, friday, cairo), 'الجمعة');
      expect(dayPrayerName(ar, PrayerKind.dhuhr, thursday, cairo), 'الظهر');
      expect(dayPrayerName(ar, PrayerKind.asr, friday, cairo), 'العصر');
      expect(dayPrayerName(en, PrayerKind.dhuhr, friday, cairo), "Jumu'ah");
    },
  );

  test('times read in the place\'s zone, Arabic digits in Arabic', () {
    expect(formatPrayerTime(ar, maghrib, cairo), '٤:٥٩ م');
    expect(formatPrayerTime(en, maghrib, cairo), '4:59 PM');
  });

  test('alert texts', () {
    expect(
      alertTexts(ar, alert(AlertKind.atTime), cairo).title,
      'حان الآن موعد أذان المغرب',
    );
    expect(
      alertTexts(ar, alert(AlertKind.atTime), cairo).body,
      'القاهرة · ٤:٥٩ م',
    );
    expect(
      alertTexts(ar, alert(AlertKind.before, minutes: 10), cairo).title,
      'بقي ١٠ دقائق على أذان المغرب',
    );
    expect(
      alertTexts(ar, alert(AlertKind.iftar, minutes: 15), cairo).title,
      'بقي ١٥ دقيقة على الإفطار',
    );
    expect(
      alertTexts(ar, alert(AlertKind.atTime, ramadan: true), cairo).title,
      'حان موعد الإفطار: أذان المغرب',
    );
    expect(
      alertTexts(en, alert(AlertKind.before, minutes: 5), cairo).title,
      '5 minutes to the Maghrib adhan',
    );
  });

  test('the adhan alert opens the full-screen adhan', () {
    expect(
      alertPayload(alert(AlertKind.atTime)),
      'tibyan://prayer/adhan?p=maghrib&at=${maghrib.millisecondsSinceEpoch}',
    );
    expect(
      alertPayload(alert(AlertKind.before, minutes: 5)),
      'tibyan://prayer',
    );
  });

  group('which recording an adhan plays', () {
    test('the chosen muezzin when downloaded', () {
      expect(
        adhanSlugFor('ali_mahmoud', {'ali_mahmoud'}.contains),
        'ali_mahmoud',
      );
    });
    test('the default one when the chosen is not downloaded', () {
      expect(adhanSlugFor('ali_mahmoud', {'refaat'}.contains), 'refaat');
    });
    test('none (the tone) when neither is on the device', () {
      expect(adhanSlugFor('ali_mahmoud', <String>{}.contains), isNull);
    });
  });
}
