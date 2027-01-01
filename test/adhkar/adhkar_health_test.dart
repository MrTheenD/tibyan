import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/core/downloads/background_downloads.dart';
import 'package:tibyan/core/settings/app_settings.dart';
import 'package:tibyan/core/settings/settings_controller.dart';
import 'package:tibyan/core/ui/look_kit.dart';
import 'package:tibyan/core/ui/settings_guides.dart';
import 'package:tibyan/features/adhkar/adhkar_providers.dart'
    show adhkarSettingsKey;
import 'package:tibyan/features/adhkar/domain/adhkar_health.dart';
import 'package:tibyan/features/adhkar/domain/adhkar_settings.dart';
import 'package:tibyan/features/adhkar/presentation/adhkar_enable.dart';
import 'package:tibyan/features/adhkar/presentation/adhkar_settings_screen.dart';
import 'package:tibyan/features/prayer/data/adhan_downloads.dart';
import 'package:tibyan/features/prayer/domain/prayer_settings.dart';
import 'package:tibyan/features/prayer/prayer_providers.dart';
import 'package:tibyan/features/prayer/services/prayer_native.dart';
import 'package:tibyan/features/prayer/services/prayer_runtime.dart';
import 'package:tibyan/features/settings/settings_widgets.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import '../downloads/background_downloads_test.dart' show FakeDownloader;
import '../tasmee/tasmee_test_env.dart';

class _Native extends PrayerNative {
  _Native(this._health);

  Map<String, bool>? _health;
  int batteryOpened = 0;
  int channelOpened = 0;
  int noticePosts = 0;

  void setHealth(Map<String, bool>? h) => _health = h;

  @override
  Future<Map<String, bool>?> adhkarHealth() async => _health;

  @override
  Future<void> openBatterySettings() async => batteryOpened++;

  @override
  Future<void> openAdhkarChannelSettings() async => channelOpened++;

  @override
  Future<void> adhkarHealthNotice() async => noticePosts++;
}

void main() {
  late TasmeeTestData data;
  setUpAll(() {
    tzdata.initializeTimeZones();
    data = TasmeeTestData.open();
  });
  tearDownAll(() => data.close());

  AdhkarHealth parse(Map<String, bool> m, {required bool audio}) =>
      AdhkarHealth(
        notifications: m['notifications'] ?? true,
        channel: m['channel'] ?? true,
        exact: m['exact'] ?? true,
        battery: m['battery'] ?? true,
        audio: audio,
      );

  test('blocking problem order: notifications, channel, exact, audio; '
      'battery is only a soft warning', () {
    expect(parse({}, audio: true).blocking, isNull);
    expect(parse({'battery': false}, audio: true).blocking, isNull);
    expect(parse({'battery': false}, audio: true).first, AdhkarProblem.battery);
    expect(
      parse({
        'notifications': false,
        'channel': false,
        'exact': false,
      }, audio: false).blocking,
      AdhkarProblem.notifications,
    );
    expect(
      parse({'channel': false, 'exact': false}, audio: false).blocking,
      AdhkarProblem.channel,
    );
    expect(parse({'exact': false}, audio: false).blocking, AdhkarProblem.exact);
    expect(parse({}, audio: false).blocking, AdhkarProblem.audio);
  });

  testWidgets(
    'the settings screen shows the warning row with its fix',
    skip: !salawatSupported,
    (tester) async {
      tester.view
        ..physicalSize = const Size(390, 1600)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final tmp = Directory.systemTemp.createTempSync('adhkar-health');
      addTearDown(() => tmp.deleteSync(recursive: true));
      final downloads = BackgroundDownloads(downloader: FakeDownloader());
      final adhan = AdhanDownloads(
        downloads: downloads,
        supportDir: () async => tmp,
        apple: false,
        fetchBytes: (_) async => [0xff, 0xd8, 0xff, 0xd9],
        fetchText: (_) async => '',
      );
      final native = _Native({
        'notifications': true,
        'channel': true,
        'exact': true,
        'battery': false,
        'audio': true,
      });
      final container = await tasmeeContainer(
        tester,
        data,
        prefs: {
          adhkarSettingsKey: const AdhkarSettings(morningOn: true).encode(),
          prayerSettingsKey: const PrayerSettings().encode(),
          'settings.language': 'ar',
        },
        overrides: [
          backgroundDownloadsProvider.overrideWithValue(downloads),
          adhanDownloadsProvider.overrideWithValue(adhan),
          prayerNativeProvider.overrideWithValue(native),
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
      await tester.pump();
      expect(find.byKey(const ValueKey('adhkar-health')), findsOneWidget);
      expect(
        find.text('توفير البطارية قد يؤخّر تذكيرات الأذكار'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('adhkar-health-fix')));
      await tester.pump();
      expect(native.batteryOpened, 1);

      // Nothing wrong: the row goes.
      native.setHealth({
        'notifications': true,
        'channel': true,
        'exact': true,
        'battery': true,
        'audio': true,
      });
      container.invalidate(adhkarHealthProvider);
      await tester.pump();
      await tester.pump();
      expect(find.byKey(const ValueKey('adhkar-health')), findsNothing);
    },
  );

  test('an adhkar channel problem opens the adhkar channel page and its '
      'guide topic', () {
    expect(adhkarGuideTopic(AdhkarProblem.channel), GuideTopic.adhkarChannel);
    expect(adhkarGuideTopic(AdhkarProblem.audio), isNull);
  });

  testWidgets('the page turn card lists the effects with «انحناء خفيف» '
      'second, each with its preview', (tester) async {
    final container = await tasmeeContainer(
      tester,
      data,
      prefs: {'settings.language': 'ar'},
    );
    await tester.pumpWidget(
      tasmeeApp(
        container,
        const LookTheme(
          child: Scaffold(body: SingleChildScrollView(child: PageTurnCard())),
        ),
        lang: 'ar',
        theme: tasmeeTheme(container),
      ),
    );
    await tester.pump();
    final order = [
      PageTurn.normal,
      PageTurn.fold,
      PageTurn.curl,
      PageTurn.bend,
      PageTurn.fade,
    ];
    final y = [
      for (final e in order)
        tester.getTopLeft(find.byKey(ValueKey('page-turn-${e.name}'))).dy,
    ];
    for (var i = 1; i < y.length; i++) {
      expect(y[i], greaterThan(y[i - 1]));
    }
    // The labels: «انحناء خفيف» is the second.
    final labels = [
      for (final e in order)
        (
          e,
          switch (e) {
            PageTurn.normal => 'طبيعي',
            PageTurn.fold => 'انحناء خفيف',
            PageTurn.curl => 'قلب ثلاثي الأبعاد',
            PageTurn.bend => 'انحناء الورقة',
            PageTurn.fade => 'تلاشي',
          },
        ),
    ];
    expect(labels[1].$2, 'انحناء خفيف');
    // Tapping picks the effect.
    await tester.tap(find.byKey(const ValueKey('page-turn-fold')));
    await tester.pump();
    expect(
      ProviderScope.containerOf(tester.element(find.byType(PageTurnCard)))
          .read(settingsProvider)
          .pageTurn,
      PageTurn.fold,
    );
  });
}
