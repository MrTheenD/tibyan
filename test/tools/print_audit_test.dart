import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart' hide Ink;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/core/db/ayahinfo_database.dart';
import 'package:tibyan/core/settings/app_settings.dart';
import 'package:tibyan/features/mushaf/data/compiled_svg.dart';
import 'package:tibyan/features/mushaf/data/page_ink.dart';
import 'package:tibyan/features/mushaf/data/writing_lines.dart';
import 'package:tibyan/features/mushaf/mushaf_providers.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/hidden_words.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/image_page.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/mushaf_page.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/old_mushaf_page.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/shamarly_page.dart';
import 'package:tibyan/features/print/pdf_file.dart';
import 'package:tibyan/features/print/print_page.dart';

import '../testing/hidden_pages.dart';
import '../testing/pdf_pictures.dart';
import '../testing/print_checks.dart';

/// Not a test of the suite: the audit of the writing lines, the faint text
/// and the printed pages, over every page of an edition. tools/audit_print.sh
/// sets it up and sums up.
///
///   PRINT_AUDIT=warsh       a [MushafEdition]'s name
///   HIDE_PACK=folder        its unpacked pack; or HIDE_PACKS, a folder with
///                           every pack as installed (`packs/<pack id>/`)
///   PRINT_PAGES=1-3,50      the pages
///   PRINT_OUT=folder        `<edition>.jsonl`, a line a page
///   PRINT_SAVE=1            saves the pictures of each page
///
/// Each page is drawn by the app's own widget: whole, with nothing but what
/// is never hidden, with lines, and faint. It is printed (lines, faint and
/// the page as it is) on a sheet of the page's own size, turned back into
/// pictures by poppler (pdftoppm), and these held against each other and
/// against the edition's own artwork. See ../testing/print_checks.dart.
void main() {
  final env = Platform.environment;
  final name = env['PRINT_AUDIT'];

  testWidgets(
    'writing lines and print of $name',
    (tester) async {
      final edition = editionNamed(name!);
      final root = packsFrom(env, edition);
      final wanted = [
        for (final part in env['PRINT_PAGES']!.split(','))
          if (part.split('-').map(int.parse).toList() case final ends)
            for (var p = ends.first; p <= ends.last; p++) p,
      ];
      final out = Directory(env['PRINT_OUT'] ?? 'build/print_audit')
        ..createSync(recursive: true);
      final log = File('${out.path}/$name.jsonl');
      final save = env['PRINT_SAVE'] == '1';
      final pages = HiddenPages.open(root);
      final c = await pages.container(tester, edition);
      late WidgetRef ref;
      final finder = UncontrolledProviderScope(
        container: c,
        child: Consumer(
          builder: (_, r, _) {
            ref = r;
            return const SizedBox();
          },
        ),
      );
      MushafPage.clearBaked();
      if (edition == MushafEdition.madina1405) {
        // It keeps a table of its pages for good: read outside the test's
        // clock, or nothing outside it could ever wait for it.
        await tester.pumpWidget(finder);
        await tester.runAsync(
          () async => (await loadOldPage(ref, wanted.first)).image.dispose(),
        );
      }
      final work = Directory.systemTemp.createTempSync('print_audit');

      for (final page in wanted) {
        final data = (await tester.runAsync(() => hiddenPageData(c, page)))!;
        final screen = <String>[], print = <String>[];
        final noText = data.verses.isEmpty;
        var kept = const <Object>[];
        var signs = const <Rect>[];
        late final List<_Row> rows;

        if (!noText) {
          rows = (await tester.runAsync(() => _rowsOf(c, page, data)))!;
          debugLastInk = null;
          Future<PageShot> shot(HideMode mode, [HiddenPlace? place]) =>
              shootHidden(
                tester,
                c,
                page,
                mode,
                data,
                size: const Size(412, 860),
                ratio: 1.5,
                hiddenPlace: place ?? HiddenPlace.blank,
              );
          const partly = [
            HideMode.alternate,
            HideMode.firstWord,
            HideMode.firstLetter,
          ];
          // The lines of the modes that show some words, alone: seconds for
          // what a whole audit takes minutes to say. Counts as no audit.
          if (env['PRINT_LINES'] == '1') {
            await shot(HideMode.recite);
            log.writeAsStringSync(
              '${jsonEncode({
                'page': page,
                'lines only': true,
                'screen': [for (final mode in partly)
                  for (final fault in _partly(mode, data, regularGrid: edition.fromServer)) '${mode.name}: $fault'],
              })}\n',
              mode: FileMode.append,
            );
            continue;
          }
          final whole = await shot(HideMode.none);
          final only = await shot(HideMode.recite);
          final lines = await shot(HideMode.memorize, HiddenPlace.lines);
          final faint = await shot(HideMode.memorize, HiddenPlace.faint);
          final [all, k, l, f] = [
            for (final s in [whole, only, lines, faint])
              Ink.ofRgba(s.bytes, s.width),
          ];
          Rect at(int line, Rect r) => data.drawnAt(lines, line, r);
          final opening = data.lines.whole;
          final markers = [
            for (final m in data.markers) at(data.lines.lineOf(m.center.dy), m),
          ];
          final bands = [
            for (final (j, r) in rows.indexed)
              (band: at(opening ? 0 : j, r.band), text: r.text),
          ];
          final pitch = opening ? bands.first.band.height : _pitchOf(bands);
          if (edition == MushafEdition.shamarly && !opening) {
            await tester.pumpWidget(finder);
            signs = (await tester.runAsync(() => _redSigns(ref, page)))!;
          }
          screen
            ..addAll(
              checkWritingLines(
                all: all,
                kept: k,
                lines: l,
                rows: bands,
                markers: markers,
                pitch: pitch,
                opening: opening,
                signs: [
                  for (final r in signs) at(data.lines.lineOf(r.center.dy), r),
                ],
              ),
            )
            ..addAll(
              checkFaint(all: all, kept: k, faint: f, strength: faintInk),
            );
          final same = await exactly(tester, whole, only, data);
          if (same.left > 0) screen.add('ink left hidden: ${same.left} px');
          if (same.lost > 0) screen.add('kept ink gone: ${same.lost} px');
          if (keptInText(data).isNotEmpty) {
            screen.add('text taken for a header');
          }
          kept = _keptPieces(data);
          // (The biggest piece of a verse without word boxes can be the pale
          // line over it; its rows are asked for above all the same.)
          final blank = undrawn(whole, data).where((u) => u.word > 0);
          if (blank.isNotEmpty) {
            screen.add('${blank.length} words not drawn: ${blank.take(3)}');
          }
          for (final mode in partly) {
            for (final fault in _partly(
              mode,
              data,
              regularGrid: edition.fromServer,
            )) {
              screen.add('${mode.name}: $fault');
            }
            if (save) {
              final s = await shot(mode, HiddenPlace.lines);
              _savePgm(
                File('${out.path}/${name}_p${page}_${mode.name}.pgm'),
                Ink.ofRgba(s.bytes, s.width),
              );
            }
          }
          if (env['PRINT_PLANT'] == '1' && !opening) {
            // Two lines with a word shown between them, not a marker.
            bool besideWord(WritingLine a, WritingLine b) =>
                a.row == b.row &&
                !data.markers.any(
                  (m) =>
                      (m.center.dy - a.to.dy).abs() < data.lines.height / 2 &&
                      m.center.dx < a.to.dx &&
                      m.center.dx > b.from.dx,
                );
            for (final MapEntry(key: what, value: plant) in {
              // One under a word, not a verse without word boxes.
              'a line left out': (List<WritingLine> l) {
                final x = l.indexWhere(
                  (e) => debugLastInk!.units.any(
                    (u) =>
                        u.word > 0 &&
                        u.rects.any(
                          (r) =>
                              r.contains((e.from + e.to) / 2) &&
                              r.width < data.lines.height * 1.5,
                        ),
                  ),
                );
                expect(x, isNot(-1));
                return [...l]..removeAt(x);
              },
              'a line on through a word shown': (List<WritingLine> l) => [
                ...l,
                for (final (a, b) in [
                  for (var i = 1; i < l.length; i++)
                    if (besideWord(l[i - 1], l[i])) (l[i - 1], l[i]),
                ].take(1))
                  (row: a.row, from: a.from, to: b.to),
              ],
              'a line under a word shown': (List<WritingLine> l) => [
                ...l,
                for (final (a, b) in [
                  for (var i = 1; i < l.length; i++)
                    if (besideWord(l[i - 1], l[i])) (l[i - 1], l[i]),
                ].take(1))
                  (
                    row: a.row,
                    from: a.to.translate(0, data.lines.height * 0.2),
                    to: b.from.translate(0, data.lines.height * 0.2),
                  ),
              ],
            }.entries) {
              final found = _partly(
                HideMode.alternate,
                data,
                regularGrid: edition.fromServer,
                plant: plant,
              );
              File('${out.path}/planted.txt').writeAsStringSync(
                '$name $page | $what | ${found.take(2).join('; ')}\n',
                mode: FileMode.append,
              );
              expect(found, isNotEmpty, reason: '$name $page: $what');
            }
          }
          if (save) {
            for (final (n, i) in [
              ('s_all', all),
              ('s_lines', l),
              ('s_faint', f),
            ]) {
              _savePgm(File('${out.path}/${name}_p${page}_$n.pgm'), i);
            }
          }
        }

        // -- printed ------------------------------------------------------
        await tester.pumpWidget(finder);
        final (written, box, count) = (await tester.runAsync(() async {
          final lines = await printedPage(
            ref,
            page,
            content: PrintContent.lines,
            original: true,
            blackWhite: false,
          );
          final faint = await printedPage(
            ref,
            page,
            content: PrintContent.faint,
            original: false,
            blackWhite: false,
          );
          final arts = [lines.original, lines.hidden, faint.hidden];
          final file = File('${work.path}/$page.pdf');
          final pdf = await PdfFile.create(file);
          final box = arts.first!.box;
          for (final art in arts.nonNulls) {
            final id = await pdf.addDrawing(
              art.drawing,
              box: (art.box.left, art.box.top, art.box.right, art.box.bottom),
              images: {if (art.image case final i?) 'I': await pdf.addImage(i)},
            );
            await pdf.addPage(
              box.width,
              box.height,
              'q 1 0 0 -1 ${pdfNumber(-box.left, 4)} '
              '${pdfNumber(box.bottom, 4)} cm /P Do Q',
              {'P': id},
            );
          }
          await pdf.finish();
          return (file, box, arts.nonNulls.length);
        }))!;
        // Three pixels to a unit of an outlined page; an image's own pixels.
        final scale = edition.isSvg ? 3.0 : 1.0;
        final w = (box.width * scale).round(), h = (box.height * scale).round();
        // The two programs smooth edges each in its own way: compared as
        // drawn [fine] times as large (an image: as large as it is printed),
        // and brought down to size alike.
        final fine = edition.isSvg ? 3 : 2;
        final art = (await tester.runAsync(
          () => _artwork(ref, edition, page, box, w * fine, h * fine),
        ))!.smaller(fine);
        final made = (await tester.runAsync(() async {
          final base = '${work.path}/$page';
          // Poppler makes a picture a pixel larger than its place, and so
          // moves some of it; Ghostscript puts each of its pixels where the
          // file does. An outlined page is drawn by poppler, whose edges are
          // the finer.
          Future<List<Ink>> drawn(int times, {bool first = false}) async {
            final n = first && edition.isSvg ? 1 : count;
            final files = await drawPdf(
              edition.isSvg ? 'pdftoppm' : 'gs',
              [
                if (edition.isSvg) ...[
                  ...['-gray', if (first) '-l', if (first) '1'],
                  ...['-scale-to-x', '${w * times}'],
                  ...['-scale-to-y', '${h * times}'],
                  ...[written.path, base],
                ] else ...[
                  ...ghostscript,
                  ...['-r${72 * times}', '-o', '$base-%d.pgm', written.path],
                ],
              ],
              [for (var i = 1; i <= n; i++) File('$base-$i.pgm')],
              pdf: written,
            );
            final out = [
              for (final f in files)
                Ink.ofPgm(f.readAsBytesSync()).smaller(times),
            ];
            for (final f in files) {
              f.deleteSync();
            }
            return out;
          }

          final large = await drawn(fine, first: edition.isSvg);
          final out = [large.first, ...edition.isSvg ? await drawn(1) : large];
          written.deleteSync();
          return out;
        }))!;
        final original = made[1];
        print.addAll(checkSame(art, made[0], 'print against the artwork'));
        if (noText) {
          if (made.length != 2) {
            print.add('${made.length - 1} pictures of a cover');
          }
        } else {
          final [_, _, l, f] = made;
          Rect at(Rect r) => Rect.fromLTRB(
            (r.left - box.left) * w / box.width,
            (r.top - box.top) * h / box.height,
            (r.right - box.left) * w / box.width,
            (r.bottom - box.top) * h / box.height,
          );
          final places = [
            for (final m in data.markers) at(m),
            for (final p in debugLastInk!.parts)
              if (p.unit < 0) at(p.bounds),
          ];
          final opening = data.lines.whole;
          final bands = [
            for (final r in rows) (band: at(r.band), text: r.text),
          ];
          // Whether a letter that comes from outside [m] is at a pixel: a
          // tail that reaches in between the ring's points (Warsh, page 539).
          bool letter(Rect m, int x, int y) => debugLastInk!.parts.any((p) {
            if (p.unit < 0) return false;
            final r = at(p.bounds);
            if (!r.overlaps(m) ||
                m.inflate(m.width * 0.1).expandToInclude(r) ==
                    m.inflate(m.width * 0.1)) {
              return false;
            }
            double up(num v) => box.top + v * box.height / h;
            final ends = p.across(up(y - 1), up(y + 2));
            if (ends == null) return false;
            double over(double v) => (v - box.left) * w / box.width;
            return over(ends.$1) - 1 < x + 1 && over(ends.$2) + 1 > x;
          });
          Faults judge(Ink l, Ink f) {
            final k = keptOf(original, f, faintInk);
            return [
              ...checkWritingLines(
                all: original,
                kept: k,
                lines: l,
                rows: bands,
                markers: [for (final m in data.markers) at(m)],
                pitch: opening ? bands.first.band.height : _pitchOf(bands),
                opening: opening,
                signs: [for (final r in signs) at(r)],
              ),
              ...checkFaint(
                all: original,
                // As the page with lines has it, but for the lines.
                kept: withoutLines(l, k, places),
                faint: f,
                strength: faintInk,
              ),
              ...checkKeptPlaces(k, places),
              ...checkMarkers(original, k, [
                for (final m in data.markers) at(m),
              ], letter: letter),
            ];
          }

          print.addAll(judge(l, f));
          if (env['PRINT_PLANT'] == '1') {
            expect(print, isEmpty);
            final found = _planted(
              original,
              l,
              f,
              marker: data.markers.isEmpty ? null : at(data.markers.first),
              letter: at(
                debugLastInk!.parts
                    .where((p) => p.unit >= 0)
                    .reduce(
                      (a, b) =>
                          a.bounds.longestSide > b.bounds.longestSide ? a : b,
                    )
                    .bounds,
              ),
              judge: judge,
            );
            for (final MapEntry(:key, :value) in found.entries) {
              printOnFailure('$key: $value');
              File('${out.path}/planted.txt').writeAsStringSync(
                '$name $page | $key | ${value.join('; ')}\n',
                mode: FileMode.append,
              );
              expect(value, isNotEmpty, reason: '$name $page: $key');
            }
          }
          if (save) {
            for (final (n, i) in [
              ('p_all', original),
              ('p_lines', l),
              ('p_faint', f),
              ('p_kept', keptOf(original, f, faintInk)),
              ('p_art', art),
            ]) {
              _savePgm(File('${out.path}/${name}_p${page}_$n.pgm'), i);
            }
          }
        }
        log.writeAsStringSync(
          '${jsonEncode({'page': page, if (noText) 'no text': true, 'rows': noText ? 0 : rows.where((r) => r.text).length, 'screen': screen, 'print': print, if (kept.isNotEmpty) 'kept': kept})}\n',
          mode: FileMode.append,
        );
      }
      work.deleteSync(recursive: true);
      await tester.runAsync(pages.close);
    },
    skip: name == null,
    timeout: const Timeout(Duration(hours: 2)),
  );
}

