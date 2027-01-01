import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../db/user_database.dart';

/// The preferences sync reads and writes; [SharedSyncPrefs] in the app.
abstract interface class SyncPrefs {
  Object? get(String key);

  /// Stores [value] when it is of a type preferences keep; returns whether.
  Future<bool> set(String key, Object? value);
  Future<void> remove(String key);
}

class SharedSyncPrefs implements SyncPrefs {
  SharedSyncPrefs(this.prefs);
  final SharedPreferences prefs;

  @override
  Object? get(String key) => prefs.get(key);

  @override
  Future<bool> set(String key, Object? value) => switch (value) {
    bool v => prefs.setBool(key, v),
    int v => prefs.setInt(key, v),
    double v => prefs.setDouble(key, v),
    String v => prefs.setString(key, v),
    List v when v.every((e) => e is String) => prefs.setStringList(
      key,
      v.cast<String>(),
    ),
    _ => Future.value(false),
  };

  @override
  Future<void> remove(String key) => prefs.remove(key);
}

/// Preferences in a map, for tests.
class MapSyncPrefs implements SyncPrefs {
  final values = <String, Object?>{};

  @override
  Object? get(String key) => values[key];

  @override
  Future<bool> set(String key, Object? value) async {
    if (value == null) return false;
    values[key] = value;
    return true;
  }

  @override
  Future<void> remove(String key) async => values.remove(key);
}

/// A synced record as it is on this device.
class LocalRecord {
  const LocalRecord(this.row, this.updatedAt);

  /// By column name, without the local id.
  final Map<String, Object?> row;

  /// The row's own time of change in milliseconds, when it keeps one.
  final int? updatedAt;

  String get hash => hashRow(row);
}

/// A stable hash of a row, whatever the order of its columns.
String hashRow(Map<String, Object?> row) {
  final keys = row.keys.toList()..sort();
  final text = jsonEncode([
    for (final k in keys) [k, row[k]],
  ]);
  return sha1.convert(utf8.encode(text)).toString();
}

/// The tables that sync, by SQL name, and what makes a row the same
/// record on every device.
///
/// What syncs («المزامنة»): the fawasil and fixed marks, the khatmas with
/// their record (sessions, attributions, pauses, the old log), the hifz
/// (spaced review, memorization strength — the memorize mode's self-checks
/// land there —, goals and the recitation record), the misbaha (the
/// reader's own adhkar and the daily log, one row a device so a day's
/// counts add up), «صلواتي» (the prayer log and qada counts), «أماكني» (the
/// qibla places and their rooms; their photos sync apart, as files), what
/// the suggestions learned (`suggestion_state`, `feature_usage`), the
/// tadabbur notes and the last reading position (by
/// surah and ayah, so it holds in any edition). The khatmas' caches
/// (khatma_coverage, daily_stat) are rebuilt from the record instead.
const syncedEntities = <String, List<String>>{
  'bookmark_sets': ['uuid'],
  'khatma': ['uuid'],
  'khatma_log': ['uuid'],
  'khatma_pause': ['uuid'],
  'reading_session': ['uuid'],
  'listening_session': ['uuid'],
  'session_attribution': ['uuid'],
  'srs_item': ['uuid'],
  'memorization': ['uuid'],
  'hifz_goal': ['uuid'],
  'recitation_session': ['uuid'],
  'recitation_verse': ['session', 'verse'],
  'recitation_word': ['session', 'verse', 'word'],
  'tasbih_dhikr': ['uuid'],
  'tasbih_day': ['day', 'dhikr', 'device'],
  'reflection': ['uuid'],
  'reading_positions': ['id'],
  'prayer_log': ['day', 'prayer'],
  'qada_count': ['prayer'],
  'qibla_place': ['uuid'],
  'qibla_spot': ['uuid'],
  // «الاقتراحات»: what the app learned and the features used.
  'suggestion_state': ['suggestion_key'],
  'feature_usage': ['feature'],
  // «التحميلات»: what each device downloaded, one row a device so
  // another device can offer to download it.
  'download_item': ['kind', 'item_id', 'device'],
};

/// The entity of synced settings.
const prefEntity = 'pref';

