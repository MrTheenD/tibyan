import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:cryptography/cryptography.dart' as c;
import 'package:http/http.dart' as http;
import 'package:tibyan/core/net/server.dart';

/// A made-up riwaya for tests: 114 surahs of three verses of two words
/// («w1 w2»), with quarters of its own that are nobody's division.
const madeUpVerses = 342;

int madeUpPage(int i) => 1 + i * 603 ~/ (madeUpVerses - 1);

/// The [n]th verse (from 0) of the made-up riwaya.
(int, int) madeUpVerse(int n) => (n ~/ 3 + 1, n % 3 + 1);

/// Quarter [q] (from 0) starts here: one verse a quarter in the first half,
/// so that the 240th is not the last verse.
(int, int) madeUpQuarter(int q) => madeUpVerse(q);

const madeUpInkFix = '12/ab 1:2 a:0';
const madeUpInkCue = '12/ab 1:2,3 a!4';

/// The zip of a made-up pack of [id], as tools/build_riwaya_packs.py lays
/// one out (a few of its pages only).
List<int> madeUpPack(
  String id, {
  int version = 1,
  bool withQuarters = true,
  String fix = madeUpInkFix,
}) {
  final verses = [for (var i = 0; i < madeUpVerses; i++) madeUpVerse(i)];
  List<int> xz(Object json) {
    final bytes = utf8.encode(json is String ? json : jsonEncode(json));
    // `XZEncoder` writes one block of at most 64 KB, and cuts the rest off.
    if (bytes.length > 65536) throw StateError('${bytes.length} bytes');
    return XZEncoder().encode(bytes);
  }

  const outline = 'M20 60 L220 60 L220 90 L20 90 Z';
  final files = <String, List<int>>{
    for (final p in [1, 2, 3, 604])
      '${'$p'.padLeft(3, '0')}.svg.xz': xz(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 345 550">'
        '<path d="M150 65 L170 65 L170 85 L150 85 Z M180 65 L200 65 '
        'L200 85 L180 85 Z"/></svg>',
      ),
    'riwaya.json.xz': xz({
      'id': id,
      'name_ar': 'x',
      'name_en': 'x',
      'pages': 604,
      'grid': [26.0, 35.75],
      'opening': [
        for (var i = 0; i < 2; i++)
          [
            [0, 0, 200, 200],
            [10, 10, 190, 190],
          ],
      ],
      'font': 'f.ttf',
      'surahs': [
        for (var s = 0; s < 114; s++) [3, madeUpPage(s * 3)],
      ],
      'verses': [
        for (final (i, (s, a)) in verses.indexed)
          [s, a, madeUpPage(i), 1, a, a, 'w1 w2'],
      ],
      'polygons': [
        for (final (i, (s, a)) in verses.indexed)
          [madeUpPage(i), s, a, outline, 30, 75],
      ],
      'cuts': {
        for (final p in [3, 604])
          '$p': [for (var l = 1; l < 15; l++) 8 + l * 35.75],
      },
      'overflow': <String, Object>{},
      if (withQuarters)
        'quarters': [
          for (var q = 0; q < 240; q++)
            [madeUpQuarter(q).$1, madeUpQuarter(q).$2],
        ],
    }),
    'words.json.xz': xz({
      'format': 1,
      'verses': [
        for (final (i, (s, a)) in verses.indexed)
          [
            s,
            a,
            1,
            2,
            [
              [madeUpPage(i), 1800, 650, 2000, 850],
              [madeUpPage(i), 1500, 650, 1700, 850],
            ],
          ],
      ],
    }),
    'ink_fixes.json.xz': xz({
      'format': 1,
      'pages': {'$id/3': fix, 'warsh/3': fix, '$id/4': 'not a fix'},
    }),
    'ink_cues.json.xz': xz({
      'format': 1,
      'pages': {
        '$id/3': madeUpInkCue,
        'warsh/3': madeUpInkCue,
        '$id/4': '12/ab 1:-2',
      },
    }),
    'f.ttf': File('assets/fonts/ofl/tibyandigits/TibyanDigits-Regular.ttf')
        .readAsBytesSync(),
  };
  final manifest = jsonEncode({
    'id': 'pages-$id-v$version',
    'note': {'ar': 'ملاحظة $id', 'en': 'note $id'},
    'files': [
      for (final MapEntry(:key, :value) in files.entries)
        {'file': key, 'xz_sha256': sha256.convert(value).toString()},
    ],
  });
  final zip = Archive();
  for (final MapEntry(:key, :value) in files.entries) {
    zip.addFile(ArchiveFile.bytes(key, value));
  }
  zip.addFile(ArchiveFile.string('manifest.json', manifest));
  return ZipEncoder().encode(zip);
}

