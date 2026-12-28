import 'package:flutter/foundation.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:background_downloader/background_downloader.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:tibyan/core/db/content_database.dart';
import 'package:tibyan/core/downloads/background_downloads.dart';
import 'package:tibyan/core/downloads/download_notices.dart';
import 'package:tibyan/core/net/server.dart';
import 'package:tibyan/core/theme/app_theme.dart';
import 'package:tibyan/core/theme/theme_registry.dart';
import 'package:tibyan/core/theme/theme_tokens.dart';
import 'package:tibyan/features/audio/background_recitations.dart';
import 'package:tibyan/features/audio/recitation.dart';
import 'package:tibyan/features/mushaf/data/background_packs.dart';
import 'package:tibyan/features/mushaf/data/page_pack.dart';
import 'package:tibyan/features/mushaf/presentation/background_downloads_list.dart';
import 'package:tibyan/features/tasmee/data/background_model_download.dart';
import 'package:tibyan/features/tasmee/data/model_downloader.dart';
import 'package:tibyan/features/tasmee/data/model_manifest.dart';
import 'package:tibyan/features/tasmee/data/model_store.dart';
import 'package:tibyan/l10n/app_localizations.dart';

/// The system's downloader, in memory: it records what is queued and lets
/// the test send the updates the system would.
class FakeDownloader implements FileDownloader {
  final enqueued = <DownloadTask>[];
  final canceled = <String>[];
  final paused = <String>[];
  final resumed = <String>[];
  final _updates = StreamController<TaskUpdate>();
  final db = FakeDatabase();
  final groupNotificationIds = <String, String>{};

  void send(TaskUpdate u) => _updates.add(u);

  @override
  Stream<TaskUpdate> get updates => _updates.stream;

  @override
  Database get database => db;

  @override
  Future<bool> enqueue(Task task) async {
    enqueued.add(task as DownloadTask);
    return true;
  }

  @override
  Future<Task?> taskForId(String taskId) async {
    for (final t in enqueued) {
      if (t.taskId == taskId && !canceled.contains(taskId)) return t;
    }
    return null;
  }

  @override
  Future<List<(String, String)>> configure({
    dynamic globalConfig,
    dynamic androidConfig,
    dynamic iOSConfig,
    dynamic desktopConfig,
  }) async => [];

  @override
  Future<void> start({
    bool doTrackTasks = true,
    bool markDownloadedComplete = true,
    bool doRescheduleKilledTasks = true,
    bool autoCleanDatabase = false,
  }) async {}

  @override
  FileDownloader registerCallbacks({
    String group = 'default',
    TaskStatusCallback? taskStatusCallback,
    TaskProgressCallback? taskProgressCallback,
    TaskNotificationTapCallback? taskNotificationTapCallback,
  }) => this;

  @override
  Future<bool> pause(DownloadTask task) async {
    paused.add(task.taskId);
    return true;
  }

  @override
  Future<bool> resume(DownloadTask task) async {
    resumed.add(task.taskId);
    return true;
  }

  @override
  Future<bool> cancelTasksWithIds(Iterable<String> taskIds) async {
    canceled.addAll(taskIds);
    return true;
  }

