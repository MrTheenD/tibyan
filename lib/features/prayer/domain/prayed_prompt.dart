import 'iqama.dart';
import 'prayed_ask.dart' show askDay;
import 'prayer_calc.dart';
import 'prayer_settings.dart';

/// One «هل صليت؟» asked inside the app: [prayer] of [day] (`yyyy-MM-dd`,
/// the prayer's own date as «صلواتي» keeps it), asked at [at] (its iqama
/// + five minutes), until [nextAt] (the next prayer's adhan).
class DueAsk {
  const DueAsk({
    required this.prayer,
    required this.day,
    required this.at,
    required this.nextAt,
  });

  final PrayerKind prayer;
  final String day;
  final DateTime at;
  final DateTime nextAt;

  /// Its identity: one ask a prayer a day.
  String get key => '$day:${prayer.name}';

  @override
  bool operator ==(Object other) =>
      other is DueAsk && other.key == key && other.at == at;

  @override
  int get hashCode => Object.hash(key, at);

  @override
  String toString() => 'DueAsk($key $at)';
}

/// When the reader's prayer day that holds [now] began: [dayStartHour]
/// of today, or of yesterday before that hour.
DateTime prayerDayStart(DateTime now, int dayStartHour) {
  final local = now.toLocal();
  final today = DateTime(local.year, local.month, local.day, dayStartHour);
  return local.isBefore(today)
      ? DateTime(local.year, local.month, local.day - 1, dayStartHour)
      : today;
}

/// Every «هل صليت؟» of the reader's prayer day that has come by [now]:
/// each of the five whose iqama + five minutes fell between the day's
/// start ([dayStartHour]) and [now]. Newest first. None without a place.
List<DueAsk> dueAsks({
  required PrayerSettings settings,
  required IqamaDelays iqama,
  required DateTime now,
  required int dayStartHour,
}) {
  final place = settings.place;
  if (place == null) return const [];
  final start = prayerDayStart(now, dayStartHour);
  final first = addDays(placeToday(place, start), -1);
  final times = <({PrayerKind prayer, DateTime at})>[];
  for (var d = 0; d < 4; d++) {
    final day = computeDay(place, addDays(first, d), settings);
    for (final p in obligatoryPrayers) {
      times.add((prayer: p, at: day[p]));
    }
  }
  times.sort((a, b) => a.at.compareTo(b.at));
  final out = <DueAsk>[];
  for (var i = 0; i < times.length - 1; i++) {
    final t = times[i];
    final ask = iqama.askAt(t.prayer, t.at);
    if (ask.isBefore(start) || ask.isAfter(now)) continue;
    out.add(
      DueAsk(
        prayer: t.prayer,
        day: askDay(t.at.toLocal()),
        at: ask,
        nextAt: times[i + 1].at,
      ),
    );
  }
  out.sort((a, b) => b.at.compareTo(a.at));
  return out;
}

/// [asks] without the prayers already in «صلواتي» ([logged]: keys as
/// [DueAsk.key]) and those the reader closed with «×» ([closed]).
List<DueAsk> unanswered(
  List<DueAsk> asks, {
  required Set<String> logged,
  required Set<String> closed,
}) => [
  for (final a in asks)
    if (!logged.contains(a.key) && !closed.contains(a.key)) a,
];
