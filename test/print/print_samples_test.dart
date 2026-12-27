import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/core/settings/app_settings.dart';
import 'package:tibyan/core/settings/settings_controller.dart';
import 'package:tibyan/features/print/print_job.dart';
import 'package:tibyan/features/print/print_page.dart';
import 'package:tibyan/l10n/app_localizations.dart';

import '../testing/hidden_pages.dart';

/// Writes sample PDFs of every edition, to be looked at:
///   PRINT_PACKS=(root with packs) PRINT_OUT=(folder) \
///   flutter test test/print/print_samples_test.dart
/// PRINT_JOBS, optional, is a list of edition:pages:content:paper:frame
/// joined by spaces, pages joined by commas.
void main() {
  final packs = Platform.environment['PRINT_PACKS'];
  final out = Platform.environment['PRINT_OUT'];
  final jobs = (Platform.environment['PRINT_JOBS'] ?? '').split(' ');

  for (final job in packs == null || out == null ? const <String>[] : jobs) {
    testWidgets(job, timeout: const Timeout(Duration(minutes: 5)), (
      tester,
    ) async {
      final [edition, pages, content, paper, frame, ...rest] = job.split(':');
      final hidden = HiddenPages.open(Directory(packs!));
      addTearDown(() => tester.runAsync(hidden.close));
      final container = await hidden.container(
        tester,
        MushafEdition.values.byName(edition),
      );
      await tester.runAsync(
        () =>
            (FontLoader('UthmanTahaNaskh')..addFont(
                  rootBundle.load('assets/fonts/kfgqpc/UthmanTN_v2-0.ttf'),
                ))
                .load(),
      );
      late WidgetRef ref;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: Consumer(
            builder: (_, r, _) {
              ref = r;
              return const SizedBox();
            },
          ),
        ),
      );
      final file = File('$out/${job.replaceAll(RegExp('[:,]'), '_')}.pdf');
      final watch = Stopwatch()..start();
      await tester.runAsync(
        () => makePrintFile(
          ref,
          file,
          pages: [
            for (final p in pages.split(','))
              if (p.split('-') case [final a, final b])
                for (var i = int.parse(a); i <= int.parse(b); i++) i
              else
                int.parse(p),
          ],
          options: PrintOptions(
            content: PrintContent.values.byName(content),
            paper: PrintPaper.values.byName(paper),
            frame: frame.startsWith('theme')
                ? PrintFrame.theme
                : PrintFrame.values.byName(frame),
            blackWhite: rest.contains('bw'),
          ),
          style: container
              .read(themeRegistryProvider)
              .byId(frame.split('-').last),
          l: lookupAppLocalizations(const Locale('ar')),
        ),
      );
      // ignore: avoid_print
      print(
        '$job: ${watch.elapsedMilliseconds} ms, ${file.lengthSync() ~/ 1024} KB',
      );
    });
  }
  test('samples are made only when asked for', () {
    expect(packs == null || out != null, isTrue);
  });
}
