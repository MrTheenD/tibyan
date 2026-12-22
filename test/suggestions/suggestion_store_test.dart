import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/core/db/user_database.dart';
import 'package:tibyan/features/suggestions/data/suggestion_store.dart';
import 'package:tibyan/features/suggestions/domain/suggestion.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late UserDatabase db;
  late SuggestionStore store;
  var now = DateTime(2026, 12, 10, 9);

  setUp(() {
    now = DateTime(2026, 12, 10, 9);
    db = UserDatabase(NativeDatabase.memory());
    store = SuggestionStore(db, clock: () => now);
  });
  tearDown(() => db.close());

  const s = Suggestion(
    kind: SuggestionKind.wirdPace,
    subject: 'k1:2026-12-10',
    route: '/mushaf?page=3&entry=home',
    score: 1,
  );

  test('«لاحقًا» snoozes 24 h, then 48 h', () async {
    await store.snooze(s);
    var l = (await store.learned())[s.key]!;
    expect(l.snoozeUntil, now.add(const Duration(hours: 24)));
    await store.snooze(s);
    l = (await store.learned())[s.key]!;
    expect(l.snoozeUntil, now.add(const Duration(hours: 48)));
    expect(l.snoozes, 2);
  });

  test('a kind switched off is kept; writes reach the outbox', () async {
    await store.setKindEnabled(SuggestionKind.tafsir, false);
    expect((await store.learned())['kind:tafsir']!.enabled, isFalse);
    final out = await db.select(db.outbox).get();
    expect(out.single.entity, 'suggestion_state');
    expect(out.single.rowUuid, 'kind:tafsir');
  });

  test('feature use counts and keeps its first time', () async {
    await store.noteFeature('tafsir');
    final first = now;
    now = now.add(const Duration(hours: 3));
    await store.noteFeature('tafsir');
    final f = (await store.features())['tafsir']!;
    expect(f.uses, 2);
    expect(f.first, first);
    expect(f.last, now);
  });

  test('clear all removes what was learned, keeps the switches', () async {
    await store.shown(s);
    await store.noteFeature('qibla');
    await store.setKindEnabled(SuggestionKind.adhkar, false);
    await store.clearAll();
    final l = await store.learned();
    expect(l.keys, ['kind:adhkar']);
    expect(await store.features(), isEmpty);
    final deletes = (await db.select(db.outbox).get())
        .where((e) => e.op == 'delete')
        .map((e) => e.rowUuid);
    expect(deletes, containsAll([s.key, 'qibla']));
  });

  test('schema 15 adds the tables to a version 13 database', () async {
    final raw = NativeDatabase.memory(
      setup: (d) {
        d.execute('PRAGMA user_version = 13');
      },
    );
    final old = UserDatabase(raw);
    // A fresh file is created at 15; the upgrade path is guarded, so it
    // also runs on a database that already has the tables.
    expect(old.schemaVersion, 15);
    await old.customSelect('SELECT 1').get();
    final tables =
        (await old
                .customSelect(
                  "SELECT name FROM sqlite_master WHERE type='table'",
                )
                .get())
            .map((r) => r.read<String>('name'));
    expect(
      tables,
      containsAll([
        'suggestion_state',
        'feature_usage',
        // Schema 15: the Tilawa analytics tables.
        'tilawa_sessions',
        'tilawa_mistakes',
        'tilawa_hifz_goals',
      ]),
    );
    await old.close();
  });
}