/// The settings that sync: the reader's choices everywhere except what
/// belongs to one device's own screen or session: the language, the
/// onboarding and «ما الجديد», the window and the desktop's close
/// behaviour, the player's floating position, cellular downloads, the
/// review prompt and reminders already fired.
const syncedPrefs = {
  // The mushaf's look and turning, and the reciter.
  'settings.style',
  'settings.interfaceStyle',
  'settings.mode',
  'settings.uiFont',
  'settings.pageTurn',
  'settings.pageFill',
  'settings.markerStyle',
  'settings.markerTint',
  'settings.reciterId',
  'settings.edition',
  'settings.highlightDivineNames',
  'settings.fasilStyle',
  'settings.fasilPlace',
  'settings.fasilMaterial',
  'settings.fasilTassel',
  'settings.twoPageSpread',
  'settings.zoomControls',
  'settings.landscapeFit',
  'settings.keepScreenOn',
  'settings.elderlyMode',
  'settings.forceReduceMotion',
  'settings.tajweedColors',
  'settings.tajweedHues',
  // Reading and recitation.
  'settings.followRecitation',
  'settings.touchReading',
  'settings.versePause',
  'settings.tapJumpFromWord',
  'settings.repeat',
  'settings.repeatSilence',
  'settings.verseRepeat',
  'settings.repeatCumulative',
  'settings.playbackSpeed',
  'settings.underVerse',
  'settings.splitTranslation',
  'settings.oneVerseAutoSeconds',
  'settings.announceVerseNumber',
  'settings.focusMode',
  'settings.focusTools',
  'settings.focusToolsShown',
  'settings.focusSystemBars',
  'settings.autoScrollSpeed',
  'settings.playerStyle',
  'settings.playerIdleOpacity',
  'settings.sajdahTimer',
  'settings.sajdahSeconds',
  // Tafsir.
  'settings.tafsirFont',
  'settings.tafsirFontScale',
  'settings.hiddenCommentaries',
  'settings.shownCommentaries',
  'settings.hiddenBookTafsirs',
  'settings.englishTafsirVisibility',
  'settings.tafsirKashida',
  'settings.tafsirChoice',
  'settings.tafsirCompare',
  // The home screen's cards and the reminders.
  'settings.home.suggestions',
  'settings.home.plans',
  'settings.home.wird',
  'settings.home.hifz',
  'settings.home.nextPrayer',
  'settings.home.prayed',
  'settings.weeklyReminder',
  'settings.kahfReminder',
  'settings.weeklyReminderWeekday',
  'settings.weeklyReminderMinutes',
  // The khatma's counting.
  'settings.khatma.dayStartHour',
  'settings.khatma.readingSpeed',
  'settings.khatma.countListening',
  'settings.khatma.showWirdIndicator',
  'settings.khatma.countingMode',
  // «مواقيت الصلاة» and the adhan: the whole blob except the desktop's
  // own behaviour (see [devicePrayerKeys]). The minutes from each adhan
  // to its iqama.
  'settings.prayerIqama',
  'prayer.settings.v1',
  // «الأذكار»: when its reminders are on, and today's counts (merged by
  // day; see [mergeAdhkarProgress]).
  'adhkar.settings.v1',
  'adhkar.progress.v1',
  // «المسبحة»: how it looks and sounds and the chosen dhikr.
  'settings.tasbih.style',
  'settings.tasbih.render',
  'settings.tasbih.material',
  'settings.tasbih.haptics',
  'settings.tasbih.sound',
  'settings.tasbih.keepScreenOn',
  'settings.tasbih.volumeKeys',
  'settings.tasbih.dhikr',
  'settings.tasbih.target',
  // Search: the recent searches and the mode.
  'search.history',
  'search.mode',
};

/// Keys inside «مواقيت الصلاة» that belong to this device's desktop
/// behaviour, not to the reader's choices: kept out of the sync file and
/// kept from the local device when a file arrives.
const devicePrayerKeys = ['desktopAsked', 'tray', 'login'];

/// «مواقيت الصلاة» as it goes up: the whole JSON without [devicePrayerKeys].
Object? withoutDevicePrayer(String source) {
  try {
    final j = jsonDecode(source) as Map<String, dynamic>;
    for (final k in devicePrayerKeys) {
      j.remove(k);
    }
    return jsonEncode(j);
  } catch (_) {
    return source;
  }
}

