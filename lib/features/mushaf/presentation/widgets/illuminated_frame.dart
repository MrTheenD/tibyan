import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/duotone.dart';
import '../../../../l10n/app_localizations.dart';
import 'art_frame.dart';
import 'fasil_bookmarks.dart' show FasilKeepClear;
import 'opening_art.dart';
import 'raster_frame.dart';
import '../../../../core/ui/meta_separator.dart';

/// Ornament images for the Zakhrafa frame (built by tools/build_ornaments.py).
class FrameImages {
  const FrameImages({
    required this.corner,
    required this.edgeH,
    required this.edgeV,
    required this.rosette,
    required this.margin,
    required this.mosaic,
  });

  /// Top-right corner; mirrored for the other corners.
  final ui.Image corner;

  /// One repeat of the top edge; mirrored for the bottom.
  final ui.Image edgeH;

  /// One repeat of the right edge; mirrored for the left.
  final ui.Image edgeV;
  final ui.Image rosette;
  final ui.Image margin;

  /// Seamless mosaic tile, rendered at 3x.
  final ui.Image mosaic;

  /// Paint that fills with the mosaic at its natural size.
  Paint mosaicPaint() => Paint()
    ..shader = ui.ImageShader(
      mosaic,
      TileMode.repeated,
      TileMode.repeated,
      Matrix4.diagonal3Values(1 / 3, 1 / 3, 1).storage,
    );
}

Future<ui.Image> _load(String name) async {
  final data = await rootBundle.load('assets/ornaments/$name');
  final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
  return (await codec.getNextFrame()).image;
}

/// The Zakhrafa frame's ornament images, recoloured by the mode's
/// [ModeTokens.artTint] when it has one.
final frameImagesProvider = FutureProvider.family<FrameImages, (Color, Color)?>(
  (ref, tint) async {
    final images = await Future.wait([
      _load('frame_corner.png'),
      _load('frame_edge_h.png'),
      _load('frame_edge_v.png'),
      _load('rosette_cartouche.png'),
      _load('rosette_margin.png'),
      _load('mosaic_tile.png'),
    ]);
    final art = tint == null
        ? images
        : await Future.wait([for (final i in images) _duotone(i, tint)]);
    return FrameImages(
      corner: art[0],
      edgeH: art[1],
      edgeV: art[2],
      rosette: art[3],
      margin: art[4],
      mosaic: art[5],
    );
  },
);

/// [image] through [duotoneFilter], once per tint rather than per frame.
Future<ui.Image> _duotone(ui.Image image, (Color, Color) tint) async {
  final filter = duotoneFilter(tint);
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawImage(image, Offset.zero, Paint()..colorFilter = filter);
  final picture = recorder.endRecording();
  try {
    return await picture.toImage(image.width, image.height);
  } finally {
    picture.dispose();
    image.dispose();
  }
}

/// A surah banner inside the page: a long press calls [onLongPress] with
/// the surah's number.
Widget surahBannerGestures(
  Widget banner,
  int surah,
  void Function(int surah)? onLongPress,
) => onLongPress == null
    ? banner
    : GestureDetector(
        behavior: HitTestBehavior.translucent,
        onLongPress: () => onLongPress(surah),
        child: banner,
      );

/// What the frame shows around one page.
class FrameInfo {
  const FrameInfo({
    required this.page,
    required this.juz,
    required this.hizb,
    required this.surahName,
    this.quarter,
    this.catchword,
    this.catchwordImage = false,
    this.banners = const [],
    this.quarters = const [],
    this.basmalaLines = const {},
    this.outerRight = true,
  });

  /// Line slots of the basmala under a surah header, drawn a little larger.
  final Set<int> basmalaLines;

  /// Surahs that start on this page, drawn over their printed header line.
  final List<SurahBanner> banners;

  /// Hizb quarters that start on this page, marked in the margin.
  final List<QuarterMark> quarters;

  /// Margin marks go on the outer edge: right for odd pages.
  final bool outerRight;

  final int page;
  final int juz;

  /// Null where the edition's hizb divisions are not in its sources (the
  /// riwaya editions); the frame then shows the juz alone.
  final int? hizb;
  final String surahName;

