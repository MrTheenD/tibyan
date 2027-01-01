import 'dart:async';
import 'dart:collection';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:tilawa_sdk/tilawa_sdk.dart';

import '../domain/recitation_engine.dart';
import 'tilawa_model_manager.dart';

/// Stateless mapper from raw [TilawaEvent]s into engine-agnostic
/// [RecitationEngineEvent]s, keeping track of session-relative `elapsedAudioMs`.
///
/// Separated from native plugin calls so it can be thoroughly unit-tested.
class TilawaEventMapper {
  /// Maps a single [TilawaEvent] into a [RecitationEngineEvent], or null if
  /// the event carries no UI-relevant update.
  static RecitationEngineEvent? mapEvent(
    TilawaEvent event, {
    required int baseOffsetMs,
  }) {
    switch (event) {
      case PositionEvent p:
        final best = p.observed.firstOrNull;
        final word = best?.word ?? p.expected;
        if (word == null) return null;
        return RecitationPositionEvent(
          word: (surah: word.surah, ayah: word.ayah, word: word.word),
          elapsedAudioMs: baseOffsetMs + p.timeMs.round(),
          state: p.state,
          expected: p.expected == null
              ? null
              : (
                  surah: p.expected!.surah,
                  ayah: p.expected!.ayah,
                  word: p.expected!.word,
                ),
          withdrawn: [
            for (final w in p.withdrawn)
              (surah: w.surah, ayah: w.ayah, word: w.word),
          ],
          observed: [
            for (final o in p.observed)
              (surah: o.word.surah, ayah: o.word.ayah, word: o.word.word),
          ],
        );
      case CheckerEvent m:
        final state = _parseState(m.state);
        final category = TajweedRuleCatalog.classify(m.errorClass);
        final canonical = TajweedRuleCatalog.canonicalKey(m.errorClass);
        return RecitationMistakeEvent(
          RecitationMistake(
            id: m.id,
            location: (
              surah: m.location.surah,
              ayah: m.location.ayah,
              word: m.location.word,
            ),
            category: category,
            errorClass: canonical,
            state: state,
            due: m.due,
            confidence: m.confidence,
            elapsedAudioMs: baseOffsetMs + m.timeMs.round(),
            expectedPhonemes: m.expected,
            observedPhonemes: m.observed,
          ),
        );
      case CapabilitiesEvent _:
      case OtherEvent _:
        return null;
    }
  }

  static RecitationMistakeState _parseState(String raw) => switch (raw) {
    'confirmed' => RecitationMistakeState.confirmed,
    'resolved' => RecitationMistakeState.resolved,
    'uncertain' => RecitationMistakeState.uncertain,
    _ => RecitationMistakeState.suspected,
  };
}

/// Converts 16-bit signed little-endian PCM samples into normalized mono
/// `Float32List` in `[-1.0, 1.0]` without resampling.
Float32List pcm16ToFloat32(Int16List pcm) {
  final out = Float32List(pcm.length);
  for (var i = 0; i < pcm.length; i++) {
    out[i] = pcm[i] / 32768.0;
  }
  return out;
}

/// Offline [RecitationEngine] powered by the official `tilawa_sdk` plugin
/// (`yazinsai/tilawa`, v2.5.1+, Tilawa v3 + v5 Pronunciation Mode).
///
/// Enforces all 4 mandatory latency & audio rules:
/// 1. Defaults to Tilawa v3 Lite (25 MB int8); Full is opt-in via [modelState].
/// 2. CPU-only ONNX Runtime provider (NNAPI disabled).
/// 3. Strictly 16 kHz mono PCM16 input converted directly to Float32List.
/// 4. Immediate `Confirm.nextWord` confirmation + `due: true` early omissions.
class TilawaRecitationEngine implements RecitationEngine {
  TilawaRecitationEngine({
    required this._loadTilawa,
    required this._modelState,
  });

  final Future<Tilawa> Function() _loadTilawa;
  final TilawaModelState _modelState;

  final _events = StreamController<RecitationEngineEvent>.broadcast();
  final _mistakesById = <String, RecitationMistake>{};
  final _rtfWindow = Queue<double>();

  Tilawa? _tilawa;
  TilawaSession? _session;
  StreamSubscription<TilawaEvent>? _sub;

  RecitationSessionMode? _mode;
  RecitationPassage? _passage;
  RecitationWordRef? _lastConfirmedWord;

  int _completedTakesMs = 0;
  int _currentTakeSamples = 0;
  double _rollingRtf = 0;
  bool _paused = false;
  bool _active = false;
  bool _disposed = false;
  Future<void> _pushChain = Future<void>.value();

  /// Bumped whenever a take is abandoned without draining (resync,
  /// dispose, restart): events and queued audio frames stamped with an
  /// older generation are dropped, so nothing from a take the reader has
  /// jumped away from can reach listeners or the next take.
  int _generation = 0;

  /// True while [resync] is swapping takes; audio pushed meanwhile is
  /// the far-ahead recitation and is dropped, never replayed.
  bool _resyncing = false;

