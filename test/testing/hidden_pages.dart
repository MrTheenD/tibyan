import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tibyan/core/db/ayahinfo_database.dart';
import 'package:tibyan/core/db/content_database.dart';
import 'package:tibyan/core/db/user_database.dart';
import 'package:tibyan/core/flags/feature_flags.dart';
import 'package:tibyan/core/settings/app_settings.dart';
import 'package:tibyan/core/settings/settings_controller.dart';
import 'package:tibyan/core/theme/app_theme.dart';
import 'package:tibyan/core/theme/theme_registry.dart';
import 'package:tibyan/core/theme/theme_tokens.dart';
import 'package:tibyan/features/hifz/domain/memorize_session.dart';
import 'package:tibyan/features/hifz/domain/recitation_test.dart';
import 'package:tibyan/features/hifz/hifz_providers.dart';
import 'package:tibyan/features/mushaf/data/ink_cue.dart';
import 'package:tibyan/features/mushaf/data/page_ink.dart';
import 'package:tibyan/features/mushaf/data/page_pack.dart';
import 'package:tibyan/features/mushaf/data/svg_contours.dart';
import 'package:tibyan/features/mushaf/data/svg_words.dart';
import 'package:tibyan/features/mushaf/data/writing_lines.dart';
import 'package:tibyan/features/mushaf/mushaf_providers.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/fasil_bookmarks.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/hidden_words.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/mushaf_page.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/old_mushaf_page.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/page_interaction.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/shamarly_page.dart';
import 'package:tibyan/features/tasmee/domain/alignment_engine.dart';
import 'package:tibyan/features/tasmee/domain/expected_words.dart';
import 'package:tibyan/features/tasmee/presentation/tasmee_page.dart';

import '../tasmee/tasmee_test_env.dart';

/// Draws mushaf pages of any edition with words hidden, as the app's modes
/// hide them, and measures the ink left: for the regression test
/// (test/mushaf/hidden_words_test.dart) and the audit of every page
/// (test/tools/hidden_words_audit_test.dart).

/// The app's ways of hiding a page's words.
enum HideMode {
  /// Nothing hidden: the picture the others are compared with.
  none,

  /// Memorization mode, «every word».
  memorize,

  /// Recitation mode, every verse covered.
  recite,

  /// A hifz test at its start.
  test,

  /// An audio tasmee at its start (the 1441 edition only).
  tasmee,

  /// Memorization mode's other styles: every other word; all but the first
  /// letter, or the first word, of each verse; more each repetition.
  alternate,
  firstLetter,
  firstWord,
  progressive1,
  progressive2,
  progressive3,
  progressive4;

  /// Memorization mode as it is in this mode; null: another mode of the app.
  MemorizeSession? get memo => switch (this) {
    none || recite || test || tasmee => null,
    memorize => MemorizeSession(),
    alternate => MemorizeSession(style: MaskStyle.alternate),
    firstLetter => MemorizeSession(style: MaskStyle.firstLetter),
    firstWord => MemorizeSession(style: MaskStyle.firstWord),
    progressive1 => _progressive(1),
    progressive2 => _progressive(2),
    progressive3 => _progressive(3),
    progressive4 => _progressive(4),
  };

  static MemorizeSession _progressive(int level) =>
      MemorizeSession(style: MaskStyle.progressive)..level = level;
}

/// What a page holds, read from the app's own providers.
class HiddenPageData {
  HiddenPageData(
    this.verses,
    this.boxes,
    this.units,
    this.markers,
    this.lines, {
    this.markerShapes = const [],
    this.uncertified = 0,
    this.width,
    required this.atHeader,
  });

  /// How wide a page image is, in its pixels.
  final double? width;

  /// Whether ink with these bounds is where a surah's header or its basmala
  /// is, by the page's lines alone.
  final bool Function(Rect) atHeader;

  /// The outlines of an SVG page's verse-end markers.
  final List<(Rect, Path)> markerShapes;

  /// Words of an SVG page whose outlines do not add up to their box: whose
  /// ink is whose is then not certain.
  final int uncertified;

  final List<VerseKey> verses;
  final Map<MemoWord, List<Rect>> boxes;
  final Map<VerseKey, RevealUnits> units;

  /// The verse-end markers (edition units), a little beyond their ring.
  final List<Rect> markers;

  /// How the page's lines are cut.
  final InkLines lines;

  /// Where [shot] draws the ink in [r] that line [line] holds.
  Rect drawnAt(PageShot shot, int line, Rect r) {
    if (lines.whole) return shot.toScreen(r);
    final band = Rect.fromLTRB(
      r.left,
      lines.tops[line],
      r.right,
      lines.bottoms[line],
    );
    final on = shot.toScreen(band);
    final k = on.height / band.height;
    return Rect.fromLTRB(
      on.left,
      on.top + (r.top - band.top) * k,
      on.right,
      on.top + (r.bottom - band.top) * k,
    );
  }
}

