import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Writes a live 16 kHz mono 16-bit signed PCM stream into a standard RIFF WAV
/// file on disk, teeing the exact same PCM16 stream fed to Tilawa.
class SessionWavRecorder {
  SessionWavRecorder._(this.filePath, this._raf);

  static const int sampleRate = 16000;
  static const int channels = 1;
  static const int bitsPerSample = 16;
  static const int headerBytes = 44;

  final String filePath;
  RandomAccessFile? _raf;
  int _dataBytes = 0;
  bool _closing = false;
  bool _finalized = false;
  Future<void> _writeChain = Future<void>.value();

  /// Total audio duration written so far, in milliseconds.
  int get elapsedAudioMs {
    final samples = _dataBytes ~/ 2;
    return (samples * 1000) ~/ sampleRate;
  }

  /// Opens a new session WAV file in `<appSupportDir>/tasmee_recordings/`.
  static Future<SessionWavRecorder> create({Directory? directory}) async {
    final dir = directory ?? await recordingsDirectory();
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final ts = DateTime.now().toUtc().millisecondsSinceEpoch;
    final path = p.join(dir.path, 'session_$ts.wav');
    final raf = await File(path).open(mode: FileMode.write);
    // Reserve 44-byte WAV header; patched in finalize().
    await raf.writeFrom(Uint8List(headerBytes));
    return SessionWavRecorder._(path, raf);
  }

  static Future<Directory> recordingsDirectory() async {
    final base = await getApplicationSupportDirectory();
    return Directory(p.join(base.path, 'tasmee_recordings'));
  }

  /// Appends 16 kHz mono PCM16 samples to the WAV file in strict FIFO order.
  /// Serialized internally so concurrent frame callbacks never race on [RandomAccessFile].
  Future<void> writePcm16(Int16List samples) {
    if (_closing || _finalized || _raf == null || samples.isEmpty) {
      return Future<void>.value();
    }
    final bytes = Uint8List(samples.length * 2);
    final view = ByteData.sublistView(bytes);
    for (var i = 0; i < samples.length; i++) {
      view.setInt16(i * 2, samples[i], Endian.little);
    }
    _writeChain = _writeChain
        .then((_) async {
          final raf = _raf;
          if (_finalized || raf == null) return;
          await raf.writeFrom(bytes);
          _dataBytes += bytes.length;
        })
        .catchError((Object _) {
          // Prevent one failed I/O write from poisoning subsequent writes/finalize.
        });
    return _writeChain;
  }

  /// Drains pending writes, patches the final RIFF/WAVE header, and closes the file.
  Future<String> finalize() async {
    if (_finalized || _closing) {
      await _writeChain;
      return filePath;
    }
    _closing = true;
    await _writeChain;
    _finalized = true;
    final raf = _raf;
    _raf = null;
    if (raf != null) {
      try {
        await raf.setPosition(0);
        await raf.writeFrom(buildWavHeader(_dataBytes));
        await raf.flush();
      } finally {
        await raf.close();
      }
    }
    return filePath;
  }

  /// Builds a 44-byte little-endian PCM16 mono 16 kHz WAV header.
  static Uint8List buildWavHeader(int dataBytes) {
    final header = ByteData(headerBytes);
    final byteRate = sampleRate * channels * (bitsPerSample ~/ 8);
    final blockAlign = channels * (bitsPerSample ~/ 8);

    // "RIFF"
    header.setUint32(0, 0x52494646, Endian.big);
    header.setUint32(4, 36 + dataBytes, Endian.little);
    // "WAVE"
    header.setUint32(8, 0x57415645, Endian.big);
    // "fmt "
    header.setUint32(12, 0x666d7420, Endian.big);
    header.setUint32(16, 16, Endian.little); // PCM chunk size
    header.setUint16(20, 1, Endian.little); // PCM format
    header.setUint16(22, channels, Endian.little);
    header.setUint32(24, sampleRate, Endian.little);
    header.setUint32(28, byteRate, Endian.little);
    header.setUint16(32, blockAlign, Endian.little);
    header.setUint16(34, bitsPerSample, Endian.little);
    // "data"
    header.setUint32(36, 0x64617461, Endian.big);
    header.setUint32(40, dataBytes, Endian.little);
    return header.buffer.asUint8List();
  }

  /// Extracts a trimmed WAV clip spanning `[max(0, elapsedAudioMs - leadMs),
  /// elapsedAudioMs + tailMs]` for sharing or standalone playback.
  static Future<File> extractMistakeClip({
    required String sourceWavPath,
    required int elapsedAudioMs,
    int leadMs = 1500,
    int tailMs = 2500,
    Directory? outputDir,
  }) async {
    final src = File(sourceWavPath);
    final all = await src.readAsBytes();
    if (all.length <= headerBytes) {
      throw StateError('Source WAV is empty: $sourceWavPath');
    }
    final pcmData = all.sublist(headerBytes);
    const bytesPerMs =
        (sampleRate * channels * (bitsPerSample ~/ 8)) ~/ 1000; // 32 bytes/ms
    final startMs = (elapsedAudioMs - leadMs).clamp(0, 1 << 30);
    final endMs = elapsedAudioMs + tailMs;
    final startByte = (startMs * bytesPerMs).clamp(0, pcmData.length) & ~1;
    final endByte = (endMs * bytesPerMs).clamp(startByte, pcmData.length) & ~1;
    final slice = pcmData.sublist(startByte, endByte);

    final dir = outputDir ?? Directory.systemTemp;
    final outFile = File(
      p.join(
        dir.path,
        'mistake_clip_${DateTime.now().millisecondsSinceEpoch}.wav',
      ),
    );
    final header = buildWavHeader(slice.length);
    final combined = Uint8List(header.length + slice.length)
      ..setRange(0, header.length, header)
      ..setRange(header.length, header.length + slice.length, slice);
    await outFile.writeAsBytes(combined, flush: true);
    return outFile;
  }
}

/// Manages unlimited local session recordings (inspection, deletion, age pruning).
class SessionAudioStorageManager {
  const SessionAudioStorageManager();

  Future<List<File>> listRecordings({Directory? directory}) async {
    final dir = directory ?? await SessionWavRecorder.recordingsDirectory();
    if (!await dir.exists()) return const [];
    final files = <File>[];
    await for (final entity in dir.list(followLinks: false)) {
      if (entity is File && entity.path.endsWith('.wav')) {
        files.add(entity);
      }
    }
    files.sort((a, b) => b.path.compareTo(a.path));
    return files;
  }

  Future<int> totalBytes({Directory? directory}) async {
    var total = 0;
    for (final f in await listRecordings(directory: directory)) {
      total += await f.length();
    }
    return total;
  }

  Future<void> deleteRecording(String path) async {
    final f = File(path);
    if (await f.exists()) {
      await f.delete();
    }
  }

  /// Deletes recordings older than [olderThanDays]. Returns count deleted.
  Future<int> pruneOlderThan(int olderThanDays, {Directory? directory}) async {
    final cutoff = DateTime.now().subtract(Duration(days: olderThanDays));
    var removed = 0;
    for (final f in await listRecordings(directory: directory)) {
      final stat = await f.stat();
      if (stat.modified.isBefore(cutoff)) {
        await f.delete();
        removed++;
      }
    }
    return removed;
  }
}
