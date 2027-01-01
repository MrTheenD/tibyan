import 'dart:convert';

import '../../../l10n/app_localizations.dart';
import '../domain/prayer_calc.dart';
import '../domain/prayer_settings.dart';
import 'prayer_alarms.dart' show dayPrayerName, formatPrayerTime;

/// How many days of prayer times the widget is given: it picks the next
/// prayer by the clock, so it keeps going while the app stays closed. Two
/// weeks cover a reader who does not open the app for a while.
const prayerWidgetDays = 14;

/// «الصلاة القادمة»'s entries for the home screen widget:
/// - `pt_<yyyy-MM-dd>`: the five prayers of that day (at the place) as
///   `[{"k": "asr", "n": name, "t": epoch ms, "s": "٢:٣٥ م"}]`, `k` naming
///   the scene's picture (widget_art.dart, prayerArtKey);
/// - `pt_days`: those days, in order (the widget reads only these);
/// - `pt_place`: the city; `pt_label`, `pt_adhan` («الأذان %@»), `pt_setup`
///   (no city yet: what to do), in the app's language.
Map<String, String> prayerWidgetEntries(
  PrayerSettings s,
  AppLocalizations l,
  DateTime now,
) {
  final out = <String, String>{
    'pt_label': l.nextPrayerLabel,
    'pt_adhan': l.nextPrayerAdhanAt('%@'),
    'pt_setup': l.prayerChooseCity,
  };
  final place = s.place;
  if (place == null) {
    return out
      ..['pt_days'] = ''
      ..['pt_place'] = '';
  }
  final today = placeToday(place, now);
  final days = <String>[];
  for (var i = 0; i < prayerWidgetDays; i++) {
    final date = addDays(today, i);
    final day = computeDay(place, date, s);
    final key =
        '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
    out['pt_$key'] = jsonEncode([
      for (final p in obligatoryPrayers)
        {
          'k': p.name,
          'n': dayPrayerName(l, p, day[p], place),
          't': day[p].millisecondsSinceEpoch,
          's': formatPrayerTime(l, day[p], place),
        },
    ]);
    days.add(key);
  }
  return out
    ..['pt_days'] = days.join(',')
    ..['pt_place'] = place.label(l.localeName == 'ar');
}
