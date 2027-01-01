import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/core/theme/app_theme.dart';
import 'package:tibyan/core/theme/interface_style.dart';
import 'package:tibyan/core/theme/theme_registry.dart';
import 'package:tibyan/core/theme/theme_tokens.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/verse_services.dart';
import 'package:tibyan/l10n/app_localizations.dart';

/// The ayah services: the essentials in sight, «مشاركة» and «المزيد» in
/// place, every service still there with its condition, and never more
/// than 70% of the window.
void main() {
  late ThemeRegistry registry;
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    registry = await ThemeRegistry.load(rootBundle);
  });

  final calls = <String>[];
  VoidCallback did(String what) =>
      () => calls.add(what);

  /// Every service at once.
  VerseServicesPanel full({bool embedded = false}) => VerseServicesPanel(
    embedded: embedded,
    verses: const [(surah: 2, ayah: 144)],
    surahs: null,
    onMark: (k) => calls.add('mark ${k.name}'),
    onSaveToFasil: did('fasil'),
    onClose: did('close'),
    onMultiSelect: did('multi'),
    onTafsir: did('tafsir'),
    onListen: did('listen'),
    onRepeat: did('repeat'),
    onStudyPreview: did('study'),
    onQiraatPreview: did('qiraat'),
    onVoicePreview: did('voice'),
    onWordStudy: did('word'),
    onWordMeanings: did('meanings'),
    onReflect: did('reflect'),
    onCopy: did('copy'),
    onShareText: did('text'),
    onShareImage: did('image'),
    onShareVideo: did('video'),
    similarCount: 1,
    onSimilar: did('similar'),
    onMemorize: did('memorize'),
    asbabCount: 2,
    onAsbab: did('asbab'),
    onTafsirAudio: did('tafsirAudio'),
    munasabatCount: 1,
    onMunasabat: did('munasabat'),
  );

  Future<void> pump(
    WidgetTester tester,
    Widget panel, {
    Size size = const Size(360, 640),
    double scale = 1,
    bool elderly = false,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildTheme(
          style: registry.byId('zakhrafa'),
          mode: ThemeModeId.light,
          uiFont: UiFont.changa,
          elderly: elderly,
          interfaceStyle: defaultInterfaceStyle,
        ),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        // As on the page: at the bottom, free to grow upward.
        home: Scaffold(
          body: Stack(
            children: [Positioned(left: 0, right: 0, bottom: 0, child: panel)],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  double height(WidgetTester tester) =>
      tester.getSize(find.byType(VerseServicesPanel)).height;

  testWidgets('no overflow, and at most 70% of the window, at any size', (
    tester,
  ) async {
    for (final platform in [TargetPlatform.android, TargetPlatform.macOS]) {
      debugDefaultTargetPlatformOverride = platform;
      for (final size in const [
        Size(320, 568),
        Size(360, 640),
        Size(412, 915),
        Size(640, 360),
        Size(1200, 800),
      ]) {
        for (final (scale, elderly) in [
          (1.0, false),
          (1.3, false),
          (2.0, false),
          (elderlyTextScale, true),
        ]) {
          await pump(
            tester,
            full(),
            size: size,
            scale: scale,
            elderly: elderly,
          );
          final where = '$platform $size ×$scale elderly=$elderly';
          for (final open in [null, 'مشاركة', 'المزيد']) {
            if (open != null) {
              await tester.ensureVisible(find.text(open));
              await tester.pumpAndSettle();
              await tester.tap(find.text(open));
              await tester.pumpAndSettle();
            }
            expect(tester.takeException(), isNull, reason: '$where $open');
            expect(
              height(tester),
              lessThanOrEqualTo(size.height * .7 + .5),
              reason: '$where $open',
            );
          }
          expect(
            tester
                .getSize(
                  find
                      .descendant(
                        of: find.byType(VerseServicesPanel),
                        matching: find.byType(Material),
                      )
                      .first,
                )
                .width,
            lessThanOrEqualTo(VerseServicesPanel.maxWidth),
            reason: where,
          );
        }
      }
    }
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('on a small phone it opens at about a third of the window', (
    tester,
  ) async {
    await pump(tester, full());
    // The panel before this one was taller than the window itself.
    expect(height(tester), lessThan(640 * .36));
  });

  testWidgets('every service is there, named in full, and works', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    calls.clear();
    await pump(tester, full(), size: const Size(412, 915));
    Future<void> tap(String label) async {
      final f = find.bySemanticsLabel(label);
      expect(f, findsOneWidget, reason: label);
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      expect(tester.getSize(f).height, greaterThanOrEqualTo(48));
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    for (final label in [
      'استماع',
      'التفسير والترجمة',
      'نسخ',
      'قراءة',
      'مراجعة',
      'حفظ',
      'تدبر',
      'احفظ الموضع الحالي في فاصل',
      'تحديد عدة آيات',
    ]) {
      await tap(label);
    }
    await tap('مشاركة');
    for (final label in ['مشاركة نصًا', 'مشاركة كصورة', 'مشاركة كمقطع فيديو']) {
      await tap(label);
    }
    await tap('المزيد');
    // One open at a time.
    expect(find.bySemanticsLabel('مشاركة نصًا'), findsNothing);
    for (final label in [
      'كرر للحفظ',
      'احفظ هذه الآيات',
      'استمع للتفسير',
      'الوضع الصوتي',
      'معاني الكلمات',
      'دراسة الكلمة',
      'مختبر القراءات',
      'متشابهات (١)',
      'مساحة التدبّر',
      'ملاحظة تدبر',
      'أسباب النزول (٢)',
      'المناسبات (١)',
    ]) {
      await tap(label);
    }
    await tap('أقل');
    expect(find.bySemanticsLabel('كرر للحفظ'), findsNothing);
    await tester.tap(find.byIcon(Icons.close));
    expect(calls, [
      'listen',
      'tafsir',
      'copy',
      'mark reading',
      'mark review',
      'mark hifz',
      'mark tadabbur',
      'fasil',
      'multi',
      'text',
      'image',
      'video',
      'repeat',
      'memorize',
      'tafsirAudio',
      'voice',
      'meanings',
      'word',
      'qiraat',
      'similar',
      'study',
      'reflect',
      'asbab',
      'munasabat',
      'close',
    ]);
    handle.dispose();
  });

  testWidgets('a service without its condition is not offered', (tester) async {
    calls.clear();
    // As in a riwaya edition: no text to copy or share, no word data.
    await pump(
      tester,
      VerseServicesPanel(
        verses: const [(surah: 2, ayah: 1), (surah: 2, ayah: 2)],
        surahs: null,
        onMark: (_) {},
        onSaveToFasil: () {},
        onClose: () {},
        onMultiSelect: () {},
        onTafsir: () {},
        onListen: () {},
        onWordStudy: null,
        onWordMeanings: () {},
        onShareImage: () {},
      ),
    );
    expect(find.text('نسخ'), findsNothing);
    await tester.tap(find.text('مشاركة'));
    await tester.pumpAndSettle();
    expect(find.text('مشاركة كصورة'), findsOneWidget);
    expect(find.text('مشاركة نصًا'), findsNothing);
    expect(find.text('مقطع فيديو'), findsNothing);
    await tester.tap(find.text('المزيد'));
    await tester.pumpAndSettle();
    for (final label in ['متشابهات', 'أسباب النزول', 'المناسبات', 'استمع']) {
      expect(find.textContaining(label), findsNothing, reason: label);
    }
    // Shown, but off.
    final word = find.ancestor(
      of: find.text('دراسة الكلمة'),
      matching: find.byType(InkWell),
    );
    expect(tester.widget<InkWell>(word.first).onTap, isNull);
  });

  testWidgets('in focus mode\'s window: no close button of its own', (
    tester,
  ) async {
    await pump(tester, full(embedded: true), size: const Size(328, 640));
    expect(find.byIcon(Icons.close), findsNothing);
    expect(find.text('المزيد'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
