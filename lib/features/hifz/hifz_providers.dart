import 'dart:ui' show Rect;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/user_database.dart';
import '../../core/settings/app_settings.dart';
import '../mushaf/mushaf_providers.dart';
import '../word_study/data/word_study_repository.dart' show verseWords;
import '../mushaf/presentation/widgets/mushaf_page.dart'
    show VerseKey, outlineRects;
import 'data/hifz_repository.dart';
import 'data/hifz_store.dart';
import 'data/recitation_store.dart';
import '../khatma/domain/day.dart';
import '../khatma/domain/khatmah.dart';
import '../khatma/khatma_providers.dart' show quranIndexProvider;
import 'domain/hifz_goal.dart';
import 'domain/hifz_progress.dart';
import 'domain/recitation_record.dart' show isMastered;
import 'domain/fsrs.dart';
import 'domain/recitation_test.dart';
import 'domain/strength.dart';

final hifzRepositoryProvider = Provider<HifzRepository>(
  (ref) => HifzRepository(ref.watch(contentDatabaseProvider)),
);

/// Review units, soonest due first.
final srsItemsProvider = StreamProvider<List<SrsItemRow>>(
  (ref) => ref.watch(userDatabaseProvider).watchSrsItems(),
);

/// Strength of each memorized verse, by `surah:ayah`.
final verseStrengthsProvider = StreamProvider<Map<String, int>>(
  (ref) => ref.watch(userDatabaseProvider).watchVerseStrengths(),
);

/// Every verse with its pages and surah, for the map.
final verseCellsProvider =
    FutureProvider<List<(String, int, int, int, int, int)>>(
      (ref) => ref.watch(hifzRepositoryProvider).verseCells(),
    );

/// Number of passages similar to a verse.
final similarCountProvider = FutureProvider.family<int, (int, int)>(
  (ref, v) => ref.watch(hifzRepositoryProvider).similarCount(v.$1, v.$2),
);

/// Units due today or earlier (before the start of tomorrow).
List<SrsItemRow> dueToday(List<SrsItemRow> items, DateTime now) {
  final tomorrow = DateTime(now.year, now.month, now.day + 1);
  return [
    for (final i in items)
      if (i.dueAt.isBefore(tomorrow)) i,
  ];
}

/// The pieces each verse on a page is revealed in during a recitation
/// test. Words where the edition has the verse's word boxes on this page
/// (all of them, or a run of them for a Shamarly verse crossing the page);
/// otherwise the verse's lines: the outline's line boxes in the new
/// edition, the glyph boxes of each line in the old one (quran.com's
/// ayahinfo), the verse boxes in the Shamarly edition.
final pageRevealUnitsProvider =
    FutureProvider.family<Map<VerseKey, RevealUnits>, int>((ref, page) async {
      final edition = ref.watch(editionProvider);
      final ayahs = await ref.watch(pageAyahsProvider(page).future);
      final words = await ref.watch(pageWordBoxesProvider(page).future);
      final byVerse = <VerseKey, Map<int, List<Rect>>>{};
      for (final MapEntry(key: (s, a, n), value: rects) in words.entries) {
        (byVerse[(surah: s, ayah: a)] ??= {})[n] = rects;
      }
      final lines = await _verseLines(ref, page, edition);
      final out = <VerseKey, RevealUnits>{};
      for (final a in ayahs) {
        final k = (surah: a.surah, ayah: a.number);
        final count = verseWords(a).length;
        final w = byVerse[k];
        if (w != null && w.isNotEmpty) {
          final numbers = w.keys.toList()..sort();
          final contiguous = numbers.last - numbers.first + 1 == numbers.length;
          final whole = numbers.length == count;
          final crossesPage =
              edition == MushafEdition.shamarly &&
              a.pageShamarly != a.pageShamarlyEnd;
          if (contiguous && (whole || crossesPage)) {
            out[k] = RevealUnits([
              for (final n in numbers) w[n]!,
            ], byWord: true);
            continue;
          }
        }
        final l = lines[k];
        if (l != null && l.isNotEmpty) {
          out[k] = RevealUnits([
            for (final r in l) [r],
          ], byWord: false);
        }
      }
      return out;
    });

