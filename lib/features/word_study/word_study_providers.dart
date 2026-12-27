import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/content_database.dart';
import '../../core/settings/app_settings.dart';
import '../mushaf/mushaf_providers.dart';
import 'data/word_grammar.dart';
import 'data/word_study_repository.dart';

final wordStudyRepositoryProvider = Provider<WordStudyRepository>(
  (ref) => WordStudyRepository(ref.watch(contentDatabaseProvider)),
);

typedef VerseRef = ({int surah, int ayah});
typedef WordRef = ({int surah, int ayah, int word});

final verseRowProvider = FutureProvider.family<AyahRow, VerseRef>(
  (ref, v) => ref.watch(mushafRepositoryProvider).ayah(v.surah, v.ayah),
);

final verseGharibProvider = FutureProvider.family<List<GharibRow>, VerseRef>(
  (ref, v) =>
      ref.watch(wordStudyRepositoryProvider).gharibOfVerse(v.surah, v.ayah),
);

final wordRootProvider = FutureProvider.family<WordRootRow?, WordRef>(
  (ref, w) =>
      ref.watch(wordStudyRepositoryProvider).wordRoot(w.surah, w.ayah, w.word),
);

final rootOccurrencesProvider = FutureProvider.family<RootOccurrences, String>(
  (ref, root) => ref.watch(wordStudyRepositoryProvider).rootOccurrences(root),
);

/// The i'rab and sarf of a surah's words (Hafs), kept while a word of it is
/// studied.
final surahGrammarProvider = FutureProvider.autoDispose
    .family<SurahGrammar, int>((ref, surah) => SurahGrammar.load(surah));

/// A Hafs verse as the riwaya being read has it: the verse or verses there
/// that hold it, numbered [from] to [to] in the riwaya's count, their words
/// verbatim from its pack, and whether they stand one for one with the Hafs
/// verse's words ([paired]: only then is a Hafs word's number one of these).
typedef RiwayaVerseWords = ({
  List<String> words,
  int from,
  int to,
  bool paired,
});

/// Null for a Hafs edition, without the riwaya's text or its font, and for a
/// verse it does not count (the basmala of al-Fatiha).
final riwayaVerseWordsProvider = FutureProvider.autoDispose
    .family<RiwayaVerseWords?, VerseRef>((ref, v) async {
      if (!ref.watch(editionProvider).isRiwaya) return null;
      final data = await ref.watch(riwayaDataProvider.future);
      if (data == null || ref.watch(riwayaFontProvider) == null) return null;
      final on = data.versesOnHafs(v.surah, v.ayah).toList();
      if (on.isEmpty) return null;
      final words = [for (final k in on) ...data.words(k.surah, k.ayah)];
      final hafs = verseWords(await ref.watch(verseRowProvider(v).future));
      return (
        words: words,
        from: on.first.ayah,
        to: on.last.ayah,
        paired:
            on.length == 1 &&
            data.toHafs(on.first.surah, on.first.ayah).length == 1 &&
            words.length == hafs.length,
      );
    });

/// Proven word matches in the current riwaya. Missing evidence gives no
/// matches, and an empty Hafs verse never counts as a whole-verse match.
typedef HafsWordMatches = ({Set<int> words, bool whole});

final hafsWordMatchesProvider = FutureProvider.autoDispose
    .family<HafsWordMatches?, VerseRef>((ref, v) async {
      if (!ref.watch(editionProvider).isRiwaya) return null;
      final data = await ref.watch(riwayaDataProvider.future);
      if (data == null) return (words: const <int>{}, whole: false);
      final hafs = verseWords(await ref.watch(verseRowProvider(v).future));
      final alike = data.wordsReadAsHafs(v.surah, v.ayah, hafs);
      return (
        words: alike,
        whole: hafs.isNotEmpty && alike.length == hafs.length,
      );
    });

/// An explanation for a riwaya needs evidence for its entire word range.
/// An entry without a range needs evidence for the whole verse.
bool meaningHolds(GharibRow entry, HafsWordMatches? matches) {
  if (matches == null) return false;
  final from = entry.wordFrom, to = entry.wordTo;
  if (from == null && to == null) return matches.whole;
  if (from == null ||
      to == null ||
      from < 1 ||
      to < from ||
      to - from >= matches.words.length) {
    return false;
  }
  for (var w = from; w <= to; w++) {
    if (!matches.words.contains(w)) return false;
  }
  return true;
}

/// Word matches and the separate i'rab rule, including verses that the
/// grammar depends on. Null for a Hafs edition.
typedef ReadAsHafs = ({Set<int> words, bool irab});

final readAsHafsProvider = FutureProvider.autoDispose
    .family<ReadAsHafs?, VerseRef>((ref, v) async {
      if (!ref.watch(editionProvider).isRiwaya) return null;
      final data = await ref.watch(riwayaDataProvider.future);
      if (data == null) return (words: const <int>{}, irab: false);
      Future<List<String>> hafs(int ayah) async => verseWords(
        await ref.watch(verseRowProvider((surah: v.surah, ayah: ayah)).future),
      );
      final words = await hafs(v.ayah);
      final grammar = await ref.watch(surahGrammarProvider(v.surah).future);
      var irab = data.irabHolds(v.surah, v.ayah, words);
      for (final a in grammar.restsOn(v.ayah)) {
        if (!irab) break;
        irab = data.irabHolds(v.surah, a, await hafs(a));
      }
      final matches = await ref.watch(hafsWordMatchesProvider(v).future);
      return (words: matches?.words ?? const <int>{}, irab: irab);
    });