/// The middles of the page's lines, evenly apart as they are printed: those
/// of the bands, but for the first and the last band, which hold the margin.
List<double> _centresOf(InkLines lines) {
  final n = lines.tops.length;
  final middles = [
    for (final (j, t) in lines.tops.indexed) (t + lines.bottoms[j]) / 2,
  ];
  if (n < 5) return middles;
  double middle(List<double> v) => (v..sort())[v.length ~/ 2];
  final step = middle([
    for (var i = 1; i < n - 1; i++)
      for (var j = i + 2; j < n - 1; j++) (middles[j] - middles[i]) / (j - i),
  ]);
  final start = middle([for (var i = 1; i < n - 1; i++) middles[i] - step * i]);
  return [for (var i = 0; i < n; i++) start + step * i];
}

/// The lines of a page that shows some of its words, by where the words are
/// printed (their biggest letter), whatever their boxes say: one under each
/// hidden word on its own row, none under a word shown.
///
/// [plant] puts a fault in the lines first, to prove that it is found.
Faults _partly(
  HideMode mode,
  HiddenPageData data, {
  bool regularGrid = false,
  List<WritingLine> Function(List<WritingLine>)? plant,
}) {
  final ink = debugLastInk!;
  final x = hiddenInteraction(mode, data, place: HiddenPlace.lines);
  final states = unitStates(x, ink.units);
  if (states == null) return const [];
  final lines = data.lines;
  // An opening page's one band is the whole page: the app has the pitch of an
  // outlined page's lines from its measures.
  final outlined = ink.parts.any((p) => p.contour != null);
  final pitch = lines.whole && outlined ? 35.75 : lines.height;
  var spans = writingLinesOn(
    units: ink.units,
    states: states,
    lines: lines,
    centres: _centresOf(lines),
    pitch: pitch,
    markers: data.markers,
    ink: ink,
    regularGrid: regularGrid,
  );
  if (plant != null) spans = plant(spans);
  // Of each its longest letter, not a wide mark over it (11:102:4, page 191 of
  // the Shamarly) nor the thin line over a sajda's words.
  final biggest = <int, InkPart>{};
  // And all of its ink, marks too: its middle says which row it is on. That
  // of one piece does not, in a word of short letters whose longest piece is
  // a mark (6:95:15 and 40:34:13 in the Shamarly).
  final whole = <int, Rect>{};
  final held = <int, List<InkPart>>{};
  for (final p in ink.parts) {
    final size = p.bounds;
    if (p.unit < 0 || size.width > pitch * 0.5 && size.height < pitch * 0.1) {
      continue;
    }
    (held[p.unit] ??= []).add(p);
    final b = biggest[p.unit];
    if (b == null || size.longestSide > b.bounds.longestSide) {
      biggest[p.unit] = p;
    }
  }
  // A part a row or more from a word's biggest letter is no part of it: a
  // stray outline given to the word beside (Khalaf, page 240) must not move
  // its middle off its row.
  for (final MapEntry(key: i, value: parts) in held.entries) {
    final near = biggest[i]!.bounds.center.dy;
    for (final p in parts) {
      if ((p.bounds.center.dy - near).abs() > pitch * 0.6) continue;
      whole[i] = whole[i]?.expandToInclude(p.bounds) ?? p.bounds;
    }
  }
  // Whether a hidden word is written at [x] on [row]: it can stand in the
  // hollow of the tail of a word shown (53:59, page 447), its line
  // over that tail. (A line through the tail is a fault all the same.)
  bool hiddenAt(double x, double down) => ink.parts.any(
    (p) =>
        p.unit >= 0 &&
        states[p.unit] == UnitState.hidden &&
        ink.units[p.unit].word > 0 &&
        p.bounds.longestSide >= pitch * 0.2 &&
        (p.bounds.center.dy - down).abs() < pitch * 0.4 &&
        ink.units[p.unit].rects.any((r) => r.left <= x && x <= r.right),
  );
  final faults = <String>[];
  for (final (i, u) in ink.units.indexed) {
    final p = biggest[i];
    // A verse without word boxes is on many rows.
    if (p == null || u.word == 0) continue;
    var r = p.inkBounds;
    // All of a hidden word: a line may stop short of its tall first letter.
    if (states[i] == UnitState.hidden) {
      for (final o in ink.parts) {
        if (o.unit == i &&
            o.bounds.longestSide >= pitch * 0.2 &&
            !(o.bounds.width > pitch * 0.5 && o.bounds.height < pitch * 0.1)) {
          r = r.expandToInclude(o.inkBounds);
        }
      }
    }
    final down = whole[i]!.center.dy;
    final under = spans.any(
      (s) =>
          // By its place, the letters being on the line or a little over it.
          s.from.dy > down - pitch * 0.35 &&
          s.from.dy < down + pitch * 0.55 &&
          (states[i] == UnitState.hidden
              ? math.min(s.from.dx, r.right) - math.max(s.to.dx, r.left) > 0
              : s.from.dx > r.center.dx &&
                    s.to.dx < r.center.dx &&
                    !hiddenAt(r.center.dx, down)),
    );
    String at(num v) => v.toStringAsFixed(0);
    final where =
        '${u.surah}:${u.ayah}:${u.word}, x ${at(r.left)}-${at(r.right)} '
        'y ${at(r.center.dy)}, by ${[for (final s in spans)
          if ((s.from.dy - r.center.dy).abs() < pitch) '${at(s.to.dx)}-${at(s.from.dx)} y ${at(s.from.dy)}'].join(' ')}';
    // Nor may a line cross a letter shown, small ones at its height too.
    if (states[i] == UnitState.shown) {
      for (final o in ink.parts) {
        if (o.unit != i || o.bounds.longestSide < pitch * 0.12) continue;
        for (final s in spans) {
          final y = s.from.dy;
          if ([y - 0.5, y, y + 0.5]
              .expand(o.crossedAt)
              .any(
                (e) => math.min(s.from.dx, e.$2) - math.max(s.to.dx, e.$1) > 0,
              )) {
            faults.add('a line through $where: ${o.bounds}');
          }
        }
      }
    }
    if (states[i] == UnitState.hidden && !under) {
      faults.add('no line for $where');
    } else if (states[i] == UnitState.shown && under) {
      faults.add('a line under $where, which is shown');
    }
  }
  return faults;
}

