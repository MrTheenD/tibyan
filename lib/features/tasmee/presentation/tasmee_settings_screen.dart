import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/ui/look_kit.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tilawa_sdk/tilawa_sdk.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../data/model_manifest.dart';
import '../data/model_store.dart';
import '../data/model_update_checker.dart';
import '../data/tasmee_backend.dart';
import '../data/tasmee_settings.dart';
import '../data/tilawa_model_manager.dart';
import '../domain/alignment_engine.dart';
import '../domain/tasmee_session_request.dart';
import '../domain/word_match.dart';
import 'tasmee_sheets.dart';
import 'tasmee_style.dart';
import 'tasmee_train_card.dart';
import '../../../core/ui/responsive.dart';
import '../../../core/ui/confirm_delete_download.dart';

/// The model on the device: installed or not, and the space it takes.
final tasmeeModelInfoProvider =
    FutureProvider.autoDispose<(InstalledModel?, int)>((ref) async {
      final backend = ref.watch(tasmeeBackendProvider);
      // A background download that lands while this is shown.
      final installs = backend.installs;
      if (installs != null) {
        void changed() => ref.invalidateSelf();
        installs.addListener(changed);
        ref.onDispose(() => installs.removeListener(changed));
      }
      return (await backend.installedModel(), await backend.usedBytes());
    });

/// Asks the reader to download [update] (its size and the Wi‑Fi note first)
/// and installs it; the model in use keeps working until then.
Future<void> openModelUpdate(
  BuildContext context,
  WidgetRef ref,
  ModelManifest update,
) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    // The sheet draws its own frame and handle.
    showDragHandle: false,
    shape: const RoundedRectangleBorder(),
    builder: (sheet) => ModelSheet(
      backend: ref.read(tasmeeBackendProvider),
      update: update,
      onInstalled: (_) => Navigator.pop(sheet),
    ),
  );
  ref
    ..invalidate(tasmeeModelInfoProvider)
    ..invalidate(tasmeeModelUpdateProvider);
}

/// Settings › Tasmee: the defaults of a session, the model, the history.
class TasmeeSettingsScreen extends ConsumerWidget {
  const TasmeeSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    final s = ref.watch(tasmeeSettingsProvider);
    final c = ref.read(tasmeeSettingsProvider.notifier);
    final model = ref.watch(tasmeeModelInfoProvider);
    final update = ref.watch(tasmeeModelUpdateProvider).value;

