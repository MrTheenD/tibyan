import 'dart:async';
import 'dart:math' as math;

import 'package:just_audio/just_audio.dart';
import 'package:share_plus/share_plus.dart';

import 'session_audio_recorder.dart';

/// Plays back a user's local session WAV around a specific mistake timestamp
/// (`max(0, elapsedAudioMs - 1500)` ms to `elapsedAudioMs + 2500` ms) and
/// shares full sessions or trimmed mistake clips via the Android share sheet.
class MistakeAudioPlayer {
  MistakeAudioPlayer({AudioPlayer? player}) : _player = player ?? AudioPlayer();

  final AudioPlayer _player;
  Timer? _stopTimer;

  Stream<PlayerState> get playerStateStream => _player.playerStateStream;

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
    await _player.setFilePath(wavPath);
    await _player.seek(window.start);
    unawaited(_player.play());
    final span = window.end - window.start;
    _stopTimer = Timer(span, () {
      unawaited(_player.pause());
    });
  }

  Future<void> playFullSession(String wavPath) async {
    _stopTimer?.cancel();
    await _player.setFilePath(wavPath);
    await _player.play();
  }

  Future<void> stop() async {
    _stopTimer?.cancel();
    await _player.stop();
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
    _stopTimer?.cancel();
    await _player.dispose();
  }
}
