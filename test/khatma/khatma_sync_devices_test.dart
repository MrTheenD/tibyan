import 'dart:math';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/core/db/user_database.dart';
import 'package:tibyan/core/sync/cloud/cloud_store.dart';
import 'package:tibyan/core/sync/cloud/cloud_sync_engine.dart';
import 'package:tibyan/core/sync/cloud/sync_records.dart';
import 'package:tibyan/features/khatma/data/khatmah_book.dart';
import 'package:tibyan/features/khatma/data/khatmah_store.dart';
import 'package:tibyan/features/khatma/domain/day.dart';
import 'package:tibyan/features/khatma/domain/interval_set.dart';
import 'package:tibyan/features/khatma/domain/khatmah.dart';
import 'package:tibyan/features/khatma/domain/quran_index.dart';

import 'support.dart';
import 'v2_0_5/khatmah.dart' as old;
import 'v2_0_5/khatmah_book.dart' as old;
import 'v2_0_5/khatmah_store.dart' as old;

/// The time all the devices share; it moves with every action.
class _Clock {
  DateTime now = DateTime(2026, 10, 1, 9);
  void tick([Duration by = const Duration(minutes: 7)]) => now = now.add(by);
}

/// A device: its database, the khatma code of its version and its sync.
/// The sync engine is the same in both: this version does not change it.
class _Device {
  _Device(
    this.id,
    this.cloud,
    this.clock,
    this.index, {
    this.version205 = false,
  }) {
    var n = 0;
    String uuid() => '$id-${++n}';
    book = version205
        ? old.KhatmahBook(
            store: old.KhatmahStore(db),
            index: index,
            clock: () => clock.now,
            newUuid: uuid,
          )
        : KhatmahBook(
            store: KhatmahStore(db),
            index: index,
            clock: () => clock.now,
            newUuid: uuid,
          );
    engine = CloudSyncEngine(
      db: db,
      prefs: MapSyncPrefs(),
      store: cloud,
      deviceId: id,
      clock: () => clock.now,
    );
    addTearDown(db.close);
  }

  final String id;
  final MemoryCloudStore cloud;
  final _Clock clock;
  final QuranIndex index;
  final bool version205;
  final db = UserDatabase(NativeDatabase.memory());

  /// [KhatmahBook] of either version: the same methods.
  late final dynamic book;
  late final CloudSyncEngine engine;
  int _sessions = 0;

  /// The rows are stamped with the real clock: the shared one instead.
  Future<void> _stamp() async {
    for (final t in khatmaTables) {
      await db.customStatement(
        'UPDATE "$t" SET updated_at = ? WHERE updated_at > ?',
        [
          clock.now.millisecondsSinceEpoch ~/ 1000,
          DateTime(2026, 12).millisecondsSinceEpoch ~/ 1000,
        ],
      );
    }
  }

  /// Something done on this device.
  Future<T> act<T>(Future<T> Function() f) async {
    clock.tick();
    final r = await f();
    await _stamp();
    return r;
  }

  /// A sync, and what the app does after one that changed the khatmas.
  Future<int> sync() async {
    clock.tick();
    final report = await engine.sync();
    if (report.changedEntities.any(khatmaEntities.contains)) await start();
    return report.applied;
  }

  Future<void> start() => act(
    () async => book.prepare((String e) => index.hafsPages(e)) as Future<void>,
  );

  Future<void> make(
    String uuid, {
    String? title,
    bool primary = false,
    String edition = 'madina1441',
    bool own = false,
    int from = 1,
    int to = 6236,
    bool autoRestart = false,
    CountingMode? counting,
  }) => act(() async {
    final day = Day.of(clock.now);
    final mode =
        (counting ?? (primary ? CountingMode.auto : CountingMode.ask)).name;
    if (version205) {
      await book.create(
        old.Khatmah(
          uuid: uuid,
          title: title ?? uuid,
          rangeStart: from,
          rangeEnd: to,
          startDate: day,
          targetDate: day.add(29),
          dailyWeight: 20,
          isPrimary: primary,
          edition: edition,
          autoRestart: autoRestart,
          counting: old.CountingMode.values.byName(mode),
          createdAt: clock.now,
        ),
      );
    } else {
      await book.create(
        Khatmah(
          uuid: uuid,
          title: title ?? uuid,
          rangeStart: from,
          rangeEnd: to,
          startDate: day,
          targetDate: day.add(29),
          dailyWeight: 20,
          isPrimary: primary,
          edition: edition,
          editionOwn: own,
          autoRestart: autoRestart,
          counting: CountingMode.values.byName(mode),
          createdAt: clock.now,
        ),
      );
    }
  });

