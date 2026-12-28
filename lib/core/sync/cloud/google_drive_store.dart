import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

import '../../platform/app_store.dart';
import 'cloud_store.dart';

/// The web OAuth client id of Tibyan's Google Cloud project, given at build
/// time (`--dart-define=TIBYAN_GOOGLE_SERVER_CLIENT_ID=…`, see
/// `docs/SYNC.md`). Empty in a build made without it: Google Drive sync is
/// then «not available in this version».
const googleServerClientId = String.fromEnvironment(
  'TIBYAN_GOOGLE_SERVER_CLIENT_ID',
);

/// The iOS/macOS OAuth client of the same Google Cloud project, of the
/// «iOS» type for the bundle `app.tibyan.tibyan`, given at build time
/// (`--dart-define=TIBYAN_GOOGLE_IOS_CLIENT_ID=…`, see `docs/SYNC.md`).
/// Empty in a build made without it: Google Drive is then not offered on
/// Apple devices.
const googleAppleClientId = String.fromEnvironment(
  'TIBYAN_GOOGLE_IOS_CLIENT_ID',
);

/// Only the app's own hidden folder in the reader's Drive: Tibyan cannot
/// see any other file there.
const driveAppDataScope = 'https://www.googleapis.com/auth/drive.appdata';

/// An access token for [driveAppDataScope]; with [interactive] the reader
/// may be asked to choose an account and allow it. Null when there is none.
typedef DriveToken = Future<String?> Function({required bool interactive});

/// The reader's Google Drive app folder (`appDataFolder`), through the
/// Drive REST API. Each device's file is one Drive file there.
class GoogleDriveStore implements CloudStore {
  GoogleDriveStore({
    required this.configured,
    required this.token,
    this.forgetToken,
    this.signOut,
    this.services,
    http.Client? client,
  }) : _client = client ?? http.Client();

  /// The app's real store, signing in with google_sign_in.
  factory GoogleDriveStore.withGoogleSignIn() {
    final auth = _GoogleAuth();
    return GoogleDriveStore(
      configured: googleServerClientId.isNotEmpty,
      token: auth.token,
      forgetToken: auth.forget,
      signOut: auth.signOut,
      services: GoogleServices.available,
    );
  }

  /// The same Drive files on iOS and macOS, signed in through the app's
  /// own iOS client (google_sign_in's native sheet). Apple has no Google
  /// Play services to check.
  factory GoogleDriveStore.withAppleSignIn() {
    final auth = _GoogleAuth(
      clientId: googleAppleClientId,
      serverClientId: googleServerClientId,
    );
    return GoogleDriveStore(
      configured: googleAppleClientId.isNotEmpty,
      token: auth.token,
      forgetToken: auth.forget,
      signOut: auth.signOut,
    );
  }

  /// Whether this build carries the OAuth client id.
  final bool configured;
  final DriveToken token;
  final Future<void> Function(String token)? forgetToken;
  final Future<void> Function()? signOut;

  /// Whether Google Play services are on the device; null: assume so.
  final Future<bool> Function()? services;
  final http.Client _client;

  Future<bool> _noServices() async =>
      services != null && !await services!.call();

  static const _api = 'https://www.googleapis.com/drive/v3/files';
  static const _upload = 'https://www.googleapis.com/upload/drive/v3/files';

  @override
  String get kind => 'gdrive';

  @override
  Future<CloudUnavailable?> unavailable() async {
    if (await _noServices()) return CloudUnavailable.noGoogleServices;
    if (!configured) return CloudUnavailable.notInThisBuild;
    try {
      return await token(interactive: false) == null
          ? CloudUnavailable.noAccount
          : null;
    } on Object catch (e) {
      debugPrint('drive: $e');
      return CloudUnavailable.noAccount;
    }
  }

  @override
  Future<bool> connect() async {
    if (!configured || await _noServices()) return false;
    try {
      return await token(interactive: true) != null;
    } on GoogleSignInException catch (e) {
      throw cloudConnectError(e);
    }
  }

