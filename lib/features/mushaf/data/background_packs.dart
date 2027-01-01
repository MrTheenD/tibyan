import 'dart:async';
import 'dart:io';

import 'package:background_downloader/background_downloader.dart';

import '../../../core/downloads/background_downloads.dart';
import '../../../core/downloads/download_registry.dart';
import '../../books/data/book_pack.dart';
import '../../content_extras/english_tafsir.dart';
import '../../content_extras/tafsir_library.dart' show tafsirLibraryPacks;
import 'page_pack.dart';

/// The pack the background downloader knows as [id]: a page pack, a book
/// pack, an English tafsir pack or a tafsir library pack (all installed by
/// the same code). A
/// finished download of an id not found here is never installed.
PagePackSpec? downloadablePackSpec(String id) {
  for (final s in [
    ...PagePackSpec.all,
    for (final b in BookPackSpec.all) b.pack,
    for (final t in TafsirTextPackSpec.english) t.pack,
    // «مكتبة التفاسير»: without these a finished download was never
    // installed, and its row kept spinning.
    for (final t in tafsirLibraryPacks) t.pack,
  ]) {
    if (s.id == id) return s;
  }
  return null;
}

/// Page packs downloaded by the system (WorkManager / a user-initiated job
/// on Android, a background URLSession on iOS), so a download goes on when
/// the reader leaves the app, with a notification while it runs and when
/// it ends. The app checks and installs a finished pack when it next runs.
class BackgroundPacks implements DownloadHandler {
  BackgroundPacks({
    required this.root,
    required BackgroundDownloads downloads,
    this.registry,
  }) : _downloads = downloads,
       _dl = downloads.dl {
    downloads.register(this);
  }

  /// «التحميلات» across devices: which packs this one has.
  final DownloadRegistry? registry;

  /// The kind of download [spec] is for the cross-device registry.
  static DownloadKind kindOf(PagePackSpec spec) {
    if (BookPackSpec.all.any((b) => b.pack.id == spec.id)) {
      return DownloadKind.book;
    }
    if (spec.id.startsWith('pages-')) return DownloadKind.pack;
    return DownloadKind.tafsir;
  }

  static const kGroup = 'packs';

  /// Where packs are installed (same as [PagePackInstaller.root]).
  final Directory root;
  final BackgroundDownloads _downloads;
  final FileDownloader _dl;

  final _progress = StreamController<(String, PackProgress)>.broadcast();
  final _installing = <String>{};

  /// Progress of each pack, keyed by pack id.
  Stream<(String, PackProgress)> get progress => _progress.stream;

  /// Notification texts, in the interface language.
  static ({String running, String complete, String error, String paused})
  texts = (
    running: 'تحميل صفحات المصحف',
    complete: 'اكتمل تحميل المصحف',
    error: 'تعذّر تحميل المصحف',
    paused: 'التحميل متوقف مؤقتا',
  );

  @override
  String get group => kGroup;

  @override
  get notifications => (
    running: TaskNotification(texts.running, '{displayName}'),
    complete: TaskNotification(texts.complete, '{displayName}'),
    error: TaskNotification(texts.error, '{displayName}'),
    paused: TaskNotification(texts.paused, '{displayName}'),
    groupNotificationId: '',
  );

  /// Starts the app's background downloads (see [BackgroundDownloads.start]):
  /// packs that finished while the app was closed are installed now.
  Future<void> start() => _downloads.start();

  @override
  Future<void> onFinishedWhileAway(DownloadTask task) => _install(task);

  PagePackSpec? _spec(String id) => downloadablePackSpec(id);

  PagePackInstaller _installer(PagePackSpec spec) =>
      PagePackInstaller(root: root, spec: spec);

  /// Queues the small update of each installed pack of [names] that has one
  /// ([PagePackSpec.update]); the older version is read until it lands.
  Future<void> updateInstalled(Map<PagePackSpec, String> names) async {
    for (final MapEntry(key: spec, value: name) in names.entries) {
      final update = spec.update;
      if (update != null && _installer(spec).needsUpdate) {
        await enqueue(update, name);
      }
    }
  }

  /// Queues a pack (from the first of its [PagePackSpec.sources]; the next
  /// on failure).
  /// Nothing happens when it is installed or already running; a paused
  /// one resumes.
  Future<void> enqueue(PagePackSpec spec, String displayName) async {
    if (_installer(spec).isInstalled) {
      _progress.add((spec.id, const PackProgress(PackPhase.installed)));
      return;
    }
    final existing = await _dl.taskForId(spec.id);
    if (existing != null) {
      if (existing is DownloadTask) await _dl.resume(existing);
      return;
    }
    await _downloads.enqueue(_task(spec, displayName, 0));
  }

  DownloadTask _task(PagePackSpec spec, String displayName, int source) =>
      DownloadTask(
        taskId: spec.id,
        url: spec.sources[source],
        filename: '${spec.id}.zip',
        directory: 'pack-downloads',
        baseDirectory: BaseDirectory.applicationSupport,
        group: kGroup,
        updates: Updates.statusAndProgress,
        allowPause: true,
        retries: 3,
        displayName: displayName,
        transferHints: {TransferHint.userInitiated, TransferHint.largeFile},
      );

