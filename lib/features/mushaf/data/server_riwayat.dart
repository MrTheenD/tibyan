import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart' hide Hash;
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import '../../../core/net/server.dart';
import '../../../core/settings/app_settings.dart';
import 'page_pack.dart';

/// The riwayat that come after a release, from a signed list on our server
/// (docs/RIWAYAT_LIST.md): the app declares them
/// ([MushafEditionPages.fromServer]) but shows one only when the verified
/// list offers it or its pack is on the device.

/// The public half (base64, 32 bytes) of the Ed25519 key the list is signed
/// with. While it is empty no list is asked for or accepted. The private
/// half is never in the repository.
const riwayaListPublicKey = '6MDOjTgf+ZgFFfQYmZRFpEToSW9tCwYeqGC1E/irWjI=';

/// The list's address; its signature is beside it, with `.sig` added.
const riwayaListPath = '/mirror/packs/riwayat-v1.json';

/// What a riwaya's pack may ask of the app: 1 = pages, `riwaya.json` with
/// its `quarters`, `words.json`, and `ink_fixes.json` and `ink_cues.json` if
/// it needs them.
const riwayaPackSchema = 1;

/// One riwaya the server offers, or one found on the device.
class ServerRiwaya {
  const ServerRiwaya({
    required this.edition,
    required this.version,
    required this.spec,
    this.noteAr = '',
    this.noteEn = '',
  });

  final MushafEdition edition;
  final int version;
  final PagePackSpec spec;

  /// A line about this mushaf's source, shown under its name; may be empty.
  final String noteAr;
  final String noteEn;

  String note({required bool arabic}) => arabic ? noteAr : noteEn;
}

/// A verified list, read strictly: any malformed field refuses it whole.
class RiwayaList {
  const RiwayaList(this.serial, this.riwayat);

  /// Goes up with every list published: an older one is never taken back.
  final int serial;
  final Map<MushafEdition, ServerRiwaya> riwayat;

  static const kind = 'tibyan-riwayat';
  static const format = 1;
  static const _maxPackBytes = 500 * 1000 * 1000;

  static final _id = RegExp(r'^[a-z]{2,20}$');
  static final _sha256 = RegExp(r'^[0-9a-f]{64}$');

  static RiwayaList parse(String text) {
    final d = _map(jsonDecode(text), 'list');
    if (d['kind'] != kind) throw const FormatException('Not a riwayat list');
    if (_int(d, 'format', 1, 1 << 30) != format) {
      throw const FormatException('A list newer than this app');
    }
    final serial = _int(d, 'serial', 1, 1 << 52);
    final all = d['riwayat'];
    if (all is! List) throw const FormatException('riwayat');
    final ids = <String>{};
    final out = <MushafEdition, ServerRiwaya>{};
    for (final raw in all) {
      final r = _map(raw, 'riwaya');
      final id = r['id'];
      if (id is! String || !_id.hasMatch(id) || !ids.add(id)) {
        throw FormatException('id: $id');
      }
      final offered = _riwaya(id, r);
      final edition = MushafEdition.values.asNameMap()[id];
      // One built into the app keeps what the app knows of it; one this
      // version has no name for waits for an app update.
      if (edition == null || !edition.fromServer) continue;
      out[edition] = ServerRiwaya(
        edition: edition,
        version: offered.version,
        spec: offered.spec,
        noteAr: offered.noteAr,
        noteEn: offered.noteEn,
      );
    }
    return RiwayaList(serial, out);
  }

  static ({int version, PagePackSpec spec, String noteAr, String noteEn})
  _riwaya(String id, Map<String, dynamic> r) {
    final version = _int(r, 'version', 1, 999);
    if (_int(r, 'schema', 1, 1 << 30) > riwayaPackSchema) {
      throw FormatException('$id: a pack newer than this app');
    }
    final pack = 'pages-$id-v$version';
    final update = r['update'] == null ? null : _map(r['update'], 'update');
    PagePackSpec? updateSpec;
    if (update != null) {
      final from = _int(update, 'from', 1, version - 1);
      updateSpec = _spec(
        update,
        'pages-$id-v$from-to-v$version',
        PackFormat.update,
        updatesFrom: 'pages-$id-v$from',
        updatesTo: pack,
      );
    }
    final note = r['note'] == null ? null : _map(r['note'], 'note');
    return (
      version: version,
      noteAr: note == null ? '' : _note(note, 'ar'),
      noteEn: note == null ? '' : _note(note, 'en'),
      spec: _spec(
        r,
        pack,
        PackFormat.svgXz,
        update: updateSpec,
        replaces: [for (var v = 1; v < version; v++) 'pages-$id-v$v'],
      ),
    );
  }

