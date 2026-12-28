import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/features/mushaf/data/ink_cue.dart';
import 'package:tibyan/features/mushaf/data/page_ink.dart';
import 'package:tibyan/features/mushaf/data/svg_contours.dart';
import 'package:tibyan/features/mushaf/data/writing_lines.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/hidden_words.dart';

/// Lines 100 apart, the first centred at 50; words 80 high.
const _pitch = 100.0;
const _centres = [50.0, 150.0, 250.0];
const _lines = InkLines(tops: [0, 100, 200], bottoms: [100, 200, 300]);

InkUnit _word(int ayah, int word, double left, double right, int line) => (
  surah: 1,
  ayah: ayah,
  word: word,
  rects: [Rect.fromLTRB(left, line * 100 + 10, right, line * 100 + 90)],
);

/// An outline of [unit] on [line].
InkPart _letter(int unit, int line, Rect r) => InkPart(
  unit,
  line,
  r,
  contour: ContourGeometry(Uint8List(0), Float64List(0)),
);

Rect _marker(double centre, int line) =>
    Rect.fromCircle(center: Offset(centre, _centres[line]), radius: 20);

List<WritingLine> _write(
  List<InkUnit> units, {
  bool Function(int)? hidden,
  List<Rect> markers = const [],
  List<Rect> cues = const [],
  InkLines lines = _lines,
  List<InkPart>? ink,
  List<Rect> rings = const [],
  bool regularGrid = false,
}) => writingLines(
  ink: ink == null ? null : PageInk(units, ink, rings: rings),
  units: units,
  hidden: hidden ?? (_) => true,
  lines: lines,
  centres: _centres,
  pitch: _pitch,
  markers: markers,
  cues: cues,
  regularGrid: regularGrid,
);

List<(int, double, double)> _spans(List<WritingLine> lines) => [
  for (final l in lines) (l.row, l.from.dx, l.to.dx),
];

