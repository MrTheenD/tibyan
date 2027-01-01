import 'dart:async';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'windows_modules.dart';

/// Anonymous crash reports, sent to our own GlitchTip server
/// (errors.altibyan.app, Sentry-compatible).
///
/// Starts only when the user agreed (asked once, see [CrashConsent]) AND
/// the build carries a DSN (`--dart-define-from-file=~/.config/tibyan/
/// sentry.env`, which holds `SENTRY_DSN=...`; never committed).
///
/// No personal data: no user, no IP, no device name, no screenshots, no
/// view hierarchy, no request data, no tracing. Breadcrumbs keep only the
/// kind of step (navigation, app lifecycle), never URLs or payloads.
class CrashReporting {
  /// Where the user's choice is saved.
  static const optInKey = 'settings.crashReportsOptIn';

  static const _dsn = String.fromEnvironment('SENTRY_DSN');

  /// Where the build goes: `beta` (GitHub), `testflight`, `production`
  /// (App Store / Play), `huawei` (AppGallery). Set with `--dart-define=TIBYAN_CHANNEL=...`;
  /// release builds without it count as production.
  static const channel = String.fromEnvironment(
    'TIBYAN_CHANNEL',
    defaultValue: kReleaseMode ? 'production' : 'debug',
  );

  static bool _running = false;

  /// Windows has no crash reports of its own that we can read (the Store
  /// lists them as «Uncategorized»), so there the reporter does more: native
  /// crashes, the screens opened, errors in background isolates.
  static bool get _windows =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.windows;

  /// The same for every install: no way to tell users apart.
  @visibleForTesting
  static final anonymousUser = SentryUser(id: 'anonymous');

  static bool get isAvailable => _dsn.isNotEmpty;

  /// The reporter runs: the reader agreed and the build has a DSN.
  static bool get isRunning => _running;

  /// Pre-builds (TestFlight, GitHub beta) suggest «agree» in the consent
  /// sheet; the store build leaves both choices equal.
  static bool get isPrerelease =>
      channel != 'production' && channel != 'huawei';