  static PagePackSpec _spec(
    Map<String, dynamic> d,
    String id,
    PackFormat format, {
    List<String> replaces = const [],
    PagePackSpec? update,
    String? updatesFrom,
    String? updatesTo,
  }) {
    final path = '/mirror/packs/$id.zip';
    final url = d['url'];
    if (url is! String) throw FormatException('$id: url');
    final uri = Uri.parse(url);
    // Exactly one of our addresses: nothing hidden before or after it.
    if (!isMirrorUrl(uri) || url != 'https://${uri.host}$path') {
      throw FormatException('$id: url $url');
    }
    final sha = d['sha256'];
    if (sha is! String || !_sha256.hasMatch(sha)) {
      throw FormatException('$id: sha256');
    }
    return PagePackSpec(
      id: id,
      // Fetched from each of our hosts in turn, whichever is named.
      url: url,
      sha256: sha,
      bytes: _int(d, 'bytes', 1, _maxPackBytes),
      format: format,
      replaces: replaces,
      update: update,
      updatesFrom: updatesFrom,
      updatesTo: updatesTo,
    );
  }

  static Map<String, dynamic> _map(Object? v, String what) =>
      v is Map<String, dynamic> ? v : throw FormatException(what);

  static int _int(Map<String, dynamic> d, String key, int min, int max) {
    final v = d[key];
    if (v is! int || v < min || v > max) throw FormatException('$key: $v');
    return v;
  }

  static String _note(Map<String, dynamic> d, String language) {
    final v = d[language];
    if (v is! String || v.length > 300) throw FormatException('note $language');
    return v;
  }
}

/// The riwayat of the last good list, and those on the device.
abstract final class ServerRiwayat {
  /// Where packs are installed, so a riwaya on the device is known offline
  /// and after it leaves the list.
  static Directory? root;

  static RiwayaList? _list;
  static final _known = <String, PagePackSpec>{};
  static final _onDisk = <String, ServerRiwaya>{};

  static RiwayaList? get list => _list;

  static set list(RiwayaList? list) {
    _list = list;
    for (final r in list?.riwayat.values ?? const <ServerRiwaya>[]) {
      for (final s in [r.spec, ?r.spec.update]) {
        _known[s.id] = s;
      }
    }
  }

  /// Every pack a list offered since the app started: a download begun
  /// before the list changed is still installed.
  static Iterable<PagePackSpec> get packs => _known.values;

  /// The pack [edition] is read or downloaded from; null when it is neither
  /// offered nor on the device. A version on the device stays in use until
  /// the list offers it an update.
  static ServerRiwaya? of(MushafEdition edition) {
    if (!edition.fromServer) return null;
    final listed = _list?.riwayat[edition];
    final root = ServerRiwayat.root;
    if (root == null) return listed;
    if (listed != null &&
        PagePackInstaller(root: root, spec: listed.spec).isInstalled) {
      return listed;
    }
    return _installed(root, edition) ?? listed;
  }

  static ServerRiwaya? _installed(Directory root, MushafEdition edition) {
    if (!root.existsSync()) return null;
    final name = RegExp('^pages-${edition.name}-v([0-9]{1,3})\$');
    var version = 0;
    for (final d in root.listSync(followLinks: false)) {
      final v = int.parse(name.firstMatch(p.basename(d.path))?.group(1) ?? '0');
      if (v > version && File(p.join(d.path, '.installed')).existsSync()) {
        version = v;
      }
    }
    if (version == 0) return null;
    final dir = Directory(p.join(root.path, 'pages-${edition.name}-v$version'));
    return _onDisk[dir.path] ??= _read(dir, edition, version);
  }

  static ServerRiwaya _read(Directory dir, MushafEdition edition, int version) {
    var bytes = 0;
    for (final f in dir.listSync(followLinks: false)) {
      if (f is File) bytes += f.lengthSync();
    }
    Object? manifest;
    try {
      manifest = jsonDecode(
        File(p.join(dir.path, 'manifest.json')).readAsStringSync(),
      );
    } on Exception {
      // Its note is not shown; the pages do not need it.
    }
    String note(String key) => switch (manifest) {
      {'note': final Map<String, dynamic> n} when n[key] is String =>
        n[key] as String,
      _ => '',
    };
    return ServerRiwaya(
      edition: edition,
      version: version,
      noteAr: note('ar'),
      noteEn: note('en'),
      // Never downloaded from this: the list is where its address is.
      spec: PagePackSpec(
        id: p.basename(dir.path),
        url: '',
        sha256: '',
        bytes: bytes,
        format: PackFormat.svgXz,
      ),
    );
  }

