import 'suggestion.dart';

/// A verse: surah and ayah.
typedef VerseRef = ({int surah, int ayah});

/// A review unit due in the spaced review (`srs_item`).
class DueReview {
  const DueReview({required this.from, required this.to, required this.dueAt});

  final VerseRef from;
  final VerseRef to;
  final DateTime dueAt;
}

/// Mistakes in one surah's recent tasmee sessions.
class SurahMistakes {
  const SurahMistakes({
    required this.surah,
    required this.words,
    required this.lastAt,
    required this.fromAyah,
    required this.toAyah,
  });

  final int surah;
  final int words;
  final DateTime lastAt;

  /// The verses the mistakes fall in.
  final int fromAyah;
  final int toAyah;
}

/// Two similar verses (mutashabihat) both slipped on in [sessions] tasmee
/// sessions.
class ConfusedPair {
  const ConfusedPair({
    required this.a,
    required this.b,
    required this.sessions,
    required this.lastAt,
  });

  final VerseRef a;
  final VerseRef b;
  final int sessions;
  final DateTime lastAt;
}

/// Today's wird of the primary khatma, in the edition being read.
class WirdSignal {
  const WirdSignal({
    required this.khatmaUuid,
    required this.title,
    required this.fromPage,
    required this.toPage,
    required this.pagesLeft,
    required this.nextPage,
    required this.first,
    this.juz,
    this.minutesPerPage,
  });

  final String khatmaUuid;
  final String title;
  final int fromPage;
  final int toPage;
  final int pagesLeft;
  final int nextPage;

  /// The wird's first verse.
  final VerseRef first;

  /// The juz the next page is in.
  final int? juz;

  /// The reader's own speed, when known.
  final double? minutesPerPage;
}

/// A khatma whose projected end falls after its planned one.
class KhatmaLate {
  const KhatmaLate({
    required this.khatmaUuid,
    required this.title,
    required this.daysLate,
    required this.pagesBehind,
  });

  final String khatmaUuid;
  final String title;
  final int daysLate;
  final int pagesBehind;
}

/// This week, for Friday's summary.
class WeekSignal {
  const WeekSignal({
    required this.pages,
    required this.days,
    required this.surahsRecited,
    this.weakest,
  });

  final int pages;
  final int days;
  final int surahsRecited;

  /// The surah with the lowest tasmee accuracy this week, and its range.
  final ({int surah, int ayahs})? weakest;
}

/// How a feature was used (`feature_usage`).
class FeatureUse {
  const FeatureUse({
    required this.first,
    required this.last,
    required this.uses,
  });

  final DateTime first;
  final DateTime last;
  final int uses;
}

/// What «اكتشف تبيان» looks at, besides [SuggestionSignals.features].
class DiscoverFacts {
  const DiscoverFacts({
    this.recitations = 0,
    this.widgetsSupported = false,
    this.lightLook = false,
    this.tafsirPacks = 0,
    this.qiblaPlacesSupported = false,
    this.qiblaPlaces = 0,
    this.readingDays = 0,
    this.syncSupported = false,
  });

  final int recitations;
  final bool widgetsSupported;

  /// The interface is in a light mode.
  final bool lightLook;
  final int tafsirPacks;
  final bool qiblaPlacesSupported;
  final int qiblaPlaces;

  /// Days with reading in the last 30.
  final int readingDays;

  /// This platform has a cloud to sync through (not the web).
  final bool syncSupported;
}

/// Everything the engine reads, gathered from the app's own records. Pure
/// data, so each kind's trigger is tested with a fixed clock.
/// What can stop the adhan (Android), each true when fine.
class AdhanHealth {
  const AdhanHealth({
    this.notifications = true,
    this.channel = true,
    this.exact = true,
    this.fullScreen = true,
    this.battery = true,
    this.audio = true,
  });

  final bool notifications;
  final bool channel;
  final bool exact;
  final bool fullScreen;