/// A page judged right, with one real fault at a time put in its pictures:
/// what [judge] says of each.
Map<String, Faults> _planted(
  Ink all,
  Ink lines,
  Ink faint, {
  required Rect? marker,
  required Rect letter,
  required Faults Function(Ink lines, Ink faint) judge,
}) {
  Ink change(Ink p, Rect r, double Function(int all, int now) to) {
    final out = Uint8List.fromList(p.at);
    for (var y = r.top.round(); y < r.bottom; y++) {
      for (var x = r.left.round(); x < r.right; x++) {
        final i = y * p.width + x;
        if (x < p.width && i < out.length) {
          out[i] = to(all.at[i], out[i]).round().clamp(0, 255);
        }
      }
    }
    return Ink(out, p.width);
  }

  double gone(int a, int v) => 0;
  double asText(int a, int v) => a * faintInk;
  return {
    if (marker != null) ...{
      'marker lost, page with lines': judge(change(lines, marker, gone), faint),
      'marker lost, faint page': judge(lines, change(faint, marker, gone)),
      'marker lost, both': judge(
        change(lines, marker, gone),
        change(faint, marker, gone),
      ),
      'marker as faint as the text, faint page': judge(
        lines,
        change(faint, marker, asText),
      ),
      'marker taken for text, both': judge(
        change(lines, marker, gone),
        change(faint, marker, asText),
      ),
      'marker a fifth weaker, faint page': judge(
        lines,
        change(faint, marker, (a, v) => v * 0.8),
      ),
      'marker a fifth weaker, both': judge(
        change(lines, marker, (a, v) => v * 0.8),
        change(faint, marker, (a, v) => v * 0.8),
      ),
    },
    'letter lost, faint page': judge(lines, change(faint, letter, gone)),
    'letter too dark, faint page': judge(
      lines,
      change(faint, letter, (a, v) => a * 0.3),
    ),
    'letter in full, faint page': judge(
      lines,
      change(faint, letter, (a, v) => a * 1.0),
    ),
    'letter left, page with lines': judge(
      change(lines, letter, (a, v) => a * 1.0),
      faint,
    ),
    'letter left, both': judge(
      change(lines, letter, (a, v) => a * 1.0),
      change(faint, letter, (a, v) => a * 1.0),
    ),
  };
}

