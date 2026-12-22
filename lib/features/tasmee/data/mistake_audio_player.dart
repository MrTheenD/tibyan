import 'dart:async';
import 'dart:math' as math;

import 'package:just_audio/just_audio.dart';
import 'package:share_plus/share_plus.dart';

import 'session_audio_recorder.dart';

/// Plays back a user's local session WAV around a specific mistake timestamp
/// (`max(0, elapsedAudioMs - 1500)` ms to `elapsedAudioMs + 2500` ms) and
/// shares full sessions or trimmed mistake clips via the Android share sheet.
class MistakeAudioPlayer {
  MistakeAudioPlayer({this._player});

  /// Created on first playback, not up front: most sessions never play a
  /// clip back, and an [AudioPlayer] starts its platform side (and the
  /// streams feeding its subjects) in its constructor. Creating one just
  /// to dispose it unused races that start-up — just_audio closes its
  /// subjects while their addStream pipes are still live and throws.
  AudioPlayer? _player;
  Timer? _stopTimer;
  bool _disposed = false;

  AudioPlayer get _ensurePlayer {
    if (_disposed) throw StateError('MistakeAudioPlayer is disposed');
    return _player ??= AudioPlayer();
  }

  Stream<PlayerState> get playerStateStream => _ensurePlayer.playerStateStream;

  /// Computes the playback window for a mistake timestamp.
  static ({Duration start, Duration end}) clipWindow(
    int elapsedAudioMs, {
    int leadMs = 1500,
    int tailMs = 2500,
  }) {
    final startMs = math.max(0, elapsedAudioMs - leadMs);
    final endMs = elapsedAudioMs + tailMs;
    return (
      start: Duration(milliseconds: startMs),
      end: Duration(milliseconds: endMs),
    );
  }

  /// Plays the recorded WAV segment around [elapsedAudioMs].
  Future<void> playMistake({
    required String wavPath,
    required int elapsedAudioMs,
  }) async {
    _stopTimer?.cancel();
    final window = clipWindow(elapsedAudioMs);
    final player = _ensurePlayer;
    await player.setFilePath(wavPath);
    await player.seek(window.start);
    unawaited(player.play());
    final span = window.end - window.start;
    _stopTimer = Timer(span, () {
      unawaited(_player?.pause() ?? Future<void>.value());
    });
  }

  Future<void> playFullSession(String wavPath) async {
    _stopTimer?.cancel();
    final player = _ensurePlayer;
    await player.setFilePath(wavPath);
    await player.play();
  }

  Future<void> stop() async {
    _stopTimer?.cancel();
    await _player?.stop();
  }

  /// Shares a full session WAV file using the platform share sheet.
  Future<void> shareSession(String wavPath, {String? subject}) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(wavPath, mimeType: 'audio/wav')],
        subject: subject,
      ),
    );
  }

  /// Trims `[max(0, elapsedAudioMs - 1500), elapsedAudioMs + 2500]` into a
  /// standalone WAV clip and shares it via the platform share sheet.
  Future<void> shareMistakeClip({
    required String wavPath,
    required int elapsedAudioMs,
    String? subject,
  }) async {
    final clip = await SessionWavRecorder.extractMistakeClip(
      sourceWavPath: wavPath,
      elapsedAudioMs: elapsedAudioMs,
    );
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(clip.path, mimeType: 'audio/wav')],
        subject: subject,
      ),
    );
  }

  Future<void> dispose() async {
    _disposed = true;
    _stopTimer?.cancel();
    final player = _player;
    _player = null;
    if (player == null) return;
    try {
      await player.stop();
      await player.dispose();
    } on StateError {
      // just_audio closes its subjects while their addStream pipes are
      // still completing when dispose follows playback closely; the
      // player is being torn down either way, so there is nothing to
      // recover and no one left to report it to.
    }
  }
}
