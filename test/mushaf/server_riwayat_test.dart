import 'dart:convert';
import 'dart:io';

import 'package:background_downloader/background_downloader.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tibyan/core/backup/backup.dart';
import 'package:tibyan/core/db/content_database.dart';
import 'package:tibyan/core/db/user_database.dart';
import 'package:tibyan/core/downloads/background_downloads.dart';
import 'package:tibyan/core/settings/app_settings.dart';
import 'package:tibyan/core/settings/settings_controller.dart';
import 'package:tibyan/core/theme/theme_registry.dart';
import 'package:tibyan/features/mushaf/data/background_packs.dart';
import 'package:tibyan/features/mushaf/data/pack_ink_fixes.dart';
import 'package:tibyan/features/mushaf/data/page_pack.dart';
import 'package:tibyan/features/mushaf/data/riwaya_data.dart';
import 'package:tibyan/features/mushaf/data/server_riwayat.dart';
import 'package:tibyan/features/mushaf/mushaf_providers.dart';
import 'package:tibyan/features/settings/settings_catalog.dart';

import '../downloads/background_downloads_test.dart' show FakeDownloader;
import '../testing/server_riwaya_pack.dart';

const _builtIn = [
  MushafEdition.madina1441,
  MushafEdition.madina1405,
  MushafEdition.shamarly,
  MushafEdition.warsh,
  MushafEdition.qalun,
  MushafEdition.douri,
  MushafEdition.sousi,
  MushafEdition.shubah,
];

/// One run of the app over [root].
class _App {
  _App(this.container, this.service, this.downloader, this.web);

  final ProviderContainer container;
  final RiwayaListService service;
  final FakeDownloader downloader;
  final http.Client web;

  List<MushafEdition> get shown => container.read(availableEditionsProvider);
  Set<MushafEdition> get installed => container.read(installedEditionsProvider);
  MushafEdition get reading => container.read(editionProvider);

  /// Downloads [edition] as the app does: queued with the system, fetched
  /// (here by the test), then checked and installed by [BackgroundPacks].
  Future<PackPhase> download(MushafEdition edition) async {
    await container.read(editionDownloadProvider(edition).notifier).start();
    return finish(downloader.enqueued.last);
  }

  Future<PackPhase> finish(DownloadTask task) async {
    final body = await web.get(Uri.parse(task.url));
    final file = File(await task.filePath());
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(body.bodyBytes);
    final packs = container.read(backgroundPacksProvider);
    final last = packs.progress
        .firstWhere(
          (e) =>
              e.$2.phase == PackPhase.installed ||
              e.$2.phase == PackPhase.failed,
        )
        .timeout(const Duration(seconds: 20));
    await packs.onFinishedWhileAway(task);
    final next = downloader.enqueued.last;
    if (next.taskId == task.taskId && next.url != task.url) {
      return finish(next); // a wrong file: the other host's
    }
    final phase = (await last).$2.phase;
    await Future<void>.delayed(Duration.zero);
    return phase;
  }
}

