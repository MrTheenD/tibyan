import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:path/path.dart' as p;

import '../../core/db/content_database.dart';
import '../../core/settings/app_settings.dart';
import '../../core/settings/settings_controller.dart';
import '../content_extras/credits.dart';
import '../content_extras/verse_audio_index.dart';
import '../khatma/khatma_providers.dart'
    show khatmaServiceProvider, listeningTrackerProvider;
import '../mushaf/mushaf_providers.dart';
import '../sajdah/sajdah_card.dart';
import '../sajdah/sajdah_positions.dart';
import 'cumulative.dart';
import 'keep_alive.dart';
import 'verse_queue.dart';
import '../../core/ui/meta_separator.dart';
import '../../core/net/server.dart';

/// Every recitation in the content database, of every riwaya.
final allRecitersProvider = FutureProvider<List<ReciterRow>>(
  (ref) => ref.watch(mushafRepositoryProvider).reciters(),
);

/// The recitations of the riwaya being read: a riwaya edition offers its
/// own riwaya's reciters, whose verses are numbered like its pages.
final recitersProvider = FutureProvider<List<ReciterRow>>((ref) async {
  final riwaya = ref.watch(editionProvider.select((e) => e.riwaya));
  return [
    for (final r in await ref.watch(allRecitersProvider.future))
      if (r.riwaya == riwaya.name) r,
  ];
});

/// The recitation that plays: the reader's choice for the riwaya being
/// read, else that riwaya's first.
final currentReciterProvider = FutureProvider<ReciterRow?>((ref) async {
  final riwaya = ref.watch(editionProvider.select((e) => e.riwaya));
  final chosen = ref.watch(
    settingsProvider.select((s) => s.reciterFor(riwaya)),
  );
  final reciters = await ref.watch(recitersProvider.future);
  return reciters.where((r) => r.id == chosen).firstOrNull ??
      reciters.firstOrNull;
});

/// Counts the times listening was asked for in a riwaya that has no
/// recitation in the app (al-Susi's mushaf for now), so the page can say so
/// instead of doing nothing.
class NoRecitation extends Notifier<int> {
  @override
  int build() => 0;

  void asked() => state++;
}

final noRecitationProvider = NotifierProvider<NoRecitation, int>(
  NoRecitation.new,
);

/// The verse playing at [ms], or null before the first timed verse.
int? ayahAt(List<AyahTimingRow> timings, int ms) {
  int? found;
  for (final t in timings) {
    if (t.startMs > ms) break;
    found = t.ayah;
  }
  return found;
}

/// The word being recited at [ms] as (verse, word), or null in the
/// silence before the first word. [words] is sorted by start time.
(int, int)? wordAt(List<WordTimingRow> words, int ms) {
  var lo = 0;
  var hi = words.length - 1;
  var found = -1;
  while (lo <= hi) {
    final mid = (lo + hi) >> 1;
    if (words[mid].startMs <= ms) {
      found = mid;
      lo = mid + 1;
    } else {
      hi = mid - 1;
    }
  }
  if (found < 0) return null;
  final w = words[found];
  // In the pause after a verse's last word, nothing is being recited.
  if (ms > w.endMs + 400) return null;
  return (w.ayah, w.word);
}

/// Where to jump to shorten the pause after [ayah], or null: once playback
/// ([ms]) is past the verse's speech by half of [keep], it goes to half of
/// [keep] before the next verse's speech, leaving a pause of about [keep]
/// ms. Pauses already that short are left alone. [speech] holds each
/// verse's speech span in ms.
int? pauseJump(Map<int, (int, int)> speech, int ayah, int ms, int keep) {
  final here = speech[ayah];
  final next = speech[ayah + 1];
  if (keep <= 0 || here == null || next == null) return null;
  if (next.$1 - here.$2 <= keep + 250) return null;
  if (ms < here.$2 + keep ~/ 2 || ms >= next.$1 - keep ~/ 2) return null;
  return next.$1 - keep ~/ 2;
}

String surahFile(int surah) => '${surah.toString().padLeft(3, '0')}.mp3';

/// Where a reciter's surah files are: [ReciterRow.folderUrl] with `NNN.mp3`
/// after it, or, when it holds `{surah}`, that replaced by the number
/// (quranicaudio names them `1.mp3`..`114.mp3`). See `surah_url` in
/// `tools/build_content_db.py`, which writes the column.
String surahUrl(ReciterRow reciter, int surah) =>
    reciter.folderUrl.contains('{surah}')
    ? reciter.folderUrl.replaceAll('{surah}', '$surah')
    : '${reciter.folderUrl}${surahFile(surah)}';

/// Tibyan's mirror of the recitations, laid out like mp3quran's servers
/// (fetched from each of [mirrorUrls]).
const recitationMirror = '$serverBase/mirror/sources/recitations';

/// Surah files whose source goes wrong after the recitation ends, by
/// (reciter, surah): the mirror's copy is the first [CutSurah.bytes] bytes
/// of the source, untouched (tools/trim_recitation_tail.py).
///
/// Mahmoud Abdulhakam's al-Ma'idah: mp3quran's file runs on for 54 minutes
/// of silence after the last verse (docs/DATA_SOURCES.md).
const cutSurahs = <(int, int), CutSurah>{
  (19, 5): (bytes: 52143647, length: Duration(milliseconds: 3258410)),
};

/// Surah files whose source holds something inside the recitation that is
/// not of the surah, or lacks a word of it, by (reciter, surah), with the
/// size in bytes of the mirror's copy put right
/// (tools/cut_recitation_span.py, replace_recitation_span.py). The timing fits
/// that copy alone, so the source is never played nor downloaded, whatever
/// the hosts do: only Tibyan's two hosts, and only a file of that size.
///
/// Ahmad Naina's Yusuf: «صدق الله العظيم» between verses 49 and 50. Mahmoud
/// Abdulhakam's ash-Shu'ara: verse 42, whole, from another copy of the
/// recitation (docs/DATA_SOURCES.md).
const splicedSurahs = <(int, int), int>{(18, 12): 44234272, (19, 26): 34569685};

/// The size a kept file of [surah] must have; null when any will do.
int? _wholeSize(int reciter, int surah) => splicedSurahs[(reciter, surah)];

/// The part of a source file to keep: its first [bytes], [length] long.
typedef CutSurah = ({int bytes, Duration length});

/// Where a surah file can be fetched: Tibyan's mirror (the file storage,
/// then the old host), then the source (mp3quran itself); the source first
/// when [sourceFirst]. The mirror alone for one of [splicedSurahs], and for
/// one of [cutSurahs], whose source is not the same file: see [cutSource].
List<Uri> surahUrls(ReciterRow reciter, int surah, {bool sourceFirst = false}) {
  final source = Uri.parse(surahUrl(reciter, surah));
  final mirror = mirrorUrls(Uri.parse('$recitationMirror${source.path}'));
  if (cutSurahs.containsKey((reciter.id, surah)) ||
      splicedSurahs.containsKey((reciter.id, surah))) {
    return mirror;
  }
  return sourceFirst ? [source, ...mirror] : [...mirror, source];
}

/// The source of one of [cutSurahs] and how much of it to keep, for when
/// the mirror does not answer; null for every other surah.
(Uri, CutSurah)? cutSource(ReciterRow reciter, int surah) {
  final cut = cutSurahs[(reciter.id, surah)];
  return cut == null ? null : (Uri.parse(surahUrl(reciter, surah)), cut);
}

/// Surah files kept on the device, under `<app support>/audio/<reciter>/`:
/// those the reader downloads and those saved while listening, alike.
class AudioFiles {
  AudioFiles(this.root);

  final Directory root;

  /// Downloads under way, by `reciter/surah`; a second request for the same
  /// file joins the first instead of writing the same partial file.
  final _running = <String, Future<void>>{};

  /// Bumped whenever a download starts or ends, for screens to follow.
  final changes = ValueNotifier<int>(0);

  File file(int reciter, int surah) =>
      File(p.join(root.path, 'audio', '$reciter', surahFile(surah)));

  bool has(int reciter, int surah) => file(reciter, surah).existsSync();

  /// Whether [f], just fetched for [surah], is the file the timing was made
  /// for (see [splicedSurahs]).
  bool fits(int reciter, int surah, File f) {
    final size = _wholeSize(reciter, surah);
    return size == null || f.lengthSync() == size;
  }

  /// Deletes a kept file of [surah] that is not the one the timing was made
  /// for (see [splicedSurahs]).
  void dropUnfit(int reciter, int surah) {
    final f = file(reciter, surah);
    if (f.existsSync() && !fits(reciter, surah, f)) delete(reciter, surah);
  }

  bool downloading(int reciter, int surah) =>
      _running.containsKey('$reciter/$surah');

  /// How much of a running in-app download has arrived (0–1), or null when
  /// the host gave no length.
  final _progress = <String, double>{};

  double? progressOf(int reciter, int surah) => _progress['$reciter/$surah'];

  Set<int> downloaded(int reciter) {
    final dir = Directory(p.join(root.path, 'audio', '$reciter'));
    if (!dir.existsSync()) return {};
    return {
      for (final f in dir.listSync())
        if (f.path.endsWith('.mp3'))
          ?int.tryParse(p.basenameWithoutExtension(f.path)),
    };
  }