/// One box per line of each verse on a page, top to bottom (edition units).
Future<Map<VerseKey, List<Rect>>> _verseLines(
  Ref ref,
  int page,
  MushafEdition edition,
) async {
  final repo = ref.watch(mushafRepositoryProvider);
  final out = <VerseKey, List<Rect>>{};
  switch (edition) {
    case MushafEdition.madina1441:
      for (final p in await repo.polygons(page)) {
        out[(surah: p.surah, ayah: p.number)] = outlineRects(p.path)
          ..sort((a, b) => a.center.dy.compareTo(b.center.dy));
      }
    case MushafEdition.madina1405:
      final glyphs =
          await ref.watch(ayahInfoDatabaseProvider)?.page(page) ?? const [];
      final byLine = <VerseKey, Map<int, Rect>>{};
      for (final g in glyphs) {
        final k = (surah: g.suraNumber, ayah: g.ayahNumber);
        final r = Rect.fromLTRB(
          g.minX.toDouble(),
          g.minY.toDouble(),
          g.maxX.toDouble(),
          g.maxY.toDouble(),
        );
        final m = byLine[k] ??= {};
        m[g.lineNumber] = m[g.lineNumber]?.expandToInclude(r) ?? r;
      }
      for (final e in byLine.entries) {
        final keys = e.value.keys.toList()..sort();
        out[e.key] = [for (final j in keys) e.value[j]!];
      }
    // A riwaya page has no line boxes here: its verses are revealed whole.
    case MushafEdition.warsh ||
        MushafEdition.qalun ||
        MushafEdition.douri ||
        MushafEdition.sousi ||
        MushafEdition.shubah ||
        MushafEdition.bazzi ||
        MushafEdition.qunbul ||
        MushafEdition.khalaf ||
        MushafEdition.hisham:
      break;
    case MushafEdition.shamarly:
      for (final b in await repo.shamarlyVerseBoxes(page)) {
        (out[(surah: b.surah, ayah: b.ayah)] ??= []).add(
          Rect.fromLTRB(
            b.x0.toDouble(),
            b.y0.toDouble(),
            b.x1.toDouble(),
            b.y1.toDouble(),
          ),
        );
      }
  }
  return out;
}

/// Records verse results from a test in the memorization table.
Future<void> saveVerseResults(
  UserDatabase db,
  Map<VerseKey, VerseResult> results,
) async {
  if (results.isEmpty) return;
  final refs = {for (final k in results.keys) verseRef(k.surah, k.ayah): k};
  final before = await db.verseStrengths(refs.keys);
  await db.setVerseStrengths({
    for (final MapEntry(key: ref, value: k) in refs.entries)
      ref: afterVerseTest(Strength.of(before[ref]), results[k]!).level,
  });
}

/// A verse's strength now (null: not memorized).
Future<int?> verseStrengthOf(UserDatabase db, VerseKey v) async {
  final ref = verseRef(v.surah, v.ayah);
  return (await db.verseStrengths([ref]))[ref];
}

/// Takes back a judgment: the verse's strength as it was before
/// ([before] null: not memorized, so it is cleared).
Future<void> restoreVerseStrength(
  UserDatabase db,
  VerseKey v,
  int? before,
) async {
  final ref = verseRef(v.surah, v.ayah);
  if (before == null) {
    await db.clearVerseStrengths([ref]);
  } else {
    await db.setVerseStrengths({ref: before});
  }
}