/// The edition called [name]; of one the app does not know yet, a riwaya
/// it does: they differ only in their packs.
MushafEdition editionNamed(String name) =>
    MushafEdition.values.asNameMap()[name] ?? MushafEdition.warsh;

/// A pack root holding only [pack], as the installed pack of [edition].
Directory packRootOf(Directory pack, MushafEdition edition) {
  final root = Directory.systemTemp.createTempSync('hidden_audit');
  final dir = Directory('${root.path}/packs/${PagePackSpec.of(edition).id}')
    ..createSync(recursive: true);
  for (final f in pack.absolute.listSync().whereType<File>()) {
    Link('${dir.path}/${f.uri.pathSegments.last}').createSync(f.path);
  }
  final done = File('${dir.path}/.installed');
  if (!done.existsSync()) done.createSync();
  return root;
}

/// The packs an audit is given: every one as installed (HIDE_PACKS), or the
/// folder of [edition]'s own (HIDE_PACK).
Directory packsFrom(Map<String, String> env, MushafEdition edition) =>
    env['HIDE_PACK'] == null
    ? Directory(env['HIDE_PACKS']!)
    : packRootOf(Directory(env['HIDE_PACK']!), edition);

/// The content database as the app ships it, put together from its parts.
File _shippedDatabase() {
  const parts = 'assets/content_db';
  final manifest =
      jsonDecode(File('$parts/manifest.json').readAsStringSync()) as Map;
  final db = File(
    '${Directory.systemTemp.path}/tibyan-content-${manifest['sha256']}.db',
  );
  if (!db.existsSync() || db.lengthSync() != manifest['bytes']) {
    final own = File('${db.path}.$pid');
    final sink = own.openSync(mode: FileMode.write);
    for (final part in manifest['parts'] as List) {
      sink.writeFromSync(File('$parts/$part').readAsBytesSync());
    }
    sink.closeSync();
    own.renameSync(db.path);
  }
  return db;
}

class HiddenPages {
  HiddenPages._(this.db, this.root);

  final ContentDatabase db;
  final Directory root;

  /// [packs] is a folder with the installed packs in `packs/<id>/`.
  static HiddenPages over(ContentDatabase db, Directory root) =>
      HiddenPages._(db, root);

  static HiddenPages open(Directory packs) => HiddenPages._(
    ContentDatabase(
      NativeDatabase(
        _shippedDatabase(),
        setup: (raw) => raw.execute('PRAGMA query_only = ON'),
      ),
    ),
    packs,
  );

  Future<void> close() => db.close();

