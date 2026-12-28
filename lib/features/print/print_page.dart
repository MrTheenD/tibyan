import 'dart:convert';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/settings/app_settings.dart';
import '../../core/settings/settings_controller.dart';
import '../hifz/domain/memorize_session.dart' show MemoWord;
import '../mushaf/data/ink_cue.dart' show holesOf;
import '../mushaf/data/pack_ink_fixes.dart';
import '../mushaf/data/page_ink.dart';
import '../mushaf/data/svg_contours.dart';
import '../mushaf/data/tajweed.dart';
import '../mushaf/data/writing_lines.dart';
import '../mushaf/mushaf_providers.dart';
import '../mushaf/presentation/widgets/hidden_words.dart';
import '../mushaf/presentation/widgets/mushaf_page.dart';
import '../mushaf/presentation/widgets/old_mushaf_page.dart';
import '../mushaf/presentation/widgets/shamarly_page.dart';
import 'pdf_file.dart';

/// What a printed page holds.
enum PrintContent {
  /// The page as it is in the mushaf.
  asIs,

  /// Every word left out, with lines to write them on.
  lines,

  /// Every word very faint, to write over.
  faint,

  /// Hidden words with no writing lines. The page and its markers stay.
  hidden,
}

/// A page's artwork as a PDF drawing in edition units, y downwards.
class PageArt {
  const PageArt(this.box, this.drawing, [this.image]);

  /// The part of the page drawn.
  final Rect box;

  /// Deflated operators. They draw [image] (when there is one) as «I».
  final Uint8List drawing;
  final PdfImageData? image;
}

/// A page made ready: as it is in the mushaf, and with its words hidden;
/// each null when it was not asked for.
typedef PrintedPage = ({PageArt? original, PageArt? hidden});

/// Reads [page] of the edition being read and makes its artwork, unchanged,
/// into PDF drawings: an SVG page stays outlines, a page image is enlarged
/// twice so its letters print smooth. The work is on a worker isolate.
Future<PrintedPage> printedPage(
  WidgetRef ref,
  int page, {
  required PrintContent content,
  required bool original,
  required bool blackWhite,
}) async {
  final edition = ref.read(editionProvider);
  final settings = ref.read(settingsProvider);
  final tajweed =
      settings.tajweedColors && editionHasTajweed(edition) && !blackWhite
      ? await ref.read(tajweedPageProvider(page).future)
      : '';
  final hues = <TajweedRule, int>{
    if (tajweed.isNotEmpty)
      for (final r in TajweedRule.values)
        if (tajweedHueOf(r, settings.tajweedHues) case final hue?)
          r: hue.on(darkPaper: false).toARGB32(),
  };
  final words = content == PrintContent.asIs
      ? const <MemoWord, List<Rect>>{}
      : await ref.read(pageWordBoxesProvider(page).future);
  final name = '${edition.name}/$page';

  if (edition.isSvg) {
    final svg = await ref.read(pageStoreProvider).svg(page);
    final geometry = await ref.read(svgPageGeometryProvider(page).future);
    final opening = page <= 2;
    final lines = svgLineGeometry(svgViewBox(svg), geometry, opening: opening);
    final job = _SvgJob(
      name: name,
      svg: svg,
      box: lines.ink,
      units: inkUnitsOf(words, [
        for (final p in geometry.polygons)
          for (final r
              in opening
                  ? outlineRects(p.path)
                  : lineRects(outlineRects(p.path), lines))
            ((surah: p.surah, ayah: p.number), r),
      ]),
      lines: InkLines(
        tops: lines.bandTops,
        bottoms: lines.bandBottoms,
        whole: lines.whole,
        overflow: [
          for (final (line, d) in geometry.overflow)
            (line, parseOutline(d).getBounds()),
        ],
      ),
      centres: lines.centres,
      pitch: geometry.pitch,
      regularGrid: edition.fromServer,
      markers: edition.fromServer
          ? svgMarkerBoxes(svg)
          : [
              for (final p in geometry.polygons)
                if (p.markerX != null)
                  Rect.fromCircle(
                    center: Offset(p.markerX!, p.markerY!),
                    radius: opening ? 6.6 : 8.4,
                  ),
            ],
      content: content,
      original: original,
      tajweed: tajweed,
      hues: hues,
      pack: packInkOf(name),
    );
    return Isolate.run(job.run, debugName: 'print $page');
  }

  final data = await (edition == MushafEdition.shamarly
      ? loadShamarlyPage(ref, page)
      : loadOldPage(ref, page));
  final Uint8List rgba;
  final int width;
  try {
    width = data.image.width;
    rgba = (await data.image.toByteData())!.buffer.asUint8List();
  } finally {
    data.image.dispose();
  }
  final g = data.geometry;
  // The Shamarly cover has no text: it is printed as it is.
  final cover = data.pieces.isEmpty;
  final job = _ImageJob(
    name: name,
    rgba: TransferableTypedData.fromList([rgba]),
    width: width,
    box: g.ink,
    units: inkUnitsOf(words, [
      for (final (k, r) in data.pieces)
        if (r != data.markers[k]) (k, r),
    ]),
    lines: g.inkLines,
    centres: g.centres,
    pitch: g.pitch,
    markers: [...data.markers.values],
    content: cover ? PrintContent.asIs : content,
    original: original,
    scan: cover,
    alphaInk: data.alphaInk,
    blackWhite: blackWhite,
    tints: [
      if (tajweed.isNotEmpty)
        for (final (rule, r) in tajweedRectsOf(tajweed))
          if (hues[rule] case final c?) (r, c),
    ],
  );
  return Isolate.run(job.run, debugName: 'print $page');
}

