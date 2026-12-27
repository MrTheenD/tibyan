import 'dart:async';

import '../../core/ui/app_toast.dart';

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../core/ui/look_kit.dart';

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/settings/app_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/interface_style.dart';
import '../../core/theme/theme_tokens.dart';
import '../../core/settings/settings_controller.dart';
import '../../l10n/app_localizations.dart';
import '../mushaf/data/tajweed.dart';
import '../mushaf/mushaf_providers.dart';
import '../mushaf/presentation/widgets/illuminated_frame.dart'
    show NumberFormatter;
import 'photo_saver.dart';
import 'share_art.dart';
import 'share_carousel.dart';
import 'share_document.dart';
import 'share_palette.dart';
import 'share_source.dart';

/// Opens the preview of [range] (numbered as in the edition being read)
/// shared as pictures.
Future<void> showSharePreview(BuildContext context, ShareRange range) {
  // The page's own colours, read here: the preview itself is dressed in
  // the interface style.
  final page = Theme.of(context).extension<TibyanTokens>()?.colors;
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => LookTheme(
        child: SharePreviewScreen(range: range, pageColors: page),
      ),
      fullscreenDialog: true,
    ),
  );
}

/// The pictures of a passage in a carousel ([ShareCarousel]), with the
/// tajweed and divine-name switches, «Share» and «Save to Photos».
class SharePreviewScreen extends ConsumerStatefulWidget {
  const SharePreviewScreen({super.key, required this.range, this.pageColors});

  final ShareRange range;

  /// The mushaf page's colours where the share was asked for; the pictures
  /// take its paper and ink when they suit the interface style.
  final ModeTokens? pageColors;

  @override
  ConsumerState<SharePreviewScreen> createState() => _SharePreviewState();
}

class _SharePreviewState extends ConsumerState<SharePreviewScreen> {
  late ShareOptions _options;
  ShareDocument? _doc;
  ui.Image? _logo;
  int _page = 0;
  bool _busy = false;

  /// A passage longer than one picture is shared as its mushaf's own pages
  /// (when they are on the device), unless the reader turns it off.
  bool _asPages = true;

  /// The passage takes more than one picture as text.
  bool _long = false;

  /// The riwaya's text or font is not on the device: nothing is drawn.
  bool _unavailable = false;
  int _build = 0;

