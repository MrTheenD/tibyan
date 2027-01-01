import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import '../data/model_store.dart';
import '../data/tasmee_audio_capture.dart';
import '../data/session_audio_recorder.dart';
import '../data/tasmee_backend.dart';
import '../data/tasmee_feedback.dart';
import '../data/tilawa_model_manager.dart';
import '../data/tilawa_recitation_engine.dart';
import '../domain/recitation_engine.dart';
import '../domain/alignment_engine.dart';
import '../domain/expected_words.dart';
import '../domain/follow_window.dart';
import '../domain/recitation_recognizer.dart';
import '../domain/spectrum.dart';
import '../domain/tasmee_report.dart';
import '../domain/tasmee_session_request.dart';
import '../domain/transcript_stabilizer.dart';
import '../domain/word_match.dart';

enum TasmeePhase {
  /// Looking for the model on the device.
  loading,

  /// The model is not on the device yet.
  needsModel,

  /// Ready; nothing heard yet.
  ready,

  /// The microphone is on (continuous, or a verse in verse by verse).
  listening,

  /// Continuous: paused by the reader. Verse by verse: between verses.
  paused,

  /// The microphone was refused.
  micDenied,

  /// The last words are being settled.
  finishing,
  finished,
}

/// One session of the audio tasmee: the microphone, the recogniser, the
/// alignment engine, and what the screen shows of them. No audio is kept:
/// samples go to the recogniser and the spectrum and are dropped.
class TasmeeSessionController extends ChangeNotifier {
  TasmeeSessionController({
    required this.request,
    required this.backend,
    required this.onError,
    required this.strictness,
    required this.toastSeconds,
    required this.vibration,
    this.tilawaManager,
    this.readTilawaState,
    this.dynamicStart = false,
    TasmeeFeedback? feedback,
  }) : _feedback = feedback ?? TasmeeFeedback(),
       engine = TasmeeEngine(
         request.words,
         options: TasmeeEngineOptions(
           strictness: strictness,
           onError: onError,
           // Only the next two words are listened to: jumping ahead
           // past unrecited ayahs must not reveal them (see
           // follow_window.dart). The Tilawa path gates its events the
           // same way in _onTilawaEvent/_applyTilawaMistake.
           followWindow: tasmeeFollowWindow,
         ),
       ) {
    _joiner = SegmentJoiner(
      similarity: engine.expectedSimilarity,
      threshold: strictness.threshold,
    );
    final seen = <int>{};
    for (final w in request.words) {
      if (seen.add(w.verseId)) _verseOrder.add(w.verseId);
      _wordIndexByCoord[(w.surah, w.ayah, w.word)] = w.index;
    }
  }

  final TasmeeSessionRequest request;
  final TasmeeBackend backend;
  final ErrorBehavior onError;
  final MatchStrictness strictness;
  final int toastSeconds;
  final bool vibration;
  final TasmeeEngine engine;
  final TilawaModelManager? tilawaManager;
  final TilawaModelState Function()? readTilawaState;
  final bool dynamicStart;
  int? _tilawaPassageSurah;
  final TasmeeFeedback _feedback;
  final Set<String> _alertedWordMistakeIds = <String>{};
  final Map<String, Timer> _suspectedMistakeTimers = <String, Timer>{};
  Duration get _suspectedConfirmDelay => switch (strictness) {
    MatchStrictness.strict => const Duration(milliseconds: 350),
    MatchStrictness.medium => const Duration(milliseconds: 900),
    MatchStrictness.lenient => const Duration(milliseconds: 1600),
  };

  /// Pre-seeds words already recited during voice search/follow-along so they
  /// stay revealed and count toward the Tasmee session from the first word.
  void seedRecitedSpan({
    required (int, int, int) startCoord,
    required (int, int, int) reachedCoord,
  }) {
    final startIdx = _wordIndexByCoord[startCoord];
    final reachedIdx = _wordIndexByCoord[reachedCoord];
    if (startIdx == null || reachedIdx == null || reachedIdx < startIdx) return;
    engine.anchorCursorAt(startIdx);
    engine.revealUpTo(reachedIdx);
    if (mode == TasmeeMode.verseByVerse && engine.cursor < words.length) {
      final verseId = words[engine.cursor].verseId;
      final versePos = _verseOrder.indexOf(verseId);
      if (versePos >= 0) _verseIndex = versePos;
    }
    _notify();
  }

