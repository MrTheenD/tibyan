import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/core/db/user_database.dart';
import 'package:tibyan/core/sync/cloud/sync_records.dart';

void main() {
  late UserDatabase db;
  late MapSyncPrefs prefs;
  late SyncRecords records;

  setUp(() {
    db = UserDatabase(NativeDatabase.memory());
    prefs = MapSyncPrefs();
    records = SyncRecords(db, prefs, deviceId: 'device-a');
  });
  tearDown(() => db.close());

  test('settings for prayer, adhan, adhkar, search and tasbih sync', () {
    for (final k in [
      'prayer.settings.v1',
      'settings.prayerIqama',
      'adhkar.settings.v1',
      'adhkar.progress.v1',
      'search.history',
      'search.mode',
      'settings.tasbih.material',
      'settings.home.prayed',
      'settings.edition',
      'settings.tafsirChoice',
      'settings.repeat',
    ]) {
      expect(syncedPrefs, contains(k), reason: k);
    }
    for (final k in [
      'settings.language',
      'settings.onboardingDone',
      'settings.crashReportsOptIn',
      'settings.cellularDownloads',
      'settings.playerX',
      'settings.splashShownDay',
    ]) {
      expect(syncedPrefs, isNot(contains(k)), reason: k);
    }
  });

  test(
    'device-only prayer choices stay out of the file and off a file',
    () async {
      prefs.values['prayer.settings.v1'] = jsonEncode({
        'enabled': true,
        'muezzin': 'husary',
        'tray': false,
        'login': true,
        'desktopAsked': true,
      });
      final local = (await records.read(prefEntity))['prayer.settings.v1']!;
      final up = jsonDecode(local.row['value'] as String) as Map;
      expect(up['muezzin'], 'husary');
      expect(up.containsKey('tray'), isFalse);
      expect(up.containsKey('login'), isFalse);
      expect(up.containsKey('desktopAsked'), isFalse);

      // A file from another device: its choices arrive, this device's tray
      // and login stay as they are.
      prefs.values['prayer.settings.v1'] = jsonEncode({
        'enabled': true,
        'muezzin': 'mino',
        'tray': false,
        'login': true,
        'desktopAsked': true,
      });
      final incoming = jsonEncode({
        'enabled': true,
        'muezzin': 'abdulbasit',
        'tray': true,
        'login': false,
        'desktopAsked': false,
      });
      expect(
        await records.put(prefEntity, 'prayer.settings.v1', {
          'value': incoming,
        }),
        isTrue,
      );
      final now =
          jsonDecode(prefs.values['prayer.settings.v1'] as String) as Map;
      expect(now['muezzin'], 'abdulbasit');
      expect(now['tray'], false);
      expect(now['login'], true);
      expect(now['desktopAsked'], true);
    },
  );

  test(
    'today\'s adhkar counts add up across devices, a newer day wins',
    () async {
      prefs.values['adhkar.progress.v1'] = jsonEncode({
        'date': '2026-12-28',
        'morning': {'0': 3, '1': 1},
      });
      await records.put(prefEntity, 'adhkar.progress.v1', {
        'value': jsonEncode({
          'date': '2026-12-28',
          'morning': {'0': 1, '1': 5},
        }),
      });
      final same =
          jsonDecode(prefs.values['adhkar.progress.v1'] as String) as Map;
      expect(same['date'], '2026-12-28');
      expect(same['morning'], {'0': 3, '1': 5});

      // An older day from another device does not wipe today's.
      await records.put(prefEntity, 'adhkar.progress.v1', {
        'value': jsonEncode({
          'date': '2026-12-27',
          'morning': {'0': 9},
        }),
      });
      final kept =
          jsonDecode(prefs.values['adhkar.progress.v1'] as String) as Map;
      expect(kept['date'], '2026-12-28');

      // A newer day replaces it.
      await records.put(prefEntity, 'adhkar.progress.v1', {
        'value': jsonEncode({
          'date': '2026-12-29',
          'evening': {'0': 2},
        }),
      });
      final next =
          jsonDecode(prefs.values['adhkar.progress.v1'] as String) as Map;
      expect(next['date'], '2026-12-29');
      expect(next['evening'], {'0': 2});
    },
  );

  test('search history and tasbih choices arrive as they are', () async {
    await records.put(prefEntity, 'search.history', {
      'value': ['الكهف', 'البقرة'],
    });
    expect(prefs.values['search.history'], ['الكهف', 'البقرة']);
    await records.put(prefEntity, 'settings.tasbih.sound', {'value': false});
    expect(prefs.values['settings.tasbih.sound'], false);
  });
}
