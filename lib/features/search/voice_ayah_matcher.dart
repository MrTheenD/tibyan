import 'dart:math' as math;

import '../../core/db/content_database.dart';
import '../mushaf/data/mushaf_repository.dart';
import '../tasmee/domain/recitation_engine.dart';
import 'search_engine.dart' show normalize;

/// A candidate Quran ayah matched by voice recitation.
class VoiceAyahCandidate {
  const VoiceAyahCandidate({
    required this.surah,
    required this.ayah,
    required this.surahNameAr,
    required this.surahNameEn,
    required this.ayahText,
    required this.page,
    required this.score,
  });

  final int surah;
  final int ayah;
  final String surahNameAr;
  final String surahNameEn;
  final String ayahText;
  final int page;
  final double score;

  String surahNameFor(String languageCode) =>
      languageCode == 'ar' ? surahNameAr : surahNameEn;
}

/// Pre-normalized searchable entry for a single ayah.
class VoiceAyahEntry {
  VoiceAyahEntry({
    required this.surah,
    required this.ayah,
    required this.surahNameAr,
    required this.surahNameEn,
    required this.ayahText,
    required this.page,
    required String searchableText,
  }) : foldedText = normalize(searchableText) {
    foldedWords = foldedText.isEmpty
        ? const <String>[]
        : foldedText
              .split(' ')
              .where((w) => w.isNotEmpty && w != '۞')
              .toList(growable: false);
  }

  final int surah;
  final int ayah;
  final String surahNameAr;
  final String surahNameEn;
  final String ayahText;
  final int page;
  final String foldedText;
  late final List<String> foldedWords;

  VoiceAyahCandidate toCandidate(double score) => VoiceAyahCandidate(
    surah: surah,
    ayah: ayah,
    surahNameAr: surahNameAr,
    surahNameEn: surahNameEn,
    ayahText: ayahText,
    page: page,
    score: score,
  );
}

/// Quran-wide matcher for voice ayah search.
///
/// Handles:
/// - Multiple ayahs sharing the same opening 2–3 words that diverge later.
/// - Expanding a Tilawa word-level [RecitationPositionEvent] into all ayahs
///   whose normalized prefix matches the recited words so far.
/// - Matching raw Arabic transcripts from Sherpa-ONNX.
/// - Sequential continuation matching when the user keeps reciting after a
///   single ayah is located.
class VoiceAyahMatcher {
  VoiceAyahMatcher(this.entries)
    : _byKey = {for (final e in entries) (e.surah, e.ayah): e},
      _indexByKey = {
        for (var i = 0; i < entries.length; i++)
          (entries[i].surah, entries[i].ayah): i,
      };

  factory VoiceAyahMatcher.fromRows(
    Iterable<AyahRow> rows,
    List<SurahRow> surahs, {
    required int Function(AyahRow row) pageOf,
  }) {
    final surahMap = {for (final s in surahs) s.number: s};
    final list = <VoiceAyahEntry>[];
    for (final r in rows) {
      final s = surahMap[r.surah];
      final cleanSearch =
          r.searchBasmalaPrefix > 0 &&
              r.searchBasmalaPrefix < r.textSearch.length
          ? r.textSearch.substring(r.searchBasmalaPrefix)
          : r.textSearch;
      list.add(
        VoiceAyahEntry(
          surah: r.surah,
          ayah: r.number,
          surahNameAr: s?.nameAr ?? '${r.surah}',
          surahNameEn: s?.nameEn ?? 'Surah ${r.surah}',
          ayahText: r.displayBody,
          page: pageOf(r),
          searchableText: cleanSearch,
        ),
      );
    }
    list.sort((a, b) {
      final s = a.surah.compareTo(b.surah);
      return s != 0 ? s : a.ayah.compareTo(b.ayah);
    });
    return VoiceAyahMatcher(list);
  }

  final List<VoiceAyahEntry> entries;
  final Map<(int, int), VoiceAyahEntry> _byKey;
  final Map<(int, int), int> _indexByKey;

  VoiceAyahEntry? entryOf(int surah, int ayah) => _byKey[(surah, ayah)];

  VoiceAyahCandidate? candidateOf(int surah, int ayah, {double score = 1.0}) =>
      _byKey[(surah, ayah)]?.toCandidate(score);

