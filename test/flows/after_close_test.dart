import 'dart:async';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tibyan/core/db/user_database.dart';
import 'package:tibyan/core/settings/settings_controller.dart';
import 'package:tibyan/core/theme/theme_registry.dart';
import 'package:tibyan/features/khatma/khatma_providers.dart';
import 'package:tibyan/features/khatma/presentation/kahf_reminder_tile.dart';
import 'package:tibyan/features/khatma/services/reminder_scheduler.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/image_page.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/page_interaction.dart';
import 'package:tibyan/features/prayer/data/prayer_log_repository.dart';
import 'package:tibyan/features/prayer/domain/prayed_prompt.dart';
import 'package:tibyan/features/prayer/domain/prayer_settings.dart';
import 'package:tibyan/features/prayer/presentation/prayed_card.dart';
import 'package:tibyan/l10n/app_localizations.dart';

import '../tasmee/tasmee_test_env.dart';

/// What the reader asked for goes on after its screen is gone, and does not
/// use the screen's `ref` («Using "ref" when a widget is about to or has
/// been unmounted is unsafe»).
void main() {
  late SharedPreferences prefs;
  late WidgetRef ref;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'settings.kahfReminder': false});
    prefs = await SharedPreferences.getInstance();
  });

  Future<ProviderContainer> pump(
    WidgetTester tester,
    Widget child, {
    List<Override> overrides = const [],
  }) async {
    final themes = (await tester.runAsync(
      () => ThemeRegistry.load(rootBundle),
    ))!;
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        themeRegistryProvider.overrideWithValue(themes),
        ...overrides,
      ],
    );
    addTearDown(container.dispose);
    Widget app(Widget body) => UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: tasmeeTheme(container),
        home: Scaffold(body: body),
      ),
    );
    await tester.pumpWidget(app(child));
    close = () => tester.pumpWidget(app(const SizedBox()));
    return container;
  }

  testWidgets('«هل صليت؟»: the card gone while the answer is saved', (
    tester,
  ) async {
    final log = _SlowLog();
    var asked = 0;
    final c = await pump(
      tester,
      Consumer(
        builder: (_, r, _) {
          ref = r;
          return const SizedBox();
        },
      ),
      overrides: [
        prayerLogRepositoryProvider.overrideWithValue(log),
        dueAsksProvider.overrideWith((ref) {
          asked++;
          return const [];
        }),
      ],
    );
    c.read(dueAsksProvider);
    final at = DateTime(2026, 12, 24, 12);
    final saving = answerAsk(
      ref,
      DueAsk(
        prayer: PrayerKind.dhuhr,
        day: '2026-12-24',
        at: at,
        nextAt: at.add(const Duration(hours: 3)),
      ),
      PrayedHow.jamaah,
    );
    await close();
    log.saved.complete();
    await saving;
    // Asked again: the answered prayer leaves the list.
    c.read(dueAsksProvider);
    expect(asked, 2);
  });

  testWidgets('a reminder turned on, its screen closed under the '
      "system's permission question: it is still turned on", (tester) async {
    final scheduler = _SlowScheduler();
    final c = await pump(
      tester,
      const KahfReminderTile(),
      overrides: [reminderSchedulerProvider.overrideWithValue(scheduler)],
    );
    await tester.tap(find.byType(SwitchListTile));
    await tester.pump();
    await close();
    scheduler.answer.complete(true);
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(c.read(settingsProvider).kahfReminder, isTrue);
    expect(prefs.getBool('settings.kahfReminder'), isTrue);
  });

  testWidgets('a picture page turned away from while it is read', (
    tester,
  ) async {
    final image = (await tester.runAsync(_image))!;
    final reading = Completer<ImagePageData>();
    await pump(tester, _page((_, _) => reading.future));
    await close();
    reading.complete(_data(image));
    await tester.pump();
    expect(tester.takeException(), isNull);
    // Its picture is freed: nothing will.
    expect(image.debugDisposed, isTrue);
  });

  testWidgets('a picture page whose early read fails once it is gone is not '
      'read again', (tester) async {
    var reads = 0;
    Future<ImagePageData> load(WidgetRef ref, int page) async {
      reads++;
      throw StateError('read');
    }

    final early = Completer<ImagePageData>();
    unawaited(ImageMushafPage.warm(load, 5, () => early.future));
    await pump(tester, _page(load));
    await close();
    early.completeError(StateError('no such page'));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(reads, 0);
  });
}

late Future<void> Function() close;

Widget _page(Future<ImagePageData> Function(WidgetRef, int) load) =>
    ImageMushafPage(
      page: 5,
      load: load,
      interaction: PageInteraction(
        selection: const {},
        marks: const {},
        onTap: () {},
        onVerseLongPress: (_) {},
        onMarkerTap: (_) {},
        onHandleDrag: (_, _) {},
      ),
    );

Future<ui.Image> _image() {
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawPaint(Paint());
  return recorder.endRecording().toImage(4, 4);
}

ImagePageData _data(ui.Image image) => ImagePageData(
  image: image,
  geometry: const PageGeometry(
    ink: Rect.fromLTWH(0, 0, 4, 4),
    centres: [],
    slots: [],
    bandTops: [],
    bandBottoms: [],
    boxHalfHeight: 1,
  ),
  pieces: const [],
  markers: const {},
);

class _SlowLog extends PrayerLogRepository {
  _SlowLog() : super(UserDatabase(NativeDatabase.memory()));

  final saved = Completer<void>();

  @override
  Future<void> mark(DateTime day, PrayerKind prayer, PrayedHow? how) =>
      saved.future;
}

class _SlowScheduler implements ReminderScheduler {
  final answer = Completer<bool>();

  @override
  Future<bool> requestPermission() => answer.future;

  @override
  Future<bool> hasPermission() async => true;

  @override
  dynamic noSuchMethod(Invocation invocation) async {}
}
