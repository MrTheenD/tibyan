import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tibyan/core/db/content_database.dart';
import 'package:tibyan/core/net/server.dart';
import 'package:tibyan/features/audio/recitation.dart';
import 'package:tibyan/core/theme/theme_registry.dart';

import 'player_test.dart' as player;

/// Mahmoud Abdulhakam, whose al-Ma'idah runs on for 54 minutes of silence
/// at the source; the mirror has the file without them.
const _reciter = ReciterRow(
  id: 19,
  nameAr: 'محمود عبد الحكم',
  nameEn: 'Mahmoud Abdulhakam',
  style: 'murattal',
  folderUrl: 'https://cdn.mp3quran.net/audio/mahmoud-abdulhakam/r1/',
  sourceId: 24,
  riwaya: 'hafs',
);
const _source = 'https://cdn.mp3quran.net/audio/mahmoud-abdulhakam/r1/005.mp3';
final _mirror = [
  for (final u in mirrorUrls(
    Uri.parse('$recitationMirror/audio/mahmoud-abdulhakam/r1/005.mp3'),
  ))
    '$u',
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async => player.registry = await ThemeRegistry.load(rootBundle));
  final cut = cutSurahs[(19, 5)]!;

  test('a cut surah is fetched from the mirror, however fast the source', () {
    for (final sourceFirst in [false, true]) {
      expect(
        surahUrls(_reciter, 5, sourceFirst: sourceFirst).map((u) => '$u'),
        _mirror,
      );
    }
    // Every other surah keeps every host, the faster first.
    expect(surahUrls(_reciter, 6, sourceFirst: true), hasLength(3));
    expect(cutSource(_reciter, 6), isNull);
    expect('${cutSource(_reciter, 5)!.$1}', _source);
  });

  group('download', () {
    late Directory root;
    setUp(() => root = Directory.systemTemp.createTempSync('cut'));
    tearDown(() => root.deleteSync(recursive: true));

    /// The mirror's hosts down; the source answers as [source] says.
    Future<List<http.Request>> run(
      Future<http.StreamedResponse> Function(http.BaseRequest) source, {
      int have = 0,
    }) async {
      final asked = <http.Request>[];
      final files = AudioFiles(root);
      if (have > 0) {
        final f = files.file(19, 5);
        f.parent.createSync(recursive: true);
        File('${f.path}.part').writeAsBytesSync(Uint8List(have));
      }
      await files.download(
        _reciter,
        5,
        client: MockClient.streaming((r, _) {
          if (isMirrorUrl(r.url)) throw const SocketException('down');
          asked.add(r as http.Request);
          return source(r);
        }),
      );
      return asked;
    }

    http.StreamedResponse part(int length, [int from = 0]) =>
        http.StreamedResponse(
          Stream.value(Uint8List(length)),
          206,
          contentLength: length,
          headers: {'content-range': 'bytes $from-${cut.bytes - 1}/*'},
        );

    test('without the mirror, only the recitation is asked for', () async {
      final asked = await run((_) async => part(cut.bytes));
      expect('${asked.single.url}', _source);
      expect(asked.single.headers['Range'], 'bytes=0-${cut.bytes - 1}');
      expect(AudioFiles(root).file(19, 5).lengthSync(), cut.bytes);
    });

    test('and resumed up to the same byte', () async {
      // The end of what is there is asked for again, and compared.
      const from = 1000;
      final asked = await run(
        (_) async => part(cut.bytes - from, from),
        have: from + AudioFiles.resumeOverlap,
      );
      expect(asked.single.headers['Range'], 'bytes=$from-${cut.bytes - 1}');
      expect(AudioFiles(root).file(19, 5).lengthSync(), cut.bytes);
    });

    test('a source that sends the whole file is refused', () async {
      await expectLater(
        run(
          (_) async => http.StreamedResponse(
            Stream.value(Uint8List(10)),
            200,
            contentLength: 10,
          ),
        ),
        throwsA(anything),
      );
      expect(AudioFiles(root).has(19, 5), isFalse);
    });
  });

  testWidgets('streamed from the source, it ends where the recitation does', (
    tester,
  ) async {
    final (c, audio) = await player.recitation();
    audio.down.addAll([filesHost, primaryServerHost, fallbackServerHost]);
    await c.read(recitationProvider.notifier).play(5, reciter: _reciter);
    expect(audio.loads.map((l) => '${l.$1}'), [..._mirror, _source]);
    expect(audio.ends, [null, null, cut.length]);
    expect(c.read(recitationProvider).error, isNull);
  });

  testWidgets('from the mirror, it plays to the end of the file', (
    tester,
  ) async {
    final (c, audio) = await player.recitation();
    await c.read(recitationProvider.notifier).play(5, reciter: _reciter);
    expect('${audio.loads.single.$1}', _mirror.first);
    expect(audio.ends.single, isNull);
  });

  group('Yusuf by Naina, whose source holds words not of the surah', () {
    const naina = ReciterRow(
      id: 18,
      nameAr: 'أحمد نعينع',
      nameEn: 'Ahmad Naina',
      style: 'murattal',
      folderUrl: 'https://cdn.mp3quran.net/audio/ahmad-naina/r1/',
      sourceId: 10,
      riwaya: 'hafs',
    );
    const path = 'audio/ahmad-naina/r1/012.mp3';
    final size = splicedSurahs[(18, 12)]!;
    final hosts = [
      for (final u in mirrorUrls(Uri.parse('$recitationMirror/$path'))) '$u',
    ];
    late Directory root;
    setUp(() => root = Directory.systemTemp.createTempSync('spliced'));
    tearDown(() => root.deleteSync(recursive: true));

    /// A file of [bytes] zeros, without writing them.
    void keep(File f, int bytes) {
      f.parent.createSync(recursive: true);
      f.openSync(mode: FileMode.write)
        ..truncateSync(bytes)
        ..closeSync();
    }

    test('only Tibyan\'s two hosts are named, whichever is faster', () {
      for (final sourceFirst in [false, true]) {
        expect(
          surahUrls(naina, 12, sourceFirst: sourceFirst).map((u) => '$u'),
          hosts,
        );
      }
      expect(
        {for (final h in hosts) Uri.parse(h).host},
        {filesHost, fallbackServerHost},
      );
      expect(cutSource(naina, 12), isNull);
      // Ash-Shu'ara by Abdulhakam, whose source lacks a word of verse 42.
      expect(splicedSurahs, contains((19, 26)));
      expect(surahUrls(_reciter, 26, sourceFirst: true).map((u) => u.host), [
        filesHost,
        fallbackServerHost,
      ]);
      expect(
        surahUrls(naina, 13, sourceFirst: true).first.host,
        isNot(filesHost),
      );
    });

    test('the size is the one the timing was made on', () {
      final audio = jsonDecode(
        File('data/timing/naina/audio.json').readAsStringSync(),
      ) as Map;
      expect('$audio', contains('$size'));
    });

    testWidgets('both hosts down: an error, never the source', (tester) async {
      final (c, audio) = await player.recitation(root: root);
      audio.down.addAll([filesHost, primaryServerHost, fallbackServerHost]);
      await c.read(recitationProvider.notifier).play(12, reciter: naina);
      expect({for (final l in audio.loads) '${l.$1}'}, hosts.toSet());
      expect(c.read(recitationProvider).error, isNotNull);
    });

    testWidgets('one host down: the other', (tester) async {
      final (c, audio) = await player.recitation(root: root);
      audio.down.add(filesHost);
      await c.read(recitationProvider.notifier).play(12, reciter: naina);
      expect(audio.loads.map((l) => '${l.$1}'), hosts);
      expect(c.read(recitationProvider).error, isNull);
    });

    testWidgets('a kept copy of the source is dropped, not played', (
      tester,
    ) async {
      final (c, audio) = await player.recitation(root: root);
      final f = c.read(audioFilesProvider).file(18, 12);
      keep(f, 44306161);
      await c.read(recitationProvider.notifier).play(12, reciter: naina);
      expect('${audio.loads.single.$1}', hosts.first);
      expect(f.existsSync(), isFalse);
      // The right one is played from the device.
      keep(f, size);
      await c.read(recitationProvider.notifier).play(12, reciter: naina);
      expect(audio.loads.last.$1.scheme, 'file');
      expect(f.existsSync(), isTrue);
    });

    test('a download of any other size is refused, and nothing is asked of '
        'the source', () async {
      final asked = <String>[];
      final files = AudioFiles(root);
      Future<void> get(int bytes) => files.download(
        naina,
        12,
        client: MockClient.streaming((r, _) async {
          asked.add(r.url.host);
          return http.StreamedResponse(
            Stream.fromIterable([
              for (var left = bytes; left > 0; left -= 1 << 20)
                Uint8List(left < 1 << 20 ? left : 1 << 20),
            ]),
            200,
            contentLength: bytes,
          );
        }),
      );
      await expectLater(get(44306161), throwsA(anything));
      expect(files.has(18, 12), isFalse);
      await get(size);
      expect(files.file(18, 12).lengthSync(), size);
      expect(
        asked.toSet().difference({filesHost, fallbackServerHost}),
        isEmpty,
      );
    });
  });
}