/// «مواقيت الصلاة» after a file arrives: the incoming choices with this
/// device's own [devicePrayerKeys] kept.
String mergePrayerSettings(String incoming, String? local) {
  Map<String, dynamic> decode(String? s) {
    try {
      return jsonDecode(s ?? '') as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  final j = decode(incoming);
  final here = decode(local);
  for (final k in devicePrayerKeys) {
    if (here.containsKey(k)) {
      j[k] = here[k];
    } else {
      j.remove(k);
    }
  }
  return jsonEncode(j);
}

/// Today's adhkar counts after a file arrives: the newer day wins; on the
/// same day each count is the larger of the two, so both devices' work
/// adds up.
String mergeAdhkarProgress(String incoming, String? local) {
  Map<String, dynamic> decode(String? s) {
    try {
      final j = jsonDecode(s ?? '');
      return j is Map<String, dynamic> ? j : {};
    } catch (_) {
      return {};
    }
  }

  final a = decode(incoming);
  final b = decode(local);
  final da = a['date'], db = b['date'];
  if (da is! String) return local ?? incoming;
  if (db is String && db.compareTo(da) > 0) return local!;
  if (db is String && db == da) {
    for (final time in a.keys) {
      if (time == 'date') continue;
      final mine = b[time], theirs = a[time];
      if (theirs is Map && mine is Map) {
        for (final e in theirs.entries) {
          final had = (mine[e.key] as num?)?.toInt() ?? 0;
          final got = (e.value as num?)?.toInt() ?? 0;
          if (got > had) mine[e.key] = got;
        }
      } else if (theirs is Map) {
        b[time] = Map<String, dynamic>.from(theirs);
      }
    }
    return jsonEncode(b);
  }
  return incoming;
}

/// The khatma tables: a change in one of them means the khatmas' caches
/// must be rebuilt.
const khatmaEntities = {
  'khatma',
  'khatma_log',
  'khatma_pause',
  'reading_session',
  'listening_session',
  'session_attribution',
};

/// Reads and writes synced records on this device.
class SyncRecords {
  SyncRecords(this.db, this.prefs, {this.deviceId = ''});

  final UserDatabase db;
  final SyncPrefs prefs;

  /// This device's sync id. The misbaha's log keeps this device's counts
  /// under an empty device; in sync files they carry this id.
  final String deviceId;

  /// The key columns of [entity]'s [row]: the four fixed marks are one
  /// record each by their kind on every device.
  static List<String> keyColumns(String entity, Map<String, Object?> row) {
    if (entity == 'bookmark_sets' && row['kind'] is String) return ['kind'];
    return syncedEntities[entity]!;
  }

  /// The record key of [row], or null when a key column is empty.
  static String? keyOf(String entity, Map<String, Object?> row) {
    final cols = keyColumns(entity, row);
    final parts = <List<Object?>>[];
    for (final c in cols) {
      final v = row[c];
      if (v == null) return null;
      parts.add([c, v]);
    }
    return jsonEncode(parts);
  }

  /// Every record of [entity] on this device, by key.
  Future<Map<String, LocalRecord>> read(String entity) async {
    if (entity == prefEntity) {
      return {
        for (final k in syncedPrefs)
          if (prefs.get(k) case final Object v)
            k: LocalRecord({
              'value': k == 'prayer.settings.v1' && v is String
                  ? withoutDevicePrayer(v)
                  : v is List
                  ? List<Object?>.of(v)
                  : v,
            }, null),
      };
    }
    final rows = await db.customSelect('SELECT * FROM "$entity"').get();
    final out = <String, LocalRecord>{};
    for (final r in rows) {
      final row = {...r.data};
      if (!syncedEntities[entity]!.contains('id')) row.remove('id');
      if ((entity == 'tasbih_day' || entity == 'download_item') &&
          row['device'] == '') {
        row['device'] = deviceId;
      }
      final key = keyOf(entity, row);
      if (key == null) continue;
      final t = row['updated_at'];
      // drift keeps times in seconds.
      out[key] = LocalRecord(row, t is int ? t * 1000 : null);
    }
    return out;
  }

  /// Writes [row] as the record [key] of [entity]. Returns false when the
  /// row lacks a value this device's table needs (a file from another
  /// version), leaving the device as it was.
  Future<bool> put(String entity, String key, Map<String, Object?> row) {
    if (entity == prefEntity) return _putPref(key, row['value']);
    if (entity != 'tasbih_day' && entity != 'download_item') {
      return _put(entity, key, row);
    }
    // A misbaha or download row this device made: stored under empty
    // device. A file from before the log kept devices: not this version's
    // record for the misbaha.
    if (row['device'] is! String) return Future.value(false);
    return _put(entity, _localKey(key), {
      ...row,
      if (row['device'] == deviceId) 'device': '',
    });
  }

  Future<bool> _put(String entity, String key, Map<String, Object?> row) async {
    final columns = await _columns(entity);
    final values = <String, Object?>{
      for (final e in row.entries)
        if (columns.containsKey(e.key) &&
            e.key != 'id' &&
            (e.value == null || e.value is num || e.value is String))
          e.key: e.value,
    };
    final where = _where(key);
    final found = await db
        .customSelect(
          'SELECT 1 FROM "$entity" WHERE ${where.sql}',
          variables: where.args,
        )
        .getSingleOrNull();
    if (found == null) {
      // A named fasil from another device is not added past the limit:
      // it stays there (and in its file) until one goes here. Edits to
      // fawasil this device already has still apply, whatever the count.
      if (entity == 'bookmark_sets' &&
          row['kind'] == null &&
          !await db.canAddFasil()) {
        return false;
      }
      for (final c in columns.entries) {
        if (c.value && c.key != 'id' && values[c.key] == null) return false;
      }
      final keys = values.keys.toList();
      await db.customInsert(
        'INSERT INTO "$entity" (${keys.map((k) => '"$k"').join(', ')}) '
        'VALUES (${List.filled(keys.length, '?').join(', ')})',
        variables: [for (final k in keys) _variable(values[k])],
        updates: _tables(entity),
      );
      return true;
    }
    final keys = values.keys.toList();
    if (keys.isEmpty) return true;
    await db.customUpdate(
      'UPDATE "$entity" SET ${keys.map((k) => '"$k" = ?').join(', ')} '
      'WHERE ${where.sql}',
      variables: [for (final k in keys) _variable(values[k]), ...where.args],
      updates: _tables(entity),
    );
    return true;
  }

  /// Removes the record [key] of [entity], when it is here.
  Future<void> remove(String entity, String key) async {
    if (entity == prefEntity) {
      await prefs.remove(key);
      return;
    }
    final where = _where(
      entity == 'tasbih_day' || entity == 'download_item'
          ? _localKey(key)
          : key,
    );
    await db.customUpdate(
      'DELETE FROM "$entity" WHERE ${where.sql}',
      variables: where.args,
      updates: _tables(entity),
      updateKind: UpdateKind.delete,
    );
  }

  /// A misbaha log key as this device's table has it.
  String _localKey(String key) {
    final parts = (jsonDecode(key) as List).cast<List>();
    return jsonEncode([
      for (final p in parts)
        p[0] == 'device' && p[1] == deviceId ? ['device', ''] : p,
    ]);
  }

  Future<bool> _putPref(String key, Object? value) async {
    if (!syncedPrefs.contains(key)) return false;
    if (key == 'prayer.settings.v1' && value is String) {
      final local = prefs.get(key);
      return prefs.set(
        key,
        mergePrayerSettings(value, local is String ? local : null),
      );
    }
    if (key == 'adhkar.progress.v1' && value is String) {
      final local = prefs.get(key);
      return prefs.set(
        key,
        mergeAdhkarProgress(value, local is String ? local : null),
      );
    }
    return prefs.set(key, value);
  }

  _Where _where(String key) {
    final parts = (jsonDecode(key) as List).cast<List>();
    return _Where(parts.map((p) => '"${p[0]}" = ?').join(' AND '), [
      for (final p in parts) _variable(p[1]),
    ]);
  }

  final _columnCache = <String, Map<String, bool>>{};

  /// A table's columns: name -> whether a row must give it a value.
  Future<Map<String, bool>> _columns(String t) async {
    final have = _columnCache[t];
    if (have != null) return have;
    final info = await db.customSelect('PRAGMA table_info("$t")').get();
    return _columnCache[t] = {
      for (final c in info)
        c.read<String>('name'):
            c.read<int>('notnull') == 1 && c.data['dflt_value'] == null,
    };
  }

  Set<TableInfo> _tables(String entity) =>
      db.allTables.where((t) => t.actualTableName == entity).toSet();

  Variable _variable(Object? v) => switch (v) {
    null => const Variable<Object>(null),
    int i => Variable.withInt(i),
    num n => Variable.withReal(n.toDouble()),
    _ => Variable.withString(v as String),
  };
}

class _Where {
  _Where(this.sql, this.args);
  final String sql;
  final List<Variable> args;
}