  Future<ProviderContainer> container(
    WidgetTester tester,
    MushafEdition edition,
  ) async {
    SharedPreferences.setMockInitialValues({
      'settings.onboardingDone': true,
      'settings.language': 'ar',
    });
    final registry = (await tester.runAsync(
      () => ThemeRegistry.load(rootBundle),
    ))!;
    final flags = (await tester.runAsync(() => FeatureFlags.load(rootBundle)))!;
    final shared = await SharedPreferences.getInstance();
    final user = UserDatabase(NativeDatabase.memory());
    addTearDown(() => tester.runAsync(user.close));
    final c = ProviderContainer(
      overrides: [
        themeRegistryProvider.overrideWithValue(registry),
        featureFlagsProvider.overrideWithValue(flags),
        sharedPreferencesProvider.overrideWithValue(shared),
        contentDatabaseProvider.overrideWithValue(db),
        userDatabaseProvider.overrideWithValue(user),
        packRootProvider.overrideWithValue(root),
        editionProvider.overrideWithValue(edition),
        readingPositionProvider.overrideWith((ref) => Stream.value(null)),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }
}

(Rect, Path) _markerPath(List<ContourGeometry> contours, bool evenOdd) {
  final path = Path()
    ..fillType = evenOdd ? PathFillType.evenOdd : PathFillType.nonZero;
  for (final contour in contours) {
    path.addPath(contour.toPath(), Offset.zero);
  }
  return (path.getBounds(), path);
}

Future<HiddenPageData> hiddenPageData(ProviderContainer c, int page) async {
  final edition = c.read(editionProvider);
  final verses = await c.read(pageVersesProvider(page).future);
  final boxes = await c.read(pageWordBoxesProvider(page).future);
  final units = await c.read(pageRevealUnitsProvider(page).future);
  final repo = c.read(mushafRepositoryProvider);
  // The lines and, on each, whether a verse is there.
  final PageGeometryBands g;
  final overflow = <(int, Rect)>[];
  final markers = <Rect>[];
  String? svgText;
  var shapes = const <(Rect, Path)>[];
  final pieces = <Rect>[
    for (final rs in boxes.values) ...rs,
    for (final u in units.values)
      for (final piece in u.pieces) ...piece,
  ];
  if (edition == MushafEdition.shamarly) {
    final lines = await repo.shamarlyLines(page);
    final headers = await repo.shamarlyHeaders(page);
    final row = (await repo.shamarlyPage(page))!;
    final sg = shamarlyGeometry(row, lines, headers: headers);
    g = (sg.bandTops, sg.bandBottoms, sg.whole);
    for (final o in await repo.shamarlyOverflow(page)) {
      overflow.add((
        o.line,
        Rect.fromLTRB(
          o.x0.toDouble(),
          o.y0.toDouble(),
          o.x1.toDouble(),
          o.y1.toDouble(),
        ),
      ));
    }
    for (final m in await repo.shamarlyMarkers(page)) {
      markers.add(
        Rect.fromLTRB(
          m.x0.toDouble(),
          m.y0.toDouble(),
          m.x1.toDouble(),
          m.y1.toDouble(),
        ).inflate(3),
      );
    }
  } else if (edition == MushafEdition.madina1405) {
    final og = oldEditionGeometry(
      opening: page <= 2,
      cuts: await repo.lineCuts('madina1405', page),
    );
    g = (og.bandTops, og.bandBottoms, og.whole);
    for (final o in await repo.oldLineOverflow(page)) {
      overflow.add((
        o.line,
        Rect.fromLTRB(
          o.x0.toDouble(),
          o.y0.toDouble(),
          o.x1.toDouble(),
          o.y1.toDouble(),
        ),
      ));
    }
    final last = <(int, int), GlyphRow>{};
    for (final r in await c.read(ayahInfoDatabaseProvider)!.page(page)) {
      final k = (r.suraNumber, r.ayahNumber);
      if (r.position > (last[k]?.position ?? -1)) last[k] = r;
    }
    for (final m in last.values) {
      markers.add(
        Rect.fromLTRB(
          // Two boxes take in a word on the left: no ring is so wide.
          m.maxX - m.minX > 120 ? m.maxX - 85.0 : m.minX.toDouble(),
          m.minY.toDouble(),
          m.maxX.toDouble(),
          m.maxY.toDouble(),
        ).inflate(3),
      );
    }
  } else {
    final sg = await c.read(svgPageGeometryProvider(page).future);
    final lg = svgLineGeometry(
      const Rect.fromLTWH(0, 0, 345, 550),
      sg,
      opening: page <= 2,
    );
    g = (lg.bandTops, lg.bandBottoms, lg.whole);
    for (final (line, d) in sg.overflow) {
      overflow.add((line, parseOutline(d).getBounds()));
    }
    // As printed: the outlines of the markers' own group.
    final svg = await c.read(pageStoreProvider).svg(page);
    svgText = svg;
    final markersSvg = svgMarkersAsContent(svg);
    final contours = pageContourGeometry(markersSvg);
    shapes = [
      for (final (:first, :count, :evenOdd) in pageContourPaths(markersSvg))
        if (count > 0)
          _markerPath([
            for (var i = first; i < first + count; i++)
              if (contours[i] case final contour?) contour,
          ], evenOdd),
    ];
    markers.addAll(svgMarkerBoxes(svg).map((r) => r.inflate(0.8)));
  }
  final (tops, bottoms, whole) = g;
  final textLess = <Rect>[];
  if (!whole) {
    for (var j = 0; j < tops.length; j++) {
      final on = pieces.any((r) {
        final y = r.center.dy;
        return y >= tops[j] && y <= bottoms[j] ||
            r.top < (tops[j] + bottoms[j]) / 2 &&
                r.bottom > (tops[j] + bottoms[j]) / 2;
      });
      if (!on) textLess.add(Rect.fromLTRB(-5000, tops[j], 5000, bottoms[j]));
    }
  } else if (pieces.isNotEmpty) {
    // The opening pages: the header and the basmala are above the words.
    final top = pieces.map((r) => r.top).reduce(math.min);
    final bottom = pieces.map((r) => r.bottom).reduce(math.max);
    textLess
      ..add(Rect.fromLTRB(-5000, -5000, 5000, top - 1))
      ..add(Rect.fromLTRB(-5000, bottom + 1, 5000, 5000));
  }
  final lines = InkLines(
    tops: tops,
    bottoms: bottoms,
    whole: whole,
    overflow: overflow,
  );
  bool textless(double y) => textLess.any((t) => t.top <= y && y <= t.bottom);
  // A cut can run through a basmala: over the words of the line below it.
  bool atHeader(Rect b) {
    if (textless(b.center.dy)) return true;
    final j = lines.lineOf(b.center.dy);
    if (whole || j == 0 || !textless((tops[j - 1] + bottoms[j - 1]) / 2)) {
      return false;
    }
    return pieces
        .where((r) => lines.lineOf(r.center.dy) == j)
        .every((r) => b.center.dy < r.top);
  }

  final words = inkUnitsOf(boxes, [
    for (final MapEntry(key: v, value: u) in units.entries)
      for (final piece in u.pieces)
        for (final r in piece) (v, r),
  ]);
  final known = svgText == null
      ? null
      : svgWords(
          svgText,
          [...pageContourGeometry(svgText).values],
          words,
          page: '${edition.name}/$page',
        );
  return HiddenPageData(
    verses,
    boxes,
    units,
    markers,
    lines,
    markerShapes: shapes,
    uncertified: svgText == null ? 0 : known?.wrong.length ?? words.length,
    width: switch (edition) {
      MushafEdition.shamarly => 886,
      MushafEdition.madina1405 => 1024,
      _ => null,
    },
    atHeader: atHeader,
  );
}

typedef PageGeometryBands = (List<double>, List<double>, bool);

/// The page's hiding as mushaf_screen.dart builds it for [mode].
PageInteraction hiddenInteraction(
  HideMode mode,
  HiddenPageData d, {
  PageFill? fill,
  void Function(Canvas, Rect Function(Rect))? overlay,
  MemorizeSession? memo,
  HiddenPlace place = HiddenPlace.blank,
}) {
  memo ??= mode.memo;
  final whole = memo?.wholeVersesOn(d.verses, d.boxes);
  final test = mode == HideMode.test ? RecitationTest() : null;
  final covers = test?.covers(d.verses, d.units);
  return PageInteraction(
    selection: const {},
    marks: const {},
    onTap: () {},
    onVerseLongPress: (_) {},
    onMarkerTap: (_) {},
    onHandleDrag: (_, _) {},
    fill: fill,
    hidden: switch (mode) {
      HideMode.recite => d.verses.toSet(),
      HideMode.test => covers!.hidden,
      _ => whole != null && whole.isNotEmpty ? whole : null,
    },
    revealedWords: test?.shownPieces(d.verses, d.units) ?? const {},
    coveredWords: memo?.hiddenOn(d.boxes) ?? const {},
    cueWords: memo?.cuesOn(d.boxes) ?? const {},
    wordOverlay: overlay,
    hiddenPlace: place,
  );
}

/// One picture of a page, as raw RGBA.
class PageShot {
  PageShot(this.bytes, this.width, this.height, this.ratio, this.toScreen);

  final ByteData bytes;
  final int width;
  final int height;

  /// Pixels of the picture to one logical one.
  final double ratio;

  /// A box in edition units to picture pixels.
  final Rect Function(Rect box) toScreen;
}

Widget _pageWidget(MushafEdition e, int page, PageInteraction x) => switch (e) {
  MushafEdition.madina1405 => OldMushafPage(page: page, interaction: x),
  MushafEdition.shamarly => ShamarlyMushafPage(page: page, interaction: x),
  _ => MushafPage(key: ValueKey('${e.name}/$page'), page: page, interaction: x),
};

final _places = <String, Rect Function(Rect)>{};

/// The page last drawn.
String? _shown;

/// Draws [page] in [mode] at [size] (logical), with [ratio] pixels each;
/// [shift] moves it that much on the picture.
Future<PageShot> shootHidden(
  WidgetTester tester,
  ProviderContainer container,
  int page,
  HideMode mode,
  HiddenPageData data, {
  required Size size,
  double ratio = 1,
  PageFill? fill = PageFill.lines,
  ThemeModeId theme = ThemeModeId.light,
  String style = 'zakhrafa',
  MemorizeSession? memo,
  HiddenPlace hiddenPlace = HiddenPlace.blank,
  Offset shift = Offset.zero,
  Duration patience = const Duration(minutes: 1),
}) async {
  final edition = container.read(editionProvider);
  final look = tasmeeTheme(container, mode: theme, style: style);
  final t = look.extension<TibyanTokens>()!.colors;
  Rect Function(Rect)? toScreen;
  final boundary = GlobalKey();
  final interaction = hiddenInteraction(
    mode,
    data,
    fill: fill,
    memo: memo,
    place: hiddenPlace,
    overlay: (_, f) => toScreen = f,
  );
  final Widget body;
  if (mode == HideMode.tasmee) {
    final words = [
      for (final (i, (s, a, w)) in data.boxes.keys.indexed)
        ExpectedWord(
          index: i,
          verseId: 0,
          surah: s,
          ayah: a,
          word: w,
          page: page,
          display: '',
          matching: '',
          isLastInVerse: false,
        ),
    ];
    body = TasmeePage(
      page: page,
      words: words,
      state: TasmeePageState(statusOf: (_) => WordStatus.hidden),
    );
  } else {
    body = ColoredBox(
      color: t.bg,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          6 + shift.dx,
          4 + shift.dy,
          6 - shift.dx,
          4 - shift.dy,
        ),
        child: _pageWidget(edition, page, interaction),
      ),
    );
  }
  tester.view.devicePixelRatio = ratio;
  tester.view.physicalSize = size * ratio;
  addTearDown(tester.view.reset);
  // Another page is not drawn over the one before it.
  final shown = '${edition.name}/$page/${mode == HideMode.tasmee}';
  if (_shown != shown) await tester.pumpWidget(const SizedBox());
  _shown = shown;
  await tester.pumpWidget(
    tasmeeApp(container, body, theme: look, boundary: boundary),
  );
  // Until the page is loaded (a bare ground stands in its place until then)
  // and still: its words' boxes in, and its ink, read on another isolate.
  final clock = Stopwatch()..start();
  for (var after = 0; after < 4;) {
    if (clock.elapsed > patience) {
      fail('${edition.name} page $page, ${mode.name}: never drawn');
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 8)),
    );
    await tester.pump(const Duration(milliseconds: 20));
    final ready =
        find.byType(FasilTextBlock).evaluate().isNotEmpty &&
        (mode == HideMode.tasmee || toScreen != null) &&
        (mode == HideMode.none ||
            container.read(pageWordBoxesProvider(page)).hasValue);
    after = ready && debugInkReads == 0 ? after + 1 : 0;
  }
  final object =
      boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  late int w, h;
  final bytes = (await tester.runAsync(() async {
    final image = await object.toImage(pixelRatio: ratio);
    w = image.width;
    h = image.height;
    final d = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return d!;
  }))!;
  // A tasmee draws no overlay before its first word: its page lies as the
  // same page did in focus mode's lines layout.
  final place = '${edition.name}/$page/$size';
  if (toScreen case final f? when fill == PageFill.lines) {
    _places[place] = f;
  }
  final f = toScreen ?? _places[place];
  return PageShot(bytes, w, h, ratio, (r) {
    if (f == null) return Rect.zero;
    final s = f(r).shift(const Offset(6, 4) + shift);
    return Rect.fromLTRB(
      s.left * ratio,
      s.top * ratio,
      s.right * ratio,
      s.bottom * ratio,
    );
  });
}

