import 'dart:convert';
import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path/path.dart' as p;

import '../data/adhan_catalog.dart' show muezzins;

/// An adhan the system plays at its time (Android: an exact alarm starts
/// the adhan service, which plays it with the screen off).
@immutable
class NativeAdhan {
  const NativeAdhan({
    required this.id,
    required this.at,
    required this.title,
    required this.body,
    required this.files,
    required this.payload,
    this.volume = 0.7,
    this.stopLabel,
    this.playLabel,
    DateTime? prayerAt,
    this.shortFiles = const [],
    this.salawatCueFor,
    this.inUse = 'notify',
    this.quiet = false,
  }) : prayerAt = prayerAt ?? at;

  /// «تشغيل الأذان» in the app's language (the notice's action).
  final String? playLabel;

  /// The prayer's own time: the alert's identity (it fires once).
  final DateTime prayerAt;

  /// The short adhan (under 30 seconds), for the phone in use.
  final List<String> shortFiles;

  /// Pairs a before-adhan recording with the adhan it belongs to.
  final DateTime? salawatCueFor;

  /// [InUseAdhan]'s name.
  final String inUse;

  /// Not an adhan (the salawat reminder): no full-screen adhan.
  final bool quiet;

  /// «إيقاف» in the app's language.
  final String? stopLabel;

  final int id;
  final DateTime at;
  final String title;
  final String body;

  /// Played one after the other (the adhan, then the dua when chosen).
  final List<String> files;
  final String payload;

  /// «مستوى صوت الأذان» (0…1).
  final double volume;

  Map<String, Object?> toMap() => {
    'volume': volume,
    'stopLabel': stopLabel,
    'id': id,
    'at': at.millisecondsSinceEpoch,
    'title': title,
    'body': body,
    'files': files,
    'payload': payload,
    'playLabel': playLabel,
    'prayerAt': prayerAt.millisecondsSinceEpoch,
    'shortFiles': shortFiles,
    'inUse': inUse,
    'quiet': quiet,
    'salawatCueFor': salawatCueFor?.millisecondsSinceEpoch,
  };
}

/// The app's own native side for prayer times (`app.tibyan/prayer`):
/// one coarse position, the adhan player, the Android adhan alarms, and
/// the Mac login item. Every call is safe where it is not implemented.
/// What one played file is: the adhan (by [slug]'s muezzin), the dua
/// after it, or the salawat.
enum AdhanPartKind { adhan, dua, salawat }

/// What one of the adhan files is, by its name.
AdhanPartKind adhanPartKindOf(String path) {
  final name = p.basename(path);
  if (name.startsWith('dua_shaarawy')) return AdhanPartKind.dua;
  if (name.startsWith('salawat_minshawi')) return AdhanPartKind.salawat;
  // A library reciter's clip (its folder is `dhikr_…`) is a salawat too:
  // the library's reciters are never muezzins.
  final folder = p.basename(p.dirname(path));
  if (folder.startsWith('dhikr_')) return AdhanPartKind.salawat;
  return AdhanPartKind.adhan;
}

/// The muezzin whose recording [path] is (its folder is the muezzin's
/// slug), or null for a file outside the library. The scene names the
/// voice actually sounding, not one worked out again from the settings
/// (a per-prayer muezzin may not be loaded yet when the alarm opens it).
String? adhanSlugOfFile(String path) {
  final folder = p.basename(p.dirname(path));
  return muezzins.any((m) => m.slug == folder) ? folder : null;
}

typedef AdhanPart = ({AdhanPartKind kind, String? slug, Duration? length});

/// What the app started playing and when: the screen names the part that
/// is sounding (the players report no position, so it is counted from
/// the start and each part's length).
class AdhanSession {
  AdhanSession(this.parts, this.startedAt);

  final List<AdhanPart> parts;
  final DateTime startedAt;

  /// The part sounding at [now] (the last one once the lengths run out).
  AdhanPart? partAt(DateTime now) {
    if (parts.isEmpty) return null;
    var t = now.difference(startedAt);
    for (final p in parts) {
      final len = p.length;
      if (len == null || t < len) return p;
      t -= len;
    }
    return parts.last;
  }

  /// All its parts' lengths, when every one is known.
  Duration? get total {
    var sum = Duration.zero;
    for (final p in parts) {
      if (p.length == null) return null;
      sum += p.length!;
    }
    return sum;
  }

