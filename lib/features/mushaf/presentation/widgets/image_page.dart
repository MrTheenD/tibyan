import 'dart:async';

import 'fasil_bookmarks.dart';

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals, setEquals;
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/settings/app_settings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../hifz/domain/memorize_session.dart' show MemoWord;
import '../../data/page_ink.dart';
import '../../data/tajweed.dart';
import '../../data/writing_lines.dart';
import '../../mushaf_providers.dart';
import '../fit_width_scroll.dart';
import 'hidden_words.dart';
import 'mushaf_page.dart';
import 'page_interaction.dart';

/// The lines of one page image, in image pixels. Shared by the editions
/// drawn from page images (Madina 1405H and Shamarly).
class PageGeometry {
  const PageGeometry({
    required this.ink,
    required this.centres,
    required this.slots,
    required this.bandTops,
    required this.bandBottoms,
    required this.boxHalfHeight,
    this.overflow = const {},
    this.inkAbove = 0,
    this.inkBelow = 0,
    this.whole = false,
    this.inkWithoutHeader,
    this.ownInk,
  });

  /// This page's own ink (image px), when known: a page fitted to the
  /// height is cropped to it rather than to [ink], which covers every page
  /// of the edition, and so is drawn larger.
  final Rect? ownInk;

  /// The part of the image drawn; cropping to it never cuts a mark.
  final Rect ink;

  /// Same, when the ornate frame names the surah and the printed header is
  /// left out (opening pages).
  final Rect? inkWithoutHeader;

  /// Image y of each line's centre, and the line slot (0-based, may be
  /// fractional: a two-slot surah header sits between its slots) where
  /// that centre lands on screen.
  final List<double> centres;
  final List<double> slots;

  /// Image rows drawn by each line (between the cuts to its neighbours).
  final List<double> bandTops;
  final List<double> bandBottoms;

  /// Ink crossing a cut, by the line it belongs to.
  final Map<int, List<Rect>> overflow;

  /// How far the ink of the first and last lines reaches beyond their
  /// centres, over all pages of the edition.
  final double inkAbove;
  final double inkBelow;

  /// Half the height of a highlight box around a line's centre.
  final double boxHalfHeight;

  /// Scale the page as a whole instead of spreading its lines.
  final bool whole;

  int get lines => centres.length;

  /// From one line to the next.
  double get pitch => boxHalfHeight / 0.42;

  /// The lines as the ink of the page is read by them.
  InkLines get inkLines => InkLines(
    tops: bandTops,
    bottoms: bandBottoms,
    whole: whole,
    overflow: [
      for (final MapEntry(key: line, value: rects) in overflow.entries)
        for (final r in rects) (line, r),
    ],
  );
}

/// Room a page spread in strips keeps above its first line and below its
/// last, so no ink is cut: the lines' own reach ([inkAbove], [inkBelow],
/// image px) beyond half a slot. Zero when the page is scaled as a whole.
EdgeInsets stripPadding(
  Size size, {
  required Rect ink,
  required int lines,
  required double inkAbove,
  required double inkBelow,
}) {
  final byWidth = size.width / ink.width;
  if (byWidth >= size.height / ink.height) return EdgeInsets.zero;
  double pad(double reach) {
    final need = reach * byWidth - size.height / lines / 2 + 3;
    return need > 0 ? need : 0;
  }

  return EdgeInsets.only(top: pad(inkAbove), bottom: pad(inkBelow));
}

/// Where a page image goes on screen. Normal pages fill the width, and
/// their lines spread evenly over the full height, so the page fills the
/// screen without stretching the calligraphy. Opening pages and screens
/// wider than the page are scaled as a whole instead.
class StripLayout implements LinePlaces {
  StripLayout(
    this.size,
    this.g, {
    bool withoutHeader = false,
    bool stretch = false,
    this.fill,
  }) {
    final shared = withoutHeader ? (g.inkWithoutHeader ?? g.ink) : g.ink;
    // Focus mode's full stretch scales a text page on both axes to the
    // room: never in strips.
    final full = fill == PageFill.full && !g.whole;
    strips =
        !full &&
        !g.whole &&
        size.width / shared.width < size.height / shared.height;
    // Fitted to the height, a page is cropped to its own ink with a margin
    // (never past the shared crop, which never cuts a mark).
    final own = g.ownInk;
    ink = stretch && !strips && !g.whole && own != null
        ? own.inflate(ownInkMargin).intersect(shared)
        : shared;
    final byWidth = size.width / ink.width;
    final byHeight = size.height / ink.height;
    scale = full
        ? byHeight
        : strips || byWidth < byHeight
        ? byWidth
        : byHeight;
    // A text page fitted to the height (a page of a two-page spread, a
    // wide window) is stretched across toward the frame, a little.
    // Only where the page itself is drawn by this layout ([stretch]): the
    // new edition draws its own and uses this one for touches. In focus
    // mode [fill] decides instead, for every edition alike.
    final widen = fill == null ? stretch : fill == PageFill.stretch;
    scaleX = full
        ? byWidth
        : widen && !strips && !g.whole
        ? math.min(byWidth, scale * (1 + maxStretch))
        : scale;
    offset = Offset(
      (size.width - ink.width * scaleX) / 2,
      (size.height - ink.height * scale) / 2,
    );
  }

