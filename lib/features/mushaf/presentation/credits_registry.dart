import 'dart:convert';

import '../../../core/net/server.dart';
import 'credits_bundled.g.dart';

/// How a source is named in the interface in one language: title,
/// publisher, licence and credit line.
typedef SourceText = ({
  String title,
  String publisher,
  String license,
  String credit,
});

/// One source's wording in Arabic and English, its link, the version the
/// credit names when the caller has none, and an optional logo (a path on
/// our own mirror, under `logos/`, or an https URL on our own servers).
class CreditEntry {
  const CreditEntry({
    required this.ar,
    required this.en,
    this.url,
    this.editionVersion,
    this.logo,
  });

  final SourceText ar;
  final SourceText en;
  final String? url;
  final String? editionVersion;
  final String? logo;

  SourceText of(String languageCode) => languageCode == 'ar' ? ar : en;
}

/// The credits file: `{"version": N, "sources": {key: {ar, en, url?,
/// edition_version?, logo?}}}` (assets/config/credits.json).
class CreditsFile {
  const CreditsFile(this.version, this.sources);

  final int version;
  final Map<String, CreditEntry> sources;

  /// Parses and validates [text]. Throws [FormatException] when the file
  /// does not follow the schema; a single bad entry fails the whole file,
  /// so a half-broken download never reaches the interface.
  static CreditsFile parse(String text) {
    final root = jsonDecode(text);
    if (root is! Map<String, dynamic>) throw const FormatException('root');
    final version = root['version'];
    final sources = root['sources'];
    if (version is! int || version < 1) {
      throw const FormatException('version');
    }
    if (sources is! Map<String, dynamic> || sources.isEmpty) {
      throw const FormatException('sources');
    }
    return CreditsFile(version, {
      for (final e in sources.entries) e.key: _entry(e.key, e.value),
    });
  }

  static final _logoPath = RegExp(
    r'^logos/[a-z0-9][a-z0-9._-]*\.(png|webp|jpg)$',
  );

  /// Whether [logo] is a safe path on our mirror (no other hosts, no `..`).
  static bool isLogoPath(String logo) =>
      _logoPath.hasMatch(logo) && !logo.contains('..');

  /// The only hosts an absolute logo URL may point at (our own servers).
  /// Versions before 2.1.0 know the first two only, and refuse a whole
  /// credits file that names another.
  static const logoHosts = {primaryServerHost, fallbackServerHost, filesHost};

  static final _logoName = RegExp(r'^[a-z0-9][a-z0-9._-]*\.(png|webp|jpg)$');

  /// Whether [logo] is an https URL on one of [logoHosts] whose last path
  /// part is a plain image file name (no query, port, user or `..`).
  static bool isLogoUrl(String logo) {
    final uri = Uri.tryParse(logo);
    if (uri == null ||
        uri.scheme != 'https' ||
        !logoHosts.contains(uri.host) ||
        uri.hasPort ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        logo.contains('..') ||
        uri.pathSegments.isEmpty) {
      return false;
    }
    return _logoName.hasMatch(uri.pathSegments.last);
  }

  /// A logo the app may load: a mirror path or an allowed absolute URL.
  static bool isLogo(String logo) => isLogoPath(logo) || isLogoUrl(logo);

  static CreditEntry _entry(String key, Object? raw) {
    if (key.isEmpty || raw is! Map<String, dynamic>) {
      throw FormatException('entry $key');
    }
    String? optional(String field) {
      final v = raw[field];
      if (v == null || (v is String && v.isEmpty)) return null;
      if (v is! String) throw FormatException('$key.$field');
      return v;
    }

    final logo = optional('logo');
    if (logo != null && !isLogo(logo)) {
      throw FormatException('$key.logo');
    }
    return CreditEntry(
      ar: _text(key, raw['ar']),
      en: _text(key, raw['en']),
      url: optional('url'),
      editionVersion: optional('edition_version'),
      logo: logo,
    );
  }

  static SourceText _text(String key, Object? raw) {
    if (raw is! Map<String, dynamic>) throw FormatException('$key lang');
    String field(String name) {
      final v = raw[name];
      // A blank line is never accepted: it would erase a credit.
      if (v is! String || v.trim().isEmpty) {
        throw FormatException('$key.$name');
      }
      return v;
    }

    return (
      title: field('title'),
      publisher: field('publisher'),
      license: field('license'),
      credit: field('credit'),
    );
  }
}

/// The credits the interface reads: the bundled file, with the server's
/// newer entries laid over it (added or replaced, never removed).
abstract final class Credits {
  static final CreditsFile bundled = CreditsFile.parse(bundledCreditsJson);

  static Map<String, CreditEntry> _overlay = const {};
  static int _overlayVersion = 0;

  /// The version of the file in use (bundled or the overlay's).
  static int get version =>
      _overlayVersion > bundled.version ? _overlayVersion : bundled.version;

  /// Lays [file] over the bundled credits when its version is not older.
  /// Returns whether it was applied.
  static bool apply(CreditsFile file) {
    if (file.version < version) return false;
    _overlay = Map.unmodifiable(file.sources);
    _overlayVersion = file.version;
    return true;
  }

  /// Drops the overlay (tests).
  static void reset() {
    _overlay = const {};
    _overlayVersion = 0;
  }

  static CreditEntry? entry(String key) =>
      _overlay[key] ?? bundled.sources[key];

  static CreditEntry? remoteEntry(String key) => _overlay[key];

  static Iterable<String> get addedKeys =>
      _overlay.keys.where((key) => !bundled.sources.containsKey(key));

  static Iterable<String> get keys => {
    ...bundled.sources.keys,
    ..._overlay.keys,
  };
}

/// [template] with `{version}` and `{link}` filled in: « · الإصدار X» /
/// « · version X» and « · <link>», or nothing when unknown. A [version]
/// the line does not place is appended, unless the line already names it.
String resolveCredit(
  String template,
  String languageCode, {
  String? version,
  String? link,
}) {
  final ar = languageCode == 'ar';
  String versionPart(String v) => ar ? ' · الإصدار $v' : ' · version $v';
  var line = template;
  if (line.contains('{version}')) {
    line = line.replaceAll(
      '{version}',
      version == null ? '' : versionPart(version),
    );
  } else if (version != null && !line.contains(version)) {
    line = '$line${versionPart(version)}';
  }
  return line.replaceAll('{link}', link == null ? '' : ' · $link');
}
