import 'package:flutter/material.dart';

import '../../../core/ui/look_kit.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../content_extras/tafsir_library.dart';

import '../../prayer/data/adhan_catalog.dart';

import '../../../core/theme/app_theme.dart';
import '../../audio/recitation.dart';
import '../../../l10n/app_localizations.dart';
import '../mushaf_providers.dart';
import '../../tasmee/data/tasmee_backend.dart';
import '../data/credits_service.dart';
import 'source_names.dart';
import '../../tasbih/tasbih_providers.dart' show appAdhkarProvider;
import '../../../core/ui/responsive.dart';
import '../../../core/ui/meta_separator.dart';

/// Where the text and pages come from, their licences, and open review notes.
class AboutMushafScreen extends ConsumerWidget {
  const AboutMushafScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    final sources = ref.watch(sourcesProvider).value;
    final reviewCount = ref.watch(reviewNoteCountProvider).value;
    final adhkar = ref.watch(appAdhkarProvider).value;
    final reciters = {
      for (final r in ref.watch(recitersProvider).value ?? const [])
        r.id: Localizations.localeOf(context).languageCode == 'ar'
            ? r.nameAr
            : r.nameEn,
    };

    return LookScaffold(
      maxWidth: ContentWidth.text,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            LookTopBar(title: l.aboutMushafTitle),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(l.aboutMushafIntro, style: const TextStyle(height: 1.7)),
                  const SizedBox(height: 12),
                  if (reviewCount != null && reviewCount > 0)
                    Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: Icon(
                          Icons.rate_review_outlined,
                          color: t.goldText,
                        ),
                        title: Text(l.reviewNotesTitle),
                        subtitle: Text(
                          l.reviewNotesBody(reviewCount, '$reviewCount'),
                          style: const TextStyle(height: 1.6),
                        ),
                      ),
                    ),
                  for (final s in sources ?? const [])
                    Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Builder(
                        builder: (context) {
                          final named = sourceText(
                            s.key,
                            Localizations.localeOf(context).languageCode,
                          );
                          final credit = Credits.remoteEntry(s.key);
                          final version = credit?.editionVersion ?? s.version;
                          return ExpansionTile(
                            leading: creditLogo(s.key),
                            title: Text(named?.title ?? s.title),
                            subtitle: Text(
                              named?.publisher ?? s.publisher,
                              style: TextStyle(color: t.muted),
                            ),
                            expandedCrossAxisAlignment:
                                CrossAxisAlignment.start,
                            childrenPadding: const EdgeInsets.fromLTRB(
                              16,
                              0,
                              16,
                              16,
                            ),
                            children: [
                              if (version != null)
                                Text(l.versionShort(version)),
                              Text(l.licenseLabel(named?.license ?? s.license)),
                              SelectableText(
                                credit?.url ?? s.url,
                                style: TextStyle(color: t.accent),
                              ),
                              const SizedBox(height: 6),
                              MetaText(
                                creditLine(
                                      s.key,
                                      Localizations.localeOf(context)
                                          .languageCode,
                                      version: s.version,
                                    ) ??
                                    s.attribution,
                                style: TextStyle(color: t.muted),
                              ),
                              if (s.notice != null) ...[
                                const SizedBox(height: 8),
                                // The source's notice, shown exactly as published.
                                Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: SelectableText(
                                    s.notice!,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      height: 1.5,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                    ),
                  for (final s in bundledSources)
                    if (s.key == recitationModelSourceKey) ...[
                      Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ExpansionTile(
                          leading: Icon(Icons.graphic_eq, color: t.goldText),
                          title: Text(l.tilawaAttributionTitle),
                          subtitle: Text(
                            l.tilawaAttributionPublisher,
                            style: TextStyle(color: t.muted),
                          ),
                          expandedCrossAxisAlignment: CrossAxisAlignment.start,
                          childrenPadding: const EdgeInsets.fromLTRB(
                            16,
                            0,
                            16,
                            16,
                          ),
                          children: [
                            Text(l.licenseLabel(l.tilawaAttributionLicense)),
                            SelectableText(
                              'https://github.com/yazinsai/tilawa',
                              style: TextStyle(color: t.accent),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              l.tilawaAttributionCredit,
                              style: TextStyle(color: t.muted),
                            ),
                          ],
                        ),
                      ),
                      _RecitationModelSource(
                        url: Credits.remoteEntry(s.key)?.url ?? s.url,
                      ),
                    ] else
                      Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Builder(
                          builder: (context) {
                            final named = sourceText(
                              s.key,
                              Localizations.localeOf(context).languageCode,
                            )!;
                            final credit = Credits.remoteEntry(s.key);
                            return ExpansionTile(
                              leading: creditLogo(s.key),
                              title: Text(named.title),
                              subtitle: Text(
                                named.publisher,
                                style: TextStyle(color: t.muted),
                              ),
                              expandedCrossAxisAlignment:
                                  CrossAxisAlignment.start,
                              childrenPadding: const EdgeInsets.fromLTRB(
                                16,
                                0,
                                16,
                                16,
                              ),
                              children: [
                                Text(
                                  l.versionShort(
                                    credit?.editionVersion ??
                                        s.version.substring(0, 7),
                                  ),
                                ),
                                Text(l.licenseLabel(named.license)),
                                SelectableText(
                                  credit?.url ?? s.url,
                                  style: TextStyle(color: t.goldText),
                                ),
                                const SizedBox(height: 6),
                                MetaText(
                                  named.credit,
                                  style: TextStyle(color: t.muted),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                  // The downloadable tafsir packs (tafsir library).
                  for (final s in tafsirLibrarySources)
                    Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      key: ValueKey('source-${s.key}'),
                      child: Builder(
                        builder: (context) {
                          final named = sourceText(
                            s.key,
                            Localizations.localeOf(context).languageCode,
                          )!;
                          final credit = Credits.remoteEntry(s.key);
                          return ExpansionTile(
                            leading: creditLogo(s.key),
                            title: Text(named.title),
                            subtitle: Text(
                              named.publisher,
                              style: TextStyle(color: t.muted),
                            ),
                            expandedCrossAxisAlignment:
                                CrossAxisAlignment.start,
                            childrenPadding: const EdgeInsets.fromLTRB(
                              16,
                              0,
                              16,
                              16,
                            ),
                            children: [
                              Text(
                                l.versionShort(
                                  credit?.editionVersion ?? s.version,
                                ),
                              ),
                              Text(l.licenseLabel(named.license)),
                              SelectableText(
                                credit?.url ?? s.url,
                                style: TextStyle(color: t.accent),
                              ),
                              const SizedBox(height: 6),
                              MetaText(
                                named.credit,
                                style: TextStyle(color: t.muted),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  for (final key in Credits.addedKeys)
                    _AdditionalSource(key: ValueKey(key), sourceKey: key),
                  Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ExpansionTile(
                      title: Text(l.reciterPhotosTitle),
                      subtitle: Text(
                        l.reciterPhotosNote,
                        style: TextStyle(color: t.muted),
                      ),
                      expandedCrossAxisAlignment: CrossAxisAlignment.start,
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      children: [
                        for (final c in reciterPhotoCredits) ...[
                          const SizedBox(height: 8),
                          Text(
                            reciters[c.reciter] ?? '${c.reciter}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            l.reciterPhotoCredit(
                              c.author ?? l.unknownAuthor,
                              c.license,
                            ),
                            style: TextStyle(color: t.muted),
                          ),
                          SelectableText(
                            c.url,
                            style: TextStyle(color: t.accent),
                          ),
                        ],
                        for (final id in reciterPhotosWithPermission) ...[
                          const SizedBox(height: 8),
                          Text(
                            reciters[id] ?? '$id',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            l.reciterPhotoWithPermission,
                            style: TextStyle(color: t.muted),
                          ),
                        ],
                      ],
                    ),
                  ),
                  // «المسبحة»: its adhkar's source and the click's licence.
                  if (adhkar != null)
                    Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ExpansionTile(
                        title: Text(l.tasbihSourcesTitle),
                        subtitle: Text(
                          adhkar.sources.map((s) => s.license).join('، '),
                          style: TextStyle(color: t.muted),
                        ),
                        expandedCrossAxisAlignment: CrossAxisAlignment.start,
                        childrenPadding: const EdgeInsets.fromLTRB(
                          16,
                          0,
                          16,
                          16,
                        ),
                        children: [
                          for (final s in adhkar.sources) ...[
                            const SizedBox(height: 8),
                            Text(l.licenseLabel(s.license)),
                            Text(l.versionShort(s.commit.substring(0, 7))),
                            SelectableText(
                              s.url,
                              style: TextStyle(color: t.accent),
                            ),
                          ],
                          const SizedBox(height: 6),
                          Text(
                            l.tasbihClickNote,
                            style: TextStyle(color: t.muted),
                          ),
                        ],
                      ),
                    ),
                  // «مواقيت الصلاة»: the adhan library and the city list.
                  Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ExpansionTile(
                      title: Text(l.adhanSourcesTitle),
                      subtitle: Text(
                        adhanLicense,
                        style: TextStyle(color: t.muted),
                      ),
                      expandedCrossAxisAlignment: CrossAxisAlignment.start,
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      children: [
                        Text(l.adhanSourcesBody(adhanLicense)),
                        const SizedBox(height: 6),
                        for (final m in muezzins)
                          MetaText(
                            '${m.name(Localizations.localeOf(context).languageCode == 'ar')} · ${l.adhanLicense(adhanLicense)}',
                            style: TextStyle(color: t.muted),
                          ),
                        const SizedBox(height: 6),
                        SelectableText(
                          adhanLicenseUrl,
                          style: TextStyle(color: t.accent),
                        ),
                      ],
                    ),
                  ),
                  Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ExpansionTile(
                      title: Text(l.iconsSourceTitle),
                      expandedCrossAxisAlignment: CrossAxisAlignment.start,
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      children: [Text(l.iconsSourceBody)],
                    ),
                  ),
                  Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ExpansionTile(
                      title: Text(l.citiesSourceTitle),
                      expandedCrossAxisAlignment: CrossAxisAlignment.start,
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      children: [Text(l.citiesSourceBody)],
                    ),
                  ),
                  Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ExpansionTile(
                      title: Text(l.digitsFontTitle),
                      expandedCrossAxisAlignment: CrossAxisAlignment.start,
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      children: [Text(l.digitsFontNote)],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdditionalSource extends StatelessWidget {
  const _AdditionalSource({super.key, required this.sourceKey});

  final String sourceKey;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    final named = sourceText(
      sourceKey,
      Localizations.localeOf(context).languageCode,
    )!;
    final credit = Credits.entry(sourceKey)!;
    final url = credit.url;
    final version = credit.editionVersion;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: creditLogo(sourceKey),
        title: Text(named.title),
        subtitle: Text(named.publisher, style: TextStyle(color: t.muted)),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          if (version != null) Text(l.versionShort(version)),
          Text(l.licenseLabel(named.license)),
          if (url != null)
            SelectableText(url, style: TextStyle(color: t.accent)),
          MetaText(named.credit, style: TextStyle(color: t.muted)),
        ],
      ),
    );
  }
}

/// The tasmee's model as installed: its manifest's version, licence and
/// credits (the static entry when none is installed).
class _RecitationModelSource extends ConsumerWidget {
  const _RecitationModelSource({required this.url});

  final String url;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    final src = recitationModelSource(
      ref.watch(installedRecitationModelProvider).value,
      Localizations.localeOf(context).languageCode,
    );
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        key: const ValueKey('source-recitation-model'),
        title: Text(src.text.title),
        subtitle: Text(src.text.publisher, style: TextStyle(color: t.muted)),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Text(
            src.installed
                ? l.sourceInstalledVersion(src.version)
                : l.versionShort(src.version),
          ),
          Text(l.licenseLabel(src.text.license)),
          SelectableText(url, style: TextStyle(color: t.goldText)),
          const SizedBox(height: 6),
          MetaText(src.text.credit, style: TextStyle(color: t.muted)),
          if (src.credits.isNotEmpty)
            Text(
              l.sourceAlsoCredited(src.credits.join('، ')),
              style: TextStyle(color: t.muted),
            ),
          if (src.published != null) ...[
            const SizedBox(height: 8),
            // The credit as published with the model, untranslated.
            Directionality(
              textDirection: TextDirection.ltr,
              child: SelectableText(
                src.published!,
                style: const TextStyle(fontSize: 12, height: 1.5),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
