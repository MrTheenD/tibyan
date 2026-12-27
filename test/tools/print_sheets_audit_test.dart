import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart' hide Ink;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/core/settings/app_settings.dart';
import 'package:tibyan/core/settings/settings_controller.dart';
import 'package:tibyan/core/theme/theme_tokens.dart' show ThemeModeId;
import 'package:tibyan/features/mushaf/data/page_ink.dart' show debugLastInk;
import 'package:tibyan/features/mushaf/presentation/widgets/mushaf_page.dart';
import 'package:tibyan/features/print/print_job.dart';
import 'package:tibyan/features/print/print_page.dart';
import 'package:tibyan/l10n/app_localizations.dart';

import '../testing/hidden_pages.dart';
import '../testing/pdf_pictures.dart';
import '../testing/pdf_reader.dart';
import '../testing/print_checks.dart';

/// Not a test of the suite: pages printed as the reader prints them (the A4
/// sheet, its frame and labels), turned back into pictures and held against
/// the page on screen, drawn by the app's own widget at the same scale and
/// at the same part of a pixel.
///
///   PRINT_SHEETS=warsh HIDE_PACKS=folder PRINT_PAGES=1,2,50 PRINT_OUT=out \
///     flutter test test/tools/print_sheets_audit_test.dart
///
/// Leaves `<edition>_<content>.pdf` in PRINT_OUT, to be looked at.
void main() {
  final env = Platform.environment;
  final name = env['PRINT_SHEETS'];
  testWidgets(
    'sheets of $name',
    skip: name == null,
    timeout: const Timeout(Duration(minutes: 30)),
    (tester) async {
      final edition = MushafEdition.values.byName(name!);
      final hidden = HiddenPages.open(packsFrom(env, edition));
      final c = await hidden.container(tester, edition);
      await tester.runAsync(
        () =>
            (FontLoader('UthmanTahaNaskh')..addFont(
                  rootBundle.load('assets/fonts/kfgqpc/UthmanTN_v2-0.ttf'),
                ))
                .load(),
      );
      MushafPage.clearBaked();
      late WidgetRef ref;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: Consumer(
            builder: (_, r, _) {
              ref = r;
              return const SizedBox();
            },
          ),
        ),
      );
      final out = Directory(env['PRINT_OUT']!)..createSync(recursive: true);
      // The pictures compared: Ubuntu lets Ghostscript write in few folders
      // but the system's temporary one.
      final work = Directory.systemTemp.createTempSync('print_sheets');
      addTearDown(() => work.deleteSync(recursive: true));
      final pages = [
        for (final p in env['PRINT_PAGES']!.split(',')) int.parse(p),
      ];
      late File asIs;
      for (final content in PrintContent.values) {
        final file = File('${out.path}/${name}_${content.name}.pdf');
        if (content == PrintContent.asIs) asIs = file;
        await tester.runAsync(
          () => makePrintFile(
            ref,
            file,
            pages: pages,
            options: PrintOptions(content: content, original: false),
            style: c.read(themeRegistryProvider).styles.first,
            l: lookupAppLocalizations(const Locale('ar')),
          ),
        );
      }

      final faults = <String>[];
      final sheets = readPdf(asIs);
      for (final (i, page) in pages.indexed) {
        final data = (await tester.runAsync(() => hiddenPageData(c, page)))!;
        if (data.verses.isEmpty) continue;
        // As large as the page's own shape: scaled whole, not line by line.
        final size = edition.isSvg
            ? const Size(1100, 1740)
            : const Size(1300, 1700);
        Future<PageShot> shot(Offset shift) => shootHidden(
          tester,
          c,
          page,
          HideMode.none,
          data,
          size: size,
          fill: edition.isSvg ? null : PageFill.lines,
          // At night an outlined page is all one ink, as on paper: the markers
          // of the artwork are a shade lighter than its black (#231f20).
          theme: edition.isSvg ? ThemeModeId.night : ThemeModeId.light,
          shift: shift,
          ratio: 2,
        );
        // Has the page's ink read, for where it is.
        debugLastInk = null;
        await shootHidden(
          tester,
          c,
          page,
          HideMode.recite,
          data,
          size: const Size(412, 860),
        );
        var on = await shot(Offset.zero);
        // Where an edition unit is on the sheet, from the file itself.
        final m = RegExp(
          r'q ([\d.]+) 0 0 -([\d.]+) (-?[\d.]+) (-?[\d.]+) cm /P0 ',
        ).firstMatch(sheets[i].content)!;
        final [kx, ky, ox, oy] = [
          for (var g = 1; g <= 4; g++) double.parse(m[g]!),
        ];
        const unit = Rect.fromLTWH(0, 0, 100, 100);
        final scale = on.toScreen(unit).width / 100;
        final down = on.toScreen(unit).height / 100;
        if ((scale - down).abs() > 0.002 || kx != ky) {
          faults.add('page $page: scaled $scale by $down on screen');
          continue;
        }
        final px = scale / kx;
        double part(double v) => v - v.floorToDouble();
        final at = Offset(ox * px, (sheets[i].height - oy) * px);
        final zero = on.toScreen(unit).topLeft;
        on = await shot(
          Offset(part(at.dx) - part(zero.dx), part(at.dy) - part(zero.dy)) / 2,
        );
        final placed = on.toScreen(unit).topLeft;
        // Both drawn larger than they are compared, then made smaller: each
        // program's own soft edges are coarser than that (poppler's a little
        // too full: less so the larger).
        final fine = edition.isSvg ? 6 : 4;
        final printed = (await tester.runAsync(() async {
          final base = '${work.path}/${i + 1}';
          // Page images by Ghostscript: poppler moves some of a picture.
          final [file] = await drawPdf(
            edition.isSvg ? 'pdftoppm' : 'gs',
            [
              if (edition.isSvg) ...[
                ...['-gray', '-r', '${px * 72 * fine}'],
                ...['-f', '${i + 1}', '-l', '${i + 1}', '-singlefile'],
                ...[asIs.path, base],
              ] else ...[
                ...ghostscript,
                ...['-r${px * 72 * fine}', '-dInterpolateControl=-1'],
                ...['-dFirstPage=${i + 1}', '-dLastPage=${i + 1}'],
                ...['-o', '$base.pgm', asIs.path],
              ],
            ],
            [File('$base.pgm')],
            pdf: asIs,
          );
          final ink = Ink.ofPgm(file.readAsBytesSync());
          file.deleteSync();
          return ink;
        }))!;
        // The part both have: the page's own ink.
        final dx = (at.dx - placed.dx).round(),
            dy = (at.dy - placed.dy).round();
        final screen = Ink.ofRgba(on.bytes, on.width);
        final full = screen.at.reduce(math.max);
        final a = Uint8List(on.width * on.height);
        final clip = on.toScreen(_block(data)).inflate(2);
        // The print there, moved by [by] parts of a pixel: each pixel is the
        // mean of just what it covers of the larger picture, so that no part
        // of a pixel is left over by rounding (that alone made up to 44
        // levels at an edge, with one version of Ghostscript and not another).
        Uint8List there(Offset by) {
          final ox = by.dx * fine, oy = by.dy * fine;
          final nx = ox.floor(), ny = oy.floor();
          final fx = ox - nx, fy = oy - ny;
          double share(int k, double f) => k == 0
              ? 1 - f
              : k == fine
              ? f
              : 1;
          final wx = [for (var k = 0; k <= fine; k++) share(k, fx)];
          final wy = [for (var k = 0; k <= fine; k++) share(k, fy)];
          final b = Uint8List(on.width * on.height);
          for (var y = clip.top.floor(); y < clip.bottom; y++) {
            for (var x = clip.left.floor(); x < clip.right; x++) {
              if (x < 0 || y < 0 || x >= on.width || y >= on.height) continue;
              final to = y * on.width + x;
              a[to] = screen.at[to] * 255 ~/ full;
              final sx = (x + dx) * fine + nx, sy = (y + dy) * fine + ny;
              if (sx < 0 ||
                  sy < 0 ||
                  sx + fine >= printed.width ||
                  sy + fine >= printed.height) {
                continue;
              }
              var sum = 0.0;
              for (var k = 0; k <= fine; k++) {
                final row = (sy + k) * printed.width + sx;
                for (var i = 0; i <= fine; i++) {
                  sum += printed.at[row + i] * wx[i] * wy[k];
                }
              }
              b[to] = (sum / (fine * fine)).round();
            }
          }
          return b;
        }

        var b = there(Offset.zero);
        // The screen puts a page on whole pixels, the sheet does not: the
        // part of a pixel between them, one for the whole page. Any letter
        // moved by itself stays a difference.
        var off = _between(a, b, on.width);
        if (off.dx.abs() <= 1 && off.dy.abs() <= 1) {
          b = there(off);
          // Once more, from there: the first is a little short of it.
          off += _between(a, b, on.width);
          b = there(off);
        }
        if (off.dx.abs() > 1 || off.dy.abs() > 1) {
          faults.add('page $page: $off px from its place');
        }
        // A page image is enlarged by the screen in one way and by the
        // printer in another, so it is compared under its own size;
        // print_audit_test holds the printed image to the source pixel for
        // pixel. Here it is the place and the size on the sheet.
        final by = edition.isSvg ? 2 : (scale / 0.6).ceil();
        final wrong = checkSame(
          Ink(a, on.width).smaller(by),
          Ink(b, on.width).smaller(by),
          'page $page, print against the screen',
        );
        faults.addAll(wrong);
        if (env['PRINT_PLANT'] == '1') {
          // The same check, with one real fault at a time in the print.
          final pitch = data.lines.height;
          final parts = [
            for (final p in debugLastInk!.parts)
              if (p.unit >= 0) on.toScreen(p.bounds),
          ];
          final line = pitch * scale;
          final dot = parts
              .where((r) => r.longestSide > line * 0.06)
              .reduce((a, b) => a.longestSide < b.longestSide ? a : b);
          final letter = parts.firstWhere((r) => r.longestSide > line * 0.4);
          final row = Rect.fromLTRB(
            0,
            letter.center.dy - line / 2,
            on.width.toDouble(),
            letter.center.dy + line / 2,
          );
          // What is in [r] put [x] and [y] px further, or taken out.
          Uint8List moved(Rect r, int x, int y, {bool gone = false}) {
            final out = Uint8List.fromList(b);
            for (var j = r.top.floor(); j < r.bottom.ceil(); j++) {
              for (var i = r.left.floor(); i < r.right.ceil(); i++) {
                if (i < x || i >= on.width || j < y || j >= on.height) continue;
                out[j * on.width + i] = gone
                    ? 0
                    : b[(j - y) * on.width + i - x];
              }
            }
            return out;
          }

          Faults found(Uint8List p, String what) => checkSame(
            Ink(a, on.width).smaller(by),
            Ink(p, on.width).smaller(by),
            what,
          );
          final lost = found(
            moved(dot.inflate(1), 0, 0, gone: true),
            'a dot of ${(dot.longestSide / scale).toStringAsFixed(1)} units '
            'lost',
          );
          // ignore: avoid_print
          print('PLANTED $name $page: $lost');
          expect(lost, isNotEmpty);
          // The least move of a letter and of a row that is found: a unit is
          // two tenths of a millimetre on the sheet for a page image, half a
          // millimetre for an outlined page.
          for (final (what, r, x, y) in [
            ('a letter aside', letter, 1, 0),
            ('a letter down', letter, 0, 1),
            ('a row aside', row, 1, 0),
            ('a row down', row, 0, 1),
          ]) {
            var n = 1;
            while (n < line && found(moved(r, x * n, y * n), what).isEmpty) {
              n++;
            }
            // ignore: avoid_print
            print(
              'PLANTED $name $page: $what, found from $n px, '
              '${(n / scale).toStringAsFixed(2)} units',
            );
            expect(n / line, lessThan(0.04), reason: '$name $page: $what');
          }
        }
        // Both pictures of a page that fails, to be looked at.
        for (final (what, ink) in [
          if (wrong.isNotEmpty) ...[('screen', a), ('print', b)],
        ]) {
          File('${out.path}/fault_${name}_${page}_$what.pgm').writeAsBytesSync([
            ...'P5 ${on.width} ${on.height} 255\n'.codeUnits,
            for (final v in ink) 255 - v,
          ]);
        }
        // ignore: avoid_print
        print(
          'SHEET $name $page: ${wrong.isEmpty ? 'same' : wrong.single} '
          '(${scale.toStringAsFixed(3)} px a unit, $off)',
        );
      }
      await tester.runAsync(hidden.close);
      expect(faults, isEmpty);
    },
  );
}

