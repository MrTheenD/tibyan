import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../data/session_audio_recorder.dart';
import '../data/tasmee_audio_capture.dart';
import '../data/tasmee_backend.dart';
import '../domain/expected_words.dart';
import '../domain/recitation_engine.dart';
import '../domain/spectrum.dart';
import '../domain/tilawa_mushaf_state.dart';
import 'tasmee_page.dart';
import 'tasmee_session_controller.dart';

/// Unified controller for an offline Tilawa v3/v5 recitation session.
///
/// Tees the 16 kHz mono PCM16 `AudioSource.UNPROCESSED` stream simultaneously to:
/// 1. [RecitationEngine] (Tilawa v3/v5 offline tracking & Tajweed checking)
/// 2. [SessionWavRecorder] (local WAV file for timestamped mistake playback & share)
/// 3. [SpectrumAnalyzer] (live waveform bands)
class TilawaSessionController extends ChangeNotifier {
  TilawaSessionController({
    required this.words,
    required this.engine,
    required this.microphone,
    this.sessionMode = RecitationSessionMode.memorization,
    this.passage,
    this.vibration = true,
    this.recordAudio = true,
  }) : mushafState = TilawaMushafState(
         words,
         hideVerses: sessionMode == RecitationSessionMode.memorization,
       );

  final List<ExpectedWord> words;
  final RecitationEngine engine;
  final TasmeeMicrophone microphone;
  final RecitationSessionMode sessionMode;
  final RecitationPassage? passage;
  final bool vibration;
  final bool recordAudio;

  final TilawaMushafState mushafState;
  final bands = ValueNotifier<List<double>>(List.filled(18, 0));
  final _spectrum = SpectrumAnalyzer();

  TasmeePhase _phase = TasmeePhase.ready;
  TasmeePhase get phase => _phase;

  String? error;
  String? audioFilePath;
  List<RecitationMistake> finalMistakes = const [];

  SessionWavRecorder? _wavRecorder;
  StreamSubscription<RecitationEngineEvent>? _engineSub;
  DateTime? _startedAt;
  DateTime? _endedAt;
  Duration _activeElapsed = Duration.zero;
  DateTime? _resumedAt;
  Timer? _clock;
  bool _disposed = false;
  bool _busy = false;

  DateTime? get startedAt => _startedAt;
  DateTime? get endedAt => _endedAt;

  Duration get elapsed => _resumedAt == null
      ? _activeElapsed
      : _activeElapsed + DateTime.now().difference(_resumedAt!);

  double get rollingRtf => engine.rollingRtf;

  int get currentPage {
    if (words.isEmpty) return 1;
    final idx = mushafState.cursor.clamp(0, words.length - 1);
    return words[idx].page;
  }

  TasmeePageState get pageState => TasmeePageState(
    statusOf: mushafState.statusOf,
    hinted: mushafState.hinted,
    pronunciationMistakes: mushafState.pronunciationMistakes,
    dueOmissions: mushafState.dueOmissions,
    cursor: _phase == TasmeePhase.finished ? null : mushafState.cursor,
    revealAll: _phase == TasmeePhase.finished,
  );

  Future<void> startOrResume() async {
    if (_busy || _disposed) return;
    if (_phase == TasmeePhase.listening ||
        _phase == TasmeePhase.finishing ||
        _phase == TasmeePhase.finished) {
      return;
    }
    _busy = true;
    error = null;
    try {
      if (_phase == TasmeePhase.paused) {
        await engine.resume();
      } else {
        _startedAt = DateTime.now();
        if (recordAudio) {
          _wavRecorder = await SessionWavRecorder.create();
          audioFilePath = _wavRecorder!.filePath;
        }
        _engineSub = engine.events.listen(
          _onEngineEvent,
          onError: (Object e, StackTrace _) {
            error = '$e';
            _notify();
          },
        );
        if (sessionMode == RecitationSessionMode.memorization &&
            passage != null) {
          await engine.startMemorization(passage!);
        } else {
          await engine.startFollowAlong();
        }
      }

      await microphone.start(
        onPcm: (_) {},
        onLevel: (_) {},
        onSpeechEnded: () {},
        onError: (e, _) {
          error = '$e';
          _notify();
        },
        onFrame: _onAudioFrame,
      );

      if (_disposed) return;
      _resumedAt = DateTime.now();
      _clock ??= Timer.periodic(const Duration(seconds: 1), (_) {
        if (_resumedAt != null) _notify();
      });
      _setPhase(TasmeePhase.listening);
    } on MicrophonePermissionDenied {
      _setPhase(TasmeePhase.micDenied);
    } catch (e) {
      error = '$e';
      _notify();
    } finally {
      _busy = false;
    }
  }

  void _onAudioFrame(Int16List frame) {
    if (_disposed || _phase != TasmeePhase.listening) return;
    final levels = _spectrum.add(frame);
    if (levels != null && !_disposed) bands.value = levels;
    // Tee 16 kHz mono PCM16 simultaneously to Tilawa and local WAV recorder.
    unawaited(engine.pushPcm16(frame));
    final rec = _wavRecorder;
    if (rec != null) {
      unawaited(rec.writePcm16(frame));
    }
  }

  void _onEngineEvent(RecitationEngineEvent event) {
    if (_disposed) return;
    final changed = mushafState.apply(event);
    if (event is RecitationMistakeEvent &&
        event.mistake.isVisible &&
        vibration) {
      unawaited(HapticFeedback.mediumImpact());
    }
    if (changed) _notify();
  }

  Future<void> pause() async {
    if (_phase != TasmeePhase.listening || _busy) return;
    _busy = true;
    try {
      if (_resumedAt != null) {
        _activeElapsed += DateTime.now().difference(_resumedAt!);
        _resumedAt = null;
      }
      await microphone.stop();
      _spectrum.reset();
      bands.value = List.filled(bands.value.length, 0);
      await engine.pause();
      _setPhase(TasmeePhase.paused);
    } finally {
      _busy = false;
    }
  }

  /// Reveals the next unrevealed word as a hint.
  void peekNextWord() {
    if (_phase == TasmeePhase.finished) return;
    if (mushafState.peekNextWord() != null) _notify();
  }

  /// Reveals all remaining words of the current ayah as a hint.
  void peekCurrentAyah() {
    if (_phase == TasmeePhase.finished) return;
    if (mushafState.peekCurrentAyah().isNotEmpty) _notify();
  }

  Future<void> end() async {
    if (_phase == TasmeePhase.finishing || _phase == TasmeePhase.finished) {
      return;
    }
    _setPhase(TasmeePhase.finishing);
    if (_resumedAt != null) {
      _activeElapsed += DateTime.now().difference(_resumedAt!);
      _resumedAt = null;
    }
    _clock?.cancel();
    _clock = null;
    await microphone.stop();
    _spectrum.reset();
    bands.value = List.filled(bands.value.length, 0);

    finalMistakes = await engine.end();
    if (_wavRecorder != null) {
      audioFilePath = await _wavRecorder!.finalize();
      _wavRecorder = null;
    }
    _endedAt = DateTime.now();
    _setPhase(TasmeePhase.finished);
  }

  void _setPhase(TasmeePhase next) {
    _phase = next;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _clock?.cancel();
    unawaited(_engineSub?.cancel());
    unawaited(microphone.dispose());
    unawaited(engine.dispose());
    if (_wavRecorder != null) {
      unawaited(_wavRecorder!.finalize());
      _wavRecorder = null;
    }
    bands.dispose();
    super.dispose();
  }
}
