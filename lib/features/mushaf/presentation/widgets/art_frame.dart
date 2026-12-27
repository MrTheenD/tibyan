import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import 'fasil_bookmarks.dart' show FasilKeepClear;
import 'illuminated_frame.dart';
import 'theme_art.dart';
import 'opening_art.dart';

import 'raster_frame.dart';
import '../../../../core/ui/meta_separator.dart';

/// The page in a heritage theme, laid out as approved: the juz ✦ hizb ✦
/// surah cartouche above the frame, the theme's frame around the page, and
/// the page number in the theme's verse marker below it. The quarter that
/// starts on the page, the next page's first word and the reading tools
/// are in the screen's reading bar, under the pages.
class ArtPageFrame extends StatelessWidget {
  const ArtPageFrame({
    super.key,
    required this.art,
    required this.info,
    required this.child,
    this.onJuzTap,
    this.onHizbTap,
    this.onSurahTap,
    this.onSurahLongPress,
    this.onJuzLongPress,
    this.onHizbLongPress,
    this.onBannerLongPress,
    this.onPageTap,
    this.linePadding,
  });

  static const cartoucheSpace = 50.0;
  static const numberSpace = 40.0;

  /// Room between the frame and the page's text on the ornate pages.
  static const gap = 8.0;

  /// Room between the frame's inner edge, on each side, and the page on
  /// a text page: small, since the page keeps its own margin around its
  /// ink, and the same on every side.
  static const clearance = 4.0;

  /// Null while the art loads.
  final ThemeArtPictures? art;
  final FrameInfo? info;
  final Widget child;
  final VoidCallback? onJuzTap;
  final VoidCallback? onHizbTap;
  final VoidCallback? onSurahTap;

  /// A long press on the surah's name (sharing and printing it).
  final VoidCallback? onSurahLongPress;

  /// A long press on the juz, and on the hizb: the same for them.
  final VoidCallback? onJuzLongPress;
  final VoidCallback? onHizbLongPress;

  /// A long press on a surah's banner inside the page, with its number.
  final void Function(int surah)? onBannerLongPress;
  final VoidCallback? onPageTap;

  final EdgeInsets Function(Size page)? linePadding;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens.colors;
    final l = AppLocalizations.of(context);
    final digits = NumberFormatter(Localizations.localeOf(context));
    final info = this.info;

