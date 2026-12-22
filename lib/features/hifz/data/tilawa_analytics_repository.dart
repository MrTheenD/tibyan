import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/user_database.dart';
import '../../mushaf/mushaf_providers.dart';
import '../../tasmee/domain/recitation_engine.dart';
import '../domain/hifz_analytics_calculator.dart';

final tilawaAnalyticsRepositoryProvider = Provider<TilawaAnalyticsRepository>(
  (ref) => TilawaAnalyticsRepository(ref.watch(userDatabaseProvider)),
);

/// Drift-backed repository for Phase 3/4/5 offline sessions, timestamped
/// mistakes, custom Hifz goals, local badges, and voice/text search history.
class TilawaAnalyticsRepository {
  TilawaAnalyticsRepository(this._db);

  final UserDatabase _db;

  /// Persists a completed in-app Tilawa session and its timestamped mistakes,
  /// then evaluates and unlocks any newly earned local badges.
  Future<int> saveRecitationSession({
    required DateTime startedAt,
    required DateTime endedAt,
    required String mode,
    required int surahStart,
    required int ayahStart,
    required int surahEnd,
    required int ayahEnd,
    required int versesRecited,
    required int wordsRecited,
    required List<RecitationMistake> mistakes,
    required Map<RecitationWordRef, String> wordTexts,
    String? audioFilePath,
    String? notes,
  }) async {
    final durationSec = endedAt
        .difference(startedAt)
        .inSeconds
        .clamp(0, 1 << 30);
    final memCount = mistakes
        .where((m) => m.category == RecitationErrorCategory.memorization)
        .length;
    final tajweedCount = mistakes
        .where((m) => m.category == RecitationErrorCategory.pronunciation)
        .length;

    final sessionId = await _db
        .into(_db.tilawaSessions)
        .insert(
          TilawaSessionsCompanion.insert(
            startedAt: startedAt,
            endedAt: endedAt,
            durationSec: Value(durationSec),
            mode: mode,
            surahStart: surahStart,
            ayahStart: ayahStart,
            surahEnd: surahEnd,
            ayahEnd: ayahEnd,
            versesRecited: Value(versesRecited),
            wordsRecited: Value(wordsRecited),
            memorizationMistakesCount: Value(memCount),
            tajweedMistakesCount: Value(tajweedCount),
            audioFilePath: Value(audioFilePath),
            notes: Value(notes),
          ),
        );

    if (mistakes.isNotEmpty) {
      await _db.batch((batch) {
        batch.insertAll(_db.tilawaMistakes, [
          for (final m in mistakes)
            TilawaMistakesCompanion.insert(
              sessionId: sessionId,
              surah: m.location.surah,
              ayah: m.location.ayah,
              wordIndex: m.location.word,
              wordText: wordTexts[m.location] ?? '',
              category: m.category == RecitationErrorCategory.pronunciation
                  ? 'pronunciation'
                  : 'memorization',
              errorType: m.errorClass,
              audioOffsetMs: Value(m.elapsedAudioMs),
              resolved: Value(m.isResolved),
              createdAt: endedAt,
            ),
        ]);
      });
    }

    await refreshBadges();
    return sessionId;
  }

  /// Logs an off-app (external) recitation/revision session so streaks,
  /// completion %, and daily goals stay accurate.
  Future<int> logExternalSession({
    required DateTime date,
    required int durationMinutes,
    required int surahStart,
    required int ayahStart,
    required int surahEnd,
    required int ayahEnd,
    int versesRecited = 0,
    String? notes,
  }) async {
    final durationSec = (durationMinutes * 60).clamp(0, 1 << 30);
    final endedAt = date.add(Duration(seconds: durationSec));
    final id = await _db
        .into(_db.tilawaSessions)
        .insert(
          TilawaSessionsCompanion.insert(
            startedAt: date,
            endedAt: endedAt,
            durationSec: Value(durationSec),
            mode: 'external',
            surahStart: surahStart,
            ayahStart: ayahStart,
            surahEnd: surahEnd,
            ayahEnd: ayahEnd,
            versesRecited: Value(versesRecited),
            notes: Value(notes),
          ),
        );
    await refreshBadges();
    return id;
  }

  Future<List<TilawaSessionRow>> listSessions({int? limit}) {
    final q = _db.select(_db.tilawaSessions)
      ..orderBy([(t) => OrderingTerm.desc(t.startedAt)]);
    if (limit != null) q.limit(limit);
    return q.get();
  }

