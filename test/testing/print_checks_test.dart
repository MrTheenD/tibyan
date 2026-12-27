import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import 'print_checks.dart';

/// The checks of the audit find each fault they are there for: a page is
/// drawn right, and then with one thing wrong at a time.
const _w = 400, _h = 400, _pitch = 100.0;

/// Text on rows 1 to 3 of four; the first row is a header.
const _rows = <PageRow>[
  (band: Rect.fromLTRB(0, 0, 400, 100), text: false),
  (band: Rect.fromLTRB(0, 100, 400, 200), text: true),
  (band: Rect.fromLTRB(0, 200, 400, 300), text: true),
  (band: Rect.fromLTRB(0, 300, 400, 400), text: true),
];
const _marker = Rect.fromLTRB(180, 230, 220, 270);

class _Page {
  final all = Uint8List(_w * _h);
  final kept = Uint8List(_w * _h);
  final lines = Uint8List(_w * _h);
  final faint = Uint8List(_w * _h);

  static void box(Uint8List p, Rect r, int v) {
    for (var y = r.top.toInt(); y < r.bottom; y++) {
      p.fillRange(y * _w + r.left.toInt(), y * _w + r.right.toInt(), v);
    }
  }

  void stay(Rect r) {
    for (final p in [all, kept, lines, faint]) {
      box(p, r, 255);
    }
  }

  void word(Rect r) {
    box(all, r, 250);
    box(faint, r, 50);
  }

  void line(double left, double right, double y) =>
      box(lines, Rect.fromLTRB(left, y, right, y + 2), 90);

  Faults check() => checkWritingLines(
    all: Ink(all, _w),
    kept: Ink(kept, _w),
    lines: Ink(lines, _w),
    rows: _rows,
    markers: const [_marker],
    pitch: _pitch,
    opening: false,
  );

  Faults checkFaintText() => checkFaint(
    all: Ink(all, _w),
    kept: Ink(kept, _w),
    faint: Ink(faint, _w),
    strength: 0.2,
  );
}

_Page _page({bool lines = true}) {
  final p = _Page()
    ..stay(const Rect.fromLTRB(100, 30, 300, 70))
    ..stay(_marker)
    ..word(const Rect.fromLTRB(20, 130, 380, 170))
    ..word(const Rect.fromLTRB(230, 230, 380, 270))
    ..word(const Rect.fromLTRB(20, 230, 170, 270))
    ..word(const Rect.fromLTRB(120, 330, 280, 370));
  if (lines) {
    p
      ..line(20, 380, 163)
      ..line(230, 380, 263)
      ..line(20, 170, 263)
      ..line(120, 280, 363);
  }
  return p;
}

