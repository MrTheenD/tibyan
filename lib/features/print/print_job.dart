import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/settings/app_settings.dart';
import '../../core/theme/theme_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../mushaf/mushaf_providers.dart';
import '../mushaf/presentation/widgets/illuminated_frame.dart';
import '../mushaf/presentation/widgets/theme_art.dart';
import 'pdf_file.dart';
import 'print_page.dart';

enum PrintPaper {
  a4,

  /// Two pages side by side on an A4 sheet held sideways.
  a4Two,
  a5;

  /// The sheet, in points.
  Size get size => switch (this) {
    PrintPaper.a4 => const Size(595.28, 841.89),
    PrintPaper.a4Two => const Size(841.89, 595.28),
    PrintPaper.a5 => const Size(419.53, 595.28),
  };

  int get perSheet => this == PrintPaper.a4Two ? 2 : 1;
}

enum PrintFrame { line, theme, none }

class PrintOptions {
  const PrintOptions({
    this.content = PrintContent.asIs,
    this.original = true,
    this.paper = PrintPaper.a4,
    this.frame = PrintFrame.line,
    this.blackWhite = false,
  });

  final PrintContent content;

  /// With the words hidden: the page as it is after each, to check against.
  final bool original;
  final PrintPaper paper;
  final PrintFrame frame;
  final bool blackWhite;

  PrintOptions copyWith({
    PrintContent? content,
    bool? original,
    PrintPaper? paper,
    PrintFrame? frame,
    bool? blackWhite,
  }) => PrintOptions(
    content: content ?? this.content,
    original: original ?? this.original,
    paper: paper ?? this.paper,
    frame: frame ?? this.frame,
    blackWhite: blackWhite ?? this.blackWhite,
  );

  bool get withOriginal => content != PrintContent.asIs && original;

  /// The sheets [pages] of the mushaf take.
  int sheets(int pages) =>
      (pages * (withOriginal ? 2 : 1) / paper.perSheet).ceil();
}

/// Whether [style] has a frame of its own to print.
bool styleHasFrame(TibyanStyle style) => style.frame.outerStyle != 'plain';

/// Makes the PDF of [pages] at [file], a page at a time: nothing of a page
/// is kept once it is written. [onPage] is told how many are done. When
/// [cancelled] says so between two pages, the file is removed and the
/// answer is false.
Future<bool> makePrintFile(
  WidgetRef ref,
  File file, {
  required List<int> pages,
  required PrintOptions options,
  required TibyanStyle style,
  required AppLocalizations l,
  void Function(int done)? onPage,
  bool Function()? cancelled,
  @visibleForTesting Future<PrintedPage> Function(int page)? make,
}) async {
  final pdf = await PdfFile.create(file);
  try {
    final sheet = _Sheets(ref, pdf, options, style, l);
    await sheet.prepare();
    for (final (i, page) in pages.indexed) {
      if (cancelled?.call() ?? false) {
        await pdf.abandon();
        await file.delete();
        return false;
      }
      final made =
          await (make?.call(page) ??
              printedPage(
                ref,
                page,
                content: options.content,
                original: options.withOriginal,
                blackWhite: options.blackWhite,
              ));
      for (final art in [made.hidden, made.original]) {
        if (art != null) await sheet.add(page, art);
      }
      onPage?.call(i + 1);
    }
    await sheet.flush();
    await pdf.finish();
    return true;
  } catch (_) {
    await pdf.abandon().catchError((_) {});
    if (file.existsSync()) await file.delete();
    rethrow;
  }
}

/// An image placed on the sheets by its number in the file.
typedef _Placed = ({int id, double width, double height});

class _Sheets {
  _Sheets(this.ref, this.pdf, this.options, this.style, this.l)
    : digits = NumberFormatter(Locale(l.localeName));

  final WidgetRef ref;
  final PdfFile pdf;
  final PrintOptions options;
  final TibyanStyle style;
  final AppLocalizations l;
  final NumberFormatter digits;

  /// Above the frame, the labels; under it, the page's number (points).
  static const _above = 20.0, _under = 20.0;
  static const _margin = 26.0;