  /// Downloads one surah from [urls] (by default the mirror, then the
  /// source), resuming a partial file when the host's file is the same one.
  /// The file only gets its final name once the whole of it has arrived.
  Future<void> download(
    ReciterRow reciter,
    int surah, {
    http.Client? client,
    List<Uri>? urls,
  }) {
    final key = '${reciter.id}/$surah';
    final running = _running[key];
    if (running != null) return running;
    final job = _download(reciter, surah, client, urls);
    _running[key] = job;
    changes.value++;
    return job.whenComplete(() {
      _running.remove(key);
      _progress.remove(key);
      changes.value++;
    });
  }

  Future<void> _download(
    ReciterRow reciter,
    int surah,
    http.Client? client,
    List<Uri>? urls,
  ) async {
    dropUnfit(reciter.id, surah);
    final target = file(reciter.id, surah);
    if (target.existsSync()) return;
    target.parent.createSync(recursive: true);
    final part = File('${target.path}.part');
    final c = client ?? FallbackClient();
    try {
      final cut = cutSource(reciter, surah);
      final hosts = [...urls ?? surahUrls(reciter, surah), ?cut?.$1];
      _Body? body;
      Object? lastError;
      for (final (i, url) in hosts.indexed) {
        try {
          final last = i == hosts.length - 1;
          body = await _open(
            c,
            url,
            part,
            last ? null : hostTimeout,
            // Of a file that goes wrong after its end, only the good part.
            cut != null && url == cut.$1 ? cut.$2.bytes : null,
          );
          break;
        } on Exception catch (e) {
          lastError = e;
        }
      }
      if (body == null) throw lastError ?? const HttpException('No source');
      final sink = part.openWrite(
        mode: body.from > 0 ? FileMode.append : FileMode.write,
      );
      final key = '${reciter.id}/$surah';
      var received = body.from;
      var lastTick = 0;
      final total = body.length;
      try {
        await for (final chunk in body.rest) {
          sink.add(chunk);
          received += chunk.length;
          if (total != null && total > 0) {
            final now = DateTime.now().millisecondsSinceEpoch;
            if (now - lastTick >= 120 || received >= total) {
              lastTick = now;
              _progress[key] = (received / total).clamp(0.0, 1.0);
              changes.value++;
            }
          }
        }
        await sink.flush();
      } finally {
        await sink.close();
      }
      final length = body.length;
      if (length != null && part.lengthSync() != length) {
        throw const HttpException('Incomplete download');
      }
      if (!fits(reciter.id, surah, part)) {
        part.deleteSync();
        throw const HttpException('Not the file of this recitation');
      }
      part.renameSync(target.path);
    } finally {
      if (client == null) c.close();
    }
  }

  /// How much of the end of a partial file is asked for again: the hosts
  /// give no checksum, so a file is only carried on when these bytes are the
  /// same on the host asked now as on the one that began it.
  static const resumeOverlap = 16 * 1024;

  /// Asks [url] for the surah, from where [part] stops when the file there
  /// is the one [part] began with, else whole. Throws when it has neither.
  static Future<_Body> _open(
    http.Client c,
    Uri url,
    File part,
    Duration? timeout,
    int? size,
  ) async {
    Future<http.StreamedResponse> get(int from) {
      final request = http.Request('GET', url);
      if (from > 0 || size != null) {
        request.headers['Range'] =
            'bytes=$from-${size == null ? '' : size - 1}';
      }
      return timeout == null
          ? c.send(request)
          : sendWithin(c, request, timeout);
    }

    final have = part.existsSync() ? part.lengthSync() : 0;
    final from = have - resumeOverlap;
    if (from > 0) {
      final r = await get(from);
      if (r.statusCode == 206) {
        final file = part.openSync();
        final Uint8List tail;
        try {
          file.setPositionSync(from);
          tail = file.readSync(resumeOverlap);
        } finally {
          file.closeSync();
        }
        final rest = await _after(tail, r, from);
        if (rest != null) {
          final length = r.contentLength;
          return _Body(rest, have, length == null ? null : from + length);
        }
      } else if (r.statusCode == 200 && size == null) {
        return _Body(r.stream, 0, r.contentLength);
      } else {
        await r.stream.listen(null, onError: (_) {}).cancel();
        // Past the end of the file there: a shorter file, not this one.
        if (r.statusCode != 416) throw HttpException('HTTP ${r.statusCode}');
      }
    }
    final r = await get(0);
    if (r.statusCode == (size == null ? 200 : 206)) {
      return _Body(r.stream, 0, size ?? r.contentLength);
    }
    await r.stream.listen(null, onError: (_) {}).cancel();
    throw HttpException('HTTP ${r.statusCode}');
  }

  /// What follows [tail] in [r], which was asked for from byte [from]; null
  /// when it begins elsewhere or with other bytes.
  static Future<Stream<List<int>>?> _after(
    Uint8List tail,
    http.StreamedResponse r,
    int from,
  ) async {
    final range = r.headers['content-range'];
    final stream = StreamIterator(r.stream);
    var same = range != null && range.startsWith('bytes $from-');
    var at = 0;
    List<int> left = const [];
    while (same && at < tail.length) {
      if (!await stream.moveNext()) {
        same = false;
        break;
      }
      final chunk = stream.current;
      final n = math.min(chunk.length, tail.length - at);
      for (var i = 0; i < n; i++) {
        if (chunk[i] != tail[at + i]) same = false;
      }
      at += n;
      left = chunk.sublist(n);
    }
    if (!same) {
      await stream.cancel();
      return null;
    }
    return () async* {
      if (left.isNotEmpty) yield left;
      while (await stream.moveNext()) {
        yield stream.current;
      }
    }();
  }

  /// Deletes every surah of [reciter] kept on the device.
  void deleteReciter(int reciter) {
    final dir = Directory(p.join(root.path, 'audio', '$reciter'));
    if (dir.existsSync()) dir.deleteSync(recursive: true);
    changes.value++;
  }

  void delete(int reciter, int surah) {
    final f = file(reciter, surah);
    if (f.existsSync()) f.deleteSync();
    changes.value++;
  }
}

/// The bytes a download still needs: [rest] goes after the first [from]
/// bytes (0: a whole file), and makes a file of [length] when that is known.
class _Body {
  _Body(this.rest, this.from, this.length);

  final Stream<List<int>> rest;
  final int from;
  final int? length;
}

/// The faster of the two hosts of a recitation, for this reader.
enum AudioHost { mirror, source }

/// Races a small ranged request ([bytes] long) to [mirror] and [source]
/// and returns the host that delivered it first, or null when neither did
/// within [timeout] (both failed, or the network is too slow to tell).
Future<AudioHost?> fasterHost(
  http.Client client, {
  required Uri mirror,
  required Uri source,
  Duration timeout = const Duration(seconds: 4),
  int bytes = 32 * 1024,
}) {
  Future<AudioHost> probe(AudioHost host, Uri uri) async {
    final request = http.Request('GET', uri)
      ..headers['Range'] = 'bytes=0-${bytes - 1}';
    final response = await client.send(request);
    if (response.statusCode != 200 && response.statusCode != 206) {
      throw HttpException('HTTP ${response.statusCode}');
    }
    var got = 0;
    // A host that ignores the range sends the whole file: stop at [bytes].
    await for (final chunk in response.stream) {
      got += chunk.length;
      if (got >= bytes) break;
    }
    return host;
  }

  final winner = Completer<AudioHost?>();
  var failed = 0;
  for (final (host, uri) in [
    (AudioHost.mirror, mirror),
    (AudioHost.source, source),
  ]) {
    probe(host, uri).then(
      (h) {
        if (!winner.isCompleted) winner.complete(h);
      },
      onError: (Object _) {
        if (++failed == 2 && !winner.isCompleted) winner.complete(null);
      },
    );
  }
  final timer = Timer(timeout, () {
    if (!winner.isCompleted) winner.complete(null);
  });
  return winner.future.whenComplete(timer.cancel);
}

/// The HTTP client of the recitation (host tests, saving while listening).
final audioHttpClientProvider = Provider<http.Client>((ref) {
  final client = FallbackClient();
  ref.onDispose(client.close);
  return client;
});

final audioHostsProvider = NotifierProvider<AudioHosts, Map<String, AudioHost>>(
  AudioHosts.new,
);

/// Which host serves each source server (by host name) faster, measured
/// once a session with [fasterHost]. Until it is known, the mirror comes
/// first; the other host is always kept as the fallback.
class AudioHosts extends Notifier<Map<String, AudioHost>> {
  final _measuring = <String>{};

  @override
  Map<String, AudioHost> build() => const {};

  /// Where to fetch [surah] of [reciter], the faster host first.
  List<Uri> urls(ReciterRow reciter, int surah) => surahUrls(
    reciter,
    surah,
    sourceFirst: state[_host(reciter)] == AudioHost.source,
  );

  static String _host(ReciterRow r) =>
      // The folder may carry the `{surah}` placeholder: give it a value so
      // the URL parses.
      Uri.parse(surahUrl(r, 1)).host;

