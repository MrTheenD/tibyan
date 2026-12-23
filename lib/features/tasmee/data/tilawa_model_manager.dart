import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tilawa_sdk/tilawa_sdk.dart';

import '../../../core/settings/settings_controller.dart';

/// Selected confirmation timing for Tilawa mistakes.
enum TilawaConfirmMode {
  /// Immediate confirmation as soon as the reciter starts the next word (default).
  nextWord,

  /// Fixed 2.5 s delay after the mistake (optional settings override).
  delay2500ms,
}

/// Active recitation engine backend.
enum RecitationEngineType {
  /// Official Tilawa v3/v5 offline engine (Hafs only, with Tajweed/Pronunciation).
  tilawa,

  /// Tibyan's legacy Sherpa-ONNX recognizer (fallback).
  sherpa,
}

/// Immutable state of the offline Tilawa model cache and user preferences.
class TilawaModelState {
  const TilawaModelState({
    this.tier = TilawaTier.lite,
    this.engineType = RecitationEngineType.tilawa,
    this.pronunciationEnabled = true,
    this.pronunciationRules = const [],
    this.confirmMode = TilawaConfirmMode.nextWord,
    this.countSelfCorrections = false,
    this.isDownloading = false,
    this.progressStage,
    this.progressFraction = 0,
    this.downloadedBytes = 0,
    this.totalBytes = 0,
    this.installedModelId,
    this.installedTier,
    this.installedSha256,
    this.cachedBytes = 0,
    this.error,
  });

  /// Default mobile tier is Lite (~25 MB int8 + 8.5 MB ref-v3 + 2.2 MB V5 verifier).
  final TilawaTier tier;

  final RecitationEngineType engineType;

  /// Tilawa v5 Pronunciation / Tajweed Mode (default ON).
  final bool pronunciationEnabled;

  /// Empty list means [Pronunciation.all]; non-empty filters to specific classes.
  final List<String> pronunciationRules;

  /// Default: [TilawaConfirmMode.nextWord] for immediate mistake confirmation.
  final TilawaConfirmMode confirmMode;

  /// Whether self-corrected slips count toward mistake totals.
  final bool countSelfCorrections;

  final bool isDownloading;
  final String? progressStage;
  final double progressFraction;
  final int downloadedBytes;
  final int totalBytes;

  final String? installedModelId;
  final String? installedTier;
  final String? installedSha256;
  final int cachedBytes;
  final String? error;

  bool get isReadyOffline =>
      installedModelId != null &&
      installedModelId!.isNotEmpty &&
      installedTier == tier.name;

  bool get hasAnyInstalledModel =>
      installedModelId != null && installedModelId!.isNotEmpty;

  /// Approximate download size in MB for UI display before download starts.
  int get estimatedMb => tier == TilawaTier.full ? 79 : 36;

  /// Builds the mandatory low-latency [TilawaOptions] profile:
  /// - Lite tier by default (or user-selected Full)
  /// - CPU-only ONNX Runtime provider (NNAPI is disabled by default in tilawa-android)
  /// - Telemetry strictly disabled (`telemetry: false`)
  TilawaOptions toTilawaOptions({
    void Function(LoadProgress progress)? onProgress,
  }) => TilawaOptions(
    tier: tier,
    models: 'v3',
    threads: 1,
    telemetry: false,
    onProgress: onProgress,
  );

  /// Builds the [SessionPolicy] enforcing immediate `next-word` confirmation
  /// and Pronunciation Mode settings.
  SessionPolicy toSessionPolicy() {
    final confirm = confirmMode == TilawaConfirmMode.nextWord
        ? Confirm.nextWord
        : const Confirm.delay(2500);
    final Pronunciation? pronunciation;
    if (!pronunciationEnabled) {
      pronunciation = null;
    } else if (pronunciationRules.isEmpty) {
      pronunciation = Pronunciation.all;
    } else {
      pronunciation = Pronunciation.only(pronunciationRules);
    }
    return SessionPolicy(
      confirm: confirm,
      countSelfCorrections: countSelfCorrections,
      pronunciation: pronunciation,
    );
  }