  /// Focus mode's choice of how the page fills the room; null outside it.
  final PageFill? fill;

  /// How much wider than tall a page fitted to the height may be drawn,
  /// to fill the width: enough for a spread's pages, not enough to change
  /// the calligraphy's look.
  static const maxStretch = 0.12;

  /// Room kept around a page's own ink (image px): its marks stay clear of
  /// the frame.
  static const ownInkMargin = 8.0;

  final Size size;
  final PageGeometry g;
  late final Rect ink;

  /// Image px to screen: [scale] down (and across in strips), [scaleX]
  /// across when the page is fitted to the height.
  late final double scale;
  late final double scaleX;
  late final bool strips;
  late final Offset offset;

  int get _lines => g.lines;

  /// Image region drawn by line [j]: its band, less neighbours' ink that
  /// reaches in, plus its own ink that reaches out.
  ///
  /// A neighbour's box that cannot reach this line's area cannot change
  /// it, so it is skipped: on the Shamarly pages that is most of the
  /// boxes, and [Path.combine] is costly.
  Path _region(int j) {
    final band = Rect.fromLTRB(
      ink.left,
      g.bandTops[j],
      ink.right,
      g.bandBottoms[j],
    );
    var area = band;
    for (final r in g.overflow[j] ?? const <Rect>[]) {
      area = area.expandToInclude(r);
    }
    if (!area.isFinite) area = band;
    var p = Path()..addRect(band);
    for (final e in g.overflow.entries) {
      final own = e.key == j;
      for (final r in e.value) {
        if (!own && !r.overlaps(area)) continue;
        p = Path.combine(
          own ? PathOperation.union : PathOperation.difference,
          p,
          Path()..addRect(r),
        );
      }
    }
    return p;
  }

  /// The clip path of each line, built once. Building them inside
  /// [paint] cost milliseconds on every repaint.
  late final List<Path> _regions = List.generate(_lines, _region);

  /// Room kept above the first line and below the last, so no line is cut.
  late final EdgeInsets _pads = stripPadding(
    size,
    ink: ink,
    lines: _lines,
    inkAbove: g.inkAbove,
    inkBelow: g.inkBelow,
  );
  double get _padTop => _pads.top;
  double get _padBottom => _pads.bottom;

  double get _slot => (size.height - _padTop - _padBottom) / _lines;

  double _slotCentre(double pos) => _padTop + (pos + 0.5) * _slot;

  /// Line centre on the image.
  double centre(int j) => g.centres[j];

  (double, double) band(int j) => (g.bandTops[j], g.bandBottoms[j]);

  int lineOfImageY(double y) {
    var j = 0;
    while (j < _lines - 1 && y > g.bandBottoms[j]) {
      j++;
    }
    return j;
  }

  @override
  Offset toScreen(Offset p, {int? line}) {
    if (!strips) {
      return Offset(
        (p.dx - ink.left) * scaleX + offset.dx,
        (p.dy - ink.top) * scale + offset.dy,
      );
    }
    final j = line ?? lineOfImageY(p.dy);
    return Offset(
      (p.dx - ink.left) * scale,
      _slotCentre(g.slots[j]) + (p.dy - g.centres[j]) * scale,
    );
  }

  @override
  double get pixels => math.min(scale, scaleX);

  @override
  Rect bandOf(int j) =>
      Rect.fromLTRB(ink.left, g.bandTops[j], ink.right, g.bandBottoms[j]);

  @override
  void atLine(Canvas canvas, int j, void Function(Canvas) draw) {
    final o = toScreen(Offset.zero, line: j);
    canvas
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(scaleX, scale);
    draw(canvas);
    canvas.restore();
  }

  /// Where a touch passes from line j to line j + 1 on screen: halfway
  /// across the gap between their bands as drawn. Slots can be fractional
  /// (a surah header), so a slot's index is not its line's.
  late final List<double> _screenCuts = [
    for (var j = 0; j < _lines - 1; j++)
      (toScreen(Offset(0, g.bandBottoms[j]), line: j).dy +
              toScreen(Offset(0, g.bandTops[j + 1]), line: j + 1).dy) /
          2,
  ];

  /// The line drawn nearest screen y [y].
  int lineAt(double y) {
    if (!strips) return lineOfImageY(toImage(Offset(0, y)).dy);
    var j = 0;
    while (j < _lines - 1 && y > _screenCuts[j]) {
      j++;
    }
    return j;
  }

  /// In strips, a touch in the gap around a line is taken to the nearest
  /// edge of that line's band: the screen there has no image of its own.
  Offset toImage(Offset p) {
    if (!strips) {
      return Offset(
        (p.dx - offset.dx) / scaleX + ink.left,
        (p.dy - offset.dy) / scale + ink.top,
      );
    }
    final j = lineAt(p.dy);
    return Offset(
      p.dx / scale + ink.left,
      (g.centres[j] + (p.dy - _slotCentre(g.slots[j])) / scale).clamp(
        g.bandTops[j],
        g.bandBottoms[j],
      ),
    );
  }