  Future<String> read(int from, int to) async {
    final session = 's-$id-${++_sessions}';
    await act(
      () async => book.record(
        session: session,
        verses: IntervalSet.range(from, to),
        at: clock.now,
      ) as Future<Object?>,
    );
    return session;
  }

  Future<void> mark(String uuid, int from, int to) => act(
    () async => book.markRead(
      await book.store.byUuid(uuid),
      IntervalSet.range(from, to),
    ) as Future<Object?>,
  );

  /// The answer to its own sessions that wait: the other device's are
  /// answered there.
  Future<void> answer({required bool yes}) => act(() async {
    for (final p in await book.pending() as List) {
      if (!(p.sessionUuid as String).startsWith('s-$id-')) continue;
      await (yes ? book.accept(p) : book.decline(p));
    }
  });

  Future<void> rename(String uuid, String title) => act(
    () async =>
        book.edit((await book.store.byUuid(uuid)).copyWith(title: title))
            as Future<void>,
  );

  Future<void> primary(String uuid) =>
      act(() async => book.setPrimary(uuid) as Future<void>);
  Future<void> pause(String uuid) =>
      act(() async => book.pause(uuid) as Future<void>);
  Future<void> resume(String uuid) =>
      act(() async => book.resume(uuid) as Future<void>);
  Future<void> delete(String uuid) =>
      act(() async => book.cancel(uuid) as Future<void>);

  /// Its khatmas, by uuid.
  Future<Map<String, dynamic>> khatmahs() async => {
    for (final k in await book.store.khatmahs() as List) k.uuid as String: k,
  };

  Future<IntervalSet> covered(String uuid) async =>
      (await book.ledger(await book.store.byUuid(uuid))).covered as IntervalSet;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late QuranIndex index;
  late MemoryCloudStore cloud;
  late _Clock clock;
  setUpAll(() async => index = await realIndex());
  setUp(() {
    cloud = MemoryCloudStore();
    clock = _Clock();
  });

  _Device device(String id, {bool version205 = false}) =>
      _Device(id, cloud, clock, index, version205: version205);

  /// Syncs every device until none has anything new. Two that kept
  /// changing each other's khatmas would never get there.
  Future<void> settle(List<_Device> devices) async {
    // Two quiet rounds: in the first, the last one to write only sends it.
    var quiet = 0;
    for (var round = 0; round < 10; round++) {
      var applied = 0;
      for (final d in devices) {
        applied += await d.sync();
      }
      quiet = applied == 0 ? quiet + 1 : 0;
      if (quiet == 2) {
        final first = await dumpRows(devices.first.db);
        for (final d in devices.skip(1)) {
          expect(await dumpRows(d.db), first, reason: d.id);
        }
        return;
      }
    }
    fail('the devices never agree');
  }