  /// Matches a normalized Arabic [transcript] across all ayahs in the Quran.
  ///
  /// Tier 1 (score >= 100): exact/near-exact prefix match from word 0.
  /// Tier 2 (score >= 50): contiguous subsequence match anywhere in the ayah.
  /// Tier 3 (score >= 20): ordered fuzzy word match (tolerates minor ASR slips).
  ///
  /// When Tier 1 produces matches, only Tier 1 matches are returned so that
  /// ayahs sharing the same opening 2–3 words are presented cleanly without
  /// noisy partial matches from unrelated ayahs.
  List<VoiceAyahCandidate> matchTranscript(
    String transcript, {
    int limit = 30,
  }) {
    final folded = normalize(transcript);
    if (folded.isEmpty) return const [];
    final qWords = folded
        .split(' ')
        .where((w) => w.isNotEmpty)
        .toList(growable: false);
    if (qWords.isEmpty) return const [];
    if (qWords.length == 1 && qWords.first.length < 3) return const [];

    final prefixHits = <VoiceAyahCandidate>[];
    final substringHits = <VoiceAyahCandidate>[];
    final fuzzyHits = <VoiceAyahCandidate>[];

    for (final entry in entries) {
      final words = entry.foldedWords;
      if (words.isEmpty) continue;

      final prefixScore = _prefixMatchScore(qWords, words);
      if (prefixScore != null) {
        prefixHits.add(entry.toCandidate(100.0 + prefixScore));
        continue;
      }

      if (qWords.length >= 2) {
        final subScore = _contiguousMatchScore(qWords, words);
        if (subScore != null) {
          substringHits.add(entry.toCandidate(50.0 + subScore));
          continue;
        }
      }

      if (qWords.length >= 3) {
        final fuzz = _orderedFuzzyScore(qWords, words);
        if (fuzz != null) {
          fuzzyHits.add(entry.toCandidate(20.0 + fuzz));
        }
      }
    }

    List<VoiceAyahCandidate> chosen;
    if (prefixHits.isNotEmpty) {
      chosen = prefixHits;
    } else if (substringHits.isNotEmpty) {
      chosen = substringHits;
    } else {
      chosen = fuzzyHits;
    }

    chosen.sort((a, b) {
      final cmp = b.score.compareTo(a.score);
      if (cmp != 0) return cmp;
      final s = a.surah.compareTo(b.surah);
      return s != 0 ? s : a.ayah.compareTo(b.ayah);
    });
    if (chosen.length > limit) {
      return chosen.sublist(0, limit);
    }
    return chosen;
  }

  /// Expands a Tilawa [RecitationPositionEvent] into all ayahs in the Quran
  /// that share the recited prefix up to `word.word` (1-based).
  ///
  /// For example, if Tilawa reports `(surah: 2, ayah: 183, word: 3)` after the
  /// user recited `"يا أيها الذين"`, this finds every ayah starting with
  /// `"يا أيها الذين"` so the user can either keep reciting until the ayahs
  /// diverge or pick from the disambiguation list after a 1.5 s pause.
  List<VoiceAyahCandidate> expandTilawaPosition({
    required RecitationWordRef word,
    List<RecitationWordRef> observed = const [],
    int limit = 30,
  }) {
    final anchor = _byKey[(word.surah, word.ayah)];
    if (anchor == null) return const [];

    final wordCount = word.word.clamp(1, anchor.foldedWords.length);
    final prefixWords = anchor.foldedWords.sublist(0, wordCount);
    final prefixQuery = prefixWords.join(' ');

    final byKey = <(int, int), VoiceAyahCandidate>{};
    if (prefixQuery.isNotEmpty) {
      for (final hit in matchTranscript(prefixQuery, limit: limit)) {
        byKey[(hit.surah, hit.ayah)] = hit;
      }
    }

    // Ensure the primary Tilawa match is always present and slightly preferred
    // on tie-breaks.
    final existingAnchor = byKey[(anchor.surah, anchor.ayah)];
    byKey[(anchor.surah, anchor.ayah)] = anchor.toCandidate(
      (existingAnchor?.score ?? 100.0) + 0.05,
    );

    // Include any distinct observed hypotheses from Tilawa if we are still on
    // a short prefix (<= 4 words).
    if (wordCount <= 4) {
      for (final obs in observed) {
        final key = (obs.surah, obs.ayah);
        if (byKey.containsKey(key)) continue;
        final e = _byKey[key];
        if (e != null) {
          byKey[key] = e.toCandidate(99.0);
        }
      }
    }

    final result = byKey.values.toList()
      ..sort((a, b) {
        final cmp = b.score.compareTo(a.score);
        if (cmp != 0) return cmp;
        final s = a.surah.compareTo(b.surah);
        return s != 0 ? s : a.ayah.compareTo(b.ayah);
      });
    return result.length > limit ? result.sublist(0, limit) : result;
  }

