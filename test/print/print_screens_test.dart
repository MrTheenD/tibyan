import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/core/settings/app_settings.dart';
import 'package:tibyan/core/theme/app_theme.dart';
import 'package:tibyan/features/print/print_job.dart';
import 'package:tibyan/features/print/print_page.dart';
import 'package:tibyan/features/print/print_scope.dart';
import 'package:tibyan/features/print/print_screen.dart';
import 'package:tibyan/features/print/scope_sheet.dart';

import '../tasmee/tasmee_test_env.dart';
import '../testing/hidden_pages.dart';

void main() {
  late HiddenPages pages;
  setUpAll(() => pages = HiddenPages.open(Directory('assets')));
  tearDownAll(() => pages.close());

  Future<ProviderContainer> pump(
    WidgetTester tester,
    Widget Function(BuildContext) body, {
    String lang = 'ar',
    Size size = const Size(412, 900),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = await pages.container(tester, MushafEdition.madina1441);
    await tester.pumpWidget(
      tasmeeApp(
        c,
        Scaffold(body: Builder(builder: body)),
        theme: tasmeeTheme(c),
        lang: lang,
      ),
    );
    await tester.pump();
    return c;
  }

  group('long press sheet', () {
    Future<List<String>> open(
      WidgetTester tester, {
      String lang = 'ar',
      bool text = true,
      Size size = const Size(412, 900),
    }) async {
      final did = <String>[];
      await pump(
        tester,
        lang: lang,
        size: size,
        (context) => TextButton(
          onPressed: () => showScopeSheet(
            context,
            title: 'سورة البقرة',
            onImage: () => did.add('image'),
            onText: text ? () => did.add('text') : null,
            onVideo: () => did.add('video'),
            onPrint: (c) => did.add('print ${c.name}'),
            onPrintOptions: () => did.add('options'),
          ),
          child: const Text('open'),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      return did;
    }

    testWidgets('names the surah; sharing, then printing', (tester) async {
      await open(tester);
      expect(find.text('سورة البقرة'), findsOneWidget);
      double y(String s) => tester.getTopLeft(find.text(s)).dy;
      expect(y('مشاركة'), lessThan(y('صورة')));
      expect(y('صورة'), y('نص'));
      expect(y('نص'), y('فيديو'));
      expect(y('فيديو'), lessThan(y('طباعة')));
      expect(y('طباعة'), lessThan(y('كما في المصحف')));
      expect(y('كما في المصحف'), lessThan(y('خيارات الطباعة')));
    });

    for (final (label, does) in const [
      ('صورة', 'image'),
      ('نص', 'text'),
      ('فيديو', 'video'),
      ('كما في المصحف', 'print asIs'),
      ('أسطر للكتابة', 'print lines'),
      ('نص باهت', 'print faint'),
      ('خيارات الطباعة', 'options'),
    ]) {
      testWidgets('«$label» closes it and does $does', (tester) async {
        final did = await open(tester);
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(did, [does]);
        expect(find.byType(ScopeSheet), findsNothing);
      });
    }

    testWidgets('no text where the edition has none to share', (tester) async {
      await open(tester, text: false);
      expect(find.text('نص'), findsNothing);
      expect(find.text('صورة'), findsOneWidget);
    });

    testWidgets('in English, on a small phone, at large text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await open(tester, lang: 'en', size: const Size(320, 480));
      expect(tester.takeException(), isNull);
      expect(find.text('Print options'), findsOneWidget);
    });
  });

  group('print screen', () {
    Future<ProviderContainer> open(
      WidgetTester tester, {
      PrintScope scope = const PrintScope(PrintScopeKind.surah, 2),
      int page = 2,
      PrintContent content = PrintContent.asIs,
      String lang = 'ar',
    }) async {
      final c = await pump(
        tester,
        lang: lang,
        size: const Size(412, 1400),
        (context) => PrintScreen(
          page: page,
          scope: scope,
          content: content,
          pageStyle: context.tokens.style,
        ),
      );
      await tester.runAsync(() => c.read(mushafDivisionsProvider.future));
      await tester.pumpAndSettle();
      return c;
    }

    testWidgets('a surah: its pages and sheets, and what each choice makes '
        'of them', (tester) async {
      final c = await open(tester);
      // Al-Baqara: pages 2 to 49.
      expect(find.textContaining('٤٨ صفحة'), findsOneWidget);
      expect(find.textContaining('٤٨ ورقة'), findsOneWidget);
      await tester.tap(find.text('أسطر للكتابة'));
      await tester.pumpAndSettle();
      expect(find.textContaining('٩٦ ورقة مع الأصل'), findsOneWidget);
      await tester.tap(find.byType(SwitchListTile).first);
      await tester.pumpAndSettle();
      expect(find.textContaining('٤٨ ورقة'), findsOneWidget);
      expect(c.read(printPrefsProvider).original, isFalse);
      await tester.tap(find.text('A5'));
      await tester.pumpAndSettle();
      expect(c.read(printPrefsProvider).paper, PrintPaper.a5);
    });

    testWidgets('the thin line is the frame until another is chosen', (
      tester,
    ) async {
      final c = await open(tester);
      expect(c.read(printPrefsProvider).frame, PrintFrame.line);
      expect(find.byKey(const ValueKey('print-theme')), findsNothing);
    });

    testWidgets('a range: nothing to print until both ends are pages of the '
        'mushaf', (tester) async {
      await open(tester, scope: const PrintScope.range(3, 5), page: 3);
      expect(find.textContaining('٣ صفحات'), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, '900');
      await tester.pumpAndSettle();
      expect(find.textContaining('صفحات'), findsNothing);
      final button = tester.widget<ButtonStyleButton>(
        find.ancestor(
          of: find.byIcon(Icons.print_outlined),
          matching: find.bySubtype<ButtonStyleButton>(),
        ),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('another scope starts from the page on screen', (tester) async {
      await open(tester, page: 50);
      await tester.tap(find.text('جزء'));
      await tester.pumpAndSettle();
      // Page 50 is in the third juz: pages 42 to 62, where the fourth begins.
      expect(find.text('٣'), findsOneWidget);
      expect(find.textContaining('٢١ صفحة'), findsOneWidget);
    });

    testWidgets('in English', (tester) async {
      await open(tester, lang: 'en');
      expect(tester.takeException(), isNull);
      expect(find.textContaining('48 pages'), findsOneWidget);
    });
  });
}