  for (final newFirst in [true, false]) {
    final who = newFirst ? 'new → old' : 'old → new';
    test('$who: three khatmas made on one reach the other whole; reading, '
        'renaming, pausing and deleting there come back', () async {
      final a = device('a', version205: !newFirst);
      final b = device('b', version205: newFirst);
      await a.make('one', primary: true, edition: 'madina1405');
      await a.make('two', edition: 'shamarly', own: true);
      await a.make('three', edition: 'warsh', own: true);
      await a.read(1, 100);
      await a.answer(yes: true);
      await a.mark('three', 500, 700);
      await settle([a, b]);
      final there = await b.khatmahs();
      expect(there.keys, unorderedEquals(['one', 'two', 'three']));
      expect(there['two'].edition, 'shamarly');
      expect(there['one'].isPrimary, isTrue);
      expect(await b.covered('one'), IntervalSet.range(1, 100));
      expect(await b.covered('two'), IntervalSet.range(1, 100));
      expect(
        await b.covered('three'),
        IntervalSet([(from: 1, to: 100), (from: 500, to: 700)]),
      );

      await b.read(101, 150);
      await b.rename('two', 'اسم جديد');
      await b.pause('three');
      await settle([a, b]);
      final back = await a.khatmahs();
      expect(back['two'].title, 'اسم جديد');
      expect(back['one'].title, 'one');
      expect('${back['three'].status}', contains('paused'));
      expect(await a.covered('one'), IntervalSet.range(1, 150));
      // Only the primary one counted the reading there.
      expect(await a.covered('two'), IntervalSet.range(1, 100));

      await b.delete('one');
      await settle([a, b]);
      expect((await a.khatmahs()).keys, unorderedEquals(['two', 'three']));
      expect(await a.covered('two'), IntervalSet.range(1, 100));
    });

    test('$who: both read, offline, parts of the same khatmas: the reading '
        'of each is kept', () async {
      final a = device('a', version205: !newFirst);
      final b = device('b', version205: newFirst);
      await a.make('k', primary: true);
      await a.make('other');
      await settle([a, b]);
      await a.read(1, 50);
      await b.read(40, 90);
      await a.mark('other', 6000, 6100);
      await b.mark('other', 6200, 6236);
      await b.read(300, 320);
      await a.read(400, 410);
      await settle([a, b]);
      for (final d in [a, b]) {
        expect(
          await d.covered('k'),
          IntervalSet([
            (from: 1, to: 90),
            (from: 300, to: 320),
            (from: 400, to: 410),
          ]),
        );
        expect(
          await d.covered('other'),
          IntervalSet([(from: 6000, to: 6100), (from: 6200, to: 6236)]),
        );
      }
    });

    test('$who: each made its first khatma offline: both are there, one is '
        'the primary one', () async {
      final a = device('a', version205: !newFirst);
      final b = device('b', version205: newFirst);
      await a.make('from-a', primary: true);
      await a.read(1, 20);
      await b.make('from-b', primary: true);
      await b.read(700, 720);
      await settle([a, b]);
      for (final d in [a, b]) {
        final k = await d.khatmahs();
        expect(k.keys, unorderedEquals(['from-a', 'from-b']));
        expect(k['from-a'].isPrimary, isTrue);
        expect(k['from-b'].isPrimary, isFalse);
        expect(await d.covered('from-a'), IntervalSet.range(1, 20));
        expect(await d.covered('from-b'), IntervalSet.range(700, 720));
      }
    });

    test('$who: paused, then resumed, on one while the other changes its '
        'name: paused, then not, on both', () async {
      final a = device('a', version205: !newFirst);
      final b = device('b', version205: newFirst);
      await a.make('k', primary: true);
      await a.make('other');
      await a.pause('other');
      await settle([a, b]);
      for (final (paused, act) in [(true, a.pause), (false, a.resume)]) {
        await act('k');
        await b.rename('k', 'اسم $paused');
        await settle([a, b]);
        for (final d in [a, b]) {
          final k = (await d.khatmahs())['k'];
          expect(k.title, 'اسم $paused');
          expect('${k.status}', contains(paused ? 'paused' : 'active'));
          expect(
            k.pauses.where((p) => p.to == null),
            hasLength(paused ? 1 : 0),
          );
          expect('${(await d.khatmahs())['other'].status}', contains('paused'));
        }
        clock.tick(const Duration(days: 3));
      }
    });

    test('$who: paused on both, a day apart: resumed on both, for the days '
        'since the first', () async {
      final a = device('a', version205: !newFirst);
      final b = device('b', version205: newFirst);
      final n = newFirst ? a : b;
      await a.make('k', primary: true);
      await settle([a, b]);
      final target = (await n.khatmahs())['k'].targetDate as Day;
      await a.pause('k');
      clock.tick(const Duration(days: 1));
      await b.pause('k');
      clock.tick(const Duration(days: 4));
      await settle([a, b]);
      await n.resume('k');
      await settle([a, b]);
      for (final d in [a, b]) {
        final k = (await d.khatmahs())['k'];
        expect('${k.status}', contains('active'));
        expect(k.pauses.every((p) => p.to != null), isTrue);
        expect(k.targetDate, target.add(5));
      }
    });

    test('$who: completed on one, renamed on the other after: completed, '
        'and started again once', () async {
      final a = device('a', version205: !newFirst);
      final b = device('b', version205: newFirst);
      await a.make('k', primary: true, title: 'ورد', autoRestart: true);
      await a.make('other');
      await a.read(1, 6000);
      await settle([a, b]);
      await a.read(6001, 6236);
      expect('${(await a.khatmahs())['k'].status}', contains('completed'));
      await b.rename('k', 'اسم');
      await settle([a, b]);
      await settle([a, b]);
      for (final d in [a, b]) {
        final all = await d.khatmahs();
        expect('${all['k'].status}', contains('completed'), reason: d.id);
        expect(all, hasLength(3), reason: d.id);
        expect(await d.covered('k'), IntervalSet.range(1, 6236));
        expect(all.values.where((k) => k.isPrimary as bool), hasLength(1));
      }
    });
  }