/// The words that [whole], the page with nothing hidden, does not show: on a
/// page that was not drawn, nothing would be left of them when hidden.
List<InkUnit> undrawn(PageShot whole, HiddenPageData data) {
  final ink = debugLastInk!;
  // Of each its biggest letter; not the thin line over a sajda's words, wider
  // than any and pale once scaled.
  double area(InkPart p) => p.bounds.width * p.bounds.height;
  final biggest = <int, InkPart>{};
  for (final p in ink.parts) {
    if (p.unit < 0) continue;
    final b = biggest[p.unit];
    if (b == null || area(b) < area(p)) {
      biggest[p.unit] = p;
    }
  }
  final r0 = whole.bytes.getUint8(0),
      g0 = whole.bytes.getUint8(1),
      b0 = whole.bytes.getUint8(2);
  bool dark(InkPart p) {
    final r = data.drawnAt(whole, p.line, p.bounds);
    for (var y = math.max(0, r.top.floor()); y < r.bottom; y++) {
      for (var x = math.max(0, r.left.floor()); x < r.right; x++) {
        if (x >= whole.width || y >= whole.height) continue;
        if (_distance(whole, (y * whole.width + x) * 4, r0, g0, b0) > 200) {
          return true;
        }
      }
    }
    return false;
  }

  return [
    for (final (i, u) in ink.units.indexed)
      if (biggest[i] case final p? when !dark(p)) u,
  ];
}