  /// The hizb quarter (1..240) of the page: the last that starts on it, else
  /// the one it goes on with; null where [hizb] is.
  final int? quarter;

  /// First word of the next page, shown under the frame.
  final String? catchword;

  /// The catchword is cut from the next page's image (Shamarly), even
  /// where [catchword] is not known as text; see [CatchwordView].
  final bool catchwordImage;

  /// Whether there is a catchword to show.
  bool get hasCatchword => catchword != null || catchwordImage;

  FrameInfo copyWith({String? surahName}) => FrameInfo(
    page: page,
    juz: juz,
    hizb: hizb,
    surahName: surahName ?? this.surahName,
    quarter: quarter,
    catchword: catchword,
    catchwordImage: catchwordImage,
    banners: banners,
    quarters: quarters,
    basmalaLines: basmalaLines,
    outerRight: outerRight,
  );
}

/// A surah header in the frame's own design.
class SurahBanner {
  const SurahBanner({
    required this.line,
    this.slots = 1,
    required this.number,
    required this.name,
    required this.meccan,
    required this.ayahCount,
    required this.order,
    this.after,
  });

  /// Line slot (0..14) of the printed header, and how many slots it takes
  /// (two in the Shamarly edition).
  final int line;
  final int slots;
  final int number;
  final String name;
  final bool meccan;
  final int ayahCount;

  /// Place in the order of revelation, and the surah revealed just before.
  final int order;
  final String? after;
}

/// The start of a hizb quarter.
class QuarterMark {
  const QuarterMark({
    required this.line,
    required this.quarter,
    required this.surah,
    required this.ayah,
  });

  final int line;

  /// 1..240 over the whole mushaf.
  final int quarter;
  final int surah;
  final int ayah;
}

/// The illuminated page frame: an ornamental band, a cartouche with the
/// juz, hizb and surah on the top band, and the page number centred on the
/// bottom band. The strip under it (the quarter, the reading tools and the
/// next page's first word) is the screen's reading bar, outside the pages.
class IlluminatedFrame extends ConsumerWidget {
  const IlluminatedFrame({
    super.key,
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

  /// A long press on a surah's banner inside the page, with its number
  /// (sharing and printing it).
  final void Function(int surah)? onBannerLongPress;

  /// Room the page keeps above its first line and below its last, for a
  /// page of the given size; the banners and margin marks follow it.
  final EdgeInsets Function(Size page)? linePadding;

  static const band = 30.0;
  static const lines = 15;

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
  final VoidCallback? onPageTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // A plain theme has no frame at all: a box above the page and a circle
    // under it. Elderly mode uses it in every theme, so the page is as
    // large as the screen allows.
    if (context.tokens.style.frame.outerStyle == 'plain' ||
        context.tokens.elderly) {
      return PlainFrame(
        info: info,
        onJuzTap: onJuzTap,
        onHizbTap: onHizbTap,
        onSurahTap: onSurahTap,
        onSurahLongPress: onSurahLongPress,
        onJuzLongPress: onJuzLongPress,
        onHizbLongPress: onHizbLongPress,
        onPageTap: onPageTap,
        child: child,
      );
    }
    // A heritage theme draws its own frame from its art.
    if (context.tokens.style.art != null) {
      return ArtPageFrame(
        art: watchThemeArt(context, ref),
        info: info,
        onJuzTap: onJuzTap,
        onHizbTap: onHizbTap,
        onSurahTap: onSurahTap,
        onSurahLongPress: onSurahLongPress,
        onJuzLongPress: onJuzLongPress,
        onHizbLongPress: onHizbLongPress,
        onBannerLongPress: onBannerLongPress,
        onPageTap: onPageTap,
        linePadding: linePadding,
        child: child,
      );
    }
    final images = ref
        .watch(frameImagesProvider(context.tokens.colors.artTint))
        .value;
    final overlays = LayoutBuilder(
      builder: (context, box) {
        const inset = band + 6;
        final pad =
            linePadding?.call(
              Size(box.maxWidth - 2 * inset, box.maxHeight - 2 * inset),
            ) ??
            EdgeInsets.zero;
        final slot = (box.maxHeight - 2 * inset - pad.vertical) / lines;
        final top = inset + pad.top;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            for (final b in info?.banners ?? const <SurahBanner>[])
              Positioned(
                top: top + b.line * slot,
                left: inset - 4,
                right: inset - 4,
                height: slot * b.slots,
                child: surahBannerGestures(
                  SurahBannerView(banner: b, images: images),
                  b.number,
                  onBannerLongPress,
                ),
              ),
          ],
        );
      },
    );
    final tokens = context.tokens;
    final t = tokens.colors;
    final l = AppLocalizations.of(context);
    final digits = NumberFormatter(Localizations.localeOf(context));
    final cartoucheFill = t.paper;