  test('its own mushaf survives a device of the version before that '
      'edits it, and reaches a third', () async {
    final a = device('a');
    final o = device('old', version205: true);
    await a.make('k', primary: true, edition: 'warsh', own: true);
    await a.make('follows', edition: 'warsh');
    await settle([a, o]);
    await o.rename('k', 'بعد');
    await o.primary('follows');
    await o.pause('k');
    await settle([a, o]);
    final c = device('c');
    await settle([a, o, c]);
    for (final d in [a, c]) {
      final k = await d.khatmahs();
      expect((k['k'].title, k['k'].edition), ('بعد', 'warsh'));
      expect(k['k'].editionOwn, isTrue, reason: d.id);
      expect(k['follows'].editionOwn, isFalse);
      expect(k['follows'].isPrimary, isTrue);
    }
  });

  test('two devices of this version complete the same khatma offline: one '
      'is started in its place, not two', () async {
    final a = device('a'), b = device('b');
    await a.make('k', primary: true, autoRestart: true);
    await a.read(1, 6230);
    await settle([a, b]);
    await a.read(6231, 6236);
    await b.read(6231, 6236);
    await settle([a, b]);
    for (final d in [a, b]) {
      final open = (await d.khatmahs()).values.where((k) => k.isOpen as bool);
      expect(open, hasLength(1));
      expect(await d.khatmahs(), hasLength(2));
    }
  });

  test('each read a part, and the whole is only complete together: '
      'completed on both', () async {
    final a = device('a'), b = device('b');
    await a.make('k', primary: true);
    await a.make('next');
    await settle([a, b]);
    await a.read(1, 3000);
    await b.read(3001, 6236);
    await settle([a, b]);
    for (final d in [a, b]) {
      final k = await d.khatmahs();
      expect('${k['k'].status}', contains('completed'));
      expect(k['k'].completedAt, isNotNull);
      expect(k['next'].isPrimary, isTrue);
    }
  });

  test('the same session answered on both: one record; two of the version '
      'before are both written, and undone together', () async {
    final a = device('a'), b = device('b');
    await a.make('k', primary: true);
    await a.make('ask');
    final session = await a.read(1, 30);
    await settle([a, b]);
    Future<void> accept(_Device d) => d.act(() async {
      await d.book.accept((await d.book.pending() as List).single);
    });
    await accept(a);
    await accept(b);
    await settle([a, b]);
    Future<List<Map<String, Object?>>> credits(_Device d) async => [
      for (final r in (await dumpRows(d.db))['session_attribution']!)
        if (r['khatma_uuid'] == 'ask') r,
    ];
    expect(await credits(a), hasLength(1));

    // As two devices of 2.0.5 leave it.
    await a.db.customStatement(
      'INSERT INTO session_attribution (uuid, updated_at, session_uuid, '
      'khatma_uuid, ranges, new_weight, decided_by, undone, day, at) SELECT '
      "'twin', updated_at, session_uuid, khatma_uuid, ranges, new_weight, "
      "decided_by, undone, day, at FROM session_attribution WHERE "
      "khatma_uuid = 'ask'",
    );
    expect(await a.covered('ask'), IntervalSet.range(1, 30));
    await a.act(() async => a.book.undo(session, 'ask') as Future<void>);
    expect(await a.covered('ask'), IntervalSet.empty);
    await settle([a, b]);
    expect(await credits(b), hasLength(2));
    expect(await b.covered('ask'), IntervalSet.empty);
    expect(await b.covered('k'), IntervalSet.range(1, 30));
  });