  /// Sends a request with the token, once more with a fresh one when the
  /// first was refused (tokens can expire before they say so).
  Future<http.Response> _send(
    String method,
    Uri url, {
    Map<String, String> headers = const {},
    Object? body,
  }) async {
    for (var attempt = 0; ; attempt++) {
      final t = await token(interactive: false);
      if (t == null) throw const DriveException(401, 'not signed in');
      final req = http.Request(method, url)
        ..headers.addAll({'Authorization': 'Bearer $t', ...headers});
      if (body is String) req.body = body;
      if (body is List<int>) req.bodyBytes = body;
      final res = await http.Response.fromStream(await _client.send(req));
      if (res.statusCode == 401 && attempt == 0 && forgetToken != null) {
        await forgetToken!(t);
        continue;
      }
      if (res.statusCode >= 300) {
        throw DriveException(res.statusCode, res.body);
      }
      return res;
    }
  }

  /// The sync files: name -> Drive file id.
  Future<Map<String, String>> _list() async {
    final out = <String, String>{};
    String? page;
    do {
      final res = await _send(
        'GET',
        Uri.parse(_api).replace(
          queryParameters: {
            'spaces': 'appDataFolder',
            'fields': 'nextPageToken,files(id,name)',
            'pageSize': '100',
            'pageToken': ?page,
          },
        ),
      );
      final j = jsonDecode(res.body) as Map<String, dynamic>;
      for (final f in (j['files'] as List? ?? const [])) {
        final m = f as Map<String, dynamic>;
        out[m['name'] as String] = m['id'] as String;
      }
      page = j['nextPageToken'] as String?;
    } while (page != null);
    return out;
  }

  /// A device's sync file (not a photo kept apart).
  static bool _isSyncFile(String name) =>
      name.startsWith('tibyan-sync-') && name.endsWith('.json');

  @override
  Future<Map<String, String>> readAll() async {
    final out = <String, String>{};
    for (final MapEntry(key: name, value: id) in (await _list()).entries) {
      if (!_isSyncFile(name)) continue;
      final res = await _send(
        'GET',
        Uri.parse('$_api/$id').replace(queryParameters: {'alt': 'media'}),
      );
      out[name] = utf8.decode(res.bodyBytes);
    }
    return out;
  }

  @override
  Future<void> write(String name, String content) async {
    final id = (await _list())[name];
    if (id != null) {
      await _send(
        'PATCH',
        Uri.parse('$_upload/$id')
            .replace(queryParameters: {'uploadType': 'media'}),
        headers: {'Content-Type': 'application/json; charset=utf-8'},
        body: utf8.encode(content),
      );
      return;
    }
    const boundary = 'tibyan-sync-boundary';
    final meta = jsonEncode({
      'name': name,
      'parents': ['appDataFolder'],
    });
    final body =
        '--$boundary\r\n'
        'Content-Type: application/json; charset=UTF-8\r\n\r\n'
        '$meta\r\n'
        '--$boundary\r\n'
        'Content-Type: application/json; charset=UTF-8\r\n\r\n'
        '$content\r\n'
        '--$boundary--';
    await _send(
      'POST',
      Uri.parse(_upload).replace(queryParameters: {'uploadType': 'multipart'}),
      headers: {'Content-Type': 'multipart/related; boundary=$boundary'},
      body: utf8.encode(body),
    );
  }

  @override
  Future<void> deleteAll() async {
    for (final id in (await _list()).values) {
      await _send('DELETE', Uri.parse('$_api/$id'));
    }
  }

  @override
  Future<Set<String>> listFiles(String folder) async => {
    for (final name in (await _list()).keys)
      if (name.startsWith('$folder/')) name.substring(folder.length + 1),
  };

