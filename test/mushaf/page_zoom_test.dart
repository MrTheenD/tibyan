import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/page_zoom.dart';
import 'package:tibyan/l10n/app_localizations.dart';

void main() {
  const verse = Key('verse');
  const highlight = Key('highlight');

  Widget reader(
    TargetPlatform platform,
    ValueChanged<Offset> onVerseTap, {
    PageController? controller,
  }) => MaterialApp(
    theme: ThemeData(platform: platform),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: _Pager(
        controller: controller,
        child: Stack(
          children: [
            Positioned(
              left: 260,
              top: 200,
              child: GestureDetector(
                key: verse,
                onTapUp: (details) => onVerseTap(details.localPosition),
                child: const SizedBox(
                  width: 80,
                  height: 40,
                  child: ColoredBox(key: highlight, color: Colors.amber),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  testWidgets('pinch moves the highlight and verse hit target together', (
    tester,
  ) async {
    final taps = <Offset>[];
    final controller = PageController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      reader(TargetPlatform.android, taps.add, controller: controller),
    );
    final original = tester.getRect(find.byKey(highlight));
    await tester.tap(find.byKey(verse));
    expect(taps.single, const Offset(40, 20));

    final first = await tester.startGesture(const Offset(245, 220));
    final second = await tester.startGesture(const Offset(355, 220));
    await first.moveBy(const Offset(-55, 0));
    await second.moveBy(const Offset(55, 0));
    await first.up();
    await second.up();
    await tester.pumpAndSettle();

    final zoomed = tester.getRect(find.byKey(highlight));
    expect(zoomed.width, closeTo(original.width * 2, 0.01));
    expect(controller.page, 0);
    expect(taps, hasLength(1));
    await tester.tapAt(zoomed.center);
    expect(taps.last.dx, closeTo(40, 0.01));
    expect(taps.last.dy, closeTo(20, 0.01));

    await tester.dragFrom(zoomed.center, const Offset(80, 0));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.byKey(highlight)).left,
      greaterThan(zoomed.left),
    );
    expect(controller.page, 0);

    await tester.tap(find.byTooltip('Reset page zoom'));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(highlight)), original);

    await tester.drag(find.byType(MushafPageZoom), const Offset(-550, 0));
    await tester.pumpAndSettle();
    expect(controller.page, 1);
  });

  testWidgets('zoomed landscape drag reaches below the original viewport', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.android),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: MushafPageZoom(
            fitWidthHeight: 1400,
            resetToken: 0,
            onZoomChanged: (_) {},
            child: const Stack(
              children: [
                Positioned(
                  left: 390,
                  top: 950,
                  child: SizedBox(key: verse, width: 20, height: 20),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final first = await tester.startGesture(const Offset(350, 250));
    final second = await tester.startGesture(const Offset(450, 250));
    await first.moveBy(const Offset(-50, 0));
    await second.moveBy(const Offset(50, 0));
    await first.up();
    await second.up();
    await tester.pumpAndSettle();

    for (var i = 0; i < 3; i++) {
      await tester.dragFrom(const Offset(400, 530), const Offset(0, -450));
      await tester.pumpAndSettle();
    }
    expect(tester.getCenter(find.byKey(verse)).dy, inInclusiveRange(0, 600));
  });

  testWidgets('a remembered zoom and pan are restored and changes reported', (
    tester,
  ) async {
    final changes = <(double, Offset)>[];
    var zoomed = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.android),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: MushafPageZoom(
            resetToken: 0,
            initialScale: 2,
            initialOffset: const Offset(-0.1, -0.1),
            onZoomChanged: (z) => zoomed = z,
            onTransform: (s, o) => changes.add((s, o)),
            child: const SizedBox(key: verse, width: 400, height: 400),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(zoomed, isTrue);
    final size = tester.getSize(find.byType(MushafPageZoom));
    final rect = tester.getRect(find.byKey(verse));
    expect(rect.width, closeTo(size.width * 2, 1));
    expect(rect.left, closeTo(-size.width * 0.1, 1));
    // Panning is reported back for the screen to remember.
    await tester.dragFrom(
      Offset(size.width / 2, size.height * .6),
      const Offset(40, 0),
    );
    await tester.pumpAndSettle();
    expect(changes, isNotEmpty);
    expect(changes.last.$1, closeTo(2, 0.001));
    expect(changes.last.$2.dx, closeTo(-0.1 + 40 / size.width, 0.001));
  });

  testWidgets('a double tap while zoomed resets to the page at once', (
    tester,
  ) async {
    final changes = <(double, Offset)>[];
    var zoomed = true;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.android),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: MushafPageZoom(
            resetToken: 0,
            initialScale: 2,
            onZoomChanged: (z) => zoomed = z,
            onTransform: (s, o) => changes.add((s, o)),
            // The page fills the viewport, as in the app.
            child: const SizedBox.expand(key: verse),
          ),
        ),
      ),
    );
    await tester.pump();
    final size = tester.getSize(find.byType(MushafPageZoom));
    expect(tester.getRect(find.byKey(verse)).width, closeTo(size.width * 2, 1));

    // Two quick taps anywhere on the page. A real double tap has a gap,
    // and the test clock must move between the two taps.
    final spot = Offset(size.width * .7, size.height * .3);
    await tester.tapAt(spot);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tapAt(spot);
    await tester.pumpAndSettle();
    expect(zoomed, isFalse);
    expect(tester.getRect(find.byKey(verse)).width, closeTo(size.width, 1));
    expect(changes.last.$1, 1);
  });

  testWidgets('desktop buttons zoom and paging clears the zoom', (
    tester,
  ) async {
    final controller = PageController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      reader(TargetPlatform.macOS, (_) {}, controller: controller),
    );
    final original = tester.getRect(find.byKey(highlight));
    await tester.tap(find.byTooltip('Zoom in'));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.byKey(highlight)).width,
      greaterThan(original.width),
    );
    await tester.tap(find.byTooltip('Zoom out'));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(highlight)), original);

    await tester.tap(find.byTooltip('Zoom in'));
    await tester.pumpAndSettle();
    controller.jumpToPage(1);
    await tester.pumpAndSettle();
    controller.jumpToPage(0);
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(highlight)), original);
  });

  Future<double> widthAfter(
    WidgetTester tester,
    LogicalKeyboardKey modifier,
    PhysicalKeyboardKey physical,
    LogicalKeyboardKey key,
  ) async {
    await tester.sendKeyDownEvent(modifier);
    await tester.sendKeyEvent(key, physicalKey: physical);
    await tester.sendKeyUpEvent(modifier);
    await tester.pumpAndSettle();
    return tester.getRect(find.byKey(highlight)).width;
  }

  testWidgets(
    'the keyboard zooms the page on screen',
    (tester) async {
      final modifier = defaultTargetPlatform == TargetPlatform.macOS
          ? LogicalKeyboardKey.metaLeft
          : LogicalKeyboardKey.controlLeft;
      await tester.pumpWidget(reader(defaultTargetPlatform, (_) {}));
      final original = tester.getRect(find.byKey(highlight)).width;

      final bigger = await widthAfter(
        tester,
        modifier,
        PhysicalKeyboardKey.equal,
        LogicalKeyboardKey.equal,
      );
      expect(bigger, greaterThan(original));
      final biggest = await widthAfter(
        tester,
        modifier,
        PhysicalKeyboardKey.numpadAdd,
        LogicalKeyboardKey.numpadAdd,
      );
      expect(biggest, greaterThan(bigger));
      expect(
        await widthAfter(
          tester,
          modifier,
          PhysicalKeyboardKey.minus,
          LogicalKeyboardKey.minus,
        ),
        closeTo(bigger, .01),
      );
      expect(
        await widthAfter(
          tester,
          modifier,
          PhysicalKeyboardKey.digit0,
          LogicalKeyboardKey.digit0,
        ),
        original,
      );

      // Not without the modifier, nor under a dialog.
      await tester.sendKeyEvent(LogicalKeyboardKey.equal);
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byKey(highlight)).width, original);
      final context = tester.element(find.byKey(highlight));
      unawaited(
        showDialog<void>(context: context, builder: (_) => const SizedBox()),
      );
      await tester.pumpAndSettle();
      expect(
        await widthAfter(
          tester,
          modifier,
          PhysicalKeyboardKey.equal,
          LogicalKeyboardKey.equal,
        ),
        original,
      );
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.windows,
    }),
  );

  testWidgets('the buttons: on a tablet, not on a phone, or turned off', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    Future<void> pump(
      Size size, {
      bool controls = true,
      double scale = 1,
    }) async {
      tester.view.physicalSize = size;
      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: MushafPageZoom(
              resetToken: 0,
              controls: controls,
              initialScale: scale,
              onZoomChanged: (_) {},
              child: const SizedBox.expand(),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    await pump(const Size(820, 1180));
    expect(find.byTooltip('Zoom in'), findsOneWidget);
    await pump(const Size(820, 1180), controls: false, scale: 2);
    expect(find.byType(IconButton), findsNothing);
    await pump(const Size(393, 852));
    expect(find.byType(IconButton), findsNothing);
    // A phone keeps its one button, back to the original size.
    await pump(const Size(393, 852), scale: 2);
    expect(find.byType(IconButton), findsOneWidget);
  });
}

class _Pager extends StatefulWidget {
  const _Pager({this.controller, required this.child});

  final PageController? controller;
  final Widget child;

  @override
  State<_Pager> createState() => _PagerState();
}

class _PagerState extends State<_Pager> {
  bool _zoomed = false;
  int _reset = 0;

  @override
  Widget build(BuildContext context) => PageView(
    controller: widget.controller,
    physics: _zoomed ? const NeverScrollableScrollPhysics() : null,
    onPageChanged: (_) => setState(() {
      _zoomed = false;
      _reset++;
    }),
    children: [
      MushafPageZoom(
        resetToken: _reset,
        onZoomChanged: (zoomed) => setState(() => _zoomed = zoomed),
        child: widget.child,
      ),
      const SizedBox(),
    ],
  );
}
