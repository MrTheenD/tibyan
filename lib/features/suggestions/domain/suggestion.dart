/// «الاقتراحات»: the twelve kinds, in the order the settings list them.
enum SuggestionKind {
  /// «الأذان»: a permission or setting stops the adhan. Always first, and
  /// not switched off while the adhan is on.
  adhanHealth,
  memoryReview,
  mutashabihat,
  wirdPace,
  khatmaSchedule,
  adhanIqama,
  reflectVerses,
  afterLapse,
  weeklySummary,
  reflectionNotes,
  tafsir,
  adhkar,
  discover;

  /// The key of this kind's on/off row in `suggestion_state`.
  String get switchKey => 'kind:$name';

  static SuggestionKind? named(String? n) =>
      SuggestionKind.values.asNameMap()[n];
}

/// «اكتشف تبيان»: a feature suggested once, while it was never used.
enum DiscoverFeature {
  tasmee,
  widget,
  nightLook,
  tafsirDownloads,
  qiblaPlaces,
  sync,
}

/// Why a suggestion was made, in plain words (fixed templates; [args] fill
/// their numbers, surahs and dates).
enum ReasonId {
  srsDue,
  recentMistakes,
  confusedTwice,
  wirdLeft,
  khatmaLate,
  afterAdhan,
  latestNote,
  meaningSearch,
  noReading,
  friday,
  notesOnSurah,
  usualTafsir,
  adhkarTime,
  featureUnused,
  onDevice,
  adhanBlocked,
}

class SuggestionReason {
  const SuggestionReason(this.id, [this.args = const {}]);

  final ReasonId id;
  final Map<String, Object> args;
}

/// One suggestion: its kind, its subject (what makes its key), the place
/// it opens and the values its text needs.
class Suggestion {
  const Suggestion({
    required this.kind,
    required this.subject,
    required this.route,
    required this.score,
    this.args = const {},
    this.reasons = const [],
    this.secondaryRoute,
  });

  final SuggestionKind kind;
  final String subject;

  /// The app route the main button opens, with its arguments.
  final String route;

  /// A second place (the weekly summary's report), when there is one.
  final String? secondaryRoute;
  final double score;

  /// Numbers, surahs, verses for the text: ints, or strings of digits.
  final Map<String, Object> args;
  final List<SuggestionReason> reasons;

  String get key => '${kind.name}:$subject';

  Suggestion withScore(double s) => Suggestion(
    kind: kind,
    subject: subject,
    route: route,
    score: s,
    args: args,
    reasons: reasons,
    secondaryRoute: secondaryRoute,
  );
}
