// What the app draws above its navigator (app.dart's builder) has no overlay:
// a tooltip there throws as soon as a mouse rests on it.
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/core/downloads/cellular_banner.dart';
import 'package:tibyan/features/prayer/domain/prayed_prompt.dart';
import 'package:tibyan/features/prayer/domain/prayer_settings.dart';
import 'package:tibyan/features/prayer/presentation/prayed_card.dart';
import 'package:tibyan/l10n/app_localizations.dart';

import '../tasmee/tasmee_test_env.dart';

void main() {
  Future<void> hoverClose(
    WidgetTester tester,
    Widget card, {
    List overrides = const [],
  }) async {
    final data = TasmeeTestData.open(pages: const []);
    addTearDown(data.close);
    final container = await tasmeeContainer(tester, data, overrides: overrides);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => Stack(
            children: [
              child!,
              Positioned(top: 0, left: 0, right: 0, child: card),
            ],
          ),
          home: const SizedBox(),
        ),
      ),
    );
    await tester.pump();
    final close = find.byIcon(Icons.close);
    expect(close, findsOneWidget);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(close));
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
    // Still named for a screen reader.
    expect(tester.widget<Icon>(close).semanticLabel, isNotEmpty);
  }

  testWidgets('resting the mouse on «هل صليت؟»', (tester) async {
    await hoverClose(
      tester,
      const PrayedAskBar(),
      overrides: [
        dueAsksProvider.overrideWith(
          (ref) async => [
            DueAsk(
              prayer: PrayerKind.dhuhr,
              day: '2026-12-22',
              at: DateTime(2026, 12, 22, 12),
              nextAt: DateTime(2026, 12, 22, 15),
            ),
          ],
        ),
      ],
    );
  });

  testWidgets('resting the mouse on «التحميل متوقف»', (tester) async {
    await hoverClose(
      tester,
      const PausedDownloadsCard(bytes: 1, offline: true),
    );
  });
}
