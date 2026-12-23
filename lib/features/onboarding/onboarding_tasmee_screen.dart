import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tilawa_sdk/tilawa_sdk.dart' show TilawaTier;

import '../../core/theme/interface_style.dart';
import '../../core/ui/meta_separator.dart';
import '../../l10n/app_localizations.dart';
import '../mushaf/presentation/widgets/illuminated_frame.dart'
    show NumberFormatter;
import '../tasmee/data/tilawa_model_manager.dart';
import '../tasmee/presentation/tasmee_settings_screen.dart'
    show tasmeeModelInfoProvider;
import 'background_downloads.dart';
import 'onboarding_frame.dart';

/// Whether this platform can run the recitation check (the speech model
/// and the background downloader): every app build but the web one.
final tasmeeSupportedProvider = Provider<bool>((ref) => !kIsWeb);

enum _OnboardingModelChoice { tilawaLite, tilawaFull, sherpa }

/// First launch, step 6: the recitation check's speech models — the two
/// Tilawa offline models (Lite and Full) and the stock Sherpa-ONNX model —
/// with their sizes, Wi‑Fi note, credits, background download, or skip.
class OnboardingTasmeeScreen extends ConsumerStatefulWidget {
  const OnboardingTasmeeScreen({super.key});

  @override
  ConsumerState<OnboardingTasmeeScreen> createState() =>
      _OnboardingTasmeeScreenState();
}

