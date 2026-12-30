import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/core/db/user_database.dart';
import 'package:tibyan/features/prayer/data/prayer_log_repository.dart';
import 'package:tibyan/features/prayer/domain/iqama.dart';
import 'package:tibyan/features/prayer/domain/prayed_ask.dart';
import 'package:tibyan/features/prayer/domain/prayer_plan.dart';
import 'package:tibyan/features/prayer/domain/prayer_settings.dart';
import 'package:tibyan/features/prayer/services/prayed_asks.dart';
import 'package:tibyan/features/prayer/services/prayer_native.dart';
import 'package:drift/native.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('iqama delays', () {
    test('the Egyptian defaults, each changeable and restorable', () {
      const d = IqamaDelays();
      expect(
        [for (final p in obligatoryPrayers) d.of(p)],
        [20, 15, 15, 10, 15],
      );
      final c = d.withMinutes(PrayerKind.maghrib, 7);
      expect(c.of(PrayerKind.maghrib), 7);
      expect(c.isDefault(PrayerKind.maghrib), isFalse);
      expect(c.withMinutes(PrayerKind.fajr, 99).of(PrayerKind.fajr), 60);
      expect(c.withMinutes(PrayerKind.fajr, -3).of(PrayerKind.fajr), 0);
      final back = IqamaDelays.decode(c.encode());
      expect(back.of(PrayerKind.maghrib), 7);
      expect(
        back.reset(PrayerKind.maghrib).isDefault(PrayerKind.maghrib),
        isTrue,
      );
      // Set back to its default value: nothing kept apart.
      expect(c.withMinutes(PrayerKind.maghrib, 10).changed, isEmpty);
      expect(IqamaDelays.decode('{broken').changed, isEmpty);
    });
  });

  group('«هل صليت؟»', () {
    final dhuhr = DateTime.utc(2026, 12, 12, 9, 50);
    PlannedAlert alert(PrayerKind p, AlertKind k, DateTime at) => PlannedAlert(
      id: prayerIdBase,
      at: at,
      prayer: p,
      kind: k,
      sound: AlertSound.adhan,
      prayerAt: at,
    );

    test('at the adhan + its iqama delay + five minutes, once a prayer', () {
      final d = const IqamaDelays().withMinutes(PrayerKind.dhuhr, 12);
      final asks = planPrayedAsks(
        [
          alert(PrayerKind.dhuhr, AlertKind.before, dhuhr),
          alert(PrayerKind.dhuhr, AlertKind.atTime, dhuhr),
          alert(PrayerKind.shuruq, AlertKind.atTime, dhuhr),
        ],
        d,
        dhuhr.subtract(const Duration(hours: 1)),
      );
      expect(asks, hasLength(1));
      expect(asks.single.prayer, PrayerKind.dhuhr);
      expect(asks.single.at, dhuhr.add(const Duration(minutes: 12 + 5)));
      expect(asks.single.id, prayedAskIdBase);
      // Already past: none.
      expect(
        planPrayedAsks(
          [alert(PrayerKind.dhuhr, AlertKind.atTime, dhuhr)],
          d,
          dhuhr.add(const Duration(minutes: 30)),
        ),
        isEmpty,
      );
      // No alert on for the prayer: none.
      expect(planPrayedAsks(const [], d, dhuhr), isEmpty);
    });

    test(
      '«نعم، صليت» marks the prayer and the native side cancels it',
      () async {
        final dir = Directory.systemTemp.createTempSync('prayed');
        addTearDown(() => dir.deleteSync(recursive: true));
        final file = File('${dir.path}/q.jsonl');
        final payload = prayedAskPayload(
          prayer: PrayerKind.asr,
          day: '2026-12-12',
          file: file.path,
        );
        // The body opens the prayer times over home.
        final u = Uri.parse(payload);
        expect(
          (u.host, u.path, u.queryParameters['p']),
          ('prayer', '/times', 'asr'),
        );
        // The action, with the app away: kept with dart:io only.
        expect(keepPrayedFromPayload(payload), isTrue);
        expect(keepPrayedFromPayload(payload), isTrue);

        // Android's receiver kept one more; it already cancelled its notice.
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              const MethodChannel('app.tibyan/prayer'),
              (c) async {
                if (c.method == 'drainPrayed') {
                  return '[{"day":"2026-12-12","prayer":"fajr"}]';
                }
                return null;
              },
            );
        PrayerNative.androidForTest = true;
        addTearDown(() => PrayerNative.androidForTest = null);
        final db = UserDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final log = PrayerLogRepository(db);
        // A way of praying already chosen stays.
        await log.mark(
          DateTime(2026, 12, 12),
          PrayerKind.fajr,
          PrayedHow.jamaah,
        );
        final asks = PrayedAsks(
          native: PrayerNative(nativeForTest: true),
          plugin: () async => null,
          queueFile: () async => file,
        );
        expect(await asks.takeIn(log), 1);
        final day = await log.dayMarks(DateTime(2026, 12, 12));
        expect(day, {
          PrayerKind.fajr: PrayedHow.jamaah,
          PrayerKind.asr: PrayedHow.onTime,
        });
        // Taken in once.
        expect(await asks.takeIn(log), 0);
      },
    );

    test(
      'a prayer already in «صلواتي» takes its ask off the schedule',
      () async {
        final d = const IqamaDelays();
        final plan = [
          alert(PrayerKind.dhuhr, AlertKind.atTime, dhuhr),
          alert(
            PrayerKind.asr,
            AlertKind.atTime,
            dhuhr.add(const Duration(hours: 3)),
          ),
        ];
        final all = planPrayedAsks(
          plan,
          d,
          dhuhr.subtract(const Duration(hours: 1)),
        );
        expect(all.map((a) => a.prayer), [PrayerKind.dhuhr, PrayerKind.asr]);
        final db = UserDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final log = PrayerLogRepository(db);
        // «نعم، صليت» (or the app) marked Dhuhr of that day.
        await log.mark(
          DateTime(2026, 12, 12),
          PrayerKind.dhuhr,
          PrayedHow.onTime,
        );
        final left = await PrayedAsks.withoutLogged(all, log);
        expect(left.map((a) => a.prayer), [PrayerKind.asr]);
        // Clearing the mark brings it back.
        await log.mark(DateTime(2026, 12, 12), PrayerKind.dhuhr, null);
        final back = await PrayedAsks.withoutLogged(all, log);
        expect(back.map((a) => a.prayer), [PrayerKind.dhuhr, PrayerKind.asr]);
      },
    );
  });
}
