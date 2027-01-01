import 'dart:async';

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/db/content_database.dart';
import '../../../core/db/user_database.dart';
import '../../../core/settings/app_settings.dart';
import '../../../core/settings/settings_controller.dart';
import '../../../core/ui/app_toast.dart';
import '../../../core/ui/look_kit.dart';
import '../../../l10n/app_localizations.dart';
import '../../audio/ayah_repeat_sheet.dart';
import '../../audio/recitation.dart';
import '../../books/books_providers.dart';
import '../../books/presentation/asbab_section.dart';
import '../../books/presentation/book_section.dart';
import '../../content_extras/verse_audio_index.dart';
import '../../hifz/hifz_providers.dart';
import '../../hifz/presentation/similar_sheet.dart';
import '../../khatma/presentation/journal_screen.dart';
import '../../reading/under_verse.dart';
import '../../share_image/share_preview_screen.dart';
import '../../share_video/share_video_screen.dart';
import '../../tafsir/tafsir_screen.dart';
import '../../word_study/word_study_sheet.dart';
import '../data/riwaya_data.dart';
import '../data/tajweed.dart';
import '../data/verse_share.dart';
import '../mushaf_providers.dart';
import 'mushaf_screen.dart' show surahName;
import 'study_preview.dart';
import 'verse_tajweed.dart';
import 'widgets/fasil_sheet.dart';
import 'widgets/illuminated_frame.dart';
import 'widgets/mushaf_page.dart';
import 'widgets/verse_services.dart';

