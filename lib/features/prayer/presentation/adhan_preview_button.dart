import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/app_toast.dart';
import '../../../l10n/app_localizations.dart';
import '../data/adhan_catalog.dart';
import '../data/adhan_downloads.dart';
import '../services/prayer_native.dart';
import '../services/prayer_runtime.dart';

/// The recording (or extra) playing in the app's preview, shared by the
/// buttons on every screen so only one shows «stop».
final adhanPreviewing = ValueNotifier<String?>(null);

/// The file a preview of [slug] plays.
String adhanPreviewFileOf(String slug) => switch (slug) {
  duaSlug => 'dua_shaarawy.m4a',
  salawatSlug => 'salawat_minshawi.m4a',
  // A library reciter's preview: its clip, the same one the salawat plays.
  _ when isDhikrSlug(slug) => salawatFileName(slug),
  _ => 'full.m4a',
};

/// Play / stop for one adhan-library recording (a muezzin's adhan, the
/// dua after it, the salawat), as in the library: a recording not on the
/// device is downloaded first (quietly, no notification) and plays when it
/// arrives; a second tap cancels the download or stops the sound.
class AdhanPreviewButton extends ConsumerStatefulWidget {
  const AdhanPreviewButton({super.key, required this.slug, required this.name});

  final String slug;
  final String name;

  @override
  ConsumerState<AdhanPreviewButton> createState() => _AdhanPreviewButtonState();
}

class _AdhanPreviewButtonState extends ConsumerState<AdhanPreviewButton> {
  bool _waiting = false;

  /// Read once: `ref` must not be used in [dispose].
  AdhanDownloads? _downloads;
  AdhanDownloads get _adhan => _downloads!;
  PrayerNative get _native => ref.read(prayerNativeProvider);

  @override
  void initState() {
    super.initState();
    _downloads = ref.read(adhanDownloadsProvider);
    _downloads!.changes.addListener(_onChange);
  }

  @override
  void dispose() {
    _downloads?.changes.removeListener(_onChange);
    super.dispose();
  }

  /// The download started by a tap finished: play it, or say it failed.
  void _onChange() {
    if (!mounted || !_waiting) return;
    switch (_adhan.stateOf(widget.slug).phase) {
      case AdhanPhase.installed:
        setState(() => _waiting = false);
        unawaited(_play());
      case AdhanPhase.failed:
        setState(() => _waiting = false);
        _failed();
      default:
        break;
    }
  }

  void _failed() {
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        appToast(
          content: Text(
            AppLocalizations.of(context).downloadFailedOne(widget.name),
          ),
          action: SnackBarAction(
            label: AppLocalizations.of(context).downloadRetry,
            onPressed: _tap,
          ),
        ),
      );
  }

  Future<void> _play() async {
    final file = await _adhan.fileOf(
      widget.slug,
      adhanPreviewFileOf(widget.slug),
    );
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    adhanPreviewing.value = widget.slug;
    // In the app only: a preview posts no notification.
    await _native.play(
      [file.path],
      title: l.adhanPreview(widget.name),
      preview: true,
    );
  }

  Future<void> _tap() async {
    if (adhanPreviewing.value == widget.slug && _native.playing.value) {
      adhanPreviewing.value = null;
      await _native.stop();
      return;
    }
    if (_waiting) {
      setState(() => _waiting = false);
      await _adhan.cancel(widget.slug);
      return;
    }
    if (_adhan.isInstalled(widget.slug)) return _play();
    setState(() => _waiting = true);
    final ok = await _adhan.download(
      widget.slug,
      label: widget.name,
      quiet: true,
    );
    if (!mounted || !_waiting) return;
    if (!ok) {
      setState(() => _waiting = false);
      _failed();
    }
    // Otherwise [_onChange] plays it once the files are installed.
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([_native.playing, adhanPreviewing]),
      builder: (context, _) {
        final playing =
            _native.playing.value && adhanPreviewing.value == widget.slug;
        final st = _adhan.stateOf(widget.slug);
        return IconButton(
          tooltip: _waiting
              ? l.downloadCancelItem(widget.name)
              : playing
              ? l.adhanStop
              : l.adhanPreview(widget.name),
          onPressed: _tap,
          icon: _waiting
              ? Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(
                        value:
                            st.phase == AdhanPhase.downloading &&
                                st.progress > 0
                            ? st.progress
                            : null,
                        strokeWidth: 2.5,
                      ),
                    ),
                    const Icon(Icons.close, size: 14),
                  ],
                )
              : Icon(
                  playing
                      ? Icons.stop_circle_outlined
                      : Icons.play_circle_outline,
                ),
        );
      },
    );
  }
}
