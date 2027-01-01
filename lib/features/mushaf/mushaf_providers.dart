import 'dart:async';
import 'dart:io';
import 'dart:ui' show Rect;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart' show ByteData, FontLoader;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../core/db/ayahinfo_database.dart';
import '../../core/db/content_database.dart';
import '../../core/settings/app_settings.dart';
import '../../core/settings/settings_controller.dart';
import '../../core/db/user_database.dart';
import '../../core/downloads/background_downloads.dart';
import '../../core/downloads/download_registry.dart';
import '../../l10n/app_localizations.dart';
import '../audio/timing_updates.dart';
import '../audio/word_timing_packs.dart';
import 'data/background_packs.dart';
import 'data/divine_names.dart';
import 'data/mushaf_repository.dart';
import 'data/pack_ink_fixes.dart';
import 'data/page_pack.dart';
import 'data/riwaya_data.dart';
import 'data/server_riwayat.dart';
import 'data/svg_contours.dart' show svgMarkerBoxes;
import 'data/tajweed_index.dart';
import 'presentation/widgets/illuminated_frame.dart';
import 'presentation/widgets/mushaf_page.dart' show VerseKey, outlineRects;

/// Overridden in `main()` once the bundled database is copied and opened.
final contentDatabaseProvider = Provider<ContentDatabase>(
  (ref) => throw UnimplementedError('contentDatabaseProvider not overridden'),
);

final userDatabaseProvider = Provider<UserDatabase>(
  (ref) => throw UnimplementedError('userDatabaseProvider not overridden'),
);

/// App storage root for downloaded packs; overridden in `main()`.
final packRootProvider = Provider<Directory>(
  (ref) => throw UnimplementedError('packRootProvider not overridden'),
);

/// Corrected timings downloaded from our server; overridden in `main()`.
final timingOverridesProvider = Provider<TimingOverrides>(
  (ref) => const NoTimingOverrides(),
);

/// Word timings kept out of content.db; overridden in `main()` (null in
/// tests, whose content.db may still hold them).
final wordTimingPacksProvider = Provider<WordTimingPacks?>((ref) => null);

final mushafRepositoryProvider = Provider<MushafRepository>(
  (ref) => MushafRepository(
    ref.watch(contentDatabaseProvider),
    ref.watch(timingOverridesProvider),
    ref.watch(wordTimingPacksProvider),
  ),
);

final surahsProvider = FutureProvider<List<SurahRow>>(
  (ref) => ref.watch(mushafRepositoryProvider).surahs(),
);

/// Where page packs are installed.
final packsDirProvider = Provider<Directory>(
  (ref) => Directory(p.join(ref.watch(packRootProvider).path, 'packs')),
);

/// Bumped whenever a pack is installed, so what depends on the packs on
/// the device is worked out again.
class PackInstalls extends Notifier<int> {
  @override
  int build() => 0;

  void changed() => state++;
}

final packInstallsProvider = NotifierProvider<PackInstalls, int>(
  PackInstalls.new,
);

/// Bumped when a list of the server's riwayat is applied, and tells
/// [ServerRiwayat] where the packs are.
class ServerRiwayatList extends Notifier<int> {
  @override
  int build() {
    ServerRiwayat.root = ref.watch(packsDirProvider);
    return 0;
  }

  void changed() => state++;
}

final serverRiwayatProvider = NotifierProvider<ServerRiwayatList, int>(
  ServerRiwayatList.new,
);

final riwayaListServiceProvider = Provider<RiwayaListService>(
  (ref) => RiwayaListService(
    directory: Directory(p.join(ref.watch(packRootProvider).path, 'riwayat')),
    onChanged: () => ref.read(serverRiwayatProvider.notifier).changed(),
  ),
);

/// The editions the reader is shown: those built into the app, and the
/// server's riwayat that the verified list offers or that are on the device.
final availableEditionsProvider = Provider<List<MushafEdition>>((ref) {
  ref
    ..watch(serverRiwayatProvider)
    ..watch(packInstallsProvider);
  return [
    for (final e in MushafEdition.values)
      if (!e.fromServer || ServerRiwayat.of(e) != null) e,
  ];
});

/// The server's riwayat the reader has seen offered; the others are marked
/// «جديد» in the mushaf picker and the downloads centre.
class SeenRiwayat extends Notifier<Set<String>> {
  static const key = 'riwayat.seen';

  @override
  Set<String> build() => {
    ...?ref.watch(sharedPreferencesProvider).getStringList(key),
  };

  void see(Iterable<MushafEdition> editions) {
    if (!ref.mounted) return;
    final all = {...state, for (final e in editions) e.name};
    if (all.length == state.length) return;
    state = all;
    unawaited(ref.read(sharedPreferencesProvider).setStringList(key, [...all]));
  }
}

final seenRiwayatProvider = NotifierProvider<SeenRiwayat, Set<String>>(
  SeenRiwayat.new,
);

/// The riwayat that came since the reader last looked.
final newRiwayatProvider = Provider<Set<MushafEdition>>((ref) {
  final seen = ref.watch(seenRiwayatProvider);
  final here = ref.watch(installedEditionsProvider);
  return {
    for (final e in ref.watch(availableEditionsProvider))
      if (e.fromServer && !here.contains(e) && !seen.contains(e.name)) e,
  };
});

/// Editions whose pages are on this device.
final installedEditionsProvider = Provider<Set<MushafEdition>>((ref) {
  ref.watch(packInstallsProvider);
  final root = ref.watch(packsDirProvider);
  return {
    for (final e in ref.watch(availableEditionsProvider))
      if (PagePackInstaller(root: root, spec: PagePackSpec.of(e)).isInstalled)
        e,
  };
});

