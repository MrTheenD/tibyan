import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/settings/settings_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/look_kit.dart';
import '../../../core/ui/meta_separator.dart';
import '../../../core/ui/responsive.dart';
import '../../../l10n/app_localizations.dart';
import '../../assistant/tajweed_marks_screen.dart';
import '../../share_image/share_text_runs.dart';
import '../data/tajweed.dart';
import '../data/tajweed_index.dart';
import '../mushaf_providers.dart';
import 'mushaf_screen.dart' show surahName;
import 'widgets/illuminated_frame.dart' show NumberFormatter;
import 'widgets/tajweed_legend.dart';
import 'widgets/verse_services.dart' show serviceTileGround;

/// Where the tajweed rules of a verse (Hafs numbers) open.
String verseTajweedLocation(int surah, int ayah) =>
    '$tajweedMarksLocation/verse?s=$surah&a=$ayah';

Color? _colorOf(BuildContext context, WidgetRef ref, TajweedRule rule) =>
    tajweedHueOf(
      rule,
      ref.watch(settingsProvider.select((s) => s.tajweedHues)),
    )?.on(darkPaper: !context.tokens.mode.isLight);

/// The rules in the order of the colour key.
List<VerseTajweedRule> _ordered(List<VerseTajweedRule> rules) => [
  for (final rule in tajweedLegendOrder) ...rules.where((r) => r.rule == rule),
];

/// «أحكام التجويد في الآية» in the verse's services: the names of its rules,
/// each with its colour and how many places it has. Nothing where the verse
/// has none.
class VerseTajweedCard extends ConsumerWidget {
  const VerseTajweedCard({
    super.key,
    required this.surah,
    required this.ayah,
    required this.onOpen,
  });

  final int surah;
  final int ayah;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    final digits = NumberFormatter(Localizations.localeOf(context));
    final rules = ref.watch(verseTajweedProvider((surah, ayah))).value;
    if (rules == null || rules.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        button: true,
        child: Material(
          color: serviceTileGround(context),
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onOpen,
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 6, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.verseTajweedCard,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: t.ink,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          children: [
                            for (final r in _ordered(rules))
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _Dot(_colorOf(context, ref, r.rule)),
                                  // Without the madd's lengths, which its
                                  // own screen gives.
                                  Flexible(
                                    child: Text(
                                      tajweedRuleName(
                                        l,
                                        r.rule,
                                      ).split(' (').first,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: t.ink,
                                      ),
                                    ),
                                  ),
                                  TajweedCountChip(
                                    digits(tajweedPlaceTokens(r).length),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: t.muted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A rule's colour, small; a ring for a rule left without colour.
class _Dot extends StatelessWidget {
  const _Dot(this.color);

  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
    width: 9,
    height: 9,
    margin: const EdgeInsetsDirectional.only(end: 5),
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: color == null
          ? Border.all(color: context.tokens.colors.muted)
          : null,
    ),
  );
}

/// How many places a rule has, after its name in a chip of its own: a mark
/// between the two would read as a digit («١٠»).
WidgetSpan _countSpan(String count) => WidgetSpan(
  alignment: PlaceholderAlignment.middle,
  child: TajweedCountChip(count),
);

class TajweedCountChip extends StatelessWidget {
  const TajweedCountChip(this.count, {super.key});

  final String count;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens.colors;
    return Container(
      margin: const EdgeInsetsDirectional.only(start: 6),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
      constraints: const BoxConstraints(minWidth: 22),
      decoration: BoxDecoration(
        color: t.goldText.withValues(alpha: .2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        count,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 12,
          height: 1.4,
          fontWeight: FontWeight.w700,
          color: t.ink,
        ),
      ),
    );
  }
}

/// One verse with its tajweed letters coloured, then each of its rules with
/// the words it falls on, exactly as stored. A rule opens all its places.
class VerseTajweedScreen extends ConsumerWidget {
  const VerseTajweedScreen({
    super.key,
    required this.surah,
    required this.ayah,
  });

  final int surah;
  final int ayah;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    final digits = NumberFormatter(Localizations.localeOf(context));
    final surahs = ref.watch(surahsProvider).value;
    final read = ref.watch(verseTajweedProvider((surah, ayah)));
    final rules = _ordered(read.value ?? const []);

