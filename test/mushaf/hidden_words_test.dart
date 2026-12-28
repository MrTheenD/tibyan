import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/core/settings/app_settings.dart';
import 'package:tibyan/core/theme/theme_tokens.dart';
import 'package:tibyan/features/hifz/domain/memorize_session.dart';
import 'package:tibyan/features/mushaf/data/ink_cue.dart';
import 'package:tibyan/features/mushaf/data/pack_ink_fixes.dart';
import 'package:tibyan/features/mushaf/data/page_ink.dart';
import 'package:tibyan/features/mushaf/mushaf_providers.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/hidden_words.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/image_page.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/mushaf_page.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/page_interaction.dart';
import 'package:tibyan/features/print/print_page.dart';

import '../tasmee/tasmee_test_env.dart';
import '../testing/hidden_pages.dart';

/// With every word hidden, nothing of the text is left on a page: no tail
/// under a line, no pause sign, no small alif, no dot. Only the verse-end
/// markers and their numbers (and a surah's header and basmala) stay. And
/// with some words hidden, those shown keep all their marks.
///
/// The new edition's pages come with the app; the other editions' do not
/// (they are downloaded), so those run where HIDE_PACKS names a folder with
/// them as installed (`packs/<pack id>/`), and a drawn page stands for the
/// image editions here.
/// Every page of every edition: tools/audit_hidden_words.sh.
void main() {
  // The page the fault was reported on, an opening page, pages with surah
  // headers, and the pages that had the most ink left.
  const pages = [1, 19, 106, 432, 569];
  const phone = Size(412, 860);
  const modes = [
    HideMode.memorize,
    HideMode.alternate,
    HideMode.firstLetter,
    HideMode.firstWord,
    HideMode.progressive1,
    HideMode.progressive2,
    HideMode.progressive3,
    HideMode.progressive4,
    HideMode.recite,
    HideMode.test,
    HideMode.tasmee,
  ];

  Future<void> expectHidden(
    WidgetTester tester,
    HiddenPages from,
    MushafEdition edition,
    List<int> pages, {
    Size size = phone,
    PageFill? fill = PageFill.lines,
    ThemeModeId theme = ThemeModeId.light,
    List<HideMode> modes = modes,
  }) async {
    final c = await from.container(tester, edition);
    MushafPage.clearBaked();
    for (final page in pages) {
      final data = (await tester.runAsync(() => hiddenPageData(c, page)))!;
      Future<PageShot> shoot(HideMode mode) => shootHidden(
        tester,
        c,
        page,
        mode,
        data,
        size: size,
        fill: fill,
        theme: theme,
      );
      final whole = await shoot(HideMode.none);
      for (final mode in modes) {
        // The audio tasmee is on the new edition's pages only.
        if (mode == HideMode.tasmee && edition != MushafEdition.madina1441) {
          continue;
        }
        final shot = await shoot(mode);
        final found = await exactly(tester, whole, shot, data, memo: mode.memo);
        final at = '${edition.name} page $page, ${mode.name}';
        expect(found.left, 0, reason: '$at: left at ${found.leftAt}');
        expect(found.lost, 0, reason: '$at: gone at ${found.lostAt}');
        expect(undrawn(whole, data), isEmpty, reason: '$at: not drawn');
        expect(found.noCue, 0, reason: '$at: first letters not in their cue');
        expect(found.wholeCue, 0, reason: '$at: whole words in their cue');
        expect(found.sliver, 0, reason: '$at: parts of a next letter');
        expect(keptInText(data), isEmpty, reason: '$at: text kept');
        expect(markerInk(shot, data), isTrue, reason: '$at: the markers stay');
      }
    }
  }

  group('the new edition', () {
    late TasmeeTestData files;
    late HiddenPages from;
    setUpAll(() {
      files = TasmeeTestData.open(pages: pages);
      from = HiddenPages.over(files.db, files.root);
    });
    tearDownAll(() => files.close());

    testWidgets('every mode leaves the markers only', (tester) async {
      await expectHidden(tester, from, MushafEdition.madina1441, pages);
    });

    for (final (name, size, fill, theme) in const [
      ('a tablet', Size(820, 1180), PageFill.stretch, ThemeModeId.light),
      ('across', Size(860, 412), PageFill.full, ThemeModeId.night),
      ('framed, at night', phone, null, ThemeModeId.night),
    ]) {
      testWidgets(name, (tester) async {
        await expectHidden(
          tester,
          from,
          MushafEdition.madina1441,
          const [19],
          size: size,
          fill: fill,
          theme: theme,
          modes: const [HideMode.memorize, HideMode.recite],
        );
      });
    }

    testWidgets('a page that was not drawn is told', (tester) async {
      final c = await from.container(tester, MushafEdition.madina1441);
      final data = (await tester.runAsync(() => hiddenPageData(c, 19)))!;
      Future<PageShot> shoot(HideMode mode, {Duration? patience}) =>
          shootHidden(
            tester,
            c,
            19,
            mode,
            data,
            size: phone,
            patience: patience ?? const Duration(minutes: 1),
          );
      final whole = await shoot(HideMode.none);
      await shoot(HideMode.memorize);
      final blank = PageShot(
        ByteData(whole.bytes.lengthInBytes),
        whole.width,
        whole.height,
        whole.ratio,
        whole.toScreen,
      );
      final words = {
        for (final p in debugLastInk!.parts)
          if (p.unit >= 0) p.unit,
      };
      expect(undrawn(whole, data), isEmpty);
      expect(undrawn(blank, data), hasLength(words.length));
      expect(markerInk(blank, data), isFalse);
      await tester.pumpWidget(const SizedBox());
      String? told;
      try {
        await shoot(HideMode.tasmee, patience: Duration.zero);
      } on TestFailure catch (e) {
        told = e.message;
      }
      expect(told, contains('never drawn'));
    });

    testWidgets('ink goes with the word it is written in', (tester) async {
      final c = await from.container(tester, MushafEdition.madina1441);
      final data = (await tester.runAsync(() => hiddenPageData(c, 19)))!;
      final svg = (await tester.runAsync(
        () => c.read(pageStoreProvider).svg(19),
      ))!;
      final units = inkUnitsOf(data.boxes, const []);
      // The kasra of the second «بِهِۦ» of 2:121, nearer the word beside it.
      InkUnit wordOf(PageInk ink) {
        final kasra = ink.parts.singleWhere(
          (p) =>
              p.bounds.width < 6 &&
              p.bounds.height < 3 &&
              p.bounds.contains(const Offset(304, 178.8)),
        );
        return ink.units[kasra.unit];
      }

      final fixed = wordOf(
        svgInk(svg, units, data.lines, page: 'madina1441/19'),
      );
      expect((fixed.ayah, fixed.word), (121, 12));
      // The table is for these words only: with others it is left alone.
      final rules = wordOf(svgInk(svg, units, data.lines));
      expect((rules.ayah, rules.word), isNot((121, 12)));
      final owner = [0, 1, 2];
      fixOwners(owner, 'madina1441/19');
      expect(owner, [0, 1, 2]);
      // A pack's own fixes: read where the app has none for the page, by the
      // same rule, and only there.
      addTearDown(
        () => setPackInk('madina1441', fixes: const {}, cues: const {}),
      );
      for (final (i, p) in svgInk(svg, units, data.lines).parts.indexed) {
        if (p.unit <= 0) continue;
        final rule = [
          for (final p in svgInk(svg, units, data.lines).parts) p.unit,
        ];
        final fix = '${ownersMark(rule)} ${i.toRadixString(36)}:0';
        final put = svgInk(
          svg,
          units,
          data.lines,
          pack: (fixes: fix, cues: null),
        );
        expect(put.parts[i].unit, 0);
        final other = svgInk(
          svg,
          units,
          data.lines,
          pack: (fixes: '1/a 0:0', cues: null),
        );
        expect([for (final p in other.parts) p.unit], rule);
        // From the pack to the worker that reads the page.
        setPackInk('madina1441', fixes: {'madina1441/x': fix}, cues: const {});
        final read = (await tester.runAsync(
          () => readSvgInk(
            Future.value(svg),
            units,
            data.lines,
            page: 'madina1441/x',
          ),
        ))!;
        expect(read.parts[i].unit, 0);
        break;
      }
      // And its cues: the letter and marks it names, for these shares only.
      final plain = svgInk(svg, units, data.lines);
      final mark = ownersMark([for (final p in plain.parts) p.unit]);
      final MapEntry(key: unit, value: cue) = plain.cues.entries.firstWhere(
        (e) => e.value.marks.isNotEmpty,
      );
      final letter = plain.parts.indexWhere(
        (p) => identical(p, cue.letter.first),
      );
      String cues(String mark) =>
          '$mark ${unit.toRadixString(36)}:${letter.toRadixString(36)}';
      setPackInk(
        'madina1441',
        fixes: const {},
        cues: {'madina1441/x': cues(mark), 'madina1441/y': cues('1/a')},
      );
      for (final (page, marks) in [('x', 0), ('y', cue.marks.length)]) {
        final read = (await tester.runAsync(
          () => readSvgInk(
            Future.value(svg),
            units,
            data.lines,
            page: 'madina1441/$page',
          ),
        ))!;
        expect(read.cues[unit]!.letter.first.bounds, cue.letter.first.bounds);
        expect(read.cues[unit]!.marks, hasLength(marks));
      }
    });

    testWidgets('a page is printed with its pack\'s fixes', (tester) async {
      final c = await from.container(tester, MushafEdition.madina1441);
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
      // The table has nothing of this page.
      Future<Uint8List> print() async => (await tester.runAsync(
        () => printedPage(
          ref,
          1,
          content: PrintContent.lines,
          original: false,
          blackWhite: true,
        ),
      ))!.hidden!.drawing;
      final rules = await print();
      expect(await print(), rules);
      final data = (await tester.runAsync(() => hiddenPageData(c, 1)))!;
      final svg = (await tester.runAsync(
        () => c.read(pageStoreProvider).svg(1),
      ))!;
      final owners = [
        for (final p in svgInk(
          svg,
          inkUnitsOf(data.boxes, const []),
          data.lines,
          page: 'madina1441/1',
        ).parts)
          p.unit,
      ];
      final piece = owners.indexWhere((unit) => unit >= 0).toRadixString(36);
      addTearDown(
        () => setPackInk('madina1441', fixes: const {}, cues: const {}),
      );
      // One piece told to stay on the page: the print has it too.
      setPackInk(
        'madina1441',
        fixes: {'madina1441/1': '${ownersMark(owners)} $piece:-1'},
        cues: const {},
      );
      expect((await print()).length, greaterThan(rules.length));
    });
  });

  group('the downloaded editions', () {
    final packs = Platform.environment['HIDE_PACKS'];
    for (final e in MushafEdition.values) {
      if (e == MushafEdition.madina1441) continue;
      testWidgets(e.name, (tester) async {
        final from = HiddenPages.open(Directory(packs!));
        await expectHidden(tester, from, e, [
          ...const [2, 5, 23],
          // A marker's box that takes in a word; pause signs on the line of
          // a basmala.
          if (!e.isRiwaya) ...const [454, 476],
          // A marker's number printed with the text; a mark cut between two
          // lines; a header's name on the line above it.
          if (e == MushafEdition.qalun) 141,
          if (e == MushafEdition.shubah) ...const [221, 585],
        ]);
        await tester.runAsync(from.close);
      }, skip: packs == null);
    }
  });

  test('marks of the text on the line of a header or basmala are its own', () {
    const width = 1000, height = 320;
    final rgba = Uint8List(width * height * 4);
    void ink(Rect r) {
      for (var y = r.top.toInt(); y < r.bottom; y++) {
        for (var x = r.left.toInt(); x < r.right; x++) {
          rgba[(y * width + x) * 4 + 3] = 255;
        }
      }
    }

    // Four lines of 80: a verse, a header's frame, a basmala, a verse.
    const touching = Rect.fromLTWH(400, 78, 6, 12); // joined to the frame
    const kasra = Rect.fromLTWH(560, 223, 20, 5); // the basmala's own
    const pause = Rect.fromLTWH(300, 230, 14, 14); // of the verse below it
    for (final r in [
      const Rect.fromLTWH(380, 20, 80, 45),
      touching,
      const Rect.fromLTWH(20, 90, 960, 4),
      const Rect.fromLTWH(20, 150, 960, 4),
      const Rect.fromLTWH(20, 90, 4, 64),
      const Rect.fromLTWH(976, 90, 4, 64),
      const Rect.fromLTWH(300, 170, 300, 50),
      const Rect.fromLTWH(280, 252, 60, 50),
      pause,
      kasra,
    ]) {
      ink(r);
    }
    final page = imageInk(
      rgba,
      width,
      const [
        (surah: 1, ayah: 1, word: 1, rects: [Rect.fromLTRB(380, 15, 460, 70)]),
        (
          surah: 2,
          ayah: 1,
          word: 1,
          rects: [Rect.fromLTRB(278, 250, 342, 304)],
        ),
      ],
      const InkLines(tops: [0, 80, 160, 240], bottoms: [80, 160, 240, 320]),
      markers: const [],
      alphaInk: true,
    );
    int unitAt(Rect r) => page.parts
        .where((p) => p.bounds.inflate(1).contains(r.center))
        .reduce((a, b) => a.bounds.longestSide < b.bounds.longestSide ? a : b)
        .unit;
    expect(unitAt(touching), 0);
    expect(unitAt(pause), 1);
    expect(unitAt(kasra), InkPart.fixed);
    expect(unitAt(const Rect.fromLTWH(20, 90, 4, 64)), InkPart.fixed);
  });

  test('the cue is the first joined piece with its own marks', () {
    // The first line holds the header too; the others are 100 high.
    const lines = InkLines(
      tops: [0, 400, 500, 600],
      bottoms: [400, 500, 600, 700],
    );
    InkUnit wordIn(Rect box) => (surah: 2, ayah: 2, word: 1, rects: [box]);
    final word = wordIn(const Rect.fromLTRB(100, 410, 200, 490));
    (Set<Rect>, Set<Rect>, double) cueOf(List<InkPart> parts, [InkUnit? of]) {
      final units = [of ?? word];
      final ink = PageInk(units, parts, cues: inkCuesOf(units, parts, lines));
      final cue = HiddenWordsMask.cueInk(0, units.single, lines, ink);
      expect(sliverCues(ink, lines, {0: cue}), isEmpty);
      return (
        {for (final p in cue.whole) p.bounds},
        {for (final p in cue.cut) p.bounds},
        cue.edge,
      );
    }

    List<InkPart> parts(List<Rect> boxes) => [
      for (final b in boxes) InkPart(0, 1, b),
    ];

    // «وَلَ»: the waw whole, with its vowel; nothing of the lam or its own.
    const waw = Rect.fromLTRB(166, 440, 200, 480);
    const lam = Rect.fromLTRB(110, 415, 164, 470);
    const wawVowel = Rect.fromLTRB(176, 420, 196, 430);
    const lamVowel = Rect.fromLTRB(140, 402, 160, 412);
    expect(cueOf(parts(const [lam, waw, lamVowel, wawVowel])).$1, {
      waw,
      wawVowel,
    });
    // Its box is on another line than its ink.
    expect(
      cueOf(
        parts(const [lam, waw, lamVowel, wawVowel]),
        wordIn(const Rect.fromLTRB(300, 510, 400, 590)),
      ).$1,
      {waw, wawVowel},
    );
    // Beside an alif the other letters can all be short, as in «إِنَّ».
    const alif = Rect.fromLTRB(190, 420, 196, 470);
    const nun = Rect.fromLTRB(150, 440, 174, 464);
    const above = Rect.fromLTRB(150, 412, 172, 430);
    const below = Rect.fromLTRB(186, 474, 200, 482);
    expect(cueOf(parts(const [alif, nun, above, below])).$1, {alif, below});
    // A long piece is cut; of its marks those stay, whole, that are before.
    const long = Rect.fromLTRB(100, 420, 200, 470);
    const early = Rect.fromLTRB(168, 402, 184, 412);
    const late = Rect.fromLTRB(158, 474, 174, 484);
    final (whole, cut, edge) = cueOf(parts(const [long, early, late]));
    expect(whole, {early});
    expect(cut, {long});
    expect(edge, cueRect([long]).left);
    // A speck owned far from the piece is no mark of its cue: nothing of it
    // stays, and the cue's box does not stretch to it (Hisham, page 50).
    const speck = Rect.fromLTRB(271, 486, 273, 487);
    final (whole2, cut2, edge2) = cueOf(parts(const [long, early, speck]));
    expect(whole2, {early});
    expect(cut2, {long});
    expect(edge2, cueRect([long]).left);
    // A ۞ in its place is no letter; as big a letter, open in the middle, is.
    const box = Rect.fromLTRB(182, 450, 202, 470);
    const lam2 = Rect.fromLTRB(120, 420, 180, 470);
    bool isLetter(List<double> runs) => letterPieces([
      (0, InkPart(0, 1, lam2)),
      (1, InkPart(0, 1, box, runs: Float32List.fromList(runs))),
    ], lines).contains(1);
    expect(isLetter([182, 455, 202, 465]), isFalse);
    expect(isLetter([182, 450, 202, 455, 182, 463, 202, 470]), isTrue);
  });

  test('the line over a prostration is no letter of the first word', () {
    const lines = InkLines(tops: [0, 100, 200], bottoms: [100, 200, 300]);
    const word = (
      surah: 27,
      ayah: 25,
      word: 1,
      rects: [Rect.fromLTRB(150, 110, 200, 190)],
    );
    const alif = Rect.fromLTRB(190, 130, 196, 170);
    const lam = Rect.fromLTRB(150, 130, 184, 170);
    const over = Rect.fromLTRB(10, 112, 198, 115);
    final parts = [
      for (final b in const [alif, lam, over]) InkPart(0, 1, b),
    ];
    final ink = PageInk(
      const [word],
      parts,
      cues: inkCuesOf(const [word], parts, lines),
    );
    final cue = HiddenWordsMask.cueInk(0, word, lines, ink);
    expect(cue.whole, {parts.first});
    expect(wholeCues(ink, lines, {0: cue}), isEmpty);
    expect(sliverCues(ink, lines, {0: cue}), isEmpty);
    // With all of the word in the cue, or a part of the lam, the checks tell.
    expect(wholeCues(ink, lines, {0: CueInk(0, parts.toSet())}), [0]);
    expect(
      sliverCues(ink, lines, {
        0: CueInk(180, {parts.first}, {parts[1]}),
      }),
      [0],
    );
    // It goes on over the next word, not over the third, which it only
    // reaches; it stays over the words shown whole, uncut between two such.
    const next = Rect.fromLTRB(40, 130, 140, 170);
    const third = Rect.fromLTRB(-90, 130, 14, 170);
    final row = PageInk(
      const [word, word, word],
      const [
        (0, alif),
        (0, lam),
        (0, over),
        (1, next),
        (2, third),
      ].map((p) => InkPart(p.$1, 1, p.$2)).toList(),
    );
    List<(bool, double, double)> stays(Set<int> shown) => [
      for (final (on, r) in HiddenWordsMask.overline(
        row.parts[2],
        lines,
        row,
        shown.contains,
      ))
        (on, r.left.clamp(10, 198), r.right.clamp(10, 198)),
    ];
    expect(stays({0, 1}), [(true, 10, 198)]);
    expect(stays({2}), [(false, 10, 198)]);
    expect(stays({0}), [(true, 145, 198), (false, 10, 145)]);
    expect(stays({1, 2}), [(false, 145, 198), (true, 10, 145)]);
    // As long, but as thick as a stretched letter: it is one.
    expect(lines.isOverline(over), isTrue);
    expect(lines.isOverline(const Rect.fromLTRB(100, 140, 188, 152)), isFalse);
  });

  group('a page image', () {
    // Two lines of a verse, each cut at y 100. The first has a tail that
    // reaches past the cut; both have marks outside the verse's boxes.
    const verse = (surah: 2, ayah: 1);
    const first = Rect.fromLTRB(20, 40, 580, 80);
    const second = Rect.fromLTRB(80, 140, 580, 180);
    const marker = Rect.fromLTRB(20, 140, 60, 180);
    const word1 = Rect.fromLTRB(300, 50, 500, 70);
    const tail = Rect.fromLTRB(300, 60, 306, 118);
    const pause1 = Rect.fromLTRB(400, 18, 412, 26);
    const word2 = Rect.fromLTRB(150, 150, 280, 170);
    const under2 = Rect.fromLTRB(200, 187, 215, 193);
    const units = [
      (surah: 2, ayah: 1, word: 0, rects: [first]),
      (surah: 2, ayah: 1, word: 0, rects: [second]),
    ];
    const lines = InkLines(
      tops: [0, 100],
      bottoms: [100, 200],
      overflow: [(0, Rect.fromLTRB(299, 100, 307, 119))],
    );

    Future<ui.Image> draw() {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      final ink = Paint();
      for (final r in [word1, tail, pause1, word2, under2]) {
        canvas.drawRect(r, ink);
      }
      canvas.drawOval(
        marker.deflate(3),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4,
      );
      return recorder.endRecording().toImage(600, 200);
    }

    testWidgets('each piece of ink goes to its line of the verse', (
      tester,
    ) async {
      final ink = (await tester.runAsync(() async {
        final data = await (await draw()).toByteData();
        return imageInk(
          data!.buffer.asUint8List(),
          600,
          units,
          lines,
          markers: [marker],
          alphaInk: true,
        );
      }))!;
      int unitAt(Offset p) =>
          ink.parts.singleWhere((i) => i.bounds.contains(p)).unit;
      expect(unitAt(tail.bottomCenter - const Offset(0, 1)), 0);
      expect(unitAt(pause1.center), 0);
      expect(unitAt(word2.center), 1);
      expect(unitAt(under2.center), 1);
      expect(unitAt(marker.center), InkPart.marker);
    });

    testWidgets('letters of two words joined in the scan are parted', (
      tester,
    ) async {
      Future<int> piecesOf(String page) async {
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);
        for (final r in const [
          Rect.fromLTRB(174, 1000, 180, 1062), // an alif that stands on
          Rect.fromLTRB(120, 1062, 182, 1080), // the word before it
        ]) {
          canvas.drawRect(r, Paint());
        }
        final image = await recorder.endRecording().toImage(886, 1200);
        return imageInk(
          (await image.toByteData())!.buffer.asUint8List(),
          886,
          const [],
          lines,
          markers: const [],
          alphaInk: true,
          page: page,
        ).parts.length;
      }

      await tester.runAsync(() async {
        expect(await piecesOf(''), 1);
        expect(await piecesOf('shamarly/42'), 2);
      });
    });

    testWidgets('a mark where two words that touch are cut stays whole', (
      tester,
    ) async {
      final ink = (await tester.runAsync(() async {
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);
        for (final r in const [
          Rect.fromLTRB(300, 55, 480, 70), // a letter of the first word
          Rect.fromLTRB(292, 44, 306, 56), // its mark, past the cut (299)
          Rect.fromLTRB(290, 60, 300, 62), // where the words touch
          Rect.fromLTRB(120, 55, 290, 70), // the next word
        ]) {
          canvas.drawRect(r, Paint());
        }
        final image = await recorder.endRecording().toImage(600, 200);
        return imageInk(
          (await image.toByteData())!.buffer.asUint8List(),
          600,
          const [
            (
              surah: 2,
              ayah: 1,
              word: 1,
              rects: [Rect.fromLTRB(302, 40, 482, 74)],
            ),
            (
              surah: 2,
              ayah: 1,
              word: 2,
              rects: [Rect.fromLTRB(118, 40, 296, 74)],
            ),
          ],
          lines,
          markers: const [],
          alphaInk: true,
        );
      }))!;
      Set<int> unitsAt(Offset p) => {
        for (final i in ink.parts)
          for (var k = 0; k < i.runs!.length; k += 4)
            if (Rect.fromLTRB(
              i.runs![k],
              i.runs![k + 1],
              i.runs![k + 2],
              i.runs![k + 3],
            ).contains(p))
              i.unit,
      };
      expect(unitsAt(const Offset(293.5, 48.5)), {0});
      expect(unitsAt(const Offset(304.5, 48.5)), {0});
      expect(unitsAt(const Offset(200.5, 60.5)), {1});
    });

    testWidgets('hidden whole, then line by line', (tester) async {
      final files = TasmeeTestData.open(pages: const []);
      final c = await tasmeeContainer(tester, files);
      final image = (await tester.runAsync(draw))!;
      final boundary = GlobalKey();
      late Rect Function(Rect) toScreen;
      Future<bool Function(Rect)> inkIn(List<Rect> shown) async {
        await tester.binding.setSurfaceSize(const Size(600, 400));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          tasmeeApp(
            c,
            ColoredBox(
              color: Colors.white,
              child: ImageMushafPage(
                // No words of the database are on it.
                page: 700,
                interaction: PageInteraction(
                  selection: const {},
                  marks: const {},
                  onTap: () {},
                  onVerseLongPress: (_) {},
                  onMarkerTap: (_) {},
                  onHandleDrag: (_, _) {},
                  hidden: const {verse},
                  revealedWords: {if (shown.isNotEmpty) verse: shown},
                  wordOverlay: (_, f) => toScreen = f,
                ),
                load: (_, _) async => ImagePageData(
                  image: image,
                  geometry: PageGeometry(
                    ink: const Rect.fromLTWH(0, 0, 600, 200),
                    centres: const [60, 160],
                    slots: const [0, 1],
                    bandTops: lines.tops,
                    bandBottoms: lines.bottoms,
                    boxHalfHeight: 30,
                    overflow: {
                      for (final (line, r) in lines.overflow) line: [r],
                    },
                  ),
                  pieces: const [(verse, first), (verse, second)],
                  markers: const {verse: marker},
                ),
              ),
            ),
            theme: tasmeeTheme(c, mode: ThemeModeId.light),
            boundary: boundary,
          ),
        );
        await settle(tester);
        final object =
            boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final bytes = (await tester.runAsync(() async {
          final shot = await object.toImage();
          return (await shot.toByteData())!;
        }))!;
        return (r) => _dark(bytes, 600, 400, toScreen(r));
      }

      final none = await inkIn(const []);
      for (final r in [word1, tail, pause1, word2, under2]) {
        expect(none(r), isFalse, reason: '$r hidden');
      }
      expect(none(marker), isTrue, reason: 'the marker');

      final one = await inkIn(const [first]);
      for (final r in [word1, tail, pause1]) {
        expect(one(r), isTrue, reason: '$r shown');
      }
      for (final r in [word2, under2]) {
        expect(one(r), isFalse, reason: '$r hidden');
      }
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(files.close);
    });
  });
}

/// Any dark pixel in [r].
bool _dark(ByteData bytes, int w, int h, Rect r) {
  for (var y = r.top.ceil(); y < r.bottom.floor() && y < h; y++) {
    for (var x = r.left.ceil(); x < r.right.floor() && x < w; x++) {
      final i = (y * w + x) * 4;
      if (bytes.getUint8(i) + bytes.getUint8(i + 1) + bytes.getUint8(i + 2) <
          300) {
        return true;
      }
    }
  }
  return false;
}