/// The mushaf edition the reader chose (it may still be downloading). One
/// of the server's that is not to be had here (a backup from another device)
/// counts once it is; until then, the new Madina edition.
final chosenEditionProvider = Provider<MushafEdition>((ref) {
  final chosen = ref.watch(settingsProvider.select((s) => s.edition));
  return !chosen.fromServer ||
          ref.watch(availableEditionsProvider).contains(chosen)
      ? chosen
      : MushafEdition.madina1441;
});

/// The edition the pages are read in: the chosen one once its pages are
/// on the device, until then the new Madina edition, which ships with the
/// app.
final editionProvider = Provider<MushafEdition>((ref) {
  final chosen = ref.watch(chosenEditionProvider);
  return ref.watch(installedEditionsProvider).contains(chosen)
      ? chosen
      : MushafEdition.madina1441;
});

final pageInstallerProvider = Provider<PagePackInstaller>((ref) {
  final edition = ref.watch(editionProvider);
  // A new list may offer the pack being read an update.
  if (edition.fromServer) ref.watch(serverRiwayatProvider);
  return PagePackInstaller(
    root: ref.watch(packsDirProvider),
    spec: PagePackSpec.of(edition),
  );
});

/// One edition's page pack, whichever edition is being read. Delegates to
/// [pageInstallerProvider] for the active edition so test overrides apply.
final pageInstallerForProvider =
    Provider.family<PagePackInstaller, MushafEdition>((ref, edition) {
      if (edition == ref.watch(editionProvider)) {
        return ref.watch(pageInstallerProvider);
      }
      return PagePackInstaller(
        root: ref.watch(packsDirProvider),
        spec: PagePackSpec.of(edition),
      );
    });

/// Glyph boxes of the old edition, once its pack is installed.
final ayahInfoDatabaseProvider = Provider<AyahInfoDatabase?>((ref) {
  final installer = ref.watch(pageInstallerProvider);
  if (installer.spec.format != PackFormat.pngQuranCom ||
      !ref.watch(pagesInstalledProvider)) {
    return null;
  }
  final db = AyahInfoDatabase.open(
    File(p.join(installer.dir.path, 'ayahinfo.db')),
  );
  ref.onDispose(db.close);
  return db;
});

final ayahInfoDatabaseForProvider =
    Provider.family<AyahInfoDatabase?, MushafEdition>((ref, edition) {
      if (edition == ref.watch(editionProvider)) {
        return ref.watch(ayahInfoDatabaseProvider);
      }
      final installer = ref.watch(pageInstallerForProvider(edition));
      if (installer.spec.format != PackFormat.pngQuranCom ||
          !ref.watch(pagesInstalledForProvider(edition))) {
        return null;
      }
      final db = AyahInfoDatabase.open(
        File(p.join(installer.dir.path, 'ayahinfo.db')),
      );
      ref.onDispose(db.close);
      return db;
    });

/// The folder of the pages being read; it changes when an update of the
/// pack lands ([PagePackSpec.update]).
final _pagesDirProvider = Provider<String>((ref) {
  ref.watch(packInstallsProvider);
  return ref.watch(pageInstallerProvider).dir.path;
});

final pageStoreProvider = Provider<PageStore>(
  (ref) => PageStore(
    Directory(ref.watch(_pagesDirProvider)),
    assetDir: ref.watch(pageInstallerProvider).spec.assetDir,
  ),
);

final pageStoreForProvider = Provider.family<PageStore, MushafEdition>((
  ref,
  edition,
) {
  if (edition == ref.watch(editionProvider)) {
    return ref.watch(pageStoreProvider);
  }
  ref.watch(packInstallsProvider);
  final installer = ref.watch(pageInstallerForProvider(edition));
  return PageStore(installer.dir, assetDir: installer.spec.assetDir);
});

/// Font family of a riwaya's KFGQPC font, once loaded from its pack.
String riwayaFontFamily(Riwaya r) => 'KFGQPC_${r.name}';

final _loadedRiwayaFonts = <Riwaya>{};

/// Whether [r]'s KFGQPC font was loaded from its pack.
bool riwayaFontLoaded(Riwaya r) => _loadedRiwayaFonts.contains(r);

