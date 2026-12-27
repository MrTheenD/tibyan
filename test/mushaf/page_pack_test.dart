import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tibyan/core/settings/app_settings.dart';
import 'package:tibyan/features/books/data/book_pack.dart';
import 'package:tibyan/features/content_extras/english_tafsir.dart';
import 'package:tibyan/features/content_extras/tafsir_library.dart';
import 'package:tibyan/features/mushaf/data/background_packs.dart';
import 'package:tibyan/features/mushaf/data/page_pack.dart';

/// Builds a tiny pack in the same format as tools/build_page_pack.py.
List<int> buildPack({bool corruptPage = false}) {
  final svg = utf8.encode('<svg viewBox="0 0 345 550"></svg>');
  final xz = XZEncoder().encode(svg);
  final manifest = {
    'files': [
      {
        'page': 1,
        'file': '001.svg.xz',
        'xz_sha256': sha256.convert(xz).toString(),
      },
    ],
  };
  final archive = Archive()
    ..addFile(ArchiveFile.bytes('001.svg.xz', corruptPage ? [1, 2, 3] : xz))
    ..addFile(ArchiveFile.string('manifest.json', jsonEncode(manifest)));
  return ZipEncoder().encode(archive);
}

/// Builds a zip laid out like quran.com's images_1024.zip.
List<int> buildQuranComPack({int pages = 604, bool withGlyphs = true}) {
  final archive = Archive()..addFile(ArchiveFile.string('width_1024/.v8', ''));
  for (var i = 1; i <= pages; i++) {
    final name = 'width_1024/page${i.toString().padLeft(3, '0')}.png';
    archive.addFile(ArchiveFile.bytes(name, [i % 256]));
  }
  if (withGlyphs) {
    archive.addFile(ArchiveFile.bytes('databases/ayahinfo_1024.db', [0]));
  }
  archive.addFile(ArchiveFile.bytes('databases/quran.ar.db', [0]));
  return ZipEncoder().encode(archive);
}

/// Builds a zip laid out like the Shamarly archive on Tibyan's mirror.
List<int> buildShamarlyPack({int pages = 522}) {
  final archive = Archive();
  for (var i = 1; i <= pages; i++) {
    archive.addFile(
      ArchiveFile.bytes('${i.toString().padLeft(3, '0')}.png', [i % 256]),
    );
  }
  return ZipEncoder().encode(archive);
}