void main() {
  test('one level line for each row of text, none on a row without', () {
    final out = _write([
      // The middle row is a header: it has no words.
      _word(1, 1, 500, 900, 0),
      _word(1, 2, 100, 480, 0),
      _word(1, 3, 100, 900, 2),
    ]);
    expect(_spans(out), [(0, 900.0, 100.0), (2, 900.0, 100.0)]);
    for (final l in out) {
      expect(l.from.dy, l.to.dy);
      expect(l.from.dy, closeTo(_centres[l.row] + 19.5, 0.001));
    }
  });

  test('a little under the row\'s own markers; a row without any, between '
      'its neighbours', () {
    final out = _write(
      [for (var j = 0; j < 3; j++) _word(1, j, 100, 900, j)],
      markers: [
        _marker(100, 0).translate(0, 10),
        _marker(100, 2).translate(0, -2),
      ],
    );
    expect(
      [for (final l in out) l.from.dy - _centres[l.row]],
      [closeTo(22, 0.001), closeTo(16, 0.001), closeTo(10, 0.001)],
    );
  });

  test('an off-grid printed marker does not lift a writing line', () {
    final out = _write(
      [for (var row = 0; row < 3; row++) _word(1, row + 1, 100, 900, row)],
      markers: [
        _marker(100, 0),
        _marker(100, 1).translate(0, -25),
        _marker(100, 2),
      ],
      regularGrid: true,
    );
    expect([for (final line in out) line.from.dy], [62, 162, 262]);
  });

  test('broken at the markers, clear of them on both sides', () {
    final out = _write(
      [_word(1, 1, 600, 900, 0), _word(2, 1, 100, 520, 0)],
      markers: [_marker(560, 0)],
    );
    // Ten (a tenth of a line) off a marker from 540 to 580.
    expect(_spans(out), [(0, 900.0, 590.0), (0, 530.0, 100.0)]);
  });

  test('a marker at the end of a row ends the line, and makes no row', () {
    final out = _write(
      [_word(1, 1, 150, 900, 0), _word(1, 2, 100, 900, 1)],
      markers: [_marker(120, 0), _marker(500, 2)],
    );
    expect(_spans(out), [(0, 900.0, 150.0), (1, 900.0, 100.0)]);
  });

  test('a row that all but fills the page is as wide as the others; a short '
      'one is its own width', () {
    final out = _write([
      _word(1, 1, 100, 900, 0),
      _word(1, 2, 140, 860, 1),
      _word(1, 3, 300, 700, 2),
    ]);
    expect(_spans(out), [
      (0, 900.0, 100.0),
      (1, 900.0, 100.0),
      (2, 700.0, 300.0),
    ]);
  });

  test('a word whose box misses its first letters: the line goes by the '
      'ink', () {
    final units = [_word(1, 1, 100, 500, 0), _word(1, 2, 100, 900, 1)];
    final out = _write(
      units,
      ink: [
        _letter(0, 0, const Rect.fromLTRB(100, 20, 500, 80)),
        _letter(0, 0, const Rect.fromLTRB(620, 20, 700, 80)),
        // A speck of the margin is no letter.
        _letter(0, 0, const Rect.fromLTRB(10, 50, 13, 53)),
        _letter(1, 1, const Rect.fromLTRB(100, 120, 900, 180)),
      ],
    );
    expect(_spans(out), [(0, 700.0, 100.0), (1, 900.0, 100.0)]);
  });

  test('a line ends where the curve does, not at its control points', () {
    // A tail drawn from (500, 150) to (500, 160) that bends out to x 425:
    // its control points are at 400 (Qalun, page 105).
    final tail = ContourGeometry(
      Uint8List.fromList([
        ContourGeometry.moveVerb,
        ContourGeometry.cubicVerb,
        ContourGeometry.lineVerb,
        ContourGeometry.closeVerb,
      ]),
      Float64List.fromList([500, 120, 400, 120, 400, 180, 500, 180, 900, 150]),
    );
    expect(tail.bounds.left, 400);
    expect(tail.inkBounds.left, closeTo(425, 0.001));
    final out = _write(
      [_word(1, 1, 400, 900, 1)],
      ink: [InkPart(0, 1, tail.bounds, contour: tail)],
    );
    expect(_spans(out).single.$2, 900);
    expect(_spans(out).single.$3, closeTo(425, 0.001));
  });

  test('a word\'s high mark on the row above makes no line there', () {
    // The basmala's row, page 604 of Warsh.
    final out = _write(
      [_word(1, 1, 500, 900, 1), _word(1, 2, 100, 480, 1)],
      ink: [
        _letter(0, 1, const Rect.fromLTRB(500, 120, 900, 180)),
        _letter(0, 0, const Rect.fromLTRB(600, 90, 640, 105)),
        _letter(1, 1, const Rect.fromLTRB(100, 120, 480, 180)),
      ],
    );
    expect(_spans(out), [(1, 900.0, 100.0)]);
  });

  test('a verse without word boxes: a line on each row its boxes cover', () {
    final out = _write(
      [
        (
          surah: 1,
          ayah: 1,
          word: 0,
          rects: const [Rect.fromLTRB(100, 105, 900, 295)],
        ),
      ],
      ink: [
        _letter(0, 0, const Rect.fromLTRB(600, 90, 640, 111)),
        _letter(0, 1, const Rect.fromLTRB(100, 120, 900, 180)),
        _letter(0, 2, const Rect.fromLTRB(300, 220, 900, 280)),
      ],
    );
    expect([for (final l in out) l.row], [1, 2]);
  });

  test('a marker printed a little off its row does not move the line', () {
    final out = _write(
      [for (var j = 0; j < 3; j++) _word(1, j, 100, 900, j)],
      markers: [
        _marker(100, 0).translate(0, -10),
        _marker(100, 1).translate(0, 5),
        _marker(100, 2).translate(0, 5),
      ],
    );
    expect(
      [for (final l in out) l.from.dy - _centres[l.row]],
      [for (var j = 0; j < 3; j++) closeTo(17, 0.001)],
    );
  });

  test('the line keeps clear of a ring printed beside its marker\'s '
      'middle', () {
    // Verse 55's, up to two units off (Shubah, page 117).
    final out = _write(
      [_word(1, 1, 100, 900, 1)],
      markers: [_marker(300, 1)],
      ink: [_letter(0, 1, const Rect.fromLTRB(100, 120, 900, 180))],
      rings: [
        Rect.fromCircle(center: Offset(308, _centres[1]), radius: 22),
        // Another marker's.
        Rect.fromCircle(center: Offset(700, _centres[1]), radius: 22),
      ],
    );
    expect(_spans(out), [(1, 900.0, 340.0), (1, 270.0, 100.0)]);
  });

  test('a small word between a marker and the end of its row has its line', () {
    final out = _write(
      [_word(1, 1, 200, 900, 0), _word(2, 1, 100, 134, 0)],
      markers: [_marker(152, 0)],
    );
    expect(_spans(out), [(0, 900.0, 182.0), (0, 122.0, 100.0)]);
  });

  test('no line under a word still shown, nor on a row all shown', () {
    final out = _write([
      _word(1, 1, 700, 900, 0),
      _word(1, 2, 400, 680, 0),
      _word(1, 3, 100, 380, 0),
      _word(1, 4, 100, 900, 1),
    ], hidden: (i) => i == 0 || i == 2);
    expect(_spans(out), [(0, 900.0, 680.0), (0, 400.0, 100.0)]);
    expect(_write([_word(1, 1, 100, 900, 0)], hidden: (_) => false), isEmpty);
  });

  test('what is left of a word as a cue has no line under it', () {
    final out = _write(
      [_word(1, 1, 500, 900, 0), _word(1, 2, 100, 480, 0)],
      cues: [const Rect.fromLTRB(850, 10, 900, 90)],
    );
    expect(_spans(out), [(0, 845.0, 100.0)]);
  });

  test('an opening page: rows off the grid, evenly spaced, each its own '
      'width', () {
    const whole = InkLines(tops: [0], bottoms: [300], whole: true);
    InkUnit at(int word, double left, double right, double middle) => (
      surah: 1,
      ayah: 1,
      word: word,
      rects: [Rect.fromLTRB(left, middle - 30, right, middle + 30)],
    );
    final out = _write([
      at(1, 300, 700, 60),
      at(2, 200, 800, 140),
      // This row's words have marks under them: their middle is lower.
      at(3, 100, 900, 228),
      at(4, 350, 650, 300),
      at(5, 400, 600, 380),
    ], lines: whole);
    expect(_spans(out), [
      (0, 700.0, 300.0),
      (1, 800.0, 200.0),
      (2, 900.0, 100.0),
      (3, 650.0, 350.0),
      (4, 600.0, 400.0),
    ]);
    final ys = [for (final l in out) l.from.dy];
    for (var i = 1; i < ys.length; i++) {
      expect(ys[i] - ys[i - 1], closeTo(80, 0.001));
    }
    expect(ys.first, closeTo(60 + 80 * 0.195, 0.001));
  });

  test('the line stops at the cue\'s letters, not at its box', () {
    // The first word's box misses its first letter (to 900).
    final units = [_word(1, 1, 500, 800, 1), _word(1, 2, 100, 480, 1)];
    List<WritingLine> on(PageInk? ink) => writingLinesOn(
      units: units,
      states: [UnitState.cue, UnitState.hidden],
      lines: _lines,
      centres: _centres,
      pitch: _pitch,
      markers: const [],
      ink: ink,
    );
    final parts = [
      _letter(0, 1, const Rect.fromLTRB(500, 120, 900, 180)),
      _letter(1, 1, const Rect.fromLTRB(100, 120, 480, 180)),
    ];
    final ink = PageInk(units, parts, cues: inkCuesOf(units, parts, _lines));
    final cue = HiddenWordsMask.cueInk(
      0,
      units[0],
      _lines,
      ink,
    ).boundsOr(units[0].rects.single);
    expect(cue.right, 900);
    expect(_spans(on(ink)), [(1, cue.left - 5, 100.0)]);
  });

  test('beside a word shown on an image the line ends at its letters, not at '
      'its box', () {
    // The second word's box is beside it (Shamarly, page 42).
    InkPart piece(int unit, Rect r) =>
        InkPart(unit, 1, r, runs: Float32List.fromList([0, 0, 0, 0]));
    final out = _write(
      [_word(1, 1, 600, 900, 1), _word(1, 2, 200, 300, 1)],
      hidden: (i) => i == 0,
      ink: [
        piece(0, const Rect.fromLTRB(600, 120, 900, 180)),
        piece(1, const Rect.fromLTRB(300, 120, 500, 180)),
      ],
    );
    expect(_spans(out), [(1, 900.0, 500.0)]);
  });

  test(
    'a small word under the reach of those shown beside it has its line',
    () {
      // The first word's tail passes over the second (from 400 to 460) at the
      // top of the row, clear of the line.
      final out = _write(
        [
          _word(1, 1, 380, 900, 1),
          _word(1, 2, 400, 460, 1),
          _word(1, 3, 100, 390, 1),
        ],
        hidden: (i) => i == 1,
        ink: [
          InkPart(
            0,
            1,
            const Rect.fromLTRB(380, 110, 900, 180),
            runs: Float32List.fromList([
              ...[380, 110, 900, 130],
              ...[480, 130, 900, 180],
            ]),
          ),
          InkPart(
            1,
            1,
            const Rect.fromLTRB(400, 140, 460, 180),
            runs: Float32List.fromList([400, 140, 460, 180]),
          ),
          InkPart(
            2,
            1,
            const Rect.fromLTRB(100, 120, 390, 180),
            runs: Float32List.fromList([100, 120, 390, 180]),
          ),
        ],
      );
      expect(_spans(out), [(1, 460.0, 400.0)]);
    },
  );

  test('a hidden word all but covered by those beside it has a dash', () {
    // «لو» (68:33, Warsh and Qalun): 12 between two letters, 3 clear of each.
    final units = [
      _word(1, 1, 512, 900, 1),
      _word(1, 2, 490, 525, 1),
      _word(1, 3, 100, 500, 1),
    ];
    InkPart piece(int unit, Rect r) => InkPart(
      unit,
      1,
      r,
      runs: Float32List.fromList([r.left, r.top, r.right, r.bottom]),
    );
    final out = _write(
      units,
      hidden: (i) => i == 1,
      ink: [
        piece(0, const Rect.fromLTRB(512, 120, 900, 180)),
        piece(1, const Rect.fromLTRB(490, 120, 525, 180)),
        piece(2, const Rect.fromLTRB(100, 120, 500, 180)),
      ],
    );
    expect(_spans(out), [(1, 509.0, 503.0)]);
  });

  test('a hidden word in the hollow of the tail of the one before it has its '
      'line there', () {
    // The tail's bottom is a little under the line (15:55, Shamarly 219).
    final y = _centres[1] + 19.5;
    final ink = [
      InkPart(
        0,
        1,
        Rect.fromLTRB(300, 120, 900, y + 12),
        runs: Float32List.fromList([
          ...[600, 120, 900, y + 12],
          ...[300, y - 25, 310, y + 5],
          ...[300, y + 5, 600, y + 12],
        ]),
      ),
      InkPart(
        1,
        1,
        const Rect.fromLTRB(400, 120, 500, 160),
        runs: Float32List.fromList([400, 120, 500, 160]),
      ),
    ];
    final units = [_word(1, 1, 600, 900, 1), _word(1, 2, 400, 500, 1)];
    final out = _write(units, hidden: (i) => i == 1, ink: ink);
    expect(_spans(out), [(1, 500.0, 400.0)]);
    expect(out.single.from.dy, closeTo(y, 0.001));
    // No line on ink that is at its own height.
    final filled = [
      InkPart(
        0,
        1,
        const Rect.fromLTRB(300, 120, 900, 180),
        runs: Float32List.fromList([300, 120, 900, 180]),
      ),
      ink[1],
    ];
    expect(_write(units, hidden: (i) => i == 1, ink: filled), isEmpty);
  });

  test('the stretches of an outline at a height: not its hollow', () {
    // A cup, its sides 10 wide and its bottom 20 high.
    final cup = ContourGeometry(
      Uint8List.fromList([0, 1, 1, 1, 1, 1, 1, 1, 4]),
      Float64List.fromList([
        ...[0, 0, 10, 0, 10, 80, 90, 80],
        ...[90, 0, 100, 0, 100, 100, 0, 100],
      ]),
    );
    expect(cup.crossedAt(40), [(0.0, 10.0), (90.0, 100.0)]);
    expect(cup.crossedAt(90), [(0.0, 100.0)]);
    expect(cup.crossedAt(120), isEmpty);
    expect(cup.across(30, 50), (0.0, 100.0));
  });

  test('how far an outline reaches at a height', () {
    // A slanted stroke, and a curve bent out to x 425.
    final slant = ContourGeometry(
      Uint8List.fromList([0, 1, 1, 4]),
      Float64List.fromList([0, 0, 100, 100, 0, 100]),
    );
    expect(slant.across(40, 60), (0.0, 60.0));
    expect(slant.across(120, 130), isNull);
    final bent = ContourGeometry(
      Uint8List.fromList([0, 3, 4]),
      Float64List.fromList([500, 120, 400, 120, 400, 180, 500, 180]),
    );
    expect(bent.across(145, 155)!.$1, closeTo(425, 0.5));
    expect(bent.across(145, 155)!.$2, closeTo(500, 0.001));
  });

  test('a line stops short of the page\'s own ink at its side', () {
    final out = _write(
      [_word(1, 1, 100, 900, 1)],
      ink: [
        _letter(0, 1, const Rect.fromLTRB(100, 120, 900, 180)),
        InkPart(
          InkPart.fixed,
          1,
          const Rect.fromLTRB(80, 120, 120, 200),
          runs: Float32List.fromList([80, 120, 120, 200]),
        ),
      ],
    );
    expect(_spans(out), [(1, 900.0, 125.0)]);
  });

  test('the thin line over a prostration\'s words does not break the line '
      'under them', () {
    // It goes with the first word and is over the second (27:25).
    final out = _write(
      [_word(1, 1, 600, 900, 1), _word(1, 2, 100, 590, 1)],
      hidden: (i) => i == 1,
      ink: [
        _letter(0, 1, const Rect.fromLTRB(600, 120, 900, 180)),
        _letter(0, 1, const Rect.fromLTRB(200, 104, 900, 107)),
        _letter(1, 1, const Rect.fromLTRB(100, 120, 590, 180)),
      ],
    );
    expect(_spans(out), [(1, 600.0, 100.0)]);
  });

  test('a thin line of colour under a shown word is no letter of it: the '
      'line still goes under a hidden word in its box', () {
    // «وَالْحَبُّ ذَا» (Hisham, 55:12): the box of the shown word holds the
    // hidden one, and a line of colour under the verse, 55 wide and 15 high.
    final out = _write(
      [_word(1, 1, 55, 110, 1), _word(1, 2, 56, 67, 1)],
      hidden: (i) => i == 1,
      ink: [
        _letter(0, 1, const Rect.fromLTRB(73, 120, 110, 180)),
        _letter(0, 1, const Rect.fromLTRB(55, 165, 110, 180)),
        _letter(1, 1, const Rect.fromLTRB(56, 120, 67, 180)),
      ],
    );
    expect(_spans(out), [(1, 73.0, 56.0)]);
  });

  test('no line through a short letter of a word shown; one for a hidden word '
      'of short letters', () {
    // «إذ», whose second letter is no bigger than a mark, beside a hidden
    // word; and «ذا», hidden, whose first is (1405, page 454).
    InkPart piece(int unit, Rect r) => InkPart(
      unit,
      1,
      r,
      runs: Float32List.fromList([r.left, r.top, r.right, r.bottom]),
    );
    final units = [
      _word(1, 1, 700, 900, 1),
      _word(1, 2, 640, 690, 1),
      _word(1, 3, 100, 630, 1),
    ];
    final ink = [
      piece(0, const Rect.fromLTRB(890, 120, 900, 180)),
      piece(0, const Rect.fromLTRB(700, 162, 718, 180)),
      piece(1, const Rect.fromLTRB(672, 162, 690, 180)),
      piece(1, const Rect.fromLTRB(660, 120, 667, 180)),
      piece(2, const Rect.fromLTRB(100, 120, 630, 180)),
    ];
    final shown = _write(units, hidden: (i) => i == 1, ink: ink);
    expect(_spans(shown), [(1, 697.0, 633.0)]);
    final other = _write(units, hidden: (i) => i != 0, ink: ink);
    expect(_spans(other), [(1, 697.0, 100.0)]);
    final beside = _write(units, hidden: (i) => i == 2, ink: ink);
    expect(_spans(beside), [(1, 657.0, 100.0)]);
  });

  test('a line goes on under small letters at the end of its row', () {
    // «ءَا» stands apart, too small to be told from a mark by itself.
    final units = [
      (
        surah: 1,
        ayah: 1,
        word: 1,
        rects: [const Rect.fromLTRB(700, 110, 850, 190)],
      ),
      _word(1, 2, 100, 680, 1),
      _word(1, 3, 100, 950, 0),
    ];
    final small = ContourGeometry(
      Uint8List.fromList([
        ContourGeometry.moveVerb,
        ContourGeometry.lineVerb,
        ContourGeometry.lineVerb,
        ContourGeometry.lineVerb,
        ContourGeometry.closeVerb,
      ]),
      Float64List.fromList([832, 160, 848, 160, 848, 176, 832, 176]),
    );
    expect(small.bounds.longestSide, lessThan(_pitch * 0.2));
    final out = _write(
      units,
      ink: [
        _letter(0, 1, const Rect.fromLTRB(700, 120, 800, 180)),
        InkPart(0, 1, small.bounds, contour: small),
        _letter(1, 1, const Rect.fromLTRB(100, 120, 680, 180)),
        _letter(2, 0, const Rect.fromLTRB(100, 20, 950, 80)),
      ],
    );
    expect(_spans(out).last, (1, 848.0, 100.0));
  });
}
