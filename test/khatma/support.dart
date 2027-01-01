import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart' show Database;
import 'package:tibyan/core/db/content_database.dart';
import 'package:tibyan/core/db/user_database.dart';
import 'package:tibyan/features/khatma/data/quran_index_loader.dart';
import 'package:tibyan/features/khatma/domain/quran_index.dart';

QuranIndex? _index;

/// The verse index of the real bundled content.db, built once per test
/// file.
Future<QuranIndex> realIndex() async {
  if (_index != null) return _index!;
  final db = ContentDatabase(
    NativeDatabase(
      File('assets/db/content.db'),
      setup: (raw) => raw.execute('PRAGMA query_only = ON'),
    ),
  );
  try {
    return _index = await loadQuranIndex(db);
  } finally {
    await db.close();
  }
}

/// The user database's schema as version 4 made it (before khatmah v1.1),
/// dumped from that version: one statement per line.
List<String> userDbV4Schema() => [
  for (final line in File('test/fixtures/user_db_v4.sql').readAsLinesSync())
    if (line.trim().isNotEmpty) line.trim().replaceAll(RegExp(r';$'), ''),
];

/// The user database's schema as [version] (1 … 14) made it, dumped from
/// that version's own code.
List<String> userDbSchema(int version) {
  final out = <String>[];
  var at = 0;
  for (final line in File(
    'test/fixtures/user_db_schemas.sql',
  ).readAsLinesSync()) {
    final header = RegExp(r'^-- (\d+)$').firstMatch(line);
    if (header != null) {
      at = int.parse(header[1]!);
    } else if (at == version && line.trim().isNotEmpty) {
      out.add(line.trim().replaceAll(RegExp(r';$'), ''));
    }
  }
  return out;
}

/// Rows by table.
typedef Rows = Map<String, List<Map<String, Object?>>>;

/// The tables of the khatmas' record.
const khatmaTables = [
  'khatma',
  'khatma_log',
  'khatma_pause',
  'reading_session',
  'session_attribution',
];

/// The rows of [tables] (of those there are), without their local ids and
/// the columns in [without], in an order that is the same on every device.
Future<Rows> dumpRows(
  UserDatabase db, {
  Iterable<String> tables = khatmaTables,
  Set<String> without = const {},
}) async {
  final out = <String, List<Map<String, Object?>>>{};
  for (final t in tables) {
    final rows = [
      for (final r in await db.customSelect('SELECT * FROM "$t"').get())
        {...r.data}..removeWhere((k, _) => k == 'id' || without.contains(k)),
    ];
    rows.sort((a, b) => '$a'.compareTo('$b'));
    out[t] = rows;
  }
  return out;
}

/// Writes [rows] into a database of any version that has their tables.
void insertRows(Database raw, Rows rows) {
  for (final MapEntry(key: table, value: list) in rows.entries) {
    for (final row in list) {
      final keys = row.keys.toList();
      raw.execute(
        'INSERT INTO "$table" (${keys.map((k) => '"$k"').join(', ')}) '
        'VALUES (${List.filled(keys.length, '?').join(', ')})',
        [for (final k in keys) row[k]],
      );
    }
  }
}

/// Thrown by [CutShort].
class PowerCut implements Exception {
  const PowerCut();
}

/// The app killed at its [at]th statement: that one and all after it fail,
/// in a migration too. [seen] counts the statements.
class CutShort extends QueryInterceptor {
  CutShort([this.at]);

  final int? at;
  int seen = 0;

  Future<T> _run<T>(Future<T> Function() f) {
    if (at != null && seen >= at!) throw const PowerCut();
    seen++;
    return f();
  }

  @override
  Future<bool> ensureOpen(QueryExecutor executor, QueryExecutorUser user) =>
      executor.ensureOpen(_CutUser(this, user));

  @override
  Future<void> commitTransaction(TransactionExecutor inner) =>
      _run(() => inner.send());

  @override
  Future<void> runBatched(QueryExecutor executor, BatchedStatements s) =>
      _run(() => executor.runBatched(s));

  @override
  Future<void> runCustom(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) => _run(() => executor.runCustom(statement, args));

  @override
  Future<int> runInsert(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) => _run(() => executor.runInsert(statement, args));

  @override
  Future<int> runDelete(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) => _run(() => executor.runDelete(statement, args));

  @override
  Future<int> runUpdate(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) => _run(() => executor.runUpdate(statement, args));

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) => _run(() => executor.runSelect(statement, args));
}

class _CutUser implements QueryExecutorUser {
  _CutUser(this._cut, this._user);

  final CutShort _cut;
  final QueryExecutorUser _user;

  @override
  int get schemaVersion => _user.schemaVersion;

  @override
  Future<void> beforeOpen(QueryExecutor executor, OpeningDetails details) =>
      _user.beforeOpen(executor.interceptWith(_cut), details);
}