  /// A soft warning only: never raises the card by itself.
  final bool battery;

  /// The selected muezzin's recording is on the device; without it an
  /// alert plays only a short tone.
  final bool audio;

  /// The first problem that stops the adhan, in the order they are fixed.
  AdhanProblem? get blocking => !notifications
      ? AdhanProblem.notifications
      : !exact
      ? AdhanProblem.exact
      : !channel
      ? AdhanProblem.channel
      : !fullScreen
      ? AdhanProblem.fullScreen
      : !audio
      ? AdhanProblem.audio
      : null;

  /// [blocking], or the battery warning.
  AdhanProblem? get first =>
      blocking ?? (battery ? null : AdhanProblem.battery);
}

enum AdhanProblem { notifications, exact, channel, fullScreen, audio, battery }

class SuggestionSignals {
  const SuggestionSignals({
    required this.now,
    this.due = const [],
    this.mistakes = const [],
    this.confused = const [],
    this.wird,
    this.late,
    this.adhanAt,
    this.adhanPrayer,
    this.latestNote,
    this.nearVerse,
    this.lastReadAt,
    this.readingNights = 0,
    this.week,
    this.notesOnWirdSurah = 0,
    this.features = const {},
    this.morningAdhkarDone = false,
    this.eveningAdhkarDone = false,
    this.discover = const DiscoverFacts(),
    this.surahAyahs = const {},
    this.adhanHealth,
    this.iqamaMinutes,
  });

  /// The reader's minutes from [adhanAt]'s adhan to its iqama.
  final int? iqamaMinutes;

  /// Null when the adhan is off or the platform has nothing to check.
  final AdhanHealth? adhanHealth;

  final DateTime now;
  final List<DueReview> due;
  final List<SurahMistakes> mistakes;
  final List<ConfusedPair> confused;
  final WirdSignal? wird;
  final KhatmaLate? late;

  /// The latest adhan today (local time) and its prayer's name.
  final DateTime? adhanAt;
  final String? adhanPrayer;

  /// The latest reflection note's verse, and a verse near it in meaning
  /// (the app's meaning search).
  final ({VerseRef verse, DateTime at})? latestNote;
  final VerseRef? nearVerse;
  final DateTime? lastReadAt;

  /// Reading sessions at night (21:00–05:00) in the last 14 days.
  final int readingNights;
  final WeekSignal? week;
  final int notesOnWirdSurah;
  final Map<String, FeatureUse> features;
  final bool morningAdhkarDone;
  final bool eveningAdhkarDone;
  final DiscoverFacts discover;

  /// Verses a surah, for whole-surah ranges.
  final Map<int, int> surahAyahs;

  FeatureUse? feature(String id) => features[id];
  bool used(String id) => features.containsKey(id);
}

/// Feature ids kept in `feature_usage`.
abstract final class FeatureId {
  static const tasmee = 'tasmee';
  static const widget = 'widget';
  static const tafsir = 'tafsir';
  static const qibla = 'qibla';
  static const qiblaPlaces = 'qiblaPlaces';
  static const sync = 'sync';
  static const looks = 'looks';
  static const tafsirDownloads = 'tafsirDownloads';
  static const adhkarMorning = 'adhkar.morning';
  static const adhkarEvening = 'adhkar.evening';
  static const study = 'study';

  /// Per surah, for the journey: `listen:67`, `tafsir:67`.
  static String listenSurah(int s) => 'listen:$s';
  static String tafsirSurah(int s) => 'tafsir:$s';

  /// The feature «اكتشف تبيان» watches for [f].
  static String of(DiscoverFeature f) => switch (f) {
    DiscoverFeature.tasmee => tasmee,
    DiscoverFeature.widget => widget,
    DiscoverFeature.nightLook => looks,
    DiscoverFeature.tafsirDownloads => tafsirDownloads,
    DiscoverFeature.qiblaPlaces => qiblaPlaces,
    DiscoverFeature.sync => sync,
  };
}
