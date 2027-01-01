import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/raster_frame.dart';

class _Ink extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) =>
      canvas.drawRect(Offset.zero & size, Paint());
  @override
  bool shouldRepaint(_Ink old) => false;
}

void main() {
  // Only two drawn frames are kept: a third on screen pushed out the image
  // the first was still showing, and painting it threw.
  testWidgets('three frames on screen, then all painted again', (tester) async {
    final repaint = ValueNotifier(0);
    addTearDown(repaint.dispose);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: [
            for (final h in [40.0, 50.0, 60.0])
              SizedBox(
                width: 100,
                height: h,
                child: RasterFrame(painter: _Ink(), cache: 'test'),
              ),
          ],
        ),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pump();
    }
    expect(find.byType(RawImage), findsWidgets);
    for (final e in find.byType(RawImage).evaluate()) {
      e.renderObject!.markNeedsPaint();
    }
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
