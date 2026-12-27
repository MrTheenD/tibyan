import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/features/mushaf/data/ink_cue.dart';
import 'package:tibyan/features/mushaf/data/ink_cues.dart';
import 'package:tibyan/features/mushaf/data/page_ink.dart';
import 'package:tibyan/features/mushaf/data/page_pack.dart';

import '../testing/hidden_pages.dart';

/// The word each piece of ink of an edition goes with, as the app works it
/// out in the end, held to the owners looked at and approved: whatever
/// becomes of the word boxes, no mark may change its word. Needs the pack;
/// skipped without one.
///
///   HIDE_PACKS=root flutter test test/tools/ink_owners_test.dart
///
/// The approved owners are kept as a sum a page in
/// test/testing/ink_owners, a file an edition.
///
///   HIDE_AUDIT=edition    the edition (madina1441 when not given)
///   HIDE_PACK=folder      its pack, when not the one of that name in root
///   HIDE_PAGES=1-100      these pages only
///   INK_OWNERS=file       writes the owners in full as well, a line for each
///                         piece: page, piece (its place among the page's
///                         outlines), surah:ayah:word (`fixed` a header's or
///                         a frame's, `marker` a verse's end), and its box in
///                         the artwork's units
///   INK_CUES=file         writes what the cue of each verse's first word can
///                         show, a line a page, for tools/build_ink_cues.py
///   INK_FREEZE=1          approves the owners as they are now
void main() {
  final env = Platform.environment;
  final root = env['HIDE_PACKS'];
  final name = env['HIDE_AUDIT'] ?? 'madina1441';
  final sums = File('test/testing/ink_owners/$name.txt');
  testWidgets(
    'every mark of $name keeps its word',
    (tester) async {
      final edition = editionNamed(name);
      final freeze = env['INK_FREEZE'] == '1';
      final kept = <int, String>{
        if (sums.existsSync())
          for (final l in sums.readAsLinesSync())
            if (l.split(' ') case [final p, final sum]) int.parse(p): sum,
      };
      final pages = HiddenPages.open(
        packRootOf(
          Directory(
            env['HIDE_PACK'] ?? '$root/packs/${PagePackSpec.of(edition).id}',
          ),
          edition,
        ),
      );
      final c = await pages.container(tester, edition);
      final range =
          env['HIDE_PAGES']?.split('-').map(int.parse).toList() ??
          [1, kept.isEmpty ? 604 : kept.keys.last];
      final wrong = <int>[], unused = <int>[], stale = <int>[];
      for (var page = range.first; page <= range.last; page++) {
        final data = (await tester.runAsync(() => hiddenPageData(c, page)))!;
        if (data.verses.isEmpty) continue;
        debugLastInk = null;
        await shootHidden(
          tester,
          c,
          page,
          HideMode.memorize,
          data,
          size: const Size(206, 430),
        );
        final ink = debugLastInk!, text = StringBuffer();
        if (!ink.fixed) unused.add(page);
        for (final (i, p) in ink.parts.indexed) {
          final b = p.bounds;
          final owner = switch (p.unit) {
            InkPart.fixed => 'fixed',
            InkPart.marker => 'marker',
            final u =>
              '${ink.units[u].surah}:${ink.units[u].ayah}:${ink.units[u].word}',
          };
          text.writeln(
            '$page $i $owner ${[b.left, b.top, b.right, b.bottom].map((x) => x.toStringAsFixed(2)).join(' ')}',
          );
        }
        final sum = '${sha256.convert(utf8.encode('$text'))}'.substring(0, 16);
        if (env['INK_OWNERS'] case final f?) {
          File(f).writeAsStringSync('$text', mode: FileMode.append);
        }
        final owners = ownersMark([
          for (final p in ink.parts)
            if (p.unit != InkPart.marker) p.unit,
        ]);
        // The cues found for other owners are not in use.
        final cues = inkCues['$name/$page'];
        if (cues != null && !cues.startsWith('$owners ')) stale.add(page);
        if (env['INK_CUES'] case final f?) {
          double r(double v) => (v * 100).round() / 100;
          final words = <String, Object>{};
          for (final MapEntry(key: u, value: cue) in ink.cues.entries) {
            final own = [
              for (final (i, p) in ink.parts.indexed)
                if (p.unit == u &&
                    p.bounds.longestSide >= 0.2 &&
                    !data.lines.isOverline(p.bounds))
                  i,
            ];
            final holes = holesOf(own, ink.parts, data.lines);
            own.removeWhere(holes.containsKey);
            words['$u'] = {
              'verse': [ink.units[u].surah, ink.units[u].ayah],
              'cue': [
                ink.parts.indexOf(cue.letter.first),
                for (final m in cue.marks) ink.parts.indexOf(m.first),
              ],
              'letters': [
                ...letterPieces([
                  for (final i in own) (i, ink.parts[i]),
                ], data.lines),
              ],
              'pieces': [
                for (final i in own)
                  {
                    'i': i,
                    'star': isStar(ink.parts[i], data.lines.height / 4),
                    'box': [
                      for (final v in [
                        ink.parts[i].bounds.left,
                        ink.parts[i].bounds.top,
                        ink.parts[i].bounds.right,
                        ink.parts[i].bounds.bottom,
                      ])
                        r(v),
                    ],
                    'points': [
                      for (final q in edgePoints(ink.parts[i])) ...[
                        r(q.dx),
                        r(q.dy),
                      ],
                    ],
                  },
              ],
            };
          }
          final line = {
            'page': page,
            'owners': owners,
            'height': data.lines.height,
            'words': words,
          };
          File(
            f,
          ).writeAsStringSync('${jsonEncode(line)}\n', mode: FileMode.append);
        }
        if (freeze) {
          kept[page] = sum;
        } else if (kept[page] != sum) {
          wrong.add(page);
        }
      }
      await tester.runAsync(pages.close);
      if (freeze) {
        sums.parent.createSync(recursive: true);
        sums.writeAsStringSync(
          [for (final p in kept.keys.toList()..sort()) '$p ${kept[p]}\n']
              .join(),
        );
      }
      expect(
        unused,
        isEmpty,
        reason: 'pages whose fixes are for other shares, and left out',
      );
      expect(wrong, isEmpty, reason: 'pages with a mark of another word');
      if (env['INK_CUES'] == null) {
        expect(stale, isEmpty, reason: 'run tools/build_ink_cues.py again');
      }
    },
    skip: root == null,
    timeout: const Timeout(Duration(hours: 2)),
  );
}
