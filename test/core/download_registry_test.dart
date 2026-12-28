import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tibyan/core/db/user_database.dart';
import 'package:tibyan/core/downloads/download_registry.dart';
import 'package:tibyan/core/sync/cloud/sync_records.dart';

void main() {
  test('a download on one device is offered on the other, gone when '
      'deleted everywhere', () async {
    SharedPreferences.setMockInitialValues({'sync.deviceId': 'device-b'});
    final prefs = await SharedPreferences.getInstance();
    final dbA = UserDatabase(NativeDatabase.memory());
    final dbB = UserDatabase(NativeDatabase.memory());
    addTearDown(() async {
      await dbA.close();
      await dbB.close();
    });

    final regA = DownloadRegistry(dbA, prefs);
    await regA.note(DownloadKind.pack, 'pages-sousi-v3', title: 'مصحف السوسي');
    await regA.note(DownloadKind.recitation, 'rec-2-18', title: 'الكهف');

    // A's rows travel through sync as device A's, and land on B.
    final recordsA = SyncRecords(dbA, MapSyncPrefs(), deviceId: 'device-a');
    final recordsB = SyncRecords(dbB, MapSyncPrefs(), deviceId: 'device-b');
    final fromA = await recordsA.read('download_item');
    expect(fromA, hasLength(2));
    for (final e in fromA.entries) {
      await recordsB.put('download_item', e.key, e.value.row);
    }

    final regB = DownloadRegistry(dbB, prefs);
    final remote = await regB.remote();
    expect(remote.map((r) => '${r.kind.name}:${r.itemId}').toList(), [
      'pack:pages-sousi-v3',
      'recitation:rec-2-18',
    ]);
    expect(remote.first.title, 'مصحف السوسي');

    // B downloads the pack: no longer offered on B.
    await regB.note(DownloadKind.pack, 'pages-sousi-v3');
    expect((await regB.remote()).map((r) => r.itemId).toList(), ['rec-2-18']);

    // B deletes its copy: the offer comes back (A still has it).
    await regB.remove(DownloadKind.pack, 'pages-sousi-v3');
    expect((await regB.remote()).map((r) => r.itemId).toList(), [
      'pages-sousi-v3',
      'rec-2-18',
    ]);

    // A deletes its copy and syncs the removal: B deletes too, and
    // nothing is offered any more.
    await regA.remove(DownloadKind.pack, 'pages-sousi-v3');
    final afterA = await recordsA.read('download_item');
    expect(afterA.keys, hasLength(1));
  });

  test('rows of this device are not offered back to it', () async {
    SharedPreferences.setMockInitialValues({'sync.deviceId': 'device-b'});
    final prefs = await SharedPreferences.getInstance();
    final db = UserDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final reg = DownloadRegistry(db, prefs);
    await reg.note(DownloadKind.adhan, 'husary');
    expect(await reg.remote(), isEmpty);
  });

  test('an item already on disk is noted once and clears the other '
      'device\'s offer', () async {
    SharedPreferences.setMockInitialValues({'sync.deviceId': 'device-b'});
    final prefs = await SharedPreferences.getInstance();
    final db = UserDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final reg = DownloadRegistry(db, prefs);
    await db
        .into(db.downloadItems)
        .insertOnConflictUpdate(
          DownloadItemsCompanion.insert(
            kind: 'adhan',
            itemId: 'ali_mahmoud',
            title: const Value('ali_mahmoud'),
            device: const Value('device-a'),
          ),
        );
    expect((await reg.remote()).map((r) => r.itemId).toList(), [
      'ali_mahmoud',
    ]);

    await reg.noteIfMissing(DownloadKind.adhan, 'ali_mahmoud');
    expect(await reg.remote(), isEmpty);

    // Already noted: a second call writes nothing and bumps nothing.
    var bumps = 0;
    void listener() => bumps++;
    reg.changes.addListener(listener);
    addTearDown(() => reg.changes.removeListener(listener));
    await reg.noteIfMissing(DownloadKind.adhan, 'ali_mahmoud');
    expect(bumps, 0);
    final local = await (db.select(
      db.downloadItems,
    )..where((t) => t.device.equals(''))).get();
    expect(local, hasLength(1));
  });
}