typedef _Row = ({Rect band, bool text});

double _pitchOf(List<PageRow> bands) =>
    (bands.last.band.top - bands[1].band.top) / (bands.length - 2);

/// The page's lines, and which are text by the verses on them: not by the
/// words' boxes, which the writing lines are made from.
Future<List<_Row>> _rowsOf(
  ProviderContainer c,
  int page,
  HiddenPageData data,
) async {
  // Outlined: the verses' outlines in the artwork itself, whole or cut by
  // the page.
  final pieces = c.read(editionProvider).isSvg
      ? [
          for (final p in (await c.read(
            svgPageGeometryProvider(page).future,
          )).polygons)
            ...outlineRects(p.path),
        ]
      : [
          for (final u in data.units.values)
            for (final piece in u.pieces) ...piece,
        ];
  if (!data.lines.whole) {
    return [
      for (var j = 0; j < data.lines.tops.length; j++)
        (
          band: Rect.fromLTRB(0, data.lines.tops[j], 1, data.lines.bottoms[j]),
          text: pieces.any((r) {
            final middle = (data.lines.tops[j] + data.lines.bottoms[j]) / 2;
            return r.top < middle && r.bottom > middle;
          }),
        ),
    ];
  }
  // An opening page: the lines of the verses' boxes; or, of outlines, the
  // heights their corners are at.
  final edition = c.read(editionProvider);
  final edges = <double>[];
  if (edition.isSvg) {
    final g = await c.read(svgPageGeometryProvider(page).future);
    final ys = [
      for (final p in g.polygons)
        for (final r in outlineRects(p.path)) ...[r.top, r.bottom],
    ]..sort();
    for (final y in ys) {
      if (edges.isEmpty || y - edges.last > 8) edges.add(y);
    }
  } else {
    final lines = <int, Rect>{};
    void add(int line, Rect r) =>
        lines[line] = lines[line]?.expandToInclude(r) ?? r;
    if (edition == MushafEdition.madina1405) {
      final List<GlyphRow> rows = await c
          .read(ayahInfoDatabaseProvider)!
          .page(page);
      for (final r in rows) {
        add(
          r.lineNumber,
          Rect.fromLTRB(
            r.minX.toDouble(),
            r.minY.toDouble(),
            r.maxX.toDouble(),
            r.maxY.toDouble(),
          ),
        );
      }
    } else {
      for (final b
          in await c.read(mushafRepositoryProvider).shamarlyVerseBoxes(page)) {
        add(
          b.line,
          Rect.fromLTRB(
            b.x0.toDouble(),
            b.y0.toDouble(),
            b.x1.toDouble(),
            b.y1.toDouble(),
          ),
        );
      }
    }
    final order = [for (final j in lines.keys.toList()..sort()) lines[j]!];
    edges
      ..add(order.first.top)
      ..addAll([
        for (var i = 1; i < order.length; i++)
          (order[i - 1].center.dy + order[i].center.dy) / 2,
      ])
      ..add(order.last.bottom);
  }
  // An outline has no corner between two rows its verse fills alike.
  final heights = [
    for (var i = 1; i < edges.length; i++) edges[i] - edges[i - 1],
  ]..sort();
  final usual = heights[heights.length ~/ 2];
  return [
    for (var i = 1; i < edges.length; i++)
      if (((edges[i] - edges[i - 1]) / usual).round() case final n)
        for (var k = 0; k < n; k++)
          (
            band: Rect.fromLTRB(
              0,
              edges[i - 1] + (edges[i] - edges[i - 1]) * k / n,
              1,
              edges[i - 1] + (edges[i] - edges[i - 1]) * (k + 1) / n,
            ),
            text: true,
          ),
  ];
}

