import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import '../../../core/settings/app_settings.dart';
import '../../../core/net/server.dart';
import 'server_riwayat.dart';

/// How a pack's zip is laid out.
enum PackFormat {
  /// Our pack: `NNN.svg.xz` pages and a manifest with per-page SHA-256.
  svgXz,

  /// quran.com's `images_1024.zip`: `width_1024/pageNNN.png` and
  /// `databases/ayahinfo_1024.db` (glyph boxes).
  pngQuranCom,

  /// The Shamarly page images as archived: `001.png` … `522.png` at the
  /// zip root. Their geometry is in content.db.
  pngShamarly,

  /// The search-by-meaning pack (tools/build_semantic_pack.py): the text
  /// encoder, its vocabulary and the verse vectors, with a manifest
  /// listing each file's SHA-256.
  semantic,

  /// A reviewed book pack (tools/export_pack.py): one SQLite file, not a
  /// zip, installed as [bookPackFile].
  book,

  /// The few files a pack changed since its last version
  /// ([PagePackSpec.updatesFrom]), and the new version's manifest.
  update,
}

/// The file a reviewed book pack is installed as, in its pack folder.
const bookPackFile = 'book.db';

/// A downloadable set of mushaf pages.
class PagePackSpec {
  const PagePackSpec({
    required this.id,
    required this.url,
    required this.sha256,
    required this.bytes,
    required this.format,
    this.fallbacks = const [],
    this.assetDir,
    this.replaces = const [],
    this.update,
    this.updatesFrom,
    this.updatesTo,
  });

  final String id;

  /// Older ids of this pack, removed (folder and partial download) once
  /// this one is installed.
  final List<String> replaces;

  /// The small download that turns the last version of this pack
  /// ([updatesFrom]) into this one. Until it lands the old version is read,
  /// so nobody loses his mushaf, or downloads all of it again.
  final PagePackSpec? update;

  /// Of an update: the installed pack it changes, and what it becomes.
  final String? updatesFrom;
  final String? updatesTo;

  /// Whether [id] names this pack, in this version or an older one.
  bool isNamed(String id) => id == this.id || replaces.contains(id);

  /// On Tibyan's mirror, by its name there ([sources] is where it is
  /// fetched from).
  final String url;

  /// The original sources, tried in order when the mirror fails (same
  /// bytes, same SHA-256).
  final List<String> fallbacks;

  /// Every address of this pack, in the order to try them: our hosts
  /// ([mirrorUrls]), then the original sources.
  List<String> get sources => downloadSources([url, ...fallbacks]);
  final String sha256;
  final int bytes;
  final PackFormat format;

  /// The asset folder the pack's files ship in, read where they are (never
  /// copied out); null for a pack that is only downloaded.
  final String? assetDir;

  /// New Madina edition (1441H), Hafs: 604 SVG pages, each xz-compressed.
  /// Built by tools/build_page_pack.py; on Tibyan's mirror and as a GitHub
  /// release. Its pages also ship inside the app, as they are in the zip
  /// ([assetDir]), so the mushaf opens offline right after install.
  static const madina1441 = PagePackSpec(
    assetDir: 'assets/pages/hafs-1441/',
    id: 'pages-hafs-1441-v1',
    url: '$serverBase/mirror/packs/pages-hafs-1441-v1.zip',
    sha256: '9013b4c47c96eb36b5c9b7ad2b25b43a5d09c939879d85f8976147fce9d4580e',
    bytes: 65649525,
    format: PackFormat.svgXz,
    fallbacks: [
      'https://github.com/helalrules7/tibyan/releases/download/pages-hafs-1441-v1/pages-hafs-1441-v1.zip',
    ],
  );

  /// Old Madina edition (1405H), Hafs: 604 PNG pages and glyph boxes,
  /// from Tibyan's mirror, with quran.com as the fallback.
  static const madina1405 = PagePackSpec(
    id: 'pages-hafs-1405-qurancom-1024',
    url: '$serverBase/mirror/packs/pages-hafs-1405-qurancom-1024.zip',
    sha256: '401b432deb2c7415818116d9b36db34c31e405f652b0206926da851943286b85',
    bytes: 63441877,
    format: PackFormat.pngQuranCom,
    fallbacks: ['https://files.quran.app/hafs/madani/zips/images_1024.zip'],
  );

