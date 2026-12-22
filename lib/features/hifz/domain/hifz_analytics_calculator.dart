import 'dart:math' as math;

/// Minimal session snapshot used for pure analytics & streak calculations.
class AnalyticsSessionSample {
  const AnalyticsSessionSample({
    required this.startedAt,
    required this.durationSec,
    required this.mode,
    required this.surahStart,
    required this.ayahStart,
    required this.surahEnd,
    required this.ayahEnd,
    required this.versesRecited,
    required this.wordsRecited,
    required this.memorizationMistakesCount,
    required this.tajweedMistakesCount,
  });

  final DateTime startedAt;
  final int durationSec;
  final String mode;
  final int surahStart;
  final int ayahStart;
  final int surahEnd;
  final int ayahEnd;
  final int versesRecited;
  final int wordsRecited;
  final int memorizationMistakesCount;
  final int tajweedMistakesCount;

  int get totalMistakes => memorizationMistakesCount + tajweedMistakesCount;

  /// Accuracy ratio in `[0.0, 1.0]`.
  double get accuracy {
    if (wordsRecited <= 0) return 1.0;
    return ((wordsRecited - totalMistakes) / wordsRecited).clamp(0.0, 1.0);
  }
}

/// Aggregated streak & weekly activity summary.
class StreakSummary {
  const StreakSummary({
    required this.currentStreak,
    required this.longestStreak,
    required this.activeDaysLast7,
    required this.totalActiveDays,
  });

  final int currentStreak;
  final int longestStreak;

  /// 7 booleans ordered from 6 days ago (`index 0`) through today (`index 6`).
  final List<bool> activeDaysLast7;
  final int totalActiveDays;
}

/// Aggregated "Weak Spot" entry for a frequently missed word/ayah.
class WeakSpotSummary {
  const WeakSpotSummary({
    required this.surah,
    required this.ayah,
    required this.wordIndex,
    required this.wordText,
    required this.category,
    required this.errorType,
    required this.count,
    required this.lastMissedAt,
    this.latestSessionId,
    this.latestAudioOffsetMs,
  });

  final int surah;
  final int ayah;
  final int wordIndex;
  final String wordText;
  final String category;
  final String errorType;
  final int count;
  final DateTime lastMissedAt;
  final int? latestSessionId;
  final int? latestAudioOffsetMs;
}

/// Pure, timezone-safe analytics calculator for Hifz streaks, weak spots,
/// completion percentages, error breakdowns, and milestone badges.
abstract final class HifzAnalyticsCalculator {
  static const int totalQuranAyahs = 6236;

  /// Converts any [DateTime] into a local calendar day key (UTC midnight of
  /// that local Y-M-D) so midnight/timezone boundaries never split or merge days.
  static DateTime localDayKey(DateTime dt) {
    final local = dt.toLocal();
    return DateTime.utc(local.year, local.month, local.day);
  }

  /// Computes current streak, longest streak, and 7-day activity calendar
  /// across both in-app and `external` sessions.
  static StreakSummary computeStreaks(
    Iterable<AnalyticsSessionSample> sessions, {
    DateTime? now,
  }) {
    final today = localDayKey(now ?? DateTime.now());
    final activeDays = <DateTime>{
      for (final s in sessions) localDayKey(s.startedAt),
    };

    if (activeDays.isEmpty) {
      return StreakSummary(
        currentStreak: 0,
        longestStreak: 0,
        activeDaysLast7: List<bool>.filled(7, false),
        totalActiveDays: 0,
      );
    }

    final sorted = activeDays.toList()..sort();

    // Longest streak across all history.
    var longest = 1;
    var run = 1;
    for (var i = 1; i < sorted.length; i++) {
      final diff = sorted[i].difference(sorted[i - 1]).inDays;
      if (diff == 1) {
        run++;
        longest = math.max(longest, run);
      } else if (diff > 1) {
        run = 1;
      }
    }

    // Current streak: active today, or active yesterday (still alive today).
    var current = 0;
    final yesterday = today.subtract(const Duration(days: 1));
    DateTime? cursor;
    if (activeDays.contains(today)) {
      cursor = today;
    } else if (activeDays.contains(yesterday)) {
      cursor = yesterday;
    }
    while (cursor != null && activeDays.contains(cursor)) {
      current++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    final last7 = List<bool>.generate(7, (i) {
      final day = today.subtract(Duration(days: 6 - i));
      return activeDays.contains(day);
    });

    return StreakSummary(
      currentStreak: current,
      longestStreak: longest,
      activeDaysLast7: last7,
      totalActiveDays: activeDays.length,
    );
  }

  /// Computes memorization completion percentage in `[0.0, 100.0]`.
  static double computeCompletionPercent({
    required int recitedUniqueAyahs,
    int totalAyahs = totalQuranAyahs,
  }) {
    if (totalAyahs <= 0) return 0.0;
    return ((recitedUniqueAyahs / totalAyahs) * 100.0).clamp(0.0, 100.0);
  }

  /// Counts mistakes grouped by canonical `errorType`.
  static Map<String, int> errorTypeBreakdown(Iterable<String> errorTypes) {
    final counts = <String, int>{};
    for (final e in errorTypes) {
      counts[e] = (counts[e] ?? 0) + 1;
    }
    return counts;
  }

  /// Evaluates local milestone badge keys that should be unlocked.
  ///
  /// Keys:
  /// - `streak_7`, `streak_30`, `streak_100`
  /// - `first_juz` (>= 148 ayahs reviewed, e.g. Juz 30 or equivalent)
  /// - `error_free_10` (>= 10 in-app sessions with 0 mistakes)
  static Map<String, int> evaluateUnlockedBadges({
    required StreakSummary streaks,
    required Iterable<AnalyticsSessionSample> sessions,
  }) {
    final unlocked = <String, int>{};
    if (streaks.longestStreak >= 7) {
      unlocked['streak_7'] = streaks.longestStreak;
    }
    if (streaks.longestStreak >= 30) {
      unlocked['streak_30'] = streaks.longestStreak;
    }
    if (streaks.longestStreak >= 100) {
      unlocked['streak_100'] = streaks.longestStreak;
    }
    var totalVerses = 0;
    var errorFreeSessions = 0;
    for (final s in sessions) {
      totalVerses += s.versesRecited;
      if (s.mode != 'external' && s.versesRecited > 0 && s.totalMistakes == 0) {
        errorFreeSessions++;
      }
    }
    if (totalVerses >= 148) {
      unlocked['first_juz'] = totalVerses;
    }
    if (errorFreeSessions >= 10) {
      unlocked['error_free_10'] = errorFreeSessions;
    }
    return unlocked;
  }
}
