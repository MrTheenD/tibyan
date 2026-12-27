@Timeout(Duration(minutes: 20))
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:tibyan/core/settings/app_settings.dart';
import 'package:tibyan/features/mushaf/data/page_pack.dart';
import 'package:tibyan/features/mushaf/data/riwaya_data.dart';

/// The app's own installer on the real zips of a riwaya, as they are
/// published. `RIWAYA_ZIPS=<dir>` holds `pages-<riwaya>-v2.zip`, `-v3.zip`,
/// `-v4.zip` and `-v2-to-v4.zip`.
void main() {
  final zips = Platform.environment['RIWAYA_ZIPS'];

  /// Every file under [dir] but the marker, with its SHA-256.
  Future<Map<String, String>> tree(Directory dir) async => {
    for (final f in dir.listSync(recursive: true).whereType<File>())
      if (p.basename(f.path) != '.installed')
        p.relative(f.path, from: dir.path):
            '${await sha256.bind(f.openRead()).first}',
  };

  /// The mirror: serves the zip a URL names. [cut] ends the first answer
  /// after so many bytes, with an error or as if it were the end; [spoil]
  /// turns over one byte.
  (http.Client, List<String>) mirror({
    int? cut,
    bool error = false,
    int? spoil,
  }) {
    final asked = <String>[];
    var first = true;
    return (
      MockClient.streaming((request, _) async {
        final name = p.basename(request.url.path);
        final from = int.parse(
          (request.headers['Range'] ?? 'bytes=0-').split('=')[1].split('-')[0],
        );
        asked.add('$name@$from');
        final bytes = await File(p.join(zips!, name)).readAsBytes();
        if (spoil != null) bytes[spoil] ^= 0xff;
        Stream<List<int>> body() async* {
          final stop = first && cut != null ? cut : bytes.length;
          first = false;
          for (var i = from; i < stop; i += 1 << 20) {
            yield bytes.sublist(i, i + (1 << 20) < stop ? i + (1 << 20) : stop);
          }
          if (stop < bytes.length && error) {
            throw const SocketException('connection lost');
          }
        }

        return http.StreamedResponse(body(), from == 0 ? 200 : 206);
      }),
      asked,
    );
  }

  Future<void> readable(Directory dir) async {
    final data = await RiwayaData.load(dir);
    expect(data.verses, isNotEmpty);
    // Pages 1 and 2 have their opening boxes instead of lines.
    expect(data.linesByPage.keys.toSet(), {for (var i = 3; i <= 604; i++) i});
    expect(data.openingInk, hasLength(2));
    final store = PageStore(dir);
    for (final page in [1, 2, 300, 604]) {
      expect(await store.svg(page), contains('<svg'));
    }
    expect(File(p.join(dir.path, data.fontFile)).existsSync(), isTrue);
  }

  // Al-Susi has no older version.
  for (final e in MushafEdition.values.where(
    (e) => e.isRiwaya && !e.fromServer && e != MushafEdition.sousi,
  )) {
    final name = e.riwaya.name;
    test('$name: installed whole, updated, and cut short', () async {
      final spec = PagePackSpec.of(e);
      final tmp = Directory.systemTemp.createTempSync('riwaya_real');
      addTearDown(() => tmp.deleteSync(recursive: true));

      // (a) v4 whole.
      final clean = PagePackInstaller(
        root: Directory('${tmp.path}/clean'),
        spec: spec,
        client: mirror().$1,
      );
      expect((await clean.install().last).phase, PackPhase.installed);
      expect(clean.needsUpdate, isFalse);
      expect(p.basename(clean.dir.path), 'pages-$name-v4');
      await readable(clean.dir);
      final whole = await tree(clean.dir);
      final manifest = jsonDecode(
        File('${clean.dir.path}/manifest.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final listed = {
        for (final f in manifest['files'] as List)
          (f as Map)['file'] as String: f['xz_sha256'] as String,
      };
      expect({...whole}..remove('manifest.json'), listed);
      clean.uninstall();

      // v2 as its own zip leaves it.
      final root = Directory('${tmp.path}/root')..createSync();
      final v2 = Directory('${root.path}/pages-$name-v2')..createSync();
      final unzip = await Process.run('unzip', [
        '-q',
        p.join(zips!, 'pages-$name-v2.zip'),
        '-d',
        v2.path,
      ]);
      expect(unzip.exitCode, 0, reason: '${unzip.stderr}');
      File('${v2.path}/.installed').writeAsStringSync('v2');
      final before = await tree(v2);
      PagePackInstaller update(http.Client client) =>
          PagePackInstaller(root: root, spec: spec.update!, client: client);
      final pack = PagePackInstaller(root: root, spec: spec);
      Future<void> stillV2() async {
        expect(pack.isInstalled, isTrue);
        expect(pack.needsUpdate, isTrue);
        expect(pack.dir.path, v2.path);
        expect(await tree(v2), before);
        expect(Directory('${root.path}/pages-$name-v4').existsSync(), isFalse);
      }

      await stillV2();
      await readable(pack.dir);
      final half = spec.update!.bytes ~/ 2;

      // (c) One wrong byte, and an answer that ends early.
      for (final client in [mirror(spoil: half).$1, mirror(cut: half).$1]) {
        expect((await update(client).install().last).phase, PackPhase.failed);
        await stillV2();
      }
      // The connection lost: the rest is asked for later.
      final (client, asked) = mirror(cut: half, error: true);
      expect((await update(client).install().last).phase, PackPhase.failed);
      await stillV2();
      await readable(pack.dir);
      // An app killed between the files and the folder's new name.
      File('${v2.path}/riwaya.json.xz.new').writeAsBytesSync([1, 2, 3]);
      Directory('${root.path}/pages-$name-v4').createSync();
      expect(pack.dir.path, v2.path);

      // (b) The update.
      expect((await update(client).install().last).phase, PackPhase.installed);
      expect(asked.last, startsWith('pages-$name-v2-to-v4.zip@'));
      expect(asked.last, isNot(endsWith('@0')));
      expect(pack.needsUpdate, isFalse);
      expect(p.basename(pack.dir.path), 'pages-$name-v4');
      expect(v2.existsSync(), isFalse);
      expect(await tree(pack.dir), whole);
      expect(File('${pack.dir.path}/.installed').existsSync(), isTrue);
      expect(
        [for (final f in root.listSync()) p.basename(f.path)],
        ['pages-$name-v4'],
      );
      await readable(pack.dir);

      // (d) v3, from a test build: v4 whole takes its place.
      final test = Directory('${tmp.path}/test')..createSync();
      final v3 = Directory('${test.path}/pages-$name-v3')..createSync();
      final un = await Process.run('unzip', [
        '-q',
        p.join(zips, 'pages-$name-v3.zip'),
        '-d',
        v3.path,
      ]);
      expect(un.exitCode, 0, reason: '${un.stderr}');
      File('${v3.path}/.installed').writeAsStringSync('v3');
      final (whole4, asked4) = mirror();
      final on3 = PagePackInstaller(root: test, spec: spec, client: whole4);
      expect(on3.isInstalled, isFalse);
      expect(on3.needsUpdate, isFalse);
      expect((await on3.install().last).phase, PackPhase.installed);
      expect(asked4, ['pages-$name-v4.zip@0']);
      expect(await tree(on3.dir), whole);
      expect(
        [for (final f in test.listSync()) p.basename(f.path)],
        ['pages-$name-v4'],
      );
      // ignore: avoid_print
      print('$name: ${whole.length} files the same, asked $asked');
    }, skip: zips == null);
  }
}