  /// Forgets everything (tests).
  static void reset() {
    root = null;
    _list = null;
    _known.clear();
    _onDisk.clear();
  }
}

/// Fetches the signed list: at most once a day, two plain GETs from our own
/// server that say nothing of the reader. Anything wrong with it (its
/// signature, a field, its age) leaves the last good list in place; offline,
/// or without a list, the app has its built-in editions.
class RiwayaListService {
  RiwayaListService({
    required Directory directory,
    http.Client? client,
    this.onChanged,
    this.publicKey = riwayaListPublicKey,
    DateTime Function()? now,
    this.timeout = const Duration(seconds: 8),
    this.interval = const Duration(hours: 24),
  }) : _dir = directory,
       _client = client ?? http.Client(),
       _now = now ?? DateTime.now;

  final Directory _dir;
  final http.Client _client;
  final DateTime Function() _now;
  final Duration timeout;
  final Duration interval;
  final String publicKey;

  /// After [ServerRiwayat.list] changed.
  final void Function()? onChanged;

  Future<bool>? _refreshing;

  static const maxBytes = 64 * 1024;

  /// The last good list: its signature on the first line, then the list as
  /// it came.
  File get _cache => File(p.join(_dir.path, 'riwayat-v1.signed'));
  File get _stamp => File(p.join(_dir.path, 'checked_at'));

  /// Applies the last good list, its signature checked again. Never throws.
  Future<bool> loadCached() async {
    try {
      if (publicKey.isEmpty || !_cache.existsSync()) return false;
      final bytes = await _cache.readAsBytes();
      final end = bytes.indexOf(0x0a);
      final list = await _verified(
        Uint8List.sublistView(bytes, end + 1),
        ascii.decode(bytes.sublist(0, end)),
      );
      _apply(list);
      return true;
    } on Object {
      return false;
    }
  }

  /// Asks the server when the last answer is older than [interval] (or
  /// [force]). Returns whether a newer list was applied. Never throws.
  Future<bool> refresh({bool force = false}) =>
      _refreshing ??= _refresh(force).whenComplete(() => _refreshing = null);

  Future<bool> _refresh(bool force) async {
    if (publicKey.isEmpty) return false;
    try {
      if (!force && _stamp.existsSync()) {
        final last = DateTime.tryParse(await _stamp.readAsString());
        if (last != null && _now().difference(last).abs() < interval) {
          return false;
        }
      }
      for (final host in const [primaryServerHost, fallbackServerHost]) {
        final got = await _fetch('https://$host$riwayaListPath');
        if (got == null) continue;
        final (list, bytes, signature) = got;
        await _dir.create(recursive: true);
        final held = ServerRiwayat.list?.serial ?? 0;
        if (list.serial > held) {
          final tmp = File('${_cache.path}.tmp');
          await tmp.writeAsBytes([
            ...ascii.encode('$signature\n'),
            ...bytes,
          ], flush: true);
          await tmp.rename(_cache.path);
          _apply(list);
        }
        // Only a good answer counts: a failure is tried again next time.
        await _stamp.writeAsString(_now().toUtc().toIso8601String());
        return list.serial > held;
      }
    } on Object {
      // The last good list stays.
    }
    return false;
  }

  Future<(RiwayaList, Uint8List, String)?> _fetch(String url) async {
    try {
      final bytes = await _get(url);
      final signature = ascii.decode(await _get('$url.sig')).trim();
      return (await _verified(bytes, signature), bytes, signature);
    } on Object {
      return null;
    }
  }

  Future<Uint8List> _get(String url) async {
    final response = await _client
        .send(http.Request('GET', Uri.parse(url)))
        .timeout(timeout);
    if (response.statusCode != 200) {
      throw HttpException('HTTP ${response.statusCode}');
    }
    final out = BytesBuilder(copy: false);
    await for (final chunk in response.stream.timeout(timeout)) {
      out.add(chunk);
      if (out.length > maxBytes) throw const FormatException('Too large');
    }
    return out.takeBytes();
  }

  /// The list in [bytes], read only once its [signature] is ours.
  Future<RiwayaList> _verified(Uint8List bytes, String signature) async {
    final good = await Ed25519().verify(
      bytes,
      signature: Signature(
        base64.decode(signature),
        publicKey: SimplePublicKey(
          base64.decode(publicKey),
          type: KeyPairType.ed25519,
        ),
      ),
    );
    if (!good) throw const FormatException('Wrong signature');
    return RiwayaList.parse(utf8.decode(bytes));
  }

  void _apply(RiwayaList list) {
    ServerRiwayat.list = list;
    onChanged?.call();
  }
}
