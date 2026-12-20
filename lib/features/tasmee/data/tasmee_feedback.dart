import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';

/// Haptic and audio feedback for active Tasmee listening sessions.
///
/// Triggered strictly for word-level memorization mistakes and their
/// corrections — never for Tajweed / pronunciation rules (harakat, madd,
/// ghunnah, shadda, makharij, etc.).
class TasmeeFeedback {
  TasmeeFeedback({AudioPlayer? player}) : _player = player;

  static const _channel = MethodChannel('app.tibyan/tasmee_feedback');
  static const _errorAsset = 'assets/tasmee/error_notification.mp3';

  AudioPlayer? _player;
  bool _loaded = false;
  bool _disposed = false;

  /// Preloads the fallback player on non-Android platforms (Android preloads
  /// `R.raw.tasmee_error` directly in native `SoundPool`).
  Future<void> warmUp() async {
    if (_disposed || _loaded) return;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) return;
    try {
      final p = _player ??= AudioPlayer(
        handleInterruptions: false,
        handleAudioSessionActivation: false,
      );
      await p.setAsset(_errorAsset);
      _loaded = true;
    } catch (e) {
      if (kDebugMode) debugPrint('TasmeeFeedback warmUp skipped: $e');
    }
  }

  /// Word mistake while listening:
  /// - Vibrates intensely 2 times (when [vibrate] is enabled)
  /// - Plays the bundled error notification sound
  Future<void> onWordMistake({required bool vibrate}) async {
    if (_disposed) return;
    if (vibrate) {
      unawaited(_vibrateMistake());
    }
    await _playErrorSound();
  }

  /// Word mistake corrected while listening:
  /// - Vibrates 1 time (when [vibrate] is enabled)
  Future<void> onWordCorrected({required bool vibrate}) async {
    if (_disposed || !vibrate) return;
    await _vibrateCorrection();
  }

  Future<void> _vibrateMistake() async {
    try {
      await _channel.invokeMethod<void>('vibrateMistake');
    } on MissingPluginException {
      await HapticFeedback.heavyImpact();
      await Future<void>.delayed(const Duration(milliseconds: 110));
      if (!_disposed) await HapticFeedback.heavyImpact();
    } catch (_) {
      await HapticFeedback.heavyImpact();
    }
  }

  Future<void> _vibrateCorrection() async {
    try {
      await _channel.invokeMethod<void>('vibrateCorrection');
    } on MissingPluginException {
      await HapticFeedback.mediumImpact();
    } catch (_) {
      await HapticFeedback.mediumImpact();
    }
  }

  Future<void> _playErrorSound() async {
    if (_disposed) return;
    try {
      await _channel.invokeMethod<void>('playErrorSound');
      return;
    } on MissingPluginException {
      // Fall through to just_audio on non-Android platforms.
    } catch (e) {
      if (kDebugMode) debugPrint('TasmeeFeedback native play failed: $e');
    }
    try {
      if (!_loaded) await warmUp();
      final p = _player;
      if (p == null || !_loaded || _disposed) return;
      await p.seek(Duration.zero);
      unawaited(p.play());
    } catch (e) {
      if (kDebugMode) debugPrint('TasmeeFeedback play failed: $e');
    }
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    final p = _player;
    _player = null;
    _loaded = false;
    if (p != null) {
      try {
        await p.dispose();
      } catch (_) {}
    }
  }
}