    Widget title(String text) => Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(8, 16, 8, 6),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: TextStyle(color: t.goldText, fontWeight: FontWeight.w700),
        ),
      ),
    );

    return LookScaffold(
      maxWidth: ContentWidth.text,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            LookTopBar(title: l.tasmeeTitle),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                children: [
                  title(l.tilawaSectionTitle),
                  const _TilawaModelManagerCard(),
                  title(l.tasmeeMode),
                  Card(
                    child: RadioGroup<TasmeeMode>(
                      groupValue: s.mode,
                      onChanged: (v) => v == null ? null : c.setMode(v),
                      child: Column(
                        children: [
                          RadioListTile(
                            value: TasmeeMode.continuous,
                            title: Text(l.tasmeeContinuous),
                            subtitle: Text(l.tasmeeContinuousHint),
                          ),
                          RadioListTile(
                            value: TasmeeMode.verseByVerse,
                            title: Text(l.tasmeeVerseByVerse),
                            subtitle: Text(l.tasmeeVerseByVerseHint),
                          ),
                        ],
                      ),
                    ),
                  ),
                  title(l.tasmeeOnError),
                  Card(
                    child: RadioGroup<ErrorBehavior>(
                      groupValue: s.onError,
                      onChanged: (v) => v == null ? null : c.setOnError(v),
                      child: Column(
                        children: [
                          RadioListTile(
                            value: ErrorBehavior.continueReading,
                            title: Text(l.tasmeeMarkAndGoOn),
                          ),
                          RadioListTile(
                            value: ErrorBehavior.stopToCorrect,
                            title: Text(l.tasmeeStopToCorrect),
                            subtitle: Text(l.tasmeeStopToCorrectHint),
                          ),
                        ],
                      ),
                    ),
                  ),
                  title(l.tasmeeFeedback),
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          title: Text(l.tasmeeToastDuration),
                          subtitle: Slider(
                            value: s.toastSeconds.toDouble(),
                            min: TasmeeSettings.minToast.toDouble(),
                            max: TasmeeSettings.maxToast.toDouble(),
                            divisions:
                                TasmeeSettings.maxToast -
                                TasmeeSettings.minToast,
                            label: l.tasmeeSeconds(
                              context.digits(s.toastSeconds),
                            ),
                            semanticFormatterCallback: (v) =>
                                l.tasmeeSeconds(context.digits(v.round())),
                            onChanged: (v) => c.setToastSeconds(v.round()),
                          ),
                          trailing: Text(
                            l.tasmeeSeconds(context.digits(s.toastSeconds)),
                          ),
                        ),
                        SwitchListTile(
                          title: Text(l.tasmeeVibration),
                          subtitle: Text(l.tasmeeVibrationHint),
                          value: s.vibration,
                          onChanged: c.setVibration,
                        ),
                      ],
                    ),
                  ),
                  title(l.tasmeeStrictness),
                  Card(
                    child: RadioGroup<MatchStrictness>(
                      groupValue: s.strictness,
                      onChanged: (v) => v == null ? null : c.setStrictness(v),
                      child: Column(
                        children: [
                          RadioListTile(
                            value: MatchStrictness.strict,
                            title: Text(l.tasmeeStrict),
                            subtitle: Text(l.tasmeeStrictHint),
                          ),
                          RadioListTile(
                            value: MatchStrictness.medium,
                            title: Text(l.tasmeeMedium),
                            subtitle: Text(l.tasmeeMediumHint),
                          ),
                          RadioListTile(
                            value: MatchStrictness.lenient,
                            title: Text(l.tasmeeLenient),
                            subtitle: Text(l.tasmeeLenientHint),
                          ),
                        ],
                      ),
                    ),
                  ),
                  title(l.tasmeeModelTitle),
                    Card(
                      child: Column(
                        children: [
                          ListTile(
                            leading: Icon(Icons.memory, color: t.goldText),
                            title: Text(switch (model) {
                              AsyncData(value: (final m?, _)) =>
                                l.tasmeeModelInstalled(m.manifest.version),
                              AsyncData() => l.tasmeeModelMissing,
                              _ => '…',
                            }),
                            subtitle: Text(switch (model) {
                              AsyncData(value: (_, final bytes)) =>
                                l.tasmeeModelSpace(
                                  context.digits(
                                    (bytes / (1024 * 1024)).round(),
                                  ),
                                ),
                              _ => '',
                            }, style: TextStyle(color: t.muted)),
                          ),
                          SwitchListTile(
                            key: const ValueKey('tasmee-model-auto-update'),
                            secondary: const Icon(Icons.wifi),
                            title: Text(l.tasmeeAutoUpdateModel),
                            subtitle: Text(
                              l.tasmeeAutoUpdateModelHint,
                              style: TextStyle(color: t.muted),
                            ),
                            value: s.autoUpdateModel,
                            onChanged: c.setAutoUpdateModel,
                          ),
                          if (update != null)
                            ListTile(
                              key: const ValueKey('tasmee-model-update'),
                              leading: Icon(
                                Icons.system_update_alt,
                                color: t.goldText,
                              ),
                              title: Text(
                                l.tasmeeModelUpdateAvailable(
                                  context.digits(
                                    (update.totalBytes / (1024 * 1024)).round(),
                                  ),
                                ),
                              ),
                              trailing: Text(
                                l.tasmeeModelUpdate,
                                style: TextStyle(
                                  color: t.goldText,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              onTap: () =>
                                  openModelUpdate(context, ref, update),
                            ),
                          ListTile(
                            leading: const Icon(Icons.download),
                            title: Text(
                              model.value?.$1 == null
                                  ? l.tasmeeDownloadModel
                                  : l.tasmeeRedownload,
                            ),
                            onTap: () => _download(context, ref),
                          ),
                          ListTile(
                            leading: const Icon(Icons.delete_outline),
                            title: Text(l.tasmeeDeleteModel),
                            enabled: (model.value?.$2 ?? 0) > 0,
                            onTap: () => _delete(context, ref),
                          ),
                        ],
                      ),
                    ),
                  title(l.tasmeeHistory),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.history),
                      title: Text(l.tasmeeClearHistory),
                      subtitle: Text(
                        l.tasmeeClearHistoryHint,
                        style: TextStyle(color: t.muted),
                      ),
                      enabled: s.last != null,
                      onTap: () => _clearHistory(context, ref),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const TasmeeTrainCard(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> _confirm(BuildContext context, String title, String body) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.tasmeeConfirm),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  Future<void> _download(BuildContext context, WidgetRef ref) async {
    final backend = ref.read(tasmeeBackendProvider);
    final installed = ref.read(tasmeeModelInfoProvider).value?.$1;
    if (installed != null) {
      final l = AppLocalizations.of(context);
      if (!await _confirm(
        context,
        l.tasmeeRedownload,
        l.tasmeeRedownloadBody,
      )) {
        return;
      }
      await backend.deleteModel();
      ref.invalidate(tasmeeModelInfoProvider);
      if (!context.mounted) return;
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      // The sheet draws its own frame and handle.
      showDragHandle: false,
      shape: const RoundedRectangleBorder(),
      builder: (sheet) => ModelSheet(
        backend: backend,
        onInstalled: (_) => Navigator.pop(sheet),
      ),
    );
    ref.invalidate(tasmeeModelInfoProvider);
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final bytes = ref.read(tasmeeModelInfoProvider).value?.$2;
    if (!await confirmDeleteDownload(
      context,
      name: l.tasmeeModelName,
      bytes: bytes,
    )) {
      return;
    }
    await ref.read(tasmeeBackendProvider).deleteModel();
    ref.invalidate(tasmeeModelInfoProvider);
  }

  Future<void> _clearHistory(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    if (!await _confirm(
      context,
      l.tasmeeClearHistory,
      l.tasmeeClearHistoryBody,
    )) {
      return;
    }
    unawaited(ref.read(tasmeeSettingsProvider.notifier).clearHistory());
  }
}

