import 'package:flutter/material.dart';

import '../../../../core/theme/interface_style.dart';

import '../../../../core/db/content_database.dart';
import '../../../../core/db/user_database.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../mushaf_screen.dart';
import 'illuminated_frame.dart';
import 'mushaf_page.dart';
import '../../../../core/ui/meta_separator.dart';

/// Services for the selected verses. The most used are in sight: listening,
/// tafsir, copying, sharing, and the marks and fasil; «مشاركة» and «المزيد»
/// open the rest in place. Never taller than [maxHeightShare] of the
/// window (the services scroll inside it), so the page stays in view.
class VerseServicesPanel extends StatefulWidget {
  const VerseServicesPanel({
    super.key,
    required this.verses,
    required this.surahs,
    required this.onMark,
    required this.onSaveToFasil,
    required this.onClose,
    required this.onMultiSelect,
    required this.onTafsir,
    required this.onListen,
    this.onRepeat,
    this.onStudyPreview,
    this.onQiraatPreview,
    this.onVoicePreview,
    required this.onWordStudy,
    required this.onWordMeanings,
    this.onReflect,
    this.onCopy,
    this.onShareText,
    this.onShareImage,
    this.onShareVideo,
    this.preview,
    this.tajweed,
    this.similarCount = 0,
    this.onSimilar,
    this.onMemorize,
    this.asbabCount = 0,
    this.onAsbab,
    this.onTafsirAudio,
    this.munasabatCount = 0,
    this.onMunasabat,
    this.embedded = false,
  });

  /// Inside focus mode's window: no sheet of its own (no handle, no close
  /// button), the window around it is the surface.
  final bool embedded;

  /// «استمع للتفسير»: shown only when a tafsir recording has the selected
  /// verse (the feature is on and its index lists the verse).
  final VoidCallback? onTafsirAudio;

  /// Reviewed occasions of revelation of the selected verse («أسباب
  /// النزول»); the button shows only when there are some (the feature is
  /// on and a reviewed pack has entries for the verse).
  final int asbabCount;
  final VoidCallback? onAsbab;

  /// Reviewed munasabat of the selected verse («المناسبات»), shown like
  /// [asbabCount].
  final int munasabatCount;
  final VoidCallback? onMunasabat;

  /// Passages similar to the selected verse (mutashabihat); the button
  /// shows only when there are some.
  final int similarCount;
  final VoidCallback? onSimilar;

  /// «احفظ هذه الآيات»: memorization mode over the selected verses.
  final VoidCallback? onMemorize;

  final List<VerseKey> verses;
  final List<SurahRow>? surahs;
  final ValueChanged<MarkKind> onMark;
  final VoidCallback onSaveToFasil;
  final VoidCallback onClose;
  final VoidCallback onMultiSelect;
  final VoidCallback onTafsir;
  final VoidCallback onListen;
  final VoidCallback? onStudyPreview;
  final VoidCallback? onQiraatPreview;
  final VoidCallback? onVoicePreview;

  /// «كرر للحفظ»: repeat the selected verse or stretch, as set in the
  /// repeat sheet.
  final VoidCallback? onRepeat;

  /// Word study: the next tap on the page picks the word.
  /// Null where the edition has no word data (the riwaya editions): the
  /// button is shown disabled.
  final VoidCallback? onWordStudy;

  /// The meanings of the selected verses' words («الميسر في غريب القرآن»).
  final VoidCallback onWordMeanings;

  /// Writes a note on the first selected verse (tadabbur journal).
  final VoidCallback? onReflect;

  /// Copy and share the selected verses. A null callback hides its button
  /// (the riwaya editions have no text that reads right outside the app).
  final VoidCallback? onCopy;
  final VoidCallback? onShareText;
  final VoidCallback? onShareImage;

  /// «مشاركة كمقطع فيديو»: the verses with the recitation, as a reel.
  final VoidCallback? onShareVideo;

  /// The reader's chosen texts for the first selected verse (a translation
  /// or al-Muyassar), shown under the title; null for the Arabic only.
  final Widget? preview;

