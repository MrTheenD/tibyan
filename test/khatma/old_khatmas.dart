import 'package:drift/native.dart';
import 'package:tibyan/core/db/user_database.dart';
import 'package:tibyan/features/khatma/domain/day.dart';
import 'package:tibyan/features/khatma/domain/interval_set.dart';
import 'package:tibyan/features/khatma/domain/quran_index.dart';

import 'support.dart';
import 'v2_0_5/khatmah.dart' as old;
import 'v2_0_5/khatmah_book.dart' as old;
import 'v2_0_5/khatmah_store.dart' as old;

/// Khatmas in every state, written by the code of 2.0.5 itself (the same
/// in every release since 0.5.0): being read, beside it asking (accepted,
/// declined and undone), paused, completed, started again, deleted, and
/// one counted by hand from the middle of a riwaya's mushaf.
class OldKhatmas {
  OldKhatmas._(this.rows, this.khatmahs, this.ledgers);

  static Future<OldKhatmas> write(QuranIndex index) async {
    final db = UserDatabase(NativeDatabase.memory());
    try {
      return await _write(db, index);
    } finally {
      await db.close();
    }
  }

  static Future<OldKhatmas> _write(UserDatabase db, QuranIndex index) async {
    final store = old.KhatmahStore(db);
    var now = DateTime(2026, 10, 1, 9);
    var n = 0;
    final book = old.KhatmahBook(
      store: store,
      index: index,
      clock: () => now,
      newUuid: () => 'made-${++n}',
    );
    final day1 = Day(2026, 10, 1);
    IntervalSet pages(int from, int to) =>
        index.madina1441.versesReadOn([for (var p = from; p <= to; p++) p]);

    await book.create(
      old.Khatmah(
        uuid: 'reading',
        title: 'ختمتي',
        startDate: day1,
        targetDate: day1.add(40),
        planFrom: day1.add(2),
        dailyWeight: 16.5,
        isPrimary: true,
        edition: 'shamarly',
        reminderTime: 1200,
        restWeekdays: const {5},
        recovery: old.RecoveryChoice(from: day1.add(2), days: 3, extra: 2.5),
        createdAt: now,
      ),
    );
    await book.create(
      old.Khatmah(
        uuid: 'second',
        title: 'ختمة ثانية',
        startDate: day1,
        targetDate: day1.add(59),
        dailyWeight: 10,
        counting: old.CountingMode.ask,
        presetId: 'month',
        createdAt: now,
      ),
    );
    await book.create(
      old.Khatmah(
        uuid: 'hand',
        title: 'ورش',
        pacing: old.PacingMode.dailyAmount,
        schedule: old.ScheduleMode.fixed,
        unit: old.WirdUnit.hizb,
        startAt: 3000,
        startDate: day1,
        targetDate: day1.add(20),
        dailyWeight: 30,
        counting: old.CountingMode.wirdConfirm,
        edition: 'warsh',
        aheadChoice: old.AheadChoice.lighter,
        createdAt: now,
      ),
    );
    await book.create(
      old.Khatmah(
        uuid: 'paused',
        title: 'متوقفة',
        startDate: day1,
        targetDate: day1.add(29),
        dailyWeight: 20,
        counting: old.CountingMode.manual,
        createdAt: now,
      ),
    );
    for (var d = 0; d < 3; d++) {
      now = day1.add(d).start.add(const Duration(hours: 10));
      await book.record(
        session: 'read-$d',
        verses: pages(d * 20 + 1, d * 20 + 20),
        at: now,
        edition: 'madina1441',
      );
      final p = (await book.pending()).single;
      await (d == 1 ? book.decline(p) : book.accept(p));
    }
    await book.undo('read-2', 'second');
    await book.markRead(
      (await store.byUuid('hand'))!,
      IntervalSet.range(3000, 3200),
    );
    await book.markRead((await store.byUuid('paused'))!, pages(1, 7));
    await book.pause('paused');
    now = now.add(const Duration(days: 2));
    await book.resume('paused');
    now = now.add(const Duration(days: 1));
    await book.pause('paused');

    await book.create(
      old.Khatmah(
        uuid: 'done',
        title: 'جزء عم',
        kind: old.KhatmahKind.partial,
        rangeStart: index.idOf(78, 1),
        rangeEnd: 6236,
        startDate: day1.add(5),
        targetDate: day1.add(6),
        counting: old.CountingMode.manual,
        createdAt: now,
      ),
    );
    await book.markRead(
      (await store.byUuid('done'))!,
      IntervalSet.range(index.idOf(78, 1), 6236),
    );
    await book.create(
      old.Khatmah(
        uuid: 'wird',
        title: 'سورة الملك',
        kind: old.KhatmahKind.dailyWird,
        pacing: old.PacingMode.openEnded,
        rangeStart: index.idOf(67, 1),
        rangeEnd: index.idOf(67, 30),
        startDate: day1.add(5),
        dailyWeight: 1,
        autoRestart: true,
        counting: old.CountingMode.manual,
        createdAt: now,
      ),
    );
    await book.markRead(
      (await store.byUuid('wird'))!,
      IntervalSet.range(index.idOf(67, 1), index.idOf(67, 30)),
    );
    await book.create(
      old.Khatmah(
        uuid: 'deleted',
        title: 'محذوفة',
        startDate: day1,
        targetDate: day1.add(9),
        counting: old.CountingMode.manual,
        createdAt: now,
      ),
    );
    await book.markRead((await store.byUuid('deleted'))!, pages(1, 2));
    await book.cancel('deleted');

    final khatmahs = await store.khatmahs();
    return OldKhatmas._(await dumpRows(db), khatmahs, {
      for (final k in khatmahs) k.uuid: await store.ledger(k, index),
    });
  }

  /// Its rows, as every version since 0.5.0 (schema 5 … 14) has them.
  final Rows rows;

  /// What that version showed of them.
  final List<old.Khatmah> khatmahs;
  final Map<String, old.Ledger> ledgers;
}

/// Everything a khatma (of this version or of 2.0.5) says, but the mushaf
/// mark 2.0.5 does not have.
String describeKhatma(dynamic k) => [
  k.uuid,
  k.title,
  '${k.kind}',
  k.rangeStart,
  k.rangeEnd,
  k.startAt,
  '${k.pacing}',
  '${k.schedule}',
  k.dailyWeight,
  k.startDate,
  k.targetDate,
  k.planFrom,
  '${k.unit}',
  k.restWeekdays,
  '${k.counting}',
  k.isPrimary,
  '${k.status}',
  k.autoRestart,
  k.presetId,
  '${k.aheadChoice}',
  k.recovery?.toJson(),
  k.edition,
  k.reminderTime,
  [for (final p in k.pauses) '${p.from}..${p.to}'],
  k.createdAt,
  k.completedAt,
].join(' | ');

/// What a ledger (of this version or of 2.0.5) adds up to.
String describeLedger(dynamic l) => [
  l.covered,
  (l.coveredWeight as double).toStringAsFixed(6),
  l.frontier,
  l.complete,
  {
    for (final e in (l.dailyWeight as Map).entries)
      '${e.key}': (e.value as double).toStringAsFixed(6),
  },
  l.dailySessions,
  l.dailySeconds,
].join(' | ');