  /// The piece of [pieces] (image px) a touch at [p] (screen) selects, by
  /// its index: on the line drawn nearest the touch, the piece under it,
  /// or else the nearest across. Null off the text: on a line with no
  /// pieces (a surah header, the basmala), past either end of a line's
  /// text by more than [slop] (image px), or outside the drawn image.
  ///
  /// Pages scaled whole by their nature (the opening pages) find their
  /// lines from the pieces' rows instead of the line grid, which they do
  /// not all follow: by [lines], the printed line of each piece, or else
  /// by [wordRows].
  int? pieceAt(
    Offset p,
    List<Rect> pieces, {
    List<int> lines = const [],
    double slop = 0,
  }) {
    final screen = [for (final r in pieces) toScreenRect(r)];
    final reach = slop * scale;
    final List<int> lineOf;
    final int line;
    if (!g.whole) {
      if (!strips) {
        final y = toImage(p).dy;
        if (y < ink.top || y > ink.bottom) return null;
      }
      lineOf = [for (final r in pieces) lineOfImageY(r.center.dy)];
      line = lineAt(p.dy);
    } else {
      final List<int> keys;
      if (lines.length == pieces.length) {
        keys = lines;
      } else {
        final rows = wordRows(pieces);
        int rowOf(Rect r) {
          var best = 0;
          for (var i = 1; i < rows.length; i++) {
            if ((rows[i].center.dy - r.center.dy).abs() <
                (rows[best].center.dy - r.center.dy).abs()) {
              best = i;
            }
          }
          return best;
        }

        keys = [for (final r in pieces) rowOf(r)];
      }
      // Each row's extent on screen, top to bottom; a touch belongs to
      // the row it is on, or halfway across the gap to the next.
      final extent = <int, Rect>{};
      for (final (i, k) in keys.indexed) {
        extent[k] = extent[k]?.expandToInclude(screen[i]) ?? screen[i];
      }
      final rows = extent.entries.toList()
        ..sort((a, b) => a.value.center.dy.compareTo(b.value.center.dy));
      if (rows.isEmpty ||
          p.dy < rows.first.value.top - reach ||
          p.dy > rows.last.value.bottom + reach) {
        return null;
      }
      var i = 0;
      while (i < rows.length - 1 &&
          p.dy > (rows[i].value.bottom + rows[i + 1].value.top) / 2) {
        i++;
      }
      lineOf = keys;
      line = rows[i].key;
    }
    final on = [
      for (var i = 0; i < pieces.length; i++)
        if (lineOf[i] == line) i,
    ];
    if (on.isEmpty) return null;
    final left = on.map((i) => screen[i].left).reduce(math.min);
    final right = on.map((i) => screen[i].right).reduce(math.max);
    if (p.dx < left - reach || p.dx > right + reach) return null;
    double distance(int i) {
      final r = screen[i];
      return math.max(0, math.max(r.left - p.dx, p.dx - r.right));
    }

    // Glyphs can overlap across: of two under the touch, the one whose
    // centre is nearer.
    double off(int i) => (screen[i].center - p).distance;
    return on.reduce(
      (a, b) =>
          distance(b) < distance(a) ||
              (distance(b) == distance(a) && off(b) < off(a))
          ? b
          : a,
    );
  }

  Rect toScreenRect(Rect r) {
    final line = lineOfImageY(r.center.dy);
    return Rect.fromPoints(
      toScreen(r.topLeft, line: line),
      toScreen(r.bottomRight, line: line),
    );
  }

  /// One framed box per line around [pieces] (image px), on screen.
  List<Rect> frames(Iterable<Rect> pieces) => [
    for (final b in lineBoxes(
      pieces,
      lineOf: (r) => lineOfImageY(r.center.dy),
      centre: centre,
      halfHeight: g.boxHalfHeight,
      band: band,
    ))
      toScreenRect(b),
  ];

  /// Tight per-line boxes around the actual glyph [pieces] (image px), on
  /// screen — avoids snapping to nominal 15-line grid centres (which shift
  /// highlights vertically on opening pages 1–2 and on lines whose ink sits
  /// below the grid midpoint).
  List<Rect> glowFrames(Iterable<Rect> pieces) {
    final list = pieces.toList();
    if (list.isEmpty) return const [];
    if (g.whole) {
      return [
        for (final r in wordRows(list))
          Rect.fromPoints(
            toScreen(r.inflate(2).topLeft),
            toScreen(r.inflate(2).bottomRight),
          ),
      ];
    }
    final spans = <int, Rect>{};
    for (final r in list) {
      final j = lineOfImageY(r.center.dy);
      final cur = spans[j];
      spans[j] = cur == null ? r : cur.expandToInclude(r);
    }
    final minHalf = g.boxHalfHeight * 0.85;
    return [
      for (final MapEntry(key: j, value: b) in spans.entries)
        () {
          final cy = b.center.dy;
          final (topBound, bottomBound) = band(j);
          final top = math.max(math.min(b.top, cy - minHalf), topBound + 1);
          final bottom = math.min(
            math.max(b.bottom, cy + minHalf),
            bottomBound - 1,
          );
          final r = Rect.fromLTRB(b.left, top, b.right, bottom);
          return Rect.fromPoints(
            toScreen(r.topLeft, line: j),
            toScreen(r.bottomRight, line: j),
          );
        }(),
    ];
  }