  @override
  FileDownloader configureNotificationForGroup(
    String group, {
    TaskNotification? running,
    TaskNotification? complete,
    TaskNotification? error,
    TaskNotification? paused,
    TaskNotification? canceled,
    TaskNotification? waitingToRetry,
    bool progressBar = false,
    bool tapOpensFile = false,
    String groupNotificationId = '',
  }) {
    groupNotificationIds[group] = groupNotificationId;
    return this;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeDatabase implements Database {
  final records = <TaskRecord>[];
  final deleted = <String>[];

  @override
  Future<List<TaskRecord>> allRecords({String? group}) async => [...records];

  @override
  Future<TaskRecord?> recordForId(String taskId) async {
    for (final r in records) {
      if (r.taskId == taskId) return r;
    }
    return null;
  }

  @override
  Future<void> deleteRecordWithId(String taskId) async {
    deleted.add(taskId);
    records.removeWhere((r) => r.taskId == taskId);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// A kind of download that only counts what reaches it.
class _CountingHandler implements DownloadHandler {
  int away = 0;
  int updated = 0;

  @override
  String get group => 'counting';

  @override
  final notifications = (
    running: const TaskNotification('x', 'x'),
    complete: const TaskNotification('x', 'x'),
    error: const TaskNotification('x', 'x'),
    paused: const TaskNotification('x', 'x'),
    groupNotificationId: 'counting',
  );

  @override
  Future<void> onUpdate(TaskUpdate update) async => updated++;

  @override
  Future<void> onFinishedWhileAway(DownloadTask task) async => away++;
}

final _bytes = utf8.encode('the model file');

ModelManifest _manifest(String sha, {Uri? url}) => ModelManifest.fromJson({
  'id': recitationModelId,
  'version': '7',
  'license': 'CC-BY-4.0',
  'engine': 'sherpa-onnx-nemo-ctc',
  'files': [
    {
      'name': 'tokens.txt',
      'url': '${url ?? 'https://example.org/tokens.txt'}',
      'sha256': sha,
      'bytes': _bytes.length,
    },
  ],
});

const _reciter = ReciterRow(
  id: 7,
  nameAr: 'المنشاوي',
  nameEn: 'Minshawi',
  style: 'murattal',
  folderUrl: 'https://host/minshawi/',
  sourceId: 1,
  riwaya: 'hafs',
);

/// Waits (on real file work) until [n] tasks are queued.
Future<void> _queued(FakeDownloader fake, [int n = 1]) async {
  for (var i = 0; i < 200 && fake.enqueued.length < n; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}

void main() {
  test('a finished download is reported once, not at every start', () async {
    final fake = FakeDownloader();
    final task = DownloadTask(
      url: 'https://example.org/a.mp3',
      filename: 'a.mp3',
      baseDirectory: BaseDirectory.applicationSupport,
      directory: 'counting',
      group: 'counting',
    );
    fake.db.records.add(TaskRecord(task, TaskStatus.complete, 1, 100));
    final notices = DownloadNotices(
      window: const Duration(milliseconds: 10),
      maxWait: const Duration(milliseconds: 10),
    );
    var shown = 0;
    notices.attach((_) => shown++);
    final handler = _CountingHandler();
    final first = BackgroundDownloads(downloader: fake, notices: notices);
    first.register(handler);
    await first.start();
    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(handler.away, 1);
    expect(shown, 1);
    expect(fake.db.records, isEmpty);
    // The next start has nothing left to report.
    final second = BackgroundDownloads(
      downloader: FakeDownloader(),
      notices: notices,
    );
    second.register(handler);
    await second.start();
    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(handler.away, 1);
    expect(shown, 1);
  });

  test(
    'a download that completes in the app is not reported again at start',
    () async {
      final fake = FakeDownloader();
      final task = DownloadTask(
        url: 'https://example.org/b.mp3',
        filename: 'b.mp3',
        baseDirectory: BaseDirectory.applicationSupport,
        directory: 'counting',
        group: 'counting',
      );
      final notices = DownloadNotices(
        window: const Duration(milliseconds: 10),
        maxWait: const Duration(milliseconds: 10),
      );
      var shown = 0;
      notices.attach((_) => shown++);
      final handler = _CountingHandler();
      final downloads = BackgroundDownloads(downloader: fake, notices: notices);
      downloads.register(handler);
      await downloads.start();
      fake.send(TaskStatusUpdate(task, TaskStatus.complete));
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(shown, 1);
      expect(fake.db.deleted, contains(task.taskId));
    },
  );

  test('Android without notifications: a user-initiated task is not run '
      'as a user-initiated job (it would hang the app)', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final fake = FakeDownloader();
    final downloads = BackgroundDownloads(downloader: fake);
    await downloads.enqueue(
      DownloadTask(
        url: 'https://example.com/model.onnx',
        filename: 'model.onnx',
        transferHints: {TransferHint.userInitiated},
      ),
    );
    expect(fake.enqueued.single.priority, isNot(0));
  });

  late Directory tmp;
  late FakeDownloader fake;
  late BackgroundDownloads downloads;
  late BackgroundModelDownload model;
  late BackgroundRecitations recitations;

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('bg_downloads');
    fake = FakeDownloader();
    downloads = BackgroundDownloads(downloader: fake);
    model = BackgroundModelDownload(
      downloads: downloads,
      modelStore: () async => ModelStore(Directory(p.join(tmp.path, 'm'))),
      supportDir: () async => tmp,
    );
    recitations = BackgroundRecitations(
      downloads: downloads,
      files: AudioFiles(tmp),
      supportDir: () async => tmp,
    );
  });

  tearDown(() => tmp.deleteSync(recursive: true));

  test(
    'the model is enqueued as a background task, checked, installed',
    () async {
      final m = _manifest(sha256.convert(_bytes).toString());
      final done = model.download(m);
      await _queued(fake);

      expect(fake.enqueued, hasLength(1));
      final task = fake.enqueued.single;
      expect(task.group, BackgroundModelDownload.kGroup);
      expect(task.url, 'https://example.org/tokens.txt');
      expect(task.baseDirectory, BaseDirectory.applicationSupport);
      expect(downloads.tasks.value.keys, [task.taskId]);
      expect(model.active?.version, '7');

      // The system finishes it while the app is away from the sheet.
      File(p.join(tmp.path, task.directory, task.filename))
        ..createSync(recursive: true)
        ..writeAsBytesSync(_bytes);
      await model.onUpdate(TaskStatusUpdate(task, TaskStatus.complete));

      final installed = await done;
      expect(installed.manifest.version, '7');
      expect(downloads.tasks.value, isEmpty);
      expect(model.installs.value, 1);
    },
  );

  test('the model\'s files share one notification, as recitations do', () {
    // A model is several files; one notification per file showed the same
    // title twice in the shade.
    expect(
      fake.groupNotificationIds[BackgroundModelDownload.kGroup],
      BackgroundModelDownload.kGroup,
    );
    expect(
      fake.groupNotificationIds[BackgroundRecitations.kGroup],
      BackgroundRecitations.kGroup,
    );
  });

  test('a model file that does not match its checksum is refused', () async {
    final m = _manifest('0' * 64);
    final done = model.download(m);
    await _queued(fake);
    final task = fake.enqueued.single;
    File(p.join(tmp.path, task.directory, task.filename))
      ..createSync(recursive: true)
      ..writeAsBytesSync(_bytes);
    await model.onUpdate(TaskStatusUpdate(task, TaskStatus.complete));
    await expectLater(done, throwsA(isA<ModelChecksumMismatch>()));
  });

  test('cancelling the model cancels its tasks', () async {
    final cancel = ModelDownloadCancel();
    final done = model.download(
      _manifest(sha256.convert(_bytes).toString()),
      cancel: cancel,
    );
    await _queued(fake);
    cancel.cancel();
    await expectLater(done, throwsA(isA<ModelDownloadCancelled>()));
    expect(fake.canceled, [fake.enqueued.single.taskId]);
    expect(downloads.tasks.value, isEmpty);
  });

  test('a whole recitation is 114 background tasks, the other host on '
      'failure', () async {
    await recitations.enqueueAll(
      _reciter,
      urls: (s) => surahUrls(_reciter, s),
      displayName: 'المنشاوي',
    );
    expect(fake.enqueued, hasLength(114));
    expect(
      fake.enqueued.every((t) => t.group == BackgroundRecitations.kGroup),
      isTrue,
    );
    expect(recitations.queued(7, 1), isTrue);

    final first = fake.enqueued.first;
    await recitations.onUpdate(TaskStatusUpdate(first, TaskStatus.failed));
    expect(fake.enqueued.last.url, surahUrls(_reciter, 1)[1].toString());

    // A finished surah lands where the player looks for it.
    final t = fake.enqueued.last;
    File(p.join(tmp.path, t.directory, t.filename))
      ..createSync(recursive: true)
      ..writeAsBytesSync([1, 2, 3]);
    await recitations.onUpdate(TaskStatusUpdate(t, TaskStatus.complete));
    expect(recitations.files.has(7, 1), isTrue);
    expect(recitations.queued(7, 1), isFalse);
  });

  group('from the storage, then the old host:', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    const files = 'https://files.altibyan.app';
    const old = 'https://tibyan.ahmedhelal.dev';
    const server = 'https://altibyan.app';
    const spec = PagePackSpec.madina1405;
    final path = Uri.parse(spec.url).path;

    test('a pack, then its original source', () async {
      await downloads.start();
      final packs = BackgroundPacks(root: tmp, downloads: downloads);
      await packs.enqueue(spec, 'x');
      for (var i = 0; i < 3; i++) {
        fake.send(TaskStatusUpdate(fake.enqueued.last, TaskStatus.notFound));
        await pumpEventQueue();
      }
      expect(fake.enqueued.map((t) => t.url), [
        '$files$path',
        '$old$path',
        spec.fallbacks.single,
      ]);
      expect(fake.enqueued.map((t) => t.taskId).toSet(), {spec.id});
    });

    test('a pack begun by 2.0.5 from the server goes on', () async {
      await downloads.start();
      final packs = BackgroundPacks(root: tmp, downloads: downloads);
      await packs.onUpdate(
        TaskStatusUpdate(
          DownloadTask(
            taskId: spec.id,
            url: '$server$path',
            filename: '${spec.id}.zip',
            group: BackgroundPacks.kGroup,
            metaData: '0',
          ),
          TaskStatus.failed,
        ),
      );
      expect(fake.enqueued.single.url, '$files$path');
    });

    test('a pack that is damaged on the storage comes from the old host, '
        'and is refused there too', () async {
      await downloads.start();
      final packs = BackgroundPacks(root: tmp, downloads: downloads);
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (call) async => tmp.path,
          );
      final phases = <PackPhase>[];
      packs.progress.listen((e) => phases.add(e.$2.phase));
      await packs.enqueue(spec, 'x');
      for (final host in [files, old]) {
        final t = fake.enqueued.last;
        expect(t.url, '$host$path');
        expect(phases, isNot(contains(PackPhase.failed)));
        final f = File(await t.filePath())
          ..createSync(recursive: true)
          ..writeAsBytesSync([1]);
        await packs.onUpdate(TaskStatusUpdate(t, TaskStatus.complete));
        expect(f.existsSync(), isFalse);
      }
      await pumpEventQueue();
      expect(fake.enqueued, hasLength(2));
      expect(phases.last, PackPhase.failed);
    });

    test('a surah begun by 2.0.5 goes on, and is kept when it ends', () async {
      final [f, o, source] = surahUrls(_reciter, 1);
      DownloadTask before(int i) => DownloadTask(
        taskId: BackgroundRecitations.taskIdFor(7, 1),
        url: i == 0 ? '$server${f.path}' : '$source',
        filename: '7-1.mp3',
        directory: BackgroundRecitations.folder,
        baseDirectory: BaseDirectory.applicationSupport,
        group: BackgroundRecitations.kGroup,
        metaData: jsonEncode({
          'r': 7,
          's': 1,
          'u': ['$server${f.path}', '$source'],
          'i': i,
        }),
      );
      await recitations.onUpdate(
        TaskStatusUpdate(before(0), TaskStatus.failed),
      );
      expect(fake.enqueued.single.url, '$f');
      await recitations.onUpdate(
        TaskStatusUpdate(fake.enqueued.last, TaskStatus.notFound),
      );
      expect(fake.enqueued.last.url, '$o');
      await recitations.onUpdate(
        TaskStatusUpdate(before(1), TaskStatus.failed),
      );
      expect(fake.enqueued, hasLength(2), reason: 'it was the last');

      File(p.join(tmp.path, BackgroundRecitations.folder, '7-1.mp3'))
        ..createSync(recursive: true)
        ..writeAsBytesSync([1, 2, 3]);
      await recitations.onFinishedWhileAway(before(0));
      expect(recitations.files.has(7, 1), isTrue);
    });

    test(
      'the model: the next host when one fails or its file is wrong',
      () async {
        await downloads.start();
        final url = Uri.parse('$old/mirror/recitation-models/x/7/model.onnx');
        final m = _manifest(sha256.convert(_bytes).toString(), url: url);
        final done = model.download(m);
        await _queued(fake);
        expect(fake.enqueued.single.url, '$files${url.path}');
        final first = fake.enqueued.single;
        File(p.join(tmp.path, first.directory, first.filename))
          ..createSync(recursive: true)
          ..writeAsBytesSync([0]);
        fake.send(TaskStatusUpdate(first, TaskStatus.complete));
        await _queued(fake, 2);
        expect(fake.enqueued.last.url, '$url');
        fake.send(TaskStatusUpdate(fake.enqueued.last, TaskStatus.failed));
        await expectLater(done, throwsA(isA<ModelDownloadException>()));
        expect(fake.enqueued, hasLength(2));
      },
    );
  });

