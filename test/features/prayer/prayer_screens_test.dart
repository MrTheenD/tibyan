import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tibyan/features/adhkar/presentation/adhkar_settings_screen.dart';
import 'package:tibyan/core/downloads/background_downloads.dart';
import 'package:tibyan/core/ui/look_kit.dart';
import 'package:tibyan/features/prayer/data/adhan_downloads.dart';
import 'package:tibyan/features/prayer/domain/prayer_settings.dart';
import 'package:tibyan/features/prayer/presentation/adhan_library_screen.dart';
import 'package:tibyan/features/prayer/presentation/adhan_screen.dart';
import 'package:tibyan/features/prayer/presentation/prayer_settings_screen.dart';
import 'package:tibyan/features/prayer/presentation/prayer_times_screen.dart';
import 'package:tibyan/features/prayer/prayer_providers.dart';
import 'package:tibyan/features/prayer/services/prayer_alarms.dart';
import 'package:tibyan/features/prayer/services/prayer_native.dart';
import 'package:tibyan/features/prayer/services/prayer_runtime.dart';
import 'package:tibyan/features/settings/settings_screen.dart';
import 'package:tibyan/l10n/app_localizations.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import '../../downloads/background_downloads_test.dart' show FakeDownloader;
import '../../tasmee/tasmee_test_env.dart';
import 'prayer_calc_test.dart' show cairo;

