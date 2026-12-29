import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/core/downloads/background_downloads.dart';
import 'package:tibyan/core/ui/look_kit.dart';
import 'package:tibyan/features/adhkar/adhkar_providers.dart'
    show adhkarSettingsKey;
import 'package:tibyan/features/adhkar/domain/adhkar_settings.dart';
import 'package:tibyan/features/adhkar/presentation/adhkar_settings_screen.dart';
import 'package:tibyan/features/adhkar/services/adhkar_reminders.dart'
    show adhkarLinkLocation, salawatPayload;
import 'package:tibyan/features/prayer/data/adhan_catalog.dart';
import 'package:tibyan/features/prayer/data/adhan_downloads.dart';
import 'package:tibyan/features/prayer/domain/prayer_settings.dart';
import 'package:tibyan/features/prayer/prayer_providers.dart';
import 'package:tibyan/features/prayer/presentation/salawat_reminder_screen.dart';
import 'package:tibyan/features/prayer/services/prayer_native.dart';
import 'package:tibyan/features/prayer/services/prayer_runtime.dart';
import 'package:tibyan/l10n/app_localizations.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import '../../downloads/background_downloads_test.dart' show FakeDownloader;
import '../../tasmee/tasmee_test_env.dart';

class _Native extends PrayerNative {
  _Native(this._progress);

  ({int pos, int dur})? _progress;
  int muteToggles = 0;
  bool stopped = false;
  final played = <List<String>>[];

  void setProgress(({int pos, int dur})? p) => _progress = p;

  @override
  Future<({int pos, int dur})?> playbackProgress() async => _progress;

  @override
  Future<bool?> toggleMute() async {
    muteToggles++;
    final now = !muted.value;
    muted.value = now;
    return now;
  }

  @override
  Future<void> stop() async {
    stopped = true;
    playing.value = false;
  }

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
    playing.value = true;
  }
}

void _installFashni(Directory support) {
  // The device folder keeps the `dhikr_` prefix (the server folder does not).
  final dir = Directory('${support.path}/adhan/dhikr_fashni')
    ..createSync(recursive: true);
  for (final f in adhanFilesFor(apple: false)) {
    File('${dir.path}/$f').writeAsBytesSync([0]);
  }
}