  /// Shamarly (Egyptian) edition, Hafs: 522 PNG pages (886 x 1377) from
  /// archive.org (details/shamerly), stored unchanged in one zip on
  /// Tibyan's mirror.
  static const shamarly = PagePackSpec(
    id: 'pages-hafs-shamarly-v1',
    url: '$serverBase/mirror/sources/shamarly/shamarly-pages-archive-org.zip',
    sha256: '03199bf95590458df94670d6d1ba5f17e56ec72413df51dd30087aa5beaa712d',
    bytes: 214988080,
    format: PackFormat.pngShamarly,
    // No fallback: archive.org serves the pages one by one, never as this
    // zip, so no other source has the same bytes and SHA-256.
    fallbacks: [],
  );

  /// The KFGQPC Madina mushaf of a riwaya other than Hafs: its 604 SVG
  /// pages (quran-ws, the Complex's artwork unchanged), the riwaya's
  /// verses, verse map and page geometry (`riwaya.json.xz`) and its KFGQPC
  /// font. Built by tools/build_riwaya_packs.py; on Tibyan's mirror only
  /// (no other host serves these bytes).
  ///
  /// v3: every letter and mark is given to its own line. v4: the word boxes
  /// measured again from the pages' ink. Only `riwaya.json.xz` and
  /// `words.json.xz` differ from v2, so v2 becomes v4 with a small update
  /// ([updateSha256], [updateBytes]). No released app read v3: a phone that
  /// has it from a test build downloads v4 whole. Al-Susi begins with v3.
  static PagePackSpec _riwaya(
    String riwaya,
    String sha256,
    int bytes, {
    int version = 4,
    String? updateSha256,
    int updateBytes = 0,
  }) => PagePackSpec(
    id: 'pages-$riwaya-v$version',
    url: '$serverBase/mirror/packs/pages-$riwaya-v$version.zip',
    sha256: sha256,
    bytes: bytes,
    format: PackFormat.svgXz,
    // Older versions go away by themselves once this one lands.
    replaces: updateSha256 == null
        ? const []
        : [for (var v = 1; v < version; v++) 'pages-$riwaya-v$v'],
    update: updateSha256 == null
        ? null
        : PagePackSpec(
            id: 'pages-$riwaya-v2-to-v$version',
            url: '$serverBase/mirror/packs/pages-$riwaya-v2-to-v$version.zip',
            sha256: updateSha256,
            bytes: updateBytes,
            format: PackFormat.update,
            updatesFrom: 'pages-$riwaya-v2',
            updatesTo: 'pages-$riwaya-v$version',
            replaces: ['pages-$riwaya-v1'],
          ),
  );

  static final warsh = _riwaya(
    'warsh',
    '36511b42615b57da5ff8982be755e77f9f6202df8c424dc7ca450e493089539d',
    79852234,
    updateSha256:
        'e7b50c02e6449684d7a1f84534ea8f867fddd3e7e5595117a00d3f662989d999',
    updateBytes: 2358394,
  );
  static final qalun = _riwaya(
    'qalun',
    '1516de66d054122d7bf429b3e9d9be5684c89607be333c23e93ca363bc53898e',
    83990238,
    updateSha256:
        'd62f6fc06a18987ce34faa45d768c919494a0fc89631aec4dc09bf8c0becec3f',
    updateBytes: 2479780,
  );
  static final douri = _riwaya(
    'douri',
    'eb80ce9a44efe6ac5892e2d965d482f7acda5d8e785c4f3bc7eb7fbc64e7e971',
    71156769,
    updateSha256:
        'd46e79f3c7973e3acf55148a545b47549b6fbd5e3c72953a173f31af809aa57d',
    updateBytes: 1894385,
  );

  /// Al-Susi: outlines traced from the Complex's own PDF of the print
  /// (tools/trace_print_pages.py), which holds pictures and no vectors.
  static final sousi = _riwaya(
    'sousi',
    '5e1512182bf4b32e8973df66efbb3566e19a46bed98bcfcd8c2a63d10f9bbe6e',
    87569721,
    version: 3,
  );
  static final shubah = _riwaya(
    'shubah',
    'f9ad74320ef72bc8fa5cf8368a8920a7d46a1f1cde5a934b759c05642f5bb009',
    73237090,
    updateSha256:
        'e54f53298d4edd99137bc52fa55d497b17daa8dbd8a33ab206569ec544d99a01',
    updateBytes: 1851370,
  );