  /// Between the thin line, or the theme's frame, and the page.
  static const _gap = 8.0, _themeGap = 4.0;

  /// The size of an edition's text page, in its units.
  late final Size _block = switch (ref.read(editionProvider)) {
    MushafEdition.madina1405 => const Size(992, 1626),
    MushafEdition.shamarly => const Size(886, 1377),
    _ => const Size(345, 550),
  };

  /// The frame, and the page inside it, on a slot (points, y downwards).
  late Rect _frame, _inner;
  int? _frameImage;

  final _content = StringBuffer();
  final _objects = <String, int>{};
  var _onSheet = 0;
  final _labels = <String, _Placed>{};

  Size get _slot => Size(
    options.paper.size.width / options.paper.perSheet,
    options.paper.size.height,
  );

  Future<void> prepare() async {
    final room = Rect.fromLTRB(
      _margin,
      _margin + _above,
      _slot.width - _margin,
      _slot.height - _margin - _under,
    );
    final (
      EdgeInsets Function(Size) insets,
      CustomPainter? painter,
    ) = options.frame == PrintFrame.theme
        ? await _themeFrame()
        : (
            (_) => EdgeInsets.all(options.frame == PrintFrame.line ? _gap : 0),
            null,
          );
    // As large as the page can be; the frame then closes round it.
    var outer = room.size;
    for (var i = 0; i < 3; i++) {
      final pad = insets(outer);
      final k = math.min(
        (room.width - pad.horizontal) / _block.width,
        (room.height - pad.vertical) / _block.height,
      );
      outer = Size(
        _block.width * k + pad.horizontal,
        _block.height * k + pad.vertical,
      );
    }
    _frame = Alignment.center.inscribe(outer, room);
    _inner = insets(outer).deflateRect(_frame);
    if (painter != null) {
      final image = await _picture(
        outer,
        300 / 72,
        color: !options.blackWhite,
        (canvas) => painter.paint(canvas, outer),
      );
      _frameImage = await pdf.addImage(image);
    }
  }

  Future<(EdgeInsets Function(Size), CustomPainter)> _themeFrame() async {
    const white = Color(0xFFFFFFFF);
    final tokens = style.modes[ThemeModeId.light]!;
    final art = style.art == null
        ? null
        : await ref.read(
            themeArtProvider((style: style.id, mode: ThemeModeId.light)).future,
          );
    if (art != null) {
      return (
        (Size s) => art.layout(s).insets + const EdgeInsets.all(_themeGap),
        ArtFramePainter(art: art, paper: white),
      );
    }
    return (
      (Size _) => const EdgeInsets.all(IlluminatedFrame.band + 6),
      zakhrafaFramePainter(
        images: await ref.read(frameImagesProvider(tokens.artTint).future),
        rule: tokens.marker,
        paper: white,
      ),
    );
  }