  /// Matches a follow-up transcript (e.g. from Sherpa) sequentially starting
  /// from `(currentSurah, currentAyah)` within a local forward window of
  /// [windowAyahs] ayahs so live recitation follows the user's surah smoothly.
  VoiceAyahCandidate? matchContinuation({
    required String transcript,
    required int currentSurah,
    required int currentAyah,
    int windowAyahs = 8,
  }) {
    final startIdx = _indexByKey[(currentSurah, currentAyah)];
    if (startIdx == null) return null;

    final folded = normalize(transcript);
    if (folded.isEmpty) return null;
    final qWords = folded
        .split(' ')
        .where((w) => w.isNotEmpty)
        .toList(growable: false);
    if (qWords.isEmpty) return null;

    // Look at the tail 2–6 words of the transcript so ongoing recitation
    // matches the newest ayah the user has moved into.
    final tail = qWords.length > 6 ? qWords.sublist(qWords.length - 6) : qWords;

    VoiceAyahCandidate? best;
    final endIdx = math.min(entries.length - 1, startIdx + windowAyahs);
    for (var i = startIdx; i <= endIdx; i++) {
      final entry = entries[i];
      final words = entry.foldedWords;
      if (words.isEmpty) continue;

      final p = _prefixMatchScore(tail, words);
      final s = p ?? _contiguousMatchScore(tail, words);
      final f =
          s ?? (tail.length >= 2 ? _orderedFuzzyScore(tail, words) : null);
      if (f == null) continue;

      // Slight bonus for advancing forward vs staying stuck, but keep high
      // accuracy dominant.
      final total =
          (p != null
              ? 100.0
              : s != null
              ? 60.0
              : 30.0) +
          f;
      if (best == null || total > best.score) {
        best = entry.toCandidate(total);
      }
    }
    return best;
  }

  /// Checks whether [qWords] match the opening words of [ayahWords].
  static double? _prefixMatchScore(
    List<String> qWords,
    List<String> ayahWords,
  ) {
    if (qWords.length > ayahWords.length) return null;
    var simSum = 0.0;
    for (var i = 0; i < qWords.length; i++) {
      final sim = _wordSimilarity(qWords[i], ayahWords[i]);
      // Allow the final word to be a partial prefix while still speaking.
      final isLastPartial =
          i == qWords.length - 1 &&
          qWords[i].length >= 2 &&
          ayahWords[i].startsWith(qWords[i]);
      if (sim < 0.80 && !isLastPartial) return null;
      simSum += isLastPartial ? math.max(sim, 0.90) : sim;
    }
    return (simSum / qWords.length) * 10.0;
  }

  /// Checks whether [qWords] appear contiguously anywhere inside [ayahWords].
  static double? _contiguousMatchScore(
    List<String> qWords,
    List<String> ayahWords,
  ) {
    if (qWords.length > ayahWords.length) return null;
    double? best;
    for (var start = 0; start <= ayahWords.length - qWords.length; start++) {
      var simSum = 0.0;
      var ok = true;
      for (var i = 0; i < qWords.length; i++) {
        final sim = _wordSimilarity(qWords[i], ayahWords[start + i]);
        if (sim < 0.80) {
          ok = false;
          break;
        }
        simSum += sim;
      }
      if (ok) {
        final score = (simSum / qWords.length) * 10.0;
        if (best == null || score > best) best = score;
      }
    }
    return best;
  }

  /// Checks whether at least 75% of [qWords] appear in order in [ayahWords].
  static double? _orderedFuzzyScore(
    List<String> qWords,
    List<String> ayahWords,
  ) {
    var ai = 0;
    var matched = 0;
    var simSum = 0.0;
    for (final qw in qWords) {
      var found = false;
      for (var j = ai; j < ayahWords.length; j++) {
        final sim = _wordSimilarity(qw, ayahWords[j]);
        if (sim >= 0.78) {
          matched++;
          simSum += sim;
          ai = j + 1;
          found = true;
          break;
        }
      }
      if (!found) continue;
    }
    final ratio = matched / qWords.length;
    if (ratio < 0.75) return null;
    return (simSum / qWords.length) * 10.0 * ratio;
  }

  static double _wordSimilarity(String a, String b) {
    if (a == b) return 1.0;
    if (a.isEmpty || b.isEmpty) return 0.0;
    final maxLen = math.max(a.length, b.length);
    if ((a.length - b.length).abs() > 2 && maxLen <= 5) return 0.0;
    final dist = _levenshtein(a, b);
    return (1.0 - dist / maxLen).clamp(0.0, 1.0);
  }

  static int _levenshtein(String a, String b) {
    final m = a.length;
    final n = b.length;
    var prev = List<int>.generate(n + 1, (j) => j);
    var curr = List<int>.filled(n + 1, 0);
    for (var i = 1; i <= m; i++) {
      curr[0] = i;
      final ca = a.codeUnitAt(i - 1);
      for (var j = 1; j <= n; j++) {
        final cost = ca == b.codeUnitAt(j - 1) ? 0 : 1;
        final del = prev[j] + 1;
        final ins = curr[j - 1] + 1;
        final sub = prev[j - 1] + cost;
        curr[j] = math.min(math.min(del, ins), sub);
      }
      final tmp = prev;
      prev = curr;
      curr = tmp;
    }
    return prev[n];
  }
}
