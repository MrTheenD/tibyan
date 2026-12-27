import 'dart:async';

import 'package:http/http.dart' as http;

/// Tibyan's own server: the site, its API, `/win/`, `/downloads/`,
/// `/timing/`, and the name every `/mirror/` file goes by in the code. A
/// `/mirror/` file is fetched from [filesHost] first ([mirrorUrls]).
const primaryServerHost = 'altibyan.app';

/// The file storage (Cloudflare R2): the same `/mirror/` paths as the
/// server and nothing else. A new file may reach it late.
const filesHost = 'files.altibyan.app';

/// The old host, kept as an automatic fallback for both: it serves every
/// path itself, also while the other two are down.
const fallbackServerHost = 'tibyan.ahmedhelal.dev';

/// The base every Tibyan download and update URL is built on.
const serverBase = 'https://$primaryServerHost';

/// How long a host may take to begin its answer before the next is tried.
const hostTimeout = Duration(seconds: 10);

/// [url] with the host swapped to [fallbackServerHost] when it points at
/// [primaryServerHost]; null otherwise.
Uri? fallbackUrl(Uri url) => url.host == primaryServerHost
    ? url.replace(host: fallbackServerHost)
    : null;

/// Whether [url] is on either of Tibyan's hosts (not the file storage).
bool isServerUrl(Uri url) =>
    url.host == primaryServerHost || url.host == fallbackServerHost;

/// Whether [url] is one of our `/mirror/` files, on any of our hosts.
bool isMirrorUrl(Uri url) =>
    url.scheme == 'https' &&
    (isServerUrl(url) || url.host == filesHost) &&
    url.path.startsWith('/mirror/');

/// The few `/mirror/` files that are written again in place under the same
/// name. The storage may hold yesterday's, so the server is asked first;
/// every other file is named by its version or checked by its SHA-256.
const _rewritten = {'SHA256SUMS', 'manifest.json', 'credits.json'};

/// Where a `/mirror/` file is fetched from, in order: the file storage,
/// then the old host. Any other [url] is returned alone, unchanged.
List<Uri> mirrorUrls(Uri url) {
  if (!isMirrorUrl(url)) return [url];
  final files = url.replace(host: filesHost);
  final server = url.replace(host: fallbackServerHost);
  return _rewritten.contains(url.pathSegments.last)
      ? [server, files]
      : [files, server];
}

/// The name of a `/mirror/` file of any of our hosts, for a [FallbackClient]
/// to fetch it from the first that has it. Any other [url] is unchanged.
Uri mirrorName(Uri url) =>
    isMirrorUrl(url) ? url.replace(host: primaryServerHost) : url;

/// A GET of [url], from the next of our hosts when one fails.
Future<http.Response> serverGet(Uri url) async {
  final client = FallbackClient();
  try {
    return await client.get(mirrorName(url));
  } finally {
    client.close();
  }
}

/// [mirrorUrls] of each of [urls] in turn, each address once.
List<String> downloadSources(Iterable<String> urls) =>
    {for (final u in urls) ...mirrorUrls(Uri.parse(u)).map((u) => '$u')}
        .toList();

/// The address to try after [url] failed, when it is one of our `/mirror/`
/// files; null when there is none left. A download queued by an older
/// version (from [primaryServerHost]) goes on to the old host.
String? nextMirrorUrl(String url) {
  final uri = Uri.parse(url);
  if (!isMirrorUrl(uri)) return null;
  final urls = mirrorUrls(uri);
  final at = urls.indexOf(uri);
  if (at < 0) return '${uri.replace(host: fallbackServerHost)}';
  return at + 1 < urls.length ? '${urls[at + 1]}' : null;
}

/// Sends [request]; throws a [TimeoutException] when the answer has not
/// begun within [timeout] (its body is then never read).
Future<http.StreamedResponse> sendWithin(
  http.Client client,
  http.BaseRequest request, [
  Duration timeout = hostTimeout,
]) {
  final sent = client.send(request);
  return sent.timeout(
    timeout,
    onTimeout: () {
      unawaited(
        sent.then<void>(
          (late) => late.stream.listen(null, onError: (_) {}).cancel(),
          onError: (_) {},
        ),
      );
      throw TimeoutException('No answer from ${request.url.host}', timeout);
    },
  );
}

/// An HTTP client that asks the next of Tibyan's hosts when one fails.
///
/// A `/mirror/` file of [primaryServerHost] is asked from each of
/// [mirrorUrls]: the next when a host throws, is silent for [hostTimeout],
/// or answers 5xx, 403 or 404 (the storage may not have it yet). Any other
/// path of [primaryServerHost] is retried on [fallbackServerHost] when the
/// first try throws or answers 5xx. Requests to any other host pass through
/// once, unchanged. Only plain [http.Request]s can be retried (their body is
/// copied); other request kinds are sent once.
class FallbackClient extends http.BaseClient {
  FallbackClient([http.Client? inner, this.timeout = hostTimeout])
    : _inner = inner ?? http.Client();

  final http.Client _inner;
  final Duration timeout;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final alt = fallbackUrl(request.url);
    if (alt == null || request is! http.Request) return _inner.send(request);
    final mirror = isMirrorUrl(request.url);
    final urls = mirror ? mirrorUrls(request.url) : [request.url, alt];
    // Copied before the first is sent: sending closes a request.
    final tries = [for (final url in urls) _copy(request, url)];
    try {
      final response = mirror
          ? await sendWithin(_inner, tries.first, timeout)
          : await _inner.send(tries.first);
      final code = response.statusCode;
      if (code < 500 && !(mirror && (code == 403 || code == 404))) {
        return response;
      }
      // Drain the failed body so the connection is freed.
      await response.stream.drain<void>().catchError((_) {});
    } on Exception {
      // Fall through to the next host.
    }
    return _inner.send(tries.last);
  }

  static http.Request _copy(http.Request r, Uri url) =>
      http.Request(r.method, url)
        ..headers.addAll(r.headers)
        ..followRedirects = r.followRedirects
        ..maxRedirects = r.maxRedirects
        ..persistentConnection = r.persistentConnection
        ..bodyBytes = r.bodyBytes;

  @override
  void close() => _inner.close();
}
