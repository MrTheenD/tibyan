import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tibyan/core/db/user_database.dart';
import 'package:tibyan/core/sync/cloud/cloud_store.dart';
import 'package:tibyan/core/sync/cloud/cloud_sync_engine.dart';
import 'package:tibyan/core/sync/cloud/google_drive_store.dart';
import 'package:tibyan/core/sync/cloud/sync_records.dart';

/// A Drive app folder in memory, answering the REST calls the store makes.
class _FakeDrive {
  final files = <String, ({String name, String body})>{};
  var next = 0;
  final seen = <String>[];

  Future<http.Response> handle(http.Request r) async {
    seen.add('${r.method} ${r.url.path}');
    if (r.headers['Authorization'] != 'Bearer good') {
      return http.Response('{}', 401);
    }
    final path = r.url.path;
    if (r.method == 'GET' && path == '/drive/v3/files') {
      expect(r.url.queryParameters['spaces'], 'appDataFolder');
      return http.Response(
        jsonEncode({
          'files': [
            for (final e in files.entries) {'id': e.key, 'name': e.value.name},
          ],
        }),
        200,
      );
    }
    if (r.method == 'GET' && path.startsWith('/drive/v3/files/')) {
      final f = files[path.split('/').last]!;
      return http.Response.bytes(utf8.encode(f.body), 200);
    }
    if (r.method == 'POST' && path == '/upload/drive/v3/files') {
      final text = utf8.decode(r.bodyBytes);
      final parts = text.split('--tibyan-sync-boundary');
      final meta = jsonDecode(
        parts[1].split('\r\n\r\n')[1].trim(),
      ) as Map<String, dynamic>;
      expect(meta['parents'], ['appDataFolder']);
      final body = parts[2].split('\r\n\r\n')[1];
      files['id${next++}'] = (
        name: meta['name'] as String,
        body: body.substring(0, body.length - 2),
      );
      return http.Response('{}', 200);
    }
    if (r.method == 'PATCH' && path.startsWith('/upload/drive/v3/files/')) {
      final id = path.split('/').last;
      files[id] = (name: files[id]!.name, body: utf8.decode(r.bodyBytes));
      return http.Response('{}', 200);
    }
    if (r.method == 'DELETE') {
      files.remove(path.split('/').last);
      return http.Response('', 204);
    }
    return http.Response('?', 400);
  }
}

void main() {
  test('writes, replaces, reads and deletes files in the app folder', () async {
    final drive = _FakeDrive();
    final store = GoogleDriveStore(
      configured: true,
      token: ({required interactive}) async => 'good',
      client: MockClient(drive.handle),
    );
    expect(await store.unavailable(), isNull);
    await store.write('tibyan-sync-a.json', '{"v":1}');
    await store.write('tibyan-sync-a.json', '{"v":2}');
    await store.write('tibyan-sync-b.json', '{"عربي":true}');
    expect(drive.files, hasLength(2));
    expect(await store.readAll(), {
      'tibyan-sync-a.json': '{"v":2}',
      'tibyan-sync-b.json': '{"عربي":true}',
    });
    await store.deleteAll();
    expect(drive.files, isEmpty);
  });

  test('an expired token is dropped and the call made again once', () async {
    final drive = _FakeDrive();
    var token = 'stale';
    final forgotten = <String>[];
    final store = GoogleDriveStore(
      configured: true,
      token: ({required interactive}) async => token,
      forgetToken: (t) async {
        forgotten.add(t);
        token = 'good';
      },
      client: MockClient(drive.handle),
    );
    expect(await store.readAll(), isEmpty);
    expect(forgotten, ['stale']);
  });

  test('a build without the client id, or no account, says why', () async {
    final none = GoogleDriveStore(
      configured: false,
      token: ({required interactive}) async => 'good',
    );
    expect(await none.unavailable(), CloudUnavailable.notInThisBuild);
    expect(await none.connect(), isFalse);
    final signedOut = GoogleDriveStore(
      configured: true,
      token: ({required interactive}) async => interactive ? 'good' : null,
    );
    expect(await signedOut.unavailable(), CloudUnavailable.noAccount);
    expect(await signedOut.connect(), isTrue);
  });

  test('no Google Play services (a Huawei phone): never signs in', () async {
    var asked = false;
    final store = GoogleDriveStore(
      configured: true,
      token: ({required interactive}) async {
        asked = true;
        return 'good';
      },
      services: () async => false,
    );
    expect(await store.unavailable(), CloudUnavailable.noGoogleServices);
    expect(await store.connect(), isFalse);
    expect(asked, isFalse);
  });

  test(
    'a Mac and an Android phone on one Google account share the folder',
    () async {
      // Both OAuth clients (Apple and Android) end up with their own token
      // for the same Google account: they read and write the same app folder.
      final drive = _FakeDrive();
      final client = MockClient(drive.handle);
      final macStore = GoogleDriveStore(
        configured: true,
        token: ({required interactive}) async => 'good',
        client: client,
      );
      final phoneStore = GoogleDriveStore(
        configured: true,
        token: ({required interactive}) async => 'good',
        client: client,
      );
      final macDb = UserDatabase(NativeDatabase.memory());
      final phoneDb = UserDatabase(NativeDatabase.memory());
      addTearDown(() async {
        await macDb.close();
        await phoneDb.close();
      });
      final mac = CloudSyncEngine(
        db: macDb,
        prefs: MapSyncPrefs(),
        store: macStore,
        deviceId: 'mac',
      );
      final phone = CloudSyncEngine(
        db: phoneDb,
        prefs: MapSyncPrefs(),
        store: phoneStore,
        deviceId: 'phone',
      );
      await macDb.addBookmarkSet(
        name: 'من الماك',
        color: 2,
        surah: 2,
        ayah: 255,
        page: 42,
      );
      await mac.sync();
      await phone.sync();
      await phoneDb.addBookmarkSet(
        name: 'من الأندرويد',
        color: 3,
        surah: 36,
        ayah: 1,
        page: 440,
      );
      await phone.sync();
      await mac.sync();
      // Each device keeps its own file; both hold both bookmarks.
      expect(drive.files, hasLength(2));
      final onMac = (await macDb.select(macDb.bookmarkSets).get())
          .map((r) => r.name)
          .toSet();
      final onPhone = (await phoneDb.select(phoneDb.bookmarkSets).get())
          .map((r) => r.name)
          .toSet();
      expect(onMac, {'من الماك', 'من الأندرويد'});
      expect(onPhone, {'من الماك', 'من الأندرويد'});
    },
  );

  test(
    'offline: a failed sync keeps the device data, and it syncs later',
    () async {
      final drive = _FakeDrive();
      var online = false;
      final store = GoogleDriveStore(
        configured: true,
        token: ({required interactive}) async => 'good',
        client: MockClient((r) async {
          if (!online) throw http.ClientException('offline');
          return drive.handle(r);
        }),
      );
      final db = UserDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final engine = CloudSyncEngine(
        db: db,
        prefs: MapSyncPrefs(),
        store: store,
        deviceId: 'phone',
      );
      await db.addBookmarkSet(
        name: 'الكهف',
        color: 1,
        surah: 18,
        ayah: 1,
        page: 293,
      );
      await expectLater(engine.sync(), throwsA(isA<http.ClientException>()));
      expect(await db.select(db.bookmarkSets).get(), hasLength(1));
      online = true;
      final report = await engine.sync();
      expect(report.uploaded, isTrue);
      expect(drive.files, hasLength(1));
    },
  );
}