  /// Pauses a running pack; one still waiting for a free slot (three run
  /// at once) cannot be paused by the system, so it leaves the queue.
  Future<void> pause(PagePackSpec spec) async {
    final r = await _dl.database.recordForId(spec.id);
    if (r?.status == TaskStatus.enqueued ||
        r?.status == TaskStatus.waitingToRetry) {
      await _downloads.hold(spec.id);
      _progress.add((spec.id, const PackProgress(PackPhase.idle)));
      return;
    }
    final t = await _dl.taskForId(spec.id);
    if (t is DownloadTask) await _dl.pause(t);
  }

  /// Stops a pack's download and drops what it had received.
  Future<void> cancel(PagePackSpec spec) async {
    await _downloads.cancel([spec.id]);
    _progress.add((spec.id, const PackProgress(PackPhase.idle)));
  }

  /// Deletes an installed pack and its download record, so its row reads
  /// «available to download» and a new download starts from zero.
  Future<void> remove(PagePackSpec spec) async {
    _installer(spec).uninstall();
    await registry?.remove(kindOf(spec), spec.id);
    // Cancelling also forgets the task's record (a finished one too).
    await _downloads.cancel([spec.id]);
    _progress.add((spec.id, const PackProgress(PackPhase.idle)));
  }

  Future<void> resume(PagePackSpec spec) async {
    final t = await _dl.taskForId(spec.id);
    if (t is DownloadTask) await _dl.resume(t);
  }

  /// The latest known state of a pack, from the downloader's records.
  Future<PackProgress> stateOf(PagePackSpec spec) async {
    if (_installer(spec).isInstalled) {
      return const PackProgress(PackPhase.installed);
    }
    final r = await _dl.database.recordForId(spec.id);
    if (r == null) return const PackProgress(PackPhase.idle);
    final received = (r.progress.clamp(0, 1) * spec.bytes).round();
    return switch (r.status) {
      TaskStatus.enqueued || TaskStatus.waitingToRetry => PackProgress(
        PackPhase.downloading,
        received: received,
        total: spec.bytes,
        queued: true,
      ),
      TaskStatus.running => PackProgress(
        PackPhase.downloading,
        received: received,
        total: spec.bytes,
      ),
      TaskStatus.paused => PackProgress(
        PackPhase.idle,
        received: received,
        total: spec.bytes,
      ),
      TaskStatus.complete => const PackProgress(PackPhase.installing),
      _ => const PackProgress(PackPhase.idle),
    };
  }

  @override
  Future<void> onUpdate(TaskUpdate update) async {
    final task = update.task;
    if (task.group != group || task is! DownloadTask) return;
    final spec = _spec(task.taskId);
    if (spec == null) return;
    switch (update) {
      case TaskProgressUpdate(:final progress):
        if (progress < 0) return;
        _progress.add((
          spec.id,
          PackProgress(
            PackPhase.downloading,
            received: (progress * spec.bytes).round(),
            total: spec.bytes,
          ),
        ));
      case TaskStatusUpdate(:final status, :final exception):
        switch (status) {
          case TaskStatus.enqueued || TaskStatus.waitingToRetry:
            _progress.add((
              spec.id,
              PackProgress(
                PackPhase.downloading,
                total: spec.bytes,
                queued: true,
              ),
            ));
          case TaskStatus.running:
            _progress.add((
              spec.id,
              PackProgress(PackPhase.downloading, total: spec.bytes),
            ));
          case TaskStatus.complete:
            await _install(task);
          case TaskStatus.failed || TaskStatus.notFound:
            // Try the next source, if there is one: the first for a task
            // of an older version, from an address no longer used.
            final next = spec.sources.indexOf(task.url) + 1;
            if (next < spec.sources.length) {
              await _downloads.enqueue(_task(spec, task.displayName, next));
            } else {
              _progress.add((
                spec.id,
                PackProgress(
                  PackPhase.failed,
                  error: exception?.description ?? status.name,
                ),
              ));
            }
          case TaskStatus.paused:
            _progress.add((spec.id, await stateOf(spec)));
          case TaskStatus.canceled:
            _progress.add((spec.id, const PackProgress(PackPhase.idle)));
        }
    }
  }

  Future<void> _install(DownloadTask task) async {
    final spec = _spec(task.taskId);
    if (spec == null || !_installing.add(spec.id)) return;
    try {
      final installer = _installer(spec);
      if (!installer.isInstalled) {
        final file = File(await task.filePath());
        if (!file.existsSync()) {
          throw const FileSystemException('Downloaded pack is missing');
        }
        _progress.add((spec.id, const PackProgress(PackPhase.verifying)));
        await installer.installFrom(file);
      }
      await _downloads.forget(spec.id);
      await registry?.note(kindOf(spec), spec.id, title: task.displayName);
      _progress.add((spec.id, const PackProgress(PackPhase.installed)));
    } on DamagedDownload catch (e) {
      // A wrong copy on one of our hosts: the other's.
      if (await _downloads.enqueueNextMirror(task)) return;
      await _downloads.forget(spec.id);
      _progress.add((spec.id, PackProgress(PackPhase.failed, error: '$e')));
    } catch (e) {
      await _downloads.forget(spec.id);
      _progress.add((spec.id, PackProgress(PackPhase.failed, error: '$e')));
    } finally {
      _installing.remove(spec.id);
    }
  }
}
