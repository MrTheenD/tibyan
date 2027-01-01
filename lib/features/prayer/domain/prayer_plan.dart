import 'package:flutter/foundation.dart';

import 'prayer_calc.dart';
import 'prayer_settings.dart';

/// How far ahead alerts are scheduled. They are planned again whenever the
/// app opens, so twelve days cover someone who does not open it for a
/// while (twelve days of the five prayers are sixty notifications, inside
/// iOS's sixty-four pending limit; see [appleMaxPrayerAlerts]).
const prayerDaysAhead = 12;

/// Notification ids of the prayer alerts: [prayerIdBase] up to (not
/// including) [prayerIdLimit]; clear of the khatma reminders (7100–7799).
const prayerIdBase = 9100;
const _slotsPerDay = 20;
const prayerIdLimit = prayerIdBase + prayerDaysAhead * _slotsPerDay;

/// «جرّب الأذان»'s notification (outside the range a re-plan cancels).
const prayerTestId = 9399;

/// iOS keeps at most 64 pending notifications per app: twelve days of the
/// five prayers are 60. That leaves 4 for everything else; «هل صليت؟»
/// takes only what is left (prayed_asks.dart), and the khatma reminders
/// share the same 64 slots.
const appleMaxPrayerAlerts = 60;

/// How soon an alert whose minute is still running fires.
const lateFireDelay = Duration(seconds: 1);

/// What an alert announces.
enum AlertKind {
  /// The time of [PlannedAlert.prayer] has come.
  atTime,

  /// [PlannedAlert.minutes] before [PlannedAlert.prayer].
  before,

  /// Ramadan: [PlannedAlert.minutes] before Fajr (the end of suhoor).
  suhoor,

  /// Ramadan: [PlannedAlert.minutes] before Maghrib (iftar).
  iftar,
}

@immutable
class PlannedAlert {
  const PlannedAlert({
    required this.id,
    required this.at,
    required this.prayer,
    required this.kind,
    required this.sound,
    required this.prayerAt,
    this.minutes = 0,
    this.ramadan = false,
    this.late = false,
    this.key = '',
  });

  /// Its minute was still running when planned: it fires at once, and
  /// only the first time (see [planAlerts]'s `lateFired`).
  final bool late;

  /// The alert's identity across plans: its slot and original time.
  final String key;

  final int id;

  /// When it fires (an instant; UTC).
  final DateTime at;
  final PrayerKind prayer;
  final AlertKind kind;
  final AlertSound sound;

  /// The prayer's own time.
  final DateTime prayerAt;
  final int minutes;

  /// Maghrib in Ramadan: the alert also announces iftar.
  final bool ramadan;

  @override
  String toString() => 'PlannedAlert($id ${prayer.name} ${kind.name} $at)';
}

int _slot(PrayerKind p, AlertKind k) => switch (k) {
  AlertKind.atTime => p.index, // 0–6
  AlertKind.before => 7 + p.index, // 7–13
  AlertKind.suhoor => 14,
  AlertKind.iftar => 15,
};

/// An alert's identity: its slot and the time it was meant for.
String lateKey(int slot, DateTime at) =>
    '$slot@${at.toUtc().millisecondsSinceEpoch}';

/// [fired] with the late alerts of [plan] added, keeping a day's worth.
Set<String> recordLate(
  Set<String> fired,
  List<PlannedAlert> plan,
  DateTime now,
) {
  final keep = now.toUtc().subtract(const Duration(days: 1));
  return {
    for (final k in fired)
      if (DateTime.fromMillisecondsSinceEpoch(
        int.tryParse(k.split('@').last) ?? 0,
        isUtc: true,
      ).isAfter(keep))
        k,
    for (final a in plan)
      if (a.late) a.key,
  };
}

/// Every alert of the next [prayerDaysAhead] days at the place (from its
/// today), after [now], earliest first. [adhanReady]: the adhan recording
/// is on the device; until then a prayer set to the adhan sounds the
/// gentle tone. [readyFor]: per prayer (its own muezzin, the general one
/// or the default is on the device); [adhanReady] when absent. [limit]
/// keeps only the earliest ones.
/// Whether the plan has an adhan at a prayer's time: the reader has the
/// adhan on, even when it falls back to a notification (exact alarms off),
/// so a reboot or an update still checks what blocks it.
bool plansAdhan(List<PlannedAlert> plan) =>
    plan.any((a) => a.kind == AlertKind.atTime && a.sound == AlertSound.adhan);

List<PlannedAlert> planAlerts({
  required PrayerSettings settings,
  required DateTime now,
  required bool adhanReady,
  bool Function(PrayerKind)? readyFor,
  int? limit,
  Set<String> lateFired = const {},
}) {
  final place = settings.place;
  if (!settings.enabled || place == null) return const [];
  final today = placeToday(place, now);
  final out = <PlannedAlert>[];
  for (var d = 0; d < prayerDaysAhead; d++) {
    final date = addDays(today, d);
    final day = computeDay(place, date, settings);
    final ramadan = isRamadan(date, settings.hijriOffset);
    void add(PrayerKind p, AlertKind k, AlertSound sound, {int minutes = 0}) {
      final DateTime prayerAt = day[p].toUtc();
      DateTime at = prayerAt.subtract(Duration(minutes: minutes));
      // An alert whose minute has not ended yet still goes (up to 59 s
      // late: prayer times switched on at 14:35:55 still sound Asr's
      // 14:35 adhan), at once.
      if (!at.add(const Duration(minutes: 1)).isAfter(now)) return;
      final key = lateKey(_slot(p, k), at);
      final late = !at.isAfter(now);
      // Planned again within that minute (the app came back after the
      // adhan was stopped, a setting changed): it does not fire twice.
      if (late && lateFired.contains(key)) return;
      if (late) at = now.add(lateFireDelay);
      out.add(
        PlannedAlert(
          id: prayerIdBase + d * _slotsPerDay + _slot(p, k),
          at: at,
          prayer: p,
          kind: k,
          sound: sound,
          prayerAt: prayerAt,
          minutes: minutes,
          ramadan: ramadan && p == PrayerKind.maghrib,
          late: late,
          key: key,
        ),
      );
    }

    for (final p in obligatoryPrayers) {
      var sound = settings.soundOf(p);
      final ready = readyFor?.call(p) ?? adhanReady;
      if (sound == AlertSound.adhan && !ready) sound = AlertSound.tone;
      add(p, AlertKind.atTime, sound);
      final before = settings.reminderOf(p);
      if (before > 0) {
        add(p, AlertKind.before, AlertSound.tone, minutes: before);
      }
    }
    if (settings.shuruqAlert) {
      add(PrayerKind.shuruq, AlertKind.atTime, AlertSound.tone);
    }
    if (settings.duhaAlert) {
      add(PrayerKind.duha, AlertKind.atTime, AlertSound.tone);
    }
    if (ramadan && settings.suhoorAlert && settings.suhoorMinutes > 0) {
      add(
        PrayerKind.fajr,
        AlertKind.suhoor,
        AlertSound.tone,
        minutes: settings.suhoorMinutes,
      );
    }
    if (ramadan && settings.iftarAlert && settings.iftarMinutes > 0) {
      add(
        PrayerKind.maghrib,
        AlertKind.iftar,
        AlertSound.tone,
        minutes: settings.iftarMinutes,
      );
    }
  }
  out.sort((a, b) => a.at.compareTo(b.at));
  if (limit != null && out.length > limit) return out.sublist(0, limit);
  return out;
}