  /// Measures the hosts of [reciter] unless already known or under way.
  /// Nothing waits for it; a failed or timed-out test is tried again the
  /// next time.
  Future<void> measure(ReciterRow reciter) async {
    final host = _host(reciter);
    if (state.containsKey(host) || !_measuring.add(host)) return;
    try {
      final urls = surahUrls(reciter, 1);
      final faster = await fasterHost(
        ref.read(audioHttpClientProvider),
        mirror: urls.first,
        source: urls.last,
      );
      if (faster != null && ref.mounted) state = {...state, host: faster};
    } catch (_) {
      // Keep the usual order.
    } finally {
      _measuring.remove(host);
    }
  }
}

/// On start: measure the hosts of the chosen recitation, in the background.
Future<void> measureAudioHosts(ProviderContainer container) async {
  try {
    final reciter = await container.read(currentReciterProvider.future);
    if (reciter != null) {
      await container.read(audioHostsProvider.notifier).measure(reciter);
    }
  } catch (_) {
    // Measured again when listening starts.
  }
}

final audioFilesProvider = Provider<AudioFiles>(
  (ref) => AudioFiles(ref.watch(packRootProvider)),
);

/// When the sleep timer stops the recitation.
sealed class SleepTimer {
  const SleepTimer();
}

class SleepAfter extends SleepTimer {
  const SleepAfter(this.duration);
  final Duration duration;
}

class SleepAtSurahEnd extends SleepTimer {
  const SleepAtSurahEnd();
}

/// A clip playing in the recitation's place: the translation read after a
/// verse ([standalone] false: the recitation then carries on), or a
/// verse's tafsir read aloud ([standalone]: nothing follows it). [source]
/// is its credit key, shown while it plays.
class RecitationClip {
  const RecitationClip({
    required this.kind,
    required this.surah,
    required this.ayah,
    required this.titleAr,
    required this.titleEn,
    required this.source,
    this.wholeSurah = false,
    this.standalone = false,
  });

  RecitationClip.of(
    VerseAudioIndex index,
    this.surah,
    this.ayah,
    VerseAudioClip clip, {
    required this.standalone,
  }) : kind = index.kind,
       titleAr = index.titleAr,
       titleEn = index.titleEn,
       source = index.source,
       wholeSurah = clip.wholeSurah;

  /// [VerseAudioKind].
  final String kind;
  final int surah;
  final int ayah;
  final String titleAr;
  final String titleEn;
  final String source;

  /// The surah's whole file: the tafsir of the surah, not of one verse.
  final bool wholeSurah;
  final bool standalone;

  String title(String languageCode) => languageCode == 'ar' ? titleAr : titleEn;
}

class RecitationState {
  const RecitationState({
    this.active = false,
    this.playing = false,
    this.loading = false,
    this.surah = 1,
    this.ayah,
    this.word,
    this.timed = false,
    this.rangeFrom,
    this.rangeTo,
    this.repeat = 1,
    this.repeatDone = 0,
    this.verseRepeat = 1,
    this.verseRepeatDone = 0,
    this.silence = Duration.zero,
    this.sleep,
    this.error,
    this.clip,
    this.reciterId,
    this.foreign = false,
    this.cumulative,
  });

  /// The recitation playing (or loaded); null when idle.
  final int? reciterId;

  /// A recitation of another riwaya than the mushaf's, chosen on the
  /// listening screen: its verses are numbered by its own riwaya, so the
  /// mushaf does not follow it and it counts toward no khatma.
  final bool foreign;

  /// The player bar is shown.
  final bool active;
  final bool playing;
  final bool loading;
  final int surah;

  /// The verse being recited; null when the file has no timing.
  final int? ayah;

  /// The word being recited in [ayah] (1-based, as in the word boxes);
  /// null when the recitation has no word timing.
  final int? word;

  /// Whether this surah file has verse timings (highlight, repeat).
  final bool timed;

  /// A chosen stretch of the surah to repeat; null plays on to the end.
  final int? rangeFrom;
  final int? rangeTo;

  /// Times to play the stretch; 0 repeats until stopped.
  final int repeat;
  final int repeatDone;

  /// Inside a chosen stretch, times each verse plays before the next (for
  /// hifz); 0 repeats it until stopped. Ignored without a stretch, where
  /// [repeat] already counts each verse.
  final int verseRepeat;
  final int verseRepeatDone;

  /// «تراكمي»: the range is memorized by adding one verse at a time;
  /// [rangeFrom]..[rangeTo] is then the part playing now.
  final CumulativeRepeat? cumulative;

  /// Each verse of the stretch is repeated on its own as well.
  bool get repeatsVerseInRange =>
      rangeTo != null && verseRepeat != 1 && cumulative == null;

  /// Silence between repetitions, for repeating after the reciter.
  final Duration silence;
  final SleepTimer? sleep;
  final String? error;

  /// A clip playing instead of the surah file; null while reciting.
  final RecitationClip? clip;

  RecitationState copyWith({
    bool? active,
    bool? playing,
    bool? loading,
    int? surah,
    int? Function()? ayah,
    int? Function()? word,
    bool? timed,
    int? Function()? rangeFrom,
    int? Function()? rangeTo,
    int? repeat,
    int? repeatDone,
    int? verseRepeat,
    int? verseRepeatDone,
    Duration? silence,
    SleepTimer? Function()? sleep,
    String? Function()? error,
    RecitationClip? Function()? clip,
    int? Function()? reciterId,
    bool? foreign,
    CumulativeRepeat? Function()? cumulative,
  }) => RecitationState(
    active: active ?? this.active,
    playing: playing ?? this.playing,
    loading: loading ?? this.loading,
    surah: surah ?? this.surah,
    ayah: ayah == null ? this.ayah : ayah(),
    word: word == null ? this.word : word(),
    timed: timed ?? this.timed,
    rangeFrom: rangeFrom == null ? this.rangeFrom : rangeFrom(),
    rangeTo: rangeTo == null ? this.rangeTo : rangeTo(),
    repeat: repeat ?? this.repeat,
    repeatDone: repeatDone ?? this.repeatDone,
    verseRepeat: verseRepeat ?? this.verseRepeat,
    verseRepeatDone: verseRepeatDone ?? this.verseRepeatDone,
    silence: silence ?? this.silence,
    sleep: sleep == null ? this.sleep : sleep(),
    error: error == null ? this.error : error(),
    clip: clip == null ? this.clip : clip(),
    reciterId: reciterId == null ? this.reciterId : reciterId(),
    foreign: foreign ?? this.foreign,
    cumulative: cumulative == null ? this.cumulative : cumulative(),
  );
}

/// What a tap on a verse while listening did ([RecitationController.jumpTo]).
enum VerseJump {
  /// The recitation moved to the verse.
  jumped,

  /// The recitation has no timing for the verse: it plays on, unmoved.
  noTiming,

  /// Not listening, or a tafsir plays on its own: the tap is not a jump.
  ignored,
}

/// The parts of the audio player the recitation uses; tests put a fake in
/// its place.
abstract class RecitationAudio {
  Stream<Duration> get positions;
  Stream<PlayerState> get states;
  ProcessingState get processingState;

  /// Loads [uri], ready to play at [initial]; it ends at [end], when given,
  /// though the file goes on.
  Future<void> load(Uri uri, MediaItem tag, Duration initial, {Duration? end});

  /// Starts playing; the future ends when playback stops.
  Future<void> play();
  Future<void> pause();
  Future<void> seek(Duration position);
  Future<void> stop();

  /// Playback speed, 1.0 as recorded.
  Future<void> setSpeed(double speed);
  Future<void> dispose();
}

class _JustAudio implements RecitationAudio {
  final _p = AudioPlayer();

  @override
  Stream<Duration> get positions => _p.createPositionStream(
    minPeriod: const Duration(milliseconds: 60),
    maxPeriod: const Duration(milliseconds: 120),
  );

  @override
  Stream<PlayerState> get states => _p.playerStateStream;

  @override
  ProcessingState get processingState => _p.processingState;

  @override
  Future<void> setSpeed(double speed) => _p.setSpeed(speed);

  @override
  Future<void> load(
    Uri uri,
    MediaItem tag,
    Duration initial, {
    Duration? end,
  }) => _p.setAudioSource(
    end == null
        ? AudioSource.uri(uri, tag: tag)
        : ClippingAudioSource(child: AudioSource.uri(uri), end: end, tag: tag),
    initialPosition: initial,
  );

  @override
  Future<void> play() => _p.play();

  @override
  Future<void> pause() => _p.pause();

  @override
  Future<void> seek(Duration position) => _p.seek(position);

  @override
  Future<void> stop() => _p.stop();

  @override
  Future<void> dispose() => _p.dispose();
}

final recitationAudioProvider = Provider<RecitationAudio Function()>(
  (ref) => _JustAudio.new,
);

final recitationProvider =
    NotifierProvider<RecitationController, RecitationState>(
      RecitationController.new,
    );

/// Plays one surah file at a time (the copy on the device, else streamed
/// from the faster host and saved as it plays), follows the verse being
/// recited using the published timings, repeats each verse or a chosen
/// stretch with silence between, and moves on to the next surah.
///
/// Clips go through the same single player: with «الترجمة المسموعة بعد كل
/// آية» on, the queue of the surah ([buildVerseQueue]) puts the
/// translation of each verse after it, and the recitation carries on from
/// the next verse once the clip ends; [playTafsir] plays a verse's tafsir
/// on its own.
class RecitationController extends Notifier<RecitationState> {
  RecitationAudio? _player;
  List<AyahTimingRow> _timings = const [];
  List<WordTimingRow> _words = const [];

