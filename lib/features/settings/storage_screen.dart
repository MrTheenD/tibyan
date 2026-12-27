import 'package:flutter/material.dart';

import '../../core/ui/confirm_delete_download.dart';

import '../../core/ui/app_toast.dart';

import '../../core/ui/look_kit.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../audio/recitation.dart';
import '../books/books_providers.dart';
import '../content_extras/english_tafsir.dart';
import '../books/presentation/book_section.dart' show bookKindTitle;
import '../mushaf/data/page_pack.dart';
import '../mushaf/mushaf_providers.dart';
import '../mushaf/presentation/widgets/illuminated_frame.dart'
    show NumberFormatter;
import 'storage.dart';
import '../../core/ui/responsive.dart';
import '../../core/ui/meta_separator.dart';

final _storageProvider = FutureProvider.autoDispose<List<StorageEntry>>((ref) {
  ref.watch(packInstallsProvider);
  return scanStorage(ref.watch(packRootProvider).path);
});

/// «التخزين والتنزيلات»: what the app downloaded, with sizes, and a way to
/// delete it (everything downloaded can be downloaded again).
class StorageScreen extends ConsumerWidget {
  const StorageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    final entries = ref.watch(_storageProvider);
    final digits = NumberFormatter(Localizations.localeOf(context));
    final reciters = ref.watch(allRecitersProvider).value ?? const [];
    final books = ref.watch(bookPackSpecsProvider);
    final packsDir = ref.watch(packsDirProvider);
    final notInstalled = [
      for (final b in books)
        if (!bookInstaller(packsDir, b).isInstalled) b,
    ];
    final downloads = notInstalled.isEmpty
        ? const <String, PackProgress>{}
        : ref.watch(bookDownloadsProvider);

    String size(int bytes) => l.storageSize(
      digits.decimal((bytes / 1e6).toStringAsFixed(bytes < 1e7 ? 1 : 0)),
    );

    String name(StorageEntry e) {
      switch (e.kind) {
        case StorageKind.pack:
          if (e.id == PagePackSpec.semantic.id) return l.storageSemantic;
          for (final b in books) {
            if (b.id == e.id) return l.storageBook(b.title);
          }
          for (final b in ref.read(englishTafsirSpecsProvider)) {
            if (b.id == e.id) return l.storageBook(b.title);
          }
          for (final ed in ref.read(availableEditionsProvider)) {
            if (PagePackSpec.of(ed).isNamed(e.id)) return editionName(l, ed);
          }
          return e.id;
        case StorageKind.audio:
          final r = reciters.where((r) => '${r.id}' == e.id).firstOrNull;
          if (r == null) return '${l.storageUnknown} (${e.id})';
          return l.storageAudioOf(
            Localizations.localeOf(context).languageCode == 'ar'
                ? r.nameAr
                : r.nameEn,
          );
        case StorageKind.timing:
          return l.storageTiming;
        case StorageKind.partial:
          return l.storagePartial;
      }
    }

    // A book pack says what kind of book it is.
    String? bookKind(StorageEntry e) {
      if (e.kind != StorageKind.pack) return null;
      for (final b in books) {
        if (b.id == e.id) return bookKindTitle(l, b.kind);
      }
      return null;
    }

    // The edition that ships with the app is put back at launch.
    bool bundled(StorageEntry e) =>
        e.kind == StorageKind.pack && e.id == PagePackSpec.madina1441.id;

    Future<void> remove(StorageEntry e) async {
      final messenger = ScaffoldMessenger.of(context);
      // The screen may be left while the question is open.
      final app = ProviderScope.containerOf(context, listen: false);
      final ok = await confirmDeleteDownload(
        context,
        name: name(e),
        bytes: e.bytes,
      );
      if (ok != true) return;
      final freed = deleteEntry(e);
      app.read(audioFilesProvider).changes.value++;
      app.read(packInstallsProvider.notifier).changed();
      app.invalidate(_storageProvider);
      messenger.showSnackBar(
        appToast(content: Text(l.storageFreed(size(freed)))),
      );
    }

    return LookScaffold(
      maxWidth: ContentWidth.text,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            LookTopBar(title: l.storageTitle),
            Expanded(
              child: entries.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => const SizedBox.shrink(),
                data: (list) {
                  final total = list.fold<int>(0, (s, e) => s + e.bytes);
                  final sorted = [...list]
                    ..sort((a, b) {
                      final k = a.kind.index.compareTo(b.kind.index);
                      return k != 0 ? k : b.bytes.compareTo(a.bytes);
                    });
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                    children: [
                      Text(l.storageIntro, style: TextStyle(color: t.muted)),
                      const SizedBox(height: 12),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          l.storageTotal(size(total)),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (sorted.isEmpty) Text(l.storageEmpty),
                      for (final e in sorted)
                        Card(
                          child: ListTile(
                            title: Text(name(e)),
                            subtitle: MetaText(
                              e.kind == StorageKind.partial
                                  ? '${size(e.bytes)} · ${l.storagePartialHint}'
                                  : bundled(e)
                                  ? '${size(e.bytes)} · ${l.storageBundled}'
                                  : [size(e.bytes), ?bookKind(e)].join(' · '),
                              style: TextStyle(color: t.muted),
                            ),
                            trailing: bundled(e)
                                ? null
                                : e.kind == StorageKind.partial
                                ? TextButton(
                                    onPressed: () => remove(e),
                                    child: Text(l.storageClean),
                                  )
                                : IconButton(
                                    tooltip: '${l.delete} ${name(e)}',
                                    icon: const Icon(Icons.delete_outline),
                                    onPressed: () => remove(e),
                                  ),
                          ),
                        ),
                      if (notInstalled.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Semantics(
                          header: true,
                          child: Text(
                            l.storageBooksAvailable,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        for (final b in notInstalled)
                          _BookOffer(
                            title: l.storageBook(b.title),
                            size:
                                '${size(b.bytes)} · ${bookKindTitle(l, b.kind)}',
                            progress: downloads[b.id],
                            onDownload: () => ref
                                .read(bookDownloadsProvider.notifier)
                                .start(b),
                          ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A reviewed book pack that is not on the device yet.
class _BookOffer extends StatelessWidget {
  const _BookOffer({
    required this.title,
    required this.size,
    required this.progress,
    required this.onDownload,
  });

  final String title;
  final String size;
  final PackProgress? progress;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    final digits = NumberFormatter(Localizations.localeOf(context));
    final phase = progress?.phase ?? PackPhase.idle;
    final busy =
        phase == PackPhase.downloading ||
        phase == PackPhase.verifying ||
        phase == PackPhase.installing;
    final status = switch (phase) {
      PackPhase.downloading => l.semanticPackDownloading(
        digits((progress!.fraction * 100).round()),
      ),
      PackPhase.verifying || PackPhase.installing => l.semanticPackVerifying,
      PackPhase.failed => l.semanticPackFailed,
      _ => size,
    };
    return Card(
      child: ListTile(
        title: Text(title),
        subtitle: Semantics(
          liveRegion: busy,
          child: MetaText(status, style: TextStyle(color: t.muted)),
        ),
        trailing: busy
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              )
            : TextButton(
                onPressed: onDownload,
                child: Text(l.bookPackDownload),
              ),
      ),
    );
  }
}
