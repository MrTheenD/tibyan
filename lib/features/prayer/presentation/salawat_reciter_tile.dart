import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../data/adhan_catalog.dart';
import '../data/adhan_downloads.dart';
import '../prayer_providers.dart';

/// The salawat's reciter's name in the interface language.
String salawatReciterName(AppLocalizations l, String slug, bool arabic) {
  if (slug == salawatSlug) return l.salawatAudioName;
  return dhikrReciters
      .firstWhere((m) => m.slug == slug, orElse: () => dhikrReciters.first)
      .name(arabic);
}

/// The avatar's muezzin of a salawat reciter (Minshawi's as before).
Muezzin salawatReciterOf(String slug) => slug == salawatSlug
    ? muezzinOf('minshawi')
    : dhikrReciters.firstWhere(
        (m) => m.slug == slug,
        orElse: () => dhikrReciters.first,
      );

/// «مقرئ الصلاة على النبي»: picks the reciter of the salawat (with the
/// adhan and the salawat reminder) from the library. Choosing one that is
/// not on the device downloads it.
class SalawatReciterTile extends ConsumerWidget {
  const SalawatReciterTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final current = ref.watch(
      prayerSettingsProvider.select((s) => s.salawatReciter),
    );
    return ListTile(
      key: const ValueKey('salawat-reciter'),
      leading: const Icon(Icons.record_voice_over_outlined),
      title: Text(l.salawatReciterTitle),
      subtitle: Text(
        '${salawatReciterName(l, current, arabic)} · ${l.salawatReciterNote}',
      ),
      trailing: const Icon(Icons.expand_more),
      onTap: () => _pick(context, ref, current),
    );
  }

  Future<void> _pick(
    BuildContext context,
    WidgetRef ref,
    String current,
  ) async {
    final l = AppLocalizations.of(context);
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final picked = await showModalBottomSheet<String>(
      context: context,
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final slug in salawatReciterSlugs)
              ListTile(
                key: ValueKey('salawat-reciter-$slug'),
                title: Text(salawatReciterName(l, slug, arabic)),
                trailing: slug == current ? const Icon(Icons.check) : null,
                onTap: () => Navigator.of(sheet).pop(slug),
              ),
          ],
        ),
      ),
    );
    if (picked == null || picked == current) return;
    await ref
        .read(prayerSettingsProvider.notifier)
        .update((x) => x.copyWith(salawatReciter: picked));
    final adhan = ref.read(adhanDownloadsProvider);
    if (!adhan.isInstalled(picked)) {
      unawaited(
        adhan.download(picked, label: salawatReciterName(l, picked, arabic)),
      );
    }
  }
}
