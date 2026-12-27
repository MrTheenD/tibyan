import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/illuminated_frame.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/reading_bar.dart';

import '../tasmee/tasmee_test_env.dart';

/// The strip under the page: the quarter's name, the tools and the next
/// page's first word never lie on each other, whatever their length.
void main() {
  late TasmeeTestData data;
  setUpAll(() async {
    data = TasmeeTestData.open(pages: const []);
    // The strip's own fonts, for the real widths.
    for (final (family, file) in const [
      ('UthmanicHafs', 'uthmanic_hafs_v20.ttf'),
      ('UthmanTahaNaskh', 'UthmanTN_v2-0.ttf'),
    ]) {
      await (FontLoader(
        family,
      )..addFont(rootBundle.load('assets/fonts/kfgqpc/$file'))).load();
    }
  });
  tearDownAll(() => data.close());

  const tools = ValueKey('tools');

  for (final lang in ['ar', 'en']) {
    for (final width in [320.0, 360.0, 393.0, 430.0, 820.0]) {
      testWidgets('$lang, $width wide', (tester) async {
        final c = await tasmeeContainer(tester, data);
        await tester.binding.setSurfaceSize(Size(width, 200));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        for (final scale in [1.0, 1.3, 2.0]) {
          // Hizb 2, 36 and 60, the last quarters: the longest names.
          for (final quarter in [8, 143, 240]) {
            for (final word in [null, 'فَسَيَكْفِيكَهُمُ']) {
              for (final count in [4, 5]) {
                await tester.pumpWidget(
                  tasmeeApp(
                    c,
                    lang: lang,
                    theme: tasmeeTheme(c),
                    MediaQuery(
                      data: MediaQueryData(
                        size: Size(width, 200),
                        textScaler: TextScaler.linear(scale),
                      ),
                      child: Directionality(
                        textDirection: TextDirection.rtl,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: ReadingBar(
                              page: 13,
                              quarter: quarter,
                              catchword: word,
                              tools: Row(
                                key: tools,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  for (var i = 0; i < count; i++)
                                    const SizedBox(width: 50, height: 48),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
                final why = '$lang $width x$scale $quarter $word $count';
                expect(tester.takeException(), isNull, reason: why);
                final name = tester.getRect(find.byType(QuarterLabel));
                final bar = tester.getRect(find.byKey(tools));
                expect(name.overlaps(bar), isFalse, reason: why);
                expect(name.left, greaterThanOrEqualTo(bar.right), reason: why);
                // Still large enough to read.
                expect(name.height, greaterThan(9), reason: why);
                if (word != null) {
                  final next = tester.getRect(find.text(word));
                  expect(next.right, lessThanOrEqualTo(bar.left), reason: why);
                }
                expect(
                  tester.getRect(find.byType(ReadingBar)).height,
                  ReadingBar.height,
                );
              }
            }
          }
        }
      });
    }
  }
}
