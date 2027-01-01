import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/verse_glow.dart';

/// The gold outline of a verse: one shape over the lines it takes.
void main() {
  int shapes(List<Rect> rows) => verseOutline(rows).computeMetrics().length;
  Rect line(int i, double left, double right) =>
      Rect.fromLTRB(left, i * 40.0, right, i * 40.0 + 34);

  test('lines above one another are one connected shape', () {
    // Starts mid-line, fills two lines, ends mid-line.
    final rows = [
      line(0, 10, 150),
      line(1, 10, 300),
      line(2, 10, 300),
      line(3, 180, 300),
    ];
    expect(shapes(rows), 1);
    final outline = verseOutline(rows);
    for (final r in rows) {
      expect(outline.contains(r.center), isTrue);
    }
    // The gap between two of its lines is inside it; the words of its
    // neighbours on the first and last lines are not.
    expect(outline.contains(const Offset(100, 37)), isTrue);
    expect(outline.contains(const Offset(250, 17)), isFalse);
    expect(outline.contains(const Offset(60, 137)), isFalse);
  });

  test('the end of a line and the start of the next stay two shapes', () {
    expect(shapes([line(0, 10, 100), line(1, 200, 300)]), 2);
  });

  test('one line, no line, and lines given out of order', () {
    expect(shapes([line(0, 10, 100)]), 1);
    expect(shapes(const []), 0);
    expect(shapes([line(2, 10, 300), line(0, 10, 300), line(1, 10, 300)]), 1);
  });

  test('line ends a hair apart make one straight edge', () {
    final bounds = verseOutline([
      line(0, 12, 300),
      line(1, 10, 298),
    ], inflate: 0);
    expect(bounds.contains(const Offset(11, 20)), isTrue);
    expect(bounds.contains(const Offset(299, 60)), isTrue);
  });
}