/// Faint text on paper: grey as [faintInk] of black on white.
const _faintGrey = 1 - faintInk;

/// A writing line's grey, and its width in line pitches.
const _lineGrey = 0.55, _lineWidth = 0.01;

/// The lines to write a page's words on, as PDF operators.
String _writingOperators(
  List<InkUnit> units,
  InkLines lines,
  List<double> centres,
  double pitch,
  List<Rect> markers,
  PageInk ink, {
  bool regularGrid = false,
}) {
  final out = StringBuffer('$_lineGrey G ${pdfNumber(pitch * _lineWidth)} w\n');
  for (final (row: _, :from, :to) in writingLines(
    units: units,
    hidden: (_) => true,
    lines: lines,
    centres: centres,
    pitch: pitch,
    markers: markers,
    ink: ink,
    regularGrid: regularGrid,
  )) {
    out.write(
      '${pdfNumber(from.dx)} ${pdfNumber(from.dy)} m '
      '${pdfNumber(to.dx)} ${pdfNumber(to.dy)} l S\n',
    );
  }
  return out.toString();
}

class _SvgJob {
  _SvgJob({
    required this.name,
    required this.regularGrid,
    required this.svg,
    required this.box,
    required this.units,
    required this.lines,
    required this.centres,
    required this.pitch,
    required this.markers,
    required this.content,
    required this.original,
    required this.tajweed,
    required this.hues,
    required this.pack,
  });

  final String name;
  final bool regularGrid;
  final String svg;
  final Rect box;
  final List<InkUnit> units;
  final InkLines lines;
  final List<double> centres;
  final double pitch;
  final List<Rect> markers;
  final PrintContent content;
  final bool original;
  final String tajweed;
  final Map<TajweedRule, int> hues;

  /// What the riwaya's pack says of the page's ink: the isolate this runs on
  /// has none of it.
  final PackInk pack;