  /// The tajweed rules of the one selected verse, over the services; null
  /// where there are none to show.
  final Widget? tajweed;

  /// The most of the window's height the panel takes.
  static const maxHeightShare = 0.7;

  /// Its width on tablets and desktop windows.
  static const maxWidth = 560.0;

  @override
  State<VerseServicesPanel> createState() => _VerseServicesPanelState();
}

enum _Open { none, share, more }

class _VerseServicesPanelState extends State<VerseServicesPanel> {
  _Open _open = _Open.none;

  void _toggle(_Open what) =>
      setState(() => _open = _open == what ? _Open.none : what);

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    final digits = NumberFormatter(Localizations.localeOf(context));
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final first = w.verses.first;
    final last = w.verses.last;
    final name = w.surahs == null
        ? ''
        : surahName(context, w.surahs![first.surah - 1]);
    final count = w.verses.length == 2
        ? l.twoVerses
        : l.versesCount(w.verses.length, digits(w.verses.length));
    final one = w.verses.length == 1;
    final title = one
        ? l.servicesVerse(name, digits(first.ayah))
        : first.surah == last.surah
        ? '${l.verseRange(name, digits(first.ayah), digits(last.ayah))} · $count'
        : count;
    // Large text (or elderly mode): fewer, wider tiles.
    final large =
        context.tokens.elderly ||
        MediaQuery.textScalerOf(context).scale(12) > 15;

    final share = [
      if (w.onShareText != null)
        _Tile(Icons.ios_share, l.shareVerseText, w.onShareText),
      if (w.onShareImage != null)
        _Tile(Icons.image_outlined, l.shareVerseImage, w.onShareImage),
      if (w.onShareVideo != null)
        _Tile(
          Icons.movie_outlined,
          l.servicesVideo,
          w.onShareVideo,
          full: l.shareVerseVideo,
        ),
    ];
    final more = [
      if (w.onRepeat != null) _Tile(Icons.repeat, l.hifzRepeat, w.onRepeat),
      if (w.onMemorize != null)
        _Tile(
          Icons.psychology_outlined,
          l.servicesMemorize,
          w.onMemorize,
          full: l.memorizeVerses,
        ),
      if (w.onTafsirAudio != null)
        _Tile(Icons.headphones_outlined, l.tafsirAudioListen, w.onTafsirAudio),
      if (w.onVoicePreview != null)
        _Tile(
          Icons.mic_none,
          ar ? 'الوضع الصوتي' : 'Voice controls',
          w.onVoicePreview,
        ),
      _Tile(Icons.notes, l.wordMeanings, w.onWordMeanings),
      // Shown disabled where the edition has no word data.
      _Tile(Icons.touch_app_outlined, l.wordStudy, w.onWordStudy),
      if (w.onQiraatPreview != null)
        _Tile(
          Icons.compare_arrows,
          ar ? 'مختبر القراءات' : 'Qiraat lab',
          w.onQiraatPreview,
        ),
      if (w.similarCount > 0 && w.onSimilar != null)
        _Tile(
          Icons.compare_arrows,
          l.similarCount(digits(w.similarCount)),
          w.onSimilar,
        ),
      if (w.onStudyPreview != null)
        _Tile(
          Icons.library_books_outlined,
          ar ? 'مساحة التدبّر' : 'Reflection space',
          w.onStudyPreview,
        ),
      if (w.onReflect != null)
        _Tile(Icons.edit_note_outlined, l.journalAdd, w.onReflect),
      if (w.asbabCount > 0 && w.onAsbab != null)
        _Tile(
          Icons.history_edu_outlined,
          l.asbabCount(digits(w.asbabCount)),
          w.onAsbab,
        ),
      if (w.munasabatCount > 0 && w.onMunasabat != null)
        _Tile(
          Icons.link,
          l.munasabatCount(digits(w.munasabatCount)),
          w.onMunasabat,
        ),
    ];
    final main = [
      _Tile(Icons.play_arrow, l.listen, w.onListen, primary: true),
      _Tile(
        Icons.menu_book_outlined,
        l.servicesTafsir,
        w.onTafsir,
        full: l.tafsirTitle,
        primary: true,
      ),
      if (w.onCopy != null) _Tile(Icons.copy_outlined, l.copyVerses, w.onCopy),
      if (share.isNotEmpty)
        _Tile(
          Icons.ios_share,
          l.servicesShare,
          () => _toggle(_Open.share),
          open: _open == _Open.share,
        ),
      _Tile(
        _open == _Open.more ? Icons.expand_more : Icons.more_horiz,
        _open == _Open.more ? l.servicesLess : l.servicesMore,
        () => _toggle(_Open.more),
        open: _open == _Open.more,
      ),
    ];
    final marks = [
      for (final (kind, label) in [
        (MarkKind.reading, l.markReading),
        (MarkKind.review, l.markReview),
        (MarkKind.hifz, l.markHifz),
        (MarkKind.tadabbur, l.markTadabbur),
      ])
        _Tile(
          Icons.bookmark,
          label,
          () => w.onMark(kind),
          color: Color(kind.color),
        ),
      _Tile(
        Icons.bookmark_add_outlined,
        l.servicesFasil,
        w.onSaveToFasil,
        full: l.fasilSaveHere,
      ),
    ];

