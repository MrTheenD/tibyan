import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/core/db/user_database.dart';
import 'package:tibyan/core/flags/feature_flags.dart';
import 'package:tibyan/core/settings/app_settings.dart';
import 'package:tibyan/core/theme/app_theme.dart';
import 'package:tibyan/core/theme/theme_registry.dart';
import 'package:tibyan/core/theme/theme_tokens.dart';
import 'package:tibyan/features/khatma/data/khatmah_book.dart';
import 'package:tibyan/features/khatma/data/khatmah_store.dart';
import 'package:tibyan/features/khatma/domain/day.dart';
import 'package:tibyan/features/khatma/domain/interval_set.dart';
import 'package:tibyan/features/khatma/domain/khatmah.dart';
import 'package:tibyan/features/khatma/domain/quran_index.dart';
import 'package:tibyan/features/khatma/khatma_providers.dart';
import 'package:tibyan/features/khatma/presentation/khatma_screen.dart';
import 'package:tibyan/features/khatma/presentation/khatma_switcher.dart';
import 'package:tibyan/features/mushaf/mushaf_providers.dart';
import 'package:tibyan/l10n/app_localizations.dart';

import 'support.dart';

/// Records what the screens ask for.
class _Service extends Fake implements KhatmaService {
  final calls = <String>[];
  Khatmah? saved;

  @override
  Future<void> setPrimary(String uuid) async => calls.add('primary $uuid');

  @override
  Future<void> delete(String uuid) async => calls.add('delete $uuid');

  @override
  Future<void> updatePlan(Khatmah plan) async {
    calls.add('save ${plan.uuid}');
    saved = plan;
  }
}

