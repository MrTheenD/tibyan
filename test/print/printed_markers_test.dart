import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/core/db/content_database.dart';
import 'package:tibyan/features/mushaf/data/svg_contours.dart';
import 'package:tibyan/features/mushaf/mushaf_providers.dart';

/// A page with three markers (a ring, a number inside it), drawn moved by
/// their group, in no order: two on one row, one on the next.
const _svg =
    '<svg viewBox="0 0 345 550">'
    '<g id="ayah_markers" transform="translate(-100 200)">'
    '<path d="M 150 20 L 170 20 L 170 40 L 150 40 Z"/>'
    '<path d="M 158 28 L 162 28 L 162 32 L 158 32 Z"/>'
    '<path d="M 250 -20 L 270 -20 L 270 0 L 250 0 Z"/>'
    '<path d="M 130 -22 L 150 -22 L 150 -2 L 130 -2 Z"/>'
    '</g>'
    '<g id="content"><path d="M 0 0 L 9 0 L 9 9 Z"/></g></svg>';

AyahPolygonRow _verse(int number, double? x, double? y) => AyahPolygonRow(
  page: 2,
  surah: 2,
  number: number,
  path: '',
  markerX: x,
  markerY: y,
);

void main() {
  test('the boxes of the printed markers, as they are read', () {
    expect(
      [for (final r in svgMarkerBoxes(_svg)) (r.center.dx, r.center.dy)],
      [(160.0, 190.0), (40.0, 188.0), (60.0, 230.0)],
    );
    expect(svgMarkerBoxes('<svg><g id="content"></g></svg>'), isEmpty);
  });

  test('an opening page\'s markers are where they are printed, whatever its '
      'data says', () {
    final out = markersAsPrinted([
      _verse(2, 375, -241),
      _verse(1, 434, -270),
      _verse(3, 273, -212),
    ], svgMarkerBoxes(_svg));
    expect(
      [for (final v in out) (v.number, v.markerX, v.markerY)],
      [(1, 160.0, 190.0), (2, 40.0, 188.0), (3, 60.0, 230.0)],
    );
    // Not as many as the verses that end here: nothing is guessed.
    final two = [_verse(1, 1, 1), _verse(2, 2, 2)];
    expect(markersAsPrinted(two, svgMarkerBoxes(_svg)), two);
  });
}