  /// Search by meaning (optional): multilingual-e5-small (MIT) as int8
  /// weights run in Dart, and one vector per verse of each meaning text in
  /// content.db. Built by tools/build_semantic_pack.py; on Tibyan's mirror.
  static const semantic = PagePackSpec(
    id: 'semantic-e5-small-v1',
    url: '$serverBase/mirror/packs/semantic-e5-small-v1.zip',
    sha256: '841c6f5accea68d111513da400fb83138be06b41275abebe8d4c29baabc19f34',
    bytes: 134489900,
    format: PackFormat.semantic,
  );

  /// Every pack the app can download. The riwaya packs must be here: the
  /// background downloader drops progress and never installs a finished
  /// download whose id is missing from this list.
  static List<PagePackSpec> get all => [..._builtIn, ...ServerRiwayat.packs];

  static final _builtIn = [
    madina1441,
    madina1405,
    shamarly,
    warsh,
    qalun,
    douri,
    sousi,
    shubah,
    semantic,
    for (final r in [warsh, qalun, douri, sousi, shubah]) ?r.update,
  ];

  /// The pack of [edition]. One of the server's that is neither offered nor
  /// on the device has a name only: nothing shows it or downloads it.
  static PagePackSpec of(MushafEdition edition) => switch (edition) {
    MushafEdition.madina1441 => madina1441,
    MushafEdition.madina1405 => madina1405,
    MushafEdition.shamarly => shamarly,
    MushafEdition.warsh => warsh,
    MushafEdition.qalun => qalun,
    MushafEdition.douri => douri,
    MushafEdition.sousi => sousi,
    MushafEdition.shubah => shubah,
    MushafEdition.bazzi ||
    MushafEdition.qunbul ||
    MushafEdition.khalaf ||
    MushafEdition.hisham =>
      ServerRiwayat.of(edition)?.spec ??
          PagePackSpec(
            id: 'pages-${edition.name}',
            url: '',
            sha256: '',
            bytes: 0,
            format: PackFormat.svgXz,
          ),
  };
}

enum PackPhase { idle, downloading, verifying, installing, installed, failed }

class PackProgress {
  const PackProgress(
    this.phase, {
    this.received = 0,
    this.total = 0,
    this.error,
    this.queued = false,
  });

  final PackPhase phase;
  final int received;
  final int total;
  final String? error;
  final bool queued;

  double get fraction => total == 0 ? 0 : received / total;
}

/// The downloaded file is not the pack: its SHA-256 differs.
class DamagedDownload extends FormatException {
  const DamagedDownload() : super('The download is damaged. Please try again.');
}

/// Downloads, verifies and installs a page pack under `root/<pack id>/`.
/// Downloads resume from where they stopped (HTTP Range). Nothing is
/// installed unless the whole file matches its SHA-256 and every page
/// matches the SHA-256 in the pack's manifest.
class PagePackInstaller {
  PagePackInstaller({
    required this.root,
    required this.spec,
    http.Client? client,
  }) : _client = client ?? FallbackClient();

  final Directory root;
  final PagePackSpec spec;
  final http.Client _client;
  bool _cancelled = false;

  /// Where this version is installed.
  Directory get _own => Directory(p.join(root.path, spec.updatesTo ?? spec.id));

  /// The pack's folder: this version's, or the last version's while its
  /// update has not landed ([PagePackSpec.update]).
  Directory get dir => needsUpdate ? _old! : _own;

  /// The version an update starts from.
  Directory? get _old => switch (spec.updatesFrom ?? spec.update?.updatesFrom) {
    final from? => Directory(p.join(root.path, from)),
    null => null,
  };

  File get _part => File(p.join(root.path, '${spec.id}.zip.part'));
  File get _done => File(p.join(_own.path, '.installed'));

  /// Whether the last version is on the device and this one is not: its
  /// pages are read as they are until the small update lands.
  bool get needsUpdate {
    final old = _old;
    return old != null &&
        !_done.existsSync() &&
        File(p.join(old.path, '.installed')).existsSync();
  }