  @override
  void initState() {
    super.initState();
    final s = ref.read(settingsProvider);
    _options = ShareOptions(
      divineNames: s.highlightDivineNames,
      tajweedHues: s.tajweedHues,
    );
    // The theme is read once the screen is in the tree.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_rebuild());
    });
  }

  @override
  void dispose() {
    _doc?.dispose();
    _logo?.dispose();
    super.dispose();
  }

  Future<ui.Image> _loadLogo() async {
    final data = await rootBundle.load('assets/ornaments/share_logo.png');
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    return (await codec.getNextFrame()).image;
  }

  /// The pictures' colours: the reader's, or Tibyan's original ones.
  SharePalette _palette() => _options.brandColours
      ? SharePalette.brand
      : sharePaletteOf(context.look, page: widget.pageColors);

  Future<void> _rebuild() async {
    final build = ++_build;
    final palette = _palette();
    _options = _options.copyWith(darkPaper: palette.dark);
    _logo ??= await _loadLogo();
    if (!mounted || build != _build) return;
    final repo = ref.read(mushafRepositoryProvider);
    final edition = ref.read(editionProvider);
    final surahs = await ref.read(surahsProvider.future);
    if (!mounted || build != _build) return;
    SharePassage? passage;
    if (edition.isRiwaya) {
      // The riwaya's own text and font, from its pack; never Hafs's.
      final data = await ref.read(riwayaDataProvider.future);
      final r = edition.riwaya;
      if (data != null && riwayaFontLoaded(r)) {
        passage = riwayaPassage(
          data: data,
          fontFamily: riwayaFontFamily(r),
          range: widget.range,
          surahs: surahs,
          options: _options,
        );
      }
    } else {
      passage = await hafsPassage(
        repo: repo,
        range: widget.range,
        surahs: surahs,
        options: _options,
      );
    }
    if (!mounted || build != _build) return;
    if (passage == null || passage.verses.isEmpty) {
      setState(() => _unavailable = true);
      return;
    }
    var doc = ShareDocument.build(passage, logo: _logo, palette: palette);
    final long = doc.pageCount > 1;
    if (long && _asPages) {
      final art = await shareArtPages(ref, widget.range);
      if (!mounted || build != _build) {
        doc.dispose();
        return;
      }
      if (art != null) {
        doc.dispose();
        // The pages as they are printed: on light paper.
        doc = ShareDocument.art(
          passage,
          art,
          logo: _logo,
          palette: palette.dark ? SharePalette.brand : palette,
        );
      }
    }
    final old = _doc;
    // The old pictures' text is freed once nothing draws it any more.
    if (old != null) {
      SchedulerBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
    setState(() {
      _long = long;
      _doc = doc;
      if (_page >= doc.pageCount) _page = doc.pageCount - 1;
    });
  }

  void _set(ShareOptions o) {
    setState(() => _options = o);
    unawaited(_rebuild());
  }

  /// The pictures as PNG files in the temporary folder.
  Future<List<File>> _files(ShareDocument doc) async {
    final dir = await getTemporaryDirectory();
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final first = widget.range.first;
    return [
      for (var i = 0; i < doc.pageCount; i++)
        await File(
          '${dir.path}${Platform.pathSeparator}tibyan_'
          '${first.surah}_${first.ayah}_${stamp}_${i + 1}.png',
        ).writeAsBytes(await doc.png(i), flush: true),
    ];
  }

  Future<void> _share() async {
    final doc = _doc;
    if (doc == null || _busy) return;
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final box = context.findRenderObject();
    final origin = box is RenderBox
        ? box.localToGlobal(Offset.zero) & box.size
        : null;
    setState(() => _busy = true);
    try {
      final files = await _files(doc);
      await SharePlus.instance.share(
        ShareParams(
          files: [for (final f in files) XFile(f.path, mimeType: 'image/png')],
          sharePositionOrigin: origin,
        ),
      );
    } on Exception {
      messenger.showSnackBar(appToast(content: Text(l.shareImageFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    final doc = _doc;
    if (doc == null || _busy) return;
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final (:saved, :folder) = await PhotoSaver.save(await _files(doc));
      if (!saved) return;
      messenger.showSnackBar(
        appToast(
          content: Text(
            folder == null ? l.savedToPhotos : l.savedToFolder(folder),
          ),
        ),
      );
    } on Exception {
      messenger.showSnackBar(appToast(content: Text(l.saveToPhotosFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final digits = NumberFormatter(Localizations.localeOf(context));
    final edition = ref.watch(editionProvider);
    final doc = _doc;
    return LookScaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            LookTopBar(title: l.shareImageTitle),
            Expanded(
              child: SafeArea(
                child: _unavailable
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            l.shareImageRiwayaUnavailable,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : Column(
                        children: [
                          Expanded(
                            child: doc == null
                                ? const Center(
                                    child: CircularProgressIndicator(),
                                  )
                                : ShareCarousel(
                                    count: doc.pageCount,
                                    onPageChanged: (i) =>
                                        setState(() => _page = i),
                                    itemBuilder: (context, i) => Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Center(
                                        child: AspectRatio(
                                          aspectRatio:
                                              doc.sizeOf(i).width /
                                              doc.sizeOf(i).height,
                                          child: FutureBuilder<void>(
                                            future: doc.prepare(i),
                                            builder: (context, ready) =>
                                                ready.connectionState !=
                                                    ConnectionState.done
                                                ? const Center(
                                                    child:
                                                        CircularProgressIndicator(),
                                                  )
                                                : DecoratedBox(
                                                    decoration: BoxDecoration(
                                                      border: Border.all(
                                                        color:
                                                            context.look.line,
                                                      ),
                                                      boxShadow: [
                                                        BoxShadow(
                                                          color: context
                                                              .look
                                                              .frame
                                                              .withValues(
                                                                alpha: .22,
                                                              ),
                                                          blurRadius: 10,
                                                        ),
                                                      ],
                                                    ),
                                                    child: FittedBox(
                                                      child: SizedBox.fromSize(
                                                        size: doc.sizeOf(i),
                                                        child: CustomPaint(
                                                          painter: _PagePainter(
                                                            doc,
                                                            i,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                          ),
                          if (_busy) const LinearProgressIndicator(),
                          if (doc != null && doc.pageCount > 1)
                            Text(
                              l.shareImageOf(
                                digits(_page + 1),
                                digits(doc.pageCount),
                              ),
                            ),
                          if (_long)
                            SwitchListTile(
                              key: const ValueKey('share-as-pages'),
                              title: Text(l.shareAsMushafPages),
                              subtitle: Text(l.shareAsMushafPagesHint),
                              value: _asPages,
                              onChanged: (v) {
                                setState(() => _asPages = v);
                                unawaited(_rebuild());
                              },
                            ),
                          if (doc?.art == null && editionHasTajweed(edition))
                            SwitchListTile(
                              title: Text(l.tajweedColors),
                              value: _options.tajweed,
                              onChanged: (v) =>
                                  _set(_options.copyWith(tajweed: v)),
                            ),
                          if (doc?.art == null)
                            SwitchListTile(
                              title: Text(l.highlightDivineNames),
                              value: _options.divineNames,
                              onChanged: (v) =>
                                  _set(_options.copyWith(divineNames: v)),
                            ),
                          SwitchListTile(
                            key: const ValueKey('share-brand-colours'),
                            title: Text(l.shareBrandColours),
                            subtitle: Text(l.shareBrandColoursHint),
                            value: _options.brandColours,
                            onChanged: (v) =>
                                _set(_options.copyWith(brandColours: v)),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: FilledButton.icon(
                                    onPressed: doc == null || _busy
                                        ? null
                                        : _share,
                                    icon: const Icon(Icons.ios_share),
                                    label: Text(l.shareButton),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: doc == null || _busy
                                        ? null
                                        : _save,
                                    icon: const Icon(
                                      Icons.photo_library_outlined,
                                    ),
                                    label: Text(l.saveToPhotos),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PagePainter extends CustomPainter {
  _PagePainter(this.doc, this.page);

  final ShareDocument doc;
  final int page;

  @override
  void paint(Canvas canvas, Size size) => doc.paint(canvas, page);

  @override
  bool shouldRepaint(_PagePainter old) => old.doc != doc || old.page != page;
}