  /// Speech span of each verse (ms), for shortening the pauses.
  Map<int, (int, int)> _speech = const {};

  /// A jump over a long pause is under way, to [_jumpTo] ms.
  int? _jumpTo;
  final _subs = <StreamSubscription<Object?>>[];
  Timer? _sleepTimer;

  /// Bumped by each [play] and [stop]: a load begun before gives up.
  int _loads = 0;

  /// Bumped by each pause from outside (the reader, the sleep timer): a
  /// silence between repetitions begun before does not play on.
  int _waits = 0;

  /// A new file is loading: positions until then are the old file's, or
  /// the new one's start before it is placed at the verse, and are ignored.
  bool _loading = false;

  /// Positions before this (ms) are ignored until playback gets there: a
  /// file loaded at a verse may still report its start for a moment.
  int? _resumeMs;

  bool _inSilence = false;
  bool _ending = false;

  /// A silence between repetitions was cut short by a pause: playing again
  /// starts the next repetition here.
  Duration? _restartAt;

  /// When each verse repeats, the verse whose repetitions are done: it
  /// plays on into the next one.
  int? _verseDone;
  ProcessingState? _processing;

  /// The clip that follows each verse of the surah file playing (from
  /// [buildVerseQueue]); empty unless the translation after each verse is
  /// on.
  Map<int, ClipItem> _clipsAfter = const {};

  /// The clip playing: where it starts and ends in its file (ms; no end
  /// for a file of its own), and the verse the recitation goes on from
  /// after it (null for a tafsir played on its own).
  Duration _clipStart = Duration.zero;
  int? _clipEnd;
  int? _clipResume;
  bool _clipEnding = false;

  /// Paused at the end of a verse of prostration while the sajdah card
  /// counts down; positions are ignored until it closes.
  bool _sajdahWait = false;

  /// The verse of prostration whose card was shown: playing on past it
  /// does not show it again.
  SajdahKey? _sajdahDone;

  /// The reader is moving the recitation (a step or a tap on a verse):
  /// the verse left is not heard to its end.
  bool _moving = false;

  /// The last verse reported heard to its end (once each, though the
  /// sajdah card or a translation clip comes back to the same point).
  (int, int)? _heardLast;

  /// Verse [ayah] of the surah playing was recited to its end (the
  /// natural move to the next verse, or the end of the file): the khatma
  /// may count it. Never for a verse stepped or jumped over.
  void _verseHeard(int ayah) {
    if (_moving || state.clip != null) return;
    final key = (state.surah, ayah);
    if (_heardLast == key) return;
    _heardLast = key;
    unawaited(ref.read(khatmaServiceProvider).verseRecited(key.$1, key.$2));
  }

  RecitationAudio get _p => _player ??= _create();

  RecitationAudio _create() {
    final player = ref.read(recitationAudioProvider)();
    _subs
      ..add(player.positions.listen(_onPosition))
      ..add(player.states.listen(_onPlayerState));
    return player;
  }

  @override
  RecitationState build() {
    ref.onDispose(() {
      for (final s in _subs) {
        s.cancel();
      }
      _sleepTimer?.cancel();
      _player?.dispose();
    });
    // Verse numbers differ between riwayat: a recitation stops when the
    // reader turns to an edition of another riwaya.
    ref.listen(editionProvider.select((e) => e.riwaya), (before, now) {
      if (before != now && state.active && !state.foreign) unawaited(stop());
    });
    return _idle();
  }

  /// Not listening, with the reader's saved repeat and silence.
  RecitationState _idle() {
    final s = ref.read(settingsProvider);
    return RecitationState(
      repeat: s.repeat,
      verseRepeat: s.verseRepeat,
      silence: Duration(seconds: s.repeatSilence),
    );
  }

  /// The recitation playing (or last chosen) for the riwaya being read.
  int get _reciterId =>
      _override?.id ??
      ref.read(currentReciterProvider).value?.id ??
      ref.read(settingsProvider).reciterId;

  /// A recitation of another riwaya, chosen on the listening screen; null
  /// plays the reader's choice for the mushaf's riwaya.
  ReciterRow? _override;

  /// The reciter named for the next file: read back from the settings
  /// right after choosing him, the choice is not there yet and the one
  /// before would play.
  ReciterRow? _next;

  Future<ReciterRow?> _reciter() async =>
      _override ?? await ref.read(currentReciterProvider.future);

  /// Starts reciting [surah] at [from] (the whole surah when null). With
  /// [to], only [rangeFrom] (by default [from])..[to] plays. [repeat]
  /// defaults to the reader's setting. Unless [start] is false, playback
  /// begins once the file is ready. [nearSpeech] starts a moment before
  /// the verse's speech when the pauses are shortened (after a clip).
  /// [word] starts at that word of [from] when it has a word timing.
  Future<void> play(
    int surah, {
    int? from,
    int? to,
    int? rangeFrom,
    int? repeat,
    int? verseRepeat,
    Duration? silence,
    bool start = true,
    bool nearSpeech = false,
    int? word,
    ReciterRow? reciter,
  }) async {
    // A reciter named by the listening screen: of the mushaf's riwaya, it
    // becomes the reader's choice; of another, it plays on its own.
    if (reciter != null) {
      _next = reciter;
      final riwaya = ref.read(editionProvider).riwaya;
      if (reciter.riwaya == riwaya.name) {
        _override = null;
        await ref
            .read(settingsProvider.notifier)
            .setReciter(reciter.id, riwaya: riwaya);
      } else {
        _override = reciter;
      }
    }
    return _play(
      surah,
      from: from,
      to: to,
      rangeFrom: rangeFrom,
      repeat: repeat,
      verseRepeat: verseRepeat,
      silence: silence,
      start: start,
      nearSpeech: nearSpeech,
      word: word,
    );
  }

  Future<void> _play(
    int surah, {
    int? from,
    int? to,
    int? rangeFrom,
    int? repeat,
    int? verseRepeat,
    Duration? silence,
    bool start = true,
    bool nearSpeech = false,
    int? word,
    CumulativeRepeat? cumulative,
  }) async {
    final load = ++_loads;
    _loading = true;
    _waits++;
    _inSilence = false;
    _restartAt = null;
    _leaveSajdah();
    _sajdahDone = null;
    final reciter = _next ?? await _reciter();
    _next = null;
    if (reciter == null) {
      _loading = false;
      ref.read(noRecitationProvider.notifier).asked();
      return;
    }
    final hosts = ref.read(audioHostsProvider.notifier);
    unawaited(hosts.measure(reciter));
    final repo = ref.read(mushafRepositoryProvider);
    final timings = await repo.timings(reciter.id, surah);
    final words = timings.isEmpty
        ? const <WordTimingRow>[]
        : await repo.wordTimings(reciter.id, surah);
    final speech = {
      for (final s in await repo.speech(reciter.id, surah))
        s.ayah: (s.startMs, s.endMs),
    };
    final surahRow = (await ref.read(surahsProvider.future))[surah - 1];
    final after = timings.isEmpty ? null : await _translationAfterVerses();
    await _loadSajdahPositions();
    if (load != _loads) return;
    // Only now, with everything at hand, does the new file's timing
    // replace the old: the old file may still be playing meanwhile.
    _timings = timings;
    _words = words;
    _speech = speech;
    if (timings.isNotEmpty && words.isEmpty) {
      // This reciter's words are not on the device yet: fetched now, and
      // followed from the moment they arrive (the verses meanwhile).
      final fetched = repo.fetchWordTimings(reciter.id, surah);
      if (fetched != null) {
        unawaited(
          fetched.then((w) {
            if (load == _loads && w.isNotEmpty) _words = w;
          }),
        );
      }
    }
    _jumpTo = null;
    _verseDone = null;
    _clipEnd = null;
    _clipResume = null;
    _clipsAfter = clipsAfterVerses(
      buildVerseQueue(
        surah: surah,
        from: 1,
        to: surahRow.ayahCount,
        after: after,
      ),
    );
    final timed = timings.isNotEmpty;
    final ayah = timed ? (from ?? 1) : null;
    state = state.copyWith(
      active: true,
      loading: true,
      surah: surah,
      ayah: () => ayah,
      word: () => null,
      timed: timed,
      rangeFrom: () => timed && to != null ? rangeFrom ?? from ?? 1 : null,
      rangeTo: () => timed ? to : null,
      repeat: repeat,
      repeatDone: 0,
      verseRepeat: verseRepeat,
      verseRepeatDone: 0,
      silence: silence,
      error: () => null,
      clip: () => null,
      cumulative: () => timed ? cumulative : null,
      reciterId: () => reciter.id,
      foreign: _override != null,
    );
    final files = ref.read(audioFilesProvider);
    files.dropUnfit(reciter.id, surah);
    final local = files.file(reciter.id, surah);
    final stream = !local.existsSync();
    // The copy on the device, else the faster host, then the other.
    final cut = stream ? cutSource(reciter, surah) : null;
    final uris = stream
        ? [...hosts.urls(reciter, surah), if (cut != null) cut.$1]
        : [local.uri];
    final at =
        _wordStart(ayah, word) ??
        (nearSpeech ? _repeatStart(ayah) : _startOf(ayah));
    Object? error;
    for (final uri in uris) {
      try {
        await _p.load(
          uri,
          MediaItem(
            id: '${reciter.id}/$surah',
            title: surahRow.nameAr,
            artist: reciter.nameAr,
            album: 'تبيان',
          ),
          at,
          end: uri == cut?.$1 ? cut?.$2.length : null,
        );
        if (load != _loads) return;
        unawaited(_p.setSpeed(ref.read(settingsProvider).playbackSpeed));
        _loading = false;
        _resumeMs = at > Duration.zero ? at.inMilliseconds : null;
        state = state.copyWith(loading: false);
        if (start) unawaited(_p.play());
        if (stream) _save(reciter, surah);
        return;
      } catch (e) {
        if (load != _loads) return;
        error = e;
      }
    }
    _loading = false;
    state = state.copyWith(loading: false, error: () => error.toString());
  }

