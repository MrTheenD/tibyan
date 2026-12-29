import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/core/downloads/background_downloads.dart';
import 'package:tibyan/core/ui/look_kit.dart';
import 'package:tibyan/features/adhkar/adhkar_providers.dart'
    show adhkarSettingsKey;
import 'package:tibyan/features/adhkar/domain/adhkar_settings.dart';
import 'package:tibyan/features/adhkar/presentation/adhkar_settings_screen.dart';
import 'package:tibyan/features/prayer/data/adhan_catalog.dart';
import 'package:tibyan/features/prayer/data/adhan_downloads.dart';
import 'package:tibyan/features/prayer/domain/prayer_settings.dart';
import 'package:tibyan/features/prayer/prayer_providers.dart';
import 'package:tibyan/features/prayer/presentation/salawat_reminder_screen.dart';
import 'package:tibyan/features/prayer/services/prayer_native.dart';
import 'package:tibyan/features/prayer/services/prayer_runtime.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import '../downloads/background_downloads_test.dart' show FakeDownloader;
import '../tasmee/tasmee_test_env.dart';

class _Native extends PrayerNative {
  _Native(this._progress);

  ({int pos, int dur})? _progress;

  @override
  Future<({int pos, int dur})?> playbackProgress() async => _progress;

  @override
  Future<bool?> toggleMute() async => false;

  @override
  Future<void> stop() async {
    playing.value = false;
  }
}

void _installFashni(Directory support) {
  final dir = Directory('${support.path}/adhan/dhikr_fashni')
    ..createSync(recursive: true);
  for (final f in adhanFilesFor(apple: false)) {
    File('${dir.path}/$f').writeAsBytesSync([0]);
  }
}

/// Not a test: renders the salawat reminder screen and the adhkar settings
/// salawat card into RENDER_SALAWAT_OUT (default build/salawat_render/).
/// Runs only with RENDER_SALAWAT=1.
void main() {
  final run = Platform.environment['RENDER_SALAWAT'] == '1';
  final outPath =
      Platform.environment['RENDER_SALAWAT_OUT'] ?? 'build/salawat_render';
  late TasmeeTestData data;
  setUpAll(() {
    tzdata.initializeTimeZones();
    if (run) data = TasmeeTestData.open();
  });
  tearDownAll(() {
    if (run) data.close();
  });

  Future<void> loadFonts(WidgetTester tester) => tester.runAsync(() async {
    final manifest = jsonDecode(
      await rootBundle.loadString('FontManifest.json'),
    ) as List<dynamic>;
    for (final f in manifest.cast<Map<String, dynamic>>()) {
      final loader = FontLoader(f['family'] as String);
      for (final a in (f['fonts'] as List).cast<Map<String, dynamic>>()) {
        loader.addFont(rootBundle.load(Uri.decodeFull(a['asset'] as String)));
      }
      await loader.load();
    }
  });

  Future<void> shot(
    WidgetTester tester,
    String name,
    Widget screen, {
    required Size size,
    required ProviderContainer container,
    ({int pos, int dur})? progress,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    await tester.pumpWidget(
      tasmeeApp(
        container,
        LookTheme(child: screen),
        theme: tasmeeTheme(container),
        boundary: key,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    final object =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final bytes = await tester.runAsync(() async {
      final image = await object.toImage(pixelRatio: 2);
      final d = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      return d!.buffer.asUint8List();
    });
    Directory(outPath).createSync(recursive: true);
    File('$outPath/$name.png').writeAsBytesSync(bytes!);
    await tester.pumpWidget(const SizedBox());
  }

  testWidgets('render: salawat reminder and its settings', (tester) async {
    await loadFonts(tester);
    final tmp = Directory.systemTemp.createTempSync('salawat-render');
    addTearDown(() => tmp.deleteSync(recursive: true));
    _installFashni(tmp);
    final downloads = BackgroundDownloads(downloader: FakeDownloader());
    final adhan = AdhanDownloads(
      downloads: downloads,
      supportDir: () async => tmp,
      apple: false,
      fetchBytes: (_) async => [0xff, 0xd8, 0xff, 0xd9],
      fetchText: (_) async =>
          '${'a' * 64}  fashni/short.m4a\n'
          '${'b' * 64}  fashni/photo.jpg\n',
    );
    await tester.runAsync(() => adhan.refresh());
    final container = await tasmeeContainer(
      tester,
      data,
      prefs: {
        prayerSettingsKey: const PrayerSettings(
          salawatReciter: 'dhikr_fashni',
        ).encode(),
        adhkarSettingsKey: const AdhkarSettings(
          salawatOn: true,
          salawatEvery: 15,
          salawatUnit: RepeatUnit.minutes,
        ).encode(),
        'settings.language': 'ar',
      },
      overrides: [
        backgroundDownloadsProvider.overrideWithValue(downloads),
        adhanDownloadsProvider.overrideWithValue(adhan),
        prayerNativeProvider.overrideWithValue(
          _Native((pos: 24000, dur: 39000))..playing.value = true,
        ),
      ],
    );
    // The design is 841x1870 (ratio .4497); a 390-wide phone is 390x867.
    await shot(
      tester,
      'salawat-reminder',
      const SalawatReminderScreen(),
      size: const Size(390, 867),
      container: container,
    );
    await shot(
      tester,
      'salawat-settings',
      const Scaffold(body: AdhkarSettingsScreen(embedded: true, salawat: true)),
      size: const Size(390, 760),
      container: container,
    );
  }, skip: !run);
}