class _OnboardingTasmeeScreenState
    extends ConsumerState<OnboardingTasmeeScreen> {
  _OnboardingModelChoice? _choice;

  _OnboardingModelChoice _effectiveChoice(TilawaModelState tilawa) {
    if (_choice != null) return _choice!;
    if (tilawa.engineType == RecitationEngineType.sherpa) {
      return _OnboardingModelChoice.sherpa;
    }
    return tilawa.tier == TilawaTier.full
        ? _OnboardingModelChoice.tilawaFull
        : _OnboardingModelChoice.tilawaLite;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final look = context.look;
    final locale = Localizations.localeOf(context);
    final isAr = locale.languageCode == 'ar';
    final digits = NumberFormatter(locale);
    final supported = ref.watch(tasmeeSupportedProvider);
    final tilawaState = ref.watch(tilawaModelManagerProvider);
    final choice = _effectiveChoice(tilawaState);
    final isSherpa = choice == _OnboardingModelChoice.sherpa;
    final selectedTier = choice == _OnboardingModelChoice.tilawaFull
        ? TilawaTier.full
        : TilawaTier.lite;

    final manifestState = ref.watch(tasmeeManifestProvider);
    final manifest = manifestState.value;
    // The fetch failed (offline, server down): said so, with a retry,
    // instead of a download button that silently does nothing.
    final manifestFailed =
        manifestState.hasError ||
        (!manifestState.isLoading && manifest == null);
    final sherpaInstalled =
        ref.watch(tasmeeModelInfoProvider).value?.$1 != null;
    final sherpaDownload = ref.watch(tasmeeModelDownloadProvider);
    final sherpaFailed = sherpaDownload?.failed ?? false;
    final sherpaStarted = sherpaDownload != null && !sherpaFailed;
    final sherpaReady = sherpaInstalled || (sherpaDownload?.done ?? false);

    final tilawaReady =
        tilawaState.isReadyOffline && tilawaState.tier == selectedTier;
    final tilawaDownloading = tilawaState.isDownloading;

    final ready = isSherpa ? sherpaReady : tilawaReady;
    final started = isSherpa ? sherpaStarted : tilawaDownloading;
    final failed = isSherpa ? sherpaFailed : (tilawaState.error != null);
    final done = !supported || ready || started;
    final canDownload = isSherpa ? manifest != null : true;

    void retryManifest() => ref.invalidate(tasmeeManifestProvider);

    Future<void> downloadAndStart() async {
      final manager = ref.read(tilawaModelManagerProvider.notifier);
      if (isSherpa) {
        final m = manifest;
        if (m == null) return;
        await manager.setEngineType(RecitationEngineType.sherpa);
        ref.read(tasmeeModelDownloadProvider.notifier).start(m);
      } else {
        await manager.setEngineType(RecitationEngineType.tilawa);
        await manager.setTier(selectedTier);
        unawaited(manager.ensureReady().then((_) {}, onError: (_) {}));
      }
      if (context.mounted) await finishOnboarding(context, ref);
    }

    Widget line(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: look.goldText),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: TextStyle(color: look.sub, height: 1.5)),
          ),
        ],
      ),
    );

    final sherpaSize = manifest != null
        ? l.tasmeeModelSize(
            digits((manifest.totalBytes / (1024 * 1024)).round()),
          )
        : manifestState.isLoading && !manifestState.hasError
        ? l.onbTasmeeChecking
        : l.tasmeeModelSizeUnknown;

    final selectedSize = isSherpa
        ? sherpaSize
        : l.tasmeeModelSize(
            digits(selectedTier == TilawaTier.full ? 79 : 36),
          );

    final downloadingPct = isSherpa
        ? ((sherpaDownload?.fraction ?? 0) * 100).round()
        : (tilawaState.progressFraction * 100).round();

    Widget retry(VoidCallback onPressed) => Align(
      alignment: AlignmentDirectional.centerStart,
      child: OutlinedButton.icon(
        key: const ValueKey('onboarding-tasmee-retry'),
        onPressed: onPressed,
        icon: const Icon(Icons.refresh, size: 18),
        label: Text(l.downloadRetry),
      ),
    );

    return OnboardingFrame(
      step: OnboardingStep.tasmee,
      title: l.onbTasmeeTitle,
      nextLabel: done ? l.onbStart : l.onbTasmeeDownload,
      onNext: done ? () => finishOnboarding(context, ref) : downloadAndStart,
      nextEnabled: done || canDownload,
      secondary: done
          ? null
          : TextButton(
              key: const ValueKey('onboarding-skip-step'),
              onPressed: () => finishOnboarding(context, ref),
              child: Text(l.onbSkip),
            ),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: look.control,
                      borderRadius: BorderRadius.circular(look.radius / 1.5),
                    ),
                    child: Icon(Icons.graphic_eq, color: look.onControl),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: MetaText(
                      !supported
                          ? l.onbTasmeeUnsupported
                          : ready
                          ? l.onbTasmeeReady
                          : started
                          ? l.onbTasmeeDownloading(digits(downloadingPct))
                          : selectedSize,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: look.ink,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                l.onbTasmeeBody,
                style: TextStyle(color: look.ink, height: 1.6),
              ),
              if (supported) ...[
                const SizedBox(height: 12),
                RadioGroup<_OnboardingModelChoice>(
                  groupValue: choice,
                  onChanged: (v) {
                    if (v != null) setState(() => _choice = v);
                  },
                  child: Column(
                    children: [
                      RadioListTile<_OnboardingModelChoice>(
                        key: const ValueKey('onboarding-model-tilawa-lite'),
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        value: _OnboardingModelChoice.tilawaLite,
                        title: Text(l.tilawaTierLite),
                        subtitle: Text(l.tilawaTierLiteHint),
                      ),
                      RadioListTile<_OnboardingModelChoice>(
                        key: const ValueKey('onboarding-model-tilawa-full'),
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        value: _OnboardingModelChoice.tilawaFull,
                        title: Text(l.tilawaTierFull),
                        subtitle: Text(l.tilawaTierFullHint),
                      ),
                      RadioListTile<_OnboardingModelChoice>(
                        key: const ValueKey('onboarding-model-sherpa'),
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        value: _OnboardingModelChoice.sherpa,
                        title: Text(
                          isAr
                              ? '${l.tasmeeModelTitle} (Sherpa)'
                              : 'Stock Tibyan (Sherpa)',
                        ),
                        subtitle: Text(sherpaSize),
                      ),
                    ],
                  ),
                ),
              ],
              if (supported &&
                  isSherpa &&
                  !ready &&
                  !started &&
                  manifestState.isLoading &&
                  !manifestFailed)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: LinearProgressIndicator(),
                ),
              if (supported &&
                  isSherpa &&
                  !ready &&
                  !started &&
                  manifestFailed) ...[
                line(Icons.cloud_off_outlined, l.onbTasmeeManifestFailed),
                retry(retryManifest),
              ],
              if (supported &&
                  isSherpa &&
                  failed &&
                  !ready &&
                  manifest != null) ...[
                line(Icons.error_outline, l.onbTasmeeFailed),
                retry(
                  () => ref
                      .read(tasmeeModelDownloadProvider.notifier)
                      .start(manifest),
                ),
              ],
              if (supported) ...[
                line(Icons.wifi, l.tasmeeModelWifiNote),
                line(Icons.lock_outline, l.tasmeeModelVoiceStays),
              ],
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  key: const ValueKey('onboarding-model-sources'),
                  onPressed: () => context.push('/mushaf/about'),
                  icon: const Icon(Icons.info_outline, size: 18),
                  label: Text(l.tasmeeModelDetails),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
