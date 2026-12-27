import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tibyan/app.dart';
import 'package:tibyan/core/db/ayahinfo_database.dart';
import 'package:tibyan/core/db/content_database.dart';
import 'package:tibyan/core/db/user_database.dart';
import 'package:tibyan/core/flags/feature_flags.dart';
import 'package:tibyan/core/router/app_router.dart';
import 'package:tibyan/core/settings/app_settings.dart';
import 'package:tibyan/core/settings/settings_controller.dart';
import 'package:tibyan/core/theme/theme_registry.dart';
import 'package:tibyan/features/home/whats_new.dart';
import 'package:tibyan/features/mushaf/data/page_pack.dart';
import 'package:tibyan/features/mushaf/data/riwaya_data.dart';
import 'package:tibyan/features/mushaf/mushaf_providers.dart';
import 'package:tibyan/features/mushaf/presentation/navigation.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/image_page.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/mushaf_page.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/page_interaction.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/verse_services.dart';
import 'package:tibyan/features/word_study/data/word_grammar.dart';
import 'package:tibyan/features/word_study/data/word_study_repository.dart';
import 'package:tibyan/features/word_study/word_pick.dart';
import 'package:tibyan/features/word_study/word_study_providers.dart';
import 'package:tibyan/features/word_study/word_study_sheet.dart';

import '../testing/bundled_pages.dart';

