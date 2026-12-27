import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tibyan/core/net/server.dart';
import 'package:tibyan/core/update/windows_updater.dart';

void main() {
  group('FallbackClient', () {
    test('primary answers: no retry', () async {
      final hosts = <String>[];
      final c = FallbackClient(
        MockClient((r) async {
          hosts.add(r.url.host);
          return http.Response('ok', 200);
        }),
      );
      final r = await c.get(Uri.parse('$serverBase/mirror/a.json'));
      expect(r.body, 'ok');
      expect(hosts, [filesHost]);
    });

    test('5xx on primary retries the same path on the old host', () async {
      final urls = <Uri>[];
      final c = FallbackClient(
        MockClient((r) async {
          urls.add(r.url);
          return r.url.host == filesHost
              ? http.Response('down', 503)
              : http.Response('ok', 200);
        }),
      );
      final r = await c.get(
        Uri.parse('$serverBase/mirror/a.json?x=1'),
        headers: {'Range': 'bytes=10-'},
      );
      expect(r.statusCode, 200);
      expect(
        urls.last.toString(),
        'https://$fallbackServerHost/mirror/a.json?x=1',
      );
    });

    test('headers are carried to the retry', () async {
      String? range;
      final c = FallbackClient(
        MockClient((r) async {
          if (r.url.host == primaryServerHost) {
            throw const SocketException('no route');
          }
          range = r.headers['Range'];
          return http.Response('ok', 206);
        }),
      );
      final r = await c.get(
        Uri.parse('$serverBase/win/x.exe'),
        headers: {'Range': 'bytes=10-'},
      );
      expect(r.statusCode, 206);
      expect(range, 'bytes=10-');
    });

    test('network error on primary retries on the old host', () async {
      final hosts = <String>[];
      final c = FallbackClient(
        MockClient((r) async {
          hosts.add(r.url.host);
          if (r.url.host == primaryServerHost) {
            throw http.ClientException('offline');
          }
          return http.Response('ok', 200);
        }),
      );
      expect((await c.get(Uri.parse('$serverBase/a'))).body, 'ok');
      expect(hosts, [primaryServerHost, fallbackServerHost]);
    });

    test('a mirror file the storage does not have, or refuses', () async {
      for (final code in [403, 404]) {
        final hosts = <String>[];
        final c = FallbackClient(
          MockClient((r) async {
            hosts.add(r.url.host);
            return r.url.host == filesHost
                ? http.Response('no', code)
                : http.Response('ok', 200);
          }),
        );
        final r = await c.get(Uri.parse('$serverBase/mirror/new.zip'));
        expect(r.body, 'ok', reason: '$code');
        expect(hosts, [filesHost, fallbackServerHost]);
      }
    });

    test('a mirror file while the storage and the server are down', () async {
      final asked = <String>[];
      final c = FallbackClient(
        MockClient((r) async {
          asked.add(r.url.host);
          if (r.url.host != fallbackServerHost) {
            throw const SocketException('down');
          }
          return http.Response('ok', 200);
        }),
      );
      expect((await c.get(Uri.parse('$serverBase/mirror/a.zip'))).body, 'ok');
      expect(asked, isNot(contains(primaryServerHost)));
    });

    test('a storage that never answers is left for the old host', () async {
      final c = FallbackClient(
        MockClient(
          (r) => r.url.host == filesHost
              ? Completer<http.Response>().future
              : Future.value(http.Response('ok', 200)),
        ),
        const Duration(milliseconds: 20),
      );
      expect((await c.get(Uri.parse('$serverBase/mirror/a.zip'))).body, 'ok');
    });

    test('a range past the end is an answer, not a failure', () async {
      var calls = 0;
      final c = FallbackClient(
        MockClient((r) async {
          calls++;
          return http.Response('', 416);
        }),
      );
      final r = await c.get(Uri.parse('$serverBase/mirror/a.zip'));
      expect(r.statusCode, 416);
      expect(calls, 1);
    });

    test('4xx is final: no retry', () async {
      var calls = 0;
      final c = FallbackClient(
        MockClient((r) async {
          calls++;
          return http.Response('', 404);
        }),
      );
      expect((await c.get(Uri.parse('$serverBase/a'))).statusCode, 404);
      expect(calls, 1);
    });

    test('other hosts pass through once', () async {
      var calls = 0;
      final c = FallbackClient(
        MockClient((r) async {
          calls++;
          return http.Response('', 500);
        }),
      );
      expect(
        (await c.get(Uri.parse('https://server8.mp3quran.net/a.mp3')))
            .statusCode,
        500,
      );
      expect(calls, 1);
    });

    test('both hosts down: the old host error surfaces', () async {
      final c = FallbackClient(
        MockClient((r) async => throw http.ClientException(r.url.host)),
      );
      expect(
        c.get(Uri.parse('$serverBase/a')),
        throwsA(
          isA<http.ClientException>().having(
            (e) => e.message,
            'message',
            fallbackServerHost,
          ),
        ),
      );
    });
  });

  group('where a file is fetched from', () {
    List<String> of(String url) => [
      for (final u in mirrorUrls(Uri.parse(url))) '$u',
    ];
    const files = 'https://$filesHost';
    const old = 'https://$fallbackServerHost';

    test('a mirror file: the storage, then the old host, whichever of our '
        'hosts names it', () {
      for (final host in [primaryServerHost, fallbackServerHost, filesHost]) {
        expect(of('https://$host/mirror/packs/a.zip'), [
          '$files/mirror/packs/a.zip',
          '$old/mirror/packs/a.zip',
        ]);
      }
    });

    test('a file rewritten in place: the server first', () {
      for (final name in [
        'packs/adhan/v1/SHA256SUMS',
        'recitation-models/x/manifest.json',
        'credits/v1/credits.json',
      ]) {
        expect(of('$serverBase/mirror/$name'), [
          '$old/mirror/$name',
          '$files/mirror/$name',
        ]);
      }
    });

    test('anything else is left as it is', () {
      for (final url in [
        '$serverBase/win/a.exe',
        '$serverBase/timing/index.json',
        '$serverBase/api/credits',
        '$serverBase/mirrors/a.zip',
        'http://$primaryServerHost/mirror/a.zip',
        'https://server8.mp3quran.net/mirror/a.mp3',
        '',
      ]) {
        expect(of(url), [url]);
        expect(nextMirrorUrl(url), isNull);
      }
    });

    test('the address after one that failed', () {
      expect(nextMirrorUrl('$files/mirror/a.zip'), '$old/mirror/a.zip');
      expect(nextMirrorUrl('$old/mirror/a.zip'), isNull);
      expect(nextMirrorUrl('$serverBase/mirror/a.zip'), '$old/mirror/a.zip');
    });

    test('each address once, other sources after ours', () {
      expect(
        downloadSources([
          '$serverBase/mirror/a.zip',
          '$old/mirror/a.zip',
          'https://github.com/a.zip',
        ]),
        [
          '$files/mirror/a.zip',
          '$old/mirror/a.zip',
          'https://github.com/a.zip',
        ],
      );
    });
  });

  test('installers accepted from both hosts only', () {
    expect(isWindowsInstallerUrl('https://$filesHost/win/a.exe'), isFalse);
    expect(isWindowsInstallerUrl('$serverBase/win/a.exe'), isTrue);
    expect(
      isWindowsInstallerUrl('https://$fallbackServerHost/win/a.exe'),
      isTrue,
    );
    expect(isWindowsInstallerUrl('https://evil.example/win/a.exe'), isFalse);
    expect(
      isWindowsInstallerUrl('http://$primaryServerHost/win/a.exe'),
      isFalse,
    );
    expect(isWindowsInstallerUrl('$serverBase/mirror/a.exe'), isFalse);
  });
}
