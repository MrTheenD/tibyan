import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/core/settings/app_settings.dart';
import 'package:tibyan/core/settings/settings_controller.dart';
import 'package:tibyan/features/mushaf/data/riwaya_quarters.dart';
import 'package:tibyan/features/mushaf/mushaf_providers.dart';
import 'package:tibyan/features/print/pdf_file.dart';
import 'package:tibyan/features/print/print_job.dart';
import 'package:tibyan/features/print/print_page.dart';
import 'package:tibyan/features/print/print_scope.dart';
import 'package:tibyan/l10n/app_localizations.dart';

import '../testing/hidden_pages.dart';
import '../testing/pdf_reader.dart';

/// Not a test of the suite: every surah, juz, hizb and quarter of an edition
/// as the print screen makes its file, with the drawing of each page marked
/// with the page's number; the file is read back, and its pages must be, in
/// order and once each, those the edition itself has verses of it on.
///
///   PRINT_SCOPES="warsh qalun" HIDE_PACKS=folder (or, of one, HIDE_PACK) \
///     flutter test test/tools/print_scopes_audit_test.dart
///
/// The verses of each page are the ones the reader shows on it; the juz and
/// the quarters are a riwaya's own (the marks printed in its margins), and the verses' own rows of the text for Hafs.
void main() {
  final env = Platform.environment;
  for (final name in (env['PRINT_SCOPES'] ?? '').split(' ')) {
    if (name.isEmpty) continue;
    testWidgets(
      'scopes of $name',
      timeout: const Timeout(Duration(minutes: 20)),
      (tester) async {
        final edition = MushafEdition.values.byName(name);
        final root = packsFrom(env, edition);
        final hidden = HiddenPages.open(root);
        final c = await hidden.container(tester, edition);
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
        final faults = <String>[];
        final counts = <String, int>{};
        await tester.runAsync(() async {
          // -- what each scope must be, without the print code ------------
          final on = <VerseKeyOf, Set<int>>{};
          for (var page = 1; page <= edition.pageCount; page++) {
            for (final v in await c.read(pageVersesProvider(page).future)) {
              (on[(v.surah, v.ayah)] ??= {}).add(page);
            }
          }
          final order = on.keys.toList()
            ..sort((a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : a.$2 - b.$2);
          final juzOf = <VerseKeyOf, int>{}, quarterOf = <VerseKeyOf, int>{};
          if (edition.isRiwaya) {
            final pack = c.read(pageInstallerProvider).dir;
            final raw = jsonDecode(
              utf8.decode(
                (await Process.run('xz', [
                      '-dc',
                      '${pack.path}/riwaya.json.xz',
                    ], stdoutEncoding: null)).stdout
                    as List<int>,
              ),
            ) as Map<String, dynamic>;
            final starts =
                (riwayaQuarterStarts(raw['id'] as String) ??
                        [
                          for (final pair
                              in raw['quarters'] as List? ?? const [])
                            ((pair as List)[0] as int, pair[1] as int),
                        ])
                    .toSet();
            if (starts.length != 240) faults.add('${starts.length} quarters');
            var q = 0;
            for (final v in order) {
              if (starts.contains(v)) q++;
              quarterOf[v] = q;
              juzOf[v] = (q - 1) ~/ 8 + 1;
            }
            final verses = (raw['verses'] as List).length;
            if (verses != order.length) {
              faults.add('$verses verses in the file');
            }
          } else {
            final repo = c.read(mushafRepositoryProvider);
            for (var s = 1; s <= 114; s++) {
              for (final a in await repo.ayahsOfSurah(s)) {
                juzOf[(s, a.number)] = a.juz;
                quarterOf[(s, a.number)] = a.hizbQuarter;
              }
            }
          }
          if (juzOf.length != order.length) {
            faults.add('${juzOf.length} verses, ${order.length} on pages');
          }
          final want = <PrintScope, Set<int>>{};
          for (final v in order) {
            final q = quarterOf[v]!;
            for (final (kind, n) in [
              (PrintScopeKind.surah, v.$1),
              (PrintScopeKind.juz, juzOf[v]!),
              (PrintScopeKind.hizb, (q - 1) ~/ 4 + 1),
              (PrintScopeKind.quarter, q),
            ]) {
              (want[PrintScope(kind, n)] ??= {}).addAll(on[v]!);
            }
          }
          for (final (kind, n) in [
            (PrintScopeKind.surah, 114),
            (PrintScopeKind.juz, 30),
            (PrintScopeKind.hizb, 60),
            (PrintScopeKind.quarter, 240),
          ]) {
            final has = want.keys.where((s) => s.kind == kind).length;
            if (has != n) faults.add('$has of ${kind.name}, not $n');
          }

          // -- what the print screen makes of it ---------------------------
          final all = await c.read(mushafDivisionsProvider.future);
          final style = c.read(themeRegistryProvider).styles.first;
          final l = lookupAppLocalizations(const Locale('ar'));
          final dir = Directory.systemTemp.createTempSync('print_scopes');
          final file = File('${dir.path}/scope.pdf');
          PageArt mark(String what) => PageArt(
            const Rect.fromLTRB(0, 0, 345, 550),
            deflate(ascii.encode('% $what\n')),
          );
          var done = 0;
          for (final MapEntry(key: scope, value: pages) in want.entries) {
            counts[scope.kind.name] = (counts[scope.kind.name] ?? 0) + 1;
            final expected = pages.toList()..sort();
            final say = '${scope.kind.name} ${scope.number}';
            // In turn: as it is, with lines and the original, two to a sheet.
            final way = done++ % 3;
            await makePrintFile(
              ref,
              file,
              pages: all.pagesOf(scope),
              options: PrintOptions(
                content: way == 0 ? PrintContent.asIs : PrintContent.lines,
                paper: way == 2 ? PrintPaper.a4Two : PrintPaper.a4,
              ),
              style: style,
              l: l,
              make: (page) async => (
                original: mark('$page as it is'),
                hidden: way == 0 ? null : mark('$page lines'),
              ),
            );
            final sheets = readPdf(file);
            final got = [
              for (final s in sheets)
                for (final n in ['P0', 'P1'])
                  if (s.drawings[n] case final d?)
                    d.replaceAll(RegExp('[%\n]'), '').trim(),
            ];
            final must = [
              for (final p in expected) ...[
                if (way != 0) '$p lines',
                '$p as it is',
              ],
            ];
            if (got.join('|') != must.join('|')) {
              faults.add('$say: has $got, not $must');
            }
            for (final s in sheets) {
              double x(String n) => double.parse(
                RegExp(
                  r'0 0 -[\d.]+ ([\d.]+) [\d.]+ cm /'
                  '$n',
                ).firstMatch(s.content)![1]!,
              );
              if (s.drawings.length > 1 && x('P0') <= x('P1')) {
                faults.add('$say: the first page is not on the right');
              }
            }
          }
          dir.deleteSync(recursive: true);

          // -- the numbers a page is named by, as its frame names it --------
          for (var page = 1; page <= edition.pageCount; page++) {
            final info = await c.read(frameInfoProvider(page).future);
            if (info == null) continue;
            final surahs = await c.read(surahsProvider.future);
            final surah = all.numberOn(PrintScopeKind.surah, page);
            final named = (
              info.juz,
              info.hizb ?? all.numberOn(PrintScopeKind.hizb, page),
              info.surahName,
            );
            final ours = (
              all.numberOn(PrintScopeKind.juz, page),
              all.numberOn(PrintScopeKind.hizb, page),
              surahs[surah - 1].nameAr,
            );
            if (named != ours) faults.add('page $page: $named, print $ours');
          }
        });
        // ignore: avoid_print
        print('SCOPES $name: $counts, ${faults.length} faults');
        for (final f in faults.take(20)) {
          // ignore: avoid_print
          print('  $f');
        }
        await tester.runAsync(hidden.close);
        expect(faults, isEmpty);
      },
    );
  }
  test('run only when asked for', () {});
}

typedef VerseKeyOf = (int, int);
