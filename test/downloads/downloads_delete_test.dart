import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:tibyan/core/db/content_database.dart';
import 'package:tibyan/core/downloads/background_downloads.dart';
import 'package:tibyan/core/settings/settings_controller.dart';
import 'package:tibyan/core/ui/confirm_delete_download.dart';
import 'package:tibyan/core/ui/look_kit.dart';
import 'package:tibyan/features/audio/background_recitations.dart';
import 'package:tibyan/features/audio/recitation.dart';
import 'package:tibyan/features/mushaf/data/background_packs.dart';
import 'package:tibyan/features/mushaf/data/page_pack.dart';
import 'package:tibyan/core/settings/app_settings.dart';
import 'package:tibyan/features/mushaf/presentation/background_downloads_list.dart';
import 'package:tibyan/l10n/app_localizations_ar.dart';
import 'package:tibyan/features/mushaf/mushaf_providers.dart';
import 'package:tibyan/features/mushaf/presentation/downloads_center_screen.dart';

import '../tasmee/tasmee_test_env.dart';
import 'background_downloads_test.dart' show FakeDownloader;

const _reciter = ReciterRow(
  id: 7,
  nameAr: 'المنشاوي',
  nameEn: 'Minshawi',
  style: 'murattal',
  folderUrl: 'https://host/minshawi/',
  sourceId: 1,
  riwaya: 'hafs',
);

/// Marks [spec] installed under [root] as a finished download does.
void _install(Directory root, PagePackSpec spec) {
  final dir = Directory(p.join(root.path, spec.id))
    ..createSync(recursive: true);
  File(p.join(dir.path, 'page001.svg.xz')).writeAsBytesSync([1, 2, 3]);
  File(p.join(dir.path, '.installed')).writeAsStringSync('x');
}

void main() {
  test('a deleted pack is no longer installed and downloads again', () async {
    final root = Directory.systemTemp.createTempSync('packs');
    addTearDown(() => root.deleteSync(recursive: true));
    final fake = FakeDownloader();
    final packs = BackgroundPacks(
      root: root,
      downloads: BackgroundDownloads(downloader: fake),
    );
    final warsh = PagePackSpec.of(MushafEdition.warsh);
    _install(root, warsh);
    final installer = PagePackInstaller(root: root, spec: warsh);
    expect(installer.isInstalled, isTrue);
    expect(installer.deletable, isTrue);

    await packs.remove(warsh);
    expect(installer.isInstalled, isFalse);
    expect(installer.dir.existsSync(), isFalse);
    expect((await packs.stateOf(warsh)).phase, PackPhase.idle);

    // Downloading it again queues a fresh task from the mirror.
    await packs.enqueue(warsh, 'ورش');
    expect(fake.enqueued.single.taskId, warsh.id);
    expect(fake.enqueued.single.url, warsh.sources.first);

    // The bundled Madina 1441 is never deletable and stays installed.
    final bundled = PagePackInstaller(
      root: root,
      spec: PagePackSpec.of(MushafEdition.madina1441),
    );
    expect(bundled.deletable, isFalse);
    bundled.uninstall();
    expect(bundled.isInstalled, isTrue);
  });

  late TasmeeTestData data;
  setUpAll(() => data = TasmeeTestData.open());
  tearDownAll(() => data.close());

  testWidgets('the edition being read cannot be deleted; another can', (
    tester,
  ) async {
    final packsDir = Directory(p.join(data.root.path, 'packs'));
    final warsh = PagePackSpec.of(MushafEdition.warsh);
    final qalun = PagePackSpec.of(MushafEdition.qalun);
    _install(packsDir, warsh);
    _install(packsDir, qalun);
    addTearDown(() {
      for (final s in [warsh, qalun]) {
        final d = Directory(p.join(packsDir.path, s.id));
        if (d.existsSync()) d.deleteSync(recursive: true);
      }
    });
    final container = await tasmeeContainer(
      tester,
      data,
      prefs: {'settings.edition': MushafEdition.warsh.name},
      overrides: [
        backgroundDownloadsProvider.overrideWithValue(
          BackgroundDownloads(downloader: FakeDownloader()),
        ),
      ],
    );
    await tester.runAsync(
      () => container
          .read(settingsProvider.notifier)
          .setEdition(MushafEdition.warsh),
    );
    expect(container.read(editionProvider), MushafEdition.warsh);
    final reading = container.read(
      editionDownloadProvider(MushafEdition.warsh).notifier,
    );
    expect(reading.canDelete, isFalse);
    expect(await tester.runAsync(reading.delete), isFalse);
    expect(
      container.read(installedEditionsProvider),
      contains(MushafEdition.warsh),
    );

    final other = container.read(
      editionDownloadProvider(MushafEdition.qalun).notifier,
    );
    expect(other.canDelete, isTrue);
    expect(await tester.runAsync(other.delete), isTrue);
    expect(
      container.read(installedEditionsProvider),
      isNot(contains(MushafEdition.qalun)),
    );
    expect(
      container.read(editionDownloadProvider(MushafEdition.qalun)).phase,
      PackPhase.idle,
    );
  });

  testWidgets('every installed row of every section has a delete button', (
    tester,
  ) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => data.root.path,
    );
    tester.view
      ..physicalSize = const Size(430, 4000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final packsDir = Directory(p.join(data.root.path, 'packs'));
    final warsh = PagePackSpec.of(MushafEdition.warsh);
    _install(packsDir, warsh);
    _install(packsDir, PagePackSpec.semantic);
    addTearDown(() {
      for (final s in [warsh, PagePackSpec.semantic]) {
        final d = Directory(p.join(packsDir.path, s.id));
        if (d.existsSync()) d.deleteSync(recursive: true);
      }
    });
    final tmp = Directory.systemTemp.createTempSync('center');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final files = AudioFiles(tmp);
    files.file(_reciter.id, 1)
      ..createSync(recursive: true)
      ..writeAsBytesSync([1, 2, 3]);
    final downloads = BackgroundDownloads(downloader: FakeDownloader());
    final container = await tasmeeContainer(
      tester,
      data,
      overrides: [
        backgroundDownloadsProvider.overrideWithValue(downloads),
        backgroundRecitationsProvider.overrideWithValue(
          BackgroundRecitations(
            downloads: downloads,
            files: files,
            supportDir: () async => tmp,
          ),
        ),
        recitersProvider.overrideWith((ref) async => [_reciter]),
      ],
    );
    await tester.pumpWidget(
      tasmeeApp(
        container,
        const LookTheme(child: DownloadsCenterScreen()),
        theme: tasmeeTheme(container),
      ),
    );
    await settle(tester);

    final installedNames = <String>{};
    for (final section in DownloadsSection.values) {
      await tester.pumpWidget(
        tasmeeApp(
          container,
          LookTheme(child: DownloadsCenterScreen(section: section)),
          theme: tasmeeTheme(container),
        ),
      );
      await settle(tester);
      final onDevice = find.byWidgetPredicate(
        (w) => w is DownloadRow && w.status.contains('على الجهاز'),
      );
      for (final row in onDevice.evaluate()) {
        final r = row.widget as DownloadRow;
        // The bundled Madina 1441 alone shows no delete.
        if (r.title == AppLocalizationsAr().editionNew) continue;
        installedNames.add(r.title);
        expect(
          find.descendant(
            of: find.byWidget(r),
            matching: find.byType(DeleteDownloadButton),
          ),
          findsOneWidget,
          reason: '${section.name}: ${r.title}',
        );
      }
    }
    expect(installedNames, hasLength(greaterThanOrEqualTo(3)));
    await tester.pumpWidget(const SizedBox());
  });
}
