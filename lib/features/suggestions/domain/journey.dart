import 'suggestion_routes.dart';

/// The six steps of a surah's journey, in order.
enum JourneyStep { read, listen, tafsir, tadabbur, memorize, tasmee }

/// One step: whether it is done, and a count to show.
class JourneyStepState {
  const JourneyStepState(this.step, {required this.done, this.count = 0});

  final JourneyStep step;
  final bool done;

  /// Times read, notes written, verses memorized…
  final int count;
}

/// A surah's journey, each step found in the reader's own records.
class SurahJourney {
  const SurahJourney({
    required this.surah,
    required this.ayahs,
    required this.steps,
  });

  final int surah;
  final int ayahs;
  final List<JourneyStepState> steps;

  /// The first step not done; null once all are.
  JourneyStep? get next => steps.where((s) => !s.done).firstOrNull?.step;

  int get doneCount => steps.where((s) => s.done).length;

  /// Where [step] opens.
  String routeOf(JourneyStep step) => switch (step) {
    JourneyStep.read => verseRoute(surah, 1),
    JourneyStep.listen => verseRoute(surah, 1, listen: true),
    JourneyStep.tafsir => tafsirRoute(surah, 1),
    JourneyStep.tadabbur => studyRoute(surah, 1),
    JourneyStep.memorize => Uri(
      path: '/mushaf',
      queryParameters: {
        's': '$surah',
        'a': '1',
        'memorize': '1',
        'from': '$surah:1',
        'to': '$surah:$ayahs',
        'entry': 'home',
        'jump': '1',
      },
    ).toString(),
    JourneyStep.tasmee => tasmeeRoute(surah, 1, surah, ayahs),
  };
}

/// Builds the journey of [surah] from what the records hold.
///
/// [readSessions]: whole readings of the surah ([wholeReadings]); [readShare]:
/// the share of its verses ever read (0…1); [listened] and [tafsirOpened]:
/// from `feature_usage`; [notes]: reflection notes on it; [memorized]:
/// its verses memorized; [recited]: tasmee sessions over it.
SurahJourney buildJourney({
  required int surah,
  required int ayahs,
  required int readSessions,
  required double readShare,
  required int listened,
  required int tafsirOpened,
  required int notes,
  required int memorized,
  required int recited,
}) => SurahJourney(
  surah: surah,
  ayahs: ayahs,
  steps: [
    JourneyStepState(
      JourneyStep.read,
      done: readSessions > 0 || readShare >= 0.9,
      count: readSessions,
    ),
    JourneyStepState(JourneyStep.listen, done: listened > 0, count: listened),
    JourneyStepState(
      JourneyStep.tafsir,
      done: tafsirOpened > 0,
      count: tafsirOpened,
    ),
    JourneyStepState(JourneyStep.tadabbur, done: notes > 0, count: notes),
    JourneyStepState(
      JourneyStep.memorize,
      done: ayahs > 0 && memorized >= ayahs,
      count: memorized,
    ),
    JourneyStepState(JourneyStep.tasmee, done: recited > 0, count: recited),
  ],
);

/// Whole readings of a surah (verse ids [first]..[last]): the reading
/// sessions, each given as the verse ids it read, that reached the surah's
/// last verse. Opening the surah without reaching its end is not a reading.
int wholeReadings(Iterable<Set<int>> sessions, int first, int last) =>
    sessions.where((v) => v.contains(last) && v.any((x) => x >= first)).length;