/// How far picture [b] is moved against [a], by the change of the edges.
Offset _between(Uint8List a, Uint8List b, int w) {
  var xx = 0.0, xy = 0.0, yy = 0.0, xd = 0.0, yd = 0.0;
  for (var i = w; i < a.length - w; i++) {
    final gx = (a[i + 1] - a[i - 1]) / 2, gy = (a[i + w] - a[i - w]) / 2;
    if (gx == 0 && gy == 0) continue;
    final d = a[i] - b[i];
    xx += gx * gx;
    xy += gx * gy;
    yy += gy * gy;
    xd += gx * d;
    yd += gy * d;
  }
  final k = xx * yy - xy * xy;
  return Offset((yy * xd - xy * yd) / k, (xx * yd - xy * xd) / k);
}

/// Where the page's ink is, in its units: the words, and all above and below
/// them as wide, short of the sheet's own frame.
Rect _block(HiddenPageData data) {
  Rect? all;
  void add(Rect r) => all = all?.expandToInclude(r) ?? r;
  if (data.lines.whole) {
    // An opening page's ornament reaches into the sheet's margins.
    debugLastInk!.units.expand((u) => u.rects).forEach(add);
  } else {
    for (final p in debugLastInk!.parts) {
      if (p.bounds.right >= -20) add(p.bounds);
    }
  }
  data.markers.forEach(add);
  return all!;
}