  TilawaModelState copyWith({
    TilawaTier? tier,
    RecitationEngineType? engineType,
    bool? pronunciationEnabled,
    List<String>? pronunciationRules,
    TilawaConfirmMode? confirmMode,
    bool? countSelfCorrections,
    bool? isDownloading,
    String? Function()? progressStage,
    double? progressFraction,
    int? downloadedBytes,
    int? totalBytes,
    String? Function()? installedModelId,
    String? Function()? installedTier,
    String? Function()? installedSha256,
    int? cachedBytes,
    String? Function()? error,
  }) => TilawaModelState(
    tier: tier ?? this.tier,
    engineType: engineType ?? this.engineType,
    pronunciationEnabled: pronunciationEnabled ?? this.pronunciationEnabled,
    pronunciationRules: pronunciationRules ?? this.pronunciationRules,
    confirmMode: confirmMode ?? this.confirmMode,
    countSelfCorrections: countSelfCorrections ?? this.countSelfCorrections,
    isDownloading: isDownloading ?? this.isDownloading,
    progressStage: progressStage == null ? this.progressStage : progressStage(),
    progressFraction: progressFraction ?? this.progressFraction,
    downloadedBytes: downloadedBytes ?? this.downloadedBytes,
    totalBytes: totalBytes ?? this.totalBytes,
    installedModelId: installedModelId == null
        ? this.installedModelId
        : installedModelId(),
    installedTier: installedTier == null ? this.installedTier : installedTier(),
    installedSha256: installedSha256 == null
        ? this.installedSha256
        : installedSha256(),
    cachedBytes: cachedBytes ?? this.cachedBytes,
    error: error == null ? this.error : error(),
  );
}

/// Manages offline Tilawa v3/v5 model lifecycle, preferences, and shared instance.
final tilawaModelManagerProvider =
    NotifierProvider<TilawaModelManager, TilawaModelState>(
      TilawaModelManager.new,
    );

class TilawaModelManager extends Notifier<TilawaModelState> {
  static const _kTier = 'tilawa.tier';

  /// Preference holding the chosen engine's name; tests pin the legacy
  /// engine through it.
  static const kEnginePref = 'tilawa.engine';
  static const _kPronunciation = 'tilawa.pronunciation';
  static const _kPronunciationRules = 'tilawa.pronunciationRules';
  static const _kConfirmMode = 'tilawa.confirmMode';
  static const _kCountSelfCorrections = 'tilawa.countSelfCorrections';
  static const _kInstalledModelId = 'tilawa.installedModelId';
  static const _kInstalledTier = 'tilawa.installedTier';
  static const _kInstalledSha256 = 'tilawa.installedSha256';
  static const _kCachedBytes = 'tilawa.cachedBytes';

  /// Live warm Tilawa instance reused across sessions until tier changes or disposed.
  Tilawa? _instance;
  TilawaTier? _instanceTier;

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  TilawaModelState build() {
    final p = ref.watch(sharedPreferencesProvider);
    final tierName = p.getString(_kTier);
    final tier = tierName == TilawaTier.full.name
        ? TilawaTier.full
        : TilawaTier.lite;
    final engineName = p.getString(kEnginePref);
    final engineType = engineName == RecitationEngineType.sherpa.name
        ? RecitationEngineType.sherpa
        : RecitationEngineType.tilawa;
    final confirmName = p.getString(_kConfirmMode);
    final confirmMode = confirmName == TilawaConfirmMode.delay2500ms.name
        ? TilawaConfirmMode.delay2500ms
        : TilawaConfirmMode.nextWord;
    final rules = p.getStringList(_kPronunciationRules) ?? const <String>[];

    ref.onDispose(() {
      final inst = _instance;
      _instance = null;
      _instanceTier = null;
      if (inst != null) unawaited(inst.dispose());
    });

    return TilawaModelState(
      tier: tier,
      engineType: engineType,
      pronunciationEnabled: p.getBool(_kPronunciation) ?? true,
      pronunciationRules: rules,
      confirmMode: confirmMode,
      countSelfCorrections: p.getBool(_kCountSelfCorrections) ?? false,
      installedModelId: p.getString(_kInstalledModelId),
      installedTier: p.getString(_kInstalledTier),
      installedSha256: p.getString(_kInstalledSha256),
      cachedBytes: p.getInt(_kCachedBytes) ?? 0,
    );
  }