    final framed = LayoutBuilder(
      builder: (context, box) {
        final insets =
            art?.layout(box.biggest).insets ?? const EdgeInsets.all(20);
        final pad = insets + const EdgeInsets.all(clearance);
        final linePad =
            linePadding?.call(pad.deflateSize(box.biggest)) ?? EdgeInsets.zero;
        final slot =
            (box.maxHeight - pad.vertical - linePad.vertical) /
            IlluminatedFrame.lines;
        final top = pad.top + linePad.top;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: RasterFrame(
                cache:
                    'art|${t.paper.toARGB32()}|${identityHashCode(art)}'
                    '|$clearance',
                painter: ArtFramePainter(art: art, paper: t.paper),
              ),
            ),
            Positioned.fill(
              child: Padding(padding: pad, child: child),
            ),
            for (final b in info?.banners ?? const <SurahBanner>[])
              Positioned(
                top: top + b.line * slot,
                left: pad.left,
                right: pad.right,
                height: slot * b.slots,
                child: surahBannerGestures(
                  ArtSurahBanner(banner: b, art: art),
                  b.number,
                  onBannerLongPress,
                ),
              ),
          ],
        );
      },
    );

    return Column(
      children: [
        SizedBox(
          height: cartoucheSpace,
          child: info == null
              ? null
              // The theme's own surah header: the surah on top, the juz
              // and hizb under it, in its name box.
              : FasilKeepClear(
                  child: ArtHeader(
                    art: art,
                    inset: 0.05,
                    content: DefaultTextStyle.merge(
                      style: TextStyle(
                        fontFamily: 'UthmanTahaNaskh',
                        color: t.ink,
                        height: 1.25,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _SmallTap(
                            label: info.surahName,
                            bold: true,
                            fontSize: 16,
                            onTap: onSurahTap,
                            onLongPress: onSurahLongPress,
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _SmallTap(
                                label: l.juzLabel(digits(info.juz)),
                                fontSize: 12.5,
                                onTap: onJuzTap,
                                onLongPress: onJuzLongPress,
                              ),
                              if (info.hizb case final hizb?) ...[
                                FrameStar(color: t.marker),
                                _SmallTap(
                                  label: hizbShort(
                                    l,
                                    digits,
                                    hizb,
                                    info.quarter,
                                  ),
                                  semanticLabel: hizbSpoken(l, digits, info),
                                  fontSize: 12.5,
                                  onTap: onHizbTap,
                                  onLongPress: onHizbLongPress,
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        ),
        Expanded(child: framed),
        SizedBox(
          height: numberSpace,
          child: info == null
              ? null
              : Center(
                  child: ArtPageNumber(
                    art: art,
                    page: info.page,
                    onTap: onPageTap,
                  ),
                ),
        ),
      ],
    );
  }
}

/// A label in the header above the frame that opens its index. Kept
/// tight: the header's name box holds two lines of them.
class _SmallTap extends StatelessWidget {
  const _SmallTap({
    required this.label,
    required this.fontSize,
    this.onTap,
    this.onLongPress,
    this.bold = false,
    this.semanticLabel,
  });

  final String label;

  /// What a screen reader says instead of [label].
  final String? semanticLabel;
  final double fontSize;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool bold;

  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    label: semanticLabel ?? label,
    excludeSemantics: true,
    onTap: onTap,
    onLongPress: onLongPress,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(
          label,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ),
    ),
  );
}

/// The page number in the theme's verse marker; a tap opens «go to page».
class ArtPageNumber extends StatelessWidget {
  const ArtPageNumber({
    super.key,
    required this.art,
    required this.page,
    this.onTap,
    this.height = 46,
  });

  final ThemeArtPictures? art;
  final int page;
  final VoidCallback? onTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    final marker = art?.marker;
    if (marker == null) {
      return FrameTap(
        label: NumberFormatter(Localizations.localeOf(context))(page),
        bold: true,
        semanticLabel: l.pageOf('$page'),
        onTap: onTap,
      );
    }
    final width = height * marker.size.width / marker.size.height;
    return Semantics(
      button: onTap != null,
      label: l.pageOf('$page'),
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          // At least 44 px wide, so it is easy to tap.
          width: width < 44 ? 44 : width,
          height: height,
          child: CustomPaint(
            painter: ArtMarkerPainter(
              marker: marker,
              number: page,
              digits: t.ink,
            ),
          ),
        ),
      ),
    );
  }
}

/// [content] centred in the theme's surah header, inside its name box.
class ArtHeader extends StatelessWidget {
  const ArtHeader({
    super.key,
    required this.art,
    required this.content,
    this.background,
    this.inset = 0.15,
  });

  final ThemeArtPictures? art;
  final Widget content;

  /// Share of the name box's width kept clear at each end.
  final double inset;