  /// The translation read after each verse, when the reader chose it, its
  /// flag is on and its index is available; Hafs numbering only.
  Future<VerseAudioIndex?> _translationAfterVerses() async {
    if (!ref.read(translationAudioChoiceProvider)) return null;
    if (ref.read(editionProvider).riwaya != Riwaya.hafs) return null;
    try {
      return await ref.read(translationAudioIndexProvider.future);
    } on Object {
      return null;
    }
  }

  /// Turns «الترجمة المسموعة بعد كل آية» on or off, now (from the next
  /// verse) and for the next time.
  Future<void> setTranslationAfterVerses(bool on) async {
    ref.read(translationAudioChoiceProvider.notifier).set(on);
    if (!state.active || _timings.isEmpty) return;
    final surah = state.surah;
    final after = await _translationAfterVerses();
    final count = (await ref.read(surahsProvider.future))[surah - 1].ayahCount;
    if (state.surah != surah || _timings.isEmpty) return;
    _clipsAfter = clipsAfterVerses(
      buildVerseQueue(surah: surah, from: 1, to: count, after: after),
    );
  }

  /// Plays a verse's tafsir from [index] on its own, in place of the
  /// recitation; nothing follows it. Does nothing when the index has no
  /// audio for the verse.
  Future<void> playTafsir(VerseAudioIndex index, int surah, int ayah) async {
    final clip = index.clipFor(surah, ayah);
    if (clip == null) return;
    _timings = const [];
    _words = const [];
    _speech = const {};
    _clipsAfter = const {};
    _jumpTo = null;
    _verseDone = null;
    state = RecitationState(
      active: true,
      surah: surah,
      ayah: ayah,
      repeat: state.repeat,
      silence: state.silence,
      sleep: state.sleep,
    );
    await _playClip(
      RecitationClip.of(index, surah, ayah, clip, standalone: true),
      clip,
    );
  }

  /// Loads and plays [clip] in the recitation's place. With [resume], the
  /// recitation carries on from that verse once the clip ends; a clip that
  /// cannot be loaded is then skipped, never stopping the recitation.
  Future<void> _playClip(
    RecitationClip info,
    VerseAudioClip clip, {
    int? resume,
  }) async {
    final load = ++_loads;
    _loading = true;
    _waits++;
    _inSilence = false;
    _restartAt = null;
    _resumeMs = null;
    _clipStart = clip.start;
    _clipEnd = clip.end?.inMilliseconds;
    _clipResume = resume;
    state = state.copyWith(clip: () => info, loading: true, error: () => null);
    try {
      final surahs = await ref.read(surahsProvider.future);
      final name = surahs[info.surah - 1].nameAr;
      await _p.load(
        clip.uri,
        MediaItem(
          id: 'clip/${info.kind}/${info.surah}/${info.ayah}',
          title: info.wholeSurah
              ? '${info.titleAr} – $name'
              : '${info.titleAr} – $name ${info.ayah}',
          artist: plainMeta(contentCredit(info.source, 'ar')),
          album: 'تبيان',
        ),
        clip.start,
      );
    } catch (e) {
      if (load != _loads) return;
      _loading = false;
      state = state.copyWith(loading: false);
      if (resume != null) {
        await _finishClip();
      } else {
        state = state.copyWith(error: () => e.toString());
      }
      return;
    }
    if (load != _loads) return;
    _loading = false;
    state = state.copyWith(loading: false);
    unawaited(_p.play());
  }

  /// The clip has ended: a tafsir waits at its start to be played again;
  /// after a translation the recitation goes on from the next verse, or,
  /// past the surah's last verse, with the next surah.
  Future<void> _finishClip() async {
    final c = state.clip;
    if (c == null || _loading || _clipEnding) return;
    _clipEnding = true;
    try {
      if (c.standalone) {
        await _p.pause();
        await _p.seek(_clipStart);
        return;
      }
      final next = _clipResume ?? c.ayah + 1;
      _clipResume = null;
      _clipEnd = null;
      if (_endOf(next) != null) {
        // Back from the clip to the surah's file: a gap like a new surah.
        await ref
            .read(keepAliveProvider)
            .during(
              () => play(
                c.surah,
                from: next,
                repeat: state.repeat,
                silence: state.silence,
                nearSpeech: true,
              ),
            );
      } else if (state.sleep is SleepAtSurahEnd || c.surah >= 114) {
        await play(c.surah, start: false);
        state = state.copyWith(sleep: () => null);
      } else {
        await _nextSurah(c.surah + 1);
      }
    } finally {
      _clipEnding = false;
    }
  }

  /// The verses of prostration, loaded before they are needed while the
  /// sajdah timer is on.
  Future<void> _loadSajdahPositions() async {
    if (!ref.read(settingsProvider).sajdahTimer) return;
    try {
      await ref.read(sajdahPositionsProvider.future);
    } on Object {
      // None known: no card.
    }
  }

  /// The recitation has just finished [ayah]: at a verse of prostration,
  /// with «مؤقت سجدات التلاوة» on, it pauses and the sajdah card shows;
  /// when the card closes (its countdown, or a tap), [resume] carries on.
  /// Not during a clip, nor while a stretch still has repetitions to go.
  /// True when it paused.
  bool _sajdahAt(int ayah, Future<void> Function() resume) {
    if (!ref.read(settingsProvider).sajdahTimer) return false;
    if (state.clip != null || ref.read(sajdahMutedProvider)) return false;
    final key = (surah: state.surah, ayah: ayah);
    if (_sajdahDone == key) return false;
    final c = state.cumulative;
    if (c != null) {
      if (!c.lastPass(verseRepeat: state.verseRepeat, repeat: state.repeat)) {
        return false;
      }
    } else if (state.rangeTo != null &&
        (state.repeat == 0 || state.repeatDone < state.repeat - 1)) {
      return false;
    }
    final positions = ref.read(sajdahPositionsProvider).value;
    if (positions == null || !positions.isSajdah(key.surah, key.ayah)) {
      return false;
    }
    _sajdahDone = key;
    _sajdahWait = true;
    final wait = ++_waits;
    unawaited(_p.pause());
    ref
        .read(sajdahCardProvider.notifier)
        .show(
          key,
          SajdahFrom.listening,
          onClose: () {
            if (!_sajdahWait || wait != _waits) return;
            _sajdahWait = false;
            if (state.active) unawaited(resume());
          },
        );
    return true;
  }

  /// The reader moved on while the card waited (play, stop, a jump): the
  /// card goes, and nothing resumes from it.
  void _leaveSajdah() {
    if (!_sajdahWait) return;
    _sajdahWait = false;
    final card = ref.read(sajdahCardProvider);
    if (card?.from == SajdahFrom.listening) {
      ref.read(sajdahCardProvider.notifier).drop();
    }
  }

  /// After the card: [ayah] from its start (a moment before its speech
  /// when the pauses are shortened).
  Future<void> _resumeAt(int ayah) async {
    await _p.seek(_repeatStart(ayah));
    _resumeMs = null;
    unawaited(_p.play());
  }

  /// Plays the clip after [ayah] (the translation), if any, when verses
  /// play on one after another; true when it does.
  bool _clipAfter(int ayah, int resume) {
    if (state.repeat != 1 || state.rangeTo != null) return false;
    final c = _clipsAfter[ayah];
    if (c == null) return false;
    unawaited(
      _playClip(
        RecitationClip.of(c.index, c.surah, c.ayah, c.clip, standalone: false),
        c.clip,
        resume: resume,
      ),
    );
    return true;
  }

  /// A streamed surah is saved to the device while it plays (the same file
  /// a download makes), so it plays from there the next time.
  void _save(ReciterRow reciter, int surah) {
    unawaited(
      ref
          .read(audioFilesProvider)
          .download(
            reciter,
            surah,
            client: ref.read(audioHttpClientProvider),
            urls: ref.read(audioHostsProvider.notifier).urls(reciter, surah),
          )
          .catchError((Object _) {}),
    );
  }