  /// [emphasis] lines (the basmala) are drawn a little larger and bolder.
  void paint(
    Canvas canvas,
    ui.Image image,
    Paint paint, {
    Set<int> emphasis = const {},
  }) {
    if (!strips) {
      canvas.drawImageRect(
        image,
        ink,
        Rect.fromLTWH(
          offset.dx,
          offset.dy,
          ink.width * scaleX,
          ink.height * scale,
        ),
        paint,
      );
      return;
    }
    for (var j = 0; j < _lines; j++) {
      final at = _slotCentre(g.slots[j]);
      canvas.save();
      if (emphasis.contains(j)) {
        final c = Offset(size.width / 2, at);
        canvas.translate(c.dx, c.dy);
        canvas.scale(1.12);
        canvas.translate(-c.dx, -c.dy);
      }
      // Image pixels to screen, for this line.
      canvas.translate(-ink.left * scale, at - g.centres[j] * scale);
      canvas.scale(scale);
      canvas.clipPath(_regions[j]);
      if (emphasis.contains(j)) {
        for (final dx in const [-1.8, 1.8]) {
          canvas.drawImage(image, Offset(dx, 0), paint);
        }
      }
      canvas.drawImage(image, Offset.zero, paint);
      canvas.restore();
    }
  }
}

/// What an edition supplies to draw one page image.
class ImagePageData {
  const ImagePageData({
    required this.image,
    required this.geometry,
    required this.pieces,
    required this.markers,
    this.hitSlop = 0,
    this.pieceLines = const [],
    this.alphaInk = true,
  });

  final ui.Image image;
  final PageGeometry geometry;

  /// Boxes of the verses on the page (image px), in reading order.
  final List<(VerseKey, Rect)> pieces;

  /// Verse-end marker boxes (image px).
  final Map<VerseKey, Rect> markers;

  /// How far around a piece a touch still selects its verse.
  final double hitSlop;

  /// The printed line of each piece, in the order of [pieces]; empty
  /// when unknown (lines are then found from the boxes' positions).
  final List<int> pieceLines;

  /// The ink is the image's alpha (transparent paper). False for opaque
  /// scans, whose ink is taken from their darkness instead.
  final bool alphaInk;
}

/// A colour filter that draws the page's ink in [color].
ColorFilter inkFilter(Color color, {required bool alphaInk}) => alphaInk
    ? ColorFilter.mode(color, BlendMode.srcIn)
    // Opaque scan: dark = ink, light = paper (transparent). The ramp is
    // steep: the scan's tinted paper (luminance 225 and up) drops out
    // completely, and its grey antialiased stroke edges are curved toward
    // full ink, so the upscaled Shamarly pages read dark and crisp instead
    // of faint (a luminance of 144 gives 64% ink; it gave 55%).
    : ColorFilter.matrix([
        0, 0, 0, 0, color.r * 255, //
        0, 0, 0, 0, color.g * 255,
        0, 0, 0, 0, color.b * 255,
        -0.299 * 2, -0.587 * 2, -0.114 * 2, 0, 255 * 2 - 60,
      ]);

/// How a page image is scaled to the screen. The opaque scans (Shamarly,
/// 886 px wide) are enlarged on most phones and get the best filter
/// (bicubic where the renderer has it); the alpha-ink pages are near the
/// screen's size already.
FilterQuality pageFilterQuality({required bool alphaInk}) =>
    alphaInk ? FilterQuality.medium : FilterQuality.high;

/// One page drawn from a page image (unchanged), coloured for the current
/// mode, with the verses highlighted from their boxes.
class ImageMushafPage extends ConsumerStatefulWidget {
  const ImageMushafPage({
    super.key,
    required this.page,
    required this.interaction,
    required this.load,
  });

  final int page;
  final PageInteraction interaction;
  final Future<ImagePageData> Function(WidgetRef ref, int page) load;

  /// Pages read ahead of being shown ([warm]), by edition loader and page:
  /// three at most, each a decoded page image.
  static final _warmed = <(Object, int), Future<ImagePageData>>{};
  static const _warmedMax = 3;

  /// Reads and decodes [page] now with [fetch] (for [load]), for the home
  /// screen's «متابعة القراءة»: the page's widget takes it when built.
  static Future<void> warm(
    Object load,
    int page,
    Future<ImagePageData> Function() fetch,
  ) {
    final key = (load, page);
    final hit = _warmed[key];
    if (hit != null) return hit.then((_) {});
    final data = fetch();
    _warmed[key] = data;
    while (_warmed.length > _warmedMax) {
      final oldest = _warmed.keys.first;
      unawaited(
        _warmed
            .remove(oldest)!
            .then((d) => d.image.dispose(), onError: (Object _) {}),
      );
    }
    return data.then((_) {}, onError: (Object _) => _warmed.remove(key));
  }

  @override
  ConsumerState<ImageMushafPage> createState() => _ImageMushafPageState();
}

