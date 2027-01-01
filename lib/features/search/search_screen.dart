import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/ui/look_kit.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/db/content_database.dart';
import '../../core/settings/settings_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../mushaf/data/mushaf_repository.dart';
import '../mushaf/mushaf_providers.dart';
import '../mushaf/presentation/mushaf_screen.dart';
import '../mushaf/presentation/widgets/illuminated_frame.dart';
import 'search_engine.dart';
import 'search_verse_services_sheet.dart';
import 'voice_search_sheet.dart';
import '../word_study/word_study_providers.dart';
import '../mushaf/presentation/navigation.dart';
import 'semantic/meaning_results.dart';
import '../khatma/domain/khatmah.dart' show EntryPoint;
import '../../core/ui/responsive.dart';

/// Every verse's searchable text, loaded once.
final searchVersesProvider = FutureProvider<List<SearchVerse>>((ref) async {
  final rows = await ref.watch(mushafRepositoryProvider).searchRows();
  return [
    for (final r in rows)
      SearchVerse(
        r.surah,
        r.number,
        r.textSearch.substring(r.searchBasmalaPrefix),
        juz: r.juz,
      ),
  ];
});

/// Every verse, for showing results in the mushaf's own text.
final allAyahsProvider = FutureProvider<Map<(int, int), AyahRow>>((ref) async {
  final rows = await ref.watch(mushafRepositoryProvider).searchRows();
  return {for (final r in rows) (r.surah, r.number): r};
});

const _historyKey = 'search.history';
const _historyMax = 20;
const _modeKey = 'search.mode';

/// What the query is compared with: the Quran's words, or the meaning
/// texts (tafsir and translations).
enum SearchMode { words, root, meaning }

/// Every root of the corpus, loaded the first time a root is searched.
final searchRootsProvider = FutureProvider<List<String>>(
  (ref) => ref.watch(wordStudyRepositoryProvider).roots(),
);