  PrintedPage run() {
    final text = pageContourGeometry(svg);
    final marks = _paths(svgMarkersAsContent(svg), (_) => true);
    PageArt art(String operators) =>
        PageArt(box, deflate(ascii.encode(operators)));

    PageArt? whole;
    if (content == PrintContent.asIs || original) {
      final tinted = StringBuffer();
      for (final p in tajweedPieceGeometry(
        svg,
        parseTajweedContours(tajweed),
      )) {
        final colour = hues[p.rule];
        if (colour == null) continue;
        tinted.write('q ${_rgb(colour)} rg\n');
        if (p.clip case final c?) {
          tinted.write(
            '${pdfNumber(c.left)} ${pdfNumber(c.top)} '
            '${pdfNumber(c.width)} ${pdfNumber(c.height)} re W n\n',
          );
        }
        _contour(tinted, p.contour);
        tinted.write('f Q\n');
      }
      whole = art(
        '0 g\n$marks'
        '${_paths(svg, (_) => true, text: text, over: '$tinted')}',
      );
    }
    if (content == PrintContent.asIs) return (original: whole, hidden: null);

    // Whose each outline is; a page's outlines are numbered in order, as
    // the ink's pieces are.
    final ink = svgInk(svg, units, lines, page: name, pack: pack);
    final contourIndices = [
      for (final entry in text.entries)
        if (entry.value.points.isNotEmpty) entry.key,
    ];
    final partForContour = {
      for (final (part, contour) in contourIndices.indexed) contour: part,
    };
    final fixedParts = [for (final part in ink.parts) part.unit < 0];
    if (regularGrid) {
      for (final (:first, :count, evenOdd: _) in pageContourPaths(svg)) {
        if (count < 2) continue;
        final indices = [
          for (var i = first; i < first + count; i++)
            if (partForContour[i] case final part?) part,
        ];
        if (indices.length < 2 ||
            indices.every((i) => fixedParts[i] == fixedParts[indices.first])) {
          continue;
        }
        final holes = holesOf(indices, ink.parts, lines);
        for (final MapEntry(key: hole, value: parent) in holes.entries) {
          // Paint both outlines in the same pass so the hole stays empty.
          var outer = parent;
          var next = holes[outer];
          while (next != null &&
              ink.parts[next].bounds.longestSide >
                  ink.parts[outer].bounds.longestSide) {
            outer = next;
            next = holes[outer];
          }
          fixedParts[hole] = fixedParts[outer];
        }
      }
    }
    bool fixed(int i) {
      final part = partForContour[i];
      return part != null && fixedParts[part];
    }

    final hidden = StringBuffer();
    if (content == PrintContent.faint) {
      hidden
        ..write('$_faintGrey g\n')
        ..write(_paths(svg, (i) => !fixed(i), text: text));
    } else if (content == PrintContent.lines) {
      hidden.write(
        _writingOperators(
          units,
          lines,
          centres,
          pitch,
          markers,
          ink,
          regularGrid: regularGrid,
        ),
      );
    }
    hidden
      ..write('0 g\n')
      ..write(marks)
      ..write(_paths(svg, fixed, text: text));
    return (original: original ? whole : null, hidden: art('$hidden'));
  }

  /// The outlines [keep] accepts, each path of the artwork filled by its
  /// own rule. [over] is drawn inside the letters.
  String _paths(
    String svg,
    bool Function(int contour) keep, {
    Map<int, ContourGeometry>? text,
    String over = '',
  }) {
    text ??= pageContourGeometry(svg);
    final out = StringBuffer();
    for (final (:first, :count, :evenOdd) in pageContourPaths(svg)) {
      var any = false;
      if (over.isNotEmpty) out.write('q ');
      for (var i = first; i < first + count; i++) {
        final c = text[i];
        if (c == null || !keep(i)) continue;
        _contour(out, c);
        any = true;
      }
      if (over.isNotEmpty) {
        out.write(any ? '${evenOdd ? 'W* f*' : 'W f'}\n$over' : '');
        out.write('Q\n');
      } else if (any) {
        out.write(evenOdd ? 'f*\n' : 'f\n');
      }
    }
    return out.toString();
  }

  static String _rgb(int argb) => [
    for (final shift in const [16, 8, 0])
      pdfNumber((argb >> shift & 0xFF) / 255, 3),
  ].join(' ');

