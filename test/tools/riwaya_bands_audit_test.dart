import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/features/mushaf/data/compiled_svg.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/mushaf_page.dart';

/// Not a test: draws every page of an installed riwaya pack in its 15 line
/// bands ([pageLineClips]) at their printed places, and compares each pixel
/// with the page drawn whole. It also counts the pixels that are in no band
/// or in two. The renderer smooths the edge of a shape behind a clip that is
/// no rectangle by another method, so edge pixels differ a little wherever
/// they are; `BANDS_FINE=8` draws both eight times as large and brings them
/// down again, and what is left is only a true difference. Pages of `$BANDS_SHEET`
/// (a comma list) are written to `$BANDS_OUT/NNN.png` with the lines spread
/// by 14 units. Runs only with `BANDS_PACK=<pack folder>` (and
/// `BANDS_PAGES=from-to`).
void main() {
  final env = Platform.environment;
  final pack = env['BANDS_PACK'];
  testWidgets(
    'riwaya bands audit',
    (tester) async {
      final fine = int.parse(env['BANDS_FINE'] ?? '1');
      final scale = 2.0 * fine;
      String read(String name) => utf8.decode(
        XZDecoder().decodeBytes(File('$pack/$name').readAsBytesSync()),
      );
      final data = jsonDecode(read('riwaya.json.xz')) as Map<String, dynamic>;
      final grid = (data['grid'] as List).cast<num>();
      final range = (env['BANDS_PAGES'] ?? '3-604').split('-').map(int.parse);
      final sheet = {
        for (final s in (env['BANDS_SHEET'] ?? '').split(','))
          if (s.isNotEmpty) int.parse(s),
      };
      var pages = 0, differ = 0, worst = 0, noBand = 0, twoBands = 0;
      final smoothed = [0, 0];
      final list = <String>[];
      await tester.runAsync(() async {
        for (var page = range.first; page <= range.last; page++) {
          if (env['BANDS_ONLY_SHEET'] == '1' && !sheet.contains(page)) continue;
          final name = '$page'.padLeft(3, '0');
          final svg = read('$name.svg.xz');
          final info = await compiledSvgPicture(svg, name: name);
          final vb = RegExp('viewBox="([^"]+)"')
              .firstMatch(svg)![1]!
              .trim()
              .split(RegExp(r'[\s,]+'))
              .map(double.parse)
              .toList();
          final box = Rect.fromLTWH(vb[0], vb[1], vb[2], vb[3]);
          final overflow = <int, List<Path>>{};
          for (final o in (data['overflow']['$page'] ?? const []) as List) {
            (overflow[o[0] as int] ??= []).add(parseOutline(o[1] as String));
          }
          final clips = pageLineClips(
            box,
            [
              for (final c in data['cuts']['$page'] as List)
                (c as num).toDouble(),
            ],
            overflow,
            firstLine: grid[0].toDouble(),
            pitch: grid[1].toDouble(),
          );
          Future<ui.Image> draw({
            bool bands = true,
            double spread = 0,
            bool smooth = false,
            bool plain = false,
          }) {
            final w = (box.width * scale).round();
            final h = ((box.height + 14 * spread) * scale).round();
            final rec = ui.PictureRecorder();
            final c = Canvas(rec)
              ..drawColor(plain ? Colors.black : Colors.white, BlendMode.src);
            for (var j = 0; j < (bands ? 15 : 1); j++) {
              c
                ..save()
                ..scale(scale)
                ..translate(-box.left, -box.top + j * spread);
              if (bands) c.clipPath(clips[j], doAntiAlias: smooth);
              if (plain) {
                // Each band adds 16 to the pixels it holds.
                c.drawRect(
                  box,
                  Paint()
                    ..isAntiAlias = false
                    ..blendMode = BlendMode.plus
                    ..color = const Color(0xFF101010),
                );
              } else {
                c
                  ..translate(box.left, box.top)
                  ..drawPicture(info.picture);
              }
              c.restore();
            }
            return rec.endRecording().toImage(w, h);
          }

          // The red of each pixel, or the mean of [fine] by [fine] of them.
          Future<Uint8List> bytes(ui.Image i) async {
            final px = (await i.toByteData())!.buffer.asUint8List();
            final w = i.width ~/ fine, h = i.height ~/ fine;
            final sum = Uint32List(w * h);
            for (var y = 0; y < h * fine; y++) {
              for (var x = 0; x < w * fine; x++) {
                sum[y ~/ fine * w + x ~/ fine] += px[(y * i.width + x) * 4];
              }
            }
            i.dispose();
            return Uint8List.fromList([
              for (final v in sum) v ~/ (fine * fine),
            ]);
          }

          final whole = await bytes(await draw(bands: false));
          final b = await bytes(await draw());
          final soft = await bytes(await draw(smooth: true));
          final held = await bytes(await draw(plain: true));
          var n = 0, most = 0, none = 0, twice = 0;
          for (var i = 0; i < whole.length; i++) {
            final d = (whole[i] - b[i]).abs();
            if (d > 0) n++;
            if (d > most) most = d;
            if (held[i] < 16) none++;
            if (held[i] > 16) twice++;
            final s = (whole[i] - soft[i]).abs();
            if (s > 40) smoothed[0]++;
            if (s > smoothed[1]) smoothed[1] = s;
          }
          noBand += none;
          twoBands += twice;
          if (env['BANDS_DIFF'] == '1') {
            Directory(env['BANDS_OUT']!).createSync(recursive: true);
            for (final (k, v) in [('w', whole), ('b', b), ('s', soft)]) {
              File('${env['BANDS_OUT']}/$name.$k').writeAsBytesSync(v);
            }
          }
          pages++;
          if (n > 0) {
            differ++;
            list.add('$page:$n/$most');
          }
          if (most > worst) worst = most;
          if (sheet.contains(page)) {
            final img = await draw(spread: 14, smooth: true);
            final png = await img.toByteData(format: ui.ImageByteFormat.png);
            File('${env['BANDS_OUT']}/$name.png')
              ..parent.createSync(recursive: true)
              ..writeAsBytesSync(png!.buffer.asUint8List());
          }
          info.picture.dispose();
        }
      });
      debugPrint(
        'BANDS $pack: $pages pages, $differ differ from the whole page '
        '(most by $worst of 255) ${list.take(12).join(' ')}; '
        'pixels in no band $noBand, in two $twoBands; '
        'bands with smoothed edges, over 40: '
        '${smoothed[0]} px, most ${smoothed[1]}',
        wrapWidth: 4000,
      );
    },
    skip: pack == null,
    timeout: const Timeout(Duration(minutes: 40)),
  );
}