  /// Whether more than the adhan plays (the dua, the salawat).
  bool get hasFollowUp => parts.any((p) => p.kind != AdhanPartKind.adhan);
}

class PrayerNative {
  PrayerNative({@visibleForTesting this.nativeForTest}) {
    _ch.setMethodCallHandler((call) async {
      if (call.method == 'playing') {
        // "tone": only the fallback tone played, to its end.
        if (call.arguments == true) toneEnded.value = false;
        if (call.arguments == 'tone') toneEnded.value = true;
        playing.value = call.arguments == true;
        if (call.arguments != true) playingPart.value = null;
      } else if (call.method == 'part') {
        playingPart.value = call.arguments as String?;
      } else if (call.method == 'prayedMarked') {
        // Android: «نعم، صليت» pressed while the app is running.
        prayedMarked.value++;
      } else if (call.method == 'muted') {
        // Android: mute toggled by a volume key or the app's button.
        muted.value = call.arguments == true;
      }
    });
  }

  /// Whether the native side exists, for tests (by platform otherwise).
  final bool? nativeForTest;

  static const _ch = MethodChannel('app.tibyan/prayer');

  /// Whether the adhan is playing (any player).
  final playing = ValueNotifier<bool>(false);

  /// Android: bumped when «نعم، صليت» is pressed on a notification while
  /// the app is running, so the mark is taken into «صلواتي» at once.
  final prayedMarked = ValueNotifier<int>(0);

  /// The last alert played only the short tone (its muezzin's recording
  /// was missing): the adhan scene then stays until the reader closes it.
  final toneEnded = ValueNotifier<bool>(false);

  /// Android: the playing queue is muted (the volume keys or the reminder
  /// screen's button). Not kept across a new play: the service starts
  /// unmuted.
  final muted = ValueNotifier<bool>(false);

  /// What the app last started (null after a stop).
  final session = ValueNotifier<AdhanSession?>(null);

  /// Android: the file the adhan service is playing now (reported as each
  /// part of its queue starts). Null on the other players, where [session]
  /// counts the parts from their lengths.
  final playingPart = ValueNotifier<String?>(null);

  /// Android: reads which file the service plays now (the scene may have
  /// opened after the service had already started).
  Future<void> syncPlayingPart() async {
    if (!isAndroid) return;
    final src = await _call<String>('playingPart');
    if (playingPart.value != src) playingPart.value = src;
  }

  AudioPlayer? _desktop;

  bool get _mobileOrMac =>
      nativeForTest ??
      (!kIsWeb && (Platform.isAndroid || Platform.isIOS || Platform.isMacOS));

