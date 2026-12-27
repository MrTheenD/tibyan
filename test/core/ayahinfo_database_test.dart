import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/core/db/ayahinfo_database.dart';

void main() {
  test(
    'a word whose box reaches a speck in the margin starts at its ink',
    () async {
      final db = AyahInfoDatabase(DatabaseConnection(NativeDatabase.memory()));
      addTearDown(db.close);
      await db.createMigrator().createAll();
      for (final (id, page, minX) in [
        (25412, 158, 18),
        (25411, 158, 170),
        (25412 + 1, 159, 18),
      ]) {
        await db
            .into(db.glyphs)
            .insert(
              GlyphRow(
                glyphId: id,
                pageNumber: page,
                lineNumber: 1,
                suraNumber: 7,
                ayahNumber: 58,
                position: 10,
                minX: minX,
                maxX: 300,
                minY: 28,
                maxY: 92,
              ),
            );
      }
      expect(
        {for (final g in await db.page(158)) g.glyphId: g.minX},
        {25411: 170, 25412: 52},
      );
      expect((await db.page(159)).single.minX, 18);
    },
  );
}