  /// Switches the recitation. While listening, the new one carries on from
  /// the verse being recited when it has verse timings for this surah, and
  /// from the start of the surah when it has none.
  Future<void> changeReciter(int id) async {
    _override = null;
    await ref
        .read(settingsProvider.notifier)
        .setReciter(id, riwaya: ref.read(editionProvider).riwaya);
    final s = state;
    if (!s.active || (s.clip?.standalone ?? false)) return;
    final row = (await ref.read(allRecitersProvider.future))
        .where((r) => r.id == id)
        .firstOrNull;
    if (s.cumulative case final c?) {
      _next = row;
      return _playPart(
        c,
        from: c.surah == s.surah ? s.ayah : null,
        start: s.playing || s.loading,
      );
    }
    await play(
      s.surah,
      reciter: row,
      from: s.ayah,
      to: s.rangeTo,
      rangeFrom: s.rangeFrom,
      repeat: s.repeat,
      verseRepeat: s.verseRepeat,
      start: s.playing || s.loading,
    );
  }

  /// Where [ayah] starts; verse 1 (or none) starts at the top of the file
  /// so the opening before it is heard.
  Duration _startOf(int? ayah) {
    if (ayah == null || ayah <= 1 || _timings.isEmpty) return Duration.zero;
    for (final t in _timings) {
      if (t.ayah == ayah) return Duration(milliseconds: t.startMs);
    }
    return Duration.zero;
  }

  /// Where [word] of [ayah] starts, when the recitation times it.
  Duration? _wordStart(int? ayah, int? word) {
    if (ayah == null || word == null) return null;
    for (final w in _words) {
      if (w.ayah == ayah && w.word == word) {
        return Duration(milliseconds: w.startMs);
      }
    }
    return null;
  }

  int? _endOf(int ayah) {
    for (final t in _timings) {
      if (t.ayah == ayah) return t.endMs;
    }
    return null;
  }

  /// The verse whose end closes what is being repeated: the chosen
  /// stretch's last verse or, when each verse repeats, the verse itself.
  int? get _stretchLast {
    final a = state.ayah;
    if (state.rangeTo != null) {
      // Each verse of the stretch repeats first, then the stretch.
      if (_verseLoop) return a;
      return state.rangeTo;
    }
    if (state.repeat == 1 || a == null || a == _verseDone) return null;
    return a;
  }

  /// Where the stretch starts again.
  int? get _stretchFirst =>
      state.rangeTo != null && !_verseLoop ? state.rangeFrom : state.ayah;

  /// Inside a stretch, the verse being recited still has repetitions of
  /// its own to go.
  bool get _verseLoop =>
      state.repeatsVerseInRange &&
      state.ayah != null &&
      state.ayah != _verseDone;

  bool get _rangeFinished =>
      state.cumulative?.finished ??
      (state.rangeTo != null &&
          state.repeat != 0 &&
          state.repeatDone >= state.repeat);

  /// Where a repetition of [ayah] starts: with shorter pauses, a moment
  /// before its speech rather than at the end of the long pause before it.
  Duration _repeatStart(int? ayah) {
    final start = _startOf(ayah);
    final keep = ref.read(settingsProvider).versePause;
    final spoken = ayah == null || keep <= 0 || start == Duration.zero
        ? null
        : _speech[ayah];
    if (spoken == null) return start;
    final near = spoken.$1 - keep ~/ 2;
    return near > start.inMilliseconds ? Duration(milliseconds: near) : start;
  }

  /// Where a repeated [ayah] ends: with shorter pauses, a moment after its
  /// speech, never past the start of the next verse.
  int? _repeatEnd(int ayah, int keep) {
    final end = _endOf(ayah);
    final spoken = keep > 0 ? _speech[ayah] : null;
    if (spoken == null) return end;
    final short = spoken.$2 + keep;
    return end == null || short < end ? short : end;
  }

  void _onPosition(Duration position) {
    if (!state.active || _loading || _inSilence || _sajdahWait) return;
    if (state.clip != null) {
      final end = _clipEnd;
      if (end != null && position.inMilliseconds >= end) {
        unawaited(_finishClip());
      }
      return;
    }
    if (_timings.isEmpty) return;
    final ms = position.inMilliseconds;
    final resume = _resumeMs;
    if (resume != null) {
      if (ms < resume - 300) return;
      _resumeMs = null;
    }
    final keep = ref.read(settingsProvider).versePause;
    final last = _stretchLast;
    if (last != null && !_rangeFinished) {
      final end = _repeatEnd(last, keep);
      if (end != null && ms >= end - 40) {
        unawaited(_endOfStretch());
        return;
      }
    }
    final ayah = ayahAt(_timings, ms);
    if (keep > 0) _shortenPause(ayah, ms, keep, last);
    final w = _words.isEmpty ? null : wordAt(_words, ms);
    final word = w != null && w.$1 == ayah ? w.$2 : null;
    final verse = ayah != null && ayah > 0 ? ayah : state.ayah;
    if (verse != state.ayah || word != state.word) {
      // Past the verse after a verse of prostration, its card may show
      // again the next time the recitation gets there.
      final shown = _sajdahDone;
      if (shown != null &&
          (shown.surah != state.surah ||
              (verse != shown.ayah && verse != shown.ayah + 1))) {
        _sajdahDone = null;
      }
      // A verse of prostration: the sajdah card, then the translation of
      // the verse just recited plays before the next.
      final done = state.ayah;
      if (done != null && verse == done + 1) {
        _verseHeard(done);
        if (_sajdahAt(done, () => _resumeAt(done + 1))) return;
        if (_clipAfter(done, done + 1)) return;
      }
      // Each verse is repeated afresh.
      final changed = verse != state.ayah;
      final next = changed && state.rangeTo == null;
      final nextInRange = changed && state.repeatsVerseInRange;
      if (next || nextInRange) _verseDone = null;
      state = state.copyWith(
        ayah: () => verse,
        word: () => word,
        repeatDone: next ? 0 : null,
        verseRepeatDone: nextInRange ? 0 : null,
      );
    }
  }

  /// Reciters leave long silences between verses. Past the end of a
  /// verse's speech, jump to just before the next verse's speech, leaving a
  /// pause of about [keep] ms; not after [last], the verse being repeated.
  void _shortenPause(int? ayah, int ms, int keep, int? last) {
    final jump = _jumpTo;
    if (jump != null) {
      if (ms >= jump - 50) _jumpTo = null;
      return;
    }
    if (ayah == null || ayah <= 0 || ayah == last) return;
    final target = pauseJump(_speech, ayah, ms, keep);
    if (target == null) return;
    _jumpTo = target;
    unawaited(_p.seek(Duration(milliseconds: target)));
  }

  /// The verse or stretch being repeated has ended: after the silence it
  /// plays again, or, its repetitions done, the stretch stops there and a
  /// verse plays on into the next. Returns false only when it does not
  /// play again (so, at the end of the file, the next surah may follow).
  Future<bool> _endOfStretch() async {
    if (_ending || _rangeFinished) return !_rangeFinished;
    if (state.cumulative case final c?) return _endOfPart(c);
    if (_verseLoop) {
      final a = state.ayah!;
      final verseDone = state.verseRepeatDone + 1;
      if (state.verseRepeat == 0 || verseDone < state.verseRepeat) {
        return _again(a, () => state.copyWith(verseRepeatDone: verseDone));
      }
      // This verse's repetitions are done: on to the next verse, or, at
      // the stretch's end, the stretch's own repetition.
      _verseDone = a;
      state = state.copyWith(verseRepeatDone: 0);
      if (a != state.rangeTo) return false;
    }
    final first = _stretchFirst;
    final done = state.repeatDone + 1;
    if (state.repeat != 0 && done >= state.repeat) {
      if (state.rangeTo == null) {
        _verseDone = state.ayah;
        state = state.copyWith(repeatDone: 0);
        return false;
      }
      // The stretch's last repetition ended: its last verse was heard.
      final last = state.ayah;
      if (last != null) _verseHeard(last);
      _ending = true;
      try {
        await _p.pause();
      } finally {
        _ending = false;
      }
      state = state.copyWith(repeatDone: done);
      return false;
    }
    return _again(first, () => state.copyWith(repeatDone: done));
  }

  /// After the silence, [first] plays again; [count] records the
  /// repetition. A new pass over the stretch repeats each verse afresh.
  Future<bool> _again(int? first, RecitationState Function() count) async {
    final wait = _waits;
    _inSilence = true;
    state = count();
    // Nothing plays during the silence: the app is kept running through
    // it, or iOS suspends it in the background and the timer never ends.
    await ref.read(keepAliveProvider).during(() async {
      await _p.pause();
      if (state.silence > Duration.zero) {
        await Future<void>.delayed(state.silence);
      }
      // Paused, stopped or moved on meanwhile: it waits for the reader.
      if (wait != _waits || !state.active) return;
      await _p.seek(_repeatStart(first));
      _resumeMs = null;
      _verseDone = null;
      state = state.copyWith(ayah: () => first, playing: true);
      _inSilence = false;
      unawaited(_p.play());
    });
    return true;
  }