/// The word tapped on the page is the word whose i'rab opens, through the
/// whole app: a verse's services, «دراسة الكلمة», a tap on a word, and what
/// its sheet shows.
///
/// With the pages the repository has, three editions. With the installed
/// packs, all seven, over more pages, and pictures for a person to look at:
///   `TIBYAN_PACKS=<folder with packs/pages-…> TIBYAN_TAPS_OUT=<folder>`
///   `flutter test test/flows/word_tap_flow_test.dart`
void main() {
  final packs = Platform.environment['TIBYAN_PACKS'];
  final picturesTo = Platform.environment['TIBYAN_TAPS_OUT'];

  late ContentDatabase db;
  late Directory root;
  final riwayat = <MushafEdition, RiwayaData>{};

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    db = ContentDatabase(
      NativeDatabase(
        File('assets/db/content.db'),
        setup: (raw) => raw.execute('PRAGMA query_only = ON'),
      ),
    );
    if (picturesTo != null) {
      // Letters a person can read in the pictures.
      final fonts =
          jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
      for (final f in fonts.cast<Map<String, dynamic>>()) {
        final loader = FontLoader(f['family'] as String);
        for (final a in (f['fonts'] as List).cast<Map<String, dynamic>>()) {
          loader.addFont(rootBundle.load(Uri.decodeFull(a['asset'] as String)));
        }
        await loader.load();
      }
    }
    root = Directory.systemTemp.createTempSync('taps');
    Directory pack(MushafEdition e) {
      final dir = Directory(p.join(root.path, 'packs', PagePackSpec.of(e).id))
        ..createSync(recursive: true);
      File(p.join(dir.path, '.installed')).writeAsStringSync('test');
      return dir;
    }

    if (packs != null) {
      // Links and a copy of the glyph database: the packs are not touched.
      for (final e in MushafEdition.values) {
        final from = Directory(p.join(packs, 'packs', PagePackSpec.of(e).id));
        // A riwaya that only the server has.
        if (!from.existsSync()) continue;
        final to = pack(e);
        for (final f in from.listSync().whereType<File>()) {
          final name = p.basename(f.path);
          if (name == '.installed') continue;
          name.endsWith('.db')
              ? f.copySync(p.join(to.path, name))
              : Link(p.join(to.path, name)).createSync(f.path);
        }
        if (e.isRiwaya) riwayat[e] = await RiwayaData.load(from);
      }
      return;
    }
    final warsh = pack(MushafEdition.warsh);
    final madina = pack(MushafEdition.madina1441);
    for (final f in bundledPagesArchive().files) {
      for (final dir in [warsh, madina]) {
        File(p.join(dir.path, f.name)).writeAsBytesSync(f.content);
      }
    }
    final shamarly = pack(MushafEdition.shamarly);
    for (var i = 1; i <= 522; i++) {
      File(p.join(shamarly.path, '${'$i'.padLeft(3, '0')}.png'))
          .writeAsBytesSync(_blank);
    }
    riwayat[MushafEdition.warsh] = RiwayaData.parse(
      File('test/fixtures/riwaya_warsh_sample.json').readAsStringSync(),
      File('test/fixtures/riwaya_warsh_words_sample.json').readAsStringSync(),
    );
  });
  tearDownAll(() async {
    await db.close();
    root.deleteSync(recursive: true);
  });

  Future<void> settle(WidgetTester tester, [Finder? until]) async {
    for (var i = 0; i < 40; i++) {
      if (until != null && until.evaluate().isNotEmpty) break;
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump(const Duration(milliseconds: 80));
    }
    await tester.pump(const Duration(milliseconds: 400));
  }

  /// The app's own settings and data, with [edition] being read.
  Future<(ProviderContainer, Future<void> Function() close)> providers(
    MushafEdition edition,
  ) async {
    SharedPreferences.setMockInitialValues({
      'settings.onboardingDone': true,
      'settings.language': 'ar',
      'settings.edition': edition.name,
      whatsNewSeenKey: whatsNewId,
    });
    final registry = await ThemeRegistry.load(rootBundle);
    final flags = await FeatureFlags.load(rootBundle);
    final prefs = await SharedPreferences.getInstance();
    final user = UserDatabase(NativeDatabase.memory());
    final glyphs = edition != MushafEdition.madina1405
        ? null
        : AyahInfoDatabase(
            NativeDatabase(
              File(
                p.join(
                  root.path,
                  'packs',
                  PagePackSpec.of(edition).id,
                  'ayahinfo.db',
                ),
              ),
            ),
          );
    final container = ProviderContainer(
      overrides: [
        themeRegistryProvider.overrideWithValue(registry),
        featureFlagsProvider.overrideWithValue(flags),
        sharedPreferencesProvider.overrideWithValue(prefs),
        contentDatabaseProvider.overrideWithValue(db),
        userDatabaseProvider.overrideWithValue(user),
        packRootProvider.overrideWithValue(root),
        ayahInfoDatabaseProvider.overrideWithValue(glyphs),
        readingPositionProvider.overrideWith((ref) => Stream.value(null)),
        // With the packs, the app reads the text and its font itself.
        if (packs == null)
          riwayaDataProvider.overrideWith(
            (ref) async => riwayat[ref.watch(editionProvider)],
          ),
      ],
    );
    return (
      container,
      () async {
        container.dispose();
        await user.close();
        await glyphs?.close();
      },
    );
  }

  Future<ProviderContainer> start(
    WidgetTester tester,
    MushafEdition edition,
  ) async {
    for (final m in ['toggle', 'isEnabled']) {
      tester.binding.defaultBinaryMessenger.setMockMessageHandler(
        'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.$m',
        (_) async => const StandardMessageCodec().encodeMessage(<Object?>[
          m == 'isEnabled' ? false : null,
        ]),
      );
    }
    final (container, close) = (await tester.runAsync(
      () => providers(edition),
    ))!;
    addTearDown(() => tester.runAsync(close));
    tester.view
      ..physicalSize = const Size(412, 915) * 2
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const TibyanApp()),
    );
    await tester.pump(const Duration(seconds: 2));
    return container;
  }

  Finder pageOf(int page) => find.byWidgetPredicate(
    (w) =>
        w is MushafPage && w.page == page ||
        w is ImageMushafPage && w.page == page,
  );

  /// Where each of [targets] (points in the edition's units) is on the
  /// screen. A second page of the same size lies over the app's for a
  /// moment and says which point each tap on it is: the page's own answer,
  /// not a copy of its arithmetic.
  Future<List<Offset>> onScreen(
    WidgetTester tester,
    int page,
    List<Offset> targets,
  ) async {
    final element = tester.element(pageOf(page));
    final rect = tester.getRect(pageOf(page));
    final (app, load) = switch (element.widget) {
      MushafPage(:final interaction) => (interaction, null),
      ImageMushafPage(:final interaction, :final load) => (interaction, load),
      _ => throw StateError('no page'),
    };
    Offset? told;
    final x = PageInteraction(
      selection: const {},
      marks: const {},
      onTap: () {},
      onVerseLongPress: (_) {},
      onMarkerTap: (_) {},
      onHandleDrag: (_, _) {},
      ornateOpening: app.ornateOpening,
      fill: app.fill,
      onPick: (point, _) => told = point,
    );
    final themes = InheritedTheme.capture(
      from: element,
      to: Navigator.of(element, rootNavigator: true).context,
    );
    final media = MediaQuery.of(element);
    final entry = OverlayEntry(
      builder: (_) => Positioned.fromRect(
        rect: rect,
        child: themes.wrap(
          MediaQuery(
            data: media,
            child: Material(
              child: load == null
                  ? MushafPage(page: page, interaction: x)
                  : ImageMushafPage(page: page, interaction: x, load: load),
            ),
          ),
        ),
      ),
    );
    Navigator.of(element, rootNavigator: true).overlay!.insert(entry);
    await settle(tester);
    Future<Offset> ask(Offset at) async {
      told = null;
      await tester.tapAt(at);
      await tester.pump(const Duration(milliseconds: 400));
      return told!;
    }

    final a = rect.topLeft + Offset(rect.width * .3, rect.height * .3);
    final b = rect.topLeft + Offset(rect.width * .7, rect.height * .7);
    final from = await ask(a), to = await ask(b);
    final scale = Offset(
      (b.dx - a.dx) / (to.dx - from.dx),
      (b.dy - a.dy) / (to.dy - from.dy),
    );
    final out = <Offset>[];
    for (final target in targets) {
      var at = a, point = from;
      for (var i = 0; i < 12; i++) {
        final off = target - point;
        if ((off.dx * scale.dx).abs() < .6 && (off.dy * scale.dy).abs() < .6) {
          break;
        }
        at += Offset(off.dx * scale.dx, off.dy * scale.dy);
        at = Offset(
          at.dx.clamp(rect.left + 1, rect.right - 1),
          at.dy.clamp(rect.top + 1, rect.bottom - 1),
        );
        point = await ask(at);
      }
      out.add(at);
    }
    entry.remove();
    await tester.pump(const Duration(milliseconds: 100));
    return out;
  }

  /// As a reader does it: a long press on the verse at [at], «المزيد» in its
  /// services, then «دراسة الكلمة».
  Future<void> chooseWordStudy(WidgetTester tester, Offset at) async {
    await tester.longPressAt(at);
    for (final label in ['المزيد', 'دراسة الكلمة']) {
      final tile = find.descendant(
        of: find.byType(VerseServicesPanel),
        matching: find.text(label),
      );
      await settle(tester, tile);
      await tester.ensureVisible(tile);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(tile);
      await tester.pump(const Duration(milliseconds: 100));
    }
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> picture(WidgetTester tester, String name, [Offset? dot]) async {
    if (picturesTo == null) return;
    await tester.runAsync(() async {
      final shot = await captureImage(tester.element(find.byType(TibyanApp)));
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)..drawImage(shot, Offset.zero, Paint());
      if (dot != null) {
        // The picture is in the screen's own pixels.
        canvas.drawCircle(
          dot * tester.view.devicePixelRatio,
          18,
          Paint()
            ..color = const Color(0xFFD00000)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5,
        );
      }
      final image = await recorder.endRecording().toImage(
        shot.width,
        shot.height,
      );
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      Directory(picturesTo).createSync(recursive: true);
      File(p.join(picturesTo, '$name.png'))
          .writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  final pages = packs == null
      ? const {
          MushafEdition.madina1441: [2, 50],
          MushafEdition.shamarly: [4, 100],
          MushafEdition.warsh: [1],
        }
      : const {
          MushafEdition.madina1441: [1, 2, 4, 27, 106, 235, 305, 377, 440, 604],
          MushafEdition.madina1405: [1, 2, 4, 27, 106, 235, 305, 377, 440, 604],
          MushafEdition.shamarly: [2, 3, 4, 24, 92, 203, 264, 325, 380, 522],
          MushafEdition.warsh: [1, 2, 4, 27, 106, 235, 305, 377, 440, 604],
          MushafEdition.qalun: [1, 2, 4, 27, 106, 235, 305, 377, 440, 604],
          MushafEdition.douri: [1, 2, 4, 27, 106, 235, 305, 377, 440, 604],
          MushafEdition.sousi: [1, 2, 4, 27, 106, 235, 305, 377, 440, 604],
          MushafEdition.shubah: [1, 2, 4, 27, 106, 235, 305, 377, 440, 604],
        };

  for (final MapEntry(key: edition, value: on) in pages.entries) {
    test('${edition.name}: in the box of one word only, it is that word that '
        'is taken, for every word of every page', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final (c, close) = await providers(edition);
      addTearDown(close);
      // As the mushaf screen has it.
      final slop = edition == MushafEdition.madina1441 || edition.isRiwaya
          ? 2.0
          : 6.0;
      var words = 0, points = 0, shared = 0;
      final wrong = <String>[];
      final seen = <(int, int, int)>{};
      for (var page = 1; page <= 604; page++) {
        final boxes = await c.read(pageWordBoxesProvider(page).future);
        words += boxes.length;
        seen.addAll(boxes.keys);
        for (final MapEntry(:key, value: pieces) in boxes.entries) {
          for (final r in pieces) {
            for (final (x, y) in const [
              (.5, .5),
              (.05, .5),
              (.95, .5),
              (.5, .05),
              (.5, .95),
            ]) {
              final at = Offset(r.left + r.width * x, r.top + r.height * y);
              final inOthers = boxes.entries.any(
                (e) => e.key != key && e.value.any((o) => o.contains(at)),
              );
              if (inOthers) {
                // Even there a word's own middle, in its verse, is its own.
                if (x != .5 || y != .5) continue;
                shared++;
                final taken = wordTapped(
                  boxes,
                  at,
                  verse: (surah: key.$1, ayah: key.$2),
                  slop: slop,
                );
                if (taken != key) wrong.add('$page $key, shared: $taken');
                continue;
              }
              points++;
              for (final verse in [(surah: key.$1, ayah: key.$2), null]) {
                final taken = wordTapped(boxes, at, verse: verse, slop: slop);
                if (taken != key) wrong.add('$page $key ($x, $y): $taken');
              }
            }
          }
        }
      }
      debugPrint(
        '${edition.name}: $words words, $points points; $shared middles '
        "inside another word's box too",
      );
      if (packs != null) {
        // The words of the edition's own text that no tap can choose.
        final riwaya = riwayat[edition];
        final without = <String>[];
        var all = 0;
        for (final row in await db.select(db.ayah).get()) {
          final n = riwaya == null
              ? verseWords(row).length
              : riwaya.words(row.surah, row.number).length;
          all += n;
          for (var w = 1; w <= n; w++) {
            if (!seen.contains((row.surah, row.number, w))) {
              without.add('${row.surah}:${row.number}:$w');
            }
          }
        }
        debugPrint(
          '${edition.name}: of $all words, ${without.length} without a box '
          '${without.take(40).join(' ')}',
        );
        if (picturesTo != null) {
          Directory(picturesTo).createSync(recursive: true);
          File(p.join(picturesTo, 'words-without-a-box-${edition.name}.txt'))
              .writeAsStringSync(without.join('\n'));
        }
      }
      if (edition == MushafEdition.shamarly) {
        // The verses whose split into words is not certain have no boxes for
        // a tap: anywhere in them, no word of another verse is taken.
        var open = 0;
        final rows = await db
            .customSelect('SELECT * FROM shamarly_word_box WHERE level < 2')
            .get();
        for (final row in rows) {
          int v(String name) => row.read<int>(name);
          final boxes = await c.read(pageWordBoxesProvider(v('page')).future);
          final r = Rect.fromLTRB(
            v('x0').toDouble(),
            v('y0').toDouble(),
            v('x1').toDouble(),
            v('y1').toDouble(),
          );
          for (final at in [
            r.center,
            r.centerLeft,
            r.centerRight,
            r.topCenter,
            r.bottomCenter,
          ]) {
            open++;
            final taken = wordTapped(
              boxes,
              at,
              verse: (surah: v('surah'), ayah: v('ayah')),
              slop: slop,
            );
            if (taken != null) wrong.add('${row.data}: $taken');
          }
        }
        debugPrint('shamarly: $open points in verses without word boxes');
        expect(open, greaterThan(200000));
      }
      expect(words, greaterThan(100));
      expect(wrong, isEmpty);
    }, timeout: const Timeout(Duration(minutes: 10)));

    testWidgets('${edition.name}: the word tapped is the word studied', (
      tester,
    ) async {
      final c = await start(tester, edition);
      try {
        final log = StringBuffer(
          'page\ttapped\tword on the page\topened\tword studied\tirab\tsarf\n',
        );
        var studied = 0, refused = 0, shown = 0, asked = 0;
        for (final page in on) {
          c.read(appRouterProvider).go(mushafLocation(page));
          await settle(tester, pageOf(page));
          await settle(tester);
          final boxes = (await tester.runAsync(
            () => c.read(pageWordBoxesProvider(page).future),
          ))!;
          expect(boxes, isNotEmpty, reason: '${edition.name} $page');
          // First, last, and between.
          final keys = boxes.keys.toList()
            ..sort((a, b) {
              for (final d in [a.$1 - b.$1, a.$2 - b.$2, a.$3 - b.$3]) {
                if (d != 0) return d;
              }
              return 0;
            });
          final n = keys.length;
          final picked = {
            for (final at in [
              0,
              n ~/ 5,
              n * 2 ~/ 5,
              n * 3 ~/ 5,
              n * 4 ~/ 5,
              n - 1,
            ])
              keys[at],
          }.toList();
          final spots = await onScreen(tester, page, [
            for (final k in picked)
              boxes[k]!
                  .reduce(
                    (a, b) => a.width * a.height >= b.width * b.height ? a : b,
                  )
                  .center,
          ]);
          for (final (i, key) in picked.indexed) {
            final name = '${edition.name}-$page-${key.$1}-${key.$2}-${key.$3}';
            final riwaya = riwayat[edition];
            // What must open: this very word, or for a riwaya the Hafs word
            // that it is.
            final hafsVerse = riwaya == null
                ? [(surah: key.$1, ayah: key.$2)]
                : riwaya.toHafs(key.$1, key.$2);
            final row = (await tester.runAsync(
              () => c.read(verseRowProvider(hafsVerse.first).future),
            ))!;
            final words = verseWords(row);
            final expected = riwaya == null
                ? key
                : hafsVerse.length == 1
                ? riwaya.hafsWord(key.$1, key.$2, key.$3, words)
                : null;
            final onPage = riwaya == null
                ? words[key.$3 - 1]
                : riwaya.words(key.$1, key.$2)[key.$3 - 1];

            await chooseWordStudy(tester, spots[i]);
            if (i == 2) await picture(tester, '$name-tap', spots[i]);
            await tester.tapAt(spots[i]);
            final sheet = find.byType(WordStudySheet);
            await settle(
              tester,
              expected == null ? find.byType(SnackBar) : sheet,
            );
            if (expected == null) {
              expect(sheet, findsNothing, reason: name);
              refused++;
              log.writeln('$page\t$key\t$onPage\tnothing\t\t\t');
              ScaffoldMessenger.of(tester.element(pageOf(page)))
                  .clearSnackBars();
              await settle(tester);
              continue;
            }
            final open = tester.widget<WordStudySheet>(sheet);
            expect((open.surah, open.ayah, open.word), expected, reason: name);
            final word = words[expected.$3 - 1];
            if (riwaya != null) {
              expect(
                RiwayaData.wordLetters(onPage),
                RiwayaData.wordLetters(word),
                reason: name,
              );
            }
            await settle(tester);
            if (i == 2) await picture(tester, '$name-sheet');

            // The word marked is the page's own, sign for sign: on a
            // riwaya's page in its font, or said to be Hafs's without it.
            final chip = tester.widget<ChoiceChip>(
              find.byWidgetPredicate((w) => w is ChoiceChip && w.selected),
            );
            final label = chip.label as Text;
            expect(
              (label.data, label.style?.fontFamily),
              riwaya == null || packs == null
                  ? (word, 'UthmanicHafs')
                  : (onPage, riwayaFontFamily(edition.riwaya)),
              reason: name,
            );
            expect(
              find.textContaining('كلمات الآية هنا على رواية حفص'),
              riwaya != null && packs == null ? findsOneWidget : findsNothing,
            );

            // The texts shown are that word's own; on a riwaya's page only
            // where it reads the word, and the verse, as Hafs does.
            final entry = (await tester.runAsync(
              () => SurahGrammar.load(expected.$1),
            ))!.of(expected.$2, expected.$3, words: words.length)!;
            final same =
                riwaya == null ||
                riwaya
                    .wordsReadAsHafs(expected.$1, expected.$2, words)
                    .contains(expected.$3);
            var holds = same;
            if (riwaya != null) {
              final g = (await tester.runAsync(
                () => SurahGrammar.load(expected.$1),
              ))!;
              for (final a in [expected.$2, ...g.restsOn(expected.$2)]) {
                final its = (await tester.runAsync(
                  () => c.read(
                    verseRowProvider((surah: expected.$1, ayah: a)).future,
                  ),
                ))!;
                holds &= riwaya.irabHolds(expected.$1, a, verseWords(its));
              }
            }
            final irab = holds ? entry.irab : null;
            final sarf = same ? entry.sarf : null;
            final list = find
                .descendant(of: sheet, matching: find.byType(Scrollable))
                .first;
            Future<void> expectText(String key, String? text) async {
              final f = find.byKey(ValueKey(key));
              // From the top: a text above what is in view is not built.
              tester.state<ScrollableState>(list).position.jumpTo(0);
              await tester.pump(const Duration(milliseconds: 200));
              expect(sheet, findsOneWidget, reason: name);
              for (var i = 0; i < 12 && f.evaluate().isEmpty; i++) {
                await tester.drag(list, const Offset(0, -160));
                await tester.pump(const Duration(milliseconds: 200));
              }
              if (text == null) return expect(f, findsNothing, reason: name);
              expect(
                find.descendant(
                  of: f,
                  matching: find.text(text, findRichText: true),
                ),
                findsOneWidget,
                reason: '$name $key',
              );
            }

            await expectText('irab', irab);
            await expectText('sarf', sarf);
            studied++;
            if (irab != null) shown++;
            log.writeln(
              '$page\t$key\t$onPage\t$expected\t$word\t${irab ?? '-'}\t${sarf ?? '-'}',
            );
            Navigator.of(tester.element(sheet)).pop();
            await settle(tester);
            expect(sheet, findsNothing);
          }
        }
        if (edition == MushafEdition.madina1405) {
          // A verse without a box for each word (2:177) opens with its words
          // to choose from, none of them chosen for the reader.
          c.read(appRouterProvider).go(mushafLocation(27));
          await settle(tester, pageOf(27));
          await settle(tester);
          final glyphs = [
            for (final g in (await tester.runAsync(
              () => c.read(ayahInfoDatabaseProvider)!.page(27),
            ))!)
              if (g.suraNumber == 2 && g.ayahNumber == 177) g,
          ];
          final g = glyphs[glyphs.length ~/ 2];
          final at = (await onScreen(tester, 27, [
            Offset((g.minX + g.maxX) / 2, (g.minY + g.maxY) / 2),
          ])).single;
          await chooseWordStudy(tester, at);
          await tester.tapAt(at);
          final sheet = find.byType(WordStudySheet);
          await settle(tester, sheet);
          final open = tester.widget<WordStudySheet>(sheet);
          expect((open.surah, open.ayah, open.word), (2, 177, null));
          expect(find.byKey(const ValueKey('irab')), findsNothing);
        }
        if (edition == MushafEdition.shamarly) {
          // The same for its verses whose split into words is not certain.
          for (final page in on) {
            final rows = await tester.runAsync(
              () => db
                  .customSelect(
                    'SELECT * FROM shamarly_word_box '
                    'WHERE level < 2 AND page = $page',
                  )
                  .get(),
            );
            if (rows!.isEmpty) continue;
            c.read(appRouterProvider).go(mushafLocation(page));
            await settle(tester, pageOf(page));
            await settle(tester);
            final row = rows[rows.length ~/ 2];
            int v(String name) => row.read<int>(name);
            final at = (await onScreen(tester, page, [
              Offset((v('x0') + v('x1')) / 2, (v('y0') + v('y1')) / 2),
            ])).single;
            await chooseWordStudy(tester, at);
            await tester.tapAt(at);
            final sheet = find.byType(WordStudySheet);
            await settle(tester, sheet);
            final open = tester.widget<WordStudySheet>(sheet);
            expect(
              (open.surah, open.ayah, open.word),
              (v('surah'), v('ayah'), null),
              reason: 'shamarly $page',
            );
            expect(find.byKey(const ValueKey('irab')), findsNothing);
            Navigator.of(tester.element(sheet)).pop();
            await settle(tester);
            asked++;
          }
          expect(asked, greaterThan(0));
          debugPrint('shamarly: $asked verses opened with words to choose');
        }
        debugPrint(
          '${edition.name}: $studied words opened their own study ($shown with '
          "an i'rab), $refused had none",
        );
        expect(studied, greaterThan(on.length));
        if (picturesTo != null) {
          File(p.join(picturesTo, 'taps-${edition.name}.tsv'))
              .writeAsStringSync('$log');
        }
      } finally {
        // The app leaves before its data is closed.
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      }
    }, timeout: const Timeout(Duration(minutes: 10)));
  }
}

/// A 1×1 transparent picture: the Shamarly pages take their lines and touch
/// areas from the data, not from the picture.
final _blank = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6'
  'kgAAAABJRU5ErkJggg==',
);