  /// [apply] with the choice saved on the device, before the settings load.
  /// Never stops the app from starting.
  static Future<void> applySaved() async {
    if (!isAvailable) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await apply(optIn: prefs.getBool(optInKey) ?? false);
    } on Object catch (e) {
      debugLog('early start: $e');
    }
  }

  static Future<void> apply({required bool optIn}) async {
    if (!isAvailable) return;
    if (optIn && !_running) {
      final info = await PackageInfo.fromPlatform();
      // Where a native crash is written until the next start sends it. The
      // SDK's default is the working directory, which a Store app cannot
      // write to.
      final crashes = _windows
          ? p.join((await getApplicationSupportDirectory()).path, 'crash')
          : null;
      await SentryFlutter.init((options) {
        if (crashes != null) options.nativeDatabasePath = crashes;
        options.dsn = _dsn;
        options.environment = channel;
        options.release = 'app.tibyan@${info.version}+${info.buildNumber}';
        options.dist = info.buildNumber;
        configure(options);
      });
      // Native crash reports skip the Dart scrubber and would carry the
      // SDK's per-install id as the user; a constant user, synced to the
      // native SDKs, replaces it.
      await Sentry.configureScope((scope) => scope.setUser(anonymousUser));
      _running = true;
      if (_windows) await _noteModules();
    } else if (!optIn && _running) {
      await Sentry.close();
      _running = false;
    }
  }

  /// The privacy and native settings, apart from [apply] so tests can
  /// check them.
  @visibleForTesting
  static void configure(SentryFlutterOptions options) {
    options.sendDefaultPii = false;
    options.attachScreenshot = false;
    options.attachStacktrace = true;
    options.enableAutoPerformanceTracing = false;
    options.tracesSampleRate = 0;
    // Native crashes, hangs and the OS killing the app.
    options.enableNativeCrashHandling = true;
    options.enableWatchdogTerminationTracking = true; // iOS/macOS OOM
    options.enableAppHangTracking = true; // iOS/macOS
    options.anrEnabled = true; // Android
    options.enableNdkScopeSync = true; // Android NDK crashes
    options.enableAutoNativeBreadcrumbs = true;
    if (_windows) {
      options.beforeSend = (event, hint) => scrubWindows(scrub(event));
      options.beforeBreadcrumb = (crumb, hint) => navigationOnly(crumb);
    } else {
      options.beforeSend = (event, hint) => scrub(event);
      options.beforeBreadcrumb = (crumb, hint) => scrubBreadcrumb(crumb);
    }
  }

  /// The loaded libraries' addresses, kept with a native crash.
  static Future<void> _noteModules() async {
    try {
      final base = dartCodeBase(StackTrace.current);
      final modules = {...windowsModules(), 'app.so': ?base};
      await Sentry.configureScope(
        (scope) => scope.setContexts('windows_modules', modules),
      );
    } on Object catch (e) {
      debugLog('modules: $e');
    }
  }

  static String? _screen;

  /// The screen now open, as its route's pattern (`/surah/:id`): never the
  /// values in it, nor anything typed. Windows only.
  static void screenOpened(String pattern) {
    if (!_running || !_windows || pattern == _screen) return;
    final from = _screen;
    _screen = pattern;
    unawaited(
      Sentry.addBreadcrumb(
        Breadcrumb(
          type: 'navigation',
          category: 'navigation',
          data: {'from': ?from, 'to': pattern},
        ),
      ),
    );
    // Libraries loaded since the start (audio, the recitation model).
    unawaited(_noteModules());
  }

  /// Reports an uncaught error inside a long-lived [isolate]; without this
  /// it ends there unseen. (`Isolate.run` and `compute` hand theirs to the
  /// caller.) Windows only.
  static void watchIsolate(Isolate isolate) {
    if (!_running || !_windows) return;
    final errors = RawReceivePort();
    errors.handler = (Object? pair) {
      // `[error, stack]` as text, or null: the isolate ended.
      errors.close();
      if (pair case [final Object error, final Object? stack]) {
        unawaited(
          Sentry.captureException(
            IsolateError(error.toString()),
            stackTrace: stack,
          ),
        );
      }
    };
    isolate
      ..addErrorListener(errors.sendPort)
      ..addOnExitListener(errors.sendPort);
  }

  /// [scrub], and on Windows also: error texts without the user's own
  /// words, and each Dart frame's library base, which the crash server
  /// would otherwise drop.
  @visibleForTesting
  static SentryEvent scrubWindows(SentryEvent event) {
    final base = event.debugMeta?.images
        .where((i) => i.codeFile?.endsWith('app.so') ?? false)
        .firstOrNull
        ?.imageAddr;
    for (final e in event.exceptions ?? const <SentryException>[]) {
      e.value = _clean(e.value, type: e.type);
      if (base == null) continue;
      for (final f in e.stackTrace?.frames ?? const <SentryStackFrame>[]) {
        if (f.platform == 'native') f.imageAddr ??= base;
      }
    }
    final message = event.message;
    if (message != null) {
      event.message = SentryMessage(_clean(message.formatted)!);
    }
    // The details Flutter adds can quote the widget's own text.
    event.contexts.remove('flutter_error_details');
    event.breadcrumbs = event.breadcrumbs
        ?.map(navigationOnly)
        .whereType<Breadcrumb>()
        .toList();
    return event;
  }

  /// An error's text without what it may quote: the user's folder name, the
  /// query of an address, and the text a [FormatException] was reading (all
  /// that follows its first line).
  static String? _clean(String? text, {String? type}) {
    if (text == null) return null;
    if (type == 'FormatException') text = text.split('\n').first;
    return text
        .replaceAllMapped(
          RegExp(r'([\\/]Users[\\/])[^\\/\r\n]+', caseSensitive: false),
          (m) => '${m[1]}_',
        )
        .replaceAllMapped(RegExp(r'(https?://[^\s?#]+)[?#]\S*'), (m) => m[1]!);
  }

  /// Only the screens opened; every other step is dropped.
  @visibleForTesting
  static Breadcrumb? navigationOnly(Breadcrumb? crumb) {
    if (crumb == null || crumb.category != 'navigation') return null;
    crumb.message = null;
    crumb.data = {
      for (final k in const ['from', 'to'])
        if (crumb.data?[k] case final String v) k: v.split('?').first,
    };
    return crumb;
  }

  /// Removes anything that could point to a person.
  @visibleForTesting
  static SentryEvent scrub(SentryEvent event) {
    event.user = null;
    event.request = null;
    event.serverName = null;
    final device = event.contexts.device;
    if (device != null) device.name = null;
    event.breadcrumbs = event.breadcrumbs
        ?.map(scrubBreadcrumb)
        .whereType<Breadcrumb>()
        .toList();
    return event;
  }

  /// Keeps the step's kind and time; drops URLs, payloads and free text
  /// for network and user-input crumbs.
  @visibleForTesting
  static Breadcrumb? scrubBreadcrumb(Breadcrumb? crumb) {
    if (crumb == null) return null;
    final type = crumb.type ?? '';
    final category = crumb.category ?? '';
    if (type == 'http' || category.startsWith('http')) {
      crumb.data = null;
      crumb.message = null;
    }
    if (type == 'user' || category.startsWith('ui.')) {
      crumb.message = null;
      crumb.data = null;
    }
    return crumb;
  }

  static void debugLog(Object message) {
    if (kDebugMode) debugPrint('[crash] $message');
  }
}

/// An uncaught error that ended a background isolate.
class IsolateError implements Exception {
  const IsolateError(this.message);

  final String message;

  @override
  String toString() => message;
}