class _ImageMushafPageState extends ConsumerState<ImageMushafPage> {
  late Future<ImagePageData> _load;
  ui.Image? _image;

  @override
  void initState() {
    super.initState();
    _load = _fetch();
  }

  @override
  void didUpdateWidget(ImageMushafPage old) {
    super.didUpdateWidget(old);
    if (old.page != widget.page) _load = _fetch();
  }

  @override
  void dispose() {
    _image?.dispose();
    _mask.dispose();
    super.dispose();
  }

  /// The words hidden, erased from the page's ink; see [HiddenWordsMask].
  final _mask = HiddenWordsMask();

  /// Whose each mark of the page is, for [_inkKey] (the page, the words).
  PageInk? _ink;
  (ImagePageData, Object)? _inkKey;
  final _writing = WritingLinesMemo();

  /// Reads the page's ink once per page, on a worker isolate, when words
  /// are first hidden.
  Future<void> _readInk(
    ImagePageData data,
    Object words,
    List<InkUnit> units,
    InkLines lines,
  ) async {
    final key = (data, words);
    if (_inkKey == key) return;
    _inkKey = key;
    _ink = null;
    try {
      final ink = await readImageInk(
        data.image,
        units,
        lines,
        markers: [...data.markers.values],
        alphaInk: data.alphaInk,
        page: '${ref.read(editionProvider).name}/${widget.page}',
      );
      if (mounted && _inkKey == key) setState(() => _ink = ink);
    } catch (e) {
      // The words' boxes stand for their ink.
      debugPrint('page ink ${widget.page}: $e');
    }
  }

