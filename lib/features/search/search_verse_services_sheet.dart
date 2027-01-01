import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/settings/app_settings.dart';
import '../../core/ui/app_toast.dart';
import '../../l10n/app_localizations.dart';
import '../khatma/domain/khatmah.dart' show EntryPoint;
import '../mushaf/data/riwaya_data.dart';
import '../mushaf/mushaf_providers.dart';
import '../mushaf/presentation/navigation.dart';
import '../mushaf/presentation/verse_services_actions.dart';
import '../mushaf/presentation/widgets/mushaf_page.dart';

/// A result names a verse in Hafs. Keep that key for stored services, and
/// use the displayed edition's key for its title, page and recitation.
Future<void> showSearchVerseServices(
  BuildContext context,
  WidgetRef ref,
  VerseKey hafs,
) async {
  final edition = ref.read(editionProvider);
  RiwayaData? data;
  VerseKey? verse;
  int? page;
  try {
    data = await ref.read(riwayaDataProvider.future);
    if (!context.mounted || edition != ref.read(editionProvider)) return;
    verse = edition.isRiwaya ? data?.fromHafs(hafs.surah, hafs.ayah) : hafs;
    if (verse != null) {
      page = edition.isRiwaya
          ? data?.pageOf(verse.surah, verse.ayah)
          : await ref.read(versePageProvider((hafs.surah, hafs.ayah)).future);
    }
  } on Exception {
    // The edition's page or its downloaded index could not be loaded.
  }
  if (!context.mounted || edition != ref.read(editionProvider)) return;
  if (ModalRoute.of(context)?.isCurrent != true) return;
  if (page == null || verse == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      appToast(
        content: Text(AppLocalizations.of(context).searchServicesUnavailable),
      ),
    );
    return;
  }
  final editionVerse = verse;
  final editionPage = page;

  unawaited(HapticFeedback.lightImpact());
  var closed = false;
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (sheet) {
      void close() {
        if (closed ||
            !sheet.mounted ||
            ModalRoute.of(sheet)?.isCurrent != true) {
          return;
        }
        closed = true;
        Navigator.of(sheet).pop();
      }

      void openReader({MushafVerseAction? action, bool memorize = false}) {
        final at = mushafLocation(
          editionPage,
          surah: hafs.surah,
          ayah: hafs.ayah,
          entry: EntryPoint.search,
          visit: true,
          verseAction: action,
        );
        final scope = '${editionVerse.surah}:${editionVerse.ayah}';
        unawaited(
          context.push<void>(
            memorize ? '$at&memorize=1&from=$scope&to=$scope' : at,
          ),
        );
      }

      return Consumer(
        builder: (_, sheetRef, _) => buildVerseServices(
          context,
          sheetRef,
          [editionVerse],
          riwayaData: data,
          firstHafs: hafs,
          page: () => editionPage,
          onClose: close,
          before: close,
          onMultiSelect: () =>
              openReader(action: MushafVerseAction.multiSelect),
          onWordStudy: () => openReader(action: MushafVerseAction.wordStudy),
          onMemorize: () => openReader(memorize: true),
          verseText: () async {
            final repo = ref.read(mushafRepositoryProvider);
            final surahs = ref.read(surahsProvider).value;
            final row = await repo.ayah(hafs.surah, hafs.ayah);
            return context.mounted
                ? formatServiceVerseText(context, [row], surahs)
                : '';
          },
        ),
      );
    },
  );
}
