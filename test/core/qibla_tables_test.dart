import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/core/db/user_database.dart';
import 'package:tibyan/core/sync/cloud/sync_records.dart';

void main() {
  test('qibla places and rooms are tables that sync by uuid', () async {
    final db = UserDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final names = db.allTables.map((t) => t.actualTableName).toSet();
    expect(names, containsAll(['qibla_place', 'qibla_spot']));
    expect(syncedEntities['qibla_place'], ['uuid']);
    expect(syncedEntities['qibla_spot'], ['uuid']);
    final id = await db
        .into(db.qiblaPlaces)
        .insert(QiblaPlacesCompanion.insert(kind: 'home', name: 'المنزل'));
    final row = await (db.select(
      db.qiblaPlaces,
    )..where((t) => t.id.equals(id))).getSingle();
    expect(row.uuid, hasLength(36));
    expect(row.lat, isNull);
    final spot = await db
        .into(db.qiblaSpots)
        .insert(
          QiblaSpotsCompanion.insert(
            place: row.uuid,
            kind: 'living',
            name: 'غرفة المعيشة',
          ),
        );
    final s = await (db.select(
      db.qiblaSpots,
    )..where((t) => t.id.equals(spot))).getSingle();
    expect(s.mark, '');
    expect(s.photo, '');
  });

  test('an older database gains the tables (schema 15)', () async {
    final db = UserDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          // The schema as version 2 left it.
          raw.execute(
            'CREATE TABLE bookmark_sets (id INTEGER NOT NULL PRIMARY KEY '
            'AUTOINCREMENT, name TEXT NOT NULL, color INTEGER NOT NULL, '
            'surah INTEGER NOT NULL, ayah INTEGER NOT NULL, page INTEGER NOT '
            'NULL, sort_order INTEGER NOT NULL DEFAULT 0, updated_at INTEGER '
            'NOT NULL, kind TEXT NULL)',
          );
          raw.execute(
            'CREATE TABLE reading_positions (id INTEGER NOT NULL DEFAULT 1, '
            'edition TEXT NOT NULL, view TEXT NOT NULL, surah INTEGER NOT '
            'NULL, ayah INTEGER NOT NULL, page INTEGER NOT NULL, updated_at '
            'INTEGER NOT NULL, PRIMARY KEY (id))',
          );
          raw.execute('PRAGMA user_version = 2');
        },
      ),
    );
    addTearDown(db.close);
    expect(db.schemaVersion, 15);
    expect(await db.select(db.qiblaPlaces).get(), isEmpty);
    expect(await db.select(db.qiblaSpots).get(), isEmpty);
    final v = await db.customSelect('PRAGMA user_version').getSingle();
    expect(v.data.values.single, 15);
    expect(await db.select(db.suggestionStates).get(), isEmpty);
    expect(await db.select(db.featureUsages).get(), isEmpty);
    // Schema 15: the Tilawa analytics tables arrive on the same upgrade.
    expect(await db.select(db.tilawaSessions).get(), isEmpty);
    expect(await db.select(db.tilawaMistakes).get(), isEmpty);
  });
}