    final header = Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            liveRegion: true,
            label: one
                ? '${l.servicesTitle}: ${l.surahWord(name)} | '
                      '${l.verseSelected(digits(first.ayah))}'
                : spokenMeta('${l.servicesTitle}: $title'),
            excludeSemantics: true,
            child: MetaText(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: one ? 16 : 14,
                height: 1.3,
                fontWeight: FontWeight.w700,
                color: t.ink,
              ),
            ),
          ),
        ),
        const SizedBox(width: 4),
        Flexible(
          child: _MultiSelectChip(label: l.multiSelect, onTap: w.onMultiSelect),
        ),
        if (!w.embedded)
          IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: w.onClose,
            icon: const Icon(Icons.close),
          ),
      ],
    );

    final services = LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= 480;
        final moreColumns = large ? 3 : (wide ? 6 : 4);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (w.preview != null)
              Container(
                constraints: const BoxConstraints(maxHeight: 96),
                margin: const EdgeInsets.only(bottom: 8),
                child: SingleChildScrollView(child: w.preview),
              ),
            ?w.tajweed,
            _TileGrid(tiles: main, columns: large ? 3 : main.length, gap: 8),
            if (_open == _Open.share) ...[
              const SizedBox(height: 8),
              _TileGrid(tiles: share, columns: share.length, gap: 8),
            ],
            const SizedBox(height: 8),
            large
                ? _TileGrid(tiles: marks, columns: 3, gap: 6)
                : _MarkStrip(tiles: marks),
            if (_open == _Open.more) ...[
              const SizedBox(height: 8),
              _TileGrid(tiles: more, columns: moreColumns, gap: 6, small: true),
            ],
          ],
        );
      },
    );

    if (w.embedded) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [header, const SizedBox(height: 4), services],
      );
    }
    return Align(
      alignment: Alignment.bottomCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: VerseServicesPanel.maxWidth,
          maxHeight:
              MediaQuery.sizeOf(context).height *
              VerseServicesPanel.maxHeightShare,
        ),
        child: Material(
          color: t.paper,
          elevation: 12,
          shadowColor: context.look.frame.withValues(alpha: .5),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          clipBehavior: Clip.antiAlias,
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: t.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 8, 4),
                  child: header,
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: services,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A service: its icon and short name; screen readers and the pointer's
/// tooltip give the [full] one.
class _Tile {
  const _Tile(
    this.icon,
    this.label,
    this.onTap, {
    String? full,
    this.primary = false,
    this.open,
    this.color,
  }) : full = full ?? label;

  final IconData icon;
  final String label;
  final String full;
  final VoidCallback? onTap;
  final bool primary;

