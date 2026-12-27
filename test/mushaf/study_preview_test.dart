import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/features/mushaf/presentation/study_preview.dart';

import '../support/meta_finders.dart';

void main() {
  test(
    'accepts the supported commands without opening on unrelated speech',
    () {
      expect(isTafsirVoiceCommand('افتح تفسير الآية!'), isTrue);
      expect(isTafsirVoiceCommand('Open Tafsir.'), isTrue);
      expect(isTafsirVoiceCommand('لا تفتح تفسير الآية'), isFalse);
    },
  );

  testWidgets('press to speak returns the command to open tafsir', (
    tester,
  ) async {
    const channel = MethodChannel('app.tibyan/study_voice');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'listen');
      return ['Open the verse explanation'];
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    bool? open;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async =>
                  open = await showVoiceStudyPreview(context),
              child: const Text('Voice'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Voice'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Press and speak'));
    await tester.pumpAndSettle();

    expect(open, isTrue);
    expect(find.text('Press and speak'), findsNothing);
  });

  testWidgets('the reflection sheet opens after the verse services close, '
      'with the page visible above it', (tester) async {
    var services = true;
    late StateSetter update;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            update = setState;
            return Scaffold(
              body: Column(
                children: [
                  const Expanded(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Text('Mushaf page'),
                    ),
                  ),
                  if (services)
                    TextButton(
                      onPressed: () => openStudyPreview(
                        context,
                        closeServices: () => update(() => services = false),
                        reference: 'Al-Fatiha · Verse 2',
                      ),
                      child: const Text('Reflection space'),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
    await tester.tap(find.text('Reflection space'));
    await tester.pumpAndSettle();

    expect(services, isFalse);
    expect(findMeta('Al-Fatiha · Verse 2'), findsOneWidget);
    expect(find.text('Compare tafsirs'), findsOneWidget);
    // The sheet takes the lower part; the page's top stays on screen.
    final sheetTop = tester.getTopLeft(find.text('Reflection space')).dy;
    expect(
      sheetTop,
      greaterThan(
        tester.view.physicalSize.height / tester.view.devicePixelRatio * .3,
      ),
    );
    expect(tester.getCenter(find.text('Mushaf page')).dy, lessThan(sheetTop));
  });

  for (final (code, message) in [
    ('unavailable', 'Speech recognition is not available'),
    ('permission', 'Microphone access was not allowed'),
    ('timeout', 'No clear command was heard'),
    ('recognition_7', 'No clear command was heard'),
    ('recognition_2', 'Could not reach the speech service'),
    ('recognition_12', 'does not support this language'),
    ('recognition_99', 'Speech could not be recognized'),
  ]) {
    testWidgets('voice error $code shows a message and keeps touch', (
      tester,
    ) async {
      const channel = MethodChannel('app.tibyan/study_voice');
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        channel,
        (call) async => throw PlatformException(code: code),
      );
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      bool? open;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async =>
                    open = await showVoiceStudyPreview(context),
                child: const Text('Voice'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Voice'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Press and speak'));
      await tester.pumpAndSettle();
      expect(find.textContaining(message), findsOneWidget);
      expect(open, isNull);
      await tester.tap(find.text('Open tafsir by touch'));
      await tester.pumpAndSettle();
      expect(open, isTrue);
    });
  }

  testWidgets('unmatched speech is shown back, without opening tafsir', (
    tester,
  ) async {
    const channel = MethodChannel('app.tibyan/study_voice');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async => ['hello']);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showVoiceStudyPreview(context),
              child: const Text('Voice'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Voice'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Press and speak'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Heard “hello”'), findsOneWidget);
    expect(find.text('Open tafsir by touch'), findsOneWidget);
  });
}