  @override
  Future<void> writeFile(String folder, String name, Uint8List bytes) async {
    final full = '$folder/$name';
    final id = (await _list())[full];
    if (id != null) {
      await _send(
        'PATCH',
        Uri.parse('$_upload/$id')
            .replace(queryParameters: {'uploadType': 'media'}),
        headers: {'Content-Type': 'image/jpeg'},
        body: bytes,
      );
      return;
    }
    const boundary = 'tibyan-file-boundary';
    final meta = jsonEncode({
      'name': full,
      'parents': ['appDataFolder'],
    });
    final body = <int>[
      ...utf8.encode(
        '--$boundary\r\n'
        'Content-Type: application/json; charset=UTF-8\r\n\r\n'
        '$meta\r\n'
        '--$boundary\r\n'
        'Content-Type: image/jpeg\r\n\r\n',
      ),
      ...bytes,
      ...utf8.encode('\r\n--$boundary--'),
    ];
    await _send(
      'POST',
      Uri.parse(_upload).replace(queryParameters: {'uploadType': 'multipart'}),
      headers: {'Content-Type': 'multipart/related; boundary=$boundary'},
      body: body,
    );
  }

  @override
  Future<Uint8List?> readFile(String folder, String name) async {
    final id = (await _list())['$folder/$name'];
    if (id == null) return null;
    final res = await _send(
      'GET',
      Uri.parse('$_api/$id').replace(queryParameters: {'alt': 'media'}),
    );
    return res.bodyBytes;
  }

  @override
  Future<void> deleteFile(String folder, String name) async {
    final id = (await _list())['$folder/$name'];
    if (id != null) await _send('DELETE', Uri.parse('$_api/$id'));
  }

  @override
  Future<void> disconnect() async => signOut?.call();
}

class DriveException implements Exception {
  const DriveException(this.status, this.body);
  final int status;
  final String body;
  @override
  String toString() => 'DriveException($status)';
}

/// google_sign_in, set up once with [googleServerClientId]; on Apple with
/// the app's own iOS client as well, which the plugin takes in code
/// instead of `Info.plist`.
class _GoogleAuth {
  _GoogleAuth({this.clientId, this.serverClientId});

  /// The OAuth client of this platform: null on Android, where the
  /// manifest's client is the one used.
  final String? clientId;

  /// The web client, for an id token a server would check; Drive itself
  /// only needs the access token.
  final String? serverClientId;

  Future<void>? _init;

  Future<void> _ready() => _init ??= GoogleSignIn.instance.initialize(
    clientId: clientId,
    serverClientId: serverClientId ?? googleServerClientId,
  );

  Future<String?> token({required bool interactive}) async {
    await _ready();
    final client = GoogleSignIn.instance.authorizationClient;
    final have = await client.authorizationForScopes([driveAppDataScope]);
    if (have != null) return have.accessToken;
    if (!interactive) return null;
    await GoogleSignIn.instance.authenticate(scopeHint: [driveAppDataScope]);
    final got = await client.authorizeScopes([driveAppDataScope]);
    return got.accessToken;
  }

  Future<void> forget(String token) async {
    await _ready();
    await GoogleSignIn.instance.authorizationClient.clearAuthorizationToken(
      accessToken: token,
    );
  }

  Future<void> signOut() async {
    await _ready();
    await GoogleSignIn.instance.disconnect();
  }
}

/// What the sync screen tells the reader when Google sign-in did not
/// finish: closed by the reader, or failed with Google's reason.
@visibleForTesting
CloudConnectException cloudConnectError(GoogleSignInException e) {
  final cancelled = e.code == GoogleSignInExceptionCode.canceled;
  final why = e.description?.trim();
  return CloudConnectException(
    cancelled: cancelled,
    // Closing the picker is the reader's choice, not a failure: Google's
    // own text for it («[16] Cancelled by user.») is not shown. A failed
    // reauth comes with the same code, and keeps its reason.
    detail: why != null && why.isNotEmpty && !_closedByReader(why)
        ? why
        : (cancelled ? null : e.code.name),
  );
}

bool _closedByReader(String why) =>
    why.toLowerCase().contains('cancelled by user') ||
    why.toLowerCase().contains('canceled by user');