  /// Serializes start/pause/resume/resync/end/dispose so a pause or end
  /// requested mid-resync runs after the swap instead of racing it.
  Future<void> _lifecycle = Future<void>.value();

  Future<T> _serialized<T>(Future<T> Function() op) {
    final result = _lifecycle.then((_) => op());
    _lifecycle = result.then((_) {}, onError: (Object _) {});
    return result;
  }

  @override
  Stream<RecitationEngineEvent> get events => _events.stream;

  @override
  double get rollingRtf => _rollingRtf;

  @override
  int get elapsedAudioMs =>
      _completedTakesMs +
      ((_currentTakeSamples * 1000) ~/ RecitationEngine.sampleRate);

  @override
  bool get isPaused => _paused;

  @override
  bool get isActive => _active;

  @override
  Future<void> startMemorization(RecitationPassage passage) =>
      _serialized(() => _start(passage));

  @override
  Future<void> startFollowAlong() => _serialized(() => _start(null));

  Future<void> _start(RecitationPassage? passage) async {
    // A fresh session replaces any take still open (verse by verse
    // restarts per verse): close it without draining so its subscription
    // and pending events cannot leak into the new session.
    await _closeCurrentTake(drain: false);
    _mode = passage == null
        ? RecitationSessionMode.followAlong
        : RecitationSessionMode.memorization;
    _passage = passage;
    _completedTakesMs = 0;
    _currentTakeSamples = 0;
    _mistakesById.clear();
    _lastConfirmedWord = null;
    await _openTake(passage);
  }

  /// Restarts the take at [passage] (null: free recitation) without
  /// ending the logical session.
  ///
  /// Used when the reader jumped beyond the follow window: the SDK has
  /// internally followed them to the far passage, so merely ignoring
  /// its events would leave it desynced when they return to the cursor.
  /// The current take is closed WITHOUT draining — its pending events
  /// belong to the far recitation and must never reach listeners — and
  /// a new take opens scoped from the cursor. Recorded mistakes and
  /// elapsed-audio accounting are preserved; [_lastConfirmedWord] is
  /// forgotten so a later [resume] cannot restart from the far ayah.
  /// Audio pushed while the swap is in flight is dropped.
  Future<void> resync({RecitationPassage? passage}) => _serialized(() async {
    if (_disposed || !_active || _paused) return;
    _resyncing = true;
    try {
      await _closeCurrentTake(drain: false);
      _mode = passage == null
          ? RecitationSessionMode.followAlong
          : RecitationSessionMode.memorization;
      _passage = passage;
      _lastConfirmedWord = null;
      await _openTake(passage);
    } catch (_) {
      _active = false;
      rethrow;
    } finally {
      _resyncing = false;
    }
  });

  Future<void> _openTake(RecitationPassage? passage) async {
    if (_disposed) throw StateError('TilawaRecitationEngine is disposed');
    // Never overwrite a live take: its subscription would keep feeding
    // events from the abandoned session into this one.
    if (_session != null) await _closeCurrentTake(drain: false);
    _tilawa ??= await _loadTilawa();
    final policy = _modelState.toSessionPolicy();
    final session = passage != null
        ? await _tilawa!.startMemorization(
            Passage(
              surah: passage.surah,
              fromAyah: passage.fromAyah,
              toAyah: passage.toAyah,
            ),
            policy: policy,
          )
        : await _tilawa!.startFreeRecitation(policy: policy);

    _session = session;
    _active = true;
    _paused = false;
    _currentTakeSamples = 0;

    final generation = _generation;
    final baseOffset = _completedTakesMs;
    _sub = session.events.listen(
      (event) {
        if (generation != _generation) return;
        _handleTilawaEvent(event, baseOffset);
      },
      onError: (Object err, StackTrace st) {
        if (generation != _generation) return;
        if (!_events.isClosed) _events.addError(err, st);
      },
    );
  }

  void _handleTilawaEvent(TilawaEvent raw, int baseOffsetMs) {
    final mapped = TilawaEventMapper.mapEvent(raw, baseOffsetMs: baseOffsetMs);
    if (mapped == null) return;
    switch (mapped) {
      case RecitationPositionEvent(:final word):
        _lastConfirmedWord = word;
      case RecitationMistakeEvent(:final mistake):
        _mistakesById[mistake.id] = mistake;
      case RecitationRtfEvent _:
        break;
    }
    if (!_events.isClosed) _events.add(mapped);
  }