/// Grades a review unit: schedules its next review (FSRS) and sets the
/// strength of its verses from the new stability; verses missed in this
/// test stay weak.
Future<Review> gradeUnit({
  required UserDatabase db,
  required HifzRepository repo,
  required HifzUnitKind kind,
  required String fromRef,
  required String toRef,
  required Grade grade,
  required Map<VerseKey, VerseResult> results,
  DateTime? now,
}) async {
  final at = now ?? DateTime.now();
  final old = await db.srsItem(kind.name, fromRef, toRef);
  final review = const Fsrs().review(
    state: old == null
        ? null
        : MemoryState(stability: old.stability, difficulty: old.difficulty),
    lastReview: old?.lastReviewAt,
    grade: grade,
    now: at,
  );
  await db.saveSrsReview(
    unit: kind.name,
    fromRef: fromRef,
    toRef: toRef,
    stability: review.state.stability,
    difficulty: review.state.difficulty,
    dueAt: review.due,
    lapse: grade == Grade.again && old != null,
    now: at,
  );
  final level = Strength.fromStability(review.state.stability);
  final verses = await repo.versesOf(fromRef, toRef);
  await db.setVerseStrengths({
    for (final a in verses)
      verseRef(
        a.surah,
        a.number,
      ): results[(surah: a.surah, ayah: a.number)] == VerseResult.missed
          ? Strength.weak.level
          : level.level,
  });
  return review;
}

// -- hifz progress: the recitation record, progress and goals --------------

/// Recitation sessions, newest first.
final recitationsProvider = StreamProvider<List<RecitationSessionRow>>(
  (ref) => ref.watch(userDatabaseProvider).watchRecitations(),
);

/// Each recited verse's latest result, by `ayah.id`.
final verseLatestProvider = StreamProvider<Map<int, VerseLatest>>(
  (ref) => ref.watch(userDatabaseProvider).watchVerseLatest(),
);

/// Every recitation of a verse to mastery, oldest first.
final masteredEventsProvider = StreamProvider<List<(int, DateTime)>>(
  (ref) => ref.watch(userDatabaseProvider).watchMasteredEvents(),
);

/// Words slipped on more than once.
final hardWordsProvider = StreamProvider<List<HardWord>>(
  (ref) => ref.watch(userDatabaseProvider).watchHardWords(),
);

/// Progress on three levels, from the memorization table and the record.
final hifzProgressProvider = FutureProvider<HifzProgress>((ref) async {
  final index = await ref.watch(quranIndexProvider.future);
  final strengths = await ref.watch(verseStrengthsProvider.future);
  final latest = await ref.watch(verseLatestProvider.future);
  final sessions = await ref.watch(recitationsProvider.future);
  final cleared = await ref.watch(clearedVersesProvider.future);
  final since = DateTime.now().subtract(const Duration(days: 30));
  return HifzProgress.of(index, strengths, latest, [
    for (final s in sessions)
      if (s.endedAt.isAfter(since) && s.accuracy != null) s.accuracy!,
  ], cleared: cleared);
});

/// Verses taken off by «امسح حفظ هذه الآيات», with when.
final clearedVersesProvider = StreamProvider<Map<String, DateTime>>(
  (ref) => ref.watch(userDatabaseProvider).watchClearedVerses(),
);

/// Goals not deleted, newest first.
final hifzGoalRowsProvider = StreamProvider<List<HifzGoalRow>>(
  (ref) => ref.watch(userDatabaseProvider).watchHifzGoals(),
);

HifzGoal goalOf(HifzGoalRow r) => HifzGoal(
  uuid: r.uuid,
  template: GoalTemplate.values.asNameMap()[r.template],
  rangeStart: r.rangeStart,
  rangeEnd: r.rangeEnd,
  startDate: Day.parse(r.startDate),
  targetDate: r.targetDate == null ? null : Day.parse(r.targetDate!),
  planFrom: r.planFrom == null ? null : Day.parse(r.planFrom!),
  dailyWeight: r.dailyWeight,
  unit: WirdUnit.values.asNameMap()[r.unit] ?? WirdUnit.page,
  status: KhatmahStatus.values.asNameMap()[r.status] ?? KhatmahStatus.active,
  pauses: HifzGoal.pausesFromJson(r.pauses),
  recovery: RecoveryChoice.fromJson(r.recovery),
  reminderTime: r.reminderTime,
  review: r.review,
);