  /// A pack that ships inside the app is always installed.
  bool get isInstalled =>
      spec.assetDir != null ||
      _done.existsSync() ||
      (spec.update != null && needsUpdate);

  /// Whether the reader may delete this pack: downloaded, not shipped
  /// with the app.
  bool get deletable => spec.assetDir == null && isInstalled;

  /// Deletes the installed pages and any partial download, so the pack is
  /// «available to download» again. A pack shipped with the app stays.
  void uninstall() {
    if (spec.assetDir != null) return;
    if (_own.existsSync()) _own.deleteSync(recursive: true);
    if (_part.existsSync()) _part.deleteSync();
    removeReplaced();
  }

  /// Stops the current download; the partial file is kept for resuming.
  void pause() => _cancelled = true;

  Stream<PackProgress> install() async* {
    _cancelled = false;
    if (isInstalled) {
      yield const PackProgress(PackPhase.installed);
      return;
    }
    root.createSync(recursive: true);
    try {
      var received = _part.existsSync() ? _part.lengthSync() : 0;
      if (received < spec.bytes) {
        // Tibyan's mirror first, then each original source, until one
        // answers.
        http.StreamedResponse? response;
        Object? lastError;
        final sources = spec.sources;
        for (final url in sources) {
          try {
            final request = http.Request('GET', Uri.parse(url));
            if (received > 0) request.headers['Range'] = 'bytes=$received-';
            final r = url == sources.last
                ? await _client.send(request)
                : await sendWithin(_client, request);
            if (r.statusCode == 200 || r.statusCode == 206) {
              response = r;
              break;
            }
            lastError = HttpException('HTTP ${r.statusCode}');
          } on Exception catch (e) {
            lastError = e;
          }
        }
        if (response == null) {
          throw lastError ?? const HttpException('No source');
        }
        if (response.statusCode == 200) {
          received = 0; // server ignored Range: start over
        }
        final sink = _part.openWrite(
          mode: received == 0 ? FileMode.write : FileMode.append,
        );
        try {
          await for (final chunk in response.stream) {
            if (_cancelled) break;
            sink.add(chunk);
            received += chunk.length;
            yield PackProgress(
              PackPhase.downloading,
              received: received,
              total: spec.bytes,
            );
          }
        } finally {
          await sink.close();
        }
        if (_cancelled) {
          yield PackProgress(
            PackPhase.idle,
            received: received,
            total: spec.bytes,
          );
          return;
        }
      }

      yield PackProgress(
        PackPhase.verifying,
        received: received,
        total: spec.bytes,
      );
      await installFrom(_part);
      yield PackProgress(
        PackPhase.installed,
        received: spec.bytes,
        total: spec.bytes,
      );
    } catch (e) {
      yield PackProgress(PackPhase.failed, error: e.toString());
    }
  }

  /// Checks a downloaded zip against the pack's SHA-256, then installs its
  /// pages. The zip is deleted either way. Throws when it is damaged.
  Future<void> installFrom(File zip) async {
    final path = zip.path;
    // Hash in chunks so a 200 MB file never sits in memory at once.
    final digest = (await sha256.bind(File(path).openRead()).first).toString();
    if (digest != spec.sha256) {
      zip.deleteSync();
      throw const DamagedDownload();
    }
    final target = _own.path;
    final old = _old?.path;
    final format = spec.format;
    await Isolate.run(
      () => switch (format) {
        PackFormat.svgXz => _extractAndVerify(path, target),
        PackFormat.pngQuranCom => _extractQuranCom(path, target),
        PackFormat.pngShamarly => _extractShamarly(path, target),
        PackFormat.semantic => _extractSemantic(path, target),
        PackFormat.book => _installBook(path, target),
        PackFormat.update => _applyUpdate(path, old!, target),
      },
    );
    _done.writeAsStringSync(DateTime.now().toIso8601String());
    zip.deleteSync();
    removeReplaced();
  }

  /// Deletes the older versions of this pack ([PagePackSpec.replaces]).
  void removeReplaced() {
    for (final old in spec.replaces) {
      final d = Directory(p.join(root.path, old));
      if (d.existsSync()) d.deleteSync(recursive: true);
      final part = File(p.join(root.path, '$old.zip.part'));
      if (part.existsSync()) part.deleteSync();
    }
  }