/// Shared actions for the reader and a search result. The displayed range
/// uses edition numbers; [firstHafs] can retain the precise search result
/// when the edition combines more than one Hafs verse.
Widget buildVerseServices(
  BuildContext context,
  WidgetRef ref,
  List<VerseKey> range, {
  required RiwayaData? riwayaData,
  required int Function() page,
  required VoidCallback onClose,
  required VoidCallback onMultiSelect,
  required FutureOr<String> Function() verseText,
  VoidCallback? onWordStudy,
  VoidCallback? onMemorize,
  VoidCallback? clearSelection,
  VoidCallback? before,
  VerseKey? firstHafs,
  bool embedded = false,
}) {
  final container = ProviderScope.containerOf(context, listen: false);
  final underVerse = ref.watch(settingsProvider.select((s) => s.underVerse));
  final surahs = ref.watch(surahsProvider).value;
  final edition = ref.watch(editionProvider);
  VoidCallback act(VoidCallback f) => () {
    before?.call();
    f();
  };
  VoidCallback? maybe(VoidCallback? f) => f == null ? null : act(f);
  final hafs = firstHafs ?? hafsKeyOf(riwayaData, range.first);
  Future<void> openReflection() async {
    final data = riwayaData;
    final verses = <VerseKey>{
      if (firstHafs != null)
        firstHafs
      else
        for (final verse in range)
          if (data == null) verse else ...data.toHafs(verse.surah, verse.ayah),
    };
    if (verses.isEmpty) return;
    await showReflectionSheet(
      context,
      surah: verses.first.surah,
      ayah: verses.first.ayah,
      additionalVerses: [for (final v in verses.skip(1)) (v.surah, v.ayah)],
    );
  }

  final preview = studyPreviewEnabled && range.length == 1;
  String reference() {
    final verse = range.first;
    final surah = surahs?.where((s) => s.id == verse.surah).firstOrNull;
    final name = surah == null
        ? studyText(context, 'السورة', 'Surah')
        : surahName(context, surah);
    final n = NumberFormatter(Localizations.localeOf(context))(verse.ayah);
    return '$name · ${studyText(context, 'الآية', 'Verse')} $n';
  }

  void openTafsir({bool compare = false}) {
    final verse = range.first;
    final riwaya = edition.riwaya;
    showTafsirSheet(
      context,
      surah: hafs.surah,
      ayah: hafs.ayah,
      riwaya: riwaya == Riwaya.hafs ? null : riwaya,
      riwayaAyah: riwaya == Riwaya.hafs ? null : verse.ayah,
      startComparing: compare,
    );
  }

  return LookTheme(
    child: VerseServicesPanel(
      verses: range,
      surahs: surahs,
      embedded: embedded,
      onMark: (kind) {
        before?.call();
        placeVerseServiceMark(
          context,
          container,
          kind,
          range.first,
          hafs,
          page(),
        );
      },
      onSaveToFasil: act(
        () => showSaveToFasil(context, ref, verse: hafs, page: page()),
      ),
      onClose: act(onClose),
      onMultiSelect: act(onMultiSelect),
      // The tajweed data is of Hafs alone.
      tajweed: range.length == 1 && editionHasTajweed(edition)
          ? VerseTajweedCard(
              surah: hafs.surah,
              ayah: hafs.ayah,
              onOpen: act(
                () => context.push(verseTajweedLocation(hafs.surah, hafs.ayah)),
              ),
            )
          : null,
      onListen: act(() {
        final one = range.length == 1;
        clearSelection?.call();
        container
            .read(recitationProvider.notifier)
            .play(
              range.first.surah,
              from: range.first.ayah,
              // Several verses: that stretch, repeated as set.
              to: one ? null : range.last.ayah,
            );
      }),
      // One surah's verses (edition numbers, as the recitation of the
      // edition's riwaya counts them): the repeat sheet for hifz.
      onRepeat: act(() {
        final first = range.first;
        final last = range.last;
        clearSelection?.call();
        showAyahRepeatSheet(
          context,
          surah: first.surah,
          from: first.ayah,
          to: last.surah == first.surah ? last.ayah : null,
        );
      }),
      // Tafsir and translation are keyed by Hafs numbers; from a
      // riwaya the screen also names the verse as read there.
      onTafsir: act(openTafsir),
      onStudyPreview: !preview
          ? null
          : act(() async {
              final action = await openStudyPreview(
                context,
                closeServices: embedded ? () {} : onClose,
                reference: reference(),
              );
              if (!context.mounted || action == null) return;
              final h = hafs;
              switch (action) {
                case StudyAction.tafsir:
                  openTafsir(compare: true);
                case StudyAction.words:
                  await showVerseMeanings(context, verses: [h]);
                case StudyAction.note:
                  await openReflection();
              }
            }),
      onQiraatPreview: !preview || edition.isRiwaya
          ? null
          : act(() {
              final h = range.first;
              final label = reference();
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => LookTheme(
                    child: QiraatStudyPreview(
                      surah: h.surah,
                      ayah: h.ayah,
                      reference: label,
                    ),
                  ),
                ),
              );
            }),
      onVoicePreview:
          !preview || defaultTargetPlatform != TargetPlatform.android
          ? null
          : act(() async {
              final open = await showVoiceStudyPreview(context);
              if (context.mounted && open == true) openTafsir();
            }),
      // Word study reads the Hafs text's words: on a riwaya's
      // pages it needs the pack's word boxes, and opens only
      // for a word that is exactly a Hafs word (_pickAt).
      onWordStudy: edition.isRiwaya && !(riwayaData?.hasWordBoxes ?? false)
          ? null
          : maybe(onWordStudy),
      // Meanings and reflections are kept by Hafs verse: a riwaya
      // verse opens those of the Hafs verses it covers.
      onWordMeanings: act(
        () => showVerseMeanings(
          context,
          verses: [
            if (firstHafs != null)
              firstHafs
            else if (riwayaData == null)
              ...range
            else
              for (final v in range) ...riwayaData.toHafs(v.surah, v.ayah),
          ],
        ),
      ),
      similarCount: range.length == 1
          ? ref.watch(similarCountProvider((hafs.surah, hafs.ayah))).value ?? 0
          : 0,
      onSimilar: act(() {
        final h = hafs;
        showSimilarSheet(context, surah: h.surah, ayah: h.ayah);
      }),
      onMemorize: maybe(onMemorize),
      // Occasions of revelation are kept by Hafs verse.
      asbabCount: range.length == 1
          ? ref
                .watch(asbabProvider((surah: hafs.surah, ayah: hafs.ayah)))
                .length
          : 0,
      onAsbab: act(() {
        final h = hafs;
        showAsbabSheet(context, surah: h.surah, ayah: h.ayah);
      }),
      // A tafsir read aloud, by Hafs verse (flag tafsir_audio).
      onTafsirAudio: range.length != 1
          ? null
          : switch (ref
                .watch(
                  tafsirAudioForVerseProvider((
                    surah: hafs.surah,
                    ayah: hafs.ayah,
                  )),
                )
                .value
                ?.firstOrNull) {
              (final index, _) => act(() {
                final h = hafs;
                clearSelection?.call();
                container
                    .read(recitationProvider.notifier)
                    .playTafsir(index, h.surah, h.ayah);
              }),
              null => null,
            },
      munasabatCount: range.length == 1
          ? ref
                .watch(munasabatProvider((surah: hafs.surah, ayah: hafs.ayah)))
                .length
          : 0,
      onMunasabat: act(() {
        final h = hafs;
        showBookSheet(
          context,
          spec: BookSectionSpec.munasabat,
          surah: h.surah,
          ayah: h.ayah,
        );
      }),
      onReflect: act(() {
        if (!embedded) onClose();
        unawaited(openReflection());
      }),
      // The text is Tanzil's, which is the Hafs text: a riwaya
      // edition shares only the picture of its page.
      onCopy: edition.isRiwaya
          ? null
          : act(() async {
              final text = await verseText();
              if (context.mounted) await copyServiceVerseText(context, text);
            }),
      onShareText: maybe(
        edition.isRiwaya
            ? null
            : () async {
                final text = await verseText();
                if (context.mounted) await shareServiceVerseText(context, text);
              },
      ),
      onShareImage: act(() => showSharePreview(context, range)),
      // A riwaya edition's screen says it is not offered there yet.
      onShareVideo: act(() => showShareVideo(context, range)),
      preview: underVerse.isEmpty
          ? null
          : UnderVerseTexts(surah: hafs.surah, ayah: hafs.ayah),
    ),
  );
}