void main() {
  late TasmeeTestData data;
  setUpAll(() {
    tzdata.initializeTimeZones();
    data = TasmeeTestData.open();
  });
  tearDownAll(() => data.close());

  Future<(ProviderContainer, _Native)> open(
    WidgetTester tester, {
    String reciter = 'dhikr_fashni',
    String lang = 'ar',
    double width = 390,
    double textScale = 1,
    ({int pos, int dur})? progress,
    bool playing = true,
  }) async {
    tester.view
      ..physicalSize = Size(width, 1600)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final tmp = Directory.systemTemp.createTempSync('salawat-ui');
    addTearDown(() => tmp.deleteSync(recursive: true));
    // Fashni's clip on the device, so the screen's «play» finds it.
    if (reciter == 'dhikr_fashni') _installFashni(tmp);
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
    final native = _Native(progress)..playing.value = playing;
    final s = PrayerSettings(salawatReciter: reciter);
    final container = await tasmeeContainer(
      tester,
      data,
      prefs: {prayerSettingsKey: s.encode(), 'settings.language': lang},
      overrides: [
        backgroundDownloadsProvider.overrideWithValue(downloads),
        adhanDownloadsProvider.overrideWithValue(adhan),
        prayerNativeProvider.overrideWithValue(native),
      ],
    );
    await tester.pumpWidget(
      tasmeeApp(
        container,
        const LookTheme(child: SalawatReminderScreen()),
        lang: lang,
        theme: tasmeeTheme(container),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    return (container, native);
  }

  testWidgets('shows the chosen sheikh, his photo with a shadow, and the bar', (
    tester,
  ) async {
    await open(tester, progress: (pos: 30000, dur: 60000));
    expect(find.text('تذكير'), findsOneWidget);
    expect(find.text('الصلاة على النبي'), findsWidgets);
    expect(find.text('بصوت الشيخ طه الفشني'), findsOneWidget);
    expect(find.byKey(const ValueKey('salawat-portrait')), findsOneWidget);
    final shadow = tester
        .widgetList<DecoratedBox>(
          find.ancestor(
            of: find.byKey(const ValueKey('salawat-portrait')),
            matching: find.byType(DecoratedBox),
          ),
        )
        .any(
          (d) =>
              d.decoration is BoxDecoration &&
              ((d.decoration as BoxDecoration).boxShadow?.isNotEmpty ?? false),
        );
    expect(shadow, isTrue, reason: 'the sheikh photo has a shadow');
    final bar = tester.widget<LinearProgressIndicator>(
      find.byKey(const ValueKey('salawat-progress')),
    );
    expect(bar.value, closeTo(0.5, 0.01));
    expect(find.byKey(const ValueKey('salawat-stop')), findsOneWidget);
    expect(find.text('كتم الصوت'), findsOneWidget);
  });

  testWidgets('mute toggles to «إعادة الصوت» and follows the native state', (
    tester,
  ) async {
    final (_, native) = await open(tester, progress: (pos: 1000, dur: 60000));
    await tester.tap(find.byKey(const ValueKey('salawat-mute')));
    await tester.pump();
    expect(native.muteToggles, 1);
    expect(find.text('إعادة الصوت'), findsOneWidget);
    // A volume key on the device toggles it back on the same notifier.
    native.muted.value = false;
    await tester.pump();
    expect(find.text('كتم الصوت'), findsOneWidget);
  });

  testWidgets('stop ends the clip and offers an explicit play', (tester) async {
    final (_, native) = await open(tester, progress: (pos: 1000, dur: 60000));
    await tester.tap(find.byKey(const ValueKey('salawat-stop')));
    await tester.pump();
    expect(native.stopped, isTrue);
    expect(find.byKey(const ValueKey('salawat-ended')), findsOneWidget);
    expect(find.byKey(const ValueKey('salawat-play-now')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('salawat-play-now')));
    await tester.pump();
    expect(native.played, isNotEmpty);
  });

  testWidgets('a clip that ended before the notification opens shows «play»', (
    tester,
  ) async {
    await open(tester, playing: false);
    expect(find.byKey(const ValueKey('salawat-ended')), findsOneWidget);
    expect(find.byKey(const ValueKey('salawat-stop')), findsNothing);
  });

  testWidgets('the reminder opens from its payload path', (tester) async {
    expect(salawatPayload, 'tibyan://prayer/salawat');
  });

  test('an old tibyan://adhkar link (no tab) opens the salawat screen', () {
    const salawat = '/prayer/salawat';
    String at(String link) => adhkarLinkLocation(
      Uri.parse(link),
      adhkarLocation: '/adhkar',
      salawatLocation: salawat,
    );
    expect(at('tibyan://adhkar'), salawat);
    expect(at('tibyan://adhkar?tab=morning'), '/adhkar?tab=morning');
    expect(at('tibyan://adhkar?tab=evening'), '/adhkar?tab=evening');
    expect(at('tibyan://adhkar?tab=other'), '/adhkar');
  });

  testWidgets('the settings screen offers «جرّب التذكير»', (tester) async {
    tester.view
      ..physicalSize = const Size(390, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final tmp = Directory.systemTemp.createTempSync('salawat-settings');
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
        prayerSettingsKey: const PrayerSettings(salawatReciter: 'dhikr_fashni')
            .encode(),
        adhkarSettingsKey: const AdhkarSettings(salawatOn: true).encode(),
        'settings.language': 'ar',
      },
      overrides: [
        backgroundDownloadsProvider.overrideWithValue(downloads),
        adhanDownloadsProvider.overrideWithValue(adhan),
        prayerNativeProvider.overrideWithValue(_Native(null)),
      ],
    );
    await tester.pumpWidget(
      tasmeeApp(
        container,
        const LookTheme(
          child: Scaffold(
            body: AdhkarSettingsScreen(embedded: true, salawat: true),
          ),
        ),
        lang: 'ar',
        theme: tasmeeTheme(container),
      ),
    );
    await tester.pump();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('salawat-try')),
      200,
    );
    expect(find.byKey(const ValueKey('salawat-try')), findsOneWidget);
    expect(find.text('جرّب التذكير'), findsOneWidget);
  });

  test('English line and fraction test', () {
    final en = lookupAppLocalizations(const Locale('en'));
    expect(
      en.adhanByMuezzin(salawatReciterName(en, 'dhikr_fashni', false)),
      'By Sheikh Taha al-Fashni',
    );
    expect(salawatReminderFraction(pos: 0, dur: 0), isNull);
    expect(salawatReminderFraction(pos: 90, dur: 60), 1.0);
  });
}
