import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Locale;

import 'package:background_downloader/background_downloader.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:tibyan/core/downloads/background_downloads.dart';
import 'package:tibyan/features/prayer/data/adhan_catalog.dart';
import 'package:tibyan/features/prayer/data/adhan_downloads.dart';
import 'package:tibyan/features/prayer/domain/prayer_plan.dart';
import 'package:tibyan/features/prayer/domain/prayer_settings.dart';
import 'package:tibyan/features/prayer/services/prayer_alarms.dart';
import 'package:tibyan/features/prayer/services/prayer_native.dart';
import 'package:tibyan/l10n/app_localizations.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import '../../downloads/background_downloads_test.dart' show FakeDownloader;
import 'prayer_calc_test.dart' show cairo;
import 'salawat_adhan_test.dart' show fakeM4a;

/// The Fajr adhan («الصلاة خير من النوم»): its files, when it plays and
/// when the usual adhan does. These name their own muezzins and use made-up
/// sounds.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(tzdata.initializeTimeZones);

  const others = [
    PrayerKind.dhuhr,
    PrayerKind.asr,
    PrayerKind.maghrib,
    PrayerKind.isha,
  ];
  late Directory support;
  late Directory library;
  late FakeDownloader fake;
  late BackgroundDownloads downloads;
  late Map<String, List<int>> server;
  var offline = false;

  String hex(List<int> bytes) => sha256.convert(bytes).toString();

  /// A sound no other file has: an m4a of [n] seconds, or a small caf.
  List<int> sound(String name, int n) => name.endsWith('.caf')
      ? [...'caff'.codeUnits, n]
      : [...fakeM4a(scale: 1, length: n), n];

  AdhanDownloads make({
    bool apple = false,
    Set<String> fajr = const {'tobar', 'refaat'},
  }) => AdhanDownloads(
    downloads: downloads,
    supportDir: () async => support,
    apple: apple,
    fajrSlugs: fajr,
    fetchText: (_) async {
      if (offline) throw const SocketException('offline');
      return [for (final e in server.entries) '${hex(e.value)}  ${e.key}']
          .join('\n');
    },
  );

  PrayerAlarms alarmsOf(
    AdhanDownloads a, {
    FlutterLocalNotificationsPlugin? plugin,
  }) => PrayerAlarms(
    plugin: () async => plugin,
    native: PrayerNative(),
    adhan: a,
    libraryDir: () async => library,
  );

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 80));

  Future<void> finish(DownloadTask task, List<int> bytes) async {
    final f = File(p.join(support.path, AdhanDownloads.folder, task.filename));
    await f.parent.create(recursive: true);
    await f.writeAsBytes(bytes);
    fake.send(TaskStatusUpdate(task, TaskStatus.complete));
    // Placed, checked and read again from the disk: longer than [settle] on
    // a busy machine.
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }

  /// Every task queued so far arrives as the server has it.
  Future<void> finishAll() async {
    final tasks = {for (final t in fake.enqueued) t.taskId: t};
    fake.enqueued.clear();
    for (final t in tasks.values) {
      await finish(t, server[t.url.split('/adhan/v1/').last]!);
    }
  }

  /// [slug] on the device as an app before the Fajr recordings left him.
  Future<void> installUsual(AdhanDownloads a, String slug) async {
    for (final f in a.filesOf(slug)) {
      final file = await a.fileOf(slug, f);
      await file.parent.create(recursive: true);
      await file.writeAsBytes(server['${adhanFolderOf(slug)}/$f']!);
    }
    await a.refresh();
  }

  /// [slug] downloaded whole, the Fajr recording too.
  Future<void> installAll(AdhanDownloads a, String slug) async {
    await downloads.start();
    await a.download(slug);
    await finishAll();
    // The files are checked on the disk: a slow machine needs longer.
    bool ready() =>
        a.isInstalled(slug) && a.isFajrReady(slug) == a.hasFajr(slug);
    for (var i = 0; i < 100 && !ready(); i++) {
      await settle();
    }
    expect(a.isInstalled(slug), isTrue);
    expect(a.isFajrReady(slug), a.hasFajr(slug));
  }

  Future<String> heard(
    AdhanDownloads a,
    PrayerSettings s,
    PrayerKind? prayer, {
    bool? full,
  }) async {
    final files = await alarmsOf(a).adhanFiles(s, prayer: prayer, full: full);
    return files
        .map((f) => p.relative(f, from: p.join(support.path, 'adhan')))
        .join(' ');
  }

  setUp(() async {
    offline = false;
    support = await Directory.systemTemp.createTemp('fajr');
    library = await Directory.systemTemp.createTemp('fajr-lib');
    fake = FakeDownloader();
    downloads = BackgroundDownloads(downloader: fake);
    var n = 0;
    server = {
      for (final slug in ['refaat', 'tobar', 'minshawi'])
        for (final f in [
          'full.m4a',
          'short.m4a',
          'short.caf',
          'photo.jpg',
          'fajr_full.m4a',
          'fajr_short.m4a',
          'fajr_short.caf',
        ])
          '$slug/$f': sound(f, ++n),
      'extras/dua_shaarawy.m4a': sound('d.m4a', ++n),
      'extras/salawat_minshawi.m4a': sound('s.m4a', ++n),
    };
  });

  tearDown(() async {
    await support.delete(recursive: true);
    await library.delete(recursive: true);
  });

  group('the catalogue', () {
    test('the five muezzins with a Fajr recording, and only they', () {
      const five = {'abdulbasit', 'tobar', 'fashni', 'ali_mulla', 'gazy'};
      expect(fajrMuezzinSlugs, five);
      final a = AdhanDownloads(downloads: downloads);
      expect({
        for (final m in [...muezzins, ...dhikrReciters])
          if (a.hasFajr(m.slug)) m.slug,
      }, five);
      expect(a.hasFajr(duaSlug) || a.hasFajr(salawatSlug), isFalse);
    });

    test('the Fajr files stand beside the usual ones', () {
      expect(fajrFilesFor(apple: false), ['fajr_full.m4a', 'fajr_short.m4a']);
      expect(fajrFilesFor(apple: true), [
        'fajr_full.m4a',
        'fajr_short.m4a',
        'fajr_short.caf',
      ]);
      expect(adhanFilesFor(apple: true), [
        'full.m4a',
        'short.m4a',
        'short.caf',
        'photo.jpg',
      ]);
    });

    test(
      'Fajr lines in SHA256SUMS change nothing for a muezzin not marked '
      '(and so for the released apps, which look files up by name)',
      () async {
        final a = make(fajr: const {});
        await downloads.start();
        await a.download('tobar');
        expect(fake.enqueued.map((t) => p.basename(t.url)), [
          'full.m4a',
          'short.m4a',
          'photo.jpg',
        ]);
        await finishAll();
        expect(a.stateOf('tobar').phase, AdhanPhase.installed);
        const s = PrayerSettings(muezzin: 'tobar');
        expect(await heard(a, s, PrayerKind.fajr), 'tobar/full.m4a');
        await a.ensure('tobar');
        await a.ensureFajr();
        expect(fake.enqueued, isEmpty);
      },
    );
  });

  group('which recording plays', () {
    test('Fajr alone gets it, whole or cut', () async {
      final a = make();
      await installAll(a, 'tobar');
      const s = PrayerSettings(muezzin: 'tobar');
      expect(await heard(a, s, PrayerKind.fajr), 'tobar/fajr_full.m4a');
      expect(
        await heard(a, s, PrayerKind.fajr, full: false),
        'tobar/fajr_short.m4a',
      );
      const short = PrayerSettings(muezzin: 'tobar', length: AdhanLength.short);
      expect(await heard(a, short, PrayerKind.fajr), 'tobar/fajr_short.m4a');
      // The other prayers, and the general preview (no prayer), never.
      for (final prayer in [...others, null]) {
        expect(await heard(a, s, prayer), 'tobar/full.m4a');
        expect(await heard(a, short, prayer), 'tobar/short.m4a');
      }
    });

    test('a muezzin without one keeps his usual adhan at Fajr', () async {
      final a = make();
      await installAll(a, 'minshawi');
      expect(
        await heard(
          a,
          const PrayerSettings(muezzin: 'minshawi'),
          PrayerKind.fajr,
        ),
        'minshawi/full.m4a',
      );
    });

    test('Fajr\'s own muezzin, not the general one\'s recording', () async {
      final a = make();
      await installAll(a, 'tobar');
      await installAll(a, 'minshawi');
      const own = PrayerSettings(
        muezzin: 'minshawi',
        custom: {PrayerKind.fajr: PrayerAdhan(muezzin: 'tobar')},
      );
      expect(await heard(a, own, PrayerKind.fajr), 'tobar/fajr_full.m4a');
      expect(await heard(a, own, PrayerKind.dhuhr), 'minshawi/full.m4a');
      // The other way: Tobar's Fajr is never lent to al-Minshawi.
      const lent = PrayerSettings(
        muezzin: 'tobar',
        custom: {PrayerKind.fajr: PrayerAdhan(muezzin: 'minshawi')},
      );
      expect(await heard(a, lent, PrayerKind.fajr), 'minshawi/full.m4a');
      // Another prayer's own muezzin, the same one: his usual adhan.
      const isha = PrayerSettings(
        muezzin: 'minshawi',
        custom: {PrayerKind.isha: PrayerAdhan(muezzin: 'tobar')},
      );
      expect(await heard(a, isha, PrayerKind.isha), 'tobar/full.m4a');
      expect(await heard(a, isha, PrayerKind.fajr), 'minshawi/full.m4a');
    });

    test(
      'it follows the fallback: the general one, then the default',
      () async {
        final a = make();
        await installAll(a, 'tobar');
        const s = PrayerSettings(
          muezzin: 'tobar',
          custom: {PrayerKind.fajr: PrayerAdhan(muezzin: 'banna')},
        );
        final alarms = alarmsOf(a);
        expect(alarms.slugFor(s, PrayerKind.fajr), 'tobar');
        expect(await heard(a, s, PrayerKind.fajr), 'tobar/fajr_full.m4a');
        await installAll(a, 'refaat');
        await a.delete('tobar');
        expect(alarms.slugFor(s, PrayerKind.fajr), 'refaat');
        expect(await heard(a, s, PrayerKind.fajr), 'refaat/fajr_full.m4a');
        await a.delete('refaat');
        expect(await heard(a, s, PrayerKind.fajr), isEmpty);
      },
    );

    test(
      'the dua and the salawat follow it as they do the usual one',
      () async {
        final a = make();
        await installAll(a, 'tobar');
        await installAll(a, duaSlug);
        await installAll(a, salawatSlug);
        const s = PrayerSettings(
          muezzin: 'tobar',
          duaAfter: true,
          salawatFirst: true,
        );
        final files = await alarmsOf(a)
            .adhanFiles(s, prayer: PrayerKind.fajr, salawatAfter: true);
        expect(files.map(p.basename), [
          'fajr_full.m4a',
          'salawat_minshawi.m4a',
          'dua_shaarawy.m4a',
        ]);
        // The scene names the same muezzin and takes it for the adhan.
        final parts = await adhanPartsOf(files, 'refaat');
        expect(parts.first.kind, AdhanPartKind.adhan);
        expect(parts.first.slug, 'tobar');
      },
    );
  });

  group('a muezzin downloaded before his Fajr recording', () {
    const s = PrayerSettings(muezzin: 'tobar');

    test('stays usable, gets only the Fajr files, then plays them', () async {
      final a = make();
      await downloads.start();
      await installUsual(a, 'tobar');
      expect(a.stateOf('tobar').phase, AdhanPhase.installed);
      expect(await heard(a, s, PrayerKind.fajr), 'tobar/full.m4a');
      final before = a.stateOf('tobar').bytes;

      await a.ensureFajr();
      expect(fake.enqueued.map((t) => t.url), [
        'https://files.altibyan.app/mirror/packs/adhan/v1/tobar/fajr_full.m4a',
        'https://files.altibyan.app/mirror/packs/adhan/v1/tobar/fajr_short.m4a',
      ]);
      // Quiet, and through the shared downloader (its Wi‑Fi rule).
      expect(fake.enqueued.map((t) => t.group).toSet(), {
        AdhanDownloads.kQuietGroup,
      });
      // Still usable meanwhile; asked again, nothing is queued twice.
      expect(a.stateOf('tobar').phase, AdhanPhase.installed);
      expect(await heard(a, s, PrayerKind.fajr), 'tobar/full.m4a');
      await a.ensure('tobar');
      expect(fake.enqueued, hasLength(2));

      // «changes» is what plans the alerts again.
      final changes = a.changes.value;
      await finishAll();
      // The files are checked on the disk: a slow machine needs longer.
      for (var i = 0; i < 100 && !a.isFajrReady('tobar'); i++) {
        await settle();
      }
      expect(a.changes.value, greaterThan(changes));
      expect(a.isFajrReady('tobar'), isTrue);
      expect(await heard(a, s, PrayerKind.fajr), 'tobar/fajr_full.m4a');
      expect(
        a.stateOf('tobar').bytes,
        before +
            server['tobar/fajr_full.m4a']!.length +
            server['tobar/fajr_short.m4a']!.length,
      );
    });

    test('selecting him asks for it too; asked twice at once, once', () async {
      final a = make();
      await downloads.start();
      await installUsual(a, 'tobar');
      await Future.wait([a.ensure('tobar'), a.ensureFajr()]);
      expect(fake.enqueued, hasLength(2));
    });

    test('offline: he stays installed, and it is tried again', () async {
      final a = make();
      await downloads.start();
      await installUsual(a, 'tobar');
      offline = true;
      await a.ensure('tobar');
      expect(a.ensureTriesOf('tobar'), 1);
      expect(a.stateOf('tobar').phase, AdhanPhase.installed);
      expect(await heard(a, s, PrayerKind.fajr), 'tobar/full.m4a');
      offline = false;
      await a.ensure('tobar');
      await finishAll();
      expect(await heard(a, s, PrayerKind.fajr), 'tobar/fajr_full.m4a');
      await a.ensure('tobar');
      expect(a.ensureTriesOf('tobar'), 0);
      // Deleted while it waited to try again: nothing comes back.
      await a.delete('tobar');
      expect(a.stateOf('tobar').phase, AdhanPhase.idle);
    });

    test(
      'his usual files are not touched, whatever the server has now',
      () async {
        final a = make();
        await downloads.start();
        await installUsual(a, 'tobar');
        server['tobar/full.m4a'] = sound('full.m4a', 77);
        await a.ensureFajr();
        expect(fake.enqueued.map((t) => p.basename(t.url)), [
          'fajr_full.m4a',
          'fajr_short.m4a',
        ]);
      },
    );

    test('asked for while he is being deleted: not fetched again', () async {
      final a = make();
      await downloads.start();
      await installUsual(a, 'tobar');
      final gone = a.delete('tobar');
      await a.ensure('tobar');
      await gone;
      expect(a.isInstalled('tobar'), isFalse);
      expect(
        fake.enqueued
            .map((t) => t.taskId)
            .toSet()
            .difference(fake.canceled.toSet()),
        isEmpty,
      );
      expect(a.ensureTriesOf('tobar'), 0);
    });

    test('deleted while the checksums are read: not fetched again', () async {
      final a = make();
      await downloads.start();
      await installUsual(a, 'tobar');
      final asked = a.ensure('tobar');
      await a.delete('tobar');
      await asked;
      expect(a.isInstalled('tobar'), isFalse);
      expect(
        fake.enqueued
            .map((t) => t.taskId)
            .toSet()
            .difference(fake.canceled.toSet()),
        isEmpty,
      );
      expect(a.ensureTriesOf('tobar'), 0);
    });
  });

  group('a Fajr file that is not whole never silences Fajr', () {
    const s = PrayerSettings(muezzin: 'tobar');

    test('a bad download is dropped; he is not marked failed', () async {
      final a = make();
      await downloads.start();
      await installUsual(a, 'tobar');
      await a.ensure('tobar');
      final tasks = [...fake.enqueued];
      fake.enqueued.clear();
      await finish(tasks[0], utf8.encode('tampered'));
      // Asked of the next host, whose copy is no better.
      final again = fake.enqueued.single;
      fake.enqueued.clear();
      expect(p.basename(again.url), p.basename(tasks[0].url));
      expect(Uri.parse(again.url).host, isNot(Uri.parse(tasks[0].url).host));
      await finish(again, utf8.encode('tampered'));
      await finish(tasks[1], server['tobar/fajr_short.m4a']!);
      expect(await (await a.fileOf('tobar', 'fajr_full.m4a')).exists(), false);
      expect(a.stateOf('tobar').phase, AdhanPhase.installed);
      expect(a.fajrStateOf('tobar').phase, AdhanPhase.failed);
      expect(await heard(a, s, PrayerKind.fajr), 'tobar/full.m4a');
      // The cut came whole: it plays where the cut is chosen.
      expect(
        await heard(a, s, PrayerKind.fajr, full: false),
        'tobar/fajr_short.m4a',
      );
      await a.ensure('tobar');
      expect(fake.enqueued.single.url, endsWith('tobar/fajr_full.m4a'));
      await finishAll();
      expect(await heard(a, s, PrayerKind.fajr), 'tobar/fajr_full.m4a');
    });

    test('a failed Fajr download leaves a new muezzin usable', () async {
      final a = make();
      await downloads.start();
      await a.download('tobar');
      final tasks = [...fake.enqueued];
      expect(tasks, hasLength(5));
      for (final t in tasks) {
        if (p.basename(t.url).startsWith('fajr_')) {
          fake.send(TaskStatusUpdate(t, TaskStatus.failed));
        }
      }
      await settle();
      expect(a.stateOf('tobar').phase, AdhanPhase.downloading);
      for (final t in tasks.take(3)) {
        await finish(t, server['tobar/${p.basename(t.url)}']!);
      }
      expect(a.stateOf('tobar').phase, AdhanPhase.installed);
      expect(await heard(a, s, PrayerKind.fajr), 'tobar/full.m4a');
    });

    test('cut short, altered, emptied or gone on the device', () async {
      final a = make();
      await installAll(a, 'tobar');
      final file = await a.fileOf('tobar', 'fajr_full.m4a');
      final whole = await file.readAsBytes();
      for (final bytes in [
        whole.sublist(0, whole.length ~/ 2),
        [...whole]..last ^= 0xff,
        <int>[],
      ]) {
        await file.writeAsBytes(bytes);
        // As a file changed at another moment has.
        await file.setLastModified(DateTime(2020, 1, 1 + bytes.length));
        expect(await heard(a, s, PrayerKind.fajr), 'tobar/full.m4a');
      }
      await file.delete();
      expect(await heard(a, s, PrayerKind.fajr), 'tobar/full.m4a');
      // Found missing and fetched again.
      await a.refresh();
      expect(a.isFajrReady('tobar'), isFalse);
      await a.ensureFajr();
      await finishAll();
      expect(await heard(a, s, PrayerKind.fajr), 'tobar/fajr_full.m4a');
    });

    test('a file the server vouches for that is not a sound', () async {
      server['tobar/fajr_full.m4a'] = utf8.encode('not a recording');
      final a = make();
      await downloads.start();
      await a.download('tobar');
      await finishAll();
      expect(a.isInstalled('tobar'), isTrue);
      expect(a.isFajrReady('tobar'), isFalse);
      expect(await heard(a, s, PrayerKind.fajr), 'tobar/full.m4a');
    });

    test('a file never checked against the server is not trusted', () async {
      final a = make();
      await downloads.start();
      await installUsual(a, 'tobar');
      final file = await a.fileOf('tobar', 'fajr_full.m4a');
      await file.writeAsBytes(server['tobar/fajr_full.m4a']!);
      await a.refresh();
      expect(await heard(a, s, PrayerKind.fajr), 'tobar/full.m4a');
      // Checked at the next fetch: right already, only the other queued.
      await a.ensure('tobar');
      expect(fake.enqueued.single.url, endsWith('fajr_short.m4a'));
      expect(await heard(a, s, PrayerKind.fajr), 'tobar/fajr_full.m4a');
    });

    test('while the device is read again, the recordings stay known', () async {
      final a = make();
      await installAll(a, 'tobar');
      final reading = a.refresh();
      expect(a.isInstalled('tobar'), isTrue);
      expect(a.isFajrReady('tobar'), isTrue);
      await reading;
    });
  });

  test('deleting a muezzin deletes his Fajr files', () async {
    final a = make(apple: true);
    await installAll(a, 'tobar');
    final dir = await a.dirOf('tobar');
    expect(
      dir.listSync().map((f) => p.basename(f.path)),
      containsAll(fajrFilesFor(apple: true)),
    );
    await a.delete('tobar');
    expect(await dir.exists(), isFalse);
    expect(a.isFajrReady('tobar'), isFalse);
  });

  final l = lookupAppLocalizations(const Locale('ar'));
  // In Ramadan, with every kind of alert Fajr has.
  final now = DateTime.utc(2027, 2, 15, 20);
  const planned = PrayerSettings(
    enabled: true,
    place: cairo,
    muezzin: 'tobar',
    suhoorAlert: true,
    suhoorMinutes: 30,
    reminders: {PrayerKind.fajr: 10},
  );

  group('Android', () {
    late List<MethodCall> calls;
    const channel = MethodChannel('app.tibyan/prayer');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    setUp(() {
      calls = [];
      PrayerNative.androidForTest = true;
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return call.method == 'canExact' ? true : null;
      });
    });
    tearDown(() {
      PrayerNative.androidForTest = null;
      messenger.setMockMethodCallHandler(channel, null);
    });

    List<Map<Object?, Object?>> alarms() =>
        ((calls.lastWhere((c) => c.method == 'schedule').arguments
                    as Map<Object?, Object?>)['alerts']!
                as List)
            .cast<Map<Object?, Object?>>();

    Iterable<String> names(Object? files) =>
        (files! as List).cast<String>().map(p.basename);

    test('the alarms: Fajr\'s queue and its cut, nobody else\'s', () async {
      final a = make();
      await downloads.start();
      await installUsual(a, 'tobar');
      final service = alarmsOf(a);
      await service.sync(planned, l, now: now);
      expect(alarms(), isNotEmpty);
      for (final x in alarms()) {
        expect(names(x['files']), ['full.m4a']);
        expect(names(x['shortFiles']), ['short.m4a']);
      }
      // The Fajr recording arrives; planned again, the next Fajr has it.
      await a.ensureFajr();
      await finishAll();
      await service.sync(planned, l, now: now);
      var fajr = 0;
      for (final x in alarms()) {
        final isFajr = '${x['payload']}'.contains('p=fajr');
        if (isFajr) fajr++;
        expect(names(x['files']), [isFajr ? 'fajr_full.m4a' : 'full.m4a']);
        expect(names(x['shortFiles']), [
          isFajr ? 'fajr_short.m4a' : 'short.m4a',
        ]);
      }
      expect(fajr, greaterThan(0));
      expect(alarms().length, greaterThan(fajr * 3));
    });

    test(
      '«جرّب» of Fajr plays it; of another prayer or in general, not',
      () async {
        final a = make();
        await installAll(a, 'tobar');
        final service = alarmsOf(a);
        Future<Iterable<String>> tested(PrayerKind? prayer) async {
          await service.testAdhan(planned, l, prayer: prayer);
          final args = calls.lastWhere((c) => c.method == 'test').arguments;
          return names((args as Map)['files']);
        }

        expect(await tested(PrayerKind.fajr), ['fajr_full.m4a']);
        for (final prayer in [...others, null]) {
          expect(await tested(prayer), ['full.m4a']);
        }
      },
    );
  });

  group('Apple', () {
    Set<String> sounds() => {
      for (final f in Directory(p.join(library.path, 'Sounds')).listSync())
        p.basename(f.path),
    };
    List<int> soundBytes(String name) =>
        File(p.join(library.path, 'Sounds', name)).readAsBytesSync();

    test('each alert\'s sound: the Fajr cut at Fajr\'s time only', () async {
      final a = make(apple: true);
      await installAll(a, 'tobar');
      final plugin = _FakePlugin();
      final plan = await alarmsOf(a, plugin: plugin).sync(planned, l, now: now);
      expect(plan.map((x) => x.kind), contains(AlertKind.suhoor));
      expect(plan.map((x) => x.kind), contains(AlertKind.before));
      expect(plugin.sounds, hasLength(plan.length));
      for (final x in plan) {
        expect(
          plugin.sounds[x.id],
          x.kind != AlertKind.atTime
              ? isNull
              : x.prayer == PrayerKind.fajr
              ? 'tibyan_adhan_tobar_fajr.caf'
              : 'tibyan_adhan_tobar.caf',
          reason: '${x.prayer} ${x.kind}',
        );
      }
      expect(sounds(), {
        'tibyan_adhan_tobar.caf',
        'tibyan_adhan_tobar_fajr.caf',
      });
      expect(
        soundBytes('tibyan_adhan_tobar_fajr.caf'),
        server['tobar/fajr_short.caf'],
      );
      expect(soundBytes('tibyan_adhan_tobar.caf'), server['tobar/short.caf']);
    });

    test('no Fajr cut, or a broken one: the usual cut', () async {
      final a = make(apple: true);
      await downloads.start();
      await installUsual(a, 'tobar');
      final service = alarmsOf(a, plugin: _FakePlugin());
      expect(
        await service.appleSoundOf(planned, PrayerKind.fajr),
        'tibyan_adhan_tobar.caf',
      );
      await a.ensure('tobar');
      await finishAll();
      expect(
        await service.appleSoundOf(planned, PrayerKind.fajr),
        'tibyan_adhan_tobar_fajr.caf',
      );
      await (await a.fileOf('tobar', 'fajr_short.caf')).writeAsBytes([1]);
      expect(
        await service.appleSoundOf(planned, PrayerKind.fajr),
        'tibyan_adhan_tobar.caf',
      );
      // Planned again: the broken cut leaves Library/Sounds.
      await service.sync(planned, l, now: now);
      expect(sounds(), {'tibyan_adhan_tobar.caf'});
    });

    test('a replaced recording is copied again; unused ones go', () async {
      final a = make(apple: true);
      await installAll(a, 'tobar');
      await installAll(a, 'minshawi');
      final service = alarmsOf(a, plugin: _FakePlugin());
      const own = PrayerSettings(
        enabled: true,
        place: cairo,
        muezzin: 'minshawi',
        custom: {PrayerKind.fajr: PrayerAdhan(muezzin: 'tobar')},
      );
      await service.sync(own, l, now: now);
      expect(sounds(), {
        'tibyan_adhan_minshawi.caf',
        'tibyan_adhan_tobar.caf',
        'tibyan_adhan_tobar_fajr.caf',
      });
      // The same length, another recording.
      server['tobar/fajr_short.caf'] = [...'caff'.codeUnits, 250];
      await a.delete('tobar');
      final again = make(apple: true);
      await installAll(again, 'tobar');
      final file = await again.fileOf('tobar', 'fajr_short.caf');
      await file.setLastModified(
        DateTime.now().add(const Duration(seconds: 5)),
      );
      final service2 = alarmsOf(again, plugin: _FakePlugin());
      await service2.sync(own, l, now: now);
      expect(soundBytes('tibyan_adhan_tobar_fajr.caf').last, 250);
      await service2.sync(
        const PrayerSettings(enabled: true, place: cairo, muezzin: 'minshawi'),
        l,
        now: now,
      );
      expect(sounds(), {'tibyan_adhan_minshawi.caf'});
    });

    test(
      'a test alert leaves the scheduled alerts\' sounds in place',
      () async {
        final a = make(apple: true);
        await installAll(a, 'tobar');
        final service = alarmsOf(a, plugin: _FakePlugin());
        await service.sync(planned, l, now: now);
        final before = sounds();
        for (final prayer in [...others, null]) {
          expect(
            await service.appleSoundOf(planned, prayer),
            'tibyan_adhan_tobar.caf',
          );
        }
        expect(sounds(), before);
        expect(before, contains('tibyan_adhan_tobar_fajr.caf'));
      },
    );
  });
}

/// The notifications plugin, keeping each scheduled alert's Apple sound.
class _FakePlugin implements FlutterLocalNotificationsPlugin {
  final sounds = <int, String?>{};

  @override
  Future<List<PendingNotificationRequest>>
  pendingNotificationRequests() async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #zonedSchedule) {
      final details =
          invocation.namedArguments[#notificationDetails]
              as NotificationDetails;
      sounds[invocation.namedArguments[#id] as int] = details.iOS?.sound;
      return Future<void>.value();
    }
    return super.noSuchMethod(invocation);
  }
}
