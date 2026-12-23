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
import '../../data/tajweed.dart';
import '../fit_width_scroll.dart';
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
class StripLayout {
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
    this.rowReach = 0,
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

  /// Recitation mode: how far a cover reaches above the first row of text
  /// and below the last, as a share of the row's height. Boxes that are
  /// single glyphs need it for the marks around them; boxes as tall as
  /// the line do not (and reaching up would cover the basmala).
  final double rowReach;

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
    super.dispose();
  }

  Future<ImagePageData> _fetch() async {
    final warmed = ImageMushafPage._warmed.remove((widget.load, widget.page));
    final data =
        await (warmed?.catchError(
              (Object _) => widget.load(ref, widget.page),
            ) ??
            widget.load(ref, widget.page));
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

            // Recitation mode: the page's rows of text, and its column.
            // By the printed line where it is known: small glyphs (a dot, a
            // sign) would otherwise make rows of their own.
            final known = data.pieceLines.length == data.pieces.length;
            final byLine = <int, Rect>{};
            if (known) {
              for (final (i, (_, r)) in data.pieces.indexed) {
                final l = data.pieceLines[i];
                byLine[l] = byLine[l]?.expandToInclude(r) ?? r;
              }
            }
            final rows =
                (known
                      ? byLine.values.toList()
                      : wordRows([for (final (_, r) in data.pieces) r]))
                  ..sort((a, b) => a.top.compareTo(b.top));
            // Across the whole drawn image: marks can reach past the boxes.
            final column = layout.ink;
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

            (double, double) rowSpan(int i) {
              final r = rows[i];
              final pad = r.height * data.rowReach;
              var top = i == 0 ? r.top - pad : (rows[i - 1].bottom + r.top) / 2;
              var bottom = i == rows.length - 1
                  ? r.bottom + pad
                  : (r.bottom + rows[i + 1].top) / 2;
              if (!data.geometry.whole) {
                // Lines drawn one by one, each spread to its own slot: the
                // line's band is exactly what it draws (its overflow is
                // covered on its own), and the neighbours are elsewhere.
                return layout.band(layout.lineOfImageY(r.center.dy));
              }
              return (top, bottom);
            }

            Iterable<Rect> piecesOf(bool Function(VerseKey) test) => [
              for (final (k, r) in data.pieces)
                if (test(k)) r,
            ];

            /// Recitation mode: each row of the verse, across from the
            /// verse marker on one side to the next on the other (or the
            /// text's edge), and from halfway to the row above to halfway
            /// to the row below, so no mark of it is left. The markers are
            /// drawn again on top. Rows come from the boxes themselves, not
            /// the line grid, which the opening pages do not follow.
            Iterable<Rect> coverOf(VerseKey v) {
              final own = markers[v];
              final mine = [
                for (final (k, r) in data.pieces)
                  if (k == v && r != own) r,
              ];
              if (mine.isEmpty) {
                final words = x.hiddenWords[v];
                return words == null ? const [] : layout.frames(words);
              }
              final others = [
                for (final e in markers.entries)
                  if (e.key != v) e.value,
              ];
              // The verse's boxes, one per row of the page.
              final spans = <int, Rect>{};
              // A word-by-word test: only the rows of the words still
              // covered, and on each the cover stops at the words shown.
              final shown = x.revealedWords[v] ?? const <Rect>[];
              final rest = x.hiddenWords[v];
              if (shown.isNotEmpty && rest != null && rest.isNotEmpty) {
                for (final r in rest) {
                  final i = rowOf(r);
                  spans[i] = spans[i]?.expandToInclude(r) ?? r;
                }
              } else {
                for (final (j, (k, r)) in data.pieces.indexed) {
                  if (k != v || r == own) continue;
                  final i = known
                      ? rows.indexOf(byLine[data.pieceLines[j]]!)
                      : rowOf(r);
                  spans[i] = spans[i]?.expandToInclude(r) ?? r;
                }
              }
              return [
                for (final MapEntry(key: i, value: span) in spans.entries)
                  () {
                    final (top, bottom) = rowSpan(i);
                    bool inRow(Rect m) => rowOf(m) == i;
                    // Past the verse's own marker only when another verse
                    // follows it on the row; else on to the text's edge,
                    // where the ink of the rows around may hang.
                    bool followed(Rect m) => data.pieces.any(
                      (p) =>
                          p.$1 != v &&
                          inRow(p.$2) &&
                          p.$2.center.dx < m.center.dx,
                    );
                    final left = own != null && inRow(own)
                        ? (followed(own) ? own.center.dx : column.left)
                        : others
                              .where((m) => inRow(m) && m.center.dx < span.left)
                              .fold(
                                column.left,
                                (a, m) => math.max(a, m.center.dx),
                              );
                    final right =
                        [
                          for (final r in shown)
                            if (inRow(r)) r.left - 1,
                        ].fold(
                          others
                              .where(
                                (m) => inRow(m) && m.center.dx > span.right,
                              )
                              .fold(
                                column.right,
                                (a, m) => math.min(a, m.center.dx),
                              ),
                          math.min,
                        );
                    final line = layout.lineOfImageY(rows[i].center.dy);
                    Rect screen(Rect r) => Rect.fromPoints(
                      layout.toScreen(r.topLeft, line: line),
                      layout.toScreen(r.bottomRight, line: line),
                    );
                    final box = Rect.fromLTRB(left, top, right, bottom);
                    return [
                      screen(box),
                      // Ink of this line that crosses into a neighbour's
                      // band is drawn with this line: cover it the same way.
                      if (!data.geometry.whole)
                        for (final o
                            in data.geometry.overflow[line] ?? const <Rect>[])
                          if (o.right > left && o.left < right)
                            screen(
                              Rect.fromLTRB(
                                math.max(o.left, left),
                                o.top,
                                math.min(o.right, right),
                                o.bottom,
                              ),
                            ),
                    ];
                  }(),
              ].expand((e) => e);
            }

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
                        // Memorization mode: the hidden words, covered,
                        // and anything drawn over the words.
                        foregroundPainter:
                            x.wordMasks.isEmpty && x.wordOverlay == null
                            ? null
                            : _WordOverlayPainter(
                                masks: [
                                  for (final r in x.wordMasks)
                                    layout.toScreenRect(r),
                                ],
                                ground: PageGround.of(context),
                                line: tokens.colors.border.withValues(
                                  alpha: 0.7,
                                ),
                                overlay: x.wordOverlay,
                                toScreen: layout.toScreenRect,
                              ),
                        painter: _ImagePagePainter(
                          image: data.image,
                          alphaInk: data.alphaInk,
                          layout: layout,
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
                          hidden: x.hidden == null
                              ? const []
                              : [for (final v in x.hidden!) ...coverOf(v)],
                          markerPixels: x.hidden == null
                              ? const []
                              : [
                                  for (final e in markers.entries)
                                    (e.value, layout.toScreenRect(e.value)),
                                ],
                          paper: PageGround.of(context),
                          line: tokens.colors.border,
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

/// Memorization masks (screen boxes) and the page's word overlay, over
/// the page.
class _WordOverlayPainter extends CustomPainter {
  _WordOverlayPainter({
    required this.masks,
    required this.ground,
    required this.line,
    required this.overlay,
    required this.toScreen,
  });

  final List<Rect> masks;
  final Color ground;
  final Color line;
  final void Function(Canvas canvas, Rect Function(Rect box) toScreen)? overlay;
  final Rect Function(Rect box) toScreen;

  @override
  void paint(Canvas canvas, Size size) {
    paintWordMasks(canvas, masks, ground: ground, line: line);
    overlay?.call(canvas, toScreen);
  }

  @override
  bool shouldRepaint(_WordOverlayPainter old) =>
      !listEquals(old.masks, masks) ||
      old.ground != ground ||
      old.line != line ||
      old.overlay != overlay;
}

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
    required this.hidden,
    this.markerPixels = const [],
    required this.paper,
    required this.line,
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

  /// Recitation mode: boxes to cover (screen px).
  final List<Rect> hidden;

  /// Recitation mode: each marker's image box and screen box, drawn again
  /// over the covers so verse numbers stay visible.
  final List<(Rect, Rect)> markerPixels;
  final Color paper;
  final Color line;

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
    if (hidden.isNotEmpty) {
      final cover = Paint()..color = paper;
      for (final r in hidden) {
        canvas.drawRect(r.inflate(2), cover);
      }
      for (final (src, dst) in markerPixels) {
        // Just the round marker: its square box would bring back the
        // neighbours' ink in its corners.
        canvas
          ..save()
          ..clipPath(Path()..addOval(dst.inflate(layout.scale)))
          ..drawImageRect(
            image,
            src.inflate(1),
            dst.inflate(layout.scale),
            paint,
          )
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
  }

  @override
  bool shouldRepaint(_ImagePagePainter old) =>
      old.image != image ||
      old.alphaInk != alphaInk ||
      old.layout.size != layout.size ||
      old.layout.ink != layout.ink ||
      old.layout.scale != layout.scale ||
      old.layout.scaleX != layout.scaleX ||
      old.layout.strips != layout.strips ||
      old.ink != ink ||
      old.highlight != highlight ||
      old.word != word ||
      old.paper != paper ||
      old.line != line ||
      old.touchColor != touchColor ||
      old.divineColor != divineColor ||
      old.look != look ||
      !listEquals(old.touched, touched) ||
      !listEquals(old.shaded, shaded) ||
      old.shadeColor != shadeColor ||
      !listEquals(old.selected, selected) ||
      !listEquals(old.rings, rings) ||
      !listEquals(old.hidden, hidden) ||
      !listEquals(old.markers, markers) ||
      !listEquals(old.divineNames, divineNames) ||
      !listEquals(old.tajweed, tajweed) ||
      !_wordTintsEqual(old.wordTints, wordTints) ||
      !listEquals(old.markerPixels, markerPixels) ||
      !setEquals(old.emphasis, emphasis);
}

bool _wordTintsEqual(
  Map<Color, List<Rect>> a,
  Map<Color, List<Rect>> b,
) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (final e in a.entries) {
    final other = b[e.key];
    if (other == null || !listEquals(e.value, other)) return false;
  }
  return true;
}