  Future<TilawaSessionRow?> getSession(int id) => (_db.select(
    _db.tilawaSessions,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Lists mistakes filtered optionally by [surah] and/or [category]
  /// (`memorization` | `pronunciation`).
  Future<List<TilawaMistakeRow>> listMistakes({
    int? surah,
    String? category,
    int? sessionId,
  }) {
    final q = _db.select(_db.tilawaMistakes)
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    if (surah != null) q.where((t) => t.surah.equals(surah));
    if (category != null) q.where((t) => t.category.equals(category));
    if (sessionId != null) q.where((t) => t.sessionId.equals(sessionId));
    return q.get();
  }

  /// Aggregates most-frequently missed words/ayahs ("Weak Spots").
  Future<List<WeakSpotSummary>> weakSpots({
    int? surah,
    String? category,
    int limit = 30,
  }) async {
    final rows = await listMistakes(surah: surah, category: category);
    final grouped = <(int, int, int), List<TilawaMistakeRow>>{};
    for (final r in rows) {
      (grouped[(r.surah, r.ayah, r.wordIndex)] ??= []).add(r);
    }
    final summaries = <WeakSpotSummary>[
      for (final entry in grouped.entries)
        WeakSpotSummary(
          surah: entry.key.$1,
          ayah: entry.key.$2,
          wordIndex: entry.key.$3,
          wordText: entry.value.first.wordText,
          category: entry.value.first.category,
          errorType: entry.value.first.errorType,
          count: entry.value.length,
          lastMissedAt: entry.value.first.createdAt,
          latestSessionId: entry.value.first.sessionId,
          latestAudioOffsetMs: entry.value.first.audioOffsetMs,
        ),
    ];
    summaries.sort((a, b) {
      final byCount = b.count.compareTo(a.count);
      return byCount != 0 ? byCount : b.lastMissedAt.compareTo(a.lastMissedAt);
    });
    return summaries.take(limit).toList();
  }

  Future<StreakSummary> computeStreaks({DateTime? now}) async {
    final sessions = await listSessions();
    return HifzAnalyticsCalculator.computeStreaks([
      for (final s in sessions)
        AnalyticsSessionSample(
          startedAt: s.startedAt,
          durationSec: s.durationSec,
          mode: s.mode,
          surahStart: s.surahStart,
          ayahStart: s.ayahStart,
          surahEnd: s.surahEnd,
          ayahEnd: s.ayahEnd,
          versesRecited: s.versesRecited,
          wordsRecited: s.wordsRecited,
          memorizationMistakesCount: s.memorizationMistakesCount,
          tajweedMistakesCount: s.tajweedMistakesCount,
        ),
    ], now: now);
  }

  Future<Map<String, int>> errorBreakdown() async {
    final rows = await listMistakes();
    return HifzAnalyticsCalculator.errorTypeBreakdown(
      rows.map((r) => r.errorType),
    );
  }

  // -- Custom Hifz Goals -----------------------------------------------------

  Future<int> createGoal({
    required String title,
    required String type,
    required int targetValue,
    String? reminderTime,
  }) => _db
      .into(_db.tilawaHifzGoals)
      .insert(
        TilawaHifzGoalsCompanion.insert(
          title: title,
          type: type,
          targetValue: targetValue,
          reminderTime: Value(reminderTime),
          createdAt: DateTime.now(),
        ),
      );

  Future<List<TilawaHifzGoalRow>> listGoals({bool activeOnly = false}) {
    final q = _db.select(_db.tilawaHifzGoals)
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    if (activeOnly) q.where((t) => t.active.equals(true));
    return q.get();
  }

  Future<void> deleteGoal(int id) =>
      (_db.delete(_db.tilawaHifzGoals)..where((t) => t.id.equals(id))).go();

  // -- Local Badges ----------------------------------------------------------

  Future<List<UserBadgeRow>> listBadges() => (_db.select(
    _db.userBadges,
  )..orderBy([(t) => OrderingTerm.desc(t.unlockedAt)])).get();

  Future<void> refreshBadges({DateTime? now}) async {
    final sessions = await listSessions();
    final samples = [
      for (final s in sessions)
        AnalyticsSessionSample(
          startedAt: s.startedAt,
          durationSec: s.durationSec,
          mode: s.mode,
          surahStart: s.surahStart,
          ayahStart: s.ayahStart,
          surahEnd: s.surahEnd,
          ayahEnd: s.ayahEnd,
          versesRecited: s.versesRecited,
          wordsRecited: s.wordsRecited,
          memorizationMistakesCount: s.memorizationMistakesCount,
          tajweedMistakesCount: s.tajweedMistakesCount,
        ),
    ];
    final streaks = HifzAnalyticsCalculator.computeStreaks(samples, now: now);
    final unlocked = HifzAnalyticsCalculator.evaluateUnlockedBadges(
      streaks: streaks,
      sessions: samples,
    );
    final ts = now ?? DateTime.now();
    for (final entry in unlocked.entries) {
      await _db
          .into(_db.userBadges)
          .insertOnConflictUpdate(
            UserBadgesCompanion.insert(
              badgeKey: entry.key,
              unlockedAt: ts,
              progressValue: Value(entry.value),
            ),
          );
    }
  }

  // -- Unlimited Local Voice & Text Search History ---------------------------

  Future<int> recordSearch({
    required String queryText,
    required String source,
    int? matchedSurah,
    int? matchedAyah,
  }) => _db
      .into(_db.searchHistoryEntries)
      .insert(
        SearchHistoryEntriesCompanion.insert(
          queryText: queryText,
          source: source,
          matchedSurah: Value(matchedSurah),
          matchedAyah: Value(matchedAyah),
          createdAt: DateTime.now(),
        ),
      );

  Future<List<SearchHistoryRow>> listSearchHistory({int limit = 100}) =>
      (_db.select(_db.searchHistoryEntries)
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
            ..limit(limit))
          .get();
}