  test('a finished file that is not the one the timing was made for is not '
      'kept', () async {
    const naina = ReciterRow(
      id: 18,
      nameAr: 'أحمد نعينع',
      nameEn: 'Ahmad Naina',
      style: 'murattal',
      folderUrl: 'https://cdn.mp3quran.net/audio/ahmad-naina/r1/',
      sourceId: 10,
      riwaya: 'hafs',
    );
    await recitations.enqueueAll(
      naina,
      urls: (s) => surahUrls(naina, s),
      displayName: 'نعينع',
    );
    final yusuf = fake.enqueued.singleWhere((t) => t.url.endsWith('/012.mp3'));
    expect(isMirrorUrl(Uri.parse(yusuf.url)), isTrue);
    final f = File(p.join(tmp.path, yusuf.directory, yusuf.filename))
      ..createSync(recursive: true)
      ..writeAsBytesSync([1, 2, 3]);
    await recitations.onUpdate(TaskStatusUpdate(yusuf, TaskStatus.complete));
    expect(f.existsSync(), isFalse);
    expect(recitations.files.has(18, 12), isFalse);
  });

  test('a model download that failed is retried as a new task', () async {
    await downloads.start();
    final m = _manifest(sha256.convert(_bytes).toString());
    final first = model.download(m);
    await _queued(fake);
    final task = fake.enqueued.single;
    fake.send(TaskStatusUpdate(task, TaskStatus.failed));
    await expectLater(first, throwsA(isA<ModelDownloadException>()));
    expect(downloads.tasks.value[task.taskId]?.status, TaskStatus.failed);
    expect(model.active?.version, '7');

    await model.retry();
    await _queued(fake, 2);
    expect(fake.enqueued, hasLength(2));
    expect(fake.enqueued.last.taskId, task.taskId);
    expect(downloads.tasks.value[task.taskId]?.status, TaskStatus.enqueued);
  });