  void _cancelSuspectedTimers() {
    for (final t in _suspectedMistakeTimers.values) {
      t.cancel();
    }
    _suspectedMistakeTimers.clear();
  }

  bool get usesTilawa =>
      tilawaManager != null &&
      (readTilawaState?.call().engineType ?? RecitationEngineType.tilawa) ==
          RecitationEngineType.tilawa;

  /// Joins words a cut between two segments split in two, before the
  /// engine sees them.
  late final SegmentJoiner _joiner;

  TasmeeMode get mode => request.mode;
  List<ExpectedWord> get words => request.words;

  TasmeePhase _phase = TasmeePhase.loading;
  TasmeePhase get phase => _phase;

  InstalledModel? _model;
  bool _tilawaReady = false;
  bool get modelReady => usesTilawa ? _tilawaReady : _model != null;

  /// Word indices flagged with Tilawa v5 Pronunciation / Tajweed issues (amber).
  final Map<int, RecitationMistake> pronunciationMistakes =
      <int, RecitationMistake>{};

  /// Latest Tilawa mistake (memorization or pronunciation) keyed by word index,
  /// enabling tap-to-inspect + timestamped audio replay on any flagged word.
  final Map<int, RecitationMistake> mistakesByWord = <int, RecitationMistake>{};

  final Map<String, RecitationMistake> _tilawaMistakesById =
      <String, RecitationMistake>{};

  /// All Tilawa mistakes recorded in this session (for Hifz Analytics persistence).
  List<RecitationMistake> get tilawaMistakes =>
      List.unmodifiable(_tilawaMistakesById.values);

  /// Word indices flagged early with `due: true` omissions.
  final Set<int> dueOmissions = <int>{};

  final Map<(int, int, int), int> _wordIndexByCoord = <(int, int, int), int>{};
  TilawaRecitationEngine? _tilawaEngine;

  /// A jump beyond the follow window is in progress: word-mistake
  /// feedback has fired for it and must not repeat until the reader is
  /// heard back inside the window (an accepted position, or a settled
  /// word on the legacy path).
  bool _farJumpEpisode = false;

  /// The Tilawa take swap currently in flight, if any.
  Future<void>? _tilawaResyncFuture;
  DateTime? _lastTilawaResyncAt;

  /// Continuing to recite the far passage must not restart the take
  /// over and over; a later jump after this interval may resync again.
  static const _tilawaResyncMinInterval = Duration(seconds: 4);
  StreamSubscription<RecitationEngineEvent>? _tilawaSub;
  SessionWavRecorder? _wavRecorder;
  String? recordedAudioPath;

  /// Words shown by the hint button.
  final hinted = <int>{};

  /// The live spectrum, about 30 times a second while listening.
  final bands = ValueNotifier<List<double>>(List.filled(18, 0));

  /// The result of the verse just finished, shown for [toastSeconds].
  VerseReport? _toast;
  VerseReport? get toast => _toast;
  Timer? _toastTimer;

  /// A failure to show (not the microphone: see [TasmeePhase.micDenied]).
  String? error;

  Duration _elapsed = Duration.zero;
  DateTime? _since;
  Timer? _clock;
  Duration get elapsed =>
      _since == null ? _elapsed : _elapsed + DateTime.now().difference(_since!);

  final _verseOrder = <int>[];

  /// Verse by verse: the verse to recite next (index into the range).
  int _verse = 0;

  RecitationRecognizer? _recognizer;
  TasmeeMicrophone? _mic;
  StreamSubscription<List<String>>? _words;
  StreamSubscription<RecognizerEvent>? _raw;

  /// Recogniser events so far (to know when it has gone quiet).
  int _events = 0;
  final _spectrum = SpectrumAnalyzer();
  bool _disposed = false;
  bool _busy = false;

  bool get stopToCorrect =>
      _phase == TasmeePhase.listening && engine.waitingAt != null;

  /// The verse being recited: the verse of the word the reader is on.
  int get currentVerseId {
    if (mode == TasmeeMode.verseByVerse) {
      return _verseOrder[_verse.clamp(0, _verseOrder.length - 1)];
    }
    final at = engine.waitingAt ?? engine.cursor;
    return words[at.clamp(0, words.length - 1)].verseId;
  }