  /// «تراكمي»: the part playing has ended. What follows it plays after the
  /// silence, or at once when it is the same step going on into the next
  /// surah; after the last step it stops there. True while more follows.
  Future<bool> _endOfPart(CumulativeRepeat c) async {
    // Already waiting for what follows, or held there by a pause.
    if (_inSilence || _restartAt != null || _partWaiting) return true;
    _verseHeard(c.to);
    final next = c.next(verseRepeat: state.verseRepeat, repeat: state.repeat);
    if (next.finished) {
      _ending = true;
      try {
        await _p.pause();
      } finally {
        _ending = false;
      }
      state = state.copyWith(cumulative: () => next);
      return false;
    }
    if (c.continues) {
      // A verse of prostration that ends the surah: the card first.
      if (_sajdahAt(c.to, () => _toPart(next, wait: false))) return true;
      await _toPart(next, wait: false);
      return true;
    }
    if (next.surah != state.surah) {
      await _toPart(next, wait: true);
      return true;
    }
    return _again(next.from, () => _inPart(next));
  }

  RecitationState _inPart(CumulativeRepeat c) => state.copyWith(
    cumulative: () => c,
    rangeFrom: () => c.from,
    rangeTo: () => c.to,
  );

  /// What plays next is in another surah's file, not loaded yet.
  bool get _partWaiting =>
      state.cumulative != null && state.cumulative!.surah != state.surah;

  /// Goes on to [c], in another surah's file, after the silence when
  /// [wait]. The app is kept running through both, as in [_again].
  Future<void> _toPart(CumulativeRepeat c, {required bool wait}) async {
    final waits = _waits;
    _inSilence = true;
    state = state.copyWith(cumulative: () => c);
    await ref.read(keepAliveProvider).during(() async {
      await _p.pause();
      if (wait && state.silence > Duration.zero) {
        await Future<void>.delayed(state.silence);
      }
      if (waits != _waits || !state.active) return;
      // The pattern was given up meanwhile: it plays on from its verse.
      if (state.cumulative == null) {
        _inSilence = false;
        return _resumeAt(state.ayah ?? 1);
      }
      await _playPart(c);
    });
  }

  /// Loads the surah of [c]'s part and plays it from verse [from], or from
  /// the part's start.
  Future<void> _playPart(CumulativeRepeat c, {int? from, bool start = true}) =>
      _play(
        c.surah,
        from: from ?? c.from,
        to: c.to,
        rangeFrom: c.from,
        start: start,
        nearSpeech: true,
        cumulative: c,
      );

  /// Moves to verse [index] of the cumulative range, in the part of it that
  /// [c] says. Plays on when it was playing or waiting between two steps,
  /// or whenever [play].
  Future<void> _moveIn(
    CumulativeRepeat c,
    int index, {
    int? word,
    bool play = false,
  }) async {
    final v = c.verses[index];
    final resume =
        play ||
        state.playing ||
        state.loading ||
        _loading ||
        _inSilence ||
        _sajdahWait;
    if (v.surah != state.surah || state.loading || _loading) {
      return _play(
        v.surah,
        from: v.ayah,
        to: c.to,
        rangeFrom: c.from,
        start: resume,
        nearSpeech: true,
        word: word,
        cumulative: c,
      );
    }
    _leaveSajdah();
    _sajdahDone = null;
    _waits++;
    _inSilence = false;
    _restartAt = null;
    _resumeMs = null;
    _jumpTo = null;
    _moving = true;
    try {
      await _p.seek(_wordStart(v.ayah, word) ?? _repeatStart(v.ayah));
      state = _inPart(c).copyWith(ayah: () => v.ayah, word: () => null);
    } finally {
      _moving = false;
    }
    if (resume) unawaited(_p.play());
  }

  /// Next and previous in «تراكمي»: by verse inside a step, and at its ends
  /// on to the next step or back to the one before. Between two steps,
  /// next starts the one waiting at once.
  Future<void> _stepIn(CumulativeRepeat c, int delta) async {
    if (_inSilence || _restartAt != null || _partWaiting) {
      // Back, before a step begins, is the one just heard; before it plays
      // again, itself.
      final to = delta > 0 || c.pass > 0 ? c : c.previousStep ?? c.first;
      return _moveIn(to, to.start, play: true);
    }
    final i = c.indexOf(state.surah, state.ayah ?? c.from);
    if (delta > 0) {
      if (i < c.stage) return _moveIn(c.holding(i + 1), i + 1);
      final next = c.nextStep;
      if (next != null) await _moveIn(next, next.start);
      return;
    }
    if (i > c.stepStart) return _moveIn(c.holding(i - 1), i - 1);
    final before = c.previousStep ?? c.first;
    await _moveIn(before, before.start);
  }

  void _onPlayerState(PlayerState s) {
    // The silence between repetitions counts as playing.
    final playing = s.playing || _inSilence;
    if (state.playing != playing) {
      state = state.copyWith(playing: playing);
      // Listening time for the reading reports: the recitation (with the
      // translation between its verses), not a tafsir on its own.
      // A recitation of another riwaya counts toward no khatma.
      final recitation =
          playing && !(state.clip?.standalone ?? false) && !state.foreign;
      ref.read(listeningTrackerProvider).playing(recitation, _reciterId);
      // The khatma's listening session runs while the recitation plays.
      ref.read(khatmaServiceProvider).recitationPlaying(recitation);
    }
    final before = _processing;
    _processing = s.processingState;
    if (s.processingState == ProcessingState.completed &&
        before != ProcessingState.completed &&
        state.active &&
        !_loading) {
      unawaited(state.clip != null ? _finishClip() : _onSurahEnd());
    }
  }

  Future<void> _onSurahEnd() async {
    if (_timings.isNotEmpty && _stretchLast != null) {
      if (await _endOfStretch() || state.rangeTo != null) return;
    }
    // A verse of prostration that ends the surah: the card first. Then
    // the last verse's translation, before the next surah.
    final last = state.ayah;
    if (last != null && _timings.isNotEmpty) _verseHeard(last);
    if (last != null && _sajdahAt(last, _onSurahEnd)) return;
    if (last != null && _clipAfter(last, last + 1)) return;
    if (state.sleep is SleepAtSurahEnd || state.surah >= 114) {
      await _p.pause();
      await _p.seek(Duration.zero);
      state = state.copyWith(sleep: () => null);
      return;
    }
    await _nextSurah(state.surah + 1);
  }

  /// The next surah's file loads while nothing plays: the app is kept
  /// running until it starts, or iOS may suspend it in the background
  /// before the load ends and the recitation stops between two surahs.
  Future<void> _nextSurah(int surah) =>
      ref.read(keepAliveProvider).during(() => play(surah));

  /// Pauses, and holds a silence between repetitions that is under way.
  Future<void> _halt() async {
    _waits++;
    if (_inSilence) {
      _inSilence = false;
      // In another surah's file, it is loaded when played again.
      if (!_partWaiting) _restartAt = _repeatStart(_stretchFirst);
    }
    await _player?.pause();
    if (state.playing) state = state.copyWith(playing: false);
  }

  Future<void> toggle() async {
    if (!state.active || state.loading) return;
    if (state.playing) return _halt();
    // Played during the sajdah card: the card goes and the recitation
    // goes on from the next verse.
    if (_sajdahWait) {
      final next = _sajdahDone;
      _leaveSajdah();
      if (next != null && _endOf(next.ayah + 1) != null) {
        return _resumeAt(next.ayah + 1);
      }
      if (_p.processingState == ProcessingState.completed) {
        return _onSurahEnd();
      }
    }
    if (state.clip != null) {
      unawaited(_p.play());
      return;
    }
    if (state.cumulative case final c? when c.finished || _partWaiting) {
      final part = c.finished ? c.first : c;
      return _moveIn(part, part.start, play: true);
    }
    final restart = _restartAt;
    _restartAt = null;
    if (restart != null) {
      await _p.seek(restart);
      state = state.copyWith(ayah: () => _stretchFirst);
    } else if (_rangeFinished ||
        _p.processingState == ProcessingState.completed) {
      final first = state.timed ? state.rangeFrom ?? 1 : null;
      _verseDone = null;
      await _p.seek(_startOf(first));
      state = state.copyWith(
        repeatDone: 0,
        verseRepeatDone: 0,
        ayah: () => first,
      );
    }
    _resumeMs = null;
    unawaited(_p.play());
  }

  /// Moves to the previous or next verse (timed files only).
  Future<void> step(int delta) async {
    // During the translation after a verse: on to the next verse, or back
    // to the verse itself. A tafsir on its own has no verses to step.
    if (state.clip case final c? when !c.standalone) {
      final target = delta > 0 ? (_clipResume ?? c.ayah + 1) : c.ayah;
      if (_endOf(target) == null) return;
      await play(
        c.surah,
        from: target,
        repeat: state.repeat,
        silence: state.silence,
      );
      return;
    }
    if (state.cumulative case final c?) return _stepIn(c, delta);
    final current = state.ayah;
    if (!state.timed || current == null) return;
    final target = current + delta;
    if (target < 1 || _endOf(target) == null) return;
    final sajdah = _sajdahWait;
    _leaveSajdah();
    _sajdahDone = null;
    final silent = _inSilence || sajdah;
    _waits++;
    _inSilence = false;
    _restartAt = null;
    _resumeMs = null;
    _verseDone = null;
    _moving = true;
    try {
      await _p.seek(_startOf(target));
      state = state.copyWith(
        ayah: () => target,
        repeatDone: state.rangeTo == null ? 0 : null,
        verseRepeatDone: 0,
      );
    } finally {
      _moving = false;
    }
    if (silent) unawaited(_p.play());
  }