Future<void> placeVerseServiceMark(
  BuildContext context,
  ProviderContainer container,
  MarkKind kind,
  VerseKey v,
  VerseKey hafs,
  int page, {
  bool auto = false,
}) async {
  final l = AppLocalizations.of(context);
  final name = switch (kind) {
    MarkKind.reading => l.markReading,
    MarkKind.review => l.markReview,
    MarkKind.hifz => l.markHifz,
    MarkKind.tadabbur => l.markTadabbur,
  };
  // Marks are kept in Hafs numbers; the message names the verse as read.
  // Every fasil follows the reader's look; the first one asks it.
  final placed = await placeFixedFasil(
    context,
    container,
    kind,
    name: name,
    surah: hafs.surah,
    ayah: hafs.ayah,
    page: page,
  );
  if (!placed) return;
  unawaited(HapticFeedback.lightImpact());
  if (!context.mounted) return;
  final surahs = container.read(surahsProvider).value;
  final sName = surahs == null ? '' : surahName(context, surahs[v.surah - 1]);
  final digits = NumberFormatter(Localizations.localeOf(context));
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      appToast(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(milliseconds: 1600),
        content: Text(
          auto
              ? l.autoFasil(sName, digits(v.ayah))
              : l.markMoved(name, sName, digits(v.ayah)),
        ),
      ),
    );
}

String formatServiceVerseText(
  BuildContext context,
  List<AyahRow> verses,
  List<SurahRow>? surahs,
) {
  final l = AppLocalizations.of(context);
  return composeVerseText(
    verses: verses,
    surahLabel: (s) =>
        l.surahWord(surahs == null ? '' : surahName(context, surahs[s - 1])),
    digits: NumberFormatter(Localizations.localeOf(context)).call,
    range: (s, a, b) => l.verseRange(s, a, b),
  );
}

Future<void> copyServiceVerseText(BuildContext context, String text) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  await Clipboard.setData(ClipboardData(text: text));
  if (messenger.mounted) {
    messenger.showSnackBar(appToast(content: Text(l.copied)));
  }
}

Future<void> shareServiceVerseText(BuildContext context, String text) async {
  final box = context.findRenderObject();
  final origin = box is RenderBox
      ? box.localToGlobal(Offset.zero) & box.size
      : null;
  await SharePlus.instance.share(
    ShareParams(text: text, sharePositionOrigin: origin),
  );
}