  static void _extractAndVerify(String zipPath, String targetDir) {
    // Stream from disk: pages are read one at a time, not the whole zip.
    final input = InputFileStream(zipPath);
    final archive = ZipDecoder().decodeStream(input);
    final manifestFile = archive.findFile('manifest.json');
    if (manifestFile == null) throw const FormatException('Missing manifest');
    final manifest =
        jsonDecode(utf8.decode(manifestFile.content)) as Map<String, dynamic>;
    final expected = {
      for (final f in manifest['files'] as List)
        (f as Map)['file'] as String: f['xz_sha256'] as String,
    };
    Directory(targetDir).createSync(recursive: true);
    for (final entry in archive.files) {
      if (!entry.isFile) continue;
      final bytes = entry.content;
      if (entry.name != 'manifest.json' &&
          sha256.convert(bytes).toString() != expected[entry.name]) {
        throw FormatException('Page file damaged: ${entry.name}');
      }
      File(p.join(targetDir, entry.name)).writeAsBytesSync(bytes, flush: true);
    }
    input.closeSync();
  }
}

/// Keeps the 604 page images and the glyph database. The whole zip was
/// already checked against its SHA-256.
void _extractQuranCom(String zipPath, String targetDir) {
  final input = InputFileStream(zipPath);
  final archive = ZipDecoder().decodeStream(input);
  final pageName = RegExp(r'^width_1024/page(\d{3})\.png$');
  Directory(targetDir).createSync(recursive: true);
  var pages = 0;
  var glyphs = false;
  for (final entry in archive.files) {
    if (!entry.isFile) continue;
    final m = pageName.firstMatch(entry.name);
    final String out;
    if (m != null) {
      out = 'p${m[1]}.png';
      pages++;
    } else if (entry.name == 'databases/ayahinfo_1024.db') {
      out = 'ayahinfo.db';
      glyphs = true;
    } else {
      continue;
    }
    File(p.join(targetDir, out)).writeAsBytesSync(entry.content, flush: true);
  }
  input.closeSync();
  if (pages != 604 || !glyphs) {
    throw const FormatException('The page pack is incomplete.');
  }
}

/// Keeps the 522 Shamarly page images as `NNN.png`. The whole zip was
/// already checked against its SHA-256.
void _extractShamarly(String zipPath, String targetDir) {
  final input = InputFileStream(zipPath);
  final archive = ZipDecoder().decodeStream(input);
  final pageName = RegExp(r'^(\d{3})\.png$');
  Directory(targetDir).createSync(recursive: true);
  final pages = <String>{};
  for (final entry in archive.files) {
    if (!entry.isFile || pageName.firstMatch(entry.name) == null) continue;
    File(p.join(targetDir, entry.name))
        .writeAsBytesSync(entry.content, flush: true);
    pages.add(entry.name);
  }
  input.closeSync();
  if (pages.length != shamarlyPageCount) {
    throw const FormatException('The page pack is incomplete.');
  }
}

/// Writes the search-by-meaning files one at a time, straight to disk, and
/// checks each against the manifest's SHA-256.
void _extractSemantic(String zipPath, String targetDir) {
  final input = InputFileStream(zipPath);
  final archive = ZipDecoder().decodeStream(input);
  final manifestFile = archive.findFile('manifest.json');
  if (manifestFile == null) throw const FormatException('Missing manifest');
  final manifest =
      jsonDecode(utf8.decode(manifestFile.content)) as Map<String, dynamic>;
  Directory(targetDir).createSync(recursive: true);
  for (final f in manifest['files'] as List) {
    final name = (f as Map)['file'] as String;
    final entry = archive.findFile(name);
    if (entry == null || name.contains('/') || name.contains('..')) {
      throw FormatException('Missing file: $name');
    }
    final out = p.join(targetDir, name);
    final sink = OutputFileStream(out);
    entry.writeContent(sink);
    sink.closeSync();
    if (_sha256File(out) != f['sha256']) {
      throw FormatException('File damaged: $name');
    }
  }
  File(p.join(targetDir, 'manifest.json'))
      .writeAsBytesSync(manifestFile.content, flush: true);
  input.closeSync();
}

/// Copies a book pack's SQLite file into its folder. The file was already
/// checked against its SHA-256.
void _installBook(String path, String targetDir) {
  Directory(targetDir).createSync(recursive: true);
  File(path).copySync(p.join(targetDir, bookPackFile));
}