  static void _contour(StringBuffer out, ContourGeometry c) {
    final p = c.points;
    var k = 0;
    var x = 0.0, y = 0.0;
    void xy(double a, double b) => out
      ..write(pdfNumber(a))
      ..write(' ')
      ..write(pdfNumber(b))
      ..write(' ');
    for (final v in c.verbs) {
      switch (v) {
        case ContourGeometry.moveVerb || ContourGeometry.lineVerb:
          xy(p[k], p[k + 1]);
          out.write(v == ContourGeometry.moveVerb ? 'm\n' : 'l\n');
          k += 2;
        case ContourGeometry.quadVerb:
          final qx = p[k], qy = p[k + 1], ex = p[k + 2], ey = p[k + 3];
          xy(x + (qx - x) * 2 / 3, y + (qy - y) * 2 / 3);
          xy(ex + (qx - ex) * 2 / 3, ey + (qy - ey) * 2 / 3);
          xy(ex, ey);
          out.write('c\n');
          k += 4;
        case ContourGeometry.cubicVerb:
          xy(p[k], p[k + 1]);
          xy(p[k + 2], p[k + 3]);
          xy(p[k + 4], p[k + 5]);
          out.write('c\n');
          k += 6;
        default:
          out.write('h\n');
      }
      if (k > 0) {
        x = p[k - 2];
        y = p[k - 1];
      }
    }
  }
}

class _ImageJob {
  _ImageJob({
    required this.name,
    required this.rgba,
    required this.width,
    required this.box,
    required this.units,
    required this.lines,
    required this.centres,
    required this.pitch,
    required this.markers,
    required this.content,
    required this.original,
    required this.scan,
    required this.alphaInk,
    required this.blackWhite,
    required this.tints,
  });

  final String name;
  final TransferableTypedData rgba;
  final int width;
  final Rect box;
  final List<InkUnit> units;
  final InkLines lines;
  final List<double> centres;
  final double pitch;
  final List<Rect> markers;
  final PrintContent content;
  final bool original;

  /// Printed as it is, paper and all.
  final bool scan;
  final bool alphaInk;
  final bool blackWhite;
  final List<(Rect, int)> tints;

  PrintedPage run() {
    final px = rgba.materialize().asUint8List();
    final paper = _onWhite(px);
    PageArt art(Uint8List rgb, {String lines = '', bool fine = false}) {
      final image = _packed(rgb, fine: fine);
      return PageArt(
        box,
        deflate(
          ascii.encode(
            'q ${pdfNumber(box.width)} 0 0 ${pdfNumber(-box.height)} '
            '${pdfNumber(box.left)} ${pdfNumber(box.bottom)} cm /I Do Q\n'
            '$lines',
          ),
        ),
        image,
      );
    }

    final whole = content == PrintContent.asIs || original ? art(paper) : null;
    if (content == PrintContent.asIs) return (original: whole, hidden: null);

    final ink = imageInk(
      px,
      width,
      units,
      lines,
      markers: markers,
      alphaInk: alphaInk,
      page: name,
    );
    // Pixels of the headers, the basmala and the verse markers, with the
    // antialiased rim around them.
    final height = px.length ~/ 4 ~/ width;
    final keep = Uint8List(width * height);
    for (final part in ink.parts) {
      if (part.unit >= 0) continue;
      final runs = part.runs!;
      for (var i = 0; i < runs.length; i += 4) {
        final x0 = math.max(0, runs[i].toInt() - 1);
        final x1 = math.min(width, runs[i + 2].toInt() + 1);
        final y0 = math.max(0, runs[i + 1].toInt() - 1);
        final y1 = math.min(height, runs[i + 3].toInt() + 1);
        for (var y = y0; y < y1; y++) {
          keep.fillRange(y * width + x0, y * width + x1, 1);
        }
      }
    }
    // Not the ink of a word that touches them.
    for (final part in ink.parts) {
      if (part.unit < 0) continue;
      final runs = part.runs!;
      for (var i = 0; i < runs.length; i += 4) {
        final y = runs[i + 1].toInt();
        keep.fillRange(
          y * width + runs[i].toInt(),
          y * width + runs[i + 2].toInt(),
          0,
        );
      }
    }
    final faint = content == PrintContent.faint;
    for (var i = 0, k = 0; i < keep.length; i++, k += 3) {
      if (keep[i] != 0) continue;
      if (!faint) {
        paper[k] = paper[k + 1] = paper[k + 2] = 255;
      } else {
        for (var c = k; c < k + 3; c++) {
          paper[c] = 255 - ((255 - paper[c]) * faintInk).round();
        }
      }
    }
    return (
      original: original ? whole : null,
      hidden: art(
        paper,
        lines: content == PrintContent.lines
            ? _writingOperators(units, lines, centres, pitch, markers, ink)
            : '',
        // Sixteen greys are too few for the edges of faint letters.
        fine: faint,
      ),
    );
  }

