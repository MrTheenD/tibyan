import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' show Database;
import 'package:tibyan/core/backup/backup.dart';
import 'package:tibyan/core/db/user_database.dart';
import 'package:tibyan/core/settings/app_settings.dart';
import 'package:tibyan/features/khatma/data/khatma_repository.dart';
import 'package:tibyan/features/khatma/data/khatmah_book.dart';
import 'package:tibyan/features/khatma/data/khatmah_store.dart';
import 'package:tibyan/features/khatma/domain/day.dart';
import 'package:tibyan/features/khatma/domain/interval_set.dart';
import 'package:tibyan/features/khatma/domain/khatmah.dart';
import 'package:tibyan/features/khatma/domain/planner.dart';
import 'package:tibyan/features/khatma/domain/quran_index.dart';
import 'package:tibyan/features/khatma/khatma_providers.dart';

import 'old_khatmas.dart';
import 'support.dart';

int _secs(DateTime t) => t.millisecondsSinceEpoch ~/ 1000;

/// The khatmas of versions 3 and 4 (the page log): being read, with its
/// pace counted again from a later day, completed in another edition, by a
/// juz and a hizb a day, deleted, and one with nothing read.
Rows legacyRows() {
  final t = _secs(DateTime(2026, 10, 1, 9));
  var log = 0;
  Map<String, Object?> khatma(
    int n,
    String uuid,
    String edition, {
    String start = '2026-10-01',
    String target = '2026-10-30',
    int? completed,
    int? deleted,
    double? portion,
    String unit = 'page',
    String? rebased,
  }) => {
    'uuid': uuid,
    'updated_at': t,
    'deleted_at': deleted,
    'title': 'ختمة $n',
    'edition': edition,
    'unit': unit,
    'start_date': start,
    'target_date': target,
    'daily_portion': portion,
    'reminder_time': 480 + n,
    'rebased_on': rebased,
    'completed_at': completed,
    'created_at': t + n,
  };
  Map<String, Object?> read(String khatma, String date, int from, int to) => {
    'uuid': 'log-${++log}',
    'updated_at': t,
    'deleted_at': null,
    'khatma_uuid': khatma,
    'date': date,
    'from_page': from,
    'to_page': to,
  };
  return {
    'khatma': [
      khatma(1, 'l-empty', 'madina1405'),
      khatma(2, 'l-done', 'shamarly', completed: t, portion: 1, unit: 'juz'),
      khatma(3, 'l-deleted', 'madina1441', deleted: t),
      khatma(4, 'l-hizb', 'madina1405', portion: 2, unit: 'hizb'),
      khatma(5, 'l-reading', 'madina1441', rebased: '2026-10-03'),
    ],
    'khatma_log': [
      read('l-done', '2026-09-01', 2, 40),
      read('l-done', '2026-09-02', 41, 522),
      read('l-deleted', '2026-09-02', 1, 5),
      read('l-hizb', '2026-10-01', 1, 20),
      read('l-hizb', '2026-10-01', 15, 30),
      read('l-reading', '2026-10-01', 1, 20),
      read('l-reading', '2026-10-02', 21, 35),
      read('l-reading', '2026-10-03', 36, 38),
      read('l-reading', '2026-10-03', 50, 51),
    ],
    'reading_session': [
      {
        'uuid': 's-old',
        'updated_at': t,
        'started_at': t,
        'ended_at': t + 600,
        'pages': 5,
        'mode': 'page',
        'edition': 'madina1441',
      },
    ],
  };
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late QuranIndex index;
  late OldKhatmas old;
  setUpAll(() async {
    index = await realIndex();
    old = await OldKhatmas.write(index);
  });

  /// The database as [version] left it on a device, holding [rows].
  void Function(Database raw) at(int version, List<Rows> rows) => (raw) {
    if (raw.userVersion != 0) return;
    userDbSchema(version).forEach(raw.execute);
    insertRows(raw, {
      'bookmark_sets': [
        {
          'name': 'فاصل',
          'color': 1,
          'surah': 2,
          'ayah': 5,
          'page': 3,
          'updated_at': 1790000000,
          if (version >= 8) 'uuid': 'fasil',
        },
      ],
    });
    for (final r in rows) {
      insertRows(raw, r);
    }
    raw.userVersion = version;
  };

  KhatmahBook bookOf(UserDatabase db) => KhatmahBook(
    store: KhatmahStore(db),
    index: index,
    clock: () => DateTime(2026, 10, 20, 9),
  );
  Future<void> prepare(UserDatabase db) =>
      bookOf(db).prepare((e) => index.hafsPages(e));

  /// Every khatma shows: its state and the coming days are worked out.
  Future<void> showsAll(UserDatabase db) async {
    final book = bookOf(db);
    for (final k in await book.store.khatmahs()) {
      final s = (await statusOf(
        book,
        book.today,
        MushafEdition.madina1441,
        index.madina1441,
        khatmah: k,
      ))!;
      expect(s.total, greaterThan(0), reason: k.uuid);
      expect(s.fraction, inInclusiveRange(0, 1), reason: k.uuid);
      expect(() => (s.todayPortion, s.nextPage, s.target), returnsNormally);
      if (k.isActive && !s.complete) {
        book.planner.upcoming(
          k,
          s.ledger,
          book.today,
          Snapper(index, index.madina1441, quarters: true),
          count: 3,
        );
      }
    }
  }

  for (var v = 5; v <= 14; v++) {
    test('from schema $v (0.5.0 to 2.0.5): every khatma, its progress and '
        'its history as that version showed them, no row rewritten', () async {
      final db = UserDatabase(NativeDatabase.memory(setup: at(v, [old.rows])));
      addTearDown(db.close);
      expect(await dumpRows(db), old.rows);
      await prepare(db);
      expect(await dumpRows(db), old.rows);
      expect(await db.select(db.outbox).get(), isEmpty);
      final store = KhatmahStore(db);
      final now = await store.khatmahs();
      // Those made in the same second may come in another order here: the
      // rows were not written in it.
      expect(
        now.map(describeKhatma),
        unorderedEquals(old.khatmahs.map(describeKhatma)),
      );
      // Its mushaf stays the one open, as it was.
      expect(now.any((k) => k.editionOwn), isFalse);
      for (final k in now) {
        final l = await store.ledger(k, index);
        expect(describeLedger(l), describeLedger(old.ledgers[k.uuid]));
        final cache = (await store.cachedCoverage(k.uuid))!;
        expect(cache.ranges, l.covered.toJson());
      }
      expect(
        {for (final k in now) k.status},
        {KhatmahStatus.active, KhatmahStatus.paused, KhatmahStatus.completed},
      );
      await showsAll(db);
    });
  }

  for (var v = 1; v <= 14; v++) {
    test('from schema $v with no khatma: none, and one can be made', () async {
      final db = UserDatabase(NativeDatabase.memory(setup: at(v, const [])));
      addTearDown(db.close);
      await prepare(db);
      final book = bookOf(db);
      expect(await book.store.khatmahs(), isEmpty);
      final k = await book.create(
        Khatmah(uuid: 'n', title: 'n', startDate: Day(2026, 10, 20)),
      );
      expect((await book.primary())!.uuid, k.uuid);
      expect(await db.select(db.bookmarkSets).get(), hasLength(1));
    });
  }

  for (var v = 3; v <= 14; v++) {
    test('the page log of versions 3 and 4, in a database of schema $v: the '
        'same pages read, the log kept', () async {
      final legacy = legacyRows();
      final db = UserDatabase(
        NativeDatabase.memory(setup: at(v, [legacy, if (v >= 5) old.rows])),
      );
      addTearDown(db.close);
      if (v >= 5) {
        // As the step to v5 leaves them until the verses are at hand.
        await db.customStatement(
          "UPDATE khatma SET status = CASE WHEN deleted_at IS NOT NULL THEN "
          "'cancelled' WHEN completed_at IS NOT NULL THEN 'completed' ELSE "
          "'active' END WHERE range_start IS NULL",
        );
      }
      final logs = (await dumpRows(db))['khatma_log'];
      final repo = KhatmaRepository(db);
      final read = {
        for (final r in legacy['khatma']!)
          r['uuid']! as String: readPages(await repo.logs('${r['uuid']}')),
      };
      await prepare(db);
      final store = KhatmahStore(db);
      for (final r in legacy['khatma']!) {
        final uuid = r['uuid']! as String;
        final row = (await store.row(uuid))!;
        final k = KhatmahStore.toKhatmah(row, const []);
        expect(row.rangeStart, 1, reason: uuid);
        expect((k.title, k.edition), (r['title'], r['edition']));
        expect(k.reminderTime, r['reminder_time']);
        expect(k.startDate.key, r['start_date']);
        expect(k.targetDate!.key, r['target_date']);
        final pages = index.hafsPages(row.edition)!;
        final l = await store.ledger(k, index);
        expect(pages.readPages(l.covered), read[uuid], reason: uuid);
      }
      final open = await store.khatmahs(open: true);
      expect({
        for (final k in open) k.uuid,
      }, containsAll(['l-empty', 'l-hizb', 'l-reading']));
      expect(open.where((k) => k.isPrimary), hasLength(1));
      expect((await store.byUuid('l-done'))!.status, KhatmahStatus.completed);
      expect((await dumpRows(db))['khatma_log'], logs);
      final once = await dumpRows(db);
      await prepare(db);
      expect(await dumpRows(db), once, reason: 'a second run changes nothing');
      await showsAll(db);
    });
  }

  test('a backup file of versions 3 and 4, restored beside the khatmas of '
      'this one: each with its state and pages', () async {
    final legacy = legacyRows();
    // Marked completed with pages of it never logged.
    legacy['khatma']!.add({...legacy['khatma']![1], 'uuid': 'l-done-early'});
    final file = jsonEncode({
      'app': Backup.app,
      'format': 1,
      'schema': 4,
      'createdAt': '2026-10-05T00:00:00Z',
      'tables': legacy,
    });
    final db = UserDatabase(NativeDatabase.memory(setup: at(14, [old.rows])));
    addTearDown(db.close);
    await prepare(db);
    final before = {
      for (final k in await KhatmahStore(db).khatmahs()) k.uuid: k,
    };
    final done = await Backup(db).import(file);
    expect(done.added, legacy.values.fold(0, (n, rows) => n + rows.length));
    await prepare(db);
    final store = KhatmahStore(db);
    final now = {for (final k in await store.khatmahs()) k.uuid: k};
    for (final o in before.values) {
      expect(describeKhatma(now[o.uuid]!), describeKhatma(o));
      expect(
        describeLedger(await store.ledger(now[o.uuid]!, index)),
        describeLedger(old.ledgers[o.uuid]),
      );
    }
    expect(now.keys, containsAll(['l-empty', 'l-hizb', 'l-reading']));
    expect(now.keys, isNot(contains('l-deleted')));
    expect(now['l-done']!.status, KhatmahStatus.completed);
    expect(now['l-done-early']!.status, KhatmahStatus.completed);
    expect(now['l-reading']!.status, KhatmahStatus.active);
    final repo = KhatmaRepository(db);
    for (final uuid in ['l-done', 'l-hizb', 'l-reading']) {
      final pages = index.hafsPages(now[uuid]!.edition)!;
      expect(
        pages.readPages((await store.ledger(now[uuid]!, index)).covered),
        readPages(await repo.logs(uuid)),
        reason: uuid,
      );
    }
    expect(now.values.where((k) => k.isPrimary), hasLength(1));
    // Restored again: nothing twice.
    final once = await dumpRows(db);
    expect((await Backup(db).import(file)).added, 0);
    await prepare(db);
    expect(await dumpRows(db), once);
  });

  group('damaged data', () {
    /// A row of [table] in 2.0.5's data with [bad] values.
    Map<String, Object?> spoil(
      String table,
      String uuid,
      String as,
      Map<String, Object?> bad,
    ) => {
      ...old.rows[table]!.firstWhere((r) => r['uuid'] == uuid),
      'uuid': as,
      ...bad,
    };

    test('one bad row never keeps the others from showing, and is not '
        'rewritten for being read', () async {
      Map<String, Object?> k(String as, Map<String, Object?> bad) =>
          spoil('khatma', 'reading', as, {'is_primary': 0, ...bad});
      final bad = <Map<String, Object?>>[
        k('no-dates', {'start_date': '', 'target_date': 'x'}),
        k('far-dates', {'start_date': '99999-1-1', 'target_date': '0000-0-0'}),
        k('not-a-day', {'start_date': '2026-02-31', 'rebased_on': '2026-13'}),
        k('backwards', {
          'start_date': '2026-10-30',
          'target_date': '2026-10-01',
        }),
        k('outside', {'range_start': -5, 'range_end': 99999, 'start_at': 0}),
        k('inverted', {'range_start': 500, 'range_end': 20, 'start_at': 300}),
        k('no-pace', {'daily_weight': -3.0, 'recovery': '{"from":1'}),
        k('zero-pace', {'daily_weight': 0.0, 'pacing_mode': 'openEnded'}),
        k('no-names', {
          'kind': 'zz',
          'unit': '',
          'status': 'zz',
          'counting_mode': 'zz',
          'pacing_mode': 'zz',
          'schedule_mode': '',
          'edition': '',
          'rest_weekdays': '9,x,,2',
        }),
        k('all-rest', {'rest_weekdays': '1,2,3,4,5,6,7'}),
      ];
      final credit = old.rows['session_attribution']!.firstWhere(
        (r) => r['khatma_uuid'] == 'reading',
      );
      final rows = {
        'khatma': [...old.rows['khatma']!, ...bad],
        'khatma_pause': [
          ...old.rows['khatma_pause']!,
          spoil(
            'khatma_pause',
            '${old.rows['khatma_pause']!.first['uuid']}',
            'p1',
            {'from_day': 'x', 'khatma_uuid': 'reading'},
          ),
          spoil(
            'khatma_pause',
            '${old.rows['khatma_pause']!.first['uuid']}',
            'p2',
            {'to_day': 'x', 'khatma_uuid': 'reading'},
          ),
          spoil(
            'khatma_pause',
            '${old.rows['khatma_pause']!.first['uuid']}',
            'p3',
            {'khatma_uuid': 'nobody'},
          ),
        ],
        'khatma_log': <Map<String, Object?>>[],
        'reading_session': [
          ...old.rows['reading_session']!,
          spoil('reading_session', 'read-0', 's-bad', {'ranges': '[[1,'}),
          spoil('reading_session', 'read-0', 's-out', {
            'ranges': '[[-4,3],[7000,8000],["a",1]]',
          }),
        ],
        'session_attribution': [
          ...old.rows['session_attribution']!,
          {...credit, 'uuid': 'c1', 'session_uuid': 'x1', 'ranges': 'oops'},
          {...credit, 'uuid': 'c2', 'session_uuid': 'x2', 'ranges': '{}'},
          {
            ...credit,
            'uuid': 'c3',
            'session_uuid': 'x3',
            'ranges': '[[-9,0],[6237,9999]]',
          },
          {...credit, 'uuid': 'c4', 'session_uuid': 'x4', 'day': 'x'},
          {...credit, 'uuid': 'c5', 'khatma_uuid': 'nobody'},
        ],
      };
      for (final v in [5, 9, 14]) {
        final db = UserDatabase(NativeDatabase.memory(setup: at(v, [rows])));
        final before = await dumpRows(db);
        await prepare(db);
        expect(await dumpRows(db), before);
        final store = KhatmahStore(db);
        final now = {for (final k in await store.khatmahs()) k.uuid: k};
        expect(now.keys, containsAll([for (final b in bad) b['uuid']]));
        for (final o in old.khatmahs) {
          expect(describeKhatma(now[o.uuid]), describeKhatma(o));
          expect(
            (await store.ledger(now[o.uuid]!, index)).covered,
            old.ledgers[o.uuid]!.covered,
          );
        }
        expect(now['no-dates']!.startDate, Day(2026, 10, 1));
        expect(now['outside']!.rangeEnd, 6236);
        expect(now['inverted']!.rangeStart, 1);
        await showsAll(db);
        // Reading still counts for the one being read.
        await bookOf(db).record(
          session: 'new',
          verses: IntervalSet.range(1000, 1010),
          at: DateTime(2026, 10, 20, 9),
        );
        final l = await store.ledger((await store.byUuid('reading'))!, index);
        expect(l.covered.containsRange(1000, 1010), isTrue);
        await db.close();
      }
    });

    test('a damaged page log: its sound pages are carried over, and the '
        'other khatmas with theirs', () async {
      final legacy = legacyRows();
      final log = legacy['khatma_log']!.first;
      Map<String, Object?> bad(int n, Map<String, Object?> v) => {
        ...log,
        'uuid': 'bad-$n',
        'khatma_uuid': 'l-reading',
        ...v,
      };
      legacy['khatma_log']!.addAll([
        bad(1, {'date': 'x', 'from_page': 60, 'to_page': 61}),
        bad(2, {'date': '2026-10-04', 'from_page': -5, 'to_page': 0}),
        bad(3, {'date': '2026-10-04', 'from_page': 600, 'to_page': 1 << 40}),
        bad(4, {'date': '2026-10-04', 'from_page': 71, 'to_page': 70}),
        bad(5, {'khatma_uuid': 'nobody', 'date': '2026-10-04'}),
      ]);
      legacy['khatma']!.add({
        ...legacy['khatma']!.last,
        'uuid': 'l-bad',
        'start_date': 'x',
        'target_date': '',
        'rebased_on': 'x',
        'daily_portion': -1.0,
        'edition': 'nowhere',
      });
      final db = UserDatabase(NativeDatabase.memory(setup: at(4, [legacy])));
      addTearDown(db.close);
      await bookOf(db)
          .prepare((e) => index.hafsPages(e == 'nowhere' ? 'madina1441' : e));
      final store = KhatmahStore(db);
      final k = (await store.byUuid('l-reading'))!;
      expect(
        index.madina1441.readPages((await store.ledger(k, index)).covered),
        {
          for (var p = 1; p <= 38; p++) p,
          50, 51, 60, 61, 70, 71, 600, 601, 602, 603, 604, //
        },
      );
      expect((await store.row('l-bad'))!.rangeStart, 1);
      expect((await store.row('l-hizb'))!.rangeStart, 1);
      await showsAll(db);
    });
  });

  group('cut short', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('khatma-cut'));
    tearDown(() => dir.deleteSync(recursive: true));

    // The random uuids the step to v8 gives the fawasil are left out.
    Future<Rows> everything(UserDatabase db) async =>
        dumpRows(
          db,
          tables: [for (final t in db.allTables) t.actualTableName]..sort(),
          without: const {'updated_at'},
        ).then((rows) {
          for (final r in rows['bookmark_sets']!) {
            expect(r['uuid'], isNotNull);
            r.remove('uuid');
          }
          return rows..remove('outbox');
        });

    /// Kills the app at every statement of opening a database of schema
    /// [v] and preparing the khatmas, then runs it again to the end.
    Future<int> cutEverywhere(int v, List<Rows> rows) async {
      final whole = UserDatabase(NativeDatabase.memory(setup: at(v, rows)));
      await prepare(whole);
      final want = await everything(whole);
      await whole.close();

      var cut = 0;
      for (; ; cut++) {
        final file = File('${dir.path}/$v-$cut.db');
        final killer = CutShort(cut);
        final db = UserDatabase(
          NativeDatabase(file, setup: at(v, rows)).interceptWith(killer),
        );
        var killed = false;
        try {
          await prepare(db);
        } on Object catch (e) {
          // A khatma that fails is left for the next run: the kill may
          // show as what came after it.
          killed = '$e'.contains('PowerCut');
          expect(killed, isTrue, reason: '$e');
        }
        await db.close();
        final again = UserDatabase(NativeDatabase(file));
        await prepare(again);
        expect(await everything(again), want, reason: 'cut at $cut');
        await again.close();
        file.deleteSync();
        if (!killed) break;
      }
      return cut;
    }

    for (var v = 1; v <= 13; v++) {
      test('the upgrade from schema $v, at every statement', () async {
        final n = await cutEverywhere(v, [if (v >= 5) old.rows]);
        expect(n, greaterThan(20));
      });
    }

    for (final v in [3, 4, 9]) {
      test('carrying the old page log over from schema $v, at every '
          'statement', () async {
        final n = await cutEverywhere(v, [legacyRows()]);
        expect(n, greaterThan(100));
      }, timeout: const Timeout(Duration(minutes: 5)));
    }
  });
}
