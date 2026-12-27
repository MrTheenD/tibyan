import 'dart:convert';
import 'dart:io';

import 'package:background_downloader/background_downloader.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:tibyan/core/downloads/background_downloads.dart';
import 'package:tibyan/core/ui/look_kit.dart';
import 'package:tibyan/features/prayer/data/adhan_catalog.dart';
import 'package:tibyan/features/prayer/data/adhan_downloads.dart';
import 'package:tibyan/features/prayer/domain/prayer_settings.dart';
import 'package:tibyan/features/prayer/presentation/adhan_library_screen.dart';
import 'package:tibyan/features/prayer/presentation/adhan_preview_button.dart';
import 'package:tibyan/features/prayer/prayer_providers.dart';
import 'package:tibyan/features/prayer/services/prayer_native.dart';
import 'package:tibyan/features/prayer/services/prayer_runtime.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import '../../downloads/background_downloads_test.dart' show FakeDownloader;
import '../../tasmee/tasmee_test_env.dart';
import 'prayer_calc_test.dart' show cairo;
import 'salawat_adhan_test.dart' show fakeM4a;
import '../../support/meta_finders.dart';

/// «له أذان فجر» in the adhan library, its preview, and the adhan the app
/// itself plays at Fajr.
void main() {
  late TasmeeTestData data;
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    // The app's own fonts: the test font's square letters are far wider.
    final fonts = jsonDecode(await rootBundle.loadString('FontManifest.json'));
    for (final f in (fonts as List).cast<Map<String, dynamic>>()) {
      final loader = FontLoader(f['family'] as String);
      for (final a in (f['fonts'] as List).cast<Map<String, dynamic>>()) {
        loader.addFont(rootBundle.load(Uri.decodeFull(a['asset'] as String)));
      }
      await loader.load();
    }
    tzdata.initializeTimeZones();
    data = TasmeeTestData.open();
  });
  tearDownAll(() => data.close());

  final server = {
    for (final (i, f) in [
      'full.m4a',
      'short.m4a',
      'photo.jpg',
      'fajr_full.m4a',
      'fajr_short.m4a',
    ].indexed)
      'ali_mahmoud/$f': fakeM4a(scale: 1, length: i + 1),
  };
  const slug = 'ali_mahmoud';
  final mark = find.byKey(const ValueKey('adhan-fajr-$slug'));
  final play = find.byKey(const ValueKey('adhan-fajr-play-$slug'));

  Future<(ProviderContainer, FakeDownloader, _FakeNative, Directory)> open(
    WidgetTester tester, {
    Set<String>? fajr = const {slug},
    Size size = const Size(390, 1750),
    double textScale = 1,
    String lang = 'ar',
    PrayerSettings settings = const PrayerSettings(
      enabled: true,
      place: cairo,
      muezzin: slug,
    ),
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final tmp = Directory.systemTemp.createTempSync('fajr-ui');
    addTearDown(() => tmp.deleteSync(recursive: true));
    addTearDown(() => adhanPreviewing.value = null);
    final fake = FakeDownloader();
    final downloads = BackgroundDownloads(downloader: fake);
    final native = _FakeNative();
    final adhan = AdhanDownloads(
      downloads: downloads,
      supportDir: () async => tmp,
      apple: false,
      fajrSlugs: fajr,
      fetchBytes: (_) async => [0xff, 0xd8, 0xff, 0xd9],
      fetchText: (_) async => [
        for (final e in server.entries) '${sha256.convert(e.value)}  ${e.key}',
      ].join('\n'),
    );
    final container = await tasmeeContainer(
      tester,
      data,
      prefs: {prayerSettingsKey: settings.encode()},
      overrides: [
        backgroundDownloadsProvider.overrideWithValue(downloads),
        adhanDownloadsProvider.overrideWithValue(adhan),
        prayerNativeProvider.overrideWithValue(native),
      ],
    );
    await tester.runAsync(downloads.start);
    await tester.pumpWidget(
      tasmeeApp(
        container,
        const LookTheme(child: AdhanLibraryScreen()),
        theme: tasmeeTheme(container),
        lang: lang,
      ),
    );
    await settle(tester);
    return (container, fake, native, tmp);
  }

  /// The queued files arrive as the server has them.
  Future<void> arrive(
    WidgetTester tester,
    FakeDownloader fake,
    Directory tmp,
  ) async {
    await tester.runAsync(() async {
      for (final t in [...fake.enqueued]) {
        final f = File(p.join(tmp.path, AdhanDownloads.folder, t.filename));
        await f.parent.create(recursive: true);
        await f.writeAsBytes(server['$slug/${p.basename(t.url)}']!);
        fake.send(TaskStatusUpdate(t, TaskStatus.complete));
        await Future<void>.delayed(const Duration(milliseconds: 40));
      }
    });
    fake.enqueued.clear();
    await settle(tester);
  }

  testWidgets('only a muezzin with a Fajr recording is marked', (tester) async {
    await open(tester);
    expect(find.text('له أذان فجر'), findsOneWidget);
    expect(mark, findsOneWidget);
    expect(find.byTooltip('معاينة أذان الفجر بصوت علي محمود'), findsOneWidget);
    expect(tester.getSize(play).shortestSide, greaterThanOrEqualTo(48));
  });

  testWidgets('the catalogue as shipped marks its five, each on his row', (
    tester,
  ) async {
    await open(tester, fajr: null, size: const Size(390, 4000));
    expect(find.text('له أذان فجر'), findsNWidgets(5));
    for (final m in muezzins) {
      expect(
        find.byKey(ValueKey('adhan-fajr-play-${m.slug}')),
        m.hasFajr ? findsOneWidget : findsNothing,
      );
    }
  });

  testWidgets('its preview downloads him, then plays the Fajr recording; the '
      'usual preview plays the usual one', (tester) async {
    final (container, fake, native, tmp) = await open(tester);
    await tester.tap(play);
    await settle(tester);
    expect(fake.enqueued.map((t) => p.basename(t.url)), [
      'full.m4a',
      'short.m4a',
      'photo.jpg',
      'fajr_full.m4a',
      'fajr_short.m4a',
    ]);
    expect(fake.enqueued.map((t) => t.group).toSet(), {
      AdhanDownloads.kQuietGroup,
    });
    expect(native.played, isEmpty);
    await arrive(tester, fake, tmp);
    expect(native.played.single.single, endsWith('$slug/fajr_full.m4a'));
    expect(native.previews.single, isTrue);
    Finder stopIn(Finder of) => find.descendant(
      of: of,
      matching: find.byWidgetPredicate(
        (w) =>
            w is Icon &&
            (w.icon == Icons.stop || w.icon == Icons.stop_circle_outlined),
      ),
    );
    final usual = find.byKey(const ValueKey('adhan-play-$slug'));
    expect(stopIn(play), findsOneWidget);
    expect(stopIn(usual), findsNothing);
    // The usual preview takes over, and only it shows «stop».
    await tester.tap(usual);
    await settle(tester);
    expect(native.played.last.single, endsWith('$slug/full.m4a'));
    expect(stopIn(usual), findsOneWidget);
    expect(stopIn(play), findsNothing);
    await tester.tap(play);
    await settle(tester);
    expect(native.played.last.single, endsWith('$slug/fajr_full.m4a'));
    expect(stopIn(usual), findsNothing);
    expect(stopIn(play), findsOneWidget);
    // Leaving the library stops it.
    await tester.pumpWidget(const SizedBox());
    expect(native.playing.value, isFalse);
    expect(container.read(adhanDownloadsProvider).isFajrReady(slug), isTrue);
  });

  testWidgets('already downloaded without it: only the Fajr files come', (
    tester,
  ) async {
    final (container, fake, native, tmp) = await open(tester);
    final adhan = container.read(adhanDownloadsProvider);
    await tester.runAsync(() async {
      for (final f in adhan.filesOf(slug)) {
        final file = await adhan.fileOf(slug, f);
        await file.parent.create(recursive: true);
        // Not what the server has now: even so it is left alone.
        await file.writeAsBytes([...server['$slug/$f']!, 1]);
      }
      await adhan.refresh();
    });
    await settle(tester);
    expect(findMetaContaining('محمّل · '), findsOneWidget);
    await tester.tap(play);
    await settle(tester);
    expect(fake.enqueued.map((t) => p.basename(t.url)), [
      'fajr_full.m4a',
      'fajr_short.m4a',
    ]);
    expect(native.played, isEmpty);
    await arrive(tester, fake, tmp);
    expect(native.played.single.single, endsWith('$slug/fajr_full.m4a'));
  });

  testWidgets('the adhan the app plays itself: the Fajr one at Fajr only', (
    tester,
  ) async {
    final (container, fake, native, tmp) = await open(tester);
    await tester.runAsync(
      () => container.read(adhanDownloadsProvider).download(slug),
    );
    await arrive(tester, fake, tmp);
    final runtime = PrayerRuntime(container);
    addTearDown(runtime.dispose);
    Future<String> heard(PrayerKind prayer, {bool general = false}) async {
      await tester.runAsync(() => runtime.playAdhan(prayer, general: general));
      return p.basename(native.played.last.single);
    }

    expect(await heard(PrayerKind.fajr), 'fajr_full.m4a');
    expect(native.parts.last!.single.slug, slug);
    for (final prayer in [
      PrayerKind.dhuhr,
      PrayerKind.asr,
      PrayerKind.maghrib,
      PrayerKind.isha,
    ]) {
      expect(await heard(prayer), 'full.m4a');
    }
    // The settings' volume preview: the general adhan.
    expect(await heard(PrayerKind.maghrib, general: true), 'full.m4a');
  });

  for (final (name, size, scale, lang) in [
    ('a small phone at 200% text', const Size(360, 2600), 2.0, 'ar'),
    ('a phone in English', const Size(390, 1750), 1.0, 'en'),
    ('a laptop', const Size(1440, 900), 1.0, 'ar'),
  ]) {
    testWidgets('the marked row fits: $name', (tester) async {
      await open(tester, size: size, textScale: scale, lang: lang);
      expect(tester.takeException(), isNull);
      expect(mark, findsOneWidget);
      expect(
        find.text(lang == 'ar' ? 'له أذان فجر' : 'Has a Fajr adhan'),
        findsOneWidget,
      );
    });
  }
}

class _FakeNative extends PrayerNative {
  final played = <List<String>>[];
  final previews = <bool>[];
  final parts = <List<AdhanPart>?>[];

  @override
  Future<void> play(
    List<String> files, {
    required String title,
    String body = '',
    String payload = '',
    bool preview = false,
    double volume = 0.7,
    bool quiet = false,
    List<AdhanPart>? parts,
  }) async {
    played.add(files);
    previews.add(preview);
    this.parts.add(parts);
    playing.value = true;
  }

  @override
  Future<void> stop() async {
    stoppedAt = DateTime.now();
    playing.value = false;
  }
}
