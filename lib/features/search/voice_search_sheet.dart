import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../hifz/data/tilawa_analytics_repository.dart';
import '../tasmee/data/tasmee_audio_capture.dart';
import '../tasmee/data/tilawa_model_manager.dart';
import '../tasmee/data/tilawa_recitation_engine.dart';
import '../tasmee/domain/recitation_engine.dart';
import '../tasmee/domain/spectrum.dart';

/// Result returned when the user selects (or auto-jumps to) a voice-matched ayah.
class VoiceSearchMatch {
  const VoiceSearchMatch({required this.surah, required this.ayah});

  final int surah;
  final int ayah;
}

/// Phase 4: Offline "Recite to Find Ayah" modal sheet powered by a lightweight
/// Tilawa free-recitation session over the 16 kHz mono UNPROCESSED PCM16 pipeline.
class VoiceSearchSheet extends ConsumerStatefulWidget {
  const VoiceSearchSheet({super.key, this.resolveAyahText});

  /// Optional lookup to display the matched Arabic ayah text preview.
  final Future<String?> Function(int surah, int ayah)? resolveAyahText;

  static Future<VoiceSearchMatch?> show(
    BuildContext context, {
    Future<String?> Function(int surah, int ayah)? resolveAyahText,
  }) => showModalBottomSheet<VoiceSearchMatch>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => VoiceSearchSheet(resolveAyahText: resolveAyahText),
  );

  @override
  ConsumerState<VoiceSearchSheet> createState() => _VoiceSearchSheetState();
}

class _VoiceSearchSheetState extends ConsumerState<VoiceSearchSheet> {
  final _capture = TasmeeAudioCapture();
  final _spectrum = SpectrumAnalyzer();
  final _bands = ValueNotifier<List<double>>(List.filled(18, 0));

  TilawaRecitationEngine? _engine;
  StreamSubscription<RecitationEngineEvent>? _sub;

  bool _listening = false;
  bool _micDenied = false;
  bool _autoJump = false;
  String? _error;
  VoiceSearchMatch? _match;
  String? _previewText;

  @override
  void initState() {
    super.initState();
    unawaited(_startListening());
  }

  Future<void> _startListening() async {
    if (mounted) {
      setState(() {
        _error = null;
        _micDenied = false;
      });
    }
    try {
      await _sub?.cancel();
      await _engine?.dispose();
      final modelState = ref.read(tilawaModelManagerProvider);
      final manager = ref.read(tilawaModelManagerProvider.notifier);
      final engine = TilawaRecitationEngine(
        loadTilawa: manager.ensureReady,
        modelState: modelState,
      );
      _engine = engine;
      _sub = engine.events.listen(_onEvent, onError: _onError);
      await engine.startFollowAlong();
      await _capture.start(
        onPcm: (_) {},
        onLevel: (_) {},
        onSpeechEnded: () {},
        onError: (e, _) => _onError(e),
        onFrame: _onFrame,
      );
      if (mounted) setState(() => _listening = true);
    } on MicrophonePermissionDenied {
      if (mounted) {
        setState(() {
          _listening = false;
          _micDenied = true;
        });
      }
    } catch (e) {
      _onError(e);
    }
  }

  void _onFrame(Int16List frame) {
    final levels = _spectrum.add(frame);
    if (levels != null && mounted) _bands.value = levels;
    unawaited(_engine?.pushPcm16(frame));
  }

  void _onEvent(RecitationEngineEvent event) {
    if (event is! RecitationPositionEvent) return;
    if (event.state != 'locked' && _match != null) return;
    final next = VoiceSearchMatch(
      surah: event.word.surah,
      ayah: event.word.ayah,
    );
    if (_match?.surah == next.surah && _match?.ayah == next.ayah) return;
    setState(() => _match = next);
    unawaited(_loadPreviewAndRecord(next));
  }

  Future<void> _loadPreviewAndRecord(VoiceSearchMatch match) async {
    final preview = await widget.resolveAyahText?.call(match.surah, match.ayah);
    if (mounted) setState(() => _previewText = preview);
    try {
      await ref
          .read(tilawaAnalyticsRepositoryProvider)
          .recordSearch(
            queryText: preview ?? '${match.surah}:${match.ayah}',
            source: 'voice',
            matchedSurah: match.surah,
            matchedAyah: match.ayah,
          );
    } catch (_) {}
    if (_autoJump && mounted) {
      Navigator.of(context).pop(match);
    }
  }

  void _onError(Object e) {
    if (!mounted) return;
    setState(() {
      _listening = false;
      _error = '$e';
    });
  }

  @override
  void dispose() {
    unawaited(_sub?.cancel());
    unawaited(_capture.dispose());
    unawaited(_engine?.dispose());
    _bands.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens.colors;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final modelState = ref.watch(tilawaModelManagerProvider);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.mic, color: t.goldText),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isAr ? 'اتلُ للبحث عن الآية' : 'Recite to Find Ayah',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isAr ? 'انتقال تلقائي' : 'Auto-jump',
                      style: TextStyle(color: t.muted, fontSize: 12),
                    ),
                    Switch(
                      value: _autoJump,
                      onChanged: (v) => setState(() => _autoJump = v),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 48,
              child: ValueListenableBuilder<List<double>>(
                valueListenable: _bands,
                builder: (_, levels, _) => Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    for (final v in levels)
                      Container(
                        width: 4,
                        height: (6 + v * 38).clamp(6.0, 44.0),
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: _listening ? t.goldText : t.muted,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                  ],
                ),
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
                    ? 'جارٍ تحميل محرك تلاوة (~${modelState.estimatedMb} م.ب)... ${(modelState.progressFraction * 100).round()}%'
                    : 'Downloading Tilawa (~${modelState.estimatedMb} MB)... ${(modelState.progressFraction * 100).round()}%',
                textAlign: TextAlign.center,
                style: TextStyle(color: t.muted, fontSize: 13),
              ),
            ] else if (_micDenied) ...[
              Text(
                isAr
                    ? 'يرجى منح إذن الميكروفون لاستخدام البحث الصوتي.'
                    : 'Please grant microphone permission to use voice search.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _startListening,
                icon: const Icon(Icons.refresh),
                label: Text(isAr ? 'إعادة المحاولة' : 'Retry'),
              ),
            ] else if (_error != null) ...[
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _startListening,
                icon: const Icon(Icons.refresh),
                label: Text(isAr ? 'إعادة المحاولة' : 'Retry'),
              ),
            ] else if (_match != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '${isAr ? "السورة" : "Surah"} ${_match!.surah} : ${isAr ? "الآية" : "Ayah"} ${_match!.ayah}',
                        style: TextStyle(
                          color: t.goldText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (_previewText != null && _previewText!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          _previewText!,
                          textDirection: TextDirection.rtl,
                          style: const TextStyle(
                            fontFamily: 'UthmanicHafs',
                            fontSize: 20,
                            height: 1.7,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: () => Navigator.of(context).pop(_match),
                        icon: const Icon(Icons.menu_book_outlined),
                        label: Text(
                          isAr ? 'الانتقال إلى المصحف' : 'Jump to Mushaf',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ] else
              Text(
                isAr
                    ? 'جارٍ الاستماع… اقرأ بضع كلمات من الآية.'
                    : 'Listening… recite a few words of the ayah.',
                textAlign: TextAlign.center,
                style: TextStyle(color: t.muted),
              ),
          ],
        ),
      ),
    );
  }
}