  /// The page's ink on white paper, as RGB: an image's own colours, an
  /// opaque scan's darkness in black (as `inkFilter` draws it).
  Uint8List _onWhite(Uint8List px) {
    final out = Uint8List(px.length ~/ 4 * 3);
    if (scan) {
      for (var i = 0, k = 0; i < px.length; i += 4, k += 3) {
        out[k] = px[i];
        out[k + 1] = px[i + 1];
        out[k + 2] = px[i + 2];
      }
      return out;
    }
    void put(int i, int k, int r, int g, int b) {
      final a = _ink(px, i);
      out[k] = 255 - (255 - r) * a ~/ 255;
      out[k + 1] = 255 - (255 - g) * a ~/ 255;
      out[k + 2] = 255 - (255 - b) * a ~/ 255;
    }

    for (var i = 0, k = 0; i < px.length; i += 4, k += 3) {
      if (!alphaInk) {
        put(i, k, 0, 0, 0);
      } else {
        put(i, k, px[i], px[i + 1], px[i + 2]);
      }
    }
    final height = px.length ~/ 4 ~/ width;
    for (final (r, c) in tints) {
      final x0 = r.left.floor().clamp(0, width);
      final x1 = r.right.ceil().clamp(0, width);
      for (
        var y = r.top.floor().clamp(0, height);
        y < r.bottom.ceil().clamp(0, height);
        y++
      ) {
        for (var x = x0; x < x1; x++) {
          final at = y * width + x;
          put(at * 4, at * 3, c >> 16 & 0xFF, c >> 8 & 0xFF, c & 0xFF);
        }
      }
    }
    return out;
  }

  int _ink(Uint8List px, int i) => alphaInk
      ? px[i + 3]
      : ((510 * 500 - (299 * px[i] + 587 * px[i + 1] + 114 * px[i + 2])) ~/
                    500 -
                60)
            .clamp(0, 255);

  /// [box] of an RGB picture, twice as large, packed for a PDF: grey in
  /// sixteen steps when it has no colour, or in all of them when [fine].
  PdfImageData _packed(Uint8List rgb, {required bool fine}) {
    final left = box.left.toInt(), top = box.top.toInt();
    final w = box.width.toInt(), h = box.height.toInt();
    var color = false;
    if (!blackWhite) {
      for (var y = 0; y < h && !color; y++) {
        var k = ((y + top) * width + left) * 3;
        for (var x = 0; x < w; x++, k += 3) {
          final r = rgb[k], g = rgb[k + 1], b = rgb[k + 2];
          if ((r - g).abs() > 24 || (g - b).abs() > 24) {
            color = true;
            break;
          }
        }
      }
    }
    final channels = color ? 3 : 1;
    final from = Uint8List(w * h * channels);
    var o = 0;
    for (var y = 0; y < h; y++) {
      var k = ((y + top) * width + left) * 3;
      for (var x = 0; x < w; x++, k += 3) {
        if (color) {
          from[o++] = rgb[k];
          from[o++] = rgb[k + 1];
          from[o++] = rgb[k + 2];
        } else {
          from[o++] =
              (299 * rgb[k] + 587 * rgb[k + 1] + 114 * rgb[k + 2]) ~/ 1000;
        }
      }
    }
    final big = twice(from, w, h, channels);
    if (color || fine) {
      return PdfImageData(w * 2, h * 2, deflate(big), color: color);
    }
    // Two pixels to a byte; a row is w bytes.
    final packed = Uint8List(w * h * 2);
    for (var i = 0; i < packed.length; i++) {
      packed[i] = _four(big[i * 2]) << 4 | _four(big[i * 2 + 1]);
    }
    return PdfImageData(w * 2, h * 2, deflate(packed), bits: 4);
  }

