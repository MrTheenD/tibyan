import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/core/theme/interface_style.dart';
import 'package:tibyan/core/theme/theme_tokens.dart';
import 'package:tibyan/features/home_widgets/widget_art.dart';
import 'package:tibyan/features/prayer/domain/prayer_settings.dart';
import 'package:tibyan/l10n/app_localizations.dart';

/// Sample texts for the slots, as the widgets fill them. The verse and the
/// dhikr are the app's own data, copied verbatim (content.db 68:48;
/// assets/tasbih/adhkar.json, the staged dhikr's first stage).
const _texts = {
  'text': 'فَٱصۡبِرۡ لِحُكۡمِ رَبِّكَ وَلَا تَكُن كَصَاحِبِ ٱلۡحُوتِ إِذۡ نَادَىٰ وَهُوَ مَكۡظُومٞ ﰯ',
  'ref': 'القلم ٤٨',
  'surah': 'سورة القلم',
  'num': '٤٨',
  'portion': 'الكهف ص ٢٩٣–٣٠٢',
  'day': 'اليوم ١٥ من ٣٠',
  'bar': '0.48',
  'ring': '0.48',
  'pct': '٤٨٪',
  'dhikr': 'سُبْحَانَ اللَّهِ',
  'count': '٢٠',
  'prayer': 'العصر',
  'adhan': 'الأذان ٢:٣٥ م',
  'countdown': '١:١٢:٠٥',
  'rest': '**المغرب** ٤:٥٩ م   **العشاء** ٦:٢١ م',
};

/// «الصلاة القادمة» before each prayer: its name, adhan and the two after.
const _prayers = {
  PrayerKind.fajr: (
    'الفجر',
    'الأذان ٥:٠٧ ص',
    '**الظهر** ١١:٤٧ ص   **العصر** ٢:٣٥ م',
  ),
  PrayerKind.dhuhr: (
    'الظهر',
    'الأذان ١١:٤٧ ص',
    '**العصر** ٢:٣٥ م   **المغرب** ٤:٥٩ م',
  ),
  PrayerKind.asr: (
    'العصر',
    'الأذان ٢:٣٥ م',
    '**المغرب** ٤:٥٩ م   **العشاء** ٦:٢١ م',
  ),
  PrayerKind.maghrib: (
    'المغرب',
    'الأذان ٤:٥٩ م',
    '**العشاء** ٦:٢١ م   **الفجر** ٥:٠٧ ص',
  ),
  PrayerKind.isha: (
    'العشاء',
    'الأذان ٦:٢١ م',
    '**الفجر** ٥:٠٧ ص   **الظهر** ١١:٤٧ ص',
  ),
};