void main() {
  late TasmeeTestData data;
  setUpAll(() {
    tzdata.initializeTimeZones();
    data = TasmeeTestData.open();
  });
  tearDownAll(() => data.close());

  Future<(ProviderContainer, FakeDownloader)> setUpScreen(
    WidgetTester tester,
    Widget screen, {
    double textScale = 1,
    List overrides = const [],
  }) async {
    tester.view
      ..physicalSize = const Size(390, 1750)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final tmp = Directory.systemTemp.createTempSync('prayer-ui');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final fake = FakeDownloader();
    final downloads = BackgroundDownloads(downloader: fake);
    final adhan = AdhanDownloads(
      downloads: downloads,
      supportDir: () async => tmp,
      apple: false,
      fetchBytes: (_) async => [0xff, 0xd8, 0xff, 0xd9],
      fetchText: (_) async =>
          '${'a' * 64}  minshawi/full.m4a\n'
          '${'b' * 64}  minshawi/short.m4a\n'
          '${'c' * 64}  minshawi/photo.jpg\n',
    );
    const s = PrayerSettings(enabled: true, place: cairo);
    final container = await tasmeeContainer(
      tester,
      data,
      prefs: {prayerSettingsKey: s.encode()},
      overrides: [
        backgroundDownloadsProvider.overrideWithValue(downloads),
        adhanDownloadsProvider.overrideWithValue(adhan),
        ...overrides,
      ],
    );
    await tester.pumpWidget(
      tasmeeApp(
        container,
        LookTheme(child: screen),
        theme: tasmeeTheme(container),
      ),
    );
    await settle(tester);
    return (container, fake);
  }

  testWidgets('the times list, and a prayer\'s alert set from its icon', (
    tester,
  ) async {
    final (container, _) = await setUpScreen(tester, const PrayerTimesScreen());
    for (final p in ['fajr', 'shuruq', 'dhuhr', 'asr', 'maghrib', 'isha']) {
      expect(find.byKey(ValueKey('prayer-row-$p')), findsOneWidget);
    }
    expect(find.text('مواقيت الصلاة'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('prayer-sound-asr')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('prayer-mode-custom')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('prayer-sound-choice-silent')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('prayer-reminder-10')));
    await settle(tester);
    final s = container.read(prayerSettingsProvider);
    expect(s.soundOf(PrayerKind.asr), AlertSound.silent);
    expect(s.reminderOf(PrayerKind.asr), 10);
  });

  testWidgets('«إعدادات الأذان» is pinned at the bottom and opens the '
      'settings', (tester) async {
    final router = GoRouter(
      initialLocation: prayerTimesLocation,
      routes: [
        GoRoute(
          path: prayerTimesLocation,
          builder: (_, _) => const PrayerTimesScreen(),
          routes: [
            GoRoute(
              path: 'settings',
              builder: (_, _) => const Scaffold(body: Text('settings-dest')),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await setUpScreen(tester, Router.withConfig(config: router));
    tester.view.physicalSize = const Size(390, 640);
    await tester.pump();
    final card = find.byKey(const ValueKey('prayer-adhan-settings-card'));
    expect(card.hitTestable(), findsOneWidget);
    expect(find.text('إعدادات الأذان'), findsOneWidget);
    final before = tester.getRect(card);
    expect(before.bottom, greaterThan(640 - 120));
    await tester.drag(find.byType(ListView).first, const Offset(0, -600));
    await tester.pump();
    expect(tester.getRect(card), before);
    // The list ends above the card, so its last line is not hidden.
    expect(
      tester.getRect(find.byType(ListView).first).bottom,
      lessThanOrEqualTo(before.top),
    );
    await tester.tap(card);
    await settle(tester);
    expect(find.text('settings-dest'), findsOneWidget);
  });

  testWidgets('the times screen fits at 200% text', (tester) async {
    await setUpScreen(tester, const PrayerTimesScreen(), textScale: 2);
    expect(tester.takeException(), isNull);
    final icon = tester.getSize(
      find.byKey(const ValueKey('prayer-sound-fajr')),
    );
    expect(icon.width, greaterThanOrEqualTo(48));
    expect(icon.height, greaterThanOrEqualTo(48));
  });

  testWidgets('the settings tiles open full adhan and adhkar screens, '
      'including through search', (tester) async {
    final router = GoRouter(
      initialLocation: '/settings',
      routes: [
        GoRoute(
          path: '/settings',
          builder: (_, _) => const SettingsScreen(),
          routes: [
            GoRoute(
              path: 'adhan',
              builder: (_, _) => const PrayerSettingsScreen(),
            ),
            GoRoute(
              path: 'adhkar',
              builder: (_, _) => const AdhkarSettingsScreen(),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    final (container, _) = await setUpScreen(
      tester,
      Router.withConfig(config: router),
    );
    expect(find.text('إعدادات الأذان'), findsOneWidget);
    expect(find.text('إعدادات الأذكار'), findsOneWidget);
    expect(find.byKey(const ValueKey('prayer-enabled')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('settings-tile.adhan')));
    await settle(tester);
    // The same controls as «إعدادات المواقيت», working.
    expect(find.byKey(const ValueKey('prayer-dua')), findsOneWidget);
    final shuruq = find.byKey(const ValueKey('prayer-shuruq'));
    await tester.scrollUntilVisible(shuruq, 200);
    await settle(tester);
    await tester.tap(shuruq);
    await settle(tester);
    expect(container.read(prayerSettingsProvider).shuruqAlert, isTrue);
    router.pop();
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('settings-tile.adhkar')));
    await settle(tester);
    expect(find.byKey(const ValueKey('adhkar-evening')), findsOneWidget);
    router.pop();
    await settle(tester);
    await tester.enterText(
      find.byKey(const ValueKey('settings-search')),
      'أذكار المساء',
    );
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('settings-hit.adhkarSettings')));
    await settle(tester);
    expect(find.byKey(const ValueKey('adhkar-evening')), findsOneWidget);
    expect(find.byKey(const ValueKey('prayer-dua')), findsNothing);
  });

  testWidgets('settings: the dua is off by default; extras switch on', (
    tester,
  ) async {
    final (container, _) = await setUpScreen(
      tester,
      const PrayerSettingsScreen(),
    );
    final dua = tester.widget<SwitchListTile>(
      find.byKey(const ValueKey('prayer-dua')),
    );
    expect(dua.value, isFalse);
    // Android: «when the phone is in use», a notification by default.
    final notify = find.byKey(const ValueKey('prayer-inuse-notify'));
    await tester.scrollUntilVisible(notify, 200);
    // ignore: deprecated_member_use
    expect(tester.widget<RadioListTile<InUseAdhan>>(notify).checked, isTrue);
    await tester.tap(find.byKey(const ValueKey('prayer-inuse-short')));
    await settle(tester);
    expect(container.read(prayerSettingsProvider).inUse, InUseAdhan.short);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('prayer-shuruq')),
      200,
    );
    await tester.tap(find.byKey(const ValueKey('prayer-shuruq')));
    await settle(tester);
    expect(container.read(prayerSettingsProvider).shuruqAlert, isTrue);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('prayer-length-short')),
      -200,
    );
    expect(find.byKey(const ValueKey('prayer-volume')), findsOneWidget);
    await tester.drag(
      find.byKey(const ValueKey('prayer-volume')),
      const Offset(400, 0), // RTL: right is lower
    );
    await settle(tester);
    expect(container.read(prayerSettingsProvider).adhanVolume, lessThan(0.7));
    await tester.tap(find.byKey(const ValueKey('prayer-length-short')));
    await settle(tester);
    expect(container.read(prayerSettingsProvider).length, AdhanLength.short);
  });

  testWidgets('salawat with the adhan: off, then before or after, and '
      'each prayer\'s own switch', (tester) async {
    final (container, _) = await setUpScreen(
      tester,
      const PrayerSettingsScreen(),
    );
    final sw = find.byKey(const ValueKey('prayer-salawat'));
    await tester.scrollUntilVisible(sw, 200);
    expect(tester.widget<SwitchListTile>(sw).value, isFalse);
    expect(find.byKey(const ValueKey('prayer-salawat-place')), findsNothing);
    await tester.drag(find.byType(ListView).first, const Offset(0, -200));
    await settle(tester);
    await tester.tap(sw);
    await settle(tester);
    expect(
      container.read(prayerSettingsProvider).salawatAdhan,
      SalawatPlacement.before,
    );
    await tester.tap(find.text('بعد الأذان'));
    await settle(tester);
    expect(
      container.read(prayerSettingsProvider).salawatAdhan,
      SalawatPlacement.after,
    );
    final fajr = find.byKey(const ValueKey('prayer-salawat-fajr'));
    await tester.scrollUntilVisible(fajr, 200);
    await tester.drag(find.byType(ListView).first, const Offset(0, -200));
    await settle(tester);
    await tester.tap(fajr);
    await settle(tester);
    expect(
      container.read(prayerSettingsProvider).salawatFor(PrayerKind.fajr),
      SalawatPlacement.off,
    );
  });

  testWidgets('while the adhan sounds, its play buttons become «stop»', (
    tester,
  ) async {
    final (container, _) = await setUpScreen(
      tester,
      const PrayerSettingsScreen(),
    );
    final native = container.read(prayerNativeProvider);
    final preview = find.byKey(const ValueKey('prayer-volume-preview'));
    await tester.scrollUntilVisible(preview, 200);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('prayer-test-adhan')),
      100,
    );
    expect(find.byKey(const ValueKey('prayer-test-adhan')), findsOneWidget);
    expect(
      find.byIcon(Icons.volume_up_outlined, skipOffstage: false),
      findsOneWidget,
    );

    native.playing.value = true;
    await tester.pump();
    expect(find.byIcon(Icons.stop_circle_outlined), findsWidgets);
    expect(find.byKey(const ValueKey('prayer-stop-adhan')), findsOneWidget);
    expect(find.byKey(const ValueKey('prayer-test-adhan')), findsNothing);

    native.playing.value = false;
    await tester.pump();
    expect(find.byKey(const ValueKey('prayer-test-adhan')), findsOneWidget);
  });

  Future<ProviderContainer> openAdhanScene(WidgetTester tester) async {
    final (container, _) = await setUpScreen(
      tester,
      Builder(
        builder: (context) => Center(
          child: TextButton(
            key: const ValueKey('open-scene'),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const AdhanScreen(prayer: PrayerKind.maghrib),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('open-scene')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(AdhanScreen), findsOneWidget);
    return container;
  }

  testWidgets('the adhan scene closes itself when the adhan ends', (
    tester,
  ) async {
    final container = await openAdhanScene(tester);
    final native = container.read(prayerNativeProvider);
    native.playing.value = true;
    await tester.pump();
    expect(find.byType(AdhanScreen), findsOneWidget);
    native.playing.value = false;
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.byType(AdhanScreen), findsNothing);
  });

  testWidgets('after the fallback tone the scene stays until closed', (
    tester,
  ) async {
    final container = await openAdhanScene(tester);
    final native = container.read(prayerNativeProvider);
    native.playing.value = true;
    await tester.pump();
    // The tone alone played (no muezzin file), to its end.
    native.toneEnded.value = true;
    native.playing.value = false;
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.byType(AdhanScreen), findsOneWidget);
    native.toneEnded.value = false;
  });

  testWidgets('the adhan scene has no «صليت»: it is asked after the iqama', (
    tester,
  ) async {
    await openAdhanScene(tester);
    await tester.pump();
    expect(find.byType(AdhanScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('adhan-prayed')), findsNothing);
    expect(find.text('صليت'), findsNothing);
  });

  testWidgets('the adhan scene never stays more than three minutes', (
    tester,
  ) async {
    await openAdhanScene(tester);
    await tester.pump(const Duration(minutes: 2, seconds: 59));
    expect(find.byType(AdhanScreen), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(AdhanScreen), findsNothing);
  });

  testWidgets('with the dua after it, the scene is not cut at three '
      'minutes: a five-minute adhan and dua play to the end', (tester) async {
    final container = await openAdhanScene(tester);
    await container
        .read(prayerSettingsProvider.notifier)
        .update((x) => x.copyWith(duaAfter: true));
    final native = container.read(prayerNativeProvider);
    native.session.value = AdhanSession([
      (
        kind: AdhanPartKind.adhan,
        slug: 'refaat',
        length: const Duration(minutes: 3, seconds: 30),
      ),
      (
        kind: AdhanPartKind.dua,
        slug: 'refaat',
        length: const Duration(minutes: 1, seconds: 30),
      ),
    ], DateTime.now());
    native.playing.value = true;
    await tester.pump();
    await tester.pump(const Duration(minutes: 3, seconds: 10));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(AdhanScreen), findsOneWidget);
    expect(native.stoppedAt, isNull);
    // All of it ended: the scene leaves.
    native.playing.value = false;
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.byType(AdhanScreen), findsNothing);
    expect(native.stoppedAt, isNull);
  });

  testWidgets('the adhan alone still closes at three minutes, as before', (
    tester,
  ) async {
    final container = await openAdhanScene(tester);
    final native = container.read(prayerNativeProvider);
    native.playing.value = true;
    await tester.pump();
    await tester.pump(const Duration(minutes: 3, seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(AdhanScreen), findsNothing);
  });

  testWidgets('the scene names the muezzin that plays, then the dua and '
      'the salawat while each sounds', (tester) async {
    final container = await openAdhanScene(tester);
    final native = container.read(prayerNativeProvider);
    String voice() =>
        tester.widget<Text>(find.byKey(const ValueKey('adhan-voice'))).data!;
    final start = DateTime.now();
    const minute = Duration(minutes: 1);
    void play(Duration ago) => native.session.value = AdhanSession([
      (kind: AdhanPartKind.adhan, slug: 'refaat', length: minute),
      (kind: AdhanPartKind.dua, slug: 'refaat', length: minute),
      (kind: AdhanPartKind.salawat, slug: 'refaat', length: minute),
    ], start.subtract(ago));
    play(Duration.zero);
    await tester.pump();
    expect(voice(), 'بصوت الشيخ محمد رفعت');
    play(const Duration(seconds: 70));
    await tester.pump();
    expect(voice(), 'بصوت الشيخ الشعراوي');
    expect(find.byKey(const ValueKey('adhan-photo-dua')), findsOneWidget);
    play(const Duration(seconds: 130));
    await tester.pump();
    expect(voice(), 'بصوت الشيخ محمد صديق المنشاوي');
    expect(find.text('الصلاة والسلام على رسول الله'), findsOneWidget);
    expect(find.byKey(const ValueKey('adhan-photo-dua')), findsNothing);
    expect(find.byKey(const ValueKey('adhan-photo-minshawi')), findsOneWidget);
  });

  testWidgets('Android reports each playing file: the scene follows it', (
    tester,
  ) async {
    final container = await openAdhanScene(tester);
    final native = container.read(prayerNativeProvider);
    native.playingPart.value =
        '/data/user/0/files/adhan-downloads/refaat/short.m4a';
    await tester.pump();
    expect(find.text('أذان المغرب'), findsOneWidget);
    expect(find.text('بصوت الشيخ محمد رفعت'), findsOneWidget);
    // The dua: its heading, its voice and al-Sha'rawi's photo.
    native.playingPart.value =
        '/data/user/0/files/adhan-downloads/extras/dua_shaarawy.m4a';
    await tester.pump();
    expect(find.text('دعاء ما بعد صلاة المغرب'), findsOneWidget);
    expect(find.text('بصوت الشيخ الشعراوي'), findsOneWidget);
    expect(find.byKey(const ValueKey('adhan-photo-dua')), findsOneWidget);
    // The salawat: its heading, al-Minshawi's voice and his photo.
    native.playingPart.value =
        '/data/user/0/files/adhan-downloads/extras/salawat_minshawi.m4a';
    await tester.pump();
    expect(find.text('الصلاة والسلام على رسول الله'), findsOneWidget);
    expect(find.text('بصوت الشيخ محمد صديق المنشاوي'), findsOneWidget);
    expect(find.byKey(const ValueKey('adhan-photo-dua')), findsNothing);
  });

  testWidgets('the library: every muezzin with its licence; download and '
      'choose', (tester) async {
    final (container, fake) = await setUpScreen(
      tester,
      const AdhanLibraryScreen(),
    );
    expect(find.text('تحت رخصة المشاع الإبداعي CC BY-NC-SA 4.0'), findsWidgets);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('adhan-select-minshawi')),
      200,
    );
    await tester.tap(find.byKey(const ValueKey('adhan-select-minshawi')));
    await settle(tester);
    expect(container.read(prayerSettingsProvider).muezzin, 'minshawi');
    expect(fake.enqueued.map((t) => t.taskId), [
      'adhan-minshawi-full.m4a',
      'adhan-minshawi-short.m4a',
      'adhan-minshawi-photo.jpg',
    ]);
  });

  testWidgets('the library shows a muezzin\'s photo before his download', (
    tester,
  ) async {
    await setUpScreen(tester, const AdhanLibraryScreen());
    final row = find.byKey(const ValueKey('adhan-row-minshawi'));
    await tester.scrollUntilVisible(row, 200);
    await settle(tester);
    expect(
      find.descendant(
        of: row,
        matching: find.byKey(const ValueKey('muezzin-photo-minshawi')),
      ),
      findsOneWidget,
    );
  });

  testWidgets('play on a muezzin not downloaded downloads, then plays', (
    tester,
  ) async {
    final native = _FakeNative();
    final (container, fake) = await setUpScreen(
      tester,
      const AdhanLibraryScreen(),
      overrides: [prayerNativeProvider.overrideWithValue(native)],
    );
    final play = find.byKey(const ValueKey('adhan-play-minshawi'));
    await tester.scrollUntilVisible(play, 200);
    await tester.tap(play);
    await settle(tester);
    expect(fake.enqueued.map((t) => t.taskId), [
      'adhan-minshawi-full.m4a',
      'adhan-minshawi-short.m4a',
      'adhan-minshawi-photo.jpg',
    ]);
    expect(native.played, isEmpty);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    // A preview posts no notification: its tasks are in the quiet group,
    // which has none configured, and are not user-initiated jobs.
    expect(fake.enqueued.map((t) => t.group).toSet(), {
      AdhanDownloads.kQuietGroup,
    });
    expect(
      fake.enqueued.every((t) => t.transferHints?.isEmpty ?? true),
      isTrue,
    );
    expect(
      fake.groupNotificationIds.containsKey(AdhanDownloads.kQuietGroup),
      isFalse,
    );
    // The download finishes: every file is in place.
    final adhan = container.read(adhanDownloadsProvider);
    await tester.runAsync(() async {
      for (final f in adhan.filesOf('minshawi')) {
        final file = await adhan.fileOf('minshawi', f);
        await file.parent.create(recursive: true);
        await file.writeAsBytes([1]);
      }
      await adhan.refresh();
    });
    await settle(tester);
    expect(native.played, hasLength(1));
    expect(native.played.single.single, endsWith('full.m4a'));
    // Played in the app, not through the notifying adhan service.
    expect(native.previews.single, isTrue);
    expect(adhan.isInstalled('minshawi'), isTrue);
  });

  for (final p in obligatoryPrayers) {
    testWidgets('the full-screen adhan draws the ${p.name} scene', (
      tester,
    ) async {
      await setUpScreen(tester, AdhanScreen(prayer: p));
      expect(find.byType(CustomPaint), findsWidgets);
      expect(find.byKey(const ValueKey('adhan-stop')), findsOneWidget);
      expect(find.text('إيقاف الأذان'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  test('each prayer has its own sky, all share the mosque shape', () {
    final skies = {for (final p in obligatoryPrayers) AdhanScene.of(p).sky1};
    expect(skies, hasLength(5));
  });

  testWidgets('each prayer\'s adhan: summary rows and its own setup', (
    tester,
  ) async {
    final (container, fake) = await setUpScreen(
      tester,
      const PrayerSettingsScreen(),
    );
    final row = find.byKey(const ValueKey('prayer-adhan-row-maghrib'));
    await tester.scrollUntilVisible(row, 200);
    expect(
      find.descendant(of: row, matching: find.text('حسب العام')),
      findsOneWidget,
    );
    expect(tester.getSize(row).height, greaterThanOrEqualTo(48));
    await tester.tap(row);
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('prayer-mode-custom')));
    await settle(tester);
    final minshawi = find.byKey(const ValueKey('prayer-own-muezzin-minshawi'));
    await tester.ensureVisible(minshawi);
    await tester.tap(minshawi);
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('prayer-own-length-short')));
    await settle(tester);
    final own = container
        .read(prayerSettingsProvider)
        .customOf(PrayerKind.maghrib);
    expect(own?.muezzin, 'minshawi');
    expect(own?.length, AdhanLength.short);
    // Not downloaded: offered here, through the download manager.
    await tester.tap(find.byKey(const ValueKey('prayer-own-download')));
    await settle(tester);
    expect(fake.enqueued.map((t) => t.url).join(), contains('minshawi'));
    expect(find.byKey(const ValueKey('prayer-own-try')), findsOneWidget);
    // Back to the general settings.
    await tester.tap(find.byKey(const ValueKey('prayer-mode-general')));
    await settle(tester);
    expect(
      container.read(prayerSettingsProvider).customOf(PrayerKind.maghrib),
      isNull,
    );
  });

  testWidgets('«جرّب» in the per-prayer sheet becomes «stop» while the '
      'adhan sounds', (tester) async {
    final (container, _) = await setUpScreen(
      tester,
      const PrayerSettingsScreen(),
    );
    final row = find.byKey(const ValueKey('prayer-adhan-row-maghrib'));
    await tester.scrollUntilVisible(row, 200);
    await tester.ensureVisible(row);
    await tester.tap(row);
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('prayer-mode-custom')));
    await settle(tester);
    expect(find.byKey(const ValueKey('prayer-own-try')), findsOneWidget);
    container.read(prayerNativeProvider).playing.value = true;
    await tester.pump();
    expect(find.byKey(const ValueKey('prayer-own-try')), findsNothing);
    expect(find.byKey(const ValueKey('prayer-own-stop')), findsOneWidget);
    container.read(prayerNativeProvider).playing.value = false;
    await tester.pump();
    expect(find.byKey(const ValueKey('prayer-own-try')), findsOneWidget);
  });

  testWidgets('«جرّب» in the per-prayer sheet shows the toast', (tester) async {
    final alarms = _FakeAlarms();
    await setUpScreen(
      tester,
      const PrayerSettingsScreen(),
      overrides: [prayerAlarmsProvider.overrideWithValue(alarms)],
    );
    final row = find.byKey(const ValueKey('prayer-adhan-row-maghrib'));
    await tester.scrollUntilVisible(row, 200);
    await tester.ensureVisible(row);
    await tester.tap(row);
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('prayer-mode-custom')));
    await settle(tester);
    final tryIt = find.byKey(const ValueKey('prayer-own-try'));
    await tester.ensureVisible(tryIt);
    await tester.tap(tryIt);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(alarms.tested, PrayerKind.maghrib);
    expect(find.byKey(const ValueKey('prayer-own-try')), findsNothing);
    expect(find.textContaining('يبدأ الأذان بعد'), findsOneWidget);
  });

  testWidgets('the per-prayer sheet fits at 200% text', (tester) async {
    await setUpScreen(tester, const PrayerSettingsScreen(), textScale: 2);
    final row = find.byKey(const ValueKey('prayer-adhan-row-fajr'));
    await tester.scrollUntilVisible(row, 200);
    await tester.ensureVisible(row);
    await settle(tester);
    await tester.tap(row);
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('prayer-mode-custom')));
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byKey(const ValueKey('prayer-mode-custom'))).height,
      greaterThanOrEqualTo(48),
    );
  });

  testWidgets('Android 14+: the full-screen adhan tile shows until allowed', (
    tester,
  ) async {
    final native = _FullScreenNative(allowed: false);
    await setUpScreen(
      tester,
      const PrayerSettingsScreen(),
      overrides: [prayerNativeProvider.overrideWithValue(native)],
    );
    await settle(tester);
    final on = find.byKey(const ValueKey('prayer-fullscreen-on'));
    expect(on, findsOneWidget);
    expect(find.text('شاشة الأذان الكاملة'), findsOneWidget);
    expect(tester.getSize(on).height, greaterThanOrEqualTo(40));
    await tester.tap(on);
    await tester.pump();
    expect(native.requested, 1);
    // The reader allows it in the system settings and comes back.
    native.allowed = true;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settle(tester);
    expect(on, findsNothing);
  });

  testWidgets('the full-screen tile stays away where it is allowed', (
    tester,
  ) async {
    await setUpScreen(
      tester,
      const PrayerSettingsScreen(),
      overrides: [
        prayerNativeProvider.overrideWithValue(
          _FullScreenNative(allowed: true),
        ),
      ],
    );
    await settle(tester);
    expect(find.byKey(const ValueKey('prayer-fullscreen-on')), findsNothing);
  });

  testWidgets('the times rows show each prayer\'s adhan summary', (
    tester,
  ) async {
    final (container, _) = await setUpScreen(tester, const PrayerTimesScreen());
    Finder summary(String p) => find.byKey(ValueKey('prayer-summary-$p'));
    expect(tester.widget<Text>(summary('fajr')).data, 'حسب العام');
    expect(summary('shuruq'), findsNothing);
    await container
        .read(prayerSettingsProvider.notifier)
        .setCustom(
          PrayerKind.maghrib,
          const PrayerAdhan(muezzin: 'minshawi', length: AdhanLength.short),
        );
    await container
        .read(prayerSettingsProvider.notifier)
        .setSound(PrayerKind.isha, AlertSound.tone);
    await settle(tester);
    expect(
      tester.widget<Text>(summary('maghrib')).data,
      'محمد صديق المنشاوي · حتى «حي على الصلاة»',
    );
    expect(tester.widget<Text>(summary('isha')).data, 'نغمة هادئة');
    expect(
      find.bySemanticsLabel(RegExp('المغرب .*محمد صديق المنشاوي')),
      findsOneWidget,
    );
  });

  testWidgets('the summary fits at 200% text', (tester) async {
    final (container, _) = await setUpScreen(
      tester,
      const PrayerTimesScreen(),
      textScale: 2,
    );
    await container
        .read(prayerSettingsProvider.notifier)
        .setCustom(
          PrayerKind.fajr,
          const PrayerAdhan(
            muezzin: 'abdulbasit',
            length: AdhanLength.short,
            volume: 0.5,
          ),
        );
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('prayer-summary-fajr')), findsOneWidget);
  });
}

class _FakeAlarms implements PrayerAlarms {
  PrayerKind? tested;

  @override
  Future<void> testAdhan(
    PrayerSettings s,
    AppLocalizations l, {
    PrayerKind? prayer,
    void Function(String location)? showScene,
  }) async => tested = prayer;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// The Android 14+ full-screen permission, off or on.
class _FullScreenNative extends PrayerNative {
  _FullScreenNative({required this.allowed});

  bool allowed;
  int requested = 0;

  @override
  Future<bool> canFullScreen() async => allowed;

  @override
  Future<void> requestFullScreen() async => requested++;
}

class _FakeNative extends PrayerNative {
  final played = <List<String>>[];
  final previews = <bool>[];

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
    playing.value = true;
  }

  @override
  Future<void> stop() async {
    stoppedAt = DateTime.now();
    playing.value = false;
  }
}