/// The root [query] names (null when none) and every verse where it
/// occurs, its words marked in the mushaf's own numbering.
final rootSearchProvider = FutureProvider.autoDispose
    .family<(String?, List<SearchHit>, Map<(int, int), int>), String>((
      ref,
      query,
    ) async {
      final root = matchRoot(
        query,
        await ref.watch(searchRootsProvider.future),
      );
      if (root == null) {
        return (null, const <SearchHit>[], const <(int, int), int>{});
      }
      final found = await ref
          .read(wordStudyRepositoryProvider)
          .rootOccurrences(root);
      return (
        root,
        [
          for (final o in found.verses)
            SearchHit(
              o.ayah.surah,
              o.ayah.number,
              {for (final w in o.words) w - 1},
              o.words.length,
              mushafWords: true,
            ),
        ],
        {
          for (final o in found.verses)
            (o.ayah.surah, o.ayah.number): o.ayah.juz,
        },
      );
    });

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _field = TextEditingController();
  Timer? _debounce;
  String _query = '';

  /// Where the words are looked for.
  SearchScope _scope = const WholeMushaf();
  late SearchMode _mode =
      SearchMode.values.asNameMap()[ref
          .read(sharedPreferencesProvider)
          .getString(_modeKey)] ??
      SearchMode.words;

  void _setMode(SearchMode mode) {
    setState(() => _mode = mode);
    ref.read(sharedPreferencesProvider).setString(_modeKey, mode.name);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _field.dispose();
    super.dispose();
  }

  List<String> get _history =>
      ref.read(sharedPreferencesProvider).getStringList(_historyKey) ?? [];

  Future<void> _remember(String q) async {
    final t = q.trim();
    if (t.length < 2) return;
    final h = [t, ..._history.where((x) => x != t)].take(_historyMax).toList();
    await ref.read(sharedPreferencesProvider).setStringList(_historyKey, h);
  }

  void _changed(String q) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 250),
      () => setState(() => _query = q),
    );
  }

  Future<void> _open(int surah, int ayah) async {
    await _remember(_field.text);
    if (!mounted) return;
    // Search finds Hafs verses; a riwaya edition opens the page of the
    // riwaya verse that holds the found one (and outlines it there).
    final page = await ref.read(versePageProvider((surah, ayah)).future);
    if (!mounted) return;
    // Over the results: Back returns to them.
    unawaited(
      context.push(
        mushafLocation(
          page,
          surah: surah,
          ayah: ayah,
          entry: EntryPoint.search,
          visit: true,
        ),
      ),
    );
  }

  Future<void> _openVoiceSearch() async {
    final match = await VoiceSearchSheet.show(
      context,
      resolveAyahText: (surah, ayah) async {
        final ayahs = await ref.read(allAyahsProvider.future);
        return ayahs[(surah, ayah)]?.displayBody;
      },
    );
    if (match != null && mounted) {
      await _open(match.surah, match.ayah);
    }
  }

  bool _servicesOpen = false;

  Future<void> _openServices(int surah, int ayah) async {
    if (_servicesOpen) return;
    _servicesOpen = true;
    try {
      await showSearchVerseServices(context, ref, (surah: surah, ayah: ayah));
    } finally {
      _servicesOpen = false;
    }
  }

  String _scopeLabel(
    AppLocalizations l,
    List<SurahRow>? surahs,
    NumberFormatter digits,
  ) => switch (_scope) {
    WholeMushaf() => l.searchScopeAll,
    InSurah(:final surah) => l.surahWord(
      surahs == null ? '' : surahName(context, surahs[surah - 1]),
    ),
    InJuz(:final juz) => l.juzLabel(digits(juz)),
  };

  /// The whole mushaf, a juz or a surah.
  Future<void> _pickScope(List<SurahRow>? surahs) async {
    final l = AppLocalizations.of(context);
    final digits = NumberFormatter(Localizations.localeOf(context));
    final picked = await showModalBottomSheet<SearchScope>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => LookTheme(
        child: Builder(
          builder: (context) => DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.7,
            builder: (context, controller) => ListView(
              controller: controller,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                ListTile(
                  title: Text(l.searchScopeAll),
                  selected: _scope is WholeMushaf,
                  onTap: () => Navigator.pop(context, const WholeMushaf()),
                ),
                const Divider(),
                Text(l.searchScopeJuz),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (var j = 1; j <= 30; j++)
                      ChoiceChip(
                        label: Text(digits(j)),
                        selected: _scope == InJuz(j),
                        onSelected: (_) => Navigator.pop(context, InJuz(j)),
                      ),
                  ],
                ),
                const Divider(),
                Text(l.searchScopeSurah),
                for (final s in surahs ?? const <SurahRow>[])
                  ListTile(
                    dense: true,
                    leading: Text(digits(s.id)),
                    title: Text(surahName(context, s)),
                    selected: _scope == InSurah(s.id),
                    onTap: () => Navigator.pop(context, InSurah(s.id)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    if (picked != null && mounted) setState(() => _scope = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    final digits = NumberFormatter(Localizations.localeOf(context));
    final surahs = ref.watch(surahsProvider).value;
    final verses = ref.watch(searchVersesProvider).value;
    final names = {
      for (final s in surahs ?? const <SurahRow>[]) s.id: [s.nameAr, s.nameEn],
    };
    final meaning = _mode == SearchMode.meaning;
    final byRoot = _mode == SearchMode.root;
    final ref0 = _query.isEmpty || meaning || byRoot
        ? null
        : parseReference(_query, names);
    final rootResult = byRoot && _query.trim().isNotEmpty
        ? ref.watch(rootSearchProvider(_query.trim())).value
        : null;
    final hits = byRoot
        ? [
            for (final h in rootResult?.$2 ?? const <SearchHit>[])
              if (switch (_scope) {
                WholeMushaf() => true,
                InSurah(:final surah) => h.surah == surah,
                InJuz(:final juz) => rootResult!.$3[(h.surah, h.ayah)] == juz,
              })
                h,
          ]
        : verses == null || _query.isEmpty || meaning
        ? const <SearchHit>[]
        : searchIn(verses, _query, _scope);
    final total = hits.fold<int>(0, (n, h) => n + h.count);

    return LookScaffold(
      maxWidth: ContentWidth.text,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            LookTopBar(
              titleWidget: TextField(
                controller: _field,
                autofocus: true,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: meaning
                      ? l.searchMeaningHint
                      : byRoot
                      ? l.searchRootHint
                      : l.searchHint,
                  border: InputBorder.none,
                ),
                onChanged: _changed,
                onSubmitted: (q) {
                  setState(() => _query = q);
                  _remember(q);
                },
              ),
              actions: [
                IconButton(
                  key: const ValueKey('search-voice-mic'),
                  tooltip: Localizations.localeOf(context).languageCode == 'ar'
                      ? 'ابحث بالتلاوة (بدون إنترنت)'
                      : 'Voice search (offline)',
                  icon: const Icon(Icons.mic_rounded),
                  onPressed: _openVoiceSearch,
                ),
                // Words only: the meaning search ranks the whole mushaf.
                if (!meaning)
                  _ScopeButton(
                    label: l.searchScopeTooltip(_scopeLabel(l, surahs, digits)),
                    narrowed: _scope is! WholeMushaf,
                    onPressed: () => _pickScope(surahs),
                  ),
                if (_field.text.isNotEmpty)
                  IconButton(
                    tooltip: l.clearSearch,
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() {
                      _field.clear();
                      _query = '';
                    }),
                  ),
              ],
            ),
            PreferredSize(
              preferredSize: Size.fromHeight(context.tokens.elderly ? 72 : 56),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<SearchMode>(
                        showSelectedIcon: false,
                        segments: [
                          ButtonSegment(
                            value: SearchMode.words,
                            icon: const Icon(Icons.text_fields),
                            label: Text(l.searchModeWords),
                          ),
                          ButtonSegment(
                            value: SearchMode.root,
                            icon: const Icon(Icons.account_tree_outlined),
                            label: Text(l.searchModeRoot),
                          ),
                          ButtonSegment(
                            value: SearchMode.meaning,
                            icon: const Icon(Icons.lightbulb_outline),
                            label: Text(l.searchModeMeaning),
                          ),
                        ],
                        selected: {_mode},
                        onSelectionChanged: (s) => _setMode(s.single),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: meaning
                  ? MeaningResults(
                      query: _query,
                      onOpen: _open,
                      onServices: _openServices,
                    )
                  : _query.isEmpty
                  ? _History(
                      items: _history,
                      onPick: (q) {
                        _field.text = q;
                        setState(() => _query = q);
                      },
                      onClear: () async {
                        await ref
                            .read(sharedPreferencesProvider)
                            .remove(_historyKey);
                        setState(() {});
                      },
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      children: [
                        if (ref0 != null && surahs != null)
                          Builder(
                            builder: (context) {
                              final surah = surahs[ref0.surah - 1];
                              final ayah = (ref0.ayah ?? 1).clamp(
                                1,
                                surah.ayahCount,
                              );
                              final name = l.surahWord(
                                surahName(context, surah),
                              );
                              final VoidCallback? services = ref0.ayah == null
                                  ? null
                                  : () => _openServices(ref0.surah, ayah);
                              return Card(
                                child: Semantics(
                                  onLongPressHint: services == null
                                      ? null
                                      : l.searchOpenVerseServices,
                                  child: GestureDetector(
                                    onSecondaryTap: services,
                                    child: ListTile(
                                      leading: Icon(
                                        Icons.bookmark_outline,
                                        color: t.goldText,
                                      ),
                                      title: Text(
                                        ref0.ayah == null
                                            ? name
                                            : '$name | ${digits(ref0.ayah!)}',
                                      ),
                                      subtitle: Text(l.searchGoTo),
                                      onLongPress: services,
                                      onTap: () => _open(ref0.surah, ayah),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        if (byRoot && rootResult != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              rootResult.$1 == null
                                  ? l.searchRootNone
                                  : l.searchRootFound(rootResult.$1!),
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: t.goldText,
                              ),
                            ),
                          ),
                        Semantics(
                          liveRegion: true,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              hits.isEmpty
                                  ? (ref0 == null &&
                                            !(byRoot && rootResult == null)
                                        ? l.searchNothing
                                        : '')
                                  : l.searchCount(
                                      total,
                                      digits(total),
                                      hits.length,
                                      digits(hits.length),
                                    ),
                              // The ink, not the muted tone: the count must
                              // reach WCAG 4.5:1 in every interface style.
                              style: TextStyle(color: t.ink),
                            ),
                          ),
                        ),
                        for (final h in hits.take(300))
                          _Result(
                            key: ValueKey('search-result-${h.surah}:${h.ayah}'),
                            hit: h,
                            surahs: surahs,
                            onTap: () => _open(h.surah, h.ayah),
                            onServices: () => _openServices(h.surah, h.ayah),
                          ),
                        if (hits.length > 300)
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(
                              l.searchMore(
                                hits.length - 300,
                                digits(hits.length - 300),
                              ),
                              textAlign: TextAlign.center,
                              style: TextStyle(color: t.muted),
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

class _Result extends ConsumerWidget {
  const _Result({
    super.key,
    required this.hit,
    required this.surahs,
    required this.onTap,
    required this.onServices,
  });

  final SearchHit hit;
  final List<SurahRow>? surahs;
  final VoidCallback onTap;
  final VoidCallback onServices;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    final digits = NumberFormatter(Localizations.localeOf(context));
    final row = ref.watch(allAyahsProvider).value?[(hit.surah, hit.ayah)];
    final name = surahs == null
        ? ''
        : surahName(context, surahs![hit.surah - 1]);
    // The mushaf's own words; the matched ones are marked when the two
    // texts split into the same number of words.
    final words = row == null
        ? const <String>[]
        : row.displayBody.split(' ').where((w) => w != '۞').toList();
    final search = row?.textSearch
        .substring(row.searchBasmalaPrefix)
        .split(' ')
        .length;
    final mark = hit.mushafWords || search == words.length;
    return Card(
      child: Semantics(
        onLongPressHint: l.searchOpenVerseServices,
        child: InkWell(
          onTap: onTap,
          onLongPress: onServices,
          onSecondaryTap: onServices,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${l.surahWord(name)} | ${digits(hit.ayah)}',
                  semanticsLabel: l.verseLabel(name, digits(hit.ayah)),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: t.goldText,
                  ),
                ),
                const SizedBox(height: 4),
                Text.rich(
                  TextSpan(
                    children: [
                      for (final (i, w) in words.indexed) ...[
                        TextSpan(
                          text: w,
                          style: mark && hit.words.contains(i)
                              ? TextStyle(
                                  backgroundColor: t.highlight,
                                  color: t.ink,
                                )
                              : null,
                        ),
                        const TextSpan(text: ' '),
                      ],
                      if (row != null)
                        TextSpan(
                          text: row.displayNumber,
                          style: TextStyle(color: t.marker),
                        ),
                    ],
                  ),
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontFamily: 'UthmanicHafs',
                    fontSize: 20,
                    height: 1.9,
                    color: t.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _History extends StatelessWidget {
  const _History({
    required this.items,
    required this.onPick,
    required this.onClear,
  });

  final List<String> items;
  final ValueChanged<String> onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l.searchIntro,
            textAlign: TextAlign.center,
            style: TextStyle(color: t.muted, height: 1.7),
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(8),
      children: [
        ListTile(
          title: Text(l.searchHistory, style: TextStyle(color: t.muted)),
          trailing: TextButton(
            onPressed: onClear,
            child: Text(l.searchClearHistory),
          ),
        ),
        for (final q in items)
          ListTile(
            leading: const Icon(Icons.history),
            title: Text(q),
            onTap: () => onPick(q),
          ),
      ],
    );
  }
}

/// The scope filter beside the field: an icon, with a dot when the search
/// is narrowed to a juz or a surah.
class _ScopeButton extends StatelessWidget {
  const _ScopeButton({
    required this.label,
    required this.narrowed,
    required this.onPressed,
  });

  final String label;
  final bool narrowed;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens.colors;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: IconButton(
        key: const ValueKey('search-scope'),
        tooltip: label,
        onPressed: onPressed,
        icon: Badge(
          isLabelVisible: narrowed,
          smallSize: 8,
          backgroundColor: t.goldText,
          child: Icon(
            narrowed ? Icons.filter_alt : Icons.filter_alt_outlined,
            color: narrowed ? t.goldText : null,
          ),
        ),
      ),
    );
  }
}