  @override
  Future<void> pushPcm16(Int16List samples) {
    if (!_active || _paused || _disposed || samples.isEmpty) {
      return Future<void>.value();
    }
    final chunkAudioMs = samples.length * 1000.0 / RecitationEngine.sampleRate;
    if (_resyncing) {
      // Far-ahead audio heard while the take is being swapped: drop it
      // (counted in the elapsed timeline, never fed to either take).
      _completedTakesMs += chunkAudioMs.round();
      return Future<void>.value();
    }
    final floats = pcm16ToFloat32(samples);
    final sampleCount = samples.length;
    final generation = _generation;
    _pushChain = _pushChain
        .then((_) async {
          if (_disposed) return;
          if (generation != _generation) {
            // Queued before a resync/restart abandoned its take: drop it
            // rather than replaying far-ahead audio into the new take.
            _completedTakesMs += chunkAudioMs.round();
            return;
          }
          final session = _session;
          if (session == null || session.isEnded) return;
          final sw = Stopwatch()..start();
          await session.pushAudio(
            floats,
            sampleRate: RecitationEngine.sampleRate,
          );
          sw.stop();

          _currentTakeSamples += sampleCount;
          final procMs = sw.elapsedMicroseconds / 1000.0;
          final rtf = chunkAudioMs > 0 ? procMs / chunkAudioMs : 0.0;
          _recordRtf(chunkAudioMs, procMs, rtf);
        })
        .catchError((Object err, StackTrace st) {
          if (!_events.isClosed && !_disposed) {
            _events.addError(err, st);
          }
        });
    return _pushChain;
  }

  void _recordRtf(double chunkAudioMs, double processingMs, double sampleRtf) {
    _rtfWindow.addLast(sampleRtf);
    while (_rtfWindow.length > 20) {
      _rtfWindow.removeFirst();
    }
    var sum = 0.0;
    for (final v in _rtfWindow) {
      sum += v;
    }
    _rollingRtf = _rtfWindow.isEmpty ? 0.0 : sum / _rtfWindow.length;
    if (kDebugMode) {
      debugPrint(
        '[TilawaRTF] chunk=${chunkAudioMs.toStringAsFixed(0)}ms '
        'proc=${processingMs.toStringAsFixed(1)}ms '
        'rollingRTF=${_rollingRtf.toStringAsFixed(3)}x',
      );
    }
    if (!_events.isClosed) {
      _events.add(
        RecitationRtfEvent(
          chunkAudioMs: chunkAudioMs,
          processingMs: processingMs,
          rollingRtf: _rollingRtf,
        ),
      );
    }
  }

  @override
  Future<void> pause() => _serialized(() async {
    if (!_active || _paused || _disposed) return;
    _paused = true;
    // End the current single-take Tilawa session cleanly so open mistakes settle
    // and resume() can start a seamless continuation take from the last word.
    await _closeCurrentTake(drain: true);
  });

  @override
  Future<void> resume() => _serialized(() async {
    if (!_active || !_paused || _disposed) return;
    RecitationPassage? nextPassage = _passage;
    if (_mode == RecitationSessionMode.memorization &&
        _passage != null &&
        _lastConfirmedWord != null &&
        _lastConfirmedWord!.surah == _passage!.surah &&
        _lastConfirmedWord!.ayah >= _passage!.fromAyah &&
        _lastConfirmedWord!.ayah <= _passage!.toAyah) {
      nextPassage = RecitationPassage(
        surah: _passage!.surah,
        fromAyah: _lastConfirmedWord!.ayah,
        toAyah: _passage!.toAyah,
      );
    }
    await _openTake(nextPassage);
  });

  @override
  Future<List<RecitationMistake>> end() => _serialized(() async {
    if (!_active) {
      return _confirmedMistakes();
    }
    _active = false;
    _paused = false;
    await _closeCurrentTake(drain: true);
    return _confirmedMistakes();
  });

  Future<void> _closeCurrentTake({required bool drain}) async {
    if (!drain) {
      // Abandoning the take: invalidate its listener and any queued
      // audio first, so nothing of it can surface after this point.
      _generation++;
    }
    // Wait for any in-flight PCM16 frames to finish queuing before draining.
    // (When not draining they drop themselves on the generation check.)
    await _pushChain;
    final baseOffset = _completedTakesMs;
    _completedTakesMs = elapsedAudioMs;
    _currentTakeSamples = 0;

    final session = _session;
    final sub = _sub;
    _session = null;
    _sub = null;

    // Unsubscribe before ending/disposing the session so drained events
    // are handled exactly once, from the list [TilawaSession.end]
    // returns, and no late event slips in beside them.
    await sub?.cancel();
    if (session != null) {
      try {
        if (drain && !session.isEnded) {
          final drained = await session.end();
          for (final e in drained) {
            _handleTilawaEvent(e, baseOffset);
          }
        }
      } catch (_) {}
      try {
        await session.dispose();
      } catch (_) {}
    }
  }

  List<RecitationMistake> _confirmedMistakes() => [
    for (final m in _mistakesById.values)
      if (m.state == RecitationMistakeState.confirmed ||
          (_modelState.countSelfCorrections &&
              m.state == RecitationMistakeState.resolved))
        m,
  ];

  @override
  Future<void> dispose() => _serialized(() async {
    if (_disposed) return;
    _disposed = true;
    _active = false;
    _paused = false;
    await _closeCurrentTake(drain: false);
    await _events.close();
  });
}