/// Turns the pack in [oldDir] into the version the update at [zipPath]
/// holds, and names its folder [targetDir]. Every file is checked against
/// the new manifest first, so nothing changes when any is damaged. Each step
/// leaves a pack that can be read: a file takes its place whole, and the
/// folder is renamed last.
void _applyUpdate(String zipPath, String oldDir, String targetDir) {
  final input = InputFileStream(zipPath);
  final archive = ZipDecoder().decodeStream(input);
  final manifestFile = archive.findFile('manifest.json');
  if (manifestFile == null) throw const FormatException('Missing manifest');
  final manifest =
      jsonDecode(utf8.decode(manifestFile.content)) as Map<String, dynamic>;
  final changed = <String, Uint8List>{};
  for (final f in manifest['files'] as List) {
    final name = (f as Map)['file'] as String;
    final entry = archive.findFile(name);
    final String digest;
    if (entry != null) {
      final bytes = changed[name] = entry.content;
      digest = sha256.convert(bytes).toString();
    } else {
      digest = _sha256File(p.join(oldDir, name));
    }
    if (digest != f['xz_sha256']) {
      throw FormatException('Page file damaged: $name');
    }
  }
  changed['manifest.json'] = manifestFile.content;
  for (final MapEntry(key: name, value: bytes) in changed.entries) {
    final path = p.join(oldDir, name);
    File('$path.new')
      ..writeAsBytesSync(bytes, flush: true)
      ..renameSync(path);
  }
  input.closeSync();
  final target = Directory(targetDir);
  // Left by an install that did not finish.
  if (target.existsSync()) target.deleteSync(recursive: true);
  Directory(oldDir).renameSync(targetDir);
}

/// SHA-256 of a file, read in 1 MB pieces.
String _sha256File(String path) {
  final out = _DigestSink();
  final input = sha256.startChunkedConversion(out);
  final file = File(path).openSync();
  final buffer = Uint8List(1 << 20);
  for (
    var n = file.readIntoSync(buffer);
    n > 0;
    n = file.readIntoSync(buffer)
  ) {
    input.add(Uint8List.sublistView(buffer, 0, n));
  }
  file.closeSync();
  input.close();
  return out.digest.toString();
}

class _DigestSink implements Sink<Digest> {
  late Digest digest;

  @override
  void add(Digest data) => digest = data;

  @override
  void close() {}
}

/// Pages in the Shamarly pack (page 1 is the cover).
const shamarlyPageCount = 522;

/// Reads one installed page as SVG text. Decompression runs off the UI
/// thread; recent pages are kept in memory for fast page turns.
///
/// A pack that ships with the app is read from [assetDir] in [bundle],
/// never from [dir]: the bundled pages are not copied to disk.
class PageStore {
  PageStore(this.dir, {this.assetDir, this.bundle});

  final Directory dir;
  final String? assetDir;

  /// Where [assetDir] is read from (the app's assets by default).
  final AssetBundle? bundle;
  final _cache = <int, String>{};
  final _order = <int>[];

  /// Twelve pages: about 8 MB of text, and enough that turning back through
  /// a surah does not decompress again. The page's *picture* is not kept —
  /// that is the GPU's, and a caller disposes it — so a revisited page still
  /// compiles once more, which on a warm worker is 26 ms for 12 ms of it on
  /// the UI isolate.
  static const _capacity = 12;

  Future<String> svg(int page) async {
    final hit = _cache[page];
    if (hit != null) return hit;
    final name = '${page.toString().padLeft(3, '0')}.svg.xz';
    final path = p.join(dir.path, name);
    final asset = assetDir;
    final String text;
    if (asset != null) {
      final data = await (bundle ?? rootBundle).load('$asset$name');
      final bytes = Uint8List.sublistView(data);
      text = await Isolate.run(
        () => utf8.decode(XZDecoder().decodeBytes(bytes)),
      );
    } else {
      text = await Isolate.run(
        () =>
            utf8.decode(XZDecoder().decodeBytes(File(path).readAsBytesSync())),
      );
    }
    _cache[page] = text;
    _order.add(page);
    if (_order.length > _capacity) _cache.remove(_order.removeAt(0));
    return text;
  }
}
