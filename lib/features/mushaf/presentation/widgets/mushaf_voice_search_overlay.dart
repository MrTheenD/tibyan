import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/settings/app_settings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../hifz/data/tilawa_analytics_repository.dart';
import '../../../search/search_screen.dart' show allAyahsProvider;
import '../../../search/voice_ayah_matcher.dart';
import '../../../tasmee/data/tasmee_audio_capture.dart';
import '../../../tasmee/data/tasmee_backend.dart';
import '../../../tasmee/data/tilawa_model_manager.dart';
import '../../../tasmee/data/tilawa_recitation_engine.dart';
import '../../../tasmee/domain/recitation_engine.dart';
import '../../../tasmee/domain/recitation_recognizer.dart';
import '../../../tasmee/domain/spectrum.dart';
import '../../data/mushaf_repository.dart';
import '../../mushaf_providers.dart';
import 'illuminated_frame.dart' show NumberFormatter;

enum _VoiceOverlayPhase { initializing, listening, disambiguating, following }

/// Overlay on the Mushaf screen for live voice ayah search and follow-along.
///
/// Uses the recognition engine selected in Settings (Tilawa Lite/Full or
/// Sherpa-ONNX):
/// - Shows dynamic live soundwaves while listening to the user's recitation.
/// - Handles multiple ayahs sharing the same opening 2–3 words that diverge
///   later as the user continues reciting.
/// - After 1.5 seconds of silence:
///   - If exactly 1 ayah matches, flips the Mushaf to that ayah inside its
///     surah and stays active in a compact top pill to keep up if the user
///     continues reciting.
///   - If more than 1 ayah matches, displays every candidate with its ayah
///     text, ayah number, surah name, and page number; tapping one flips to
///     that ayah and continues following recitation.
class MushafVoiceSearchOverlay extends ConsumerStatefulWidget {
  const MushafVoiceSearchOverlay({
    super.key,
    required this.onNavigateToAyah,
    required this.onFollowAyah,
    required this.onClose,
    this.isPageHidden = false,
    this.onTogglePeek,
  });

  /// Called when a single ayah is resolved (auto after 1.5 s pause or tapped
  /// from the multi-match list).
  final Future<void> Function(
    VoiceAyahCandidate candidate, {
    required bool keepListening,
  })
  onNavigateToAyah;

  /// Called continuously as the user keeps reciting in follow-along mode.
  final void Function(VoiceAyahCandidate candidate) onFollowAyah;

  /// Closes the overlay and stops audio capture.
  final VoidCallback onClose;

  /// Current Mushaf hide/peek state so the compact follow pill can also show
  /// a quick Peek / Unpeek toggle.
  final bool isPageHidden;
  final VoidCallback? onTogglePeek;

  @override
  ConsumerState<MushafVoiceSearchOverlay> createState() =>
      _MushafVoiceSearchOverlayState();
}