  Future<ImagePageData> _fetch() async {
    final warmed = ImageMushafPage._warmed.remove((widget.load, widget.page));
    ImagePageData data;
    if (warmed == null) {
      data = await widget.load(ref, widget.page);
    } else {
      try {
        data = await warmed;
      } on Object {
        if (!mounted) rethrow;
        data = await widget.load(ref, widget.page);
      }
    }
    if (!mounted) {
      // Turned away from before it was read: nothing draws it.
      data.image.dispose();
      return data;
    }
    _image?.dispose();
    _image = data.image;
    return data;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return FutureBuilder(
      future: _load,
      builder: (context, snap) {
        if (!snap.hasData) {
          // The bare page ground while the page is read (prepared
          // ahead, it is a moment): no spinner flashing in a turn or an
          // opening.
          return Semantics(
            label: AppLocalizations.of(context).loadingPage('${widget.page}'),
            child: const SizedBox.expand(),
          );
        }
        final data = snap.data!;
        final x = widget.interaction;
        final l = AppLocalizations.of(context);
        final markers = data.markers;
        return LayoutBuilder(
          builder: (context, box) {
            MushafPage.debugLayouts++;
            final layout = StripLayout(
              box.biggest,
              data.geometry,
              withoutHeader: x.ornateOpening,
              stretch: true,
              fill: x.fill,
            );
            // By the line first: the screen between two lines, and between
            // two words, belongs to the nearest.
            final rects = [for (final (_, r) in data.pieces) r];
            VerseKey? verseAt(Offset local) {
              final i = layout.pieceAt(
                local,
                rects,
                lines: data.pieceLines,
                slop: data.hitSlop,
              );
              return i == null ? null : data.pieces[i].$1;
            }

            VerseKey? markerAt(Offset local) {
              final point = layout.toImage(local);
              for (final e in markers.entries) {
                if (e.value.inflate(8).contains(point)) return e.key;
              }
              return null;
            }

            Iterable<Rect> piecesOf(bool Function(VerseKey) test) => [
              for (final (k, r) in data.pieces)
                if (test(k)) r,
            ];

            // Hidden words: the page's text in words, what hides, and the
            // ink of each, read once hiding begins.
            var units = const <InkUnit>[];
            List<UnitState>? states;
            final g = data.geometry;
            final inkLines = g.inkLines;
            if (x.hidden != null || x.coveredWords.isNotEmpty) {
              final words =
                  ref.watch(pageWordBoxesProvider(widget.page)).value ??
                  const <MemoWord, List<Rect>>{};
              units = inkUnitsOf(words, [
                for (final (k, r) in data.pieces)
                  if (r != markers[k]) (k, r),
              ]);
              states = unitStates(x, units);
              if (states != null) _readInk(data, words, units, inkLines);
            }
            final pageInk = _inkKey?.$1 == data ? _ink : null;

            final selected = piecesOf(x.selection.contains).toList();
            final handles = <Widget>[];
            if (selected.isNotEmpty && x.showHandles) {
              final first = layout.toScreenRect(selected.first);
              final last = layout.toScreenRect(selected.last);
              void drag(bool start, Offset global) {
                final ro = context.findRenderObject();
                if (ro is! RenderBox) return;
                final v = verseAt(ro.globalToLocal(global));
                if (v != null) x.onHandleDrag(start, v);
              }

              handles
                ..add(
                  Positioned(
                    left: first.right - 22,
                    top: first.top - 34,
                    child: SelectionHandle(
                      start: true,
                      label: l.selectionStart,
                      onDrag: (g) => drag(true, g),
                    ),
                  ),
                )
                ..add(
                  Positioned(
                    left: last.left - 22,
                    top: last.bottom - 10,
                    child: SelectionHandle(
                      start: false,
                      label: l.selectionEnd,
                      onDrag: (g) => drag(false, g),
                    ),
                  ),
                );
            }
            final remove = x.onShadeRemove;
            if (remove != null && x.shaded.isNotEmpty) {
              for (final k in shadeRunStarts([
                for (final (k, _) in data.pieces) k,
              ], x.shaded)) {
                final r = layout.toScreenRect(
                  data.pieces.firstWhere((p) => p.$1 == k).$2,
                );
                handles.add(
                  Positioned(
                    key: ValueKey('shade-remove-${k.surah}:${k.ayah}'),
                    left: r.right - 19,
                    top: r.top - 27,
                    child: ShadeRemoveButton(
                      color: tokens.colors.goldText,
                      label: l.reflectionRemove,
                      onTap: () => remove(k),
                    ),
                  ),
                );
              }
            }
            return Stack(
              clipBehavior: Clip.none,
              children: [
                // Where the text is, for the fawasil to keep off it.
                Positioned.fill(
                  child: FasilTextBlock(
                    rect: textBlockOf(
                      [
                        for (final (_, r) in data.pieces)
                          layout.toScreenRect(r),
                      ],
                      firstLineTop: data.geometry.lines == 0
                          ? null
                          : layout
                                .toScreen(
                                  Offset(0, data.geometry.bandTops.first),
                                  line: 0,
                                )
                                .dy,
                    ),
                  ),
                ),
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (d) {
                      if (x.onPick != null) {
                        return x.onPick!(
                          layout.toImage(d.localPosition),
                          verseAt(d.localPosition),
                        );
                      }
                      if (x.hidden != null) {
                        final v = verseAt(d.localPosition);
                        if (v != null) {
                          x.onHiddenTap?.call(v);
                          return;
                        }
                      }
                      final m = markerAt(d.localPosition);
                      if (m != null) return x.onMarkerTap(m);
                      final v = x.onVerseTap == null
                          ? null
                          : verseAt(d.localPosition);
                      v != null
                          ? x.onVerseTap!(v, layout.toImage(d.localPosition))
                          : x.onTap();
                    },
                    onLongPressStart: (d) {
                      if (x.onPickDrag case final drag?) {
                        final p = layout.toImage(d.localPosition);
                        return drag(p, p);
                      }
                      final v = verseAt(d.localPosition);
                      v != null
                          ? x.onVerseLongPress(v)
                          : x.onPageLongPress?.call();
                    },
                    onLongPressMoveUpdate: x.onPickDrag == null
                        ? null
                        : (d) => x.onPickDrag!(
                            layout.toImage(
                              d.localPosition - d.localOffsetFromOrigin,
                            ),
                            layout.toImage(d.localPosition),
                          ),
                    child: Semantics(
                      label: l.pageOf('${widget.page}'),
                      image: true,
                      sortKey: const OrdinalSortKey(0),
                      child: CustomPaint(
                        size: box.biggest,
                        foregroundPainter: x.wordOverlay == null
                            ? null
                            : _WordOverlayPainter(
                                overlay: x.wordOverlay!,
                                toScreen: layout.toScreenRect,
                              ),
                        painter: _ImagePagePainter(
                          image: data.image,
                          alphaInk: data.alphaInk,
                          layout: layout,
                          writing: [
                            if (states != null &&
                                x.hiddenPlace == HiddenPlace.lines)
                              for (final (:row, :from, :to) in _writing(
                                (_inkKey, pageInk),
                                states,
                                () => writingLinesOn(
                                  units: units,
                                  states: states!,
                                  lines: inkLines,
                                  centres: g.centres,
                                  pitch: g.pitch,
                                  markers: markers.values,
                                  ink: pageInk,
                                ),
                              ))
                                (
                                  layout.toScreen(from, line: row),
                                  layout.toScreen(to, line: row),
                                ),
                          ],
                          writingColor: tokens.colors.muted.withValues(
                            alpha: 0.6,
                          ),
                          faint: x.hiddenPlace == HiddenPlace.faint,
                          // Opaque scans are always recoloured, so their
                          // tinted paper never shows on ours.
                          ink: tokens.mode.isLight && data.alphaInk
                              ? null
                              : tokens.colors.ink,
                          highlight: tokens.colors.highlight,
                          touchColor: x.touchColor,
                          shadeColor: x.shadeColor,
                          shaded: x.shaded.isEmpty
                              ? const []
                              : layout.frames(piecesOf(x.shaded.contains)),
                          touched: x.touched == null
                              ? const []
                              : layout.frames(piecesOf((k) => k == x.touched)),
                          word: x.activeWord == null
                              ? null
                              : layout.frames([x.activeWord!]).first.widen(2),
                          selected: layout.frames(selected),
                          look: x.markerLook,
                          markers: [
                            for (final e in markers.entries)
                              (
                                layout.toScreenRect(e.value),
                                e.key.ayah,
                                x.marks[e.key],
                              ),
                          ],
                          erase: states == null
                              ? null
                              : (
                                  mask: _mask,
                                  lines: inkLines,
                                  units: units,
                                  states: states,
                                  ink: pageInk,
                                  place: (box.biggest, x.fill, data),
                                ),
                          // Until the ink is read, which holds them.
                          markerPixels: states == null || pageInk != null
                              ? const []
                              : [
                                  for (final e in markers.entries)
                                    (e.value, layout.toScreenRect(e.value)),
                                ],
                          divineNames: x.divineNames,
                          divineColor: x.divineColor,
                          tajweed: tajweedOf(x),
                          wordTints: x.wordTints,
                          emphasis: x.emphasisLines,
                          rings: [
                            for (final e in markers.entries)
                              if (x.marks.containsKey(e.key))
                                (layout.toScreenRect(e.value), x.marks[e.key]!),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                ...verseSemanticNodes(
                  x,
                  verseAreas([
                    for (final (k, r) in data.pieces)
                      (k, layout.toScreenRect(r)),
                  ]),
                  markAction: l.markThisVerse,
                  listenAction: l.listenFromVerse,
                  tafsirAction: l.tafsirTitle,
                ),
                ...verseMarkLayers(
                  x,
                  glow: x.glow == null
                      ? const []
                      : layout.glowFrames(piecesOf((k) => k == x.glow)),
                  selection: x.selectionMark == null
                      ? const []
                      : layout.frames(selected),
                ),
                ...handles,
                if (x.follow case final f?)
                  Positioned.fromRect(
                    rect: layout.toScreenRect(f),
                    child: FollowMark(rect: f),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

/// Tajweed colouring of an image page: each coloured box (image px) with
/// its rule's colour; empty when the colouring is off.
List<(Rect, Color)> tajweedOf(PageInteraction x) {
  final colour = x.tajweedColor;
  if (colour == null || x.tajweed.isEmpty) return const [];
  return [
    for (final (rule, r) in tajweedRectsOf(x.tajweed))
      if (colour(rule) case final c?) (r, c),
  ];
}

/// What is drawn over the page's words.
class _WordOverlayPainter extends CustomPainter {
  _WordOverlayPainter({required this.overlay, required this.toScreen});

  final void Function(Canvas canvas, Rect Function(Rect box) toScreen) overlay;
  final Rect Function(Rect box) toScreen;

  @override
  void paint(Canvas canvas, Size size) => overlay(canvas, toScreen);

  @override
  bool shouldRepaint(_WordOverlayPainter old) => old.overlay != overlay;
}

/// What an image page erases from its ink ([HiddenWordsMask.erase]).
typedef _Erase = ({
  HiddenWordsMask mask,
  InkLines lines,
  List<InkUnit> units,
  List<UnitState> states,
  PageInk? ink,
  Object place,
});

class _ImagePagePainter extends CustomPainter {
  _ImagePagePainter({
    required this.image,
    required this.alphaInk,
    required this.layout,
    required this.ink,
    required this.highlight,
    required this.word,
    required this.touched,
    required this.touchColor,
    this.shaded = const [],
    this.shadeColor,
    required this.selected,
    required this.rings,
    required this.look,
    required this.markers,
    this.erase,
    this.writing = const [],
    this.writingColor,
    this.faint = false,
    this.markerPixels = const [],
    this.divineNames = const [],
    this.divineColor,
    this.tajweed = const [],
    this.wordTints = const {},
    this.emphasis = const {},
  });

  /// Tajweed: the ink inside each box (image px) drawn in its colour.
  final List<(Rect, Color)> tajweed;

  /// Tasmee word tints: the ink inside each word box (image px) drawn in
  /// its status colour (wrong, skipped, corrected, hinted, out-of-range).
  final Map<Color, List<Rect>> wordTints;

  /// Divine-name boxes (image px) and their colour.
  final List<Rect> divineNames;
  final Color? divineColor;
  final Set<int> emphasis;

  final MarkerLook? look;

  /// Verse-end marker boxes on screen, with their verse numbers.
  final List<(Rect, int, Color?)> markers;

  /// The hidden words; null when none are.
  final _Erase? erase;

  /// The lines to write the hidden words on, their ends on screen.
  final List<(Offset, Offset)> writing;
  final Color? writingColor;

  /// The hidden words stay, very faint.
  final bool faint;

  /// Each marker's image box and screen box, drawn again after the hidden
  /// words are erased so verse numbers stay visible.
  final List<(Rect, Rect)> markerPixels;
  final ui.Image image;
  final bool alphaInk;
  final StripLayout layout;
  final Color? ink;
  final Color highlight;
  final List<Rect> selected;

  /// The word being recited (screen pixels).
  final Rect? word;

  /// Touch reading: the shaded verse's line boxes (screen pixels).
  final List<Rect> touched;
  final Color? touchColor;

  /// Verses with a reflection note (screen pixels).
  final List<Rect> shaded;
  final Color? shadeColor;

  /// Marked verse-end markers and their mark colour.
  final List<(Rect, Color)> rings;

  @override
  void paint(Canvas canvas, Size size) {
    final erase = this.erase;
    // Hidden words are erased from the page's ink (and what lies under it)
    // in a layer of its own: nothing is painted over the page.
    if (writingColor case final c?) paintWritingLines(canvas, writing, c);
    if (erase != null) canvas.saveLayer(null, Paint());
    if (shadeColor != null) {
      paintVerseBoxes(canvas, shaded, shadeColor!, stroke: 0.5, radius: 5);
    }
    paintVerseBoxes(canvas, selected, highlight, stroke: 1.2, radius: 5);
    if (touchColor != null) {
      paintVerseBoxes(canvas, touched, touchColor!, stroke: 1.2, radius: 5);
    }
    if (word != null) {
      paintVerseBoxes(
        canvas,
        [word!],
        highlight.withValues(alpha: highlight.a * 2.4),
        stroke: 1.5,
        radius: 5,
      );
    }
    if (erase == null) _paintUnderMarkers(canvas);
    final paint = Paint()
      ..filterQuality = pageFilterQuality(alphaInk: alphaInk);
    if (ink != null) {
      paint.colorFilter = inkFilter(ink!, alphaInk: alphaInk);
    }
    layout.paint(canvas, image, paint, emphasis: emphasis);
    final divine = divineColor;
    if (divine != null) {
      final tintPaint = Paint()
        ..filterQuality = pageFilterQuality(alphaInk: alphaInk)
        ..colorFilter = inkFilter(divine, alphaInk: alphaInk);
      for (final r in divineNames) {
        canvas.drawImageRect(image, r, layout.toScreenRect(r), tintPaint);
      }
    }
    final tints = <Color, Paint>{};
    Paint tintFor(Color colour) => tints[colour] ??= Paint()
      ..filterQuality = pageFilterQuality(alphaInk: alphaInk)
      ..colorFilter = inkFilter(colour, alphaInk: alphaInk);
    for (final (r, colour) in tajweed) {
      canvas.drawImageRect(image, r, layout.toScreenRect(r), tintFor(colour));
    }
    for (final MapEntry(key: colour, value: rects) in wordTints.entries) {
      final tint = tintFor(colour);
      for (final r in rects) {
        canvas.drawImageRect(image, r, layout.toScreenRect(r), tint);
      }
    }
    if (erase != null) {
      erase.mask.erase(
        canvas,
        place: erase.place,
        places: layout,
        lines: erase.lines,
        units: erase.units,
        states: erase.states,
        ink: erase.ink,
        left: faint ? faintInk : 0,
      );
      canvas.restore();
      _paintUnderMarkers(canvas);
    }
    for (final (src, dst) in markerPixels) {
      // Just the round marker: its square box would bring back the
      // neighbours' ink in its corners.
      canvas
        ..save()
        ..clipPath(Path()..addOval(dst.inflate(layout.scale)))
        ..drawImageRect(image, src.inflate(1), dst.inflate(layout.scale), paint)
        ..restore();
    }
    for (final (r, n, marked) in markers) {
      look?.paintOver(
        canvas,
        r.center,
        r.shortestSide / 2,
        n,
        marked: marked,
        printed: r,
      );
    }
  }

  /// What lies under the verse-end markers: never hidden with the words.
  void _paintUnderMarkers(Canvas canvas) {
    for (final (r, color) in rings) {
      final radius = r.shortestSide / 2 + 2;
      canvas.drawCircle(
        r.center,
        radius,
        Paint()..color = color.withValues(alpha: 0.35),
      );
      canvas.drawCircle(
        r.center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = color,
      );
    }
    for (final (r, _, _) in markers) {
      look?.paintUnder(canvas, r.center, r.shortestSide / 2);
    }
  }

  @override
  bool shouldRepaint(_ImagePagePainter old) =>
      old.image != image ||
      old.alphaInk != alphaInk ||
      !listEquals(old.writing, writing) ||
      old.writingColor != writingColor ||
      old.faint != faint ||
      old.layout.size != layout.size ||
      old.layout.ink != layout.ink ||
      old.layout.scale != layout.scale ||
      old.layout.scaleX != layout.scaleX ||
      old.layout.strips != layout.strips ||
      old.ink != ink ||
      old.highlight != highlight ||
      old.word != word ||
      old.touchColor != touchColor ||
      old.divineColor != divineColor ||
      old.look != look ||
      !listEquals(old.touched, touched) ||
      !listEquals(old.shaded, shaded) ||
      old.shadeColor != shadeColor ||
      !listEquals(old.selected, selected) ||
      !listEquals(old.rings, rings) ||
      old.erase?.ink != erase?.ink ||
      !listEquals(old.erase?.states, erase?.states) ||
      !listEquals(old.markers, markers) ||
      !listEquals(old.divineNames, divineNames) ||
      !listEquals(old.tajweed, tajweed) ||
      !_wordTintsEqual(old.wordTints, wordTints) ||
      !listEquals(old.markerPixels, markerPixels) ||
      !setEquals(old.emphasis, emphasis);
}

bool _wordTintsEqual(Map<Color, List<Rect>> a, Map<Color, List<Rect>> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (final e in a.entries) {
    final other = b[e.key];
    if (other == null || !listEquals(e.value, other)) return false;
  }
  return true;
}