  /// Puts [page]'s [art] on the next free place, the first on the right.
  Future<void> add(int page, PageArt art) async {
    final n = _onSheet;
    final dx = (options.paper.perSheet - 1 - n) * _slot.width;
    final height = _slot.height;
    String at(double x, double y) =>
        '${pdfNumber(x + dx, 3)} ${pdfNumber(height - y, 3)}';
    void image(String name, _Placed p, double x, double y) {
      _objects[name] = p.id;
      _content.write(
        'q ${pdfNumber(p.width, 3)} 0 0 ${pdfNumber(p.height, 3)} '
        '${at(x, y + p.height)} cm /$name Do Q\n',
      );
    }

    if (_frameImage case final id?) {
      image(
        'F',
        (id: id, width: _frame.width, height: _frame.height),
        _frame.left,
        _frame.top,
      );
    } else if (options.frame == PrintFrame.line) {
      _content.write(
        '0.35 G 0.6 w ${at(_frame.left, _frame.bottom)} '
        '${pdfNumber(_frame.width)} ${pdfNumber(_frame.height)} re S\n',
      );
    }

    // An opening page's short block is not blown up to fill the frame.
    final k = [
      _inner.width / art.box.width,
      _inner.height / art.box.height,
      _inner.width / _block.width * 1.35,
    ].reduce(math.min);
    final on = Alignment.center.inscribe(art.box.size * k, _inner);
    final drawing = await pdf.addDrawing(
      art.drawing,
      box: (art.box.left, art.box.top, art.box.right, art.box.bottom),
      images: {if (art.image case final i?) 'I': await pdf.addImage(i)},
    );
    _objects['P$n'] = drawing;
    _content.write(
      'q ${pdfNumber(k, 5)} 0 0 ${pdfNumber(-k, 5)} '
      '${at(on.left - art.box.left * k, on.top - art.box.top * k)} '
      'cm /P$n Do Q\n',
    );

    final info = await ref.read(frameInfoProvider(page).future);
    if (info != null) {
      final y = _frame.top - 6;
      final right = await _label(l.juzLabel(digits(info.juz)));
      image('A$n', right, _frame.right - right.width - 2, y - right.height);
      final name = await _label(l.surahWord(info.surahName), bold: true);
      image('B$n', name, _frame.center.dx - name.width / 2, y - name.height);
      if (info.hizb case final hizb?) {
        final left = await _label(hizbShort(l, digits, hizb, info.quarter));
        image('C$n', left, _frame.left + 2, y - left.height);
      }
      final number = await _label(digits(info.page));
      image(
        'N$n',
        number,
        _frame.center.dx - number.width / 2,
        _frame.bottom + 4,
      );
    }
    _onSheet++;
    if (_onSheet == options.paper.perSheet) await flush();
  }

  /// Writes the sheet being filled.
  Future<void> flush() async {
    if (_onSheet == 0) return;
    final size = options.paper.size;
    await pdf.addPage(size.width, size.height, '$_content', {..._objects});
    _content.clear();
    _objects.clear();
    _onSheet = 0;
  }

  /// [text] in the mushaf's label font, drawn once for the whole file.
  Future<_Placed> _label(String text, {bool bold = false}) async {
    if (_labels[text] case final made?) return made;
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'UthmanTahaNaskh',
          fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
          fontSize: 11,
          height: 1.2,
          color: const Color(0xFF000000),
        ),
      ),
      textDirection: l.localeName == 'ar'
          ? TextDirection.rtl
          : TextDirection.ltr,
    )..layout();
    final size = Size(
      painter.width.ceilToDouble() + 2,
      painter.height.ceilToDouble(),
    );
    final image = await _picture(
      size,
      600 / 72,
      color: false,
      (canvas) => painter.paint(canvas, const Offset(1, 0)),
    );
    painter.dispose();
    return _labels[text] = (
      id: await pdf.addImage(image),
      width: size.width,
      height: size.height,
    );
  }
}

/// What [draw] draws on white paper of [size] points, at [scale] pixels to
/// a point.
Future<PdfImageData> _picture(
  Size size,
  double scale,
  void Function(Canvas) draw, {
  required bool color,
}) async {
  final width = (size.width * scale).ceil();
  final height = (size.height * scale).ceil();
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..drawColor(const Color(0xFFFFFFFF), BlendMode.src)
    ..scale(scale);
  draw(canvas);
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  picture.dispose();
  final data = (await image.toByteData())!.buffer.asUint8List();
  image.dispose();
  return _packPicture(
    TransferableTypedData.fromList([data]),
    width,
    height,
    color,
  );
}

/// A function of its own, so the worker is sent nothing but its arguments.
Future<PdfImageData> _packPicture(
  TransferableTypedData sent,
  int width,
  int height,
  bool color,
) => Isolate.run(() {
  final px = sent.materialize().asUint8List();
  final out = Uint8List(width * height * (color ? 3 : 1));
  for (var i = 0, k = 0; i < px.length; i += 4) {
    if (color) {
      out[k++] = px[i];
      out[k++] = px[i + 1];
      out[k++] = px[i + 2];
    } else {
      out[k++] = (299 * px[i] + 587 * px[i + 1] + 114 * px[i + 2]) ~/ 1000;
    }
  }
  return PdfImageData(width, height, deflate(out), color: color);
});