/// How many pieces of ink stay on each line that is no text (and, on an
/// opening page, above the text): a surah's header, or a basmala, which has
/// the same number on all pages.
List<Object> _keptPieces(HiddenPageData data) {
  final n = <int, int>{};
  for (final p in debugLastInk!.parts) {
    if (p.unit != InkPart.fixed || p.bounds.right < -20) continue;
    if (data.markers.any((m) => m.contains(p.bounds.center))) continue;
    final j = data.lines.whole ? -1 : data.lines.lineOf(p.bounds.center.dy);
    n[j] = (n[j] ?? 0) + 1;
  }
  return [
    for (final j in n.keys.toList()..sort()) [j, n[j]!],
  ];
}

/// The edition's own artwork of [page], by Flutter, not by the print code:
/// [box] of it, black on white, [w] by [h].
/// The boxes of the red signs (hizb, sajda) on a Shamarly page, by their
/// colour: the text is black and the surah frames are violet.
Future<List<Rect>> _redSigns(WidgetRef ref, int page) async {
  final image = (await loadShamarlyPage(ref, page)).image;
  final px = (await image.toByteData())!;
  // By small tiles: the sliver of a frame round a page is not all in it.
  final out = <int, Rect>{};
  for (var i = 0; i < px.lengthInBytes; i += 4) {
    final r = px.getUint8(i);
    if (px.getUint8(i + 3) < 60 ||
        r - px.getUint8(i + 1) < 60 ||
        r - px.getUint8(i + 2) < 60) {
      continue;
    }
    final x = i ~/ 4 % image.width, y = i ~/ 4 ~/ image.width;
    final box = Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1);
    out.update(
      y ~/ 8 * image.width + x ~/ 8,
      (r) => r.expandToInclude(box),
      ifAbsent: () => box,
    );
  }
  image.dispose();
  return [for (final r in out.values) r.inflate(1)];
}