  test('a reciter is cancelled, and its failed surahs retried', () async {
    await downloads.start();
    await recitations.enqueueAll(
      _reciter,
      urls: (s) => [surahUrls(_reciter, s).last],
      displayName: 'المنشاوي',
    );
    final first = fake.enqueued.first;
    fake.send(TaskStatusUpdate(first, TaskStatus.failed));
    await pumpEventQueue();
    expect(recitations.failed(7, 1), isTrue);

    await recitations.retryReciter(7);
    expect(fake.enqueued, hasLength(115));
    expect(recitations.queued(7, 1), isTrue);

    await recitations.cancelReciter(7);
    expect(fake.canceled, hasLength(114));
    expect(downloads.tasks.value, isEmpty);
  });

  test('a reciter is paused (waiting surahs held) and resumed', () async {
    await downloads.start();
    await recitations.enqueueAll(
      _reciter,
      urls: (s) => surahUrls(_reciter, s),
      displayName: 'المنشاوي',
    );
    final first = fake.enqueued.first;
    fake.send(TaskProgressUpdate(first, .5, 1000));
    await pumpEventQueue();

    await recitations.pauseReciter(7);
    await pumpEventQueue();
    expect(fake.paused, [first.taskId]);
    fake.send(TaskStatusUpdate(first, TaskStatus.paused));
    // The system reports the held ones cancelled: they stay listed.
    for (final t in fake.enqueued.skip(1)) {
      fake.send(TaskStatusUpdate(t, TaskStatus.canceled));
    }
    await pumpEventQueue();
    expect(recitations.paused(7), isTrue);
    expect(downloads.tasks.value, hasLength(114));

    await recitations.resumeReciter(7);
    expect(fake.resumed, [first.taskId]);
    expect(fake.enqueued, hasLength(114 + 113));
    expect(recitations.paused(7), isFalse);
  });

