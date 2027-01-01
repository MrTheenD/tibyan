import 'package:drift/drift.dart';

/// «التحميلات»: what each device has downloaded, by a stable item id so
/// another device can offer to download the same thing. One row per
/// (kind, item, device); [device] is empty for this device and another
/// device's sync id for rows that came through «المزامنة». Added in
/// schema 15.
@DataClassName('DownloadItemRow')
class DownloadItems extends Table {
  @override
  String get tableName => 'download_item';

  IntColumn get id => integer().autoIncrement()();

  /// `pack`, `book`, `tafsir`, `recitation`, `adhan` or `model`.
  TextColumn get kind => text()();

  /// The item's own id (a pack id, `rec-<reciter>-<surah>`, a muezzin's
  /// slug, a model id).
  TextColumn get itemId => text()();

  /// The item's name as its device showed it, for the offer on another
  /// device.
  TextColumn get title => text().withDefault(const Constant(''))();

  DateTimeColumn get updatedAt => dateTime().clientDefault(DateTime.now)();

  TextColumn get device => text().withDefault(const Constant(''))();

  @override
  List<Set<Column>> get uniqueKeys => [
    {kind, itemId, device},
  ];
}