class _MushafVoiceSearchOverlayState
    extends ConsumerState<MushafVoiceSearchOverlay>
    with SingleTickerProviderStateMixin {
  static const _silenceDuration = Duration(milliseconds: 1500);
  static const _speechRmsThreshold = 0.015;

  final _capture = TasmeeAudioCapture();
  final _spectrum = SpectrumAnalyzer();
  final _bands = ValueNotifier<List<double>>(List<double>.filled(18, 0));

  late final AnimationController _waveTicker;

  VoiceAyahMatcher? _matcher;
  TilawaRecitationEngine? _tilawaEngine;
  StreamSubscription<RecitationEngineEvent>? _tilawaSub;
  RecitationRecognizer? _sherpaRecognizer;
  StreamSubscription<RecognizerEvent>? _sherpaSub;

  Timer? _silenceTimer;
  Timer? _sherpaFlushTimer;

  _VoiceOverlayPhase _phase = _VoiceOverlayPhase.initializing;
  bool _micDenied = false;
  bool _needsModelDownload = false;
  bool _hasHeardSpeech = false;
  bool _usingSherpa = false;
  String? _error;
  String _heardTranscript = '';

  List<VoiceAyahCandidate> _candidates = const [];
  VoiceAyahCandidate? _lockedAyah;

  @override
  void initState() {
    super.initState();
    _waveTicker = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
    unawaited(_initializeAndListen());
  }

  Future<VoiceAyahMatcher> _buildMatcher() async {
    final existing = _matcher;
    if (existing != null) return existing;
    final ayahsMap = await ref.read(allAyahsProvider.future);
    final surahs = await ref.read(surahsProvider.future);
    final edition = ref.read(editionProvider);
    final riwaya = edition.isRiwaya
        ? await ref.read(riwayaDataProvider.future)
        : null;
    final matcher = VoiceAyahMatcher.fromRows(
      ayahsMap.values,
      surahs,
      pageOf: (row) {
        if (riwaya != null) {
          final k = riwaya.fromHafs(row.surah, row.number);
          return riwaya.pageOf(k.surah, k.ayah);
        }
        return row.pageIn(edition);
      },
    );
    _matcher = matcher;
    return matcher;
  }

  Future<void> _initializeAndListen() async {
    if (mounted) {
      setState(() {
        _phase = _VoiceOverlayPhase.initializing;
        _error = null;
        _micDenied = false;
        _needsModelDownload = false;
        _hasHeardSpeech = false;
        _heardTranscript = '';
        _candidates = const [];
        _lockedAyah = null;
      });
    }
    _cancelTimers();
    await _stopEngines();

    try {
      await _buildMatcher();
      if (!mounted) return;

      final modelState = ref.read(tilawaModelManagerProvider);
      final edition = ref.read(editionProvider);
      final preferSherpa =
          modelState.engineType == RecitationEngineType.sherpa ||
          edition.isRiwaya;

      if (preferSherpa) {
        final backend = ref.read(tasmeeBackendProvider);
        final installed = await backend.installedModel();
        if (!mounted) return;
        if (installed == null) {
          // Fall back to Tilawa on Hafs if Sherpa isn't downloaded yet, else
          // prompt user to download the model.
          if (!edition.isRiwaya) {
            await _startTilawa(modelState);
          } else {
            setState(() {
              _needsModelDownload = true;
              _phase = _VoiceOverlayPhase.listening;
            });
            return;
          }
        } else {
          await _startSherpa(backend, installed);
        }
      } else {
        await _startTilawa(modelState);
      }

      if (!mounted) return;
      try {
        await _capture.start(
          onPcm: _onSpeechPcm,
          onLevel: _onAudioLevel,
          onSpeechEnded: _onSpeechEnded,
          onError: (e, _) => _onError(e),
          onFrame: _onAudioFrame,
        );
      } on MicrophonePermissionDenied {
        rethrow;
      } catch (_) {
        await Future<void>.delayed(const Duration(milliseconds: 250));
        if (!mounted) return;
        await _capture.start(
          onPcm: _onSpeechPcm,
          onLevel: _onAudioLevel,
          onSpeechEnded: _onSpeechEnded,
          onError: (e, _) => _onError(e),
          onFrame: _onAudioFrame,
        );
      }
      if (mounted) {
        setState(() => _phase = _VoiceOverlayPhase.listening);
      }
    } on MicrophonePermissionDenied {
      if (mounted) {
        setState(() {
          _micDenied = true;
          _phase = _VoiceOverlayPhase.listening;
        });
      }
    } catch (e) {
      _onError(e);
    }
  }

  Future<void> _startTilawa(TilawaModelState modelState) async {
    _usingSherpa = false;
    final manager = ref.read(tilawaModelManagerProvider.notifier);
    final engine = TilawaRecitationEngine(
      loadTilawa: manager.ensureReady,
      modelState: modelState,
    );
    _tilawaEngine = engine;
    _tilawaSub = engine.events.listen(_onTilawaEvent, onError: _onError);
    await engine.startFollowAlong();
  }

  Future<void> _startSherpa(TasmeeBackend backend, dynamic installed) async {
    _usingSherpa = true;
    final rec = backend.recognizer(installed);
    _sherpaRecognizer = rec;
    _sherpaSub = rec.events.listen(_onSherpaEvent, onError: _onError);
    await rec.start();
  }

  void _onAudioFrame(Int16List frame) {
    final levels = _spectrum.add(frame);
    if (levels != null && mounted) {
      final prev = _bands.value;
      final smoothed = List<double>.generate(
        levels.length,
        (i) =>
            i < prev.length ? (prev[i] * 0.45 + levels[i] * 0.55) : levels[i],
        growable: false,
      );
      _bands.value = smoothed;
    }
    if (!_usingSherpa) {
      unawaited(_tilawaEngine?.pushPcm16(frame));
    }
  }

  void _onSpeechPcm(Int16List pcm) {
    if (_usingSherpa) {
      _sherpaRecognizer?.acceptAudio(pcm);
    }
  }

  void _onAudioLevel(double rms) {
    if (rms >= _speechRmsThreshold) {
      _hasHeardSpeech = true;
    }
  }

  void _onSpeechEnded() {
    if (_usingSherpa) {
      _sherpaRecognizer?.endOfSpeech();
    }
    if (_hasHeardSpeech &&
        (_phase == _VoiceOverlayPhase.listening ||
            _phase == _VoiceOverlayPhase.disambiguating)) {
      _resetSilenceTimer();
    }
  }

  void _resetSilenceTimer() {
    _silenceTimer?.cancel();
    _silenceTimer = Timer(_silenceDuration, _onSilenceTimeout);
  }

  void _onTilawaEvent(RecitationEngineEvent event) {
    if (event is! RecitationPositionEvent || !mounted) return;
    final matcher = _matcher;
    if (matcher == null) return;

    _hasHeardSpeech = true;

    if (_phase == _VoiceOverlayPhase.following) {
      final next = matcher.candidateOf(event.word.surah, event.word.ayah);
      if (next != null &&
          (_lockedAyah?.surah != next.surah ||
              _lockedAyah?.ayah != next.ayah)) {
        setState(() => _lockedAyah = next);
        widget.onFollowAyah(next);
      }
      return;
    }

    // Searching / disambiguating: expand the recited prefix up to word.word
    // across the whole Quran so ayahs sharing the first 2–3 words are all
    // captured until the recitation diverges.
    final hits = matcher.expandTilawaPosition(
      word: event.word,
      observed: event.observed,
    );
    if (hits.isEmpty) return;

    final entry = matcher.entryOf(event.word.surah, event.word.ayah);
    final previewPrefix = entry == null
        ? ''
        : entry.ayahText
              .split(' ')
              .where((w) => w.isNotEmpty && w != '۞')
              .take(event.word.word.clamp(1, 20))
              .join(' ');

    setState(() {
      _candidates = hits;
      if (previewPrefix.isNotEmpty) _heardTranscript = previewPrefix;
    });
    _resetSilenceTimer();
  }

  void _onSherpaEvent(RecognizerEvent event) {
    if (!mounted) return;
    final matcher = _matcher;
    if (matcher == null) return;
    final text = event.text.trim();
    if (text.isEmpty) return;

    _hasHeardSpeech = true;

    if (_phase == _VoiceOverlayPhase.following) {
      final cur = _lockedAyah;
      if (cur == null) return;
      final next = matcher.matchContinuation(
        transcript: text,
        currentSurah: cur.surah,
        currentAyah: cur.ayah,
      );
      if (next != null && (next.surah != cur.surah || next.ayah != cur.ayah)) {
        setState(() => _lockedAyah = next);
        widget.onFollowAyah(next);
      }
      return;
    }

    // Accumulate finalized segments with latest partial so multi-word
    // recitation stays intact while searching.
    final query = event is FinalTranscript
        ? (_heardTranscript.isEmpty ? text : '$_heardTranscript $text').trim()
        : text;
    final hits = matcher.matchTranscript(query);
    setState(() {
      _heardTranscript = query;
      if (hits.isNotEmpty) _candidates = hits;
    });
    _resetSilenceTimer();
  }

  void _onSilenceTimeout() {
    if (!mounted) return;
    if (_phase != _VoiceOverlayPhase.listening &&
        _phase != _VoiceOverlayPhase.disambiguating) {
      return;
    }
    if (_usingSherpa) {
      _sherpaRecognizer?.endOfSpeech();
      _sherpaFlushTimer?.cancel();
      _sherpaFlushTimer = Timer(const Duration(milliseconds: 260), _resolveNow);
      return;
    }
    _resolveNow();
  }

  void _resolveNow() {
    if (!mounted) return;
    if (_candidates.isEmpty) return;
    if (_candidates.length == 1) {
      unawaited(_selectCandidate(_candidates.single));
      return;
    }
    setState(() => _phase = _VoiceOverlayPhase.disambiguating);
  }

  Future<void> _selectCandidate(VoiceAyahCandidate candidate) async {
    _cancelTimers();
    unawaited(HapticFeedback.selectionClick());
    setState(() {
      _lockedAyah = candidate;
      _phase = _VoiceOverlayPhase.following;
    });
    try {
      await ref
          .read(tilawaAnalyticsRepositoryProvider)
          .recordSearch(
            queryText: _heardTranscript.isNotEmpty
                ? _heardTranscript
                : candidate.ayahText,
            source: 'voice',
            matchedSurah: candidate.surah,
            matchedAyah: candidate.ayah,
          );
    } catch (_) {}
    await widget.onNavigateToAyah(candidate, keepListening: true);
  }

  void _restartSearch() {
    _cancelTimers();
    unawaited(HapticFeedback.selectionClick());
    setState(() {
      _phase = _VoiceOverlayPhase.listening;
      _hasHeardSpeech = false;
      _heardTranscript = '';
      _candidates = const [];
      _lockedAyah = null;
    });
    if (!_usingSherpa) {
      unawaited(_initializeAndListen());
    }
  }

  void _onError(Object e) {
    if (!mounted) return;
    setState(() {
      _error = '$e';
      _phase = _VoiceOverlayPhase.listening;
    });
  }

  void _cancelTimers() {
    _silenceTimer?.cancel();
    _silenceTimer = null;
    _sherpaFlushTimer?.cancel();
    _sherpaFlushTimer = null;
  }

  Future<void> _stopEngines() async {
    await _tilawaSub?.cancel();
    _tilawaSub = null;
    await _tilawaEngine?.dispose();
    _tilawaEngine = null;
    await _sherpaSub?.cancel();
    _sherpaSub = null;
    await _sherpaRecognizer?.dispose();
    _sherpaRecognizer = null;
  }

  @override
  void dispose() {
    _cancelTimers();
    _waveTicker.dispose();
    unawaited(_capture.dispose());
    unawaited(_stopEngines());
    _bands.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_phase == _VoiceOverlayPhase.following) {
      return _buildFollowingPill(context);
    }
    return _buildFullOverlay(context);
  }

  Widget _buildFollowingPill(BuildContext context) {
    final t = context.tokens.colors;
    final lang = Localizations.localeOf(context).languageCode;
    final isAr = lang == 'ar';
    final digits = NumberFormatter(Localizations.localeOf(context));
    final cur = _lockedAyah;
    final title = cur == null
        ? (isAr ? 'متابعة التلاوة…' : 'Following recitation…')
        : isAr
        ? '${cur.surahNameFor(lang)} — الآية ${digits(cur.ayah)}'
        : '${cur.surahNameFor(lang)} — Ayah ${digits(cur.ayah)}';

    return Positioned(
      top: 8,
      left: 12,
      right: 12,
      child: SafeArea(
        bottom: false,
        child: Center(
          child: Material(
            color: t.paper.withValues(alpha: 0.96),
            elevation: 6,
            borderRadius: BorderRadius.circular(28),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: t.goldText.withValues(alpha: 0.45),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 44,
                    height: 22,
                    child: _DynamicSoundwave(
                      bands: _bands,
                      ticker: _waveTicker,
                      color: t.goldText,
                      active: true,
                      barCount: 9,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: t.ink,
                      ),
                    ),
                  ),
                  if (widget.onTogglePeek != null) ...[
                    const SizedBox(width: 4),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: widget.isPageHidden
                          ? (isAr ? 'كشف الآيات' : 'Peek')
                          : (isAr ? 'إخفاء الآيات' : 'Unpeek'),
                      icon: Icon(
                        widget.isPageHidden
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_rounded,
                        size: 18,
                        color: t.control,
                      ),
                      onPressed: widget.onTogglePeek,
                    ),
                  ],
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: isAr ? 'بحث جديد' : 'Search again',
                    icon: Icon(
                      Icons.mic_none_rounded,
                      size: 18,
                      color: t.muted,
                    ),
                    onPressed: _restartSearch,
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: isAr ? 'إيقاف' : 'Stop',
                    icon: Icon(Icons.close_rounded, size: 18, color: t.muted),
                    onPressed: widget.onClose,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFullOverlay(BuildContext context) {
    final t = context.tokens.colors;
    final lang = Localizations.localeOf(context).languageCode;
    final isAr = lang == 'ar';
    final digits = NumberFormatter(Localizations.localeOf(context));
    final modelState = ref.watch(tilawaModelManagerProvider);
    final showList =
        _phase == _VoiceOverlayPhase.disambiguating && _candidates.length > 1;

    return Positioned.fill(
      child: Material(
        color: Colors.black.withValues(alpha: 0.56),
        child: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: widget.onClose,
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 560,
                    maxHeight: MediaQuery.sizeOf(context).height * 0.78,
                  ),
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(12, 12, 12, 16),
                    decoration: BoxDecoration(
                      color: t.paper,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: t.goldText.withValues(alpha: 0.35),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.28),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: t.goldText.withValues(alpha: 0.14),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.mic_rounded,
                                  color: t.goldText,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isAr
                                          ? 'البحث الصوتي في القرآن'
                                          : 'Voice Ayah Search',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: t.ink,
                                          ),
                                    ),
                                    Text(
                                      _usingSherpa
                                          ? (isAr
                                                ? 'محرك Sherpa دون اتصال'
                                                : 'Offline Sherpa engine')
                                          : (isAr
                                                ? 'محرك تلاوة دون اتصال'
                                                : 'Offline Tilawa engine'),
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: t.muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: isAr ? 'إغلاق' : 'Close',
                                onPressed: widget.onClose,
                                icon: Icon(Icons.close_rounded, color: t.muted),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          // Dynamic soundwaves
                          Container(
                            height: 68,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: t.bg.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: _DynamicSoundwave(
                              bands: _bands,
                              ticker: _waveTicker,
                              color: t.goldText,
                              active:
                                  _phase == _VoiceOverlayPhase.listening ||
                                  _phase == _VoiceOverlayPhase.disambiguating,
                              barCount: 24,
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (modelState.isDownloading) ...[
                            LinearProgressIndicator(
                              value: modelState.progressFraction > 0
                                  ? modelState.progressFraction
                                  : null,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              isAr
                                  ? 'جارٍ تحميل النموذج (${(modelState.progressFraction * 100).round()}%)…'
                                  : 'Downloading model (${(modelState.progressFraction * 100).round()}%)…',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: t.muted, fontSize: 13),
                            ),
                          ] else if (_phase ==
                              _VoiceOverlayPhase.initializing) ...[
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: t.goldText,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  isAr
                                      ? 'جارٍ تهيئة نموذج التعرف الصوتي…'
                                      : 'Initializing voice recognition model…',
                                  style: TextStyle(
                                    color: t.muted,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ] else if (_micDenied) ...[
                            Text(
                              isAr
                                  ? 'يرجى منح إذن الميكروفون لاستخدام البحث الصوتي.'
                                  : 'Please grant microphone permission to use voice search.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              onPressed: _initializeAndListen,
                              icon: const Icon(Icons.refresh),
                              label: Text(isAr ? 'إعادة المحاولة' : 'Retry'),
                            ),
                          ] else if (_needsModelDownload) ...[
                            Text(
                              isAr
                                  ? 'نموذج التعرف الصوتي المختار غير محمّل بعد. يمكنك تحميله من الإعدادات.'
                                  : 'The selected voice recognition model is not downloaded yet. Download it from Settings.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: t.muted),
                            ),
                          ] else if (_error != null) ...[
                            Text(
                              _error!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              onPressed: _initializeAndListen,
                              icon: const Icon(Icons.refresh),
                              label: Text(isAr ? 'إعادة المحاولة' : 'Retry'),
                            ),
                          ] else ...[
                            if (_heardTranscript.isNotEmpty) ...[
                              Text(
                                _heardTranscript,
                                textAlign: TextAlign.center,
                                textDirection: TextDirection.rtl,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'UthmanicHafs',
                                  fontSize: 19,
                                  height: 1.5,
                                  color: t.ink,
                                ),
                              ),
                              const SizedBox(height: 6),
                            ],
                            Text(
                              showList
                                  ? (isAr
                                        ? 'وُجدت ${digits(_candidates.length)} آيات مطابقة — اختر آية أو واصل التلاوة للتحديد'
                                        : '${digits(_candidates.length)} matching ayahs — tap one or keep reciting to narrow down')
                                  : _candidates.length == 1
                                  ? (isAr
                                        ? 'تم التعرف على الآية — توقّف لحظة للانتقال أو واصل التلاوة'
                                        : 'Ayah matched — pause briefly to jump or keep reciting')
                                  : _candidates.length > 1
                                  ? (isAr
                                        ? '${digits(_candidates.length)} نتائج محتملة… واصل التلاوة أو توقّف ١٫٥ ثانية لعرضها'
                                        : '${digits(_candidates.length)} possible matches… keep reciting or pause 1.5s to list')
                                  : (isAr
                                        ? 'جارٍ الاستماع… اتلُ بداية الآية التي تبحث عنها'
                                        : 'Listening… recite the ayah you are looking for'),
                              textAlign: TextAlign.center,
                              style: TextStyle(color: t.muted, fontSize: 12.5),
                            ),
                            if (showList) ...[
                              const SizedBox(height: 12),
                              Flexible(
                                child: ListView.separated(
                                  shrinkWrap: true,
                                  itemCount: _candidates.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 8),
                                  itemBuilder: (context, index) {
                                    final c = _candidates[index];
                                    return _CandidateCard(
                                      candidate: c,
                                      lang: lang,
                                      digits: digits,
                                      onTap: () =>
                                          unawaited(_selectCandidate(c)),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CandidateCard extends StatelessWidget {
  const _CandidateCard({
    required this.candidate,
    required this.lang,
    required this.digits,
    required this.onTap,
  });

  final VoiceAyahCandidate candidate;
  final String lang;
  final NumberFormatter digits;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens.colors;
    final isAr = lang == 'ar';
    final surahLabel = candidate.surahNameFor(lang);
    final ayahLabel = isAr
        ? 'الآية ${digits(candidate.ayah)}'
        : 'Ayah ${digits(candidate.ayah)}';
    final pageLabel = isAr
        ? 'صفحة ${digits(candidate.page)}'
        : 'Page ${digits(candidate.page)}';

    return Material(
      color: t.bg.withValues(alpha: 0.75),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: t.border.withValues(alpha: 0.7)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: t.goldText.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$surahLabel · $ayahLabel',
                      style: TextStyle(
                        color: t.goldText,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    pageLabel,
                    style: TextStyle(
                      color: t.muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                candidate.ayahText,
                textDirection: TextDirection.rtl,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'UthmanicHafs',
                  fontSize: 20,
                  height: 1.65,
                  color: t.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Smooth, dynamic animated soundwave driven by live FFT spectrum bands and
/// a gentle idle sine wave so the overlay always feels alive while listening.
class _DynamicSoundwave extends StatelessWidget {
  const _DynamicSoundwave({
    required this.bands,
    required this.ticker,
    required this.color,
    required this.active,
    required this.barCount,
  });

  final ValueNotifier<List<double>> bands;
  final Animation<double> ticker;
  final Color color;
  final bool active;
  final int barCount;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([bands, ticker]),
      builder: (_, _) => CustomPaint(
        painter: _SoundwavePainter(
          levels: bands.value,
          phase: ticker.value * 2 * math.pi,
          color: color,
          active: active,
          barCount: barCount,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _SoundwavePainter extends CustomPainter {
  const _SoundwavePainter({
    required this.levels,
    required this.phase,
    required this.color,
    required this.active,
    required this.barCount,
  });

  final List<double> levels;
  final double phase;
  final Color color;
  final bool active;
  final int barCount;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0 || barCount <= 0) return;
    final paint = Paint()
      ..color = active ? color : color.withValues(alpha: 0.35)
      ..strokeCap = StrokeCap.round;

    final spacing = size.width / barCount;
    final barWidth = (spacing * 0.48).clamp(2.5, 5.0);
    final midY = size.height / 2;
    final maxH = size.height * 0.88;
    final minH = (size.height * 0.14).clamp(4.0, 8.0);

    for (var i = 0; i < barCount; i++) {
      // Mirror spectrum around the center for a balanced symmetric waveform.
      final normPos =
          ((i / (barCount - 1)) - 0.5).abs() * 2.0; // 0 center, 1 edge
      final envelope = 1.0 - 0.45 * normPos;
      final srcIdx = levels.isEmpty
          ? 0
          : ((1.0 - normPos) * (levels.length - 1)).round().clamp(
              0,
              levels.length - 1,
            );
      final energy = levels.isEmpty ? 0.0 : levels[srcIdx].clamp(0.0, 1.0);
      final idleWave = active
          ? (0.14 + 0.10 * math.sin(phase + i * 0.55)) * envelope
          : 0.06;
      final amplitude = math.max(idleWave, energy * envelope);
      final h = (minH + amplitude * (maxH - minH)).clamp(minH, maxH);
      final x = spacing * (i + 0.5);
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(x, midY), width: barWidth, height: h),
        Radius.circular(barWidth / 2),
      );
      canvas.drawRRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SoundwavePainter oldDelegate) =>
      oldDelegate.phase != phase ||
      oldDelegate.levels != levels ||
      oldDelegate.active != active ||
      oldDelegate.color != color;
}