  /// Whether a Mushaf edition slug is Hafs (the only riwayah supported by Tilawa).
  static bool isHafsEdition(String? editionId) {
    if (editionId == null || editionId.isEmpty) return true;
    final lower = editionId.toLowerCase();
    return lower.contains('hafs') ||
        lower.contains('madina') ||
        lower.contains('1441') ||
        lower.contains('1405') ||
        lower.contains('shamarly') ||
        lower == 'default';
  }

  Future<void> setTier(TilawaTier tier) async {
    final normalized = tier == TilawaTier.full
        ? TilawaTier.full
        : TilawaTier.lite;
    if (state.tier == normalized) return;
    await _disposeInstance();
    state = state.copyWith(tier: normalized, error: () => null);
    await _prefs.setString(_kTier, normalized.name);
  }

  Future<void> setEngineType(RecitationEngineType type) async {
    state = state.copyWith(engineType: type);
    await _prefs.setString(kEnginePref, type.name);
  }

  Future<void> setPronunciationEnabled(bool enabled) async {
    state = state.copyWith(pronunciationEnabled: enabled);
    await _prefs.setBool(_kPronunciation, enabled);
  }

  Future<void> setPronunciationRules(List<String> rules) async {
    state = state.copyWith(pronunciationRules: List.unmodifiable(rules));
    await _prefs.setStringList(_kPronunciationRules, rules);
  }

  Future<void> setConfirmMode(TilawaConfirmMode mode) async {
    state = state.copyWith(confirmMode: mode);
    await _prefs.setString(_kConfirmMode, mode.name);
  }

  Future<void> setCountSelfCorrections(bool count) async {
    state = state.copyWith(countSelfCorrections: count);
    await _prefs.setBool(_kCountSelfCorrections, count);
  }

  /// Downloads (if not cached), verifies SHA-256, and warms up the active Tilawa tier.
  /// Once cached in `noBackupFilesDir/tilawa`, subsequent calls run 100% offline.
  Future<Tilawa> ensureReady({
    void Function(LoadProgress progress)? onProgress,
  }) async {
    if (_instance != null && _instanceTier == state.tier) {
      return _instance!;
    }
    await _disposeInstance();
    state = state.copyWith(
      isDownloading: true,
      progressStage: () => 'model',
      progressFraction: 0,
      downloadedBytes: 0,
      totalBytes: 0,
      error: () => null,
    );
    try {
      final tilawa = await Tilawa.create(
        state.toTilawaOptions(
          onProgress: (progress) {
            state = state.copyWith(
              progressStage: () => progress.stage,
              progressFraction: progress.fraction.clamp(0.0, 1.0),
              downloadedBytes: progress.loaded,
              totalBytes: progress.total,
            );
            onProgress?.call(progress);
          },
        ),
      );
      _instance = tilawa;
      _instanceTier = state.tier;

      final modelId = tilawa.model.id;
      final sha256 =
          tilawa.model.sha256 ?? tilawa.capabilities.modelSha256 ?? '';
      final tierName = tilawa.model.tier ?? state.tier.name;
      final cachedBytes = await _measureCacheBytes(state.tier);

      await _prefs.setString(_kInstalledModelId, modelId);
      await _prefs.setString(_kInstalledTier, tierName);
      if (sha256.isNotEmpty) {
        await _prefs.setString(_kInstalledSha256, sha256);
      }
      await _prefs.setInt(_kCachedBytes, cachedBytes);

      state = state.copyWith(
        isDownloading: false,
        progressStage: () => null,
        progressFraction: 1.0,
        installedModelId: () => modelId,
        installedTier: () => tierName,
        installedSha256: () => sha256.isEmpty ? null : sha256,
        cachedBytes: cachedBytes,
        error: () => null,
      );
      return tilawa;
    } catch (e) {
      state = state.copyWith(
        isDownloading: false,
        progressStage: () => null,
        error: () => '$e',
      );
      rethrow;
    }
  }