/// Each goal with where it stands today, by its row.
final goalStatusesProvider = FutureProvider<List<(HifzGoalRow, GoalStatus)>>((
  ref,
) async {
  final index = await ref.watch(quranIndexProvider.future);
  final rows = await ref.watch(hifzGoalRowsProvider.future);
  final mastered = await ref.watch(masteredEventsProvider.future);
  final today = Day.today();
  return [
    for (final r in rows)
      if (r.status != KhatmahStatus.cancelled.name)
        (r, GoalStatus.of(goalOf(r), mastered, index, today)),
  ];
});

/// The home card's numbers, light enough for the home screen: verses
/// memorized (with a strength) and verses whose last recitation was
/// mastered.
typedef Journey = ({int memorized, int mastered});

final journeyProvider = Provider<Journey>((ref) {
  // Counted as «خريطة الحفظ» counts them once it is ready: a recited verse
  // is memorized, and a cleared verse's older recitations no longer count.
  final progress = ref.watch(hifzProgressProvider).value;
  if (progress != null) {
    return (
      memorized: progress.overall.memorized,
      mastered: progress.overall.mastered,
    );
  }
  final strengths = ref.watch(verseStrengthsProvider).value ?? const {};
  final latest = ref.watch(verseLatestProvider).value ?? const {};
  return (
    memorized: strengths.length,
    mastered: latest.values.where((v) => isMastered(v.accuracy)).length,
  );
});

/// Every verse's `surah:ayah`, `ayah.id` and juz, read once.
final verseJuzProvider = FutureProvider<List<(String, int, int)>>(
  (ref) => ref.watch(hifzRepositoryProvider).verseJuz(),
);

/// Per juz (index 0 is juz 1): the share of its verses memorized and the
/// share mastered, each 0 to 1. All zero until the verses load.
typedef JuzLadder = ({List<double> memorized, List<double> mastered});

JuzLadder juzLadder(
  List<(String, int, int)> verses,
  Set<String> memorized,
  Set<int> mastered,
) {
  final total = List.filled(30, 0);
  final mem = List.filled(30, 0);
  final mas = List.filled(30, 0);
  for (final (key, id, juz) in verses) {
    final j = juz - 1;
    if (j < 0 || j >= 30) continue;
    total[j]++;
    if (memorized.contains(key)) mem[j]++;
    if (mastered.contains(id)) mas[j]++;
  }
  double share(int n, int t) => t == 0 ? 0 : n / t;
  return (
    memorized: [for (var j = 0; j < 30; j++) share(mem[j], total[j])],
    mastered: [for (var j = 0; j < 30; j++) share(mas[j], total[j])],
  );
}

final juzLadderProvider = Provider<JuzLadder>((ref) {
  // As «خريطة الحفظ» counts, once it is ready (a cleared verse's older
  // recitations no longer count as mastered).
  final progress = ref.watch(hifzProgressProvider).value;
  if (progress != null) {
    return (
      memorized: [for (final j in progress.juzs) j.memorizedShare],
      mastered: [for (final j in progress.juzs) j.masteredShare],
    );
  }
  final strengths = ref.watch(verseStrengthsProvider).value ?? const {};
  final latest = ref.watch(verseLatestProvider).value ?? const {};
  // Nothing memorized or recited: an empty ladder, without reading the
  // verse list at all.
  if (strengths.isEmpty && latest.isEmpty) {
    return (memorized: List.filled(30, 0.0), mastered: List.filled(30, 0.0));
  }
  final verses = ref.watch(verseJuzProvider).value ?? const [];
  return juzLadder(verses, strengths.keys.toSet(), {
    for (final e in latest.entries)
      if (isMastered(e.value.accuracy)) e.key,
  });
});