  Future<T?> _call<T>(String method, [Object? args]) async {
    try {
      return await _ch.invokeMethod<T>(method, args);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  /// One position, coarse unless [precise]; null when refused, off, or
  /// unavailable. No tracking: one fix only. [ask]: the system may ask for
  /// the permission (the first time); false never prompts and gives null
  /// until it was given. [precise] («أماكني»): fine location is asked for
  /// and used where the reader allows it. [accuracy] is in metres, when
  /// the system says.
  Future<({double lat, double lon, double? accuracy})?> locate({
    bool ask = true,
    bool precise = false,
  }) async {
    if (!_mobileOrMac) return null;
    final r = await _call<Map<Object?, Object?>>('locate', {
      'ask': ask,
      'precise': precise,
    });
    final lat = r?['lat'];
    final lon = r?['lon'];
    final accuracy = r?['accuracy'];
    if (lat is num && lon is num) {
      return (
        lat: lat.toDouble(),
        lon: lon.toDouble(),
        accuracy: accuracy is num ? accuracy.toDouble() : null,
      );
    }
    return null;
  }

  /// Plays [files] (paths or https links) one after the other. Android:
  /// in the adhan service, with its notification and «إيقاف».
  Future<void> play(
    List<String> files, {
    required String title,
    String body = '',
    String payload = '',
    bool preview = false,
    double volume = 0.7,
    bool quiet = false,
    List<AdhanPart>? parts,
  }) async {
    if (files.isEmpty) return;
    playingQuiet = quiet;
    playingPart.value = null;
    session.value = parts == null ? null : AdhanSession(parts, DateTime.now());
    if (_mobileOrMac) {
      playing.value = true;
      await _call<void>('play', {
        'files': files,
        'title': title,
        'body': body,
        'payload': payload,
        // Only the library's preview may stream from the server; an
        // alert plays downloaded files (or the tone).
        'preview': preview,
        'volume': volume,
        'stopLabel': stopLabel,
        'quiet': quiet,
      });
      return;
    }
    // Windows and Linux: just_audio through libmpv, which allows a player
    // besides the recitation's.
    final player = _desktop ??= AudioPlayer();
    await player.stop();
    final sources = [
      for (final f in files)
        f.startsWith('http')
            ? AudioSource.uri(Uri.parse(f))
            : AudioSource.file(p.normalize(f)),
    ];
    playing.value = true;
    unawaited(() async {
      try {
        await player.setAudioSources(sources);
        await player.setVolume(volume.clamp(0.0, 1.0));
        await player.play();
        await player.processingStateStream.firstWhere(
          (s) => s == ProcessingState.completed,
        );
      } catch (_) {
        // A broken file: nothing plays.
      } finally {
        playing.value = false;
      }
    }());
  }

  /// When the reader last stopped the adhan (this run).
  DateTime? stoppedAt;

  /// Stopped within [stopHold]: nothing starts it again by itself.
  bool get stoppedRecently {
    final at = stoppedAt;
    return at != null && DateTime.now().difference(at) < stopHold;
  }

  static const stopHold = Duration(minutes: 2);

  /// What plays (or played last) is the salawat cue, not an adhan.
  bool playingQuiet = false;

  /// The last stop was of the salawat: it never holds the adhan.
  bool stoppedQuiet = false;

  /// Whether a stop holds the next adhan (a stopped salawat does not).
  bool get adhanHeld => stoppedRecently && !stoppedQuiet;

  /// An adhan (not the salawat) is sounding.
  bool get adhanPlaying => playing.value && !playingQuiet;

  /// Android: where the file sounding is, in ms ([pos] of [dur], dur -1
  /// when unknown), or null while nothing plays.
  Future<({int pos, int dur})?> playbackProgress() async {
    if (!Platform.isAndroid) return null;
    final m = await _call<Map<dynamic, dynamic>>('progress');
    if (m == null) return null;
    return (pos: (m['pos'] as num).toInt(), dur: (m['dur'] as num).toInt());
  }

  /// Android: toggles mute of what is playing, the same toggle as a volume
  /// key. Returns the new state, or null when nothing plays.
  Future<bool?> toggleMute() async {
    if (Platform.isAndroid) {
      final v = await _call<bool>('toggleMute');
      if (v != null) muted.value = v;
      return v;
    }
    return null;
  }

  Future<void> stop() async {
    stoppedAt = DateTime.now();
    muted.value = false;
    stoppedQuiet = playingQuiet;
    playing.value = false;
    playingPart.value = null;
    session.value = null;
    if (_mobileOrMac) {
      await _call<void>('stop');
    } else {
      await _desktop?.stop();
    }
  }

  /// Android: replaces every scheduled adhan alarm with [alerts];
  /// [adhanOn] when the reader has the adhan on, alarms or not.
  Future<void> scheduleAdhans(
    List<NativeAdhan> alerts, {
    bool adhanOn = false,
  }) async {
    if (!isAndroid) return;
    await _call<void>('schedule', {
      'alerts': [for (final a in alerts) a.toMap()],
      'adhanOn': adhanOn,
    });
  }

  /// Android: the full-screen adhan closed; leave the lock screen again.
  Future<void> leaveLockScreen({bool open = false}) async {
    if (Platform.isAndroid) {
      await _call<void>('leaveLockScreen', {'open': open});
    }
  }

  /// «إيقاف» on the Android notification, in the app's language.
  String stopLabel = 'إيقاف';

  /// Android: «جرّب الأذان» through the adhan alarm and service.
  Future<void> testAdhan(NativeAdhan a) async {
    if (isAndroid) await _call<void>('test', a.toMap());
  }

  /// Android 12+: whether exact alarms are allowed (the adhan service
  /// may start from an exact alarm only).
  Future<bool> canScheduleExact() async {
    if (!isAndroid) return false;
    return await _call<bool>('canExact') ?? false;
  }

  /// Android 12+: opens the system page that allows exact alarms.
  Future<void> requestExact() async {
    if (isAndroid) await _call<void>('requestExact');
  }

  /// Android: whether the adhan may show full screen over the lock screen
  /// (always below Android 14; there the reader allows it). True elsewhere,
  /// where there is nothing to ask.
  Future<bool> canFullScreen() async {
    if (!Platform.isAndroid) return true;
    return await _call<bool>('canFullScreen') ?? true;
  }

  /// Android 14+: opens the system page that allows full-screen
  /// notifications for Tibyan.
  Future<void> requestFullScreen() async {
    if (isAndroid) await _call<void>('requestFullScreen');
  }

  /// Android: what can stop the adhan («صحة الأذان»): notifications,
  /// the adhan channel, exact alarms, full screen, battery. Null where
  /// there is nothing to check.
  Future<Map<String, bool>?> adhanHealth() async {
    if (!isAndroid) return null;
    final m = await _call<Map<Object?, Object?>>('health');
    if (m == null) return null;
    return {for (final e in m.entries) '${e.key}': e.value == true};
  }

  /// Android: «هل صليت؟», replacing the ones set before.
  Future<void> schedulePrayedAsks(List<Map<String, Object?>> asks) async {
    if (isAndroid) await _call<void>('schedulePrayedAsks', {'asks': asks});
  }

  /// Android: what can stop the adhkar reminders («صحة تذكيرات الأذكار»):
  /// notifications, the adhkar channel, exact alarms, battery. Null where
  /// there is nothing to check.
  Future<Map<String, bool>?> adhkarHealth() async {
    if (!isAndroid) return null;
    final m = await _call<Map<Object?, Object?>>('adhkarHealth');
    if (m == null) return null;
    return {for (final e in m.entries) '${e.key}': e.value == true};
  }

  /// Android: the «تذكير الأذكار» channel's settings.
  Future<void> openAdhkarChannelSettings() async {
    if (isAndroid) await _call<void>('openAdhkarChannelSettings');
  }

  /// Android: posts «تذكيرات الأذكار تحتاج إذنًا» if something stops the
  /// reminders and none was posted today (the native side keeps the day).
  Future<void> adhkarHealthNotice() async {
    if (isAndroid) await _call<bool>('adhkarHealthNotice');
  }

  /// Android: the prayers marked with «نعم، صليت» while the app was away
  /// (`[{day, prayer}]`), cleared once read.
  Future<List<({String day, String prayer})>> drainPrayed() async {
    if (!isAndroid) return const [];
    final s = await _call<String>('drainPrayed');
    return decodePrayedQueue(s);
  }

  /// Android: posts «الأذان يحتاج إذنًا» if something stops the adhan and
  /// none was posted today (the native side keeps the day).
  Future<void> adhanHealthNotice() async {
    if (isAndroid) await _call<bool>('healthNotice');
  }

  /// Android: the app's notification settings.
  Future<void> openNotificationSettings() async {
    if (isAndroid) await _call<void>('openNotificationSettings');
  }

  /// Android 8+: the adhan channel's settings.
  Future<void> openChannelSettings() async {
    if (isAndroid) await _call<void>('openChannelSettings');
  }

  /// Android 6+: the battery optimization list.
  Future<void> openBatterySettings() async {
    if (isAndroid) await _call<void>('openBatterySettings');
  }

  /// Whether this runs on Android.
  bool get isAndroid => androidForTest ?? (!kIsWeb && Platform.isAndroid);

  /// Tests: act as Android.
  @visibleForTesting
  static bool? androidForTest;

  /// macOS 13+: the login item (SMAppService).
  Future<bool> setMacLoginItem(bool on) async {
    if (!Platform.isMacOS) return false;
    return await _call<bool>('loginItem', {'on': on}) ?? false;
  }
}

/// `[{day, prayer}, …]` as the native side and the background handler
/// keep it; broken entries are skipped.
List<({String day, String prayer})> decodePrayedQueue(String? s) {
  if (s == null || s.isEmpty) return const [];
  try {
    return [
      for (final o in jsonDecode(s) as List)
        if (o is Map && o['day'] is String && o['prayer'] is String)
          (day: o['day'] as String, prayer: o['prayer'] as String),
    ];
  } catch (_) {
    return const [];
  }
}
