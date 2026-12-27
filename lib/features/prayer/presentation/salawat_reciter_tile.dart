import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/ui/look_kit.dart';
import '../../../core/ui/responsive.dart';
import '../../../l10n/app_localizations.dart';
import '../data/adhan_catalog.dart';
import '../data/adhan_downloads.dart';
import '../prayer_providers.dart';
import 'adhan_library_screen.dart';
import 'adhan_preview_button.dart';
import '../../../core/ui/meta_separator.dart';

/// The sheikh of a salawat reciter: Minshawi for his salawat, else the
/// library's reciter (photo and name, as the adhan's muezzin).
Muezzin salawatReciterOf(String slug) => slug == salawatSlug
    ? muezzinOf('minshawi')
    : dhikrReciters.firstWhere(
        (m) => m.slug == slug,
        orElse: () => dhikrReciters.first,
      );

/// The salawat reciter's name (the sheikh's) in the interface language.
String salawatReciterName(AppLocalizations l, String slug, bool arabic) =>
    salawatReciterOf(slug).name(arabic);

/// «مقرئ الصلاة على النبي», as «المؤذن» in the adhan's settings: the
/// sheikh's photo, name and download state; opens «أذكار وإبتهالات».
class SalawatReciterTile extends ConsumerWidget {
  const SalawatReciterTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final arabic = l.localeName == 'ar';
    final adhan = ref.watch(adhanDownloadsProvider);
    final current = ref.watch(
      prayerSettingsProvider.select((s) => s.salawatReciter),
    );
    final m = salawatReciterOf(current);
    return ListenableBuilder(
      listenable: adhan.changes,
      builder: (context, _) => ListTile(
        key: const ValueKey('salawat-reciter'),
        minTileHeight: 60,
        leading: MuezzinAvatar(muezzin: m, size: 40),
        title: Text(l.salawatReciterTitle),
        subtitle: MetaText(
          l.prayerMuezzinState(
            m.name(arabic),
            adhan.isInstalled(current)
                ? l.adhanDownloaded
                : l.adhanNotDownloaded,
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/prayer/adhkar-library'),
      ),
    );
  }
}

/// «أذكار وإبتهالات»: the salawat's reciters (Minshawi, then the library),
/// each with a preview of what plays, the choice, and its download's
/// actions, as in «مكتبة الأذان».
class AdhkarLibraryScreen extends ConsumerWidget {
  const AdhkarLibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    final arabic = l.localeName == 'ar';
    final current = ref.watch(
      prayerSettingsProvider.select((s) => s.salawatReciter),
    );
    final adhan = ref.watch(adhanDownloadsProvider);
    return LookScaffold(
      maxWidth: ContentWidth.text,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            LookTopBar(title: l.adhkarLibrarySection),
            Expanded(
              // The rows follow the downloads (progress, done), as in
              // «مكتبة الأذان».
              child: ListenableBuilder(
                listenable: adhan.changes,
                builder: (context, _) => ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    Text(
                      l.adhkarLibraryIntro,
                      style: TextStyle(
                        color: t.muted,
                        fontSize: 13,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final slug in salawatReciterSlugs)
                      AdhanLibraryRow(
                        key: ValueKey('adhkar-row-$slug'),
                        muezzin: salawatReciterOf(slug),
                        slug: slug,
                        selected: slug == current,
                        onSelect: () => ref
                            .read(prayerSettingsProvider.notifier)
                            .update((x) => x.copyWith(salawatReciter: slug)),
                        playButton: AdhanPreviewButton(
                          key: ValueKey('adhkar-play-$slug'),
                          slug: slug,
                          name: salawatReciterName(l, slug, arabic),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