  testWidgets('the Downloads screen lists the model and the recitation', (
    tester,
  ) async {
    final registry = (await tester.runAsync(
      () => ThemeRegistry.load(rootBundle),
    ))!;
    await tester.runAsync(() async {
      unawaited(
        model
            .download(_manifest(sha256.convert(_bytes).toString()))
            .then((_) {}, onError: (_) {}),
      );
      while (fake.enqueued.isEmpty) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      await recitations.enqueue(
        _reciter,
        1,
        urls: surahUrls(_reciter, 1),
        displayName: 'المنشاوي',
      );
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          backgroundDownloadsProvider.overrideWithValue(downloads),
          backgroundModelDownloadProvider.overrideWithValue(model),
          backgroundRecitationsProvider.overrideWithValue(recitations),
        ],
        child: MaterialApp(
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildTheme(
            style: registry.byId(registry.defaultStyleId),
            mode: ThemeModeId.light,
            uiFont: UiFont.changa,
          ),
          home: const Scaffold(body: BackgroundDownloadsList()),
        ),
      ),
    );
    await tester.pump();

    expect(
      find.byKey(const ValueKey('downloads-tasmee-model')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('downloads-reciter-7')), findsOneWidget);
    expect(find.text('المنشاوي'), findsOneWidget);

    // Cancel from the list.
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('downloads-reciter-7')),
        matching: find.byIcon(Icons.close),
      ),
    );
    await tester.runAsync(pumpEventQueue);
    await tester.pump();
    expect(find.byKey(const ValueKey('downloads-reciter-7')), findsNothing);
  });

  test('a download stopped because Wi‑Fi went (mobile data, Wi‑Fi only) '
      'waits again instead of being dropped', () async {
    await downloads.start();
    final seen = <TaskStatus>[];
    downloads.register(_Spy('packs', seen));
    var gone = true;
    downloads.networkGone = () async => gone;
    final task = DownloadTask(
      taskId: 'pages-x',
      url: 'https://h/x.zip',
      filename: 'x.zip',
      group: 'packs',
    );
    await downloads.enqueue(task);
    fake.send(TaskStatusUpdate(task, TaskStatus.failed));
    await Future<void>.delayed(Duration.zero);
    expect(fake.enqueued, hasLength(2), reason: 'queued again');
    expect(downloads.tasks.value['pages-x']?.status, TaskStatus.enqueued);
    expect(seen, [TaskStatus.enqueued]);

    // A failure on a usable network is still a failure.
    gone = false;
    fake.send(TaskStatusUpdate(task, TaskStatus.failed));
    await Future<void>.delayed(Duration.zero);
    expect(fake.enqueued, hasLength(2));
    expect(downloads.tasks.value['pages-x']?.status, TaskStatus.failed);
    expect(seen.last, TaskStatus.failed);
  });

  test('allowing mobile data queues waiting tasks again (a user-initiated '
      'job keeps the network it was queued with)', () async {
    await downloads.start();
    final seen = <TaskStatus>[];
    downloads.register(_Spy('packs', seen));
    final task = DownloadTask(
      taskId: 'pages-y',
      url: 'https://h/y.zip',
      filename: 'y.zip',
      group: 'packs',
    );
    await downloads.enqueue(task);
    await downloads.requeueWaiting();
    expect(fake.canceled, ['pages-y']);
    expect(fake.enqueued, hasLength(2));
    // The cancellation the system reports is not an end.
    fake.send(TaskStatusUpdate(task, TaskStatus.canceled));
    await Future<void>.delayed(Duration.zero);
    expect(seen, isEmpty);
    expect(downloads.tasks.value['pages-y']?.status, TaskStatus.enqueued);
  });

  test('a download the system cancelled as Wi‑Fi went waits again; one the '
      'reader cancelled ends', () async {
    await downloads.start();
    final seen = <TaskStatus>[];
    downloads.register(_Spy('packs', seen));
    downloads.networkGone = () async => true;
    final task = DownloadTask(
      taskId: 'pages-z',
      url: 'https://h/z.zip',
      filename: 'z.zip',
      group: 'packs',
    );
    await downloads.enqueue(task);
    fake.send(TaskStatusUpdate(task, TaskStatus.canceled));
    await Future<void>.delayed(Duration.zero);
    expect(fake.enqueued, hasLength(2));
    expect(downloads.tasks.value['pages-z']?.status, TaskStatus.enqueued);

    await downloads.cancel(['pages-z']);
    fake.send(TaskStatusUpdate(task, TaskStatus.canceled));
    await Future<void>.delayed(Duration.zero);
    expect(fake.enqueued, hasLength(2));
    expect(downloads.tasks.value, isNot(contains('pages-z')));
    expect(seen.last, TaskStatus.canceled);
  });

  test('a task the downloader forgot (stopped as the network changed) is '
      'queued again', () async {
    await downloads.start();
    downloads.register(_Spy('packs', []));
    final task = DownloadTask(
      taskId: 'pages-w',
      url: 'https://h/w.zip',
      filename: 'w.zip',
      group: 'packs',
    );
    await downloads.enqueue(task);
    await downloads.recoverLost();
    expect(fake.enqueued, hasLength(1), reason: 'still known: left alone');
    fake.canceled.add('pages-w'); // the downloader no longer knows it
    await downloads.recoverLost();
    expect(fake.enqueued, hasLength(2));
    expect(downloads.tasks.value['pages-w']?.status, TaskStatus.enqueued);
  });
  test('a quiet kind (the adhan fetched on its own) raises no toast', () async {
    final notices = DownloadNotices(
      window: Duration.zero,
      maxWait: Duration.zero,
    );
    final shown = <DownloadNotice>[];
    notices.attach(shown.add);
    final quiet = BackgroundDownloads(downloader: fake, notices: notices);
    await quiet.start();
    quiet.register(_Spy('adhan-preview', []));
    final task = DownloadTask(
      taskId: 'adhan-refaat',
      url: 'https://h/refaat.mp3',
      filename: 'refaat.mp3',
      group: 'adhan-preview',
      displayName: 'refaat',
    );
    await quiet.enqueue(task);
    fake.send(TaskStatusUpdate(task, TaskStatus.complete));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(shown, isEmpty);
  });
}

class _Spy implements DownloadHandler {
  _Spy(this.group, this.seen);
  @override
  final String group;
  final List<TaskStatus> seen;
  @override
  get notifications => null;
  @override
  Future<void> onUpdate(TaskUpdate update) async {
    if (update is TaskStatusUpdate) seen.add(update.status);
  }

  @override
  Future<void> onFinishedWhileAway(DownloadTask task) async {}
}