/// The verses, verse map and page geometry of the riwaya edition being
/// read; null for the Hafs editions. Also loads the riwaya's KFGQPC font
/// from the pack, unchanged (catchwords and the verse text).
Future<RiwayaData?> _loadRiwayaData(
  MushafEdition edition,
  bool installed,
  Directory dir,
) async {
  if (!edition.isRiwaya || !installed) return null;
  final data = await RiwayaData.load(dir);
  setPackInk(edition.name, fixes: data.inkFixes, cues: data.inkCues);
  final r = edition.riwaya;
  if (_loadedRiwayaFonts.add(r)) {
    try {
      final bytes = await File(p.join(dir.path, data.fontFile)).readAsBytes();
      await (FontLoader(
        riwayaFontFamily(r),
      )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    } on Exception {
      _loadedRiwayaFonts.remove(r);
    }
  }
  return data;
}

final riwayaDataProvider = FutureProvider<RiwayaData?>((ref) async {
  final edition = ref.watch(editionProvider);
  if (!edition.isRiwaya || !ref.watch(pagesInstalledProvider)) return null;
  final dir = Directory(ref.watch(_pagesDirProvider));
  return _loadRiwayaData(edition, true, dir);
});

final riwayaDataForProvider = FutureProvider.family<RiwayaData?, MushafEdition>(
  (ref, edition) async {
    if (edition == ref.watch(editionProvider)) {
      return ref.watch(riwayaDataProvider.future);
    }
    if (!edition.isRiwaya || !ref.watch(pagesInstalledForProvider(edition))) {
      return null;
    }
    ref.watch(packInstallsProvider);
    final dir = ref.watch(pageInstallerForProvider(edition)).dir;
    return _loadRiwayaData(edition, true, dir);
  },
);

/// The family of the riwaya's own font, once its pack's text and font are
/// both read; null for the Hafs editions, and where the font did not load.
final riwayaFontProvider = Provider<String?>((ref) {
  final edition = ref.watch(editionProvider);
  if (!edition.isRiwaya || ref.watch(riwayaDataProvider).value == null) {
    return null;
  }
  final r = edition.riwaya;
  return riwayaFontLoaded(r) ? riwayaFontFamily(r) : null;
});

/// A verse kept in Hafs numbers (bookmarks, the reading position, search,
/// the indexes) as numbered in the edition being read.
VerseKey editionKeyOf(RiwayaData? data, int surah, int ayah) =>
    data == null ? (surah: surah, ayah: ayah) : data.fromHafs(surah, ayah);

/// A verse of the edition being read in Hafs numbers: the first Hafs
/// verse it covers.
VerseKey hafsKeyOf(RiwayaData? data, VerseKey v) =>
    data == null ? v : data.firstHafs(v.surah, v.ayah);

/// The page geometry of an SVG edition's page: verse outlines, line cuts,
/// the marks crossing them, and the line grid.
class SvgPageGeometry {
  const SvgPageGeometry({
    required this.polygons,
    required this.cuts,
    required this.overflow,
    this.firstLine = 26.2,
    this.pitch = 35.75,
    this.openingInk = const Rect.fromLTRB(5, -68, 232, 236),
    this.openingBody = const Rect.fromLTRB(10, 15, 228, 217),
  });

  final List<AyahPolygonRow> polygons;
  final List<double> cuts;

  /// (line, outline) of each mark crossing a cut.
  final List<(int, String)> overflow;

  /// Line grid (page units), measured on the pages: 15 lines, the first
  /// centred at [firstLine], [pitch] apart.
  final double firstLine;
  final double pitch;

  /// Pages 1 and 2 draw a small centred block: its ink, and the block
  /// without its printed surah header.
  final Rect openingInk;
  final Rect openingBody;
}

/// The verses of an opening page with their markers where the page prints
/// them: the first pack of a riwaya (ad-Duri's) has their places off it.
List<AyahPolygonRow> markersAsPrinted(
  List<AyahPolygonRow> verses,
  List<Rect> printed,
) {
  if (printed.length != verses.where((v) => v.markerX != null).length) {
    return verses;
  }
  final left = printed.iterator;
  return [
    for (final v in [...verses]..sort((a, b) => a.number.compareTo(b.number)))
      v.markerX == null || !left.moveNext()
          ? v
          : v.copyWith(
              markerX: Value(left.current.center.dx),
              markerY: Value(left.current.center.dy),
            ),
  ];
}

final svgPageGeometryForProvider =
    FutureProvider.family<SvgPageGeometry, (MushafEdition, int)>((
      ref,
      arg,
    ) async {
      final (edition, page) = arg;
      final data = await ref.watch(riwayaDataForProvider(edition).future);
      if (data != null) {
        final lines = data.lines(page);
        final i = page <= 2 ? page - 1 : 0;
        final markers = page <= 2
            ? svgMarkerBoxes(
                await ref.watch(pageStoreForProvider(edition)).svg(page),
              )
            : const <Rect>[];
        return SvgPageGeometry(
          polygons: page <= 2
              ? markersAsPrinted(data.polygons(page), markers)
              : data.polygons(page),
          cuts: lines.cuts,
          overflow: lines.overflow,
          firstLine: data.firstLine,
          pitch: data.pitch,
          // The packs' box is of the words: a marker at a row's end can pass it.
          openingInk: markers.fold(
            data.openingInk[i],
            (box, m) => box.expandToInclude(m.inflate(1)),
          ),
          openingBody: data.openingBody[i],
        );
      }
      final repo = ref.watch(mushafRepositoryProvider);
      // The three queries do not depend on each other: one wait for all.
      final (polys, cuts, overflow) = await (
        repo.polygons(page),
        repo.lineCuts('madina1441', page),
        repo.lineOverflow(page),
      ).wait;
      return SvgPageGeometry(
        polygons: polys,
        cuts: cuts,
        overflow: [for (final o in overflow) (o.line, o.path)],
      );
    });

final svgPageGeometryProvider = FutureProvider.family<SvgPageGeometry, int>(
  (ref, page) => ref.watch(
    svgPageGeometryForProvider((ref.watch(editionProvider), page)).future,
  ),
);

final readingPositionProvider = StreamProvider<ReadingPositionRow?>(
  (ref) => ref.watch(userDatabaseProvider).watchPosition(),
);

final bookmarkSetsProvider = StreamProvider<List<BookmarkSetRow>>(
  (ref) => ref.watch(userDatabaseProvider).watchBookmarkSets(),
);

final juzStartsProvider = FutureProvider<List<JuzStart>>(
  (ref) => ref.watch(mushafRepositoryProvider).juzStarts(),
);

final sourcesProvider = FutureProvider<List<SourceRow>>(
  (ref) => ref.watch(mushafRepositoryProvider).sources(),
);

/// Whether the pages being read are on this device.
final pagesInstalledProvider = Provider<bool>((ref) {
  ref.watch(packInstallsProvider);
  return ref.watch(pageInstallerProvider).isInstalled;
});

/// Whether one edition's pages are on this device.
final pagesInstalledForProvider = Provider.family<bool, MushafEdition>((
  ref,
  edition,
) {
  if (edition == ref.watch(editionProvider)) {
    return ref.watch(pagesInstalledProvider);
  }
  ref.watch(packInstallsProvider);
  return ref.watch(pageInstallerForProvider(edition)).isInstalled;
});

/// System-managed pack downloads (they go on in the background).
final backgroundPacksProvider = Provider<BackgroundPacks>((ref) {
  final packs = BackgroundPacks(
    root: ref.watch(packsDirProvider),
    downloads: ref.watch(backgroundDownloadsProvider),
    registry: ref.watch(downloadRegistryProvider),
  );
  // Whichever pack lands, and whatever screen is open: an update moves the
  // folder the pages are read from.
  final sub = packs.progress.listen((e) {
    if (e.$2.phase == PackPhase.installed) {
      ref.read(packInstallsProvider.notifier).changed();
    }
  });
  ref.onDispose(sub.cancel);
  return packs;
});

/// An edition's name in the interface language, for notifications.
String editionName(AppLocalizations l, MushafEdition e) => switch (e) {
  MushafEdition.madina1441 => l.editionNew,
  MushafEdition.madina1405 => l.editionOld,
  MushafEdition.shamarly => l.editionShamarly,
  MushafEdition.warsh => l.editionWarsh,
  MushafEdition.qalun => l.editionQalun,
  MushafEdition.douri => l.editionDouri,
  MushafEdition.sousi => l.editionSousi,
  MushafEdition.shubah => l.editionShubah,
  MushafEdition.bazzi => l.editionBazzi,
  MushafEdition.qunbul => l.editionQunbul,
  MushafEdition.khalaf => l.editionKhalaf,
  MushafEdition.hisham => l.editionHisham,
};

/// A riwaya's name in the interface language.
String riwayaName(AppLocalizations l, Riwaya r) => switch (r) {
  Riwaya.hafs => l.riwayaHafs,
  Riwaya.warsh => l.riwayaWarsh,
  Riwaya.qalun => l.riwayaQalun,
  Riwaya.douri => l.riwayaDouri,
  Riwaya.sousi => l.riwayaSousi,
  Riwaya.shubah => l.riwayaShubah,
  Riwaya.bazzi => l.riwayaBazzi,
  Riwaya.qunbul => l.riwayaQunbul,
  Riwaya.khalaf => l.riwayaKhalaf,
  Riwaya.hisham => l.riwayaHisham,
};

/// The current edition's page download. The system runs it, so it goes on
/// when the reader leaves the screen or the app; this follows its progress.
class PageDownloadController extends Notifier<PackProgress> {
  StreamSubscription<(String, PackProgress)>? _sub;

  @override
  PackProgress build() {
    ref.onDispose(() => _sub?.cancel());
    // Watched, not read: choosing another edition follows that edition's
    // pack (a download of the old one goes on by itself).
    final chosen = ref.watch(chosenEditionProvider);
    final spec = PagePackSpec.of(chosen);
    final packs = ref.read(backgroundPacksProvider);
    _sub = packs.progress.listen((e) {
      // Any pack that lands changes what is on the device.
      if (e.$2.phase == PackPhase.installed) {
        ref.read(packInstallsProvider.notifier).changed();
      }
      if (e.$1 == spec.id) state = e.$2;
    });
    if (ref.read(installedEditionsProvider).contains(chosen)) {
      return const PackProgress(PackPhase.installed);
    }
    // Pick up a download that was already running or paused.
    unawaited(
      packs
          .stateOf(spec)
          .then((s) {
            if (ref.mounted) state = s;
          })
          .catchError((_) {}),
    );
    return const PackProgress(PackPhase.idle);
  }

  AppLocalizations get _l =>
      lookupAppLocalizations(ref.read(settingsProvider).resolvedLocale);

  Future<void> start() async {
    final edition = ref.read(chosenEditionProvider);
    state = PackProgress(
      PackPhase.downloading,
      received: state.received,
      total: state.total,
    );
    await ref
        .read(backgroundPacksProvider)
        .enqueue(PagePackSpec.of(edition), editionName(_l, edition));
  }

  /// Queues every edition that is not on the device yet.
  Future<void> startAll() async {
    final packs = ref.read(backgroundPacksProvider);
    for (final e in ref.read(availableEditionsProvider)) {
      await packs.enqueue(PagePackSpec.of(e), editionName(_l, e));
    }
  }

  Future<void> pause() async {
    await ref
        .read(backgroundPacksProvider)
        .pause(PagePackSpec.of(ref.read(chosenEditionProvider)));
  }
}

final pageDownloadProvider =
    NotifierProvider<PageDownloadController, PackProgress>(
      PageDownloadController.new,
    );

/// One edition's page download, whichever edition is chosen: the
/// «download all» screen follows each edition with one of these.
class EditionDownload extends Notifier<PackProgress> {
  EditionDownload(this.edition);

  final MushafEdition edition;

  PagePackSpec get _spec => PagePackSpec.of(edition);

  @override
  PackProgress build() {
    final packs = ref.read(backgroundPacksProvider);
    final sub = packs.progress.listen((e) {
      if (e.$1 != _spec.id) return;
      // What is on the device changed: choosing this edition reads it.
      if (e.$2.phase == PackPhase.installed) {
        ref.read(packInstallsProvider.notifier).changed();
      }
      state = e.$2;
    });
    ref.onDispose(sub.cancel);
    if (ref.watch(installedEditionsProvider).contains(edition)) {
      return const PackProgress(PackPhase.installed);
    }
    unawaited(
      packs
          .stateOf(_spec)
          .then((s) {
            if (ref.mounted) state = s;
          })
          .catchError((_) {}),
    );
    return const PackProgress(PackPhase.idle);
  }

  /// Starts the download, or resumes it where it paused.
  Future<void> start() async {
    state = PackProgress(
      PackPhase.downloading,
      received: state.received,
      total: state.total,
    );
    final l = lookupAppLocalizations(ref.read(settingsProvider).resolvedLocale);
    await ref
        .read(backgroundPacksProvider)
        .enqueue(_spec, editionName(l, edition));
  }

  Future<void> pause() => ref.read(backgroundPacksProvider).pause(_spec);

  /// Whether this edition's pack may be deleted now: downloaded (not the
  /// bundled Madina 1441) and not the edition being read.
  bool get canDelete =>
      PagePackInstaller(
        root: ref.read(packsDirProvider),
        spec: _spec,
      ).deletable &&
      ref.read(editionProvider) != edition;

  /// Deletes the pack; false (nothing deleted) for the edition being read
  /// or a bundled one.
  Future<bool> delete() async {
    if (!canDelete) return false;
    await ref.read(backgroundPacksProvider).remove(_spec);
    ref.read(packInstallsProvider.notifier).changed();
    state = const PackProgress(PackPhase.idle);
    return true;
  }
}

final editionDownloadProvider =
    NotifierProvider.family<EditionDownload, PackProgress, MushafEdition>(
      EditionDownload.new,
    );

/// Verses on a page of the edition being read, numbered as in it (a
/// riwaya edition's rows carry the riwaya's numbers and text).
final pageAyahsProvider = FutureProvider.family<List<AyahRow>, int>((
  ref,
  page,
) async {
  final edition = ref.watch(editionProvider);
  if (edition.isRiwaya) {
    final data = await ref.watch(riwayaDataProvider.future);
    return data?.ayahsOnPage(page) ?? const [];
  }
  return ref.watch(mushafRepositoryProvider).ayahsOnPage(page, edition);
});

/// Every verse with a part on a page, in reading order: those of
/// [pageAyahsProvider], and in the riwayas one running over from the page
/// before. What hides a page's verses hides these.
final pageVersesProvider =
    FutureProvider.family<List<({int surah, int ayah})>, int>((
      ref,
      page,
    ) async {
      final edition = ref.watch(editionProvider);
      if (edition.isRiwaya) {
        final data = await ref.watch(riwayaDataProvider.future);
        return [...?data?.versesTouching(page)]..sort(
          (a, b) => a.surah != b.surah
              ? a.surah.compareTo(b.surah)
              : a.ayah.compareTo(b.ayah),
        );
      }
      return [
        for (final a in await ref.watch(pageAyahsProvider(page).future))
          (surah: a.surah, ayah: a.number),
      ];
    });

final surahAyahsProvider = FutureProvider.family<List<AyahRow>, int>(
  (ref, surah) => ref.watch(mushafRepositoryProvider).ayahsOfSurah(surah),
);

final reviewNoteCountProvider = FutureProvider<int>(
  (ref) => ref.watch(mushafRepositoryProvider).reviewNoteCount(),
);

/// The basmala shown above surahs 2–114 (except 9): verse 1:1 of the
/// KFGQPC text without its number.
final basmalaProvider = FutureProvider<String>(
  (ref) async =>
      (await ref.watch(mushafRepositoryProvider).ayah(1, 1)).displayBody,
);

/// Page of a verse, given in Hafs numbers, in the edition being read
/// (where it starts; in a riwaya edition, the riwaya verse holding it).
final versePageProvider = FutureProvider.family<int, (int, int)>((
  ref,
  v,
) async {
  final edition = ref.watch(editionProvider);
  if (edition.isRiwaya) {
    final data = await ref.watch(riwayaDataProvider.future);
    if (data != null) {
      final k = data.fromHafs(v.$1, v.$2);
      return data.pageOf(k.surah, k.ayah);
    }
  }
  return (await ref.watch(mushafRepositoryProvider).ayah(v.$1, v.$2)).pageIn(
    edition,
  );
});

/// First page of a surah in the edition being read.
final surahStartPageProvider = FutureProvider.family<int, int>((
  ref,
  surah,
) async {
  final data = await ref.watch(riwayaDataProvider.future);
  if (data != null) return data.surahStartPages[surah - 1];
  final s = (await ref.watch(surahsProvider.future))[surah - 1];
  return s.startPageIn(ref.watch(editionProvider));
});

/// Verses in a surah in the edition being read (a riwaya's own count).
final surahAyahCountProvider = FutureProvider.family<int, int>((
  ref,
  surah,
) async {
  final data = await ref.watch(riwayaDataProvider.future);
  if (data != null) return data.surahCounts[surah - 1];
  return (await ref.watch(surahsProvider.future))[surah - 1].ayahCount;
});

SurahBanner _banner(List<SurahRow> surahs, int surah, int line, int slots) {
  final s = surahs[surah - 1];
  final before = surahs
      .where((x) => x.revelationOrder == s.revelationOrder - 1)
      .firstOrNull;
  return SurahBanner(
    line: line,
    slots: slots,
    number: s.id,
    name: s.nameAr,
    meccan: s.revelation == 'meccan',
    ayahCount: s.ayahCount,
    order: s.revelationOrder,
    after: before?.nameAr,
  );
}

/// Frame details of a Shamarly page, from its printed headers, line slots
/// and verse boxes.
Future<FrameInfo?> _shamarlyFrameInfo(Ref ref, int page) async {
  final repo = ref.watch(mushafRepositoryProvider);
  const edition = MushafEdition.shamarly;
  final ayahs = await repo.ayahsOnPage(page, edition);
  if (ayahs.isEmpty) return null;
  final surahs = await ref.watch(surahsProvider.future);
  final first = ayahs.first;
  final lines = await repo.shamarlyLines(page);

  // Line where each verse starts on this page.
  final lineOf = <(int, int), int>{};
  for (final b in await repo.shamarlyVerseBoxes(page)) {
    lineOf.putIfAbsent((b.surah, b.ayah), () => b.line);
  }
  // Pages 1-3 are the cover and the ornate opening pages.
  final text = page > 3;
  final banners = [
    if (text)
      for (final h in await repo.shamarlyHeaders(page))
        if (h.firstLine != null) _banner(surahs, h.surah, h.firstLine!, 2),
  ];
  final quarters = <QuarterMark>[
    if (text)
      for (final a in await repo.quarterStartsOnPage(page, edition))
        if (lineOf[(a.surah, a.number)] case final line?)
          QuarterMark(
            line: line,
            quarter: a.hizbQuarter,
            surah: a.surah,
            ayah: a.number,
          ),
  ];

  String? catchword;
  var catchwordImage = false;
  if (page < edition.pageCount) {
    final next = (await repo.ayahsOnPage(page + 1, edition)).firstOrNull;
    // A next page opening with a text line: its first word is cut from
    // its image (shamarly_catchword); the text below, when known, labels it.
    catchwordImage =
        (await repo.shamarlyLines(page + 1)).firstOrNull?.kind == 'text' &&
        await repo.shamarlyCatchword(page) != null;
    if (next != null && next.pageShamarly <= page) {
      // The verse runs over the page: its first word there, when the
      // verse's words are placed surely enough; otherwise none.
      final pages = await repo.shamarlyWordPages(next.surah, next.number);
      final words = _words(next);
      int? n;
      for (final e in pages.entries) {
        if (e.value == page + 1 && (n == null || e.key < n)) n = e.key;
      }
      if (n != null && n <= words.length) catchword = words[n - 1];
    } else if (next != null) {
      final opensWith = (await repo.shamarlyLines(page + 1)).firstOrNull?.kind;
      catchword =
          (opensWith == 'basmala' || opensWith == 'header') && next.surah != 9
          ? (await ref.watch(basmalaProvider.future))
                .split(' ')
                .take(2)
                .join(' ')
          : _words(next).firstOrNull;
    }
  }
  return FrameInfo(
    page: page,
    // The page is named by the last quarter that starts on it, and keeps
    // that name until the next one starts; the juz with it.
    juz: ayahs.last.juz,
    hizb: (ayahs.last.hizbQuarter - 1) ~/ 4 + 1,
    quarter: ayahs.last.hizbQuarter,
    surahName: surahs[first.surah - 1].nameAr,
    catchword: catchword,
    catchwordImage: catchwordImage,
    banners: banners,
    quarters: quarters,
    basmalaLines: {
      for (final l in lines)
        if (l.kind == 'basmala') l.line,
    },
    // The Shamarly pairs 2–3, 4–5 …: its even pages stand on the right.
    outerRight: page.isEven,
  );
}

/// Words of a verse as numbered in the word boxes (the hizb sign is not
/// a word).
List<String> _words(AyahRow a) => [
  for (final w in a.displayBody.split(RegExp('[\u00a0 ]')))
    if (w.isNotEmpty && w != '۞') w,
];

/// Frame details of a riwaya page: the riwaya's own juz, hizb quarters,
/// verse counts and text.
Future<FrameInfo?> _riwayaFrameInfo(Ref ref, RiwayaData data, int page) async {
  final verses = data.versesOnPage(page);
  final surahs = await ref.watch(surahsProvider.future);
  final polys = data.polygons(page);
  if (verses.isEmpty && polys.isEmpty) return null;
  final first = verses.isNotEmpty
      ? verses.first
      : data.verse(polys.first.surah, polys.first.number)!;
  final top = data.firstLine - data.pitch / 2;
  int lineOfTop(double y) => ((y - top) / data.pitch).round().clamp(0, 14);

  SurahBanner banner(int surah, int line) {
    final b = _banner(surahs, surah, line, 1);
    return SurahBanner(
      line: b.line,
      slots: b.slots,
      number: b.number,
      name: b.name,
      meccan: b.meccan,
      ayahCount: data.surahCounts[surah - 1],
      order: b.order,
      after: b.after,
    );
  }

  final banners = <SurahBanner>[];
  if (page > 2) {
    for (final p in polys) {
      if (p.number != 1 || data.pageOf(p.surah, 1) != page) continue;
      final header =
          lineOfTop(outlineRects(p.path).first.top) - (p.surah == 9 ? 1 : 2);
      if (header >= 0) banners.add(banner(p.surah, header));
    }
  }
  String? catchword;
  if (page < data.pageCount) {
    final next = data.versesOnPage(page + 1).firstOrNull;
    if (page > 2 && next != null && next.ayah == 1) {
      // A surah whose header and basmala do not fit on the next page ends
      // this one.
      for (final p in data.polygons(page + 1)) {
        if (p.surah != next.surah || p.number != 1) continue;
        final needed = next.surah == 9 ? 1 : 2;
        final lineOnNext = lineOfTop(outlineRects(p.path).first.top);
        if (lineOnNext < needed) {
          banners.add(banner(next.surah, 15 - (needed - lineOnNext)));
        }
      }
    }
    // A new surah opens with its basmala, which is not in the riwaya's
    // verse text: no catchword then.
    if (next != null && next.ayah != 1) {
      final word = next.text
          .split(RegExp('[\u00a0 ]'))
          .firstWhere((w) => w.isNotEmpty && w != '۞', orElse: () => '');
      if (word.isNotEmpty) catchword = word;
    }
  }
  // Named as a Hafs page is: by the last quarter that starts on it.
  final last = verses.isNotEmpty ? verses.last : first;
  final quarter = data.quarterOf(last.surah, last.ayah);
  return FrameInfo(
    page: page,
    juz: last.juz,
    hizb: quarter == null ? null : (quarter - 1) ~/ 4 + 1,
    quarter: quarter,
    quarters: [
      if (page > 2)
        for (final p in polys)
          if (data.pageOf(p.surah, p.number) == page &&
              data.startsQuarter(p.surah, p.number))
            QuarterMark(
              line: lineOfTop(outlineRects(p.path).first.top),
              quarter: data.quarterOf(p.surah, p.number)!,
              surah: p.surah,
              ayah: p.number,
            ),
    ],
    surahName: surahs[first.surah - 1].nameAr,
    catchword: catchword,
    banners: banners,
    basmalaLines: {
      for (final b in banners)
        if (b.number != 9) b.line + 1,
    },
    outerRight: page.isOdd,
  );
}

/// Juz, hizb, surah and catchword for the frame around a page.
final frameInfoForProvider =
    FutureProvider.family<FrameInfo?, (MushafEdition, int)>((ref, arg) async {
      final (edition, page) = arg;
      if (edition == MushafEdition.shamarly) {
        return _shamarlyFrameInfo(ref, page);
      }
      if (edition.isRiwaya) {
        final data = await ref.watch(riwayaDataForProvider(edition).future);
        return data == null ? null : _riwayaFrameInfo(ref, data, page);
      }
      final repo = ref.watch(mushafRepositoryProvider);
      final ayahs = await repo.ayahsOnPage(page, edition);
      if (ayahs.isEmpty) return null;
      final surahs = await ref.watch(surahsProvider.future);
      final first = ayahs.first;

      // Line slot (0..14) where each verse starts, per edition.
      final lineOf = <(int, int), int>{};
      if (edition == MushafEdition.madina1405) {
        final glyphs =
            await ref.watch(ayahInfoDatabaseForProvider(edition))?.page(page) ??
            const [];
        for (final g in glyphs) {
          final k = (g.suraNumber, g.ayahNumber);
          final line = g.lineNumber - 1;
          if (!lineOf.containsKey(k) || line < lineOf[k]!) lineOf[k] = line;
        }
      } else {
        for (final p in await repo.polygons(page)) {
          final top = outlineRects(p.path).first.top;
          lineOf[(p.surah, p.number)] = ((top - 8.3) / 35.75).round().clamp(
            0,
            14,
          );
        }
      }

      final banners = <SurahBanner>[];
      if (page > 2) {
        for (final a in ayahs.where((a) => a.number == 1)) {
          final line = lineOf[(a.surah, 1)];
          if (line == null) continue;
          // The header, then the basmala line (none before at-Tawba).
          final header = line - (a.surah == 9 ? 1 : 2);
          if (header < 0) continue;
          banners.add(_banner(surahs, a.surah, header, 1));
        }
      }

      // A surah whose first verse opens the next page may have its header (and
      // basmala) at the end of this page.
      if (page > 2 && page < 604) {
        final next = (await repo.ayahsOnPage(page + 1, edition)).firstOrNull;
        if (next != null && next.number == 1) {
          int? lineOnNext;
          if (edition == MushafEdition.madina1405) {
            final glyphs =
                await ref
                    .watch(ayahInfoDatabaseForProvider(edition))
                    ?.page(page + 1) ??
                const [];
            for (final g in glyphs) {
              if (g.suraNumber == next.surah && g.ayahNumber == 1) {
                final l = g.lineNumber - 1;
                if (lineOnNext == null || l < lineOnNext) lineOnNext = l;
              }
            }
          } else {
            for (final p in await repo.polygons(page + 1)) {
              if (p.surah == next.surah && p.number == 1) {
                lineOnNext = ((outlineRects(p.path).first.top - 8.3) / 35.75)
                    .round()
                    .clamp(0, 14);
              }
            }
          }
          // Header and basmala need two lines (one for at-Tawba); those that do
          // not fit on the next page are the last lines of this one.
          final needed = next.surah == 9 ? 1 : 2;
          if (lineOnNext != null && lineOnNext < needed) {
            final header = 15 - (needed - lineOnNext);
            banners.add(_banner(surahs, next.surah, header, 1));
          }
        }
      }

      final quarters = <QuarterMark>[
        if (page > 2)
          for (final a in await repo.quarterStartsOnPage(page, edition))
            if (lineOf[(a.surah, a.number)] != null)
              QuarterMark(
                line: lineOf[(a.surah, a.number)]!,
                quarter: a.hizbQuarter,
                surah: a.surah,
                ayah: a.number,
              ),
      ];

      String? catchword;
      if (page < 604) {
        final next = (await repo.ayahsOnPage(page + 1, edition)).firstOrNull;
        if (next != null) {
          if (next.number == 1 && next.surah != 1 && next.surah != 9) {
            // A new surah starts: its basmala comes first.
            final basmala = await ref.watch(basmalaProvider.future);
            catchword = basmala.split(' ').take(2).join(' ');
          } else {
            catchword = next.displayBody
                .split(' ')
                .firstWhere((w) => w != '۞', orElse: () => '');
          }
        }
      }
      return FrameInfo(
        page: page,
        // The page is named by the last quarter that starts on it, and keeps
        // that name until the next one starts; the juz with it.
        juz: ayahs.last.juz,
        hizb: (ayahs.last.hizbQuarter - 1) ~/ 4 + 1,
        quarter: ayahs.last.hizbQuarter,
        surahName: surahs[first.surah - 1].nameAr,
        catchword: catchword,
        banners: banners,
        quarters: quarters,
        basmalaLines: {
          for (final b in banners)
            if (b.number != 9) b.line + 1,
        },
        outerRight: page.isOdd,
      );
    });

final frameInfoProvider = FutureProvider.family<FrameInfo?, int>(
  (ref, page) => ref.watch(
    frameInfoForProvider((ref.watch(editionProvider), page)).future,
  ),
);

final hizbStartsProvider = FutureProvider<List<AyahRow>>(
  (ref) => ref.watch(mushafRepositoryProvider).hizbStarts(),
);

/// Words of each verse on a page, as numbered in the word boxes: the
/// words of the KFGQPC text, without the hizb sign.
Future<Map<(int, int), List<String>>> _pageWords(
  Ref ref,
  int page, [
  MushafEdition? forEdition,
]) async {
  final MushafEdition edition = forEdition ?? ref.watch(editionProvider);
  if (edition.isRiwaya) {
    // Every verse with words on the page, also one that began before it,
    // split as the pack's word boxes are.
    final data = await ref.watch(riwayaDataForProvider(edition).future);
    if (data == null) return const {};
    return {
      for (final (s, a, _) in data.wordBoxes(page).keys)
        (s, a): data.words(s, a),
    };
  }
  final ayahs = await ref
      .watch(mushafRepositoryProvider)
      .ayahsOnPage(page, edition);
  return {for (final a in ayahs) (a.surah, a.number): _words(a)};
}

/// The boxes of every word on a page, keyed by (surah, verse, word): one
/// box in page units in the new edition (tools/build_word_boxes.py); the
/// word's glyph boxes in image pixels in the old one (quran.com's glyph
/// boxes matched to the words); one box in image pixels in the Shamarly
/// edition, for verses split surely enough (`shamarlyWordLevel`); one box
/// in page units, in the riwaya's count, on a riwaya's pages when its pack
/// carries them (tools/build_riwaya_word_boxes.py; packs v2).
final pageWordBoxesForProvider =
    FutureProvider.family<
      Map<(int, int, int), List<Rect>>,
      (MushafEdition, int)
    >((ref, arg) async {
      final (edition, page) = arg;
      final out = <(int, int, int), List<Rect>>{};
      final active = ref.watch(editionProvider);
      if (edition.isRiwaya) {
        final data = await ref.watch(
          edition == active
              ? riwayaDataProvider.future
              : riwayaDataForProvider(edition).future,
        );
        for (final e in (data?.wordBoxes(page) ?? const {}).entries) {
          out[e.key] = [e.value];
        }
        return out;
      }
      if (edition == MushafEdition.madina1441) {
        for (final b
            in await ref.watch(mushafRepositoryProvider).wordBoxes(page)) {
          out[(b.surah, b.ayah, b.word)] = [
            Rect.fromLTRB(b.x0 / 10, b.y0 / 10, b.x1 / 10, b.y1 / 10),
          ];
        }
        return out;
      }
      if (edition == MushafEdition.shamarly) {
        final repo = ref.watch(mushafRepositoryProvider);
        for (final b in await repo.shamarlyWordBoxes(page)) {
          out[(b.surah, b.ayah, b.word)] = [
            Rect.fromLTRB(
              b.x0.toDouble(),
              b.y0.toDouble(),
              b.x1.toDouble(),
              b.y1.toDouble(),
            ),
          ];
        }
        return out;
      }
      final words = await _pageWords(ref, page, edition);
      final glyphs =
          await ref
              .watch(
                edition == active
                    ? ayahInfoDatabaseProvider
                    : ayahInfoDatabaseForProvider(edition),
              )
              ?.page(page) ??
          const [];
      final byVerse = <(int, int), Map<int, List<GlyphRow>>>{};
      for (final g in glyphs) {
        byVerse
            .putIfAbsent((g.suraNumber, g.ayahNumber), () => {})
            .putIfAbsent(g.position, () => [])
            .add(g);
      }
      for (final e in byVerse.entries) {
        final w = words[e.key];
        if (w == null) continue;
        final positions = e.value.keys.toList()..sort();
        positions.removeLast(); // the verse-end marker
        // Pause signs are separate, very narrow (even negative-width)
        // positions. Keep the rest, and only use verses whose count then
        // matches the words exactly (6017 of 6236); others get no word
        // boxes rather than risk marking the wrong word.
        double width(int p) =>
            e.value[p]!.fold(0.0, (s, g) => s + g.maxX - g.minX);
        final kept = [
          for (final p in positions)
            if (width(p) >= 20) p,
        ];
        if (kept.length != w.length) continue;
        for (var i = 0; i < kept.length; i++) {
          out[(e.key.$1, e.key.$2, i + 1)] = [
            for (final g in e.value[kept[i]]!)
              Rect.fromLTRB(
                g.minX.toDouble(),
                g.minY.toDouble(),
                g.maxX.toDouble(),
                g.maxY.toDouble(),
              ),
          ];
        }
      }
      return out;
    });

final pageWordBoxesProvider =
    FutureProvider.family<Map<(int, int, int), List<Rect>>, int>(
      (ref, page) => ref.watch(
        pageWordBoxesForProvider((ref.watch(editionProvider), page)).future,
      ),
    );

/// Boxes of the divine names on a page, in the units of
/// [pageWordBoxesProvider].
final divineNameBoxesProvider = FutureProvider.family<List<Rect>, int>((
  ref,
  page,
) async {
  final words = await _pageWords(ref, page);
  final boxes = await ref.watch(pageWordBoxesProvider(page).future);
  return [
    for (final MapEntry(key: (s, a, n), value: pieces) in boxes.entries)
      if (words[(s, a)] case final w?
          when n <= w.length && isDivineName(w[n - 1]))
        ...pieces,
  ];
});

/// The tajweed colouring of a page in the edition being read (a
/// `tajweed_page` row, tools/build_tajweed.py); empty when there is none.
final tajweedPageForProvider =
    FutureProvider.family<String, (MushafEdition, int)>(
      (ref, arg) =>
          ref.watch(mushafRepositoryProvider).tajweedPage(arg.$1, arg.$2),
    );

final tajweedPageProvider = FutureProvider.family<String, int>(
  (ref, page) => ref.watch(
    tajweedPageForProvider((ref.watch(editionProvider), page)).future,
  ),
);

/// How far each Hafs tajweed rule reaches (verses and letters), by rule
/// key: the counts of the tajweed index in «About this mushaf».
final tajweedRuleCountsProvider = FutureProvider<Map<String, TajweedRuleCount>>(
  (ref) => ref.watch(mushafRepositoryProvider).tajweedRuleCounts(),
);

/// The verses a Hafs tajweed rule (by key) falls in, in mushaf order.
final tajweedPlacesProvider = FutureProvider.family<List<TajweedPlace>, String>(
  (ref, rule) => ref.watch(mushafRepositoryProvider).tajweedPlaces(rule),
);

/// The tajweed rules of one verse (Hafs numbers), with their letters.
final verseTajweedProvider = FutureProvider.autoDispose
    .family<List<VerseTajweedRule>, (int, int)>(
      (ref, verse) =>
          ref.watch(mushafRepositoryProvider).verseTajweed(verse.$1, verse.$2),
    );