/// The screens with several khatmas open.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ThemeData theme;
  late AppLocalizations ar;
  late List<KhatmaStatus> statuses;
  late _Service service;

  setUpAll(() async {
    final index = await realIndex();
    final themes = await ThemeRegistry.load(rootBundle);
    theme = buildTheme(
      style: themes.byId(themes.defaultStyleId),
      mode: ThemeModeId.light,
      uiFont: UiFont.changa,
    );
    ar = await AppLocalizations.delegate.load(const Locale('ar'));
    final db = UserDatabase(NativeDatabase.memory());
    final book = KhatmahBook(store: KhatmahStore(db), index: index);
    final today = Day.today();
    final pages = <MushafEdition, EditionPageMap>{
      MushafEdition.madina1441: index.madina1441,
      MushafEdition.madina1405: index.hafsPages('madina1405')!,
      MushafEdition.shamarly: index.shamarly,
    };
    statuses = [];
    for (final (i, e) in pages.keys.indexed) {
      final k = await book.create(
        Khatmah(
          uuid: 'k$i',
          title: ['ختمتي', 'ختمة العائلة', 'ختمة المراجعة'][i],
          startDate: today,
          targetDate: today.add(29),
          isPrimary: i == 0,
          counting: i == 0 ? CountingMode.auto : CountingMode.ask,
          edition: e.name,
          editionOwn: true,
        ),
      );
      await book.markRead(k, IntervalSet.range(1, 100 * (i + 1)));
    }
    for (final (i, MapEntry(key: e, value: map)) in pages.entries.indexed) {
      statuses.add(
        (await statusOf(
          book,
          today,
          e,
          map,
          khatmah: await book.store.byUuid('k$i'),
        ))!,
      );
    }
    await db.close();
  });
  setUp(() => service = _Service());

  Future<void> pump(WidgetTester tester, Widget home) async {
    // The window itself: MediaQuery follows it, not setSurfaceSize.
    tester.view
      ..physicalSize = const Size(360, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          featureFlagsProvider.overrideWithValue(const FeatureFlags({})),
          khatmaServiceProvider.overrideWithValue(service),
          khatmaStatusesProvider.overrideWith((ref) async => statuses),
          pendingCreditsProvider.overrideWith((ref) async => const []),
          completedKhatmasProvider.overrideWith((ref) => Stream.value([])),
          completedKhatmaStatusProvider.overrideWith((ref, uuid) async => null),
          installedEditionsProvider.overrideWithValue(const {
            MushafEdition.madina1441,
            MushafEdition.madina1405,
            MushafEdition.shamarly,
          }),
        ],
        child: MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: theme,
          home: home,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder below(String title, Finder f) => find.descendant(
    of: find.ancestor(of: find.text(title), matching: find.byType(Card)),
    matching: f,
  );

  testWidgets('each khatma shows in its own mushaf, the primary one apart; '
      'another is made the primary one', (tester) async {
    await pump(tester, const KhatmaScreen());
    expect(find.text(ar.khatmaPrimaryHint), findsOneWidget);
    for (final s in statuses) {
      expect(
        below(
          s.khatmah.title,
          find.textContaining(editionName(ar, s.edition), findRichText: true),
        ),
        findsOneWidget,
        reason: s.khatmah.title,
      );
    }
    expect(find.text(ar.khatmaSetPrimary), findsNWidgets(2));
    await tester.tap(below('ختمة المراجعة', find.text(ar.khatmaSetPrimary)));
    await tester.pumpAndSettle();
    expect(service.calls, ['primary k2']);
    expect(find.text(ar.khatmaSwitched('ختمة المراجعة')), findsOneWidget);
  });

  testWidgets('the switcher: one tap on another; the primary one itself '
      'changes nothing', (tester) async {
    await pump(
      tester,
      Scaffold(
        body: Consumer(
          builder: (context, ref, _) => TextButton(
            onPressed: () => showKhatmaSwitcher(context, ref),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(RadioListTile<String>), findsNWidgets(3));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await tester.tap(find.text('ختمتي'));
    await tester.pumpAndSettle();
    expect(service.calls, isEmpty);
    if (find.byType(RadioListTile<String>).evaluate().isEmpty) {
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('ختمة العائلة'));
    await tester.pumpAndSettle();
    expect(service.calls, ['primary k1']);
    expect(find.byType(RadioListTile<String>), findsNothing);
  });

  testWidgets('deleting asks first, naming the khatma', (tester) async {
    await pump(tester, const KhatmaScreen(selectedPlanId: 'k1'));
    Future<void> ask() async {
      await tester.ensureVisible(find.text(ar.khatmaDelete));
      await tester.tap(find.text(ar.khatmaDelete));
      await tester.pumpAndSettle();
      expect(find.text(ar.khatmaDeleteNamed('ختمة العائلة')), findsOneWidget);
    }

    await ask();
    await tester.tap(find.text(ar.cancel));
    await tester.pumpAndSettle();
    expect(service.calls, isEmpty);
    await ask();
    await tester.tap(find.text(ar.delete));
    await tester.pumpAndSettle();
    expect(service.calls, ['delete k1']);
  });

  testWidgets('its name and mushaf are changed for it alone; only the '
      'primary one counts on its own', (tester) async {
    for (final (id, auto) in [('k1', false), ('k0', true)]) {
      service.calls.clear();
      await pump(tester, KhatmaScreen(key: Key(id), selectedPlanId: id));
      await tester.ensureVisible(find.text(ar.khatmaSettings));
      await tester.tap(find.text(ar.khatmaSettings));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<CountingMode>));
      await tester.pumpAndSettle();
      expect(
        find.text(ar.khatmaCountAuto).evaluate().isNotEmpty,
        auto,
        reason: id,
      );
      expect(find.text(ar.khatmaCountAsk), findsWidgets);
      await tester.tap(find.text(ar.khatmaCountManual).last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'اسم جديد');
      await tester.tap(find.byType(DropdownButtonFormField<MushafEdition?>));
      await tester.pumpAndSettle();
      expect(
        find.text(editionName(ar, MushafEdition.warsh)),
        findsNothing,
        reason: 'not on the device',
      );
      await tester.tap(find.text(editionName(ar, MushafEdition.shamarly)).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text(ar.khatmaSaveSettings));
      await tester.pumpAndSettle();
      expect(service.calls, ['save $id']);
      final k = service.saved!;
      expect(
        (k.title, k.edition, k.editionOwn, k.counting),
        ('اسم جديد', 'shamarly', true, CountingMode.manual),
      );
    }
  });

  testWidgets('at 200% text nothing overflows', (tester) async {
    await pump(
      tester,
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: const KhatmaScreen(),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