/// Whether every verse-end marker of [shot] is drawn.
bool markerInk(PageShot shot, HiddenPageData data) {
  if (data.markers.isEmpty) return false;
  int at(int x, int y) => (y * shot.width + x) * 4;
  final r0 = shot.bytes.getUint8(0),
      g0 = shot.bytes.getUint8(1),
      b0 = shot.bytes.getUint8(2);
  return data.markers.every(
    (marker) => data.lines.linesOfMarker(marker.center).any((line) {
      final m = data.drawnAt(shot, line, marker);
      var n = 0;
      for (var y = m.top.ceil(); y < m.bottom && y < shot.height; y++) {
        for (var x = m.left.ceil(); x < m.right && x < shot.width; x++) {
          if (_distance(shot, at(x, y), r0, g0, b0) > 200) n++;
        }
      }
      return n > 20;
    }),
  );
}

/// The pieces of the page's ink that the app keeps as a header's or a
/// basmala's though they are not of one: neither on the lines of one, nor
/// (its name, or a kasra, that reaches past a cut) next to such a piece, as
/// near as an eighth of a line; nor of an opening page's frame.
List<InkPart> keptInText(HiddenPageData data) {
  final lines = data.lines;
  final reach = (lines.bottoms.last - lines.tops.first) / lines.tops.length / 8;
  final header = <Rect>[];
  var rest = <InkPart>[];
  // The words of an opening page, and what can be theirs beside them.
  final words = data.boxes.values
      .expand((r) => r)
      .followedBy(data.markers)
      .fold<Rect?>(null, (a, r) => a?.expandToInclude(r) ?? r)
      ?.inflate(reach);
  for (final p in debugLastInk!.parts) {
    if (p.unit != InkPart.fixed) continue;
    // The frame of an opening page, beside its words.
    if (lines.whole &&
        words != null &&
        (p.bounds.right < words.left || p.bounds.left > words.right)) {
      continue;
    }
    // The quarter mark in the margin, a line along the page's edge.
    if (data.width case final w? when atSide(p.bounds, w)) continue;
    // Beyond the page's edge, where nothing is drawn (Warsh, page 300).
    if (p.bounds.right < -20) continue;
    // A marker's number, printed with the text.
    if (data.markers.any((m) => m.contains(p.bounds.center))) continue;
    data.atHeader(p.bounds) ? header.add(p.bounds) : rest.add(p);
  }
  for (var more = true; more;) {
    final next = [
      for (final p in rest)
        if (header.any((r) => r.overlaps(p.bounds.inflate(reach)))) p,
    ];
    more = next.isNotEmpty;
    header.addAll([for (final p in next) p.bounds]);
    rest = [
      for (final p in rest)
        if (!next.contains(p)) p,
    ];
  }
  return rest;
}

