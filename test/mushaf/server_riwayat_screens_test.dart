import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:tibyan/core/downloads/background_downloads.dart';
import 'package:tibyan/core/settings/app_settings.dart';
import 'package:tibyan/core/theme/contrast.dart';
import 'package:tibyan/core/theme/interface_style.dart';
import 'package:tibyan/core/theme/theme_tokens.dart';
import 'package:tibyan/core/ui/look_kit.dart';
import 'package:tibyan/features/mushaf/data/page_pack.dart';
import 'package:tibyan/features/mushaf/data/server_riwayat.dart';
import 'package:tibyan/features/mushaf/mushaf_providers.dart';
import 'package:tibyan/features/mushaf/presentation/downloads_center_screen.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/mushaf_page.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/new_badge.dart';
import 'package:tibyan/features/mushaf/presentation/widgets/page_interaction.dart';
import 'package:tibyan/features/settings/settings_catalog.dart';
import 'package:tibyan/features/settings/settings_section_screen.dart';

import '../downloads/background_downloads_test.dart' show FakeDownloader;
import '../tasmee/tasmee_test_env.dart';
import '../testing/server_riwaya_pack.dart';

/// The riwayat of the server on the screens that list the mushafs.
void main() {
  late TasmeeTestData data;
  setUpAll(() => data = TasmeeTestData.open());
  tearDownAll(() => data.close());

  setUp(() {
    ServerRiwayat.reset();
    final zip = madeUpPack('bazzi');
    ServerRiwayat.list = RiwayaList.parse(
      jsonEncode(
        listOf(1, [
          {
            ...offerOf('bazzi', zip),
            'note': {'ar': 'مصدر هذا المصحف', 'en': 'Where it is from'},
          },
        ]),
      ),
    );
  });
  tearDown(ServerRiwayat.reset);

  Future<ProviderContainer> open(
    WidgetTester tester,
    Widget screen, {
    String lang = 'ar',
    ThemeModeId mode = ThemeModeId.light,
    InterfaceStyle look = defaultInterfaceStyle,
    double textScale = 1,
    Map<String, Object> prefs = const {},
  }) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => data.root.path,
    );
    tester.view
      ..physicalSize = const Size(360, 5000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = await tasmeeContainer(
      tester,
      data,
      prefs: {
        'settings.language': lang,
        'settings.interfaceStyle': look.name,
        ...prefs,
      },
      overrides: [
        backgroundDownloadsProvider.overrideWithValue(
          BackgroundDownloads(downloader: FakeDownloader()),
        ),
      ],
    );
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: const Size(360, 5000),
          textScaler: TextScaler.linear(textScale),
        ),
        child: tasmeeApp(
          container,
          LookTheme(child: screen),
          theme: tasmeeTheme(container, mode: mode, interfaceStyle: look),
          lang: lang,
        ),
      ),
    );
    await settle(tester);
    return container;
  }

  const picker = SettingsSectionScreen(section: SettingsSection.mushaf);
  const downloads = DownloadsCenterScreen(section: DownloadsSection.mushaf);

  for (final (name, screen) in [('picker', picker), ('downloads', downloads)]) {
    for (final look in InterfaceStyle.values) {
      for (final mode in ThemeModeId.values) {
        testWidgets('$name, ${look.name}, ${mode.name}: the riwaya is listed '
            'as new, in Arabic and English', (tester) async {
          for (final (lang, title, tag) in [
            ('ar', 'مصحف المدينة برواية البزي عن ابن كثير', 'جديد'),
            ('en', 'Madina Mushaf: al-Bazzi from Ibn Kathir', 'New'),
          ]) {
            await open(
              tester,
              screen,
              lang: lang,
              look: look,
              mode: mode,
              textScale: 1.3,
            );
            expect(find.text(title), findsOneWidget);
            final badge = find.byType(NewBadge);
            expect(badge, findsOneWidget);
            expect(
              find.descendant(of: badge, matching: find.text(tag)),
              findsOneWidget,
            );
            // Read against its own tint, on the page's ground and on a card.
            final text = tester.widget<Text>(
              find.descendant(of: badge, matching: find.byType(Text)),
            );
            final tint =
                (tester
                            .widget<Container>(
                              find.descendant(
                                of: badge,
                                matching: find.byType(Container),
                              ),
                            )
                            .decoration!
                        as BoxDecoration)
                    .color!;
            final ui = tester.element(badge).look;
            for (final ground in [ui.bg, ui.surface]) {
              expect(
                contrastRatio(
                  text.style!.color!,
                  Color.alphaBlend(tint, ground),
                ),
                greaterThanOrEqualTo(4.5),
              );
            }
            expect(find.textContaining('قنبل'), findsNothing);
            expect(find.textContaining('Qunbul'), findsNothing);
            expect(find.textContaining('قريب'), findsNothing);
            expect(tester.takeException(), isNull);
            await tester.pumpWidget(const SizedBox());
          }
        });
      }
    }

    testWidgets('$name: leaving it, the riwaya is seen', (tester) async {
      final container = await open(tester, screen);
      expect(container.read(newRiwayatProvider), {MushafEdition.bazzi});
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      expect(container.read(newRiwayatProvider), isEmpty);
    });

    testWidgets('$name without a list: nothing of the server\'s riwayat', (
      tester,
    ) async {
      ServerRiwayat.reset();
      await open(tester, screen);
      expect(find.byType(NewBadge), findsNothing);
      for (final name in ['البزي', 'قنبل', 'خلف', 'هشام']) {
        expect(find.textContaining(name), findsNothing);
      }
      expect(find.textContaining('السوسي'), findsOneWidget);
    });
  }

  testWidgets('the picker shows where the mushaf is from', (tester) async {
    await open(tester, picker);
    expect(find.text('مصدر هذا المصحف'), findsOneWidget);
  });

  testWidgets('the hub\'s tile is marked too', (tester) async {
    await open(tester, const DownloadsCenterScreen());
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('downloads-tile-mushaf')),
        matching: find.byType(NewBadge),
      ),
      findsOneWidget,
    );
  });

  testWidgets('installed: its page is drawn, and it is deleted after asking', (
    tester,
  ) async {
    final packs = Directory(p.join(data.root.path, 'packs'));
    final spec = PagePackSpec.of(MushafEdition.bazzi);
    await tester.runAsync(() async {
      final zip = File(p.join(data.root.path, 'x.zip'))
        ..writeAsBytesSync(madeUpPack('bazzi'));
      await PagePackInstaller(root: packs, spec: spec).installFrom(zip);
    });
    final container = await open(
      tester,
      MushafPage(
        page: 3,
        interaction: PageInteraction(
          selection: const {},
          marks: const {},
          onTap: () {},
          onVerseLongPress: (_) {},
          onMarkerTap: (_) {},
          onHandleDrag: (_, _) {},
        ),
      ),
      prefs: {'settings.edition': 'bazzi'},
    );
    expect(container.read(editionProvider), MushafEdition.bazzi);
    expect(tester.takeException(), isNull);
    expect(
      find.descendant(
        of: find.byType(MushafPage),
        matching: find.byType(CustomPaint),
      ),
      findsWidgets,
    );
    await tester.pumpWidget(const SizedBox());

    // Off the list and not being read: deleted after the question, and gone.
    ServerRiwayat.list = const RiwayaList(2, {});
    final reading = await open(tester, downloads);
    final row = find.byKey(const ValueKey('downloads-edition-bazzi'));
    expect(row, findsOneWidget);
    await tester.tap(
      find.descendant(of: row, matching: find.byType(IconButton)),
    );
    await settle(tester, rounds: 6);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(Directory(p.join(packs.path, spec.id)).existsSync(), isTrue);
    await tester.tap(find.byType(FilledButton).last);
    await settle(tester);
    expect(Directory(p.join(packs.path, spec.id)).existsSync(), isFalse);
    expect(row, findsNothing);
    expect(
      reading.read(availableEditionsProvider),
      isNot(contains(MushafEdition.bazzi)),
    );
    expect(tester.takeException(), isNull);
  });
}