  ExpectedWord get currentVerseFirst =>
      words.firstWhere((w) => w.verseId == currentVerseId);

  /// The word the reader is on (null when not listening or at the end).
  int? get cursorWord {
    if (_phase == TasmeePhase.finished) return null;
    var i = engine.cursor;
    while (i < words.length && hinted.contains(i)) {
      i++;
    }
    if (i >= words.length) return null;
    if (mode == TasmeeMode.verseByVerse && words[i].verseId != currentVerseId) {
      return null;
    }
    return i;
  }

  /// The page to show: the page of the word the reader is on.
  int get page {
    if (mode == TasmeeMode.verseByVerse && _phase != TasmeePhase.finished) {
      final at = cursorWord;
      return at != null ? words[at].page : currentVerseFirst.page;
    }
    final at = engine.waitingAt ?? engine.cursor;
    return words[at.clamp(0, words.length - 1)].page;
  }

  /// How much of the range is settled or shown, 0..1.
  double get progress {
    var done = 0;
    for (final w in words) {
      if (engine.statusOf(w.index).isSettled || hinted.contains(w.index)) {
        done++;
      }
    }
    return words.isEmpty ? 0 : done / words.length;
  }

  TasmeeReport get report => TasmeeReport.of(engine, hinted);

  /// Accuracy of the verse being recited, in percent (null before any of
  /// its words was judged).
  int? get currentAccuracy {
    final v = report.verse(currentVerseId)?.accuracy;
    return v == null ? null : (v * 100).round();
  }