void main() {
  late Directory tmp;
  setUp(() => tmp = Directory.systemTemp.createTempSync('tibyan_pack'));
  tearDown(() => tmp.deleteSync(recursive: true));

  PagePackInstaller installerFor(
    List<int> zip, {
    String? sha,
    PackFormat format = PackFormat.svgXz,
  }) => PagePackInstaller(
    root: tmp,
    spec: PagePackSpec(
      id: 'test-pack',
      url: 'https://example.invalid/pack.zip',
      sha256: sha ?? sha256.convert(zip).toString(),
      bytes: zip.length,
      format: format,
    ),
    client: MockClient((request) async => http.Response.bytes(zip, 200)),
  );

  test('installs a valid pack and reads a page', () async {
    final zip = buildPack();
    final installer = installerFor(zip);
    final phases = await installer.install().map((p) => p.phase).toList();
    expect(phases.last, PackPhase.installed);
    expect(installer.isInstalled, isTrue);
    final svg = await PageStore(installer.dir).svg(1);
    expect(svg, contains('viewBox'));
  });

  test('rejects a download whose checksum does not match', () async {
    final installer = installerFor(buildPack(), sha: 'ff' * 32);
    final last = await installer.install().last;
    expect(last.phase, PackPhase.failed);
    expect(installer.isInstalled, isFalse);
  });

  test('rejects a pack with a damaged page', () async {
    final installer = installerFor(buildPack(corruptPage: true));
    final last = await installer.install().last;
    expect(last.phase, PackPhase.failed);
    expect(installer.isInstalled, isFalse);
  });

  test('installs the old edition from a quran.com-style zip', () async {
    final installer = installerFor(
      buildQuranComPack(),
      format: PackFormat.pngQuranCom,
    );
    expect((await installer.install().last).phase, PackPhase.installed);
    expect(File('${installer.dir.path}/p001.png').existsSync(), isTrue);
    expect(File('${installer.dir.path}/p604.png').existsSync(), isTrue);
    expect(File('${installer.dir.path}/ayahinfo.db').existsSync(), isTrue);
    // Other files in quran.com's zip are not kept.
    expect(File('${installer.dir.path}/quran.ar.db').existsSync(), isFalse);
  });

  test('rejects a quran.com-style zip with missing pages or glyphs', () async {
    for (final zip in [
      buildQuranComPack(pages: 603),
      buildQuranComPack(withGlyphs: false),
    ]) {
      final installer = installerFor(zip, format: PackFormat.pngQuranCom);
      expect((await installer.install().last).phase, PackPhase.failed);
      expect(installer.isInstalled, isFalse);
    }
  });

  test('falls back to the original source when the mirror fails', () async {
    final zip = buildPack();
    final installer = PagePackInstaller(
      root: tmp,
      spec: PagePackSpec(
        id: 'mirror-pack',
        url: 'https://mirror.invalid/pack.zip',
        fallbacks: const ['https://source.invalid/pack.zip'],
        sha256: sha256.convert(zip).toString(),
        bytes: zip.length,
        format: PackFormat.svgXz,
      ),
      client: MockClient(
        (request) async => request.url.host == 'source.invalid'
            ? http.Response.bytes(zip, 200)
            : http.Response('down', 503),
      ),
    );
    expect((await installer.install().last).phase, PackPhase.installed);
  });

  test('every pack comes from the storage, then the old host', () {
    final packs = [
      ...PagePackSpec.all,
      for (final b in BookPackSpec.all) b.pack,
      for (final t in TafsirTextPackSpec.english) t.pack,
      for (final t in tafsirLibraryPacks) t.pack,
    ];
    expect(packs.length, greaterThan(40));
    for (final s in packs) {
      final path = Uri.parse(s.url).path;
      expect(s.sources.take(2), [
        'https://files.altibyan.app$path',
        'https://tibyan.ahmedhelal.dev$path',
      ], reason: s.id);
      expect(s.sources.skip(2), s.fallbacks, reason: s.id);
    }
  });

  test('page packs come from the mirror first', () {
    for (final spec in [PagePackSpec.madina1441, PagePackSpec.madina1405]) {
      expect(spec.url, startsWith('https://altibyan.app/mirror/'));
      expect(spec.fallbacks, isNotEmpty);
    }
    // Shamarly: only the mirror has this zip (no byte-identical source).
    const shamarly = PagePackSpec.shamarly;
    expect(
      shamarly.url,
      'https://altibyan.app/mirror/sources/shamarly/shamarly-pages-archive-org.zip',
    );
    expect(shamarly.fallbacks, isEmpty);
    expect(shamarly.format, PackFormat.pngShamarly);
    expect(
      shamarly.sha256,
      '03199bf95590458df94670d6d1ba5f17e56ec72413df51dd30087aa5beaa712d',
    );
    expect(shamarly.bytes, 214988080);
    for (final e in MushafEdition.values) {
      expect(PagePackSpec.of(e).id, isNotEmpty);
    }
    expect(PagePackSpec.of(MushafEdition.shamarly), same(shamarly));
  });

  test('installs the Shamarly pages and rejects an incomplete zip', () async {
    final installer = installerFor(
      buildShamarlyPack(),
      format: PackFormat.pngShamarly,
    );
    expect((await installer.install().last).phase, PackPhase.installed);
    expect(File('${installer.dir.path}/001.png').existsSync(), isTrue);
    expect(File('${installer.dir.path}/522.png').existsSync(), isTrue);

    final short = PagePackInstaller(
      root: Directory('${tmp.path}/short'),
      spec: PagePackSpec(
        id: 'short',
        url: 'https://example.invalid/short.zip',
        sha256: sha256.convert(buildShamarlyPack(pages: 521)).toString(),
        bytes: buildShamarlyPack(pages: 521).length,
        format: PackFormat.pngShamarly,
      ),
      client: MockClient(
        (request) async =>
            http.Response.bytes(buildShamarlyPack(pages: 521), 200),
      ),
    );
    expect((await short.install().last).phase, PackPhase.failed);
    expect(short.isInstalled, isFalse);
  });

  test('a paused download resumes where it stopped', () async {
    final zip = buildShamarlyPack();
    final ranges = <String?>[];
    final client = MockClient((request) async {
      ranges.add(request.headers['Range']);
      final from = int.parse(
        (request.headers['Range'] ?? 'bytes=0-').split('=')[1].split('-')[0],
      );
      return http.Response.bytes(zip.sublist(from), from == 0 ? 200 : 206);
    });
    final spec = PagePackSpec(
      id: 'resume',
      url: 'https://example.invalid/resume.zip',
      sha256: sha256.convert(zip).toString(),
      bytes: zip.length,
      format: PackFormat.pngShamarly,
    );
    // A partial file left by a paused download.
    File('${tmp.path}/resume.zip.part').writeAsBytesSync(zip.sublist(0, 100));
    final installer = PagePackInstaller(root: tmp, spec: spec, client: client);
    expect((await installer.install().last).phase, PackPhase.installed);
    expect(ranges, ['bytes=100-']);
  });

  // The four riwaya packs were missing from PagePackSpec.all, so their
  // downloads showed no progress and were never installed.
  test('every edition\'s pack is known to the background downloader', () {
    for (final e in MushafEdition.values.where((e) => !e.fromServer)) {
      final spec = PagePackSpec.of(e);
      expect(downloadablePackSpec(spec.id), same(spec), reason: e.name);
    }
  });

  test('every downloadable pack resolves for progress and install', () {
    for (final spec in [
      for (final b in BookPackSpec.all) b.pack,
      for (final t in TafsirTextPackSpec.english) t.pack,
      for (final t in tafsirLibraryPacks) t.pack,
    ]) {
      expect(downloadablePackSpec(spec.id), isNotNull, reason: spec.id);
    }
  });

  test('a riwaya pack v4 removes the versions it replaces', () {
    final root = Directory.systemTemp.createTempSync('replaced');
    addTearDown(() => root.deleteSync(recursive: true));
    final old = Directory('${root.path}/pages-warsh-v1')..createSync();
    File('${old.path}/.installed').writeAsStringSync('x');
    final part = File('${root.path}/pages-warsh-v1.zip.part')
      ..writeAsStringSync('x');
    final spec = PagePackSpec.warsh;
    expect(spec.id, 'pages-warsh-v4');
    expect(spec.replaces, [
      'pages-warsh-v1',
      'pages-warsh-v2',
      'pages-warsh-v3',
    ]);
    final installer = PagePackInstaller(root: root, spec: spec);
    // v1 has no word boxes: it is downloaded again, not updated.
    expect(installer.isInstalled, isFalse);
    expect(installer.needsUpdate, isFalse);
    // Nor v3, which only test builds had.
    final v3 = Directory('${root.path}/pages-warsh-v3')..createSync();
    File('${v3.path}/.installed').writeAsStringSync('x');
    expect(installer.isInstalled, isFalse);
    expect(installer.needsUpdate, isFalse);
    installer.removeReplaced();
    expect(v3.existsSync(), isFalse);
    expect(old.existsSync(), isFalse);
    expect(part.existsSync(), isFalse);
  });

  group('the update of an installed pack', () {
    late Directory root;
    late Directory old;
    final page = utf8.encode('page');
    final font = utf8.encode('font');
    final before = utf8.encode('v2 lines');
    final after = utf8.encode('v3 lines');

    String manifest(List<int> lines) => jsonEncode({
      'files': [
        for (final (name, bytes) in [
          ('001.svg.xz', page),
          ('riwaya.json.xz', lines),
          ('font.ttf', font),
        ])
          {'file': name, 'xz_sha256': sha256.convert(bytes).toString()},
      ],
    });

    PagePackSpec specOf(List<int> zip) => PagePackSpec(
      id: 'pages-x-v3',
      url: '',
      sha256: '',
      bytes: 0,
      format: PackFormat.svgXz,
      replaces: const ['pages-x-v2'],
      update: PagePackSpec(
        id: 'pages-x-v2-to-v3',
        url: '',
        sha256: sha256.convert(zip).toString(),
        bytes: zip.length,
        format: PackFormat.update,
        updatesFrom: 'pages-x-v2',
        updatesTo: 'pages-x-v3',
      ),
    );

    List<int> updateZip() => ZipEncoder().encode(
      Archive()
        ..addFile(ArchiveFile.bytes('riwaya.json.xz', after))
        ..addFile(ArchiveFile.string('manifest.json', manifest(after))),
    );

    setUp(() {
      root = Directory.systemTemp.createTempSync('update');
      old = Directory('${root.path}/pages-x-v2')..createSync();
      File('${old.path}/001.svg.xz').writeAsBytesSync(page);
      File('${old.path}/riwaya.json.xz').writeAsBytesSync(before);
      File('${old.path}/font.ttf').writeAsBytesSync(font);
      File('${old.path}/manifest.json').writeAsStringSync(manifest(before));
      File('${old.path}/.installed').writeAsStringSync('x');
    });
    tearDown(() => root.deleteSync(recursive: true));

    test('the old version is read until it lands, then the new one', () async {
      final zip = updateZip();
      final spec = specOf(zip);
      final pack = PagePackInstaller(root: root, spec: spec);
      expect(pack.isInstalled, isTrue);
      expect(pack.needsUpdate, isTrue);
      expect(pack.deletable, isTrue);
      expect(pack.dir.path, old.path);

      final update = PagePackInstaller(root: root, spec: spec.update!);
      expect(update.isInstalled, isFalse);
      final file = File('${root.path}/update.zip')..writeAsBytesSync(zip);
      await update.installFrom(file);

      expect(update.isInstalled, isTrue);
      expect(pack.isInstalled, isTrue);
      expect(pack.needsUpdate, isFalse);
      expect(pack.dir.path, '${root.path}/pages-x-v3');
      expect(old.existsSync(), isFalse);
      expect(file.existsSync(), isFalse);
      File at(String name) => File('${pack.dir.path}/$name');
      expect(at('riwaya.json.xz').readAsBytesSync(), after);
      expect(at('001.svg.xz').readAsBytesSync(), page);
      expect(at('font.ttf').readAsBytesSync(), font);
      expect(at('manifest.json').readAsStringSync(), manifest(after));
    });

    test('a damaged page leaves the old version as it was', () async {
      File('${old.path}/001.svg.xz').writeAsBytesSync([1, 2, 3]);
      final zip = updateZip();
      final spec = specOf(zip);
      final file = File('${root.path}/update.zip')..writeAsBytesSync(zip);
      await expectLater(
        PagePackInstaller(root: root, spec: spec.update!).installFrom(file),
        throwsFormatException,
      );
      final pack = PagePackInstaller(root: root, spec: spec);
      expect(pack.isInstalled, isTrue);
      expect(pack.dir.path, old.path);
      expect(File('${old.path}/riwaya.json.xz').readAsBytesSync(), before);
    });

    test('deleting the pack deletes the version on the device', () {
      final pack = PagePackInstaller(root: root, spec: specOf(updateZip()));
      pack.uninstall();
      expect(pack.isInstalled, isFalse);
      expect(old.existsSync(), isFalse);
    });

    test('every riwaya has one, known to the background downloader', () {
      // Al-Susi was first published as version 3: no older pack to update.
      expect(PagePackSpec.sousi.update, isNull);
      for (final e in MushafEdition.values.where(
        (e) => e.isRiwaya && !e.fromServer && e != MushafEdition.sousi,
      )) {
        final spec = PagePackSpec.of(e);
        final update = spec.update!;
        expect(update.updatesFrom, 'pages-${e.riwaya.name}-v2');
        expect(update.updatesTo, spec.id);
        expect(update.sha256, hasLength(64));
        expect(update.bytes, lessThan(spec.bytes ~/ 10));
        expect(update.url, contains('/mirror/packs/${update.id}.zip'));
        expect(downloadablePackSpec(update.id), same(update));
        expect(spec.isNamed(update.updatesFrom!), isTrue);
      }
    });
  });
}