    return Stack(
      children: [
        Positioned.fill(
          child: RasterFrame(
            cache:
                'zakhrafa|${t.paper.toARGB32()}|${t.marker.toARGB32()}'
                '|${identityHashCode(images)}',
            painter: _FramePainter(
              images: images,
              rule: t.marker,
              paper: t.paper,
            ),
          ),
        ),
        Positioned.fill(
          child: Padding(padding: const EdgeInsets.all(band + 6), child: child),
        ),
        Positioned.fill(child: overlays),
        if (info != null) ...[
          Positioned(
            top: band / 2 - 16,
            left: 0,
            right: 0,
            child: Center(
              child: FasilKeepClear(
                child: _Cartouche(
                  width: 234,
                  height: 32,
                  fill: cartoucheFill,
                  rosette: images?.rosette,
                  child: DefaultTextStyle.merge(
                    style: TextStyle(
                      fontFamily: 'UthmanTahaNaskh',
                      fontSize: 15,
                      color: t.ink,
                    ),
                    // A long surah name or large system text shrinks
                    // to the cartouche instead of overflowing it.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FrameTap(
                            label: l.juzLabel(digits(info!.juz)),
                            onTap: onJuzTap,
                            onLongPress: onJuzLongPress,
                          ),
                          FrameStar(color: t.marker),
                          if (info!.hizb case final hizb?) ...[
                            FrameTap(
                              label: hizbShort(l, digits, hizb, info!.quarter),
                              semanticLabel: hizbSpoken(l, digits, info!),
                              onTap: onHizbTap,
                              onLongPress: onHizbLongPress,
                            ),
                            FrameStar(color: t.marker),
                          ],
                          FrameTap(
                            label: info!.surahName,
                            bold: true,
                            onTap: onSurahTap,
                            onLongPress: onSurahLongPress,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            // Centred on the bottom band.
            bottom: band / 2 - 15,
            left: 0,
            right: 0,
            child: Center(
              child: _Cartouche(
                width: 74,
                height: 30,
                fill: cartoucheFill,
                rosette: images?.margin,
                child: FrameTap(
                  label: digits(info!.page),
                  bold: true,
                  semanticLabel: l.pageOf('${info!.page}'),
                  onTap: onPageTap,
                  fontSize: 15,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Arabic-Indic digits in Arabic, Western digits otherwise.
class NumberFormatter {
  NumberFormatter(Locale locale) : _arabic = locale.languageCode == 'ar';

  /// [text]'s whole number, in Latin, Arabic-Indic or Persian digits.
  static int? parse(String text) => int.tryParse(
    text.trim().replaceAllMapped(
      RegExp('[\u0660-\u0669\u06F0-\u06F9]'),
      (m) => '${m[0]!.codeUnitAt(0) & 0xF}',
    ),
  );

  /// Lets a number field take digits in any of those scripts.
  static final digitsInput = FilteringTextInputFormatter.allow(
    RegExp('[0-9\u0660-\u0669\u06F0-\u06F9]'),
  );

  final bool _arabic;

  /// A decimal number's text ("2.5") with Arabic-Indic digits in Arabic.
  String decimal(String text) => _arabic
      ? text.replaceAll('.', '٫').split('').map((c) {
          final d = int.tryParse(c);
          return d == null ? c : String.fromCharCode(0x0660 + d);
        }).join()
      : text;

  String call(int n) => _arabic
      ? n
            .toString()
            .split('')
            .map((d) => String.fromCharCode(0x0660 + int.parse(d)))
            .join()
      : '$n';
}

class FrameStar extends StatelessWidget {
  const FrameStar({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Text('✦', style: TextStyle(color: color, fontSize: 10)),
    ),
  );
}

/// A label on the frame that opens something when tapped.
class FrameTap extends StatelessWidget {
  const FrameTap({
    super.key,
    required this.label,
    this.onTap,
    this.onLongPress,
    this.bold = false,
    this.semanticLabel,
    this.fontSize,
  });

  final String label;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool bold;
  final String? semanticLabel;
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      label: semanticLabel ?? label,
      excludeSemantics: true,
      onTap: onTap,
      onLongPress: onLongPress,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 32, minWidth: 32),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'UthmanTahaNaskh',
                  fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
                  fontSize: fontSize,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A rounded capsule with a rosette on each end.
class _Cartouche extends StatelessWidget {
  const _Cartouche({
    required this.width,
    required this.height,
    required this.fill,
    required this.rosette,
    required this.child,
  });

  final double width;
  final double height;
  final Color fill;
  final ui.Image? rosette;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens.colors;
    final r = height * 0.9;
    return SizedBox(
      width: width + r * 1.2,
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(height / 2),
              border: Border.all(color: t.frame, width: 2.4),
            ),
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(height / 2),
              border: Border.all(color: t.marker, width: 1),
            ),
            child: DefaultTextStyle.merge(
              style: TextStyle(color: t.ink),
              child: Center(child: child),
            ),
          ),
          if (rosette != null) ...[
            Positioned(
              left: 0,
              child: RawImage(image: rosette, width: r, height: r),
            ),
            Positioned(
              right: 0,
              child: RawImage(image: rosette, width: r, height: r),
            ),
          ],
        ],
      ),
    );
  }
}

/// The Zakhrafa frame alone (its ornament band, rules and paper) around
/// [child], in the given colours: for the theme previews.
class ZakhrafaFramePreview extends ConsumerWidget {
  const ZakhrafaFramePreview({
    super.key,
    required this.paper,
    required this.rule,
    required this.child,
    this.tint,
  });

  final Color paper;
  final Color rule;
  final Widget child;

  /// The previewed mode's [ModeTokens.artTint].
  final (Color, Color)? tint;

  @override
  Widget build(BuildContext context, WidgetRef ref) => CustomPaint(
    painter: _FramePainter(
      images: ref.watch(frameImagesProvider(tint)).value,
      rule: rule,
      paper: paper,
    ),
    child: Padding(
      padding: const EdgeInsets.all(IlluminatedFrame.band + 6),
      child: child,
    ),
  );
}

/// The Zakhrafa frame's painter alone, for a printed page.
CustomPainter zakhrafaFramePainter({
  required FrameImages images,
  required Color rule,
  required Color paper,
}) => _FramePainter(images: images, rule: rule, paper: paper);

class _FramePainter extends CustomPainter {
  _FramePainter({
    required this.images,
    required this.rule,
    required this.paper,
    this.band = IlluminatedFrame.band,
    this.fillPaper = true,
  });

  /// Null while the images load: only the paper shows meanwhile.
  final FrameImages? images;
  final Color rule;
  final Color paper;
  final double band;

  /// Paint the paper inside the band (off for the ornate pages, whose
  /// mosaic shows through).
  final bool fillPaper;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final images = this.images;
    if (images == null) {
      if (fillPaper) {
        canvas.drawRect(
          Rect.fromLTRB(band, band, w - band, h - band),
          Paint()..color = paper,
        );
      }
      return;
    }
    final paint = Paint()..filterQuality = FilterQuality.medium;
    final c = band * images.corner.width / images.edgeH.height;

    // Paper inside the band, and two fine rules along its inner edge.
    if (fillPaper) {
      canvas.drawRect(
        Rect.fromLTRB(band, band, w - band, h - band),
        Paint()..color = paper,
      );
    }
    final inner = Rect.fromLTRB(band - 3, band - 3, w - band + 3, h - band + 3);
    canvas.drawRect(
      inner,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = rule,
    );

    void draw(
      ui.Image img,
      Rect dst, {
      bool flipX = false,
      bool flipY = false,
    }) {
      canvas.save();
      canvas.translate(dst.center.dx, dst.center.dy);
      canvas.scale(flipX ? -1 : 1, flipY ? -1 : 1);
      final src = Rect.fromLTWH(
        0,
        0,
        img.width.toDouble(),
        img.height.toDouble(),
      );
      canvas.drawImageRect(
        img,
        src,
        Rect.fromCenter(
          center: Offset.zero,
          width: dst.width,
          height: dst.height,
        ),
        paint,
      );
      canvas.restore();
    }

    // Everything below stays inside the band: the corner pieces are larger
    // than the band and would otherwise show as squares inside the page.
    //
    // The band is four rectangles, not one even-odd ring path: a path clip
    // over the whole page costs the raster thread a stencil that it builds
    // again every frame, and with three pages in the view this was some
    // sixty milliseconds a frame on a phone. A rectangle clip is a
    // scissor, which is free.
    final topStrip = Rect.fromLTRB(0, 0, w, band);
    final bottomStrip = Rect.fromLTRB(0, h - band, w, h);
    final leftStrip = Rect.fromLTRB(0, band, band, h - band);
    final rightStrip = Rect.fromLTRB(w - band, band, w, h - band);
    void inRect(Rect r, void Function() body) {
      if (r.height <= 0 || r.width <= 0) return;
      canvas.save();
      canvas.clipRect(r);
      body();
      canvas.restore();
    }

    // Edges: whole repeats, stretched a little so they fit exactly.
    final spanX = w - 2 * c;
    final tileW = band * images.edgeH.width / images.edgeH.height;
    final nx = (spanX / tileW).round().clamp(1, 1000);
    final stepX = spanX / nx;
    final spanY = h - 2 * c;
    final tileH = band * images.edgeV.height / images.edgeV.width;
    final ny = (spanY / tileH).round().clamp(1, 1000);
    final stepY = spanY / ny;
    inRect(topStrip, () {
      for (var i = 0; i < nx; i++) {
        final x = c + i * stepX;
        draw(images.edgeH, Rect.fromLTWH(x, 0, stepX + 0.5, band));
      }
      draw(images.corner, Rect.fromLTWH(w - c, 0, c, c));
      draw(images.corner, Rect.fromLTWH(0, 0, c, c), flipX: true);
    });
    inRect(bottomStrip, () {
      for (var i = 0; i < nx; i++) {
        final x = c + i * stepX;
        draw(
          images.edgeH,
          Rect.fromLTWH(x, h - band, stepX + 0.5, band),
          flipY: true,
        );
      }
      draw(images.corner, Rect.fromLTWH(w - c, h - c, c, c), flipY: true);
      draw(
        images.corner,
        Rect.fromLTWH(0, h - c, c, c),
        flipX: true,
        flipY: true,
      );
    });
    inRect(leftStrip, () {
      for (var i = 0; i < ny; i++) {
        final y = c + i * stepY;
        draw(images.edgeV, Rect.fromLTWH(0, y, band, stepY + 0.5), flipX: true);
      }
      draw(images.corner, Rect.fromLTWH(0, 0, c, c), flipX: true);
      draw(
        images.corner,
        Rect.fromLTWH(0, h - c, c, c),
        flipX: true,
        flipY: true,
      );
    });
    inRect(rightStrip, () {
      for (var i = 0; i < ny; i++) {
        final y = c + i * stepY;
        draw(images.edgeV, Rect.fromLTWH(w - band, y, band, stepY + 0.5));
      }
      draw(images.corner, Rect.fromLTWH(w - c, 0, c, c));
      draw(images.corner, Rect.fromLTWH(w - c, h - c, c, c), flipY: true);
    });
  }

  @override
  bool shouldRepaint(_FramePainter old) =>
      old.images != images ||
      old.rule != rule ||
      old.paper != paper ||
      old.band != band ||
      old.fillPaper != fillPaper;
}

/// A surah header over the page: the mosaic band, a cartouche with the
/// surah's number, name and type, its verse count and place in revelation.
class SurahBannerView extends ConsumerWidget {
  const SurahBannerView({
    super.key,
    required this.banner,
    required this.images,
  });

  final SurahBanner banner;
  final FrameImages? images;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // A heritage theme writes the surah in its own header art.
    if (context.tokens.style.art != null) {
      return ArtSurahBanner(banner: banner, art: watchThemeArt(context, ref));
    }
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    final digits = NumberFormatter(Localizations.localeOf(context));
    final b = banner;
    final type = b.meccan ? l.meccan : l.medinan;
    final info = b.after == null
        ? l.surahBannerInfoFirst(digits(b.ayahCount), digits(b.order))
        : l.surahBannerInfo(digits(b.ayahCount), digits(b.order), b.after!);
    final ink = t.ink;
    final text = FittedBox(
      fit: BoxFit.scaleDown,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MetaText(
              l.surahBannerTitle(digits(b.number), b.name, type),
              style: TextStyle(
                fontFamily: 'UthmanTahaNaskh',
                fontWeight: FontWeight.w700,
                fontSize: 15,
                height: 1.2,
                color: ink,
              ),
            ),
            MetaText(
              info,
              style: TextStyle(
                fontFamily: 'KFGQPCAN',
                fontSize: 10.5,
                height: 1.3,
                color: ink,
              ),
            ),
          ],
        ),
      ),
    );
    return Semantics(
      header: true,
      label: spokenMeta(
        '${l.surahBannerTitle(digits(b.number), b.name, type)}. $info',
      ),
      excludeSemantics: true,
      child: CustomPaint(
        painter: _BannerPainter(
          images: images,
          paper: t.paper,
          navy: t.frame,
          rule: t.marker,
        ),
        child: LayoutBuilder(
          builder: (context, box) {
            final h = box.maxHeight;
            return Padding(
              padding: EdgeInsets.symmetric(
                horizontal: h * 0.95,
                vertical: h * 0.1,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: t.paper,
                  borderRadius: BorderRadius.circular(h),
                  border: Border.all(color: t.frame, width: 2),
                ),
                foregroundDecoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(h),
                  border: Border.all(color: t.marker, width: 0.8),
                ),
                child: text,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _BannerPainter extends CustomPainter {
  _BannerPainter({
    required this.images,
    required this.paper,
    required this.navy,
    required this.rule,
  });

  final FrameImages? images;
  final Color paper;
  final Color navy;
  final Color rule;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    // Opaque first: the printed header underneath must not show.
    canvas.drawRect(r, Paint()..color = paper);
    final img = images;
    if (img != null) canvas.drawRect(r, img.mosaicPaint());
    canvas.drawRect(
      r.deflate(1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = navy,
    );
    canvas.drawRect(
      r.deflate(4),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = rule,
    );
    if (img != null) {
      final d = size.height * 0.8;
      final src = Rect.fromLTWH(
        0,
        0,
        img.rosette.width.toDouble(),
        img.rosette.height.toDouble(),
      );
      for (final cx in [size.height * 0.5, size.width - size.height * 0.5]) {
        canvas.drawImageRect(
          img.rosette,
          src,
          Rect.fromCenter(
            center: Offset(cx, size.height / 2),
            width: d,
            height: d,
          ),
          Paint(),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_BannerPainter old) =>
      old.images != images || old.paper != paper;
}

/// The fully illuminated page used for the cover, al-Fatiha, the opening
/// of al-Baqarah and the splash: mosaic ground, outer frame, a framed
/// central panel, and a cartouche above and below it.
class OrnateFrame extends ConsumerWidget {
  const OrnateFrame({
    super.key,
    required this.top,
    required this.bottom,
    required this.child,
    this.page,
    this.onPageTap,
  });

  final Widget top;
  final Widget bottom;
  final Widget child;
  final int? page;
  final VoidCallback? onPageTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (context.tokens.style.art != null) {
      return ArtOrnateFrame(
        art: watchThemeArt(context, ref),
        top: top,
        bottom: bottom,
        page: page,
        onPageTap: onPageTap,
        child: child,
      );
    }
    final images = ref
        .watch(frameImagesProvider(context.tokens.colors.artTint))
        .value;
    final t = context.tokens.colors;
    final l = AppLocalizations.of(context);
    final digits = NumberFormatter(Localizations.localeOf(context));
    const band = IlluminatedFrame.band;

    Widget pageNumber() => _Cartouche(
      width: 74,
      height: 30,
      fill: t.paper,
      rosette: images?.margin,
      child: FrameTap(
        label: digits(page!),
        bold: true,
        semanticLabel: l.pageOf('$page'),
        onTap: onPageTap,
        fontSize: 15,
      ),
    );

    Widget pageCartouche() => Positioned(
      bottom: band / 2 - 15,
      left: 0,
      right: 0,
      child: Center(child: pageNumber()),
    );

    final opening = context.tokens.style.opening;
    final body = opening != null
        ? OpeningArtBody(
            asset: opening,
            top: top,
            bottom: bottom,
            pageNumber: page == null ? null : pageNumber(),
            child: child,
          )
        : LayoutBuilder(
            builder: (context, box) {
              final w = box.maxWidth;
              final h = box.maxHeight;
              final panel = Rect.fromLTRB(26, h * 0.215, w - 26, h * 0.785);
              const inner = 12.0;
              final cartW = (w - 150).clamp(160.0, 320.0);
              final cartH = (h * 0.085).clamp(52.0, 76.0);
              Widget cartouche(double centreY, Widget c) => Positioned(
                top: centreY - cartH / 2,
                left: 0,
                right: 0,
                child: Center(
                  child: _Cartouche(
                    width: cartW,
                    height: cartH,
                    fill: t.paper,
                    rosette: images?.rosette,
                    child: DefaultTextStyle.merge(
                      style: TextStyle(
                        fontFamily: 'KFGQPCAN',
                        color: t.ink,
                        height: 1.3,
                      ),
                      textAlign: TextAlign.center,
                      child: c,
                    ),
                  ),
                ),
              );
              return Stack(
                children: [
                  if (images != null)
                    Positioned.fill(
                      child: CustomPaint(painter: _MosaicPainter(images)),
                    ),
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _FramePainter(
                        images: images,
                        rule: t.marker,
                        paper: t.paper,
                        fillPaper: images == null,
                      ),
                    ),
                  ),
                  Positioned.fromRect(
                    rect: panel.inflate(inner),
                    child: CustomPaint(
                      painter: _FramePainter(
                        images: images,
                        rule: t.marker,
                        paper: t.paper,
                        band: inner,
                      ),
                    ),
                  ),
                  Positioned.fromRect(rect: panel.deflate(4), child: child),
                  cartouche((band + panel.top - inner) / 2, top),
                  cartouche((panel.bottom + inner + h - band) / 2, bottom),
                  if (page != null) pageCartouche(),
                ],
              );
            },
          );
    return body;
  }
}

class _MosaicPainter extends CustomPainter {
  _MosaicPainter(this.images);

  final FrameImages images;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, images.mosaicPaint());
  }

  @override
  bool shouldRepaint(_MosaicPainter old) => old.images != images;
}

/// "Hizb 5", "Quarter of hizb 5", "Half of hizb 5" or "Three quarters of
/// hizb 5" for a quarter numbered 1..240.
String quarterName(AppLocalizations l, NumberFormatter digits, int quarter) {
  final hizb = digits((quarter - 1) ~/ 4 + 1);
  return switch ((quarter - 1) % 4) {
    0 => l.hizbLabel(hizb),
    1 => l.quarterHizb(hizb),
    2 => l.halfHizb(hizb),
    _ => l.threeQuartersHizb(hizb),
  };
}

/// The hizb in a page's top box, with the quarter reached: «الحزب ٢»,
/// «١/٤ الحزب ٢», «١/٢ الحزب ٢» or «٣/٤ الحزب ٢» ("¼ Hizb 2" in English).
/// [quarter] is null where the edition's quarters are not known.
String hizbShort(
  AppLocalizations l,
  NumberFormatter digits,
  int hizb,
  int? quarter,
) {
  final name = l.hizbLabel(digits(hizb));
  final arabic = l.localeName == 'ar';
  return switch (((quarter ?? 1) - 1) % 4) {
    0 => name,
    1 => '${arabic ? '١/٤' : '¼'} $name',
    2 => '${arabic ? '١/٢' : '½'} $name',
    _ => '${arabic ? '٣/٤' : '¾'} $name',
  };
}

/// [hizbShort] in words, for a screen reader.
String? hizbSpoken(
  AppLocalizations l,
  NumberFormatter digits,
  FrameInfo info,
) => switch (info.quarter) {
  final quarter? => quarterName(l, digits, quarter),
  null => null,
};

/// The quarter's name in the catchword's font, size and colour. Its words
/// use the Quran font; its number the mushaf's Naskh, because the Quran
/// font draws digits as verse-end markers.
class QuarterLabel extends StatelessWidget {
  const QuarterLabel({super.key, required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final base = TextStyle(
      fontFamily: 'UthmanicHafs',
      fontSize: 15,
      height: 1.4,
      color: color,
    );
    final digits = RegExp('[\u0660-\u0669]+');
    final spans = <TextSpan>[];
    var i = 0;
    for (final m in digits.allMatches(text)) {
      if (m.start > i) spans.add(TextSpan(text: text.substring(i, m.start)));
      spans.add(
        TextSpan(
          text: m[0],
          style: const TextStyle(fontFamily: 'UthmanTahaNaskh'),
        ),
      );
      i = m.end;
    }
    if (i < text.length) spans.add(TextSpan(text: text.substring(i)));
    return Text.rich(
      TextSpan(style: base, children: spans),
      semanticsLabel: text,
    );
  }
}

/// The plain theme's frame: nothing around the page. A box above it holds
/// the surah, the juz and the hizb; a circle under it holds the page
/// number. The strip under it is the screen's reading bar.
class PlainFrame extends StatelessWidget {
  const PlainFrame({
    super.key,
    required this.info,
    required this.child,
    this.onJuzTap,
    this.onHizbTap,
    this.onSurahTap,
    this.onSurahLongPress,
    this.onJuzLongPress,
    this.onHizbLongPress,
    this.onPageTap,
  });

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
  final VoidCallback? onPageTap;

  /// Room the row of the page number takes.
  static const row = 44.0;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens.colors;
    final l = AppLocalizations.of(context);
    final digits = NumberFormatter(Localizations.localeOf(context));
    final info = this.info;
    final label = TextStyle(
      fontFamily: 'UthmanTahaNaskh',
      fontSize: 14,
      color: t.ink,
      height: 1.3,
    );
    return Column(
      children: [
        if (info != null)
          FasilKeepClear(
            child: Container(
              margin: const EdgeInsets.fromLTRB(10, 2, 10, 4),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                border: Border.all(color: t.border),
                borderRadius: BorderRadius.circular(10),
              ),
              child: DefaultTextStyle.merge(
                style: label,
                // Large text or a long name shrinks to the box.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FrameTap(
                        label: info.surahName,
                        bold: true,
                        onTap: onSurahTap,
                        onLongPress: onSurahLongPress,
                      ),
                      FrameStar(color: t.marker),
                      FrameTap(
                        label: l.juzLabel(digits(info.juz)),
                        onTap: onJuzTap,
                        onLongPress: onJuzLongPress,
                      ),
                      if (info.hizb case final hizb?) ...[
                        FrameStar(color: t.marker),
                        FrameTap(
                          label: hizbShort(l, digits, hizb, info.quarter),
                          semanticLabel: hizbSpoken(l, digits, info),
                          onTap: onHizbTap,
                          onLongPress: onHizbLongPress,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            // No paper here: the page lies on the screen's background.
            child: child,
          ),
        ),
        SizedBox(
          height: row,
          child: info == null
              ? null
              : Center(
                  child: _PageNumber(
                    label: digits(info.page),
                    semanticLabel: l.pageOf('${info.page}'),
                    onTap: onPageTap,
                  ),
                ),
        ),
      ],
    );
  }
}

/// The page number in a plain circle.
class _PageNumber extends StatelessWidget {
  const _PageNumber({
    required this.label,
    required this.semanticLabel,
    this.onTap,
  });

  final String label;
  final String semanticLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens.colors;
    return Semantics(
      button: onTap != null,
      label: semanticLabel,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: t.marker, width: 1.4),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'UthmanicHafs',
              fontSize: 15,
              height: 1,
              color: t.ink,
            ),
          ),
        ),
      ),
    );
  }
}
