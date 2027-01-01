import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/core/settings/app_settings.dart';
import 'package:tibyan/core/theme/theme_tokens.dart';
import 'package:tibyan/features/mushaf/data/page_ink.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/mushaf_page.dart';

import '../testing/hidden_pages.dart';

/// Not a test of the suite: the audit of hidden pages. Draws every page of
/// an edition with its words hidden, in each way the app hides them, and
/// reports the ink left outside the verse-end markers.
///
/// Runs only with HIDE_AUDIT set to an edition; tools/audit_hidden_words.sh
/// sets it up (the pack, its page count, the shards) and sums up.
///
///   HIDE_AUDIT=warsh      a [MushafEdition]'s name, or a new riwaya's
///   HIDE_PACK=folder      its unpacked pack; or HIDE_PACKS, a folder with
///                         every pack as installed (`packs/<pack id>/`)
///   HIDE_PAGES=3-60       the pages (or 7,9,20-25)
///   HIDE_MODES=memorize,recite,test,tasmee   (default), or any others of
///                         [HideMode]. Each is held against
///                         the whole page: ink left (`pixels`) that is no
///                         kept piece's, and kept ink gone (`lost`)
///   HIDE_SIZE=412x860     the page's room, logical
///   HIDE_RATIO=1.5        pixels per logical pixel
///   HIDE_FILL=lines       lines | stretch | full | none (framed layout)
///   HIDE_THEME=light, HIDE_STYLE=zakhrafa
///   HIDE_OUT=folder       `<edition>.jsonl`, a line a page and mode, and a
///                         crop of each shard's worst page
///   HIDE_SAVE=1           saves every picture whole
void main() {
  final env = Platform.environment;
  final name = env['HIDE_AUDIT'];

  testWidgets(
    'hidden pages of $name',
    (tester) async {
      final edition = editionNamed(name!);
      final root = env['HIDE_PACK'] == null
          ? Directory(env['HIDE_PACKS']!)
          : packRootOf(Directory(env['HIDE_PACK']!), edition);
      final wanted = [
        for (final part in env['HIDE_PAGES']!.split(','))
          if (part.split('-').map(int.parse).toList() case final ends)
            for (var p = ends.first; p <= ends.last; p++) p,
      ];
      final modes = {
        // Every other picture is held against the whole page.
        HideMode.none,
        for (final m
            in (env['HIDE_MODES'] ?? 'memorize,recite,test,tasmee').split(','))
          HideMode.values.byName(m),
      };
      final size = (env['HIDE_SIZE'] ?? '412x860').split('x');
      final ratio = double.parse(env['HIDE_RATIO'] ?? '1.5');
      final fill = env['HIDE_FILL'] == 'none'
          ? null
          : PageFill.values.byName(env['HIDE_FILL'] ?? 'lines');
      final theme = ThemeModeId.values.byName(env['HIDE_THEME'] ?? 'light');
      final style = env['HIDE_STYLE'] ?? 'zakhrafa';
      final out = Directory(env['HIDE_OUT'] ?? 'build/hidden_audit')
        ..createSync(recursive: true);
      final log = File('${out.path}/$name.jsonl');
      final pages = HiddenPages.open(root);
      final c = await pages.container(tester, edition);
      MushafPage.clearBaked();
      final worst = <HideMode, (int, PageShot, Rect, int)>{};
      for (final page in wanted) {
        final data = (await tester.runAsync(() => hiddenPageData(c, page)))!;
        if (data.verses.isEmpty) {
          log.writeAsStringSync(
            '${jsonEncode({'page': page, 'mode': 'no text'})}\n',
            mode: FileMode.append,
          );
          continue;
        }
        PageShot? whole;
        debugLastInk = null;
        for (final mode in modes) {
          if (mode == HideMode.tasmee && edition != MushafEdition.madina1441) {
            continue;
          }
          final shot = await shootHidden(
            tester,
            c,
            page,
            mode,
            data,
            size: Size(double.parse(size[0]), double.parse(size[1])),
            ratio: ratio,
            fill: fill,
            theme: theme,
            style: style,
          );
          if (mode == HideMode.none) {
            whole = shot;
            if (env['HIDE_SAVE'] == '1') {
              await saveShot(
                tester,
                shot,
                null,
                File('${out.path}/${name}_p${page}_none.png'),
              );
            }
            continue;
          }
          final e = await exactly(tester, whole!, shot, data, memo: mode.memo);
          final at = e.leftAt ?? e.lostAt;
          final kept = keptInText(data).length;
          final blank = undrawn(whole, data).length;
          // Verses with no word boxes in this edition: hidden whole, so with
          // no cue and no word left of them. No fault of the page's ink.
          final noWords =
              mode.memo?.wholeVersesOn(data.verses, data.boxes).length ?? 0;
          log.writeAsStringSync(
            '${jsonEncode({
              'page': page,
              'mode': mode.name,
              'pixels': e.left,
              if (e.lost > 0) 'lost': e.lost,
              if (kept > 0) 'kept': kept,
              if (e.noCue > 0) 'nocue': e.noCue,
              if (e.wholeCue > 0) 'wholecue': e.wholeCue,
              if (e.sliver > 0) 'sliver': e.sliver,
              if (noWords > 0) 'nowords': noWords,
              if (blank > 0) 'undrawn': blank,
              if (data.uncertified > 0) 'uncertified': data.uncertified,
              if (!markerInk(shot, data)) 'markers': 'missing',
              if (at case final b?) 'at': [b.center.dx, b.center.dy],
              'size': env['HIDE_SIZE'] ?? '412x860',
              'fill': fill?.name ?? 'none',
              'theme': '$style/${theme.name}',
            })}\n',
            mode: FileMode.append,
          );
          if (at != null && e.left + e.lost > (worst[mode]?.$1 ?? 0)) {
            worst[mode] = (e.left + e.lost, shot, at, page);
          }
          if (env['HIDE_SAVE'] == '1') {
            await saveShot(
              tester,
              shot,
              null,
              File('${out.path}/${name}_p${page}_${mode.name}.png'),
            );
          }
          if (env['HIDE_SAVE_ISSUES'] == '1' && at != null) {
            await saveShot(
              tester,
              shot,
              at,
              File('${out.path}/issue_${name}_p${page}_${mode.name}.png'),
            );
          }
        }
      }
      for (final MapEntry(key: mode, value: (_, shot, box, page))
          in worst.entries) {
        await saveShot(
          tester,
          shot,
          box,
          File('${out.path}/crop_${name}_p${page}_${mode.name}.png'),
        );
      }
      await tester.runAsync(pages.close);
    },
    skip: name == null,
    timeout: const Timeout(Duration(hours: 2)),
  );
}

/// Writes [shot] (its [box] only, when given) as a PNG.
Future<void> saveShot(WidgetTester tester, PageShot shot, Rect? box, File to) =>
    tester.runAsync(() async {
      final buffer = await ui.ImmutableBuffer.fromUint8List(
        shot.bytes.buffer.asUint8List(),
      );
      final codec = await ui.ImageDescriptor.raw(
        buffer,
        width: shot.width,
        height: shot.height,
        pixelFormat: ui.PixelFormat.rgba8888,
      ).instantiateCodec();
      final image = (await codec.getNextFrame()).image;
      final all = Rect.fromLTWH(
        0,
        0,
        shot.width.toDouble(),
        shot.height.toDouble(),
      );
      final part = box == null ? all : box.intersect(all);
      final recorder = ui.PictureRecorder();
      Canvas(recorder)
          .drawImageRect(image, part, Offset.zero & part.size, Paint());
      final cut = await recorder.endRecording().toImage(
        part.width.round(),
        part.height.round(),
      );
      final png = await cut.toByteData(format: ui.ImageByteFormat.png);
      to.writeAsBytesSync(png!.buffer.asUint8List());
    });
