import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/features/prayer/domain/prayer_settings.dart';
import 'package:tibyan/features/prayer/services/prayer_widget_feed.dart';
import 'package:tibyan/l10n/app_localizations.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import 'prayer_calc_test.dart' show cairo;

void main() {
  setUpAll(tzdata.initializeTimeZones);
  final ar = lookupAppLocalizations(const Locale('ar'));

  test('fourteen days of the five prayers, in order, for the widget', () {
    final now = DateTime.utc(2026, 11, 30, 10);
    final e = prayerWidgetEntries(const PrayerSettings(place: cairo), ar, now);
    final days = e['pt_days']!.split(',');
    expect(days.length, 14);
    expect(days.take(4), [
      '2026-11-30',
      '2026-12-01',
      '2026-12-02',
      '2026-12-03',
    ]);
    expect(days.last, '2026-12-13');
    expect(e['pt_place'], 'القاهرة');
    expect(e['pt_adhan'], 'الأذان %@');
    final day = (jsonDecode(e['pt_2026-11-30']!) as List).cast<Map>();
    expect(day.map((p) => p['n']), [
      'الفجر',
      'الظهر',
      'العصر',
      'المغرب',
      'العشاء',
    ]);
    // Each names its scene's picture (widget_art.dart, prayerArtKey).
    expect(day.map((p) => p['k']), ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha']);
    final times = day.map((p) => p['t'] as int).toList();
    expect(times, [...times]..sort());
    // Cairo's asr that day is in the early afternoon, local time.
    final asr = DateTime.fromMillisecondsSinceEpoch(times[2], isUtc: true);
    expect(asr.hour, inInclusiveRange(12, 13)); // 14:xx at UTC+2
    expect(day[2]['s'], contains('م'));
  });

  test('a day is not repeated when winter time begins', () {
    // Egypt's summer time ends at 24:00 on Thursday 29 October 2026.
    final e = prayerWidgetEntries(
      const PrayerSettings(place: cairo),
      ar,
      DateTime.utc(2026, 10, 29, 8),
    );
    final days = e['pt_days']!.split(',');
    expect(days.toSet().length, 14);
    expect(days.take(3), ['2026-10-29', '2026-10-30', '2026-10-31']);
  });

  test('no city: what to do instead, and no days', () {
    final e = prayerWidgetEntries(const PrayerSettings(), ar, DateTime(2026));
    expect(e['pt_days'], '');
    expect(e['pt_setup'], 'اختر المدينة');
    expect(e.keys.where((k) => RegExp(r'^pt_\d').hasMatch(k)), isEmpty);
  });
}
