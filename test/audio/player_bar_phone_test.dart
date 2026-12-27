import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tibyan/core/db/content_database.dart';
import 'package:tibyan/core/settings/app_settings.dart';
import 'package:tibyan/core/settings/settings_controller.dart';
import 'package:tibyan/core/theme/app_theme.dart';
import 'package:tibyan/core/theme/theme_registry.dart';
import 'package:tibyan/core/theme/theme_tokens.dart';
import 'package:tibyan/features/audio/cumulative.dart';
import 'package:tibyan/features/audio/player_bar.dart';
import 'package:tibyan/features/audio/recitation.dart';
import 'package:tibyan/features/mushaf/data/mushaf_repository.dart';
import 'package:tibyan/features/mushaf/mushaf_providers.dart';
import 'package:tibyan/l10n/app_localizations.dart';

class _At extends RecitationController {
  _At(this.at);
  final RecitationState at;
  @override
  RecitationState build() => at;
}

/// The player bar on a phone: the surah and verse, and the step and count
/// of a cumulative repeat, are read whole beside every control. Measured
/// with the app's own fonts.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ContentDatabase content;
  late ThemeRegistry registry;
  setUpAll(() async {
    content = ContentDatabase(
      NativeDatabase(
        File('assets/db/content.db'),
        setup: (raw) => raw.execute('PRAGMA query_only = ON'),
      ),
    );
    registry = await ThemeRegistry.load(rootBundle);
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
  tearDownAll(() => content.close());

  Future<void> pump(
    WidgetTester tester,
    RecitationState state, {
    required double width,
    String lang = 'ar',
    double scale = 1,
    UiFont font = UiFont.changa,
  }) async {
    tester.view
      ..physicalSize = Size(width, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final sp = await SharedPreferences.getInstance();
    final c = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sp),
        themeRegistryProvider.overrideWithValue(registry),
        installedEditionsProvider.overrideWithValue(const {
          MushafEdition.madina1441,
        }),
        mushafRepositoryProvider.overrideWithValue(MushafRepository(content)),
        recitationProvider.overrideWith(() => _At(state)),
      ],
    );
    addTearDown(c.dispose);
    await tester.runAsync(() async {
      await c.read(surahsProvider.future);
      await c.read(playingReciterProvider.future);
    });
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          key: UniqueKey(),
          locale: Locale(lang),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildTheme(
            style: registry.byId(registry.defaultStyleId),
            mode: ThemeModeId.light,
            uiFont: font,
          ),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          // As the mushaf places it.
          home: const Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(padding: EdgeInsets.all(12), child: PlayerBar()),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
  }

  List<RenderParagraph> lines(WidgetTester tester) => [
    for (final e
        in find
            .descendant(
              of: find.byType(PlayerBar),
              matching: find.byType(RichText),
            )
            .evaluate())
      // Not the icons, which are drawn with a font of their own, nor the
      // photo's initials.
      if (e.findAncestorWidgetOfExactType<Icon>() == null &&
          e.findAncestorWidgetOfExactType<InkWell>() != null &&
          (e.renderObject! as RenderParagraph).maxLines == 1)
        e.renderObject! as RenderParagraph,
  ];

  /// Step [step] of [steps], its count [pass] done.
  CumulativeRepeat at(int surah, int step, int steps, int pass) {
    var c = CumulativeRepeat([
      for (var a = 1; a <= (steps + 1) ~/ 2; a++) (surah: surah, ayah: a),
    ]);
    while (c.step < step || c.pass < pass) {
      c = c.next(verseRepeat: 10, repeat: 10);
    }
    return c;
  }

  RecitationState cumulative(int surah, int step, int steps, int pass) {
    final c = at(surah, step, steps, pass);
    return RecitationState(
      active: true,
      playing: true,
      timed: true,
      surah: surah,
      ayah: c.to,
      rangeFrom: c.from,
      rangeTo: c.to,
      verseRepeat: 10,
      repeat: 10,
      cumulative: c,
    );
  }

  for (final (lang, step) in [('ar', 'الخطوة'), ('en', 'Step')]) {
    for (final scale in [1.0, 1.15, 1.3]) {
      for (final width in [360.0, 393.0, 430.0]) {
        testWidgets('$lang, $width wide, text x$scale: nothing is cut', (
          tester,
        ) async {
          for (final font in UiFont.values) {
            // Two- and three-digit steps, and long surah names.
            for (final (surah, n, of) in [
              (2, 3, 9),
              (3, 25, 99),
              (2, 123, 245),
              (26, 399, 399),
              (23, 235, 235),
              (60, 25, 25),
              (63, 21, 21),
            ]) {
              await pump(
                tester,
                cumulative(surah, n, of, 9),
                width: width,
                lang: lang,
                scale: scale,
                font: font,
              );
              final texts = lines(tester);
              expect(texts, hasLength(2));
              expect(texts.last.text.toPlainText(), contains(step));
              for (final t in texts) {
                expect(
                  t.didExceedMaxLines,
                  isFalse,
                  reason: '$font $surah $n/$of: ${t.text.toPlainText()}',
                );
              }
              final bar = tester.getSize(find.byType(PlayerBar));
              final context = tester.element(find.byType(PlayerBar));
              expect(
                PlayerBar.roomFor(context, bar.width),
                greaterThanOrEqualTo(bar.height + 10),
                reason: 'the page keeps clear of the bar',
              );
            }
          }
        });
      }
    }
  }

  testWidgets('a screen reader hears the full sentence, and the full targets '
      'are kept', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, cumulative(2, 25, 99, 2), width: 360);
    expect(
      find.bySemanticsLabel('تراكمي ٢٥ من ٩٩، التكرار ٣/١٠'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('سورة البقرة | ١٣'), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('a wide window shows the full sentence', (tester) async {
    await pump(tester, cumulative(2, 25, 99, 2), width: 900);
    final texts = lines(tester);
    expect(texts.last.text.toPlainText(), startsWith('تراكمي ٢٥ من ٩٩'));
    expect(texts.first.text.toPlainText(), 'سورة البقرة | ١٣');
    expect(texts.any((t) => t.didExceedMaxLines), isFalse);
  });

  testWidgets('listening as usual on a phone: the surah and the verse whole', (
    tester,
  ) async {
    for (final lang in ['ar', 'en']) {
      for (final surah in [2, 26, 60, 63]) {
        await pump(
          tester,
          RecitationState(
            active: true,
            playing: true,
            timed: true,
            surah: surah,
            ayah: 11,
          ),
          width: 360,
          lang: lang,
        );
        expect(lines(tester).first.didExceedMaxLines, isFalse);
      }
    }
  });

  testWidgets('no overflow on a small phone at 200% text', (tester) async {
    await pump(tester, cumulative(2, 123, 245, 9), width: 320, scale: 2);
    expect(find.byIcon(Icons.close), findsOneWidget);
  });
}
