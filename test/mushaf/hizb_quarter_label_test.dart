import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/core/settings/app_settings.dart';
import 'package:tibyan/core/theme/app_theme.dart';
import 'package:tibyan/core/theme/theme_registry.dart';
import 'package:tibyan/core/theme/theme_tokens.dart';
import 'package:tibyan/features/mushaf/mushaf_providers.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/art_frame.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/illuminated_frame.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/theme_art.dart';
import 'package:tibyan/l10n/app_localizations.dart';

import '../tasmee/tasmee_test_env.dart';

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));
  final digits = NumberFormatter(const Locale('ar'));

  // A page takes the last quarter that starts on it and keeps it until the
  // page where the next one starts.
  const madina = {
    11: 'الحزب ٢',
    13: 'الحزب ٢',
    14: '١/٤ الحزب ٢',
    16: '١/٤ الحزب ٢',
    17: '١/٢ الحزب ٢',
    18: '١/٢ الحزب ٢',
    19: '٣/٤ الحزب ٢',
    20: '٣/٤ الحزب ٢',
    21: '٣/٤ الحزب ٢',
    22: 'الحزب ٣',
  };
  const shamarly = {
    15: '١/٤ الحزب ٢',
    16: '١/٢ الحزب ٢',
    18: '٣/٤ الحزب ٢',
    19: '٣/٤ الحزب ٢',
    20: 'الحزب ٣',
  };
  for (final (edition, pages) in [
    (MushafEdition.madina1441, madina),
    (MushafEdition.madina1405, madina),
    (MushafEdition.shamarly, shamarly),
  ]) {
    testWidgets('the hizb quarter of each page, ${edition.name}', (
      tester,
    ) async {
      final data = TasmeeTestData.open(pages: const []);
      addTearDown(data.close);
      final c = await tasmeeContainer(
        tester,
        data,
        overrides: [editionProvider.overrideWithValue(edition)],
      );
      await tester.runAsync(() async {
        for (final MapEntry(key: page, value: label) in pages.entries) {
          final sub = c.listen(frameInfoProvider(page), (_, _) {});
          final info = (await c.read(frameInfoProvider(page).future))!;
          sub.close();
          expect(
            hizbShort(ar, digits, info.hizb!, info.quarter),
            label,
            reason: 'page $page',
          );
          // Hizb 3 opens juz 2: the two never disagree.
          expect(info.juz, (info.hizb! + 1) ~/ 2, reason: 'page $page');
        }
      });
    });
  }

  testWidgets('fits every top box, on a small phone with large text', (
    tester,
  ) async {
    final registry = (await tester.runAsync(
      () => ThemeRegistry.load(rootBundle),
    ))!;
    await tester.runAsync(() async {
      final manifest =
          jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
      for (final f in manifest.cast<Map<String, dynamic>>()) {
        final loader = FontLoader(f['family'] as String);
        for (final a in (f['fonts'] as List).cast<Map<String, dynamic>>()) {
          loader.addFont(rootBundle.load(Uri.decodeFull(a['asset'] as String)));
        }
        await loader.load();
      }
    });
    const info = FrameInfo(
      page: 587,
      juz: 30,
      hizb: 59,
      quarter: 236,
      surahName: 'المطففين',
    );
    final seljuk = registry.byId('seljuk');
    final art = (await tester.runAsync(
      () => loadThemeArt(seljuk.art!, ThemeModeId.light),
    ))!;
    for (final (width, scale) in [(320.0, 1.6), (393.0, 1.0)]) {
      for (final locale in const [Locale('ar'), Locale('en')]) {
        await tester.binding.setSurfaceSize(Size(width, 1080));
        final key = GlobalKey();
        Widget box(Widget child) => SizedBox(height: 350, child: child);
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: buildTheme(
                style: seljuk,
                mode: ThemeModeId.light,
                uiFont: UiFont.changa,
              ),
              home: MediaQuery(
                data: MediaQueryData(
                  size: Size(width, 1080),
                  textScaler: TextScaler.linear(scale),
                ),
                child: RepaintBoundary(
                  key: key,
                  child: Material(
                    child: Column(
                      children: [
                        box(const PlainFrame(info: info, child: SizedBox())),
                        box(
                          const IlluminatedFrame(info: info, child: SizedBox()),
                        ),
                        box(
                          ArtPageFrame(
                            art: art,
                            info: info,
                            child: const SizedBox(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull, reason: '$width $locale');
        final label = locale.languageCode == 'ar'
            ? '٣/٤ الحزب ٥٩'
            : '¾ Hizb 59';
        expect(find.text(label), findsNWidgets(3));
        // `HIZB_SHOTS=<dir>` keeps the pictures, to look at.
        if (Platform.environment['HIZB_SHOTS'] case final dir?) {
          final b =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          await tester.runAsync(() async {
            final image = await b.toImage(pixelRatio: 2);
            final png = await image.toByteData(format: ui.ImageByteFormat.png);
            File('$dir/hizb-${width.toInt()}-${locale.languageCode}.png')
                .writeAsBytesSync(png!.buffer.asUint8List());
          });
        }
      }
    }
    await tester.binding.setSurfaceSize(null);
  });
}
