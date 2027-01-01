import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/mushaf/mushaf_providers.dart' show userDatabaseProvider;
import '../db/user_database.dart';
import '../settings/settings_controller.dart';

/// The kinds of downloaded things a reader can have on one device and
/// want on another.
enum DownloadKind { pack, book, tafsir, recitation, adhan, model }

/// An item downloaded on another of the reader's devices, not on this one.
class RemoteDownload {
  const RemoteDownload({
    required this.kind,
    required this.itemId,
    this.title = '',
  });

  final DownloadKind kind;
  final String itemId;
  final String title;
}

/// «التحميلات» across the reader's devices: every device notes here what
/// it downloaded, by a stable id (synced as `download_item`, one row a
/// device), and another device reads the other devices' rows to offer
/// downloading the same thing. Deleting an item removes only this
/// device's row; when no device has it any more, the offer goes.
class DownloadRegistry {
  DownloadRegistry(this.db, this.prefs);

  final UserDatabase db;
  final SharedPreferences prefs;

  static const deviceIdKey = 'sync.deviceId';

  /// Bumped whenever a row of this device is noted or removed, for screens
  /// that list the other devices' downloads.
  final changes = ValueNotifier<int>(0);

  String _deviceId() {
    final have = prefs.getString(deviceIdKey);
    if (have != null) return have;
    final id = newUuid();
    prefs.setString(deviceIdKey, id);
    return id;
  }

  /// Notes that this device has [itemId] of [kind].
  Future<void> note(DownloadKind kind, String itemId, {String? title}) async {
    await db
        .into(db.downloadItems)
        .insertOnConflictUpdate(
          DownloadItemsCompanion.insert(
            kind: kind.name,
            itemId: itemId,
            title: Value(title ?? ''),
            updatedAt: Value(DateTime.now()),
            device: const Value(''),
          ),
        );
    changes.value++;
  }

  /// Notes [itemId] on this device only when it is not noted already: for
  /// items found on disk that were downloaded before this registry (or
  /// whose row went), so other devices' offers clear instead of staying
  /// as ones this one already has.
  Future<void> noteIfMissing(
    DownloadKind kind,
    String itemId, {
    String? title,
  }) async {
    final have =
        await (db.select(db.downloadItems)
              ..where(
                (t) =>
                    t.kind.equals(kind.name) &
                    t.itemId.equals(itemId) &
                    t.device.equals(''),
              )
              ..limit(1))
            .get();
    if (have.isNotEmpty) return;
    await note(kind, itemId, title: title);
  }

  /// Notes that this device no longer has [itemId] of [kind].
  Future<void> remove(DownloadKind kind, String itemId) async {
    await (db.delete(db.downloadItems)..where(
          (t) =>
              t.kind.equals(kind.name) &
              t.itemId.equals(itemId) &
              t.device.equals(''),
        ))
        .go();
    changes.value++;
  }

  /// What the reader's other devices have that this one does not, one
  /// entry per item.
  Future<List<RemoteDownload>> remote() async {
    final rows = await db.select(db.downloadItems).get();
    final thisDevice = _deviceId();
    final here = {
      for (final r in rows)
        if (r.device.isEmpty) '${r.kind}\u0001${r.itemId}',
    };
    final byItem = <String, RemoteDownload>{};
    for (final r in rows) {
      if (r.device.isEmpty || r.device == thisDevice) continue;
      final key = '${r.kind}\u0001${r.itemId}';
      if (here.contains(key) || byItem.containsKey(key)) continue;
      final kind = DownloadKind.values
          .where((k) => k.name == r.kind)
          .firstOrNull;
      if (kind == null) continue;
      byItem[key] = RemoteDownload(
        kind: kind,
        itemId: r.itemId,
        title: r.title,
      );
    }
    final out = byItem.values.toList()
      ..sort((a, b) {
        final k = a.kind.index.compareTo(b.kind.index);
        return k != 0 ? k : a.itemId.compareTo(b.itemId);
      });
    return out;
  }
}

final downloadRegistryProvider = Provider<DownloadRegistry>(
  (ref) => DownloadRegistry(
    ref.watch(userDatabaseProvider),
    ref.read(sharedPreferencesProvider),
  ),
);