  /// For the tiles that open others in place: whether they are open.
  final bool? open;
  final Color? color;
}

/// The tiles' ground: the screen's own, or a tint of the control colour
/// where that is the sheet's colour too (white and black).
Color serviceTileGround(BuildContext context) {
  final t = context.tokens.colors;
  final apart =
      (t.bg.r - t.paper.r).abs() +
      (t.bg.g - t.paper.g).abs() +
      (t.bg.b - t.paper.b).abs();
  return apart > .07
      ? t.bg
      : Color.alphaBlend(t.control.withValues(alpha: .10), t.paper);
}

/// Rows of [columns] tiles, each row as tall as its tallest label needs.
class _TileGrid extends StatelessWidget {
  const _TileGrid({
    required this.tiles,
    required this.columns,
    required this.gap,
    this.small = false,
  });

  final List<_Tile> tiles;
  final int columns;
  final double gap;
  final bool small;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < tiles.length; i += columns) ...[
        if (i > 0) SizedBox(height: gap),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var j = i; j < i + columns; j++) ...[
                if (j > i) SizedBox(width: gap),
                Expanded(
                  child: j < tiles.length
                      ? _TileButton(tile: tiles[j], small: small)
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      ],
    ],
  );
}

/// The four marks and the fasil in one strip.
class _MarkStrip extends StatelessWidget {
  const _MarkStrip({required this.tiles});

  final List<_Tile> tiles;

  @override
  Widget build(BuildContext context) => Material(
    color: serviceTileGround(context),
    borderRadius: BorderRadius.circular(14),
    clipBehavior: Clip.antiAlias,
    child: IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, tile) in tiles.indexed) ...[
            if (i > 0)
              VerticalDivider(
                width: 1,
                thickness: 1,
                indent: 14,
                endIndent: 14,
                color: context.tokens.colors.border,
              ),
            Expanded(child: _TileButton(tile: tile, inStrip: true)),
          ],
        ],
      ),
    ),
  );
}

class _TileButton extends StatelessWidget {
  const _TileButton({
    required this.tile,
    this.small = false,
    this.inStrip = false,
  });

  final _Tile tile;
  final bool small;
  final bool inStrip;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens.colors;
    final open = tile.open ?? false;
    final enabled = tile.onTap != null;
    final radius = BorderRadius.circular(14);
    Widget child = Material(
      color: inStrip || open
          ? Colors.transparent
          : tile.primary
          ? t.control
          : serviceTileGround(context),
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: open ? BorderSide(color: t.control, width: 1.5) : BorderSide.none,
      ),
      child: InkWell(
        onTap: tile.onTap,
        borderRadius: radius,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: inStrip ? 56 : 62),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
            child: Opacity(
              opacity: enabled ? 1 : .4,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    tile.icon,
                    size: 22,
                    color:
                        tile.color ?? (tile.primary ? t.onControl : t.control),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    tile.label,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: small ? 11 : 12,
                      height: 1.3,
                      fontWeight: FontWeight.w500,
                      color: tile.primary ? t.onControl : t.ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (tile.full != tile.label) {
      child = Tooltip(
        message: tile.full,
        excludeFromSemantics: true,
        child: child,
      );
    }
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      expanded: tile.open,
      label: tile.full,
      onTap: tile.onTap,
      excludeSemantics: true,
      child: child,
    );
  }
}

/// «تحديد عدة آيات», beside the verse's name: small to look at, 48 to
/// touch.
class _MultiSelectChip extends StatelessWidget {
  const _MultiSelectChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens.colors;
    return Semantics(
      container: true,
      button: true,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            widthFactor: 1,
            heightFactor: 1,
            child: Ink(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: serviceTileGround(context),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.format_line_spacing, size: 18, color: t.control),
                  const SizedBox(width: 6),
                  Flexible(
                    // One line, made smaller rather than broken.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.3,
                          fontWeight: FontWeight.w600,
                          color: t.control,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