  void _set(TasmeePhase p) {
    _phase = p;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  // -- the model -----------------------------------------------------------

  Future<void> load() async {
    if (usesTilawa) {
      final st = readTilawaState?.call();
      var ready = st?.isReadyOffline ?? false;
      if (tilawaManager != null &&
          (ready || (st?.hasAnyInstalledModel ?? false))) {
        ready = await tilawaManager!.verifyCacheOnDisk();
      }
      _tilawaReady = ready;
      _set(_tilawaReady ? TasmeePhase.ready : TasmeePhase.needsModel);
      return;
    }
    try {
      _model = await backend.installedModel();
    } catch (e) {
      error = '$e';
    }
    _set(_model == null ? TasmeePhase.needsModel : TasmeePhase.ready);
  }

  void tilawaModelReady() {
    _tilawaReady = true;
    if (_phase == TasmeePhase.needsModel) _set(TasmeePhase.ready);
  }

  void modelInstalled(InstalledModel model) {
    _model = model;
    if (_phase == TasmeePhase.needsModel) _set(TasmeePhase.ready);
  }

  // -- listening -----------------------------------------------------------

  /// Starts the session, resumes it, or (verse by verse) starts the next
  /// verse.
  Future<void> listen() async {
    if (_busy || !modelReady) return;
    if (_phase
        case TasmeePhase.listening ||
            TasmeePhase.finishing ||
            TasmeePhase.finished) {
      return;
    }
    _busy = true;
    error = null;
    // A fresh stretch of listening is a fresh far-jump episode.
    _farJumpEpisode = false;
    try {
      unawaited(_feedback.warmUp());
      Future<void> startMicWithRetry(Future<void> Function() run) async {
        try {
          await run();
        } on MicrophonePermissionDenied {
          rethrow;
        } catch (_) {
          await Future<void>.delayed(const Duration(milliseconds: 250));
          if (_disposed) return;
          await run();
        }
      }

      if (usesTilawa) {
        await _ensureTilawaEngine();
        final mic = _mic ??= backend.microphone();
        await startMicWithRetry(
          () => mic.start(
            onPcm: (_) {},
            onLevel: (_) {},
            onSpeechEnded: () {},
            onError: (e, _) {
              error = '$e';
              _notify();
            },
            onFrame: _onFrame,
          ),
        );
      } else {
        await _ensureRecognizer();
        final mic = _mic ??= backend.microphone();
        final recognizer = _recognizer!;
        await startMicWithRetry(
          () => mic.start(
            onPcm: recognizer.acceptAudio,
            onLevel: (_) {},
            onSpeechEnded: recognizer.endOfSpeech,
            onError: (e, _) {
              error = '$e';
              _notify();
            },
            onFrame: _onFrame,
          ),
        );
      }
      if (_disposed) return;
      _since = DateTime.now();
      _clock ??= Timer.periodic(const Duration(seconds: 1), (_) {
        if (_since != null) _notify();
      });
      _set(TasmeePhase.listening);
    } on MicrophonePermissionDenied {
      _set(TasmeePhase.micDenied);
    } catch (e) {
      error = '$e';
      _notify();
    } finally {
      _busy = false;
    }
  }

  Future<void> _ensureRecognizer() async {
    if (_recognizer != null) return;
    final recognizer = backend.recognizer(_model!);
    _recognizer = recognizer;
    _raw = recognizer.events.listen((_) => _events++, onError: (Object _) {});
    _words = settledWords(recognizer.events).listen(
      _accept,
      onError: (Object e, StackTrace _) {
        error = '$e';
        _notify();
      },
    );
    await recognizer.start();
  }

  Future<void> _ensureTilawaEngine() async {
    if (_tilawaEngine != null) {
      if (mode == TasmeeMode.verseByVerse) {
        final v = currentVerseFirst;
        await _tilawaEngine!.startMemorization(
          RecitationPassage(surah: v.surah, fromAyah: v.ayah, toAyah: v.ayah),
        );
      } else {
        await _tilawaEngine!.resume();
      }
      return;
    }
    final manager = tilawaManager!;
    final modelState = readTilawaState?.call() ?? const TilawaModelState();
    final tEngine = TilawaRecitationEngine(
      loadTilawa: manager.ensureReady,
      modelState: modelState,
    );
    _tilawaEngine = tEngine;
    _tilawaSub = tEngine.events.listen(
      _onTilawaEvent,
      onError: (Object e, StackTrace _) {
        error = '$e';
        _notify();
      },
    );
    try {
      final recorder = await SessionWavRecorder.create();
      _wavRecorder = recorder;
      recordedAudioPath = recorder.filePath;
    } catch (_) {
      // Best-effort local WAV teeing; never block recitation.
    }
    if (mode == TasmeeMode.verseByVerse && words.isNotEmpty) {
      final v = currentVerseFirst;
      _tilawaPassageSurah = v.surah;
      await tEngine.startMemorization(
        RecitationPassage(surah: v.surah, fromAyah: v.ayah, toAyah: v.ayah),
      );
    } else if (words.isNotEmpty) {
      final passage = _passageForIndex(engine.cursor);
      _tilawaPassageSurah = passage.surah;
      await tEngine.startMemorization(passage);
    } else {
      await tEngine.startFollowAlong();
    }
  }

  void _onTilawaEvent(RecitationEngineEvent event) {
    if (_disposed || _phase == TasmeePhase.finished) return;
    _events++;
    switch (event) {
      case RecitationPositionEvent(:final word):
        final idx = _wordIndexByCoord[(word.surah, word.ayah, word.word)];
        if (idx != null &&
            dynamicStart &&
            engine.cursor == 0 &&
            words[idx].page == words.first.page &&
            isBeyondFollowWindow(cursor: engine.cursor, index: idx)) {
          // Inline Mushaf Tasmee: reader started at a later ayah on the
          // starting page (e.g. skipping a partial leading verse tail).
          var verseStart = idx;
          while (verseStart > 0 &&
              words[verseStart - 1].verseId == words[idx].verseId) {
            verseStart--;
          }
          engine.anchorCursorAt(verseStart);
        }
        if (idx != null &&
            isBeyondFollowWindow(cursor: engine.cursor, index: idx)) {
          // Beyond the next two words: the reader skipped ahead (for
          // example two or three ayahs) and recited there. Nothing
          // between the cursor and there was recited, so nothing is
          // revealed, settled, or completed; the take is resynced to
          // the cursor.
          _onFarTilawaJump();
          return;
        }
        if (idx != null) {
          // In stop-to-correct mode, stay on the waiting word until it is
          // corrected or explicitly skipped.
          final waiting = engine.waitingAt;
          if (waiting != null && idx > waiting) {
            return;
          }
          _farJumpEpisode = false;
          if (waiting != null && idx == waiting) {
            engine.applyExternalStatus(
              idx,
              WordStatus.correctedAfterError,
              advanceCursor: true,
            );
            if (_phase == TasmeePhase.listening) {
              unawaited(_feedback.onWordCorrected(vibrate: vibration));
            }
          } else {
            engine.revealUpTo(idx);
          }
          if (mode == TasmeeMode.verseByVerse) {
            final indices = words.where((w) => w.verseId == currentVerseId);
            if (_phase == TasmeePhase.listening &&
                indices.every((w) => engine.statusOf(w.index).isSettled)) {
              unawaited(finishVerse());
            }
          } else if (engine.isComplete && _phase == TasmeePhase.listening) {
            unawaited(end());
          } else if (engine.cursor < words.length &&
              _tilawaPassageSurah != null &&
              words[engine.cursor].surah != _tilawaPassageSurah) {
            // Crossed into the next surah: seamlessly switch Tilawa's
            // memorization passage to the new surah.
            _maybeResyncTilawa(force: true);
          }
          _notify();
        }
      case RecitationMistakeEvent(:final mistake):
        _applyTilawaMistake(mistake);
      default:
        break;
    }
  }

  /// A Tilawa position beyond the follow window: one word-mistake
  /// feedback per episode, and the take is restarted scoped from the
  /// cursor word's ayah — the SDK has internally followed the reader
  /// to the far passage, so ignoring its events alone would leave it
  /// desynced when they come back to the cursor.
  void _onFarTilawaJump() {
    if (_phase != TasmeePhase.listening) return;
    if (!_farJumpEpisode) {
      _farJumpEpisode = true;
      unawaited(_feedback.onWordMistake(vibrate: vibration));
    }
    _maybeResyncTilawa();
  }

  void _maybeResyncTilawa({bool force = false}) {
    if (_tilawaEngine == null || _tilawaResyncFuture != null) return;
    final last = _lastTilawaResyncAt;
    if (!force &&
        last != null &&
        DateTime.now().difference(last) < _tilawaResyncMinInterval) {
      return;
    }
    final future = _resyncTilawaToCursor();
    _tilawaResyncFuture = future;
    unawaited(
      future.whenComplete(() {
        if (identical(_tilawaResyncFuture, future)) {
          _tilawaResyncFuture = null;
        }
      }),
    );
  }

  RecitationPassage _passageForIndex(int index) {
    final i = index.clamp(0, words.length - 1);
    final at = words[i];
    var lastAyah = at.ayah;
    for (var j = i; j < words.length && words[j].surah == at.surah; j++) {
      if (words[j].ayah > lastAyah) lastAyah = words[j].ayah;
    }
    return RecitationPassage(
      surah: at.surah,
      fromAyah: at.ayah,
      toAyah: lastAyah,
    );
  }

  Future<void> _resyncTilawaToCursor() async {
    final tEngine = _tilawaEngine;
    if (tEngine == null || words.isEmpty) return;
    final cursor = engine.cursor;
    if (cursor >= words.length) return;
    final at = words[cursor];
    if (mode == TasmeeMode.verseByVerse && at.verseId != currentVerseId) {
      // The cursor already stands in the next verse; finishing this
      // verse starts its take anyway.
      return;
    }
    _lastTilawaResyncAt = DateTime.now();
    try {
      if (mode == TasmeeMode.verseByVerse) {
        _tilawaPassageSurah = at.surah;
        await tEngine.resync(
          passage: RecitationPassage(
            surah: at.surah,
            fromAyah: at.ayah,
            toAyah: at.ayah,
          ),
        );
      } else {
        final passage = _passageForIndex(cursor);
        _tilawaPassageSurah = passage.surah;
        await tEngine.resync(passage: passage);
      }
    } catch (e) {
      if (!_disposed) {
        error = '$e';
        _notify();
      }
    }
  }

  void _applyTilawaMistake(RecitationMistake mistake) {
    final idx =
        _wordIndexByCoord[(
          mistake.location.surah,
          mistake.location.ayah,
          mistake.location.word,
        )];
    if (idx == null) return;
    // A mistake beyond the follow window belongs to the far passage
    // the reader jumped to: ignored entirely — no status, no storage,
    // no feedback (the far-jump feedback covers it). One already
    // accepted in-window still resolves normally after the cursor has
    // moved past it.
    final isKnown = _tilawaMistakesById.containsKey(mistake.id);
    if (!isKnown) {
      if (isBeyondFollowWindow(cursor: engine.cursor, index: idx)) {
        return;
      }
      // After a far jump (e.g. skipping 3 ayahs) or while the cursor word
      // is already flagged as wrong/skipped, ignore cascading mistakes ahead
      // of the cursor so it persists on the same wrong word and never
      // unpeeks the ayahs in between.
      if (_farJumpEpisode && idx > engine.cursor) {
        return;
      }
      if (mistake.category == RecitationErrorCategory.memorization &&
          engine.cursor < words.length &&
          engine.statusOf(engine.cursor).isError &&
          idx > engine.cursor) {
        return;
      }
    }
    if (mistake.isResolved) {
      _tilawaMistakesById.remove(mistake.id);
    } else if (mistake.isVisible) {
      _tilawaMistakesById[mistake.id] = mistake;
      mistakesByWord[idx] = mistake;
    }
    final isListening = _phase == TasmeePhase.listening;
    if (mistake.category == RecitationErrorCategory.pronunciation) {
      // In medium/lenient modes, Tajweed/harakat mistakes do not trigger alerts;
      // in strict (aggressive) mode, alert on visible pronunciation mistakes too.
      if (mistake.isResolved) {
        pronunciationMistakes.remove(idx);
        final wasAlerted = _alertedWordMistakeIds.remove(mistake.id);
        if (isListening && wasAlerted) {
          unawaited(_feedback.onWordCorrected(vibrate: vibration));
        }
      } else if (mistake.isVisible) {
        pronunciationMistakes[idx] = mistake;
        if (engine.statusOf(idx) == WordStatus.hidden) {
          engine.applyExternalStatus(idx, WordStatus.correct);
        }
        if (strictness == MatchStrictness.strict &&
            isListening &&
            _alertedWordMistakeIds.add(mistake.id)) {
          unawaited(_feedback.onWordMistake(vibrate: vibration));
        }
      }
    } else if (mistake.isResolved) {
      _suspectedMistakeTimers.remove(mistake.id)?.cancel();
      dueOmissions.remove(idx);
      final wasError =
          _alertedWordMistakeIds.remove(mistake.id) ||
          engine.statusOf(idx).isError;
      engine.applyExternalStatus(idx, WordStatus.correctedAfterError);
      if (isListening && wasError) {
        unawaited(_feedback.onWordCorrected(vibrate: vibration));
      }
    } else if (mistake.due &&
        mistake.state == RecitationMistakeState.suspected) {
      _suspectedMistakeTimers.remove(mistake.id)?.cancel();
      dueOmissions.add(idx);
      engine.applyExternalStatus(idx, WordStatus.skipped, advanceCursor: false);
      if (isListening && _alertedWordMistakeIds.add(mistake.id)) {
        unawaited(_feedback.onWordMistake(vibrate: vibration));
      }
    } else if (mistake.isVisible) {
      _suspectedMistakeTimers.remove(mistake.id)?.cancel();
      dueOmissions.remove(idx);
      engine.applyExternalStatus(
        idx,
        mistake.errorClass == 'omitted_word' ||
                mistake.errorClass == 'skipped_passage'
            ? WordStatus.skipped
            : WordStatus.wrong,
        heard: mistake.observedPhonemes,
        advanceCursor: false,
      );
      if (isListening && _alertedWordMistakeIds.add(mistake.id)) {
        unawaited(_feedback.onWordMistake(vibrate: vibration));
      }
    } else if (mistake.state == RecitationMistakeState.suspected &&
        isListening) {
      // With Confirm.nextWord, a wrong word stays suspected indefinitely if
      // the reciter pauses waiting for feedback. Promote it after a short
      // grace window unless resolved or confirmed sooner.
      _suspectedMistakeTimers[mistake.id] ??= Timer(_suspectedConfirmDelay, () {
        _suspectedMistakeTimers.remove(mistake.id);
        if (_disposed || _phase != TasmeePhase.listening) return;
        if (isBeyondFollowWindow(cursor: engine.cursor, index: idx)) return;
        if (engine.statusOf(idx) == WordStatus.correct ||
            engine.statusOf(idx) == WordStatus.correctedAfterError) {
          return;
        }
        final confirmed = mistake.copyWith(
          state: RecitationMistakeState.confirmed,
        );
        _tilawaMistakesById[mistake.id] = confirmed;
        mistakesByWord[idx] = confirmed;
        engine.applyExternalStatus(
          idx,
          mistake.errorClass == 'omitted_word' ||
                  mistake.errorClass == 'skipped_passage'
              ? WordStatus.skipped
              : WordStatus.wrong,
          heard: mistake.observedPhonemes,
          advanceCursor: false,
        );
        if (_alertedWordMistakeIds.add(mistake.id)) {
          unawaited(_feedback.onWordMistake(vibrate: vibration));
        }
        _notify();
      });
    }
    _notify();
  }

  void _onFrame(Int16List frame) {
    final levels = _spectrum.add(frame);
    if (levels != null && !_disposed) bands.value = levels;
    if (usesTilawa && _phase == TasmeePhase.listening) {
      unawaited(_wavRecorder?.writePcm16(frame));
      unawaited(_tilawaEngine?.pushPcm16(frame));
    }
  }

  void _accept(List<String> heard) {
    if (_disposed || heard.isEmpty) return;
    if (_phase == TasmeePhase.finished) return;
    _react(engine.addWords(_joiner.add(heard)));
    if (mode == TasmeeMode.verseByVerse) {
      final indices = words.where((w) => w.verseId == currentVerseId);
      if (_phase == TasmeePhase.listening &&
          indices.every((w) => engine.statusOf(w.index).isSettled)) {
        unawaited(finishVerse());
      }
    } else if (engine.isComplete && _phase == TasmeePhase.listening) {
      unawaited(end());
    }
    _notify();
  }

  void _react(List<TasmeeEvent> events) {
    final isListening = _phase == TasmeePhase.listening;
    for (final e in events) {
      // Back inside the follow window: the next jump may alert again.
      if (e is WordSettled) _farJumpEpisode = false;
      switch (e) {
        case IgnoredWord(:final reason) when reason == IgnoredReason.farAhead:
          if (isListening && !_farJumpEpisode) {
            _farJumpEpisode = true;
            unawaited(_feedback.onWordMistake(vibrate: vibration));
          }
        case WordSettled(:final status) when status.isError:
          if (isListening) {
            unawaited(_feedback.onWordMistake(vibrate: vibration));
          }
        case WordSettled(:final status)
            when status == WordStatus.correctedAfterError:
          if (isListening) {
            unawaited(_feedback.onWordCorrected(vibrate: vibration));
          }
        case VerseCompleted(:final score) when mode == TasmeeMode.continuous:
          _showToast(score.verseId);
        default:
          break;
      }
    }
  }

  void _showToast(int verseId) {
    _toast = report.verse(verseId);
    _toastTimer?.cancel();
    _toastTimer = Timer(Duration(seconds: toastSeconds), () {
      _toast = null;
      _notify();
    });
  }

  Future<void> _stopMic() async {
    if (_since != null) {
      _elapsed += DateTime.now().difference(_since!);
      _since = null;
    }
    await _mic?.stop();
    _spectrum.reset();
    bands.value = List.filled(bands.value.length, 0);
  }

  /// Waits for the recogniser to give back what it was still working on:
  /// until nothing has come for [_quietSteps] steps in a row, at most
  /// [_flushSteps] steps (about 0.8 s and 4 s).
  Future<void> _flush() async {
    const step = Duration(milliseconds: 150);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    var seen = _events;
    var quiet = 0;
    for (var i = 0; i < _flushSteps && !_disposed; i++) {
      if (quiet >= _quietSteps) break;
      await Future<void>.delayed(step);
      if (_events == seen) {
        quiet++;
      } else {
        seen = _events;
        quiet = 0;
      }
    }
  }

  static const _quietSteps = 5;
  static const _flushSteps = 23;

  Future<void> pause() async {
    _cancelSuspectedTimers();
    if (_phase != TasmeePhase.listening || mode != TasmeeMode.continuous) {
      return;
    }
    _set(TasmeePhase.paused);
    await _stopMic();
    if (usesTilawa && _farJumpEpisode) {
      // Land the take back at the cursor before pausing, so resume()
      // cannot restart it from the far ayah the reader jumped to.
      _maybeResyncTilawa(force: true);
      await _tilawaResyncFuture;
      _farJumpEpisode = false;
    }
    await _tilawaEngine?.pause();
    _notify();
  }

  /// Verse by verse: the reader is done with the verse (or it was all
  /// heard). Its words not reached count as skipped; the next verse waits.
  Future<void> finishVerse() async {
    if (mode != TasmeeMode.verseByVerse ||
        _phase != TasmeePhase.listening ||
        _busy) {
      return;
    }
    _busy = true;
    try {
      _set(TasmeePhase.paused);
      await _stopMic();
      if (usesTilawa) {
        await _tilawaEngine?.pause();
      } else {
        await _flush();
        _react(engine.addWords(_joiner.flush()));
      }
      final verseId = currentVerseId;
      _react(engine.finishVerse(verseId));
      _showToast(verseId);
      _verse++;
      if (_verse >= _verseOrder.length) {
        _verse = _verseOrder.length - 1;
        _busy = false;
        await end();
        return;
      }
      _notify();
    } finally {
      _busy = false;
    }
  }

  /// The hint: shows the next word not reached yet, counted apart.
  void hint() {
    if (_phase == TasmeePhase.finished) return;
    final at = cursorWord;
    if (at == null) return;
    hinted.add(at);
    _notify();
  }

  /// Stop to correct: give up on the word waited on, and go on.
  void skipWaiting() {
    _react(engine.skipWaiting());
    _notify();
  }

  /// Ends the session: drains Tilawa & finalizes WAV before settling the report.
  Future<void> end() async {
    _cancelSuspectedTimers();
    if (_phase case TasmeePhase.finishing || TasmeePhase.finished) return;
    final wasListening = _phase == TasmeePhase.listening;
    _set(TasmeePhase.finishing);
    await _stopMic();
    if (usesTilawa) {
      // Drain Tilawa & finalize WAV BEFORE marking finished so late mistakes
      // and the finalized WAV file are available to SummarySheet & analytics.
      final tEngine = _tilawaEngine;
      if (tEngine != null) {
        try {
          final finalMistakes = await tEngine.end();
          for (final m in finalMistakes) {
            _applyTilawaMistake(m);
          }
        } catch (_) {}
      }
      final wav = _wavRecorder;
      _wavRecorder = null;
      if (wav != null) {
        try {
          recordedAudioPath = await wav.finalize();
        } catch (_) {}
      }
    } else {
      if (wasListening) await _flush();
      engine.addWords(_joiner.flush());
    }
    engine.finish();
    _toastTimer?.cancel();
    _toast = null;
    _clock?.cancel();
    _clock = null;
    _set(TasmeePhase.finished);
    await _release();
  }

  Future<void> _release() async {
    final words = _words, raw = _raw, mic = _mic, recognizer = _recognizer;
    final tSub = _tilawaSub, tEngine = _tilawaEngine, wav = _wavRecorder;
    _words = null;
    _raw = null;
    _mic = null;
    _recognizer = null;
    _tilawaSub = null;
    _tilawaEngine = null;
    _wavRecorder = null;
    await mic?.dispose();
    if (tEngine != null) {
      try {
        await tEngine.end();
      } catch (_) {}
      await tEngine.dispose();
    }
    if (wav != null) {
      try {
        await wav.finalize();
      } catch (_) {}
    }
    // Closing the recogniser ends its events, and so both listeners.
    await recognizer?.dispose();
    unawaited(tSub?.cancel());
    unawaited(words?.cancel());
    unawaited(raw?.cancel());
  }

  @visibleForTesting
  void handleTilawaEventForTest(
    RecitationEngineEvent event, {
    TasmeePhase? phase,
  }) {
    if (phase != null) _phase = phase;
    _onTilawaEvent(event);
  }

  @override
  void dispose() {
    _disposed = true;
    _clock?.cancel();
    _toastTimer?.cancel();
    unawaited(_feedback.dispose());
    unawaited(_release());
    bands.dispose();
    super.dispose();
  }
}