  /// Verifies that the native Tilawa cache directory still exists on disk when
  /// preferences claim a model is installed (handles user clearing app cache).
  Future<bool> verifyCacheOnDisk() async {
    if (!state.isReadyOffline) return false;
    if (kIsWeb || !Platform.isAndroid) return true;
    try {
      final support = await getApplicationSupportDirectory();
      final tilawaDir = Directory(
        p.join(support.parent.path, 'no_backup', 'tilawa'),
      );
      if (await tilawaDir.exists()) {
        var hasFiles = false;
        await for (final entity in tilawaDir.list(
          recursive: true,
          followLinks: false,
        )) {
          if (entity is File && await entity.length() > 1024) {
            hasFiles = true;
            break;
          }
        }
        if (hasFiles) return true;
      }
      // Directory was wiped externally — reset stale metadata.
      await _prefs.remove(_kInstalledModelId);
      await _prefs.remove(_kInstalledTier);
      await _prefs.remove(_kInstalledSha256);
      await _prefs.remove(_kCachedBytes);
      state = state.copyWith(
        installedModelId: () => null,
        installedTier: () => null,
        installedSha256: () => null,
        cachedBytes: 0,
      );
      return false;
    } catch (_) {
      return state.isReadyOffline;
    }
  }

  /// Deletes cached Tilawa model files from disk (Android `noBackupFilesDir/tilawa`)
  /// and resets stored metadata.
  Future<void> clearCachedModels() async {
    await _disposeInstance();
    try {
      if (!kIsWeb && Platform.isAndroid) {
        final support = await getApplicationSupportDirectory();
        // Android noBackupFilesDir is sibling to filesDir (`../no_backup/tilawa`).
        final appRoot = support.parent;
        final tilawaDir = Directory(
          p.join(appRoot.path, 'no_backup', 'tilawa'),
        );
        if (await tilawaDir.exists()) {
          await tilawaDir.delete(recursive: true);
        }
      }
    } catch (_) {
      // Best-effort filesystem cleanup; metadata is cleared below.
    }
    await _prefs.remove(_kInstalledModelId);
    await _prefs.remove(_kInstalledTier);
    await _prefs.remove(_kInstalledSha256);
    await _prefs.remove(_kCachedBytes);
    state = state.copyWith(
      installedModelId: () => null,
      installedTier: () => null,
      installedSha256: () => null,
      cachedBytes: 0,
      error: () => null,
    );
  }

  Future<void> _disposeInstance() async {
    final inst = _instance;
    _instance = null;
    _instanceTier = null;
    if (inst != null) {
      try {
        await inst.dispose();
      } catch (_) {}
    }
  }

  Future<int> _measureCacheBytes(TilawaTier tier) async {
    try {
      if (!kIsWeb && Platform.isAndroid) {
        final support = await getApplicationSupportDirectory();
        final tilawaDir = Directory(
          p.join(support.parent.path, 'no_backup', 'tilawa'),
        );
        if (await tilawaDir.exists()) {
          var total = 0;
          await for (final entity in tilawaDir.list(
            recursive: true,
            followLinks: false,
          )) {
            if (entity is File) {
              total += await entity.length();
            }
          }
          if (total > 0) return total;
        }
      }
    } catch (_) {}
    // Fallback size estimate when native cache directory is inaccessible (e.g. unit tests).
    return (tier == TilawaTier.full ? 79 : 36) * 1024 * 1024;
  }
}
