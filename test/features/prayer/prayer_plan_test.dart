import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/features/prayer/domain/iqama.dart';
import 'package:tibyan/features/prayer/domain/prayed_ask.dart';
import 'package:tibyan/features/prayer/domain/prayer_calc.dart';
import 'package:tibyan/features/prayer/domain/prayer_plan.dart';
import 'package:tibyan/features/prayer/domain/prayer_settings.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'prayer_calc_test.dart' show cairo;

void main() {
  setUpAll(tzdata.initializeTimeZones);

  const on = PrayerSettings(enabled: true, place: cairo);
  // A Tuesday in April 2026, 10:00 in Cairo (07:00 UTC; Egypt on summer
  // time, UTC+3).
  final now = DateTime.utc(2026, 4, 14, 7);

  test('nothing is planned while prayer times are off or have no place', () {
    expect(
      planAlerts(settings: const PrayerSettings(), now: now, adhanReady: true),
      isEmpty,
    );
    expect(
      planAlerts(
        settings: const PrayerSettings(enabled: true),
        now: now,
        adhanReady: true,
      ),
      isEmpty,
    );
  });

  test('twelve days ahead, five prayers a day, only after now', () {
    final plan = planAlerts(settings: on, now: now, adhanReady: true);
    // Today's Fajr has passed (10:00): 4 today + the rest of the days.
    expect(plan.length, 4 + (prayerDaysAhead - 1) * 5);
    expect(plan.every((a) => a.at.isAfter(now)), isTrue);
    expect(plan.first.prayer, PrayerKind.dhuhr);
    final last = plan.last.at;
    expect(last.difference(now).inDays, lessThan(prayerDaysAhead));
    for (var i = 1; i < plan.length; i++) {
      expect(plan[i].at.isAfter(plan[i - 1].at), isTrue);
    }
  });

  // With exact alarms off the adhan falls back to a notification, so no
  // native alarm was kept and an update never posted «الأذان يحتاج إذنًا».
  test('the adhan counts as on whether or not alarms can be exact', () {
    expect(
      plansAdhan(planAlerts(settings: on, now: now, adhanReady: true)),
      isTrue,
    );
    expect(
      plansAdhan(
        planAlerts(
          settings: const PrayerSettings(),
          now: now,
          adhanReady: true,
        ),
      ),
      isFalse,
    );
  });

  test('ids are unique and inside the prayer range', () {
    final plan = planAlerts(
      settings: on.copyWith(
        reminders: {for (final p in obligatoryPrayers) p: 10},
        shuruqAlert: true,
        duhaAlert: true,
      ),
      now: now,
      adhanReady: true,
    );
    final ids = plan.map((a) => a.id).toSet();
    expect(ids.length, plan.length);
    expect(ids.every((i) => i >= prayerIdBase && i < prayerIdLimit), isTrue);
  });

  test('until the adhan is downloaded the gentle tone is used', () {
    final waiting = planAlerts(settings: on, now: now, adhanReady: false);
    expect(waiting.every((a) => a.sound == AlertSound.tone), isTrue);
    final ready = planAlerts(settings: on, now: now, adhanReady: true);
    expect(ready.every((a) => a.sound == AlertSound.adhan), isTrue);
  });

  test('per-prayer sounds and reminders', () {
    final plan = planAlerts(
      settings: on.copyWith(
        custom: {PrayerKind.isha: PrayerAdhan(sound: AlertSound.silent)},
        reminders: {PrayerKind.maghrib: 10},
      ),
      now: now,
      adhanReady: true,
    );
    final isha = plan.where(
      (a) => a.prayer == PrayerKind.isha && a.kind == AlertKind.atTime,
    );
    expect(isha.every((a) => a.sound == AlertSound.silent), isTrue);
    final before = plan.where((a) => a.kind == AlertKind.before).toList();
    expect(before, hasLength(prayerDaysAhead));
    for (final b in before) {
      expect(b.prayer, PrayerKind.maghrib);
      expect(b.prayerAt.difference(b.at), const Duration(minutes: 10));
    }
  });

  test('sunrise and Duha alerts are off by default', () {
    final plan = planAlerts(settings: on, now: now, adhanReady: true);
    expect(plan.any((a) => a.prayer == PrayerKind.shuruq), isFalse);
    expect(plan.any((a) => a.prayer == PrayerKind.duha), isFalse);
    final withThem = planAlerts(
      settings: on.copyWith(shuruqAlert: true, duhaAlert: true),
      now: now,
      adhanReady: true,
    );
    expect(
      withThem.where((a) => a.prayer == PrayerKind.shuruq).length,
      prayerDaysAhead - 1,
    );
    expect(
      withThem.where((a) => a.prayer == PrayerKind.duha).length,
      prayerDaysAhead - 1,
    );
  });

  test('Ramadan: suhoor and iftar reminders, Maghrib announces iftar', () {
    // 1 March 2026 is in Ramadan 1447.
    final ramadanNow = DateTime.utc(2026, 3, 1, 7);
    final plan = planAlerts(settings: on, now: ramadanNow, adhanReady: true);
    final suhoor = plan.where((a) => a.kind == AlertKind.suhoor).toList();
    final iftar = plan.where((a) => a.kind == AlertKind.iftar).toList();
    expect(suhoor.length, prayerDaysAhead - 1); // today's Fajr has passed
    expect(iftar.length, prayerDaysAhead);
    expect(suhoor.first.prayerAt.difference(suhoor.first.at).inMinutes, 10);
    expect(iftar.first.prayerAt.difference(iftar.first.at).inMinutes, 15);
    final maghrib = plan.firstWhere(
      (a) => a.prayer == PrayerKind.maghrib && a.kind == AlertKind.atTime,
    );
    expect(maghrib.ramadan, isTrue);
    // Outside Ramadan: none.
    final april = planAlerts(settings: on, now: now, adhanReady: true);
    expect(april.any((a) => a.kind == AlertKind.suhoor), isFalse);
    expect(april.any((a) => a.ramadan), isFalse);
  });

  test('Apple: only the earliest alerts, within the pending limit', () {
    final plan = planAlerts(
      settings: on.copyWith(
        reminders: {for (final p in obligatoryPrayers) p: 10},
        shuruqAlert: true,
        duhaAlert: true,
      ),
      now: now,
      adhanReady: true,
      limit: appleMaxPrayerAlerts,
    );
    expect(plan.length, appleMaxPrayerAlerts);
    final all = planAlerts(
      settings: on.copyWith(
        reminders: {for (final p in obligatoryPrayers) p: 10},
        shuruqAlert: true,
        duhaAlert: true,
      ),
      now: now,
      adhanReady: true,
    );
    expect(plan.last.at, all[appleMaxPrayerAlerts - 1].at);
  });

  test('a re-plan an hour later drops what passed and keeps the window', () {
    final first = planAlerts(settings: on, now: now, adhanReady: true);
    final dhuhr = first.first.at;
    final later = planAlerts(
      settings: on,
      now: dhuhr.add(const Duration(minutes: 1)),
      adhanReady: true,
    );
    expect(later.first.prayer, PrayerKind.asr);
    expect(later.length, first.length - 1);
  });

  test('winter time starting does not repeat a day in the plan', () {
    // Egypt's summer time ends at 24:00 on Thursday 29 October 2026.
    final plan = planAlerts(
      settings: const PrayerSettings(enabled: true, place: cairo),
      now: DateTime.utc(2026, 10, 29, 0),
      adhanReady: true,
    );
    final loc = locationOf(cairo);
    final days = <String>{};
    for (final a in plan) {
      if (a.prayer != PrayerKind.dhuhr) continue;
      final d = tz.TZDateTime.from(a.prayerAt, loc);
      days.add('${d.year}-${d.month}-${d.day}');
    }
    expect(days.length, prayerDaysAhead);
  });

  test('summer time inside the window keeps clock times', () {
    // New York changes on 8 March 2026; plan from 5 March.
    const ny = PrayerPlace(
      name: 'New York',
      arabicName: '',
      country: 'US',
      lat: 40.7128,
      lon: -74.006,
      timeZone: 'America/New_York',
    );
    final plan = planAlerts(
      settings: const PrayerSettings(enabled: true, place: ny),
      now: DateTime.utc(2026, 3, 5, 20),
      adhanReady: true,
    );
    final dhuhrs = plan
        .where((a) => a.prayer == PrayerKind.dhuhr)
        .map((a) => a.prayerAt)
        .toList();
    final loc = locationOf(ny);
    final hours = {for (final d in dhuhrs) tz.TZDateTime.from(d, loc).hour};
    // Dhuhr stays around noon (12 or 13 on the clock), never 11.
    expect(hours.every((h) => h == 12 || h == 13), isTrue);
  });

  group('one minute for the screen and the alert', () {
    test('every time is on a whole minute (rounded, not truncated)', () {
      expect(
        roundToMinute(DateTime.utc(2026, 1, 1, 14, 35, 29)),
        DateTime.utc(2026, 1, 1, 14, 35),
      );
      expect(
        roundToMinute(DateTime.utc(2026, 1, 1, 14, 35, 30)),
        DateTime.utc(2026, 1, 1, 14, 36),
      );
      final day = computeDay(cairo, DateTime(2026, 4, 14), on);
      for (final t in day.times.values) {
        expect(t.second, 0);
        expect(t.millisecond, 0);
      }
    });

    test('the alert fires at the minute the screen shows', () {
      final plan = planAlerts(settings: on, now: now, adhanReady: true);
      final day = computeDay(cairo, DateTime(2026, 4, 14), on);
      final asr = plan.firstWhere((a) => a.prayer == PrayerKind.asr);
      expect(asr.at, day[PrayerKind.asr].toUtc());
    });

    test('switched on 55 s into the prayer\'s minute: it still fires, now', () {
      final day = computeDay(cairo, DateTime(2026, 4, 14), on);
      final asr = day[PrayerKind.asr].toUtc();
      final late = asr.add(const Duration(seconds: 55));
      final plan = planAlerts(settings: on, now: late, adhanReady: true);
      final first = plan.first;
      expect(first.prayer, PrayerKind.asr);
      expect(first.at, late.add(lateFireDelay));
      expect(first.prayerAt, asr);
    });

    test('a minute later it is past and not scheduled', () {
      final day = computeDay(cairo, DateTime(2026, 4, 14), on);
      final asr = day[PrayerKind.asr].toUtc();
      final plan = planAlerts(
        settings: on,
        now: asr.add(const Duration(seconds: 60)),
        adhanReady: true,
      );
      expect(plan.first.prayer, PrayerKind.maghrib);
    });

    test('stopped, then planned again in the same minute: no second '
        'adhan', () {
      final day = computeDay(cairo, DateTime(2026, 4, 14), on);
      final asr = day[PrayerKind.asr].toUtc();
      final t1 = asr.add(const Duration(seconds: 5));
      final first = planAlerts(settings: on, now: t1, adhanReady: true);
      expect(first.first.late, isTrue);
      final fired = recordLate(const {}, first, t1);
      expect(fired, contains(first.first.key));
      // The app comes back (the call ended) 40 s later: re-planned.
      final t2 = asr.add(const Duration(seconds: 45));
      final again = planAlerts(
        settings: on,
        now: t2,
        adhanReady: true,
        lateFired: fired,
      );
      expect(again.first.prayer, PrayerKind.maghrib);
      expect(again.any((a) => a.late), isFalse);
    });

    test('alerts on time are never late; old records are dropped', () {
      final plan = planAlerts(settings: on, now: now, adhanReady: true);
      expect(plan.any((a) => a.late), isFalse);
      final old = lateKey(0, now.subtract(const Duration(days: 2)));
      expect(recordLate({old}, plan, now), isEmpty);
    });
  });

  test('a prayer with no recording ready sounds the tone', () {
    final plan = planAlerts(
      settings: const PrayerSettings(enabled: true, place: cairo),
      now: DateTime.utc(2026, 3, 1, 0, 0),
      adhanReady: true,
      readyFor: (p) => p != PrayerKind.fajr,
    );
    final at = plan.where((a) => a.kind == AlertKind.atTime);
    expect(
      at.firstWhere((a) => a.prayer == PrayerKind.fajr).sound,
      AlertSound.tone,
    );
    expect(
      at.firstWhere((a) => a.prayer == PrayerKind.dhuhr).sound,
      AlertSound.adhan,
    );
  });

  test('«هل صليت؟» stays planned when the app opens after the adhan', () {
    final first = planAlerts(
      settings: on,
      now: now,
      adhanReady: true,
    ).firstWhere((a) => a.kind == AlertKind.atTime);
    // Three minutes after that adhan, before its iqama.
    final later = first.prayerAt.add(const Duration(minutes: 3));
    const iqama = IqamaDelays();
    // The plan from «now» alone has dropped that prayer.
    expect(
      planPrayedAsks(
        planAlerts(settings: on, now: later, adhanReady: true),
        iqama,
        later,
      ).where(
        (a) =>
            a.prayer == first.prayer &&
            a.day == askDay(first.prayerAt.toLocal()),
      ),
      isEmpty,
    );
    // Planned from [prayedAskLookBack] earlier, its ask is kept.
    final asks = planPrayedAsks(
      planAlerts(
        settings: on,
        now: later.subtract(prayedAskLookBack),
        adhanReady: true,
      ),
      iqama,
      later,
    );
    expect(asks.first.prayer, first.prayer);
    expect(asks.first.at, iqama.askAt(first.prayer, first.prayerAt).toUtc());
  });
}