  /// The reader tapped [ayah] of [surah] on the page while listening: the
  /// recitation moves there at once and plays (a pause ends), from [word]
  /// when given and timed, else from the verse's start. A stretch being
  /// repeated is kept when the verse lies in it and dropped otherwise;
  /// each verse still repeats as set. In «تراكمي», a verse of the range
  /// keeps the pattern: one gathered already plays with those gathered, one
  /// still to come starts its own step. Another surah's verse loads that
  /// surah's file. Nothing moves when the recitation has no timing for
  /// the verse ([VerseJump.noTiming]), nor during a tafsir played on its
  /// own ([VerseJump.ignored]).
  Future<VerseJump> jumpTo(int surah, int ayah, {int? word}) async {
    final s = state;
    if (!s.active || (s.clip?.standalone ?? false) || s.foreign) {
      return VerseJump.ignored;
    }
    if (s.cumulative case final c?) {
      final i = c.indexOf(surah, ayah);
      if (i >= 0) {
        await _moveIn(c.holding(i), i, word: word, play: true);
        return VerseJump.jumped;
      }
    }
    final inRange =
        s.rangeTo != null &&
        s.surah == surah &&
        ayah >= (s.rangeFrom ?? 1) &&
        ayah <= s.rangeTo!;
    // Out of the stretch: each verse repeats as the reader set it.
    final repeat = s.rangeTo == null || inRange
        ? s.repeat
        : ref.read(settingsProvider).repeat;
    if (s.surah != surah || s.clip != null || s.loading || _loading) {
      // Another file (or the recitation's own, after a translation clip
      // or while it loads): only when it times the verse.
      final reciter = await _reciter();
      if (reciter == null) return VerseJump.ignored;
      final timings = await ref
          .read(mushafRepositoryProvider)
          .timings(reciter.id, surah);
      if (!timings.any((t) => t.ayah == ayah)) return VerseJump.noTiming;
      if (!state.active) return VerseJump.ignored;
      await play(
        surah,
        from: ayah,
        to: inRange ? s.rangeTo : null,
        rangeFrom: inRange ? s.rangeFrom : null,
        repeat: repeat,
        verseRepeat: s.verseRepeat,
        silence: s.silence,
        nearSpeech: true,
        word: word,
      );
      return VerseJump.jumped;
    }
    if (!s.timed || _endOf(ayah) == null) return VerseJump.noTiming;
    _leaveSajdah();
    _sajdahDone = null;
    final silent = _inSilence;
    _waits++;
    _inSilence = false;
    _restartAt = null;
    _resumeMs = null;
    _jumpTo = null;
    _verseDone = null;
    _moving = true;
    try {
      await _p.seek(_wordStart(ayah, word) ?? _repeatStart(ayah));
      state = state.copyWith(
        ayah: () => ayah,
        word: () => null,
        rangeFrom: inRange ? null : () => null,
        rangeTo: inRange ? null : () => null,
        cumulative: () => null,
        repeat: repeat,
        // A stretch whose repetitions were done plays afresh.
        repeatDone: inRange && !_rangeFinished ? null : 0,
        verseRepeatDone: 0,
      );
    } finally {
      _moving = false;
    }
    if (silent || !state.playing) unawaited(_p.play());
    return VerseJump.jumped;
  }

  /// Sets how many times each verse (or the chosen stretch) plays, and
  /// keeps it for the next time.
  void setRepeat(int times) {
    state = state.copyWith(repeat: times);
    unawaited(ref.read(settingsProvider.notifier).setRepeat(times));
  }

  /// Sets how many times each verse of a chosen stretch plays before the
  /// next, and keeps it for the next time.
  void setVerseRepeat(int times) {
    state = state.copyWith(verseRepeat: times, verseRepeatDone: 0);
    unawaited(ref.read(settingsProvider.notifier).setVerseRepeat(times));
  }

  /// Repeats [from]..[to] of [surah] for memorizing: each verse
  /// [verseRepeat] times, then the whole stretch [repeat] times, with
  /// [silence] between repetitions (0 = until stopped). The choices are
  /// kept for the next time.
  Future<void> playRepeat(
    int surah, {
    required int from,
    required int to,
    required int verseRepeat,
    required int repeat,
    required Duration silence,
  }) async {
    final settings = ref.read(settingsProvider.notifier);
    await settings.setRepeatCumulative(false);
    await settings.setVerseRepeat(verseRepeat);
    await settings.setRepeat(repeat);
    await settings.setRepeatSilence(silence.inSeconds);
    final (a, b) = from <= to ? (from, to) : (to, from);
    // One verse: its own count is the stretch's.
    final one = a == b;
    await play(
      surah,
      from: a,
      to: b,
      repeat: one ? verseRepeat : repeat,
      verseRepeat: one ? 1 : verseRepeat,
      silence: silence,
    );
  }

  /// «تراكمي»: memorizes the verses from [from] to [to], which may be in a
  /// later surah, by adding one at a time ([CumulativeRepeat]). Each new
  /// verse plays alone [verseRepeat] times, the verses gathered [repeat]
  /// times (0 = until stopped, for the whole range at the end), with
  /// [silence] between. The verses are those the recitation times, so
  /// numbered by its own riwaya; the range ends before a surah it does not
  /// time. The choices are kept for the next time.
  Future<void> playCumulative({
    required VerseRef from,
    required VerseRef to,
    required int verseRepeat,
    required int repeat,
    required Duration silence,
  }) async {
    final settings = ref.read(settingsProvider.notifier);
    await settings.setRepeatCumulative(true);
    await settings.setVerseRepeat(verseRepeat);
    await settings.setRepeat(repeat);
    await settings.setRepeatSilence(silence.inSeconds);
    final reciter = await _reciter();
    if (reciter == null) return;
    final back =
        to.surah < from.surah ||
        (to.surah == from.surah && to.ayah < from.ayah);
    final (a, b) = back ? (to, from) : (from, to);
    final repo = ref.read(mushafRepositoryProvider);
    final verses = <VerseRef>[];
    for (var surah = a.surah; surah <= b.surah; surah++) {
      final timed = {
        for (final t in await repo.timings(reciter.id, surah))
          if (t.ayah > 0) t.ayah,
      }.toList()..sort();
      if (timed.isEmpty) break;
      for (final ayah in timed) {
        if (surah == a.surah && ayah < a.ayah) continue;
        if (surah == b.surah && ayah > b.ayah) continue;
        verses.add((surah: surah, ayah: ayah));
      }
    }
    if (verses.isEmpty) return;
    state = state.copyWith(
      repeat: repeat,
      verseRepeat: verseRepeat,
      silence: silence,
    );
    await _playPart(CumulativeRepeat(List.unmodifiable(verses)));
  }

  /// Sets the recitation speed, now and for the next time.
  void setSpeed(double speed) {
    unawaited(_p.setSpeed(speed));
    unawaited(ref.read(settingsProvider.notifier).setPlaybackSpeed(speed));
  }

  /// Sets the silence between repetitions, and keeps it for the next time.
  void setSilence(Duration d) {
    state = state.copyWith(silence: d);
    unawaited(
      ref.read(settingsProvider.notifier).setRepeatSilence(d.inSeconds),
    );
  }

  /// Repeats only the verse being recited: as many times as set, or, when
  /// set to once, until stopped.
  void repeatCurrentVerse() {
    final a = state.ayah;
    if (!state.timed || a == null) return;
    state = state.copyWith(
      rangeFrom: () => a,
      rangeTo: () => a,
      cumulative: () => null,
      repeatDone: 0,
      repeat: state.repeat == 1 ? 0 : null,
      verseRepeat: 1,
      verseRepeatDone: 0,
    );
  }

  /// Plays on to the end of the surah again, from the verse being recited.
  void clearRange() {
    _verseDone = state.ayah;
    state = state.copyWith(
      rangeFrom: () => null,
      rangeTo: () => null,
      cumulative: () => null,
      repeatDone: 0,
      verseRepeatDone: 0,
    );
  }

  void setSleep(SleepTimer? timer) {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    state = state.copyWith(sleep: () => timer);
    if (timer is SleepAfter) {
      _sleepTimer = Timer(timer.duration, () {
        _sleepTimer = null;
        state = state.copyWith(sleep: () => null);
        unawaited(_halt());
      });
    }
  }

  Future<void> stop() async {
    _leaveSajdah();
    _sajdahDone = null;
    _loads++;
    _waits++;
    _loading = false;
    _inSilence = false;
    _restartAt = null;
    _resumeMs = null;
    _clipEnd = null;
    _clipResume = null;
    _sleepTimer?.cancel();
    _sleepTimer = null;
    await _player?.stop();
    _override = null;
    state = _idle();
  }
}

/// The recitation playing, of any riwaya; else the reader's choice for the
/// mushaf's riwaya.
final playingReciterProvider = FutureProvider<ReciterRow?>((ref) async {
  final id = ref.watch(recitationProvider.select((s) => s.reciterId));
  if (id != null) {
    for (final r in await ref.watch(allRecitersProvider.future)) {
      if (r.id == id) return r;
    }
  }
  return ref.watch(currentReciterProvider.future);
});