Future<Ink> _artwork(
  WidgetRef ref,
  MushafEdition edition,
  int page,
  Rect box,
  int w,
  int h,
) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..drawColor(const Color(0xFFFFFFFF), BlendMode.src)
    ..scale(w / box.width, h / box.height)
    ..translate(-box.left, -box.top);
  if (edition.isSvg) {
    final svg = await ref.read(pageStoreProvider).svg(page);
    final view = svgViewBox(svg);
    final info = await compiledSvgPicture(svg, name: 'artwork $page');
    canvas
      ..saveLayer(
        null,
        Paint()
          ..colorFilter = const ColorFilter.mode(
            Color(0xFF000000),
            BlendMode.srcIn,
          ),
      )
      ..translate(view.left, view.top)
      ..drawPicture(info.picture)
      ..restore();
  } else {
    final data = await (edition == MushafEdition.shamarly
        ? loadShamarlyPage(ref, page)
        : loadOldPage(ref, page));
    canvas.drawImage(
      data.image,
      Offset.zero,
      // The Shamarly cover is shown as it is, its paper too.
      data.pieces.isEmpty || data.alphaInk
          ? Paint()
          : (Paint()
              ..colorFilter = inkFilter(
                const Color(0xFF000000),
                alphaInk: false,
              )),
    );
  }
  final picture = recorder.endRecording();
  final image = await picture.toImage(w, h);
  final px = (await image.toByteData())!;
  image.dispose();
  picture.dispose();
  final out = Uint8List(w * h);
  for (var i = 0; i < out.length; i++) {
    out[i] =
        255 -
        (299 * px.getUint8(i * 4) +
                587 * px.getUint8(i * 4 + 1) +
                114 * px.getUint8(i * 4 + 2)) ~/
            1000;
  }
  return Ink(out, w);
}

void _savePgm(File file, Ink ink) => file.writeAsBytesSync([
  ...ascii.encode('P5\n${ink.width} ${ink.height}\n255\n'),
  for (final v in ink.at) (255 - v).clamp(0, 255),
]);