/// How far a pixel must be from the ground to count.
const inkThreshold = 36;

int _distance(PageShot s, int i, int r, int g, int b) =>
    (s.bytes.getUint8(i) - r).abs() +
    (s.bytes.getUint8(i + 1) - g).abs() +
    (s.bytes.getUint8(i + 2) - b).abs();

/// Those of the first words in [cues] of which more than three quarters are
/// in their cue, by the boxes of their ink. It does not ask the app which ink
/// is a letter: all counts that is a tenth of a line high. No word is let
/// pass: of one joined shape, or of one letter, the cue shows a part too.
List<int> wholeCues(PageInk ink, InkLines lines, Map<int, CueInk> cues) {
  final out = <int>[];
  for (final MapEntry(key: i, value: cue) in cues.entries) {
    var all = 0.0, seen = 0.0;
    for (final p in ink.parts) {
      final b = p.bounds;
      if (p.unit != i || b.height < lines.height * 0.1) continue;
      all += b.width * b.height;
      seen += cue.shownOf(p) * b.width * b.height;
    }
    if (all > 0 && seen > all * 0.75) out.add(i);
  }
  return out;
}

/// The first words whose cue in [cues] shows more than its first piece: a
/// second letter or a part of one (a sliver), or a part of a mark. By the
/// boxes, not by the app's letters: one is as big as a quarter of a line, and
/// no low or straight slanting stroke (a vowel, long on the opening pages). A
/// second one reaches down beside the first: what ends above its middle, or
/// stands on it, is a madda or a small alif over it (Shamarly, pages 347 and
/// 354). What lies in
/// the box of the first piece (the hole of a letter, a dot in its bowl) is let
/// pass.
List<int> sliverCues(PageInk ink, InkLines lines, Map<int, CueInk> cues) {
  final high = lines.height;
  final out = <int>[];
  for (final MapEntry(key: i, value: cue) in cues.entries) {
    bool letter(InkPart p) {
      final b = p.bounds;
      return b.longestSide >= high / 4 &&
          !(b.height < high * 0.2 && b.width > b.height * 1.15) &&
          !isLowStroke(p, high);
    }

    final seen = [
      for (final p in ink.parts)
        if (p.unit == i &&
            !lines.isOverline(p.bounds) &&
            p.bounds.longestSide >= 0.2 &&
            cue.shownOf(p) > 0)
          p,
    ];
    if (seen.isEmpty) continue;
    final letters = [
      for (final p in seen)
        if (letter(p)) p,
    ];
    bool over(Rect b, Rect first) =>
        b.bottom <= first.center.dy ||
        b.left >= first.left &&
            b.right <= first.right &&
            b.bottom <= first.bottom - high * 0.1;
    // Of «يَٰٓأَيُّهَا» the small alif is not the first letter.
    final bodies = [
      for (final p in letters)
        if (!letters.any((q) => q != p && over(p.bounds, q.bounds))) p,
    ];
    final first = (bodies.isEmpty ? seen : bodies).reduce(
      (a, b) => a.bounds.center.dx >= b.bounds.center.dx ? a : b,
    );
    final box = first.bounds.inflate(high * 0.01);
    if (seen.any(
      (p) =>
          p != first &&
          !(box.contains(p.bounds.topLeft) &&
              box.contains(p.bounds.bottomRight)) &&
          (letter(p) && !over(p.bounds, box) || cue.shownOf(p) < 1),
    )) {
      out.add(i);
    }
  }
  return out;
}