void main() {
  test('a page as it must be has no fault', () {
    expect(_page().check(), isEmpty);
    expect(_page().checkFaintText(), isEmpty);
  });

  void fails(String what, void Function(_Page) spoil, String says) =>
      test('found: $what', () {
        final p = _page();
        spoil(p);
        expect(p.check().join('; '), contains(says));
      });

  fails(
    'a row without its line',
    (p) => _Page.box(p.lines, const Rect.fromLTRB(0, 163, 400, 165), 0),
    'no line on the row',
  );
  fails('a row with two', (p) => p.line(20, 380, 140), 'a second line');
  fails('a line on the header', (p) => p.line(20, 90, 50), 'not on a row');
  fails(
    'a line through the marker',
    (p) => p.line(170, 230, 263),
    'the line touches the marker',
  );
  fails(
    'a line that reaches the marker',
    (p) => p.line(170, 180, 263),
    'the line touches the marker',
  );
  fails(
    'a line broken where no marker is',
    (p) => _Page.box(p.lines, const Rect.fromLTRB(200, 163, 230, 165), 0),
    'broken at',
  );
  fails(
    'a line shorter than its text',
    (p) => _Page.box(p.lines, const Rect.fromLTRB(0, 163, 80, 165), 0),
    'no line under its text',
  );
  fails(
    'a short row\'s line as wide as the page',
    (p) => p.line(20, 380, 363),
    'past its text',
  );
  fails(
    'a line out of the page\'s text',
    (p) => p.line(2, 380, 163),
    'past the page\'s text',
  );
  fails('a line not level with the others in its row', (p) {
    _Page.box(p.lines, const Rect.fromLTRB(0, 163, 400, 165), 0);
    p.line(20, 380, 190);
  }, 'of a row under its row');
  fails(
    'text left',
    (p) => _Page.box(p.lines, const Rect.fromLTRB(30, 130, 40, 170), 250),
    'px high',
  );
  fails(
    'a marker spoilt',
    (p) => _Page.box(p.lines, const Rect.fromLTRB(190, 240, 200, 250), 0),
    'kept ink gone',
  );
  fails(
    'a marker drawn darker than it is',
    (p) => _Page.box(p.all, const Rect.fromLTRB(190, 240, 200, 250), 200),
    'kept ink darker',
  );
  fails(
    'a row of text the verses do not have',
    (p) => _Page.box(p.all, const Rect.fromLTRB(20, 30, 90, 70), 250),
    'the verses say no text',
  );

  test('found: faint text missing, too dark, or its marker weak', () {
    for (final (r, v) in const [
      (Rect.fromLTRB(30, 140, 40, 150), 0),
      (Rect.fromLTRB(30, 140, 40, 150), 80),
      (Rect.fromLTRB(190, 240, 200, 250), 50),
      (Rect.fromLTRB(2, 2, 6, 6), 50),
    ]) {
      final p = _page();
      _Page.box(p.faint, r, v);
      expect(p.checkFaintText(), isNotEmpty);
    }
  });

  test('what is kept of a printed page is told from its faint text', () {
    final p = _page();
    final k = keptOf(Ink(p.all, _w), Ink(p.faint, _w), 0.2);
    expect(k.at, p.kept);
    expect(
      checkKeptPlaces(k, const [Rect.fromLTRB(100, 30, 300, 70), _marker]),
      isEmpty,
    );
    // Faint text a little too dark is not hidden by it: the page with lines
    // has nothing there.
    _Page.box(p.faint, const Rect.fromLTRB(30, 140, 40, 150), 66);
    final dark = Ink(p.faint, _w);
    expect(
      checkFaint(
        all: Ink(p.all, _w),
        kept: withoutLines(
          Ink(p.lines, _w),
          keptOf(Ink(p.all, _w), dark, 0.2),
          const [Rect.fromLTRB(100, 30, 300, 70), _marker],
        ),
        faint: dark,
        strength: 0.2,
      ),
      isNotEmpty,
    );
    // The header alone: the marker is then text left.
    expect(
      checkKeptPlaces(k, const [Rect.fromLTRB(100, 30, 300, 70)]),
      isNotEmpty,
    );
  });

  test('the light rim of a line is no kept ink; a marker\'s is', () {
    const places = [Rect.fromLTRB(100, 30, 300, 70), _marker];
    final p = _page();
    final k = keptOf(Ink(p.all, _w), Ink(p.faint, _w), 0.2);
    _Page.box(p.lines, const Rect.fromLTRB(20, 165, 380, 166), 12);
    expect(withoutLines(Ink(p.lines, _w), k, places).at, p.kept);
    final weak = Uint8List.fromList(k.at);
    _Page.box(weak, const Rect.fromLTRB(190, 240, 200, 250), 244);
    expect(withoutLines(Ink(p.lines, _w), Ink(weak, _w), places).at, p.kept);
  });

  test('found: a marker taken for text on both pages, or weak on both', () {
    final all = Ink(_page().all, _w);
    expect(checkMarkers(all, Ink(_page().kept, _w), const [_marker]), isEmpty);
    for (final v in const [0, 200]) {
      final p = _page();
      _Page.box(p.kept, _marker, v);
      expect(checkMarkers(all, Ink(p.kept, _w), const [_marker]), isNotEmpty);
      // A letter said to be all over it hides no such fault.
      expect(
        checkMarkers(all, Ink(p.kept, _w), const [
          _marker,
        ], letter: (_, _, _) => true),
        isNotEmpty,
      );
    }
  });

  test('the tip of a letter that reaches into a marker is not its ink; the '
      'same loss with no letter there is found', () {
    final all = Ink(_page().all, _w);
    final p = _page();
    final c = _marker.center;
    final tip = Rect.fromLTWH(c.dx.roundToDouble(), c.dy.roundToDouble(), 2, 2);
    // Ink there on the page that is not on the one without its text.
    final page = Uint8List.fromList(all.at);
    _Page.box(page, tip, 255);
    _Page.box(p.kept, tip, 0);
    Faults on(bool letter) => checkMarkers(
      Ink(page, _w),
      Ink(p.kept, _w),
      const [_marker],
      letter: (_, x, y) =>
          letter && tip.contains(Offset(x.toDouble(), y.toDouble())),
    );
    expect(on(true), isEmpty);
    expect(on(false), isNotEmpty);
  });

  test('two drawings of one page: a mark moved, gone or added is found; '
      'softer edges are not', () {
    final a = Ink(_page().all, _w);
    Ink b(void Function(_Page) change) {
      final p = _page();
      change(p);
      return Ink(p.all, _w);
    }

    expect(checkSame(a, b((_) {}), 'x'), isEmpty);
    expect(
      checkSame(
        a,
        b((p) => _Page.box(p.all, const Rect.fromLTRB(20, 130, 21, 170), 130)),
        'x',
      ),
      isEmpty,
    );
    expect(
      checkSame(
        a,
        b((p) => _Page.box(p.all, const Rect.fromLTRB(5, 5, 8, 8), 255)),
        'x',
      ),
      isNotEmpty,
    );
    expect(
      checkSame(
        a,
        b((p) => _Page.box(p.all, const Rect.fromLTRB(20, 130, 24, 170), 0)),
        'x',
      ),
      isNotEmpty,
    );
  });
}