    List<ShareTajweedLetter> lettersOf(VerseTajweedRule r) => [
      if (_colorOf(context, ref, r.rule) case final color?)
        for (final x in r.place.letters)
          ShareTajweedLetter(
            word: x.word,
            letter: x.letter,
            marksOnly: x.marksOnly,
            color: color,
          ),
    ];
    // The verse's number stays with the whole verse, and is left out of the
    // words under it.
    Iterable<TextSpan> spans(
      TajweedToken token,
      List<ShareTajweedLetter> letters, {
      required bool number,
    }) sync* {
      final words = number
          ? token.text
          : token.text.split(nbsp).take(_wordsOf(token)).join(nbsp);
      for (final (text, color) in tokenRuns(
        words,
        firstWord: token.firstWord,
        endsVerse: number && token.endsVerse,
        letters: letters,
        number: t.marker,
      )) {
        yield TextSpan(
          text: text,
          style: color == null ? null : TextStyle(color: color),
        );
      }
    }

    final style = TextStyle(
      fontFamily: 'UthmanicHafs',
      fontSize: 25,
      height: 1.9,
      color: t.ink,
    );
    final whole = <TextSpan>[];
    if (rules.isNotEmpty) {
      final all = [for (final r in rules) ...lettersOf(r)];
      final tokens = rules.first.place.text.split(' ');
      var word = 1;
      for (final (i, text) in tokens.indexed) {
        final endsVerse = i == tokens.length - 1;
        if (i > 0) whole.add(const TextSpan(text: ' '));
        whole.addAll(
          spans(
            (text: text, firstWord: word, endsVerse: endsVerse),
            all,
            number: true,
          ),
        );
        word += wordsInToken(text, endsVerse: endsVerse);
      }
    }
    Widget card(Widget child, {EdgeInsetsGeometry? padding}) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: t.paper,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: t.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: padding == null
            ? child
            : Padding(padding: padding, child: child),
      ),
    );

    return LookScaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            LookTopBar(title: l.verseTajweedTitle),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: ContentWidth.text,
                  ),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    children: [
                      if (surahs != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: MetaText(
                            l.servicesVerse(
                              surahName(context, surahs[surah - 1]),
                              digits(ayah),
                            ),
                            style: TextStyle(color: t.muted),
                          ),
                        ),
                      if (read.hasError) Text(l.verseTajweedError),
                      if (read.isLoading)
                        const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      if (whole.isNotEmpty)
                        card(
                          SizedBox(
                            width: double.infinity,
                            child: Text.rich(
                              TextSpan(children: whole),
                              textAlign: TextAlign.center,
                              textDirection: TextDirection.rtl,
                              style: style,
                            ),
                          ),
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                        ),
                      for (final r in rules)
                        card(
                          ListTile(
                            leading: TajweedSwatch(
                              _colorOf(context, ref, r.rule),
                            ),
                            title: Text.rich(
                              TextSpan(
                                text: tajweedRuleName(l, r.rule),
                                children: [
                                  _countSpan(
                                    digits(tajweedPlaceTokens(r).length),
                                  ),
                                ],
                              ),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: t.ink,
                              ),
                            ),
                            subtitle: Wrap(
                              textDirection: TextDirection.rtl,
                              spacing: 18,
                              children: [
                                for (final place in tajweedPlaceTokens(r))
                                  Text.rich(
                                    TextSpan(
                                      children: [
                                        for (final (i, token)
                                            in place.indexed) ...[
                                          if (i > 0) const TextSpan(text: ' '),
                                          ...spans(token, [
                                            for (final x in lettersOf(r))
                                              // The place before it, which
                                              // ends where this one starts.
                                              if (place.length == 1 ||
                                                  x.letter > 0 ||
                                                  x.word !=
                                                      place.first.firstWord)
                                                x,
                                          ], number: false),
                                        ],
                                      ],
                                    ),
                                    textDirection: TextDirection.rtl,
                                    style: style.copyWith(fontSize: 22),
                                  ),
                              ],
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () =>
                                context.push(tajweedRuleLocation(r.rule)),
                          ),
                        ),
                      if (rules.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            [
                              if (rules.any(
                                (r) => r.place.letters.any((x) => x.marksOnly),
                              ))
                                l.tajweedMarksInkNote,
                              l.tajweedSourceNote,
                            ].join('\n'),
                            style: TextStyle(
                              color: t.muted,
                              fontSize: 12,
                              height: 1.6,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// How many of [token]'s joined pieces are words of the verse, with any sign
/// printed before them.
int _wordsOf(TajweedToken token) {
  final pieces = token.text.split(nbsp).length;
  return token.endsVerse ? pieces - 1 : pieces;
}