/// The widgets' pictures in a few looks, with sample text in their slots
/// (as the widgets draw it), into build/widgets_preview/. Runs only with
/// RENDER_WIDGETS=1.
void main() {
  final run = Platform.environment['RENDER_WIDGETS'] == '1';

  testWidgets('render the widgets', (tester) async {
    await tester.runAsync(() async {
      final manifest = jsonDecode(
        await rootBundle.loadString('FontManifest.json'),
      ) as List<dynamic>;
      for (final f in manifest.cast<Map<String, dynamic>>()) {
        final loader = FontLoader(f['family'] as String);
        for (final a in (f['fonts'] as List).cast<Map<String, dynamic>>()) {
          loader.addFont(rootBundle.load(Uri.decodeFull(a['asset'] as String)));
        }
        await loader.load();
      }
    });
    final out = Directory('build/widgets_preview')..createSync(recursive: true);
    final l = lookupAppLocalizations(const Locale('ar'));
    tester.view
      ..physicalSize = const Size(1600, 1000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    for (final (style, mode) in const [
      (InterfaceStyle.layli, ThemeModeId.night),
      (InterfaceStyle.layli, ThemeModeId.light),
      (InterfaceStyle.handasi, ThemeModeId.light),
      (InterfaceStyle.handasi, ThemeModeId.night),
      (InterfaceStyle.makhtuta, ThemeModeId.light),
    ]) {
      final look = widgetLook(style, mode);
      final key = GlobalKey();
      final cells = <Widget>[];
      for (final face in WidgetFace.values) {
        if (face == WidgetFace.prayer) continue;
        for (final shape in widgetShapesFor(face)) {
          final art = buildWidgetArt(face, shape, look, l);
          cells.add(_Filled(art: art));
        }
      }
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: RepaintBoundary(
            key: key,
            child: ColoredBox(
              color: const Color(0xFF9A9A9A),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Wrap(spacing: 24, runSpacing: 24, children: cells),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      final bytes = await tester.runAsync(() async {
        final box =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await box.toImage(pixelRatio: 1);
        final d = await image.toByteData(format: ui.ImageByteFormat.png);
        return d!.buffer.asUint8List();
      });
      File('${out.path}/${widgetVariantKey(style, mode)}.png')
          .writeAsBytesSync(bytes!);
    }

    // «الصلاة القادمة»: one row per prayer.
    final key = GlobalKey();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.rtl,
        child: RepaintBoundary(
          key: key,
          child: ColoredBox(
            color: const Color(0xFF9A9A9A),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Wrap(
                spacing: 24,
                runSpacing: 24,
                children: [
                  for (final MapEntry(key: scene, value: t) in _prayers.entries)
                    for (final shape in widgetShapesFor(WidgetFace.prayer))
                      _Filled(
                        art: buildPrayerArt(scene, shape, l, hijriDay: 9),
                        texts: {
                          ..._texts,
                          'prayer': t.$1,
                          'adhan': t.$2,
                          'rest': t.$3,
                        },
                      ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    final bytes = await tester.runAsync(() async {
      final box =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await box.toImage(pixelRatio: 2);
      final d = await image.toByteData(format: ui.ImageByteFormat.png);
      return d!.buffer.asUint8List();
    });
    File('${out.path}/prayer.png').writeAsBytesSync(bytes!);

    // Android's widget picker shows these (`android:previewImage`): each
    // widget in its default shape, in «ليل» at night, as approved.
    final night = widgetLook(InterfaceStyle.layli, ThemeModeId.night);
    final previews = {
      'verse': _Filled(
        art: buildWidgetArt(WidgetFace.verse, WidgetShape.medium, night, l),
      ),
      'khatma': _Filled(
        art: buildWidgetArt(WidgetFace.khatma, WidgetShape.medium, night, l),
      ),
      'tasbih': _Filled(
        art: buildWidgetArt(WidgetFace.tasbih, WidgetShape.medium, night, l),
      ),
      'actions': _Filled(
        art: buildWidgetArt(WidgetFace.actions, WidgetShape.medium, night, l),
      ),
      'prayer': _Filled(
        art: buildPrayerArt(PrayerKind.asr, WidgetShape.small, l, hijriDay: 9),
        texts: {
          ..._texts,
          'prayer': _prayers[PrayerKind.asr]!.$1,
          'adhan': _prayers[PrayerKind.asr]!.$2,
        },
      ),
    };
    final res = Directory('android/app/src/main/res/drawable-nodpi')
      ..createSync(recursive: true);
    for (final MapEntry(key: name, value: cell) in previews.entries) {
      final k = GlobalKey();
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: Center(
            child: RepaintBoundary(key: k, child: cell),
          ),
        ),
      );
      await tester.pump();
      final png = await tester.runAsync(() async {
        final box =
            k.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await box.toImage(pixelRatio: 2);
        final d = await image.toByteData(format: ui.ImageByteFormat.png);
        return d!.buffer.asUint8List();
      });
      File('${res.path}/widget_preview_$name.png').writeAsBytesSync(png!);
    }

    // iOS's widget gallery (WidgetKit): the system asks the extension for a
    // snapshot with `isPreview`, and there is no still-picture setting like
    // Android's `previewImage`. Each extension therefore bundles a picture
    // per widget and home-screen size, shown for that snapshot before the
    // app has written anything to the App Group.
    final iosPreviews = <String, ({String dir, Widget cell})>{
      for (final face in const [
        WidgetFace.khatma,
        WidgetFace.verse,
        WidgetFace.tasbih,
        WidgetFace.actions,
      ])
        for (final shape in widgetShapesFor(face))
          'widget_preview_${face.name}_${shape.name}': (
            dir: face == WidgetFace.tasbih || face == WidgetFace.actions
                ? 'apple/TibyanActions/Assets.xcassets'
                : 'apple/TibyanWidget/Assets.xcassets',
            cell: _Filled(
              art: buildWidgetArt(face, shape, night, l),
              clip: false,
            ),
          ),
      for (final shape in widgetShapesFor(WidgetFace.prayer))
        'widget_preview_prayer_${shape.name}': (
          dir: 'apple/TibyanWidget/Assets.xcassets',
          cell: _Filled(
            art: buildPrayerArt(PrayerKind.asr, shape, l, hijriDay: 9),
            texts: {
              ..._texts,
              'prayer': _prayers[PrayerKind.asr]!.$1,
              'adhan': _prayers[PrayerKind.asr]!.$2,
              'rest': _prayers[PrayerKind.asr]!.$3,
            },
            clip: false,
          ),
        ),
    };
    for (final MapEntry(key: name, value: preview) in iosPreviews.entries) {
      final k = GlobalKey();
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: Center(
            child: RepaintBoundary(key: k, child: preview.cell),
          ),
        ),
      );
      await tester.pump();
      final set = Directory('${preview.dir}/$name.imageset')
        ..createSync(recursive: true);
      for (final scale in const [2, 3]) {
        final png = await tester.runAsync(() async {
          final box =
              k.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await box.toImage(pixelRatio: scale.toDouble());
          final d = await image.toByteData(format: ui.ImageByteFormat.png);
          return d!.buffer.asUint8List();
        });
        File('${set.path}/$name@${scale}x.png').writeAsBytesSync(png!);
      }
      File('${set.path}/Contents.json').writeAsStringSync('''
{
  "images" : [
    {
      "filename" : "$name@2x.png",
      "idiom" : "universal",
      "scale" : "2x"
    },
    {
      "filename" : "$name@3x.png",
      "idiom" : "universal",
      "scale" : "3x"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
''');
    }
  }, skip: !run);
}

/// A picture with its slots filled as a widget would.
class _Filled extends StatelessWidget {
  const _Filled({required this.art, this.texts = _texts, this.clip = true});

  final WidgetArt art;
  final Map<String, String> texts;

  /// Rounded corners as Android's picker shows them; iOS masks the widget
  /// itself, so its pictures are drawn to the edge.
  final bool clip;

  @override
  Widget build(BuildContext context) {
    final s = art.size;
    final content = SizedBox.fromSize(
      size: s,
      child: Stack(
        children: [
          Positioned.fill(child: art.art),
          for (final slot in art.slots)
            Positioned.fromRect(rect: slot.rect, child: _slot(slot)),
        ],
      ),
    );
    return clip
        ? ClipRRect(borderRadius: BorderRadius.circular(22), child: content)
        : content;
  }

  Widget _slot(WidgetSlot slot) {
    final value = texts[slot.id] ?? '';
    if (slot.id == 'bar' || slot.id == 'ring') {
      final p = double.tryParse(value) ?? 0;
      return CustomPaint(
        painter: _Progress(p, slot.color, slot.track!, ring: slot.id == 'ring'),
      );
    }
    final style = TextStyle(
      fontFamily: slot.quran ? 'UthmanicHafs' : 'Changa',
      fontSize: slot.size,
      fontWeight: slot.weight >= 600 ? FontWeight.w700 : FontWeight.w400,
      color: slot.color,
      height: slot.quran ? 1.7 : 1.2,
      shadows: slot.shadow
          ? const [
              Shadow(
                color: Color(0x59000000),
                blurRadius: 14,
                offset: Offset(0, 2),
              ),
            ]
          : null,
    );
    // `**…**`: bold (the names among the prayers after the next).
    final parts = value.split('**');
    // The widgets shrink the text (down to its least size) until it fits.
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: slot.center
          ? Alignment.center
          : ((art.rtl != slot.end)
                ? Alignment.centerRight
                : Alignment.centerLeft),
      child: SizedBox(
        width: slot.rect.width,
        child: Text.rich(
          TextSpan(
            children: [
              for (var i = 0; i < parts.length; i++)
                TextSpan(
                  text: parts[i],
                  style: i.isOdd
                      ? const TextStyle(fontWeight: FontWeight.w700)
                      : null,
                ),
            ],
          ),
          textAlign: slot.center
              ? TextAlign.center
              : (slot.end ? TextAlign.end : TextAlign.start),
          textDirection: art.rtl ? TextDirection.rtl : TextDirection.ltr,
          style: style,
        ),
      ),
    );
  }
}

class _Progress extends CustomPainter {
  _Progress(this.p, this.color, this.track, {required this.ring});

  final double p;
  final Color color, track;
  final bool ring;

  @override
  void paint(Canvas canvas, Size size) {
    if (ring) {
      final r = size.shortestSide / 2 - 3;
      final c = size.center(Offset.zero);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round;
      canvas.drawCircle(c, r, paint..color = track);
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        -math.pi / 2,
        2 * math.pi * p,
        false,
        paint..color = color,
      );
      return;
    }
    final rr = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.height / 2),
    );
    canvas.drawRRect(rr, Paint()..color = track);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * (1 - p), 0, size.width * p, size.height),
        Radius.circular(size.height / 2),
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_Progress o) => o.p != p;
}