  // Anything, in any order, on devices that sync now and then.
  for (final (name, versions) in [
    ('new and old', [false, true]),
    ('new and new', [false, false]),
    ('new, old and new', [false, true, false]),
  ]) {
    test('$name: whatever is done offline, no khatma or reading is lost and '
        'the devices agree', () async {
      for (var seed = 0; seed < 12; seed++) {
        final r = Random(seed);
        cloud = MemoryCloudStore();
        clock = _Clock();
        final devices = [
          for (final (i, v) in versions.indexed) device('d$i', version205: v),
        ];
        final made = <String>{};
        // The last version of each khatma's row, by when it was written.
        final last = <String, (DateTime, Map<String, Object?>)>{};
        // The reading counted on any device: none may be lost.
        final counted = <String, IntervalSet>{};
        Future<void> watch(_Device d, Future<void> Function() f) async {
          Future<Map<String, Map<String, Object?>>> rows() async => {
            for (final row in (await dumpRows(
              d.db,
              tables: ['khatma'],
              without: {'updated_at'},
            ))['khatma']!)
              row['uuid']! as String: row,
          };
          final before = await rows();
          await f();
          for (final MapEntry(key: uuid, value: row)
              in (await rows()).entries) {
            if ('${before[uuid]}' == '$row') continue;
            made.add(uuid);
            last[uuid] = (clock.now, row);
          }
          for (final uuid in (await d.khatmahs()).keys) {
            counted[uuid] = (counted[uuid] ?? IntervalSet.empty).union(
              await d.covered(uuid),
            );
          }
        }

        Future<void> sync(_Device d) async {
          clock.tick();
          final report = await d.engine.sync();
          if (report.changedEntities.any(khatmaEntities.contains)) {
            await watch(d, d.start);
          }
        }

        for (var step = 0; step < 45; step++) {
          final d = devices[r.nextInt(devices.length)];
          final all = await d.khatmahs();
          final open = [
            for (final k in all.values)
              if (k.isOpen as bool) k.uuid as String,
          ];
          final some = open.isEmpty ? null : open[r.nextInt(open.length)];
          final from = r.nextInt(6100) + 1;
          final to = from + r.nextInt(130);
          switch (r.nextInt(14)) {
            case 0 || 1:
              await sync(d);
            case 2 || 3 || 4:
              await watch(d, () => d.read(from, to));
            case 5:
              await watch(d, () => d.answer(yes: r.nextBool()));
            case 6 || 7 when open.length < 6:
              await watch(
                d,
                () => d.make(
                  'k$seed-$step',
                  primary: r.nextInt(3) == 0,
                  edition: ['shamarly', 'warsh', 'madina1405'][r.nextInt(3)],
                  own: r.nextBool(),
                  counting: r.nextInt(4) == 0 ? CountingMode.wirdConfirm : null,
                ),
              );
            case 8 when some != null:
              await watch(d, () => d.rename(some, 'اسم $step'));
            case 9 when some != null:
              await watch(d, () => d.primary(some));
            case 10 when some != null:
              await watch(d, () => d.mark(some, from, to));
            case 11 when some != null:
              await watch(
                d,
                () => '${all[some].status}'.contains('paused')
                    ? d.resume(some)
                    : d.pause(some),
              );
            case 12 when some != null && r.nextInt(3) == 0:
              await watch(d, () => d.mark(some, 1, 6236));
            case 13 when some != null && r.nextInt(3) == 0:
              await watch(d, () => d.delete(some));
          }
        }
        // Two quiet rounds, as in [settle].
        var quiet = 0;
        for (var round = 0; quiet < 2; round++) {
          expect(round, lessThan(10), reason: 'seed $seed never settles');
          final before = [for (final d in devices) await dumpRows(d.db)];
          for (final d in devices) {
            await sync(d);
          }
          final after = [for (final d in devices) await dumpRows(d.db)];
          quiet = '$before' == '$after' ? quiet + 1 : 0;
        }

        final rows = [for (final d in devices) await dumpRows(d.db)];
        for (final other in rows.skip(1)) {
          expect(other, rows.first, reason: 'seed $seed');
        }
        final khatmas = {
          for (final row in rows.first['khatma']!) row['uuid']! as String: row,
        };
        expect(khatmas.keys.toSet(), made, reason: 'seed $seed');
        for (final MapEntry(key: uuid, value: (_, row)) in last.entries) {
          expect(
            {...khatmas[uuid]!}..remove('updated_at'),
            row,
            reason: 'seed $seed: $uuid as last written',
          );
        }
        for (final d in devices) {
          final now = await d.khatmahs();
          for (final uuid in now.keys) {
            final want = counted[uuid]!;
            expect(await d.covered(uuid), want, reason: 'seed $seed $uuid');
          }
          final open = now.values.where((k) => k.isOpen as bool);
          expect(
            open.where((k) => k.isPrimary as bool),
            hasLength(open.isEmpty ? 0 : 1),
            reason: 'seed $seed',
          );
        }
      }
    }, timeout: const Timeout(Duration(minutes: 5)));
  }
}
