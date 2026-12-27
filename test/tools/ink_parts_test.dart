import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/features/mushaf/data/page_ink.dart';

import '../testing/hidden_pages.dart';

/// Not a test of the suite: tools/build_ink_fixes.py runs it to read, for
/// each page of an edition, the words and which of them the app gives each
/// piece of ink to.
///
///   INK_PARTS=file        written, a page a line
///   HIDE_AUDIT, HIDE_PACK, HIDE_PAGES: as hidden_words_audit_test.dart
void main() {
  final env = Platform.environment;
  final out = env['INK_PARTS'];
  testWidgets(
    'ink parts',
    (tester) async {
      final edition = editionNamed(env['HIDE_AUDIT']!);
      final pages = HiddenPages.open(
        packRootOf(Directory(env['HIDE_PACK']!), edition),
      );
      final c = await pages.container(tester, edition);
      for (final page in [
        for (final r in env['HIDE_PAGES']!.split(','))
          for (
            var p = int.parse(r.split('-').first);
            p <= int.parse(r.split('-').last);
            p++
          )
            p,
      ]) {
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
        final ink = debugLastInk!;
        File(out!).writeAsStringSync(
          '${jsonEncode({
            'p': page,
            'units': [
              for (final u in ink.units) [
                  u.surah, u.ayah, u.word, //
                  for (final r in u.rects) ...[r.left, r.top, r.right, r.bottom],
                ],
            ],
            'tops': data.lines.tops,
            'bottoms': data.lines.bottoms,
            'whole': data.lines.whole,
            'owners': [for (final p in ink.parts) p.unit],
            // An image's: row, first column, column after the last.
            'runs': [
              for (final p in ink.parts)
                if (p.runs case final r?) [
                    for (var i = 0; i < r.length; i += 4) ...[r[i + 1].round(), r[i].round(), r[i + 2].round()],
                  ],
            ],
          })}\n',
          mode: FileMode.append,
        );
      }
      await tester.runAsync(pages.close);
    },
    skip: out == null,
    timeout: const Timeout(Duration(hours: 2)),
  );
}