  static int _four(int v) => (v * 15 + 127) ~/ 255;
}

/// A picture ([channels] bytes to a pixel) enlarged twice each way, with
/// curves (Catmull-Rom) so the edges of the letters stay smooth and sharp.
/// The four pixels made of each then have its own value as their mean: seen
/// at the picture's size, the print is the picture itself.
Uint8List twice(Uint8List from, int w, int h, int channels) {
  // The weights of the four pixels around a point a quarter past the
  // second, in 1024ths.
  const near = [-72, 888, 232, -24];
  final wide = Uint8List(w * 2 * h * channels);
  final stride = w * channels;
  for (var y = 0; y < h; y++) {
    final row = y * stride;
    for (var x = 0; x < w; x++) {
      final a = math.max(x - 2, 0) * channels,
          b = math.max(x - 1, 0) * channels;
      final c = x * channels;
      final d = math.min(x + 1, w - 1) * channels;
      final e = math.min(x + 2, w - 1) * channels;
      for (var j = 0; j < channels; j++) {
        final pb = from[row + b + j], pc = from[row + c + j];
        final pd = from[row + d + j];
        final to = row * 2 + x * 2 * channels + j;
        wide[to] =
            (near[3] * from[row + a + j] +
                        near[2] * pb +
                        near[1] * pc +
                        near[0] * pd +
                        512 >>
                    10)
                .clamp(0, 255);
        wide[to + channels] =
            (near[0] * pb +
                        near[1] * pc +
                        near[2] * pd +
                        near[3] * from[row + e + j] +
                        512 >>
                    10)
                .clamp(0, 255);
      }
    }
  }
  final out = Uint8List(wide.length * 2);
  final line = stride * 2;
  for (var y = 0; y < h; y++) {
    final a = math.max(y - 2, 0) * line, b = math.max(y - 1, 0) * line;
    final c = y * line;
    final d = math.min(y + 1, h - 1) * line, e = math.min(y + 2, h - 1) * line;
    final to = y * 2 * line;
    for (var x = 0; x < line; x++) {
      final pb = wide[b + x], pc = wide[c + x], pd = wide[d + x];
      out[to + x] =
          (near[3] * wide[a + x] +
                      near[2] * pb +
                      near[1] * pc +
                      near[0] * pd +
                      512 >>
                  10)
              .clamp(0, 255);
      out[to + line + x] =
          (near[0] * pb +
                      near[1] * pc +
                      near[2] * pd +
                      near[3] * wide[e + x] +
                      512 >>
                  10)
              .clamp(0, 255);
    }
  }
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      for (var j = 0; j < channels; j++) {
        final want = from[y * stride + x * channels + j] * 4;
        final i = y * 2 * line + x * 2 * channels + j;
        final four = [i, i + channels, i + line, i + line + channels];
        // What is over or under is shared by those that can still take it.
        for (;;) {
          var off = want;
          for (final k in four) {
            off -= out[k];
          }
          if (off == 0) break;
          final limit = off > 0 ? 255 : 0;
          var open = 0;
          for (final k in four) {
            if (out[k] != limit) open++;
          }
          final add = off.abs() < open ? off.sign : off ~/ open;
          for (final k in four) {
            if (off == 0) break;
            if (out[k] == limit) continue;
            out[k] = (out[k] + add).clamp(0, 255);
            if (add.abs() == 1) off -= add;
          }
        }
      }
    }
  }
  return out;
}