/// One entry of a list, for [zip].
Map<String, Object?> offerOf(String id, List<int> zip, {int version = 1}) => {
  'id': id,
  'version': version,
  'schema': 1,
  'url': '$serverBase/mirror/packs/pages-$id-v$version.zip',
  'sha256': sha256.convert(zip).toString(),
  'bytes': zip.length,
};

Map<String, Object?> listOf(int serial, List<Map<String, Object?>> riwayat) => {
  'kind': 'tibyan-riwayat',
  'format': 1,
  'serial': serial,
  'riwayat': riwayat,
};

/// A throwaway key, made for tests from bytes anyone can read here.
class TestKey {
  TestKey._(this._pair, this.publicKey);

  final c.KeyPair _pair;

  /// As `riwayaListPublicKey` is written.
  final String publicKey;

  static Future<TestKey> of(int seed) async {
    final pair = await c.Ed25519().newKeyPairFromSeed(List.filled(32, seed));
    final public = await pair.extractPublicKey();
    return TestKey._(pair, base64.encode(public.bytes));
  }

  Future<String> sign(List<int> body) async =>
      base64.encode((await c.Ed25519().sign(body, keyPair: _pair)).bytes);
}

/// A local server standing for both of our hosts: files by path, and what was
/// asked of it. [client] sends `https://<our host>/…` to it.
class LocalMirror {
  LocalMirror._(this._server) {
    _server.listen((r) async {
      requests.add(r);
      final host = r.headers.value('x-test-host')!;
      final body = down.contains(host)
          ? null
          : (onHost['$host${r.uri.path}'] ?? files[r.uri.path]);
      r.response.statusCode = body == null ? 404 : 200;
      if (body != null) r.response.add(body);
      await r.response.close();
    });
  }

  final HttpServer _server;
  final files = <String, List<int>>{};
  final requests = <HttpRequest>[];

  /// What one host alone answers, by host and path, in place of [files].
  final onHost = <String, List<int>>{};

  /// Hosts that answer nothing useful.
  final down = <String>{};

  static Future<LocalMirror> start() async {
    // The test binding refuses all HTTP; this one only reaches this machine.
    HttpOverrides.global = null;
    return LocalMirror._(
      await HttpServer.bind(InternetAddress.loopbackIPv4, 0),
    );
  }

  Future<void> close() => _server.close(force: true);

  http.Client get client => _ToLocal(_server.port);

  /// Puts [list] on the mirror, signed with [key].
  Future<void> publish(Map<String, Object?> list, TestKey key) async {
    final body = utf8.encode(jsonEncode(list));
    files['/mirror/packs/riwayat-v1.json'] = body;
    files['/mirror/packs/riwayat-v1.json.sig'] = ascii.encode(
      '${await key.sign(body)}\n',
    );
  }
}

class _ToLocal extends http.BaseClient {
  _ToLocal(this.port);

  final int port;
  final _inner = http.Client();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    if (!isServerUrl(request.url) && !isMirrorUrl(request.url)) {
      throw StateError('${request.url}');
    }
    final local = http.Request(
      request.method,
      Uri.parse('http://127.0.0.1:$port${request.url.path}'),
    )..headers.addAll({...request.headers, 'x-test-host': request.url.host});
    return _inner.send(local);
  }
}

/// No network at all.
class OfflineClient extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async =>
      throw const SocketException('offline');
}