  /// Fills the whole box first (hides a printed header underneath).
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final header = art?.header;
    return LayoutBuilder(
      builder: (context, box) {
        final all = Offset.zero & box.biggest;
        final slot = header == null
            ? all.deflate(box.maxHeight * 0.1)
            : header.slot == null
            ? fittedArt(header.size, all).deflate(box.maxHeight * 0.1)
            : slotIn(header.slot!, header.size, fittedArt(header.size, all));
        return Stack(
          children: [
            Positioned.fill(
              child: header == null
                  ? ColoredBox(color: background ?? Colors.transparent)
                  : CustomPaint(
                      painter: ArtPicturePainter(
                        header,
                        background: background,
                      ),
                    ),
            ),
            Positioned.fromRect(
              // The name box's ends are curved or notched: keep the text
              // clear of them.
              rect: Rect.fromLTRB(
                slot.left + slot.width * inset,
                slot.top + 1,
                slot.right - slot.width * inset,
                slot.bottom - 1,
              ),
              child: Center(
                child: FittedBox(fit: BoxFit.scaleDown, child: content),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// A surah header over the page in the theme's header art: the surah's
/// number, name and type in its name box, and its verse count and place
/// in revelation under them where the box is tall enough.
class ArtSurahBanner extends StatelessWidget {
  const ArtSurahBanner({super.key, required this.banner, required this.art});

  final SurahBanner banner;
  final ThemeArtPictures? art;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    final digits = NumberFormatter(Localizations.localeOf(context));
    final b = banner;
    final type = b.meccan ? l.meccan : l.medinan;
    final title = l.surahBannerTitle(digits(b.number), b.name, type);
    final info = b.after == null
        ? l.surahBannerInfoFirst(digits(b.ayahCount), digits(b.order))
        : l.surahBannerInfo(digits(b.ayahCount), digits(b.order), b.after!);
    return Semantics(
      header: true,
      label: spokenMeta('$title. $info'),
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, box) {
          // The info line only where the name box leaves room for it.
          final header = art?.header;
          final slotH = header?.slot == null
              ? box.maxHeight * 0.8
              : header!.slot!.height /
                    header.size.height *
                    fittedArt(header.size, Offset.zero & box.biggest).height;
          return ArtHeader(
            art: art,
            // Opaque: the printed header underneath must not show.
            background: t.paper,
            content: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  MetaText(
                    title,
                    style: TextStyle(
                      fontFamily: 'UthmanTahaNaskh',
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      height: 1.2,
                      color: t.ink,
                    ),
                  ),
                  if (slotH >= 26)
                    MetaText(
                      info,
                      style: TextStyle(
                        fontFamily: 'KFGQPCAN',
                        fontSize: 10.5,
                        height: 1.3,
                        color: t.ink,
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The ornate page (cover, opening pages, splash) in a heritage theme: the
/// theme's frame, its surah header at the top and bottom with [top] and
/// [bottom] in their name boxes, the page between them, and the page
/// number in the theme's marker under the frame.
class ArtOrnateFrame extends StatelessWidget {
  const ArtOrnateFrame({
    super.key,
    required this.art,
    required this.top,
    required this.bottom,
    required this.child,
    this.page,
    this.onPageTap,
  });

  final ThemeArtPictures? art;
  final Widget top;
  final Widget bottom;
  final Widget child;
  final int? page;
  final VoidCallback? onPageTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens.colors;
    final opening = context.tokens.style.opening;
    final body = opening != null
        ? OpeningArtBody(asset: opening, top: top, bottom: bottom, child: child)
        : LayoutBuilder(
            builder: (context, box) {
              final w = box.maxWidth;
              final h = box.maxHeight;
              final inset = art?.layout(box.biggest).inset ?? 20;
              final pad = inset + ArtPageFrame.gap;
              final header = art?.header;
              final headerW = w - 2 * pad;
              final aspect = header == null
                  ? 8.0
                  : header.size.width / header.size.height;
              final headerH = math.max(
                34.0,
                math.min(headerW / aspect, h * 0.12),
              );
              Widget cartouche(double y, Widget content) => Positioned(
                top: y,
                left: pad,
                width: headerW,
                height: headerH,
                child: ArtHeader(
                  art: art,
                  content: DefaultTextStyle.merge(
                    style: TextStyle(
                      fontFamily: 'KFGQPCAN',
                      color: t.ink,
                      height: 1.3,
                    ),
                    textAlign: TextAlign.center,
                    child: content,
                  ),
                ),
              );
              return Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: ArtFramePainter(art: art, paper: t.paper),
                    ),
                  ),
                  Positioned.fromRect(
                    rect: Rect.fromLTRB(
                      pad,
                      pad + headerH + 8,
                      w - pad,
                      h - pad - headerH - 8,
                    ),
                    child: child,
                  ),
                  cartouche(pad, top),
                  cartouche(h - pad - headerH, bottom),
                ],
              );
            },
          );
    if (page == null) return body;
    return Column(
      children: [
        Expanded(child: body),
        SizedBox(
          height: ArtPageFrame.numberSpace,
          child: Center(
            child: ArtPageNumber(art: art, page: page!, onTap: onPageTap),
          ),
        ),
      ],
    );
  }
}

/// The current theme's art in the current mode; null for Zakhrafa or while
/// it loads.
ThemeArtPictures? watchThemeArt(BuildContext context, WidgetRef ref) {
  final tokens = context.tokens;
  if (tokens.style.art == null) return null;
  return ref
      .watch(themeArtProvider((style: tokens.style.id, mode: tokens.mode)))
      .value;
}
