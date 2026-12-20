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
    required Future<Tilawa> Function() loadTilawa,
    required TilawaModelState modelState,
  }) : _loadTilawa = loadTilawa,
       _modelState = modelState;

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

  @override
  Stream<RecitationEngineEvent> get events => _events.stream;

  @override
  double get rollingRtf => _rollingRtf;

  @override
  int get elapsedAudioMs =>
      _completedTakesMs + ((_currentTakeSamples * 1000) ~/ RecitationEngine.sampleRate);

  @override
  bool get isPaused => _paused;

  @override
  bool get isActive => _active;

  @override
  Future<void> startMemorization(RecitationPassage passage) async {
    _mode = RecitationSessionMode.memorization;
    _passage = passage;
    _completedTakesMs = 0;
    _currentTakeSamples = 0;
    _mistakesById.clear();
    await _openTake(passage);
  }

  @override
  Future<void> startFollowAlong() async {
    _mode = RecitationSessionMode.followAlong;
    _passage = null;
    _completedTakesMs = 0;
    _currentTakeSamples = 0;
    _mistakesById.clear();
    await _openTake(null);
  }

  Future<void> _openTake(RecitationPassage? passage) async {
    if (_disposed) throw StateError('TilawaRecitationEngine is disposed');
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

    final baseOffset = _completedTakesMs;
    _sub = session.events.listen(
      (event) => _handleTilawaEvent(event, baseOffset),
      onError: (Object err, StackTrace st) {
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
    final floats = pcm16ToFloat32(samples);
    final sampleCount = samples.length;
    _pushChain = _pushChain.then((_) async {
      if (_disposed) return;
      final session = _session;
      if (session == null || session.isEnded) return;
      final sw = Stopwatch()..start();
      await session.pushAudio(floats, sampleRate: RecitationEngine.sampleRate);
      sw.stop();

      _currentTakeSamples += sampleCount;
      final procMs = sw.elapsedMicroseconds / 1000.0;
      final rtf = chunkAudioMs > 0 ? procMs / chunkAudioMs : 0.0;
      _recordRtf(chunkAudioMs, procMs, rtf);
    }).catchError((Object err, StackTrace st) {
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
  Future<void> pause() async {
    if (!_active || _paused || _disposed) return;
    _paused = true;
    // End the current single-take Tilawa session cleanly so open mistakes settle
    // and resume() can start a seamless continuation take from the last word.
    await _closeCurrentTake(drain: true);
  }

  @override
  Future<void> resume() async {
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
  }

  @override
  Future<List<RecitationMistake>> end() async {
    if (!_active) {
      return _confirmedMistakes();
    }
    _active = false;
    _paused = false;
    await _closeCurrentTake(drain: true);
    return _confirmedMistakes();
  }

  Future<void> _closeCurrentTake({required bool drain}) async {
    // Wait for any in-flight PCM16 frames to finish queuing before draining.
    await _pushChain;
    final baseOffset = _completedTakesMs;
    _completedTakesMs = elapsedAudioMs;
    _currentTakeSamples = 0;

    final session = _session;
    final sub = _sub;
    _session = null;
    _sub = null;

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
    await sub?.cancel();
  }

  List<RecitationMistake> _confirmedMistakes() => [
    for (final m in _mistakesById.values)
      if (m.state == RecitationMistakeState.confirmed ||
          (_modelState.countSelfCorrections &&
              m.state == RecitationMistakeState.resolved))
        m,
  ];

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _active = false;
    _paused = false;
    await _closeCurrentTake(drain: false);
    await _events.close();
  }
}
