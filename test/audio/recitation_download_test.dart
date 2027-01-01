import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tibyan/core/db/content_database.dart';
import 'package:tibyan/features/audio/recitation.dart';

const _reciter = ReciterRow(
  id: 7,
  nameAr: 'x',
  nameEn: 'x',
  style: 'murattal',
  folderUrl: 'https://server1.mp3quran.net/x/',
  sourceId: 1,
  riwaya: 'hafs',
);
const _files = 'files.altibyan.app';
const _old = 'tibyan.ahmedhelal.dev';
const _source = 'server1.mp3quran.net';

Uint8List _bytes(int seed, int length) {
  final r = Random(seed);
  return Uint8List.fromList([for (var i = 0; i < length; i++) r.nextInt(256)]);
}

/// Hosts that serve ranges as ours do; a host not in [has] answers 404.
http.Client _hosts(Map<String, Uint8List> has, List<String> asked) =>
    MockClient((r) async {
      final range = r.headers['Range'];
      asked.add('${r.url.host} ${range ?? 'whole'}');
      final file = has[r.url.host];
      if (file == null) return http.Response('no', 404);
      if (range == null) return http.Response.bytes(file, 200);
      final from = int.parse(range.substring(6, range.length - 1));
      if (from >= file.length) return http.Response('', 416);
      return http.Response.bytes(
        file.sublist(from),
        206,
        headers: {
          'content-range': 'bytes $from-${file.length - 1}/${file.length}',
        },
      );
    });

void main() {
  late AudioFiles audio;
  late File part;
  const overlap = AudioFiles.resumeOverlap;
  final file = _bytes(1, overlap * 4);
  final another = _bytes(2, overlap * 4);

  setUp(() {
    final root = Directory.systemTemp.createTempSync('recitations');
    addTearDown(() => root.deleteSync(recursive: true));
    audio = AudioFiles(root);
    part = File('${audio.file(7, 2).path}.part')..createSync(recursive: true);
  });

  Future<List<String>> download(Map<String, Uint8List> has) async {
    final asked = <String>[];
    await audio.download(_reciter, 2, client: _hosts(has, asked));
    return asked;
  }

  Uint8List got() => audio.file(7, 2).readAsBytesSync();

  test('the storage, then the old host, then the source', () async {
    expect(await download({_source: file}), [
      '$_files whole',
      '$_old whole',
      '$_source whole',
    ]);
    expect(got(), file);
  });

  test('a partial file goes on from any host that has the same file', () async {
    part.writeAsBytesSync(file.sublist(0, overlap * 2 + 5));
    final asked = await download({_old: file});
    expect(asked.last, '$_old bytes=${overlap + 5}-');
    expect(got(), file);
    expect(part.existsSync(), isFalse);
  });

  test('a host with another file: begun again, never joined', () async {
    part.writeAsBytesSync(another.sublist(0, overlap * 2));
    expect(await download({_files: file}), [
      '$_files bytes=$overlap-',
      '$_files whole',
    ]);
    expect(got(), file);
  });

  test('one byte different at the join is another file', () async {
    final begun = Uint8List.fromList(file.sublist(0, overlap * 2));
    begun[overlap * 2 - 1] ^= 1;
    part.writeAsBytesSync(begun);
    await download({_files: file});
    expect(got(), file);
  });

  test('a shorter file on the host: begun again', () async {
    final short = file.sublist(0, overlap + 10);
    part.writeAsBytesSync(file.sublist(0, overlap * 3));
    await download({_files: short});
    expect(got(), short);
    // Shorter than what is asked for, or ending inside it.
    audio.delete(7, 2);
    final inside = file.sublist(0, overlap * 2 + 10);
    part.writeAsBytesSync(file.sublist(0, overlap * 3));
    await download({_files: inside});
    expect(got(), inside);
  });

  test('a partial file that was already whole', () async {
    part.writeAsBytesSync(file);
    await download({_files: file});
    expect(got(), file);
  });

  test('a partial file of a few bytes: begun again', () async {
    part.writeAsBytesSync(another.sublist(0, 100));
    expect(await download({_files: file}), ['$_files whole']);
    expect(got(), file);
  });

  test('a host that ignores the range sends the whole file', () async {
    part.writeAsBytesSync(another.sublist(0, overlap * 2));
    await audio.download(
      _reciter,
      2,
      client: MockClient((r) async => http.Response.bytes(file, 200)),
    );
    expect(got(), file);
  });

  test(
    'a part of the file that says it begins elsewhere is not joined',
    () async {
      part.writeAsBytesSync(file.sublist(0, overlap * 2));
      await audio.download(
        _reciter,
        2,
        client: MockClient(
          (r) async => r.headers['Range'] == null
              ? http.Response.bytes(file, 200)
              : http.Response.bytes(
                  file.sublist(overlap),
                  206,
                  headers: {'content-range': 'bytes 0-9/10'},
                ),
        ),
      );
      expect(got(), file);
    },
  );

  test('no host has it: what had arrived stays for the next time', () async {
    final begun = file.sublist(0, overlap * 2);
    part.writeAsBytesSync(begun);
    await expectLater(download({}), throwsA(isA<HttpException>()));
    expect(part.readAsBytesSync(), begun);
    expect(audio.has(7, 2), isFalse);
  });
}