extension on CueInk {
  /// How much of [p] stays, across.
  double shownOf(InkPart p) {
    if (whole.contains(p)) return 1;
    if (!cut.contains(p)) return 0;
    final b = p.bounds;
    return ((b.right - math.max(b.left, edge)) / b.width).clamp(0, 1);
  }
}

/// A page as [memo] hides it (null: all of it) against what must be on it,
/// piece of ink by piece of ink: [left], ink of [shot] that is none of the
/// kept pieces'; [lost], ink of the kept ones that [whole] has and [shot]
/// not; [noCue], the first words with no letter, or a hair of one, in the cue
/// left of them;
/// [wholeCue], those that the cue shows (nearly) all of; [sliver], those of
/// whose next letter, or of a mark, it shows a part.
Future<
  ({
    int left,
    int lost,
    Rect? leftAt,
    Rect? lostAt,
    int noCue,
    int wholeCue,
    int sliver,
  })
>
exactly(
  WidgetTester tester,
  PageShot whole,
  PageShot shot,
  HiddenPageData data, {
  MemorizeSession? memo,
}) async {
  final ink = debugLastInk!, lines = data.lines;
  final w = shot.width, h = shot.height;
  final hidden = memo?.hiddenOn(data.boxes);
  final verses = memo?.wholeVersesOn(data.verses, data.boxes);
  final cueWords = memo?.cuesOn(data.boxes) ?? const <MemoWord>{};
  final cues = <int, CueInk>{
    for (final (i, u) in ink.units.indexed)
      if (cueWords.contains((u.surah, u.ayah, u.word)))
        i: HiddenWordsMask.cueInk(i, u, lines, ink),
  };
  bool kept(InkPart p) {
    if (p.unit < 0) return true;
    final u = ink.units[p.unit];
    return hidden != null &&
        (u.word != 0
            ? !hidden.contains((u.surah, u.ayah, u.word)) ||
                  (cues[p.unit]?.shownOf(p) ?? 0) > 0
            : !verses!.contains((surah: u.surah, ayah: u.ayah)));
  }

  Path shape(InkPart p) {
    final runs = p.runs;
    if (runs == null) return p.contour!.toPath();
    final path = Path();
    for (var i = 0; i < runs.length; i += 4) {
      path.addRect(
        Rect.fromLTRB(runs[i], runs[i + 1], runs[i + 2], runs[i + 3]),
      );
    }
    return path;
  }

  // A word's outlines on a line together: the holes of its letters are
  // outlines too, that turn the other way.
  final together = <(int, int), (Rect, Path)>{};
  void add(int line, int unit, Rect b, Path path) {
    final (all, to) = together[(line, unit)] ?? (b, Path());
    together[(line, unit)] = (
      all.expandToInclude(b),
      to..addPath(path, Offset.zero),
    );
  }

  // Of a letter that begins in the cue and goes on past it, the part in it.
  final cut = <(int, Rect, Path, Rect)>[];
  // Whether nothing of the unit is hidden, not even past its cue.
  bool shownWhole(int i) {
    final u = ink.units[i];
    return hidden != null &&
        (u.word != 0
            ? !hidden.contains((u.surah, u.ayah, u.word))
            : !verses!.contains((surah: u.surah, ayah: u.ayah)));
  }

  for (final p in ink.parts) {
    // The line over a prostration stays over the words shown whole only.
    if (p.unit >= 0 && lines.isOverline(p.bounds)) {
      for (final (stays, share) in HiddenWordsMask.overline(
        p,
        lines,
        ink,
        shownWhole,
      )) {
        if (stays) cut.add((p.line, p.bounds, shape(p), share));
      }
      continue;
    }
    if (!kept(p)) continue;
    final cue = cues[p.unit];
    if (cue == null || cue.whole.contains(p)) {
      add(p.line, p.unit, p.bounds, shape(p));
    } else {
      cut.add((
        p.line,
        p.bounds,
        shape(p),
        Rect.fromLTRB(cue.edge, -5000, 5000, 5000),
      ));
    }
  }
  // No letter at all, or no more of the first than a hair: a twentieth of a
  // line, and not all of it (an alif can be as thin).
  final bare = cues.entries.where((e) {
    final first = ink.cues[e.key]?.letter.first;
    if (first == null) return true;
    final seen = e.value.shownOf(first) * first.bounds.width;
    return seen < lines.height * 0.05 && seen < first.bounds.width * 0.9;
  }).length;
  final parts = [
    for (final MapEntry(key: (line, _), value: (b, path)) in together.entries)
      (line, b, path, null),
    for (final (bounds, path) in data.markerShapes)
      (lines.lineOfMark(bounds), bounds, path, null),
    ...cut,
  ];
  // Red: where kept ink may be, with its rim; green: where it must be.
  final bytes = (await tester.runAsync(() async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final may = Paint()
      ..color = const Color(0xFFFF0000)
      ..blendMode = BlendMode.plus;
    final rim = Paint()
      ..color = const Color(0xFFFF0000)
      ..blendMode = BlendMode.plus
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    final must = Paint()
      ..color = const Color(0xFF00FF00)
      ..blendMode = BlendMode.plus;
    for (final (own, b, path, share) in parts) {
      void at(int line, {Rect? clip}) {
        final to = data.drawnAt(shot, line, b);
        if (b.width <= 0 || b.height <= 0) return;
        canvas.save();
        if (clip != null) {
          canvas.clipRect(data.drawnAt(shot, line, clip).inflate(1));
        }
        // Of a letter cut at the cue's edge, or a line between two words; the
        // pixel that the edge runs through is half drawn.
        double x(double at) => to.left + (at - b.left) * to.width / b.width;
        final edge = share == null
            ? null
            : (x(math.max(share.left, -5e3)), x(math.min(share.right, 5e3)));
        if (edge case (final l, final r)) {
          canvas.clipRect(Rect.fromLTRB(l - 1, -1, r + 1, h + 1.0));
        }
        canvas
          ..translate(to.left, to.top)
          ..scale(to.width / b.width, to.height / b.height)
          ..translate(-b.left, -b.top)
          ..drawPath(path, may)
          ..drawPath(path, rim..strokeWidth = 2.6 * b.height / to.height)
          // The engine leaves a pixel out of a stroke here and there.
          ..drawPath(path, rim..strokeWidth = 1.3 * b.height / to.height);
        if (clip == null) {
          if (edge case (final l, final r)) {
            double back(double at) =>
                b.left + (at - to.left) * b.width / to.width;
            canvas.clipRect(
              Rect.fromLTRB(back(l + 1), -5000, back(r - 1), 5000),
            );
          }
          canvas.drawPath(path, must);
        }
        canvas.restore();
      }

      at(own);
      if (lines.whole) continue;
      // One cut between two lines is drawn in part on each; and as a scan is
      // smoothed when scaled, one a pixel from the cut too.
      final pixel = b.height / data.drawnAt(shot, own, b).height;
      final reach = b.inflate(math.max(0.6, pixel));
      for (var j = 0; j < lines.tops.length; j++) {
        if (j == own) continue;
        final band = Rect.fromLTRB(-50, lines.tops[j], 2e3, lines.bottoms[j]);
        for (final r in [
          band,
          for (final (line, r) in lines.overflow)
            if (line == j) r.inflate(0.6),
        ]) {
          if (r.overlaps(reach)) at(j, clip: r.inflate(0.4));
        }
      }
    }
    final picture = recorder.endRecording();
    final image = await picture.toImage(w, h);
    final d = await image.toByteData();
    image.dispose();
    picture.dispose();
    return d!;
  }))!;
  final r0 = shot.bytes.getUint8(0),
      g0 = shot.bytes.getUint8(1),
      b0 = shot.bytes.getUint8(2);
  var left = 0, lost = 0;
  Rect? leftAt, lostAt;
  Rect near(int i) => Rect.fromCenter(
    center: Offset((i % w).toDouble(), (i ~/ w).toDouble()),
    width: 160,
    height: 120,
  );
  for (var i = 0; i < w * h; i++) {
    final d = _distance(shot, i * 4, r0, g0, b0);
    if (bytes.getUint8(i * 4) == 0) {
      if (d < inkThreshold) continue;
      left++;
      leftAt ??= near(i);
    } else if (bytes.getUint8(i * 4 + 1) > 250) {
      // Wholly inside the outline, dark on the whole page, and not here.
      if (_distance(whole, i * 4, r0, g0, b0) > 330 && d < 200) {
        lost++;
        lostAt ??= near(i);
      }
    }
  }
  return (
    left: left,
    lost: lost,
    leftAt: leftAt,
    lostAt: lostAt,
    noCue: bare,
    wholeCue: wholeCues(ink, lines, cues).length,
    sliver: sliverCues(ink, lines, cues).length,
  );
}