enum _TasmeeEngineChoice { tilawaLite, tilawaFull, sherpa }

class _TilawaModelManagerCard extends ConsumerWidget {
  const _TilawaModelManagerCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    final state = ref.watch(tilawaModelManagerProvider);
    final manager = ref.read(tilawaModelManagerProvider.notifier);

    final sizeMb = state.cachedBytes > 0
        ? (state.cachedBytes / (1024 * 1024)).round()
        : state.estimatedMb;

    return Card(
      child: Column(
        children: [
          ListTile(
            leading: Icon(
              state.isReadyOffline
                  ? Icons.offline_pin_outlined
                  : Icons.cloud_download_outlined,
              color: state.isReadyOffline ? Colors.green.shade700 : t.goldText,
            ),
            title: Text(
              state.isReadyOffline
                  ? l.tilawaReadyOffline
                  : l.tilawaNotDownloaded,
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.tasmeeModelSpace(context.digits(sizeMb)),
                  style: TextStyle(color: t.muted),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    Localizations.localeOf(context).languageCode == 'ar'
                        ? (state.isReadyOffline
                              ? 'يعمل ١٠٠٪ دون إنترنت — محرك تلاوة v5 مفعّل ولا يحتاج لنموذج تبيان الإضافي.'
                              : 'تحميل لمرة واحدة للتسميع دون إنترنت — يغني تماماً عن نموذج تبيان القديم.')
                        : (state.isReadyOffline
                              ? '100% offline — Tilawa v5 is active; no separate Tibyan model needed.'
                              : 'One-time download for 100% offline recitation — replaces Tibyan\'s legacy model.'),
                    style: TextStyle(color: t.muted, fontSize: 12),
                  ),
                ),
                if (state.installedSha256 != null &&
                    state.installedSha256!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      '${l.tilawaShaVerified} · ${state.installedSha256!.substring(0, state.installedSha256!.length.clamp(0, 12))}…',
                      style: TextStyle(color: t.muted, fontSize: 12),
                    ),
                  ),
                if (state.error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      state.error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (state.isDownloading)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LinearProgressIndicator(
                    value: state.progressFraction > 0
                        ? state.progressFraction
                        : null,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l.tilawaDownloading(
                      state.progressStage ?? 'model',
                      context.digits((state.progressFraction * 100).round()),
                    ),
                    style: TextStyle(color: t.muted, fontSize: 12),
                  ),
                ],
              ),
            ),
          RadioGroup<_TasmeeEngineChoice>(
            groupValue: state.engineType == RecitationEngineType.sherpa
                ? _TasmeeEngineChoice.sherpa
                : state.tier == TilawaTier.full
                ? _TasmeeEngineChoice.tilawaFull
                : _TasmeeEngineChoice.tilawaLite,
            onChanged: state.isDownloading
                ? (_) {}
                : (v) {
                    if (v == null) return;
                    switch (v) {
                      case _TasmeeEngineChoice.tilawaLite:
                        unawaited(
                          manager
                              .setEngineType(RecitationEngineType.tilawa)
                              .then((_) => manager.setTier(TilawaTier.lite)),
                        );
                      case _TasmeeEngineChoice.tilawaFull:
                        unawaited(
                          manager
                              .setEngineType(RecitationEngineType.tilawa)
                              .then((_) => manager.setTier(TilawaTier.full)),
                        );
                      case _TasmeeEngineChoice.sherpa:
                        unawaited(
                          manager.setEngineType(RecitationEngineType.sherpa),
                        );
                    }
                  },
            child: Column(
              children: [
                RadioListTile<_TasmeeEngineChoice>(
                  key: const ValueKey('tasmee-engine-tilawa-lite'),
                  value: _TasmeeEngineChoice.tilawaLite,
                  title: Text(l.tilawaTierLite),
                  subtitle: Text(l.tilawaTierLiteHint),
                ),
                RadioListTile<_TasmeeEngineChoice>(
                  key: const ValueKey('tasmee-engine-tilawa-full'),
                  value: _TasmeeEngineChoice.tilawaFull,
                  title: Text(l.tilawaTierFull),
                  subtitle: Text(l.tilawaTierFullHint),
                ),
                RadioListTile<_TasmeeEngineChoice>(
                  key: const ValueKey('tasmee-engine-sherpa'),
                  value: _TasmeeEngineChoice.sherpa,
                  title: Text(
                    Localizations.localeOf(context).languageCode == 'ar'
                        ? '${l.tasmeeModelTitle} (Sherpa)'
                        : 'Stock Tibyan (Sherpa)',
                  ),
                  subtitle: Text(
                    Localizations.localeOf(context).languageCode == 'ar'
                        ? 'نموذج تبيان الأساسي — يمكنك تنزيله وإدارته من قسم نموذج التسميع أدناه.'
                        : 'Tibyan's stock Sherpa-ONNX model — download and manage below.',
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          SwitchListTile(
            title: Text(l.tilawaPronunciationMode),
            subtitle: Text(l.tilawaPronunciationModeHint),
            value: state.pronunciationEnabled,
            onChanged: manager.setPronunciationEnabled,
          ),
          SwitchListTile(
            title: Text(l.tilawaImmediateConfirm),
            subtitle: Text(l.tilawaImmediateConfirmHint),
            value: state.confirmMode == TilawaConfirmMode.nextWord,
            onChanged: (v) => manager.setConfirmMode(
              v ? TilawaConfirmMode.nextWord : TilawaConfirmMode.delay2500ms,
            ),
          ),
          SwitchListTile(
            title: Text(l.tilawaCountSelfCorrections),
            subtitle: Text(l.tilawaCountSelfCorrectionsHint),
            value: state.countSelfCorrections,
            onChanged: manager.setCountSelfCorrections,
          ),
          const Divider(height: 1),
          ListTile(
            leading: Icon(
              state.isReadyOffline ? Icons.verified_outlined : Icons.download,
            ),
            title: Text(
              state.isReadyOffline
                  ? (Localizations.localeOf(context).languageCode == 'ar'
                        ? 'التحقق من النموذج المحلي'
                        : 'Verify / Reload Offline Model')
                  : l.tilawaDownloadModel,
            ),
            enabled: !state.isDownloading,
            onTap: () async {
              try {
                await manager.ensureReady();
              } catch (_) {
                // Error is captured in TilawaModelState.error.
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: Text(l.tilawaDeleteModel),
            enabled: !state.isDownloading && state.hasAnyInstalledModel,
            onTap: () => unawaited(manager.clearCachedModels()),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, size: 18, color: t.muted),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l.tilawaHafsOnlyNotice,
                    style: TextStyle(color: t.muted, fontSize: 12, height: 1.5),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