void main() {
  late ContentDatabase db;
  late ThemeRegistry themes;
  late LocalMirror mirror;
  late TestKey key;
  late Directory root;

  setUpAll(() async {
    db = ContentDatabase(
      NativeDatabase(
        File('assets/db/content.db'),
        setup: (raw) => raw.execute('PRAGMA query_only = ON'),
      ),
    );
    themes = await ThemeRegistry.load(rootBundle);
    key = await TestKey.of(7);
  });
  tearDownAll(() => db.close());

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    ServerRiwayat.reset();
    root = Directory.systemTemp.createTempSync('riwayat');
    mirror = await LocalMirror.start();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => root.path,
        );
  });
  tearDown(() async {
    await mirror.close();
    ServerRiwayat.reset();
    root.deleteSync(recursive: true);
  });

  /// Starts the app as main() does: the last good list, then the server's.
  Future<_App> start({
    http.Client? client,
    String? publicKey,
    bool refresh = true,
  }) async {
    ServerRiwayat.reset();
    final web = client ?? mirror.client;
    final downloader = FakeDownloader();
    final user = UserDatabase(NativeDatabase.memory());
    addTearDown(user.close);
    final container = ProviderContainer(
      overrides: [
        contentDatabaseProvider.overrideWithValue(db),
        userDatabaseProvider.overrideWithValue(user),
        themeRegistryProvider.overrideWithValue(themes),
        sharedPreferencesProvider.overrideWithValue(
          await SharedPreferences.getInstance(),
        ),
        packRootProvider.overrideWithValue(root),
        backgroundDownloadsProvider.overrideWithValue(
          BackgroundDownloads(downloader: downloader),
        ),
        riwayaListServiceProvider.overrideWith(
          (ref) => RiwayaListService(
            directory: Directory(p.join(root.path, 'riwayat')),
            client: web,
            publicKey: publicKey ?? key.publicKey,
            onChanged: () => ref.read(serverRiwayatProvider.notifier).changed(),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    final service = container.read(riwayaListServiceProvider);
    await service.loadCached();
    if (refresh) await service.refresh(force: true);
    return _App(container, service, downloader, web);
  }

  /// Puts a list of [riwayat] and their packs on the mirror.
  Future<void> publish(
    int serial,
    List<String> riwayat, {
    Map<String, Object?> Function(Map<String, Object?> list)? change,
  }) async {
    final offers = <Map<String, Object?>>[];
    for (final id in riwayat) {
      final zip = madeUpPack(id);
      mirror.files['/mirror/packs/pages-$id-v1.zip'] = zip;
      offers.add(offerOf(id, zip));
    }
    final list = listOf(serial, offers);
    await mirror.publish(change?.call(list) ?? list, key);
  }

  final candidateDir = Platform.environment['TIBYAN_RIWAYA_CANDIDATES'];
  if (candidateDir != null) {
    for (final edition in [
      MushafEdition.hisham,
      MushafEdition.khalaf,
      MushafEdition.bazzi,
      MushafEdition.qunbul,
    ]) {
      test('installs the full ${edition.name} candidate', () async {
        final id = edition.name;
        final name = 'pages-$id-v1.zip';
        final bytes = await File(p.join(candidateDir, name)).readAsBytes();
        mirror.files['/mirror/packs/$name'] = bytes;
        await mirror.publish(listOf(1, [offerOf(id, bytes)]), key);
        final app = await start();
        expect(app.shown, contains(edition));
        expect(await app.download(edition), PackPhase.installed);
        expect(app.installed, contains(edition));

        final container = app.container;
        await container.read(settingsProvider.notifier).setEdition(edition);
        expect(app.reading, edition);
        final store = container.read(pageStoreProvider);
        expect(await store.svg(1), contains('<svg'));
        expect(await store.svg(604), contains('<svg'));
        final data = (await container.read(riwayaDataProvider.future))!;
        expect(data.juzStarts(), hasLength(30));
        expect(data.hizbStarts(), hasLength(60));
        if (edition == MushafEdition.bazzi) {
          expect(data.words(75, 1), hasLength(3));
        }
      }, timeout: const Timeout(Duration(minutes: 3)));
    }
  }

  test('a riwaya from the list, from its offer to its deletion', () async {
    await publish(1, ['bazzi']);
    var app = await start();
    addTearDown(() => setPackInk('bazzi', fixes: const {}, cues: const {}));

    // It appears, marked new, and nothing downloads by itself.
    expect(app.shown, [..._builtIn, MushafEdition.bazzi]);
    expect(app.container.read(newRiwayatProvider), {MushafEdition.bazzi});
    expect(app.installed, isNot(contains(MushafEdition.bazzi)));
    expect(app.downloader.enqueued, isEmpty);
    expect(searchSettings('البزي').single.$2.id, 'edition');
    expect(searchSettings('قنبل'), isEmpty);

    // Downloaded and installed the way the app does it.
    await app.container
        .read(settingsProvider.notifier)
        .setEdition(MushafEdition.bazzi);
    expect(app.reading, MushafEdition.madina1441);
    expect(await app.download(MushafEdition.bazzi), PackPhase.installed);
    expect(app.reading, MushafEdition.bazzi);
    expect(app.container.read(newRiwayatProvider), isEmpty);

    Future<void> read(_App app) async {
      final c = app.container;
      expect(app.shown, contains(MushafEdition.bazzi));
      expect(app.reading, MushafEdition.bazzi);
      // Its pages.
      expect(await c.read(pageStoreProvider).svg(1), contains('<svg'));
      expect(await c.read(pageStoreProvider).svg(604), contains('<svg'));
      expect((await c.read(svgPageGeometryProvider(3).future)).cuts, [
        for (var l = 1; l < 15; l++) 8 + l * 35.75,
      ]);
      // Its quarters, and so its juz, are the pack's: the pack's own juz
      // column says 1 everywhere.
      final data = (await c.read(riwayaDataProvider.future))!;
      for (final q in [0, 1, 8, 100, 239]) {
        final (s, a) = madeUpQuarter(q);
        expect(data.quarterOf(s, a), q + 1);
        expect(data.startsQuarter(s, a), isTrue);
        expect(data.verse(s, a)!.juz, q ~/ 8 + 1);
      }
      expect(data.juzStarts(), hasLength(30));
      expect(data.hizbStarts(), hasLength(60));
      final last = await c.read(frameInfoProvider(604).future);
      expect((last?.juz, last?.hizb), (30, 60));
      // Its words, and the ink fixes and cues of its own pages alone.
      expect(await c.read(pageWordBoxesProvider(1).future), isNotEmpty);
      expect(packInkOf('bazzi/3'), (fixes: madeUpInkFix, cues: madeUpInkCue));
      expect(packInkOf('bazzi/4'), noPackInk);
      expect(packInkOf('warsh/3'), noPackInk);
    }

    await read(app);

    // Offline after a restart; then with the last list lost as well.
    setPackInk('bazzi', fixes: const {}, cues: const {});
    app = await start(client: OfflineClient());
    await read(app);
    Directory(p.join(root.path, 'riwayat')).deleteSync(recursive: true);
    setPackInk('bazzi', fixes: const {}, cues: const {});
    app = await start(client: OfflineClient());
    await read(app);
    expect(ServerRiwayat.of(MushafEdition.bazzi)!.noteAr, 'ملاحظة bazzi');

    // The list no longer offers it: it stays as long as it is installed.
    await publish(2, ['qunbul']);
    app = await start();
    await read(app);
    expect(app.shown, contains(MushafEdition.qunbul));

    // The one being read is not deleted; another is, and as nothing offers
    // it any more it is gone from every list.
    final download = app.container.read(
      editionDownloadProvider(MushafEdition.bazzi).notifier,
    );
    expect(await download.delete(), isFalse);
    await app.container
        .read(settingsProvider.notifier)
        .setEdition(MushafEdition.madina1441);
    expect(download.canDelete, isTrue);
    expect(await download.delete(), isTrue);
    expect(
      Directory(p.join(root.path, 'packs', 'pages-bazzi-v1')).existsSync(),
      isFalse,
    );
    expect(app.shown, [..._builtIn, MushafEdition.qunbul]);
  });

  test('a deleted riwaya still offered can be downloaded again', () async {
    await publish(1, ['bazzi']);
    final app = await start();
    expect(await app.download(MushafEdition.bazzi), PackPhase.installed);
    final download = app.container.read(
      editionDownloadProvider(MushafEdition.bazzi).notifier,
    );
    expect(await download.delete(), isTrue);
    expect(app.shown, contains(MushafEdition.bazzi));
    expect(app.installed, isNot(contains(MushafEdition.bazzi)));
  });

  test('a pack that is not the one signed for is not installed', () async {
    await publish(1, ['bazzi']);
    mirror.files['/mirror/packs/pages-bazzi-v1.zip'] = madeUpPack(
      'bazzi',
      fix: '1/a 1:1',
    );
    final app = await start();
    expect(await app.download(MushafEdition.bazzi), PackPhase.failed);
    expect(app.installed, isNot(contains(MushafEdition.bazzi)));
    expect(app.downloader.enqueued, hasLength(2), reason: 'both hosts');
  });

  test('a wrong pack on the storage: the right one from the old host is '
      'installed', () async {
    await publish(1, ['bazzi']);
    mirror.onHost['files.altibyan.app/mirror/packs/pages-bazzi-v1.zip'] =
        madeUpPack('bazzi', fix: '1/a 1:1');
    final app = await start();
    expect(await app.download(MushafEdition.bazzi), PackPhase.installed);
    expect(app.installed, contains(MushafEdition.bazzi));
  });

  test('a download begun before the list changed is still installed', () async {
    await publish(1, ['bazzi']);
    final app = await start();
    await app.container
        .read(editionDownloadProvider(MushafEdition.bazzi).notifier)
        .start();
    await publish(2, []);
    expect(await app.service.refresh(force: true), isTrue);
    expect(app.shown, _builtIn);
    expect(
      await app.finish(app.downloader.enqueued.single),
      PackPhase.installed,
    );
    expect(app.shown, contains(MushafEdition.bazzi));
  });

  test('a new version: with an update it is updated, without one the version '
      'on the device stays', () async {
    await publish(1, ['bazzi']);
    var app = await start();
    await app.download(MushafEdition.bazzi);

    final v2 = madeUpPack('bazzi', version: 2);
    await mirror.publish(listOf(2, [offerOf('bazzi', v2, version: 2)]), key);
    app = await start();
    expect(app.installed, contains(MushafEdition.bazzi));
    expect(PagePackSpec.of(MushafEdition.bazzi).id, 'pages-bazzi-v1');

    await mirror.publish(
      listOf(3, [
        {
          ...offerOf('bazzi', v2, version: 2),
          'update': {
            'from': 1,
            'url':
                'https://altibyan.app/mirror/packs/'
                'pages-bazzi-v1-to-v2.zip',
            'sha256': 'a' * 64,
            'bytes': 10,
          },
        },
      ]),
      key,
    );
    app = await start();
    final spec = PagePackSpec.of(MushafEdition.bazzi);
    expect(spec.id, 'pages-bazzi-v2');
    expect(app.installed, contains(MushafEdition.bazzi));
    final packs = Directory(p.join(root.path, 'packs'));
    final pack = PagePackInstaller(root: packs, spec: spec);
    expect(pack.needsUpdate, isTrue);
    expect(p.basename(pack.dir.path), 'pages-bazzi-v1');
    await app.container.read(backgroundPacksProvider).updateInstalled({
      spec: 'x',
    });
    expect(app.downloader.enqueued.single.taskId, 'pages-bazzi-v1-to-v2');
    expect(downloadablePackSpec('pages-bazzi-v1-to-v2'), isNotNull);
  });

  test('the key in the app is a public key', () {
    expect(base64.decode(riwayaListPublicKey), hasLength(32));
  });

  group('refused, and the last good list stays:', () {
    /// Publishes a good list, then [bad], and looks at what the app holds.
    Future<void> refused(Future<void> Function() bad) async {
      await publish(5, ['bazzi']);
      await start();
      await bad();
      for (final again in [false, true]) {
        final app = await start(refresh: !again);
        expect(ServerRiwayat.list?.serial, 5);
        expect(app.shown, [..._builtIn, MushafEdition.bazzi]);
      }
    }

    Map<String, Object?> Function(Map<String, Object?>) first(
      Map<String, Object?> change,
    ) =>
        (list) => {
          ...list,
          'riwayat': [
            {...(list['riwayat']! as List).first as Map, ...change},
          ],
        };

    test('another key', () async {
      final other = await TestKey.of(8);
      await refused(() async => mirror.publish(listOf(6, []), other));
    });

    test('a list changed after it was signed', () async {
      await refused(() async {
        await publish(6, ['bazzi', 'qunbul']);
        final path = '/mirror/packs/riwayat-v1.json';
        final text = utf8.decode(mirror.files[path]!);
        mirror.files[path] = utf8.encode(text.replaceFirst(':6', ':7'));
      });
    });

    test('no signature', () async {
      await refused(() async {
        await publish(6, ['qunbul']);
        mirror.files.remove('/mirror/packs/riwayat-v1.json.sig');
      });
    });

    test('an older list (replayed)', () async {
      await refused(() => publish(4, ['qunbul']));
    });

    test('the same serial with other riwayat', () async {
      await refused(() => publish(5, ['qunbul']));
    });

    test('a format newer than the app', () async {
      await refused(
        () => publish(6, ['qunbul'], change: (list) => {...list, 'format': 2}),
      );
    });

    test('a pack schema newer than the app', () async {
      await refused(
        () => publish(6, [
          'qunbul',
        ], change: first({'schema': riwayaPackSchema + 1})),
      );
    });

    const path = '/mirror/packs/pages-qunbul-v1.zip';
    for (final url in [
      'https://example.com$path',
      'http://altibyan.app$path',
      'https://altibyan.app.example.com$path',
      'https://files.altibyan.app.example.com$path',
      'http://files.altibyan.app$path',
      'https://altibyan.app@example.com$path',
      'https://altibyan.app:8443$path',
      'https://x@altibyan.app$path',
      'https://altibyan.app$path?a=1',
      'https://altibyan.app/mirror/packs/../x/pages-qunbul-v1.zip',
      'https://altibyan.app/mirror/packs/pages-warsh-v3.zip',
    ]) {
      test('the address $url', () async {
        await refused(
          () => publish(6, ['qunbul'], change: first({'url': url})),
        );
      });
    }

    for (final (field, value) in <(String, Object?)>[
      ('id', '../x'),
      ('id', null),
      ('version', 0),
      ('version', '1'),
      ('sha256', 'A' * 64),
      ('sha256', 'a' * 63),
      ('bytes', -1),
      ('bytes', 1.5),
      ('bytes', 501 * 1000 * 1000),
      ('schema', null),
      ('note', 'text'),
      ('note', {'ar': 'x' * 301, 'en': 'x'}),
      ('update', {'from': 1}),
    ]) {
      test('the field $field: ${'$value'.substring(0, 1)}…', () async {
        await refused(
          () => publish(6, ['qunbul'], change: first({field: value})),
        );
      });
    }

    test('an id that is a path, with the address that goes with it', () async {
      await refused(
        () => publish(
          6,
          ['qunbul'],
          change: first({
            'id': '../x',
            'url': 'https://altibyan.app/mirror/packs/pages-../x-v1.zip',
          }),
        ),
      );
    });

    test('the same riwaya twice', () async {
      await refused(() => publish(6, ['qunbul', 'qunbul']));
    });

    test('a list without its serial, or not a list', () async {
      await refused(
        () => publish(6, [], change: (list) => {...list}..remove('serial')),
      );
      await refused(
        () => publish(6, [], change: (list) => {...list, 'riwayat': 'x'}),
      );
      await refused(
        () => publish(6, [], change: (list) => {...list, 'kind': 'x'}),
      );
    });

    test('a list too large', () async {
      await refused(
        () => publish(6, [], change: (list) => {...list, 'x': 'x' * 70000}),
      );
    });
  });

  test('a cached list changed on the device is not read', () async {
    await publish(5, ['bazzi']);
    await start();
    final cache = File(p.join(root.path, 'riwayat', 'riwayat-v1.signed'));
    cache.writeAsStringSync(
      cache.readAsStringSync().replaceAll('bazzi', 'hisham'),
    );
    final app = await start(client: OfflineClient());
    expect(app.shown, _builtIn);
  });

  test('the old host answers when the first does not, or answers wrongly; '
      'and at most one good answer a day', () async {
    await publish(1, ['bazzi']);
    mirror.down.add('altibyan.app');
    final app = await start();
    expect(app.shown, contains(MushafEdition.bazzi));
    expect(
      mirror.requests.last.headers.value('x-test-host'),
      'tibyan.ahmedhelal.dev',
    );
    final asked = mirror.requests.length;
    expect(await app.service.refresh(), isFalse);
    expect(mirror.requests, hasLength(asked));
  });

  for (final (what, ruin) in <(String, void Function(LocalMirror))>[
    (
      'a list changed after it was signed',
      (m) => m.onHost['altibyan.app/mirror/packs/riwayat-v1.json'] = [
        ...m.files['/mirror/packs/riwayat-v1.json']!,
        0x20,
      ],
    ),
    (
      'the signature of another list',
      (m) => m.onHost['altibyan.app/mirror/packs/riwayat-v1.json.sig'] = ascii
          .encode(base64.encode(List.filled(64, 1))),
    ),
    (
      'a page in place of the list',
      (m) => m.onHost['altibyan.app/mirror/packs/riwayat-v1.json'] = utf8
          .encode('<html></html>'),
    ),
  ]) {
    test('the first host gives $what: the second is asked', () async {
      await publish(1, ['bazzi']);
      ruin(mirror);
      final app = await start();
      expect(ServerRiwayat.list?.serial, 1);
      expect(app.shown, contains(MushafEdition.bazzi));
      expect(
        [
          for (final r in mirror.requests)
            '${r.headers.value('x-test-host')} ${p.basename(r.uri.path)}',
        ],
        [
          'altibyan.app riwayat-v1.json',
          'altibyan.app riwayat-v1.json.sig',
          'tibyan.ahmedhelal.dev riwayat-v1.json',
          'tibyan.ahmedhelal.dev riwayat-v1.json.sig',
        ],
      );
    });
  }

  test('a list that names any of our hosts: each is tried, the storage '
      'first', () async {
    const path = '/mirror/packs/pages-bazzi-v1.zip';
    for (final (serial, host) in [
      'files.altibyan.app',
      'altibyan.app',
      'tibyan.ahmedhelal.dev',
    ].indexed) {
      final zip = madeUpPack('bazzi');
      await mirror.publish(
        listOf(serial + 1, [
          {...offerOf('bazzi', zip), 'url': 'https://$host$path'},
        ]),
        key,
      );
      await start();
      expect(PagePackSpec.of(MushafEdition.bazzi).sources, [
        'https://files.altibyan.app$path',
        'https://tibyan.ahmedhelal.dev$path',
      ], reason: host);
    }
  });

  test('the request says nothing of the reader', () async {
    await publish(1, ['bazzi']);
    await start();
    expect(mirror.requests.map((r) => r.uri.toString()), [
      '/mirror/packs/riwayat-v1.json',
      '/mirror/packs/riwayat-v1.json.sig',
    ]);
    for (final r in mirror.requests) {
      expect(r.method, 'GET');
      final sent = <String>{};
      r.headers.forEach((name, _) => sent.add(name));
      expect(
        sent.difference({
          'user-agent',
          'accept-encoding',
          'content-length',
          'host',
          'x-test-host',
        }),
        isEmpty,
      );
      expect(r.headers.value('user-agent'), startsWith('Dart/'));
    }
  });

  group('the built-in editions are as before', () {
    late List<(String, String, String, int)> before;
    List<(String, String, String, int)> packs() => [
      for (final e in _builtIn)
        if (PagePackSpec.of(e) case final s) (s.id, s.url, s.sha256, s.bytes),
    ];
    setUp(() => before = packs());

    Future<void> same(_App app) async {
      expect(app.shown, _builtIn);
      expect(app.installed, {MushafEdition.madina1441});
      expect(app.container.read(newRiwayatProvider), isEmpty);
      expect(packs(), before);
      expect(searchSettings('البزي'), isEmpty);
      await app.container.read(pageDownloadProvider.notifier).startAll();
      expect(app.downloader.enqueued.map((t) => t.taskId), [
        for (final e in _builtIn)
          if (e != MushafEdition.madina1441) PagePackSpec.of(e).id,
      ]);
    }

    test('with no list', () async => same(await start()));

    test('offline', () async => same(await start(client: OfflineClient())));

    test('with no key in the app: nothing is asked for', () async {
      await publish(1, ['bazzi']);
      await same(await start(publicKey: ''));
      expect(mirror.requests, isEmpty);
    });

    test('with an empty list', () async {
      await publish(1, []);
      final app = await start();
      expect(ServerRiwayat.list?.serial, 1);
      await same(app);
    });

    test('with a list offering al-Susi, and a riwaya of a later app', () async {
      await publish(1, ['sousi', 'warsh', 'ruways']);
      final app = await start();
      expect(ServerRiwayat.list?.serial, 1);
      expect(ServerRiwayat.list!.riwayat, isEmpty);
      await same(app);
    });

    test('and their own quarters win over a pack\'s', () {
      String json(String id) => jsonEncode({
        'id': id,
        'name_ar': '',
        'name_en': '',
        'pages': 604,
        'grid': [1, 1],
        'opening': <Object>[],
        'font': '',
        'surahs': <Object>[],
        'verses': [
          [1, 1, 1, 1, 1, 1, 'w'],
          [2, 25, 5, 1, 25, 25, 'w'],
          [2, 26, 5, 1, 26, 26, 'w'],
        ],
        'polygons': <Object>[],
        'cuts': <String, Object>{},
        'overflow': <String, Object>{},
        'quarters': [
          [1, 1],
          [2, 26],
        ],
      });
      // Warsh's second quarter starts at 2:25 (riwaya_quarters.dart).
      final warsh = RiwayaData.parse(json('warsh'));
      expect((warsh.quarterOf(2, 25), warsh.quarterOf(2, 26)), (2, 2));
      final bazzi = RiwayaData.parse(json('bazzi'));
      expect((bazzi.quarterOf(2, 25), bazzi.quarterOf(2, 26)), (1, 2));
    });
  });

  test('a riwaya chosen on another device waits for its offer', () async {
    SharedPreferences.setMockInitialValues({'settings.edition': 'bazzi'});
    var app = await start();
    expect(app.container.read(chosenEditionProvider), MushafEdition.madina1441);
    expect(app.reading, MushafEdition.madina1441);
    await publish(1, ['bazzi']);
    app = await start();
    expect(app.container.read(chosenEditionProvider), MushafEdition.bazzi);
    expect(app.reading, MushafEdition.madina1441);
    // What was seen here is not carried to another device.
    expect(Backup.carries(SeenRiwayat.key), isFalse);
  });

  test('«جديد» goes once seen, and stays gone', () async {
    await publish(1, ['bazzi']);
    var app = await start();
    app.container.read(seenRiwayatProvider.notifier).see([MushafEdition.bazzi]);
    expect(app.container.read(newRiwayatProvider), isEmpty);
    await publish(2, ['bazzi', 'qunbul']);
    app = await start();
    expect(app.container.read(newRiwayatProvider), {MushafEdition.qunbul});
  });
}
