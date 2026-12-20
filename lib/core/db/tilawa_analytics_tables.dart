import 'package:drift/drift.dart';

/// Offline Tilawa / Tarteel-parity recitation session log (in-app & external).
/// Added in schema 15 alongside Tibyan's existing `recitation_session` table.
@DataClassName('TilawaSessionRow')
class TilawaSessions extends Table {
  @override
  String get tableName => 'tilawa_sessions';

  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime()();
  IntColumn get durationSec => integer().withDefault(const Constant(0))();

  /// `memorization`, `follow_along`, or `external`.
  TextColumn get mode => text()();

  IntColumn get surahStart => integer()();
  IntColumn get ayahStart => integer()();
  IntColumn get surahEnd => integer()();
  IntColumn get ayahEnd => integer()();
  IntColumn get versesRecited => integer().withDefault(const Constant(0))();
  IntColumn get wordsRecited => integer().withDefault(const Constant(0))();
  IntColumn get memorizationMistakesCount =>
      integer().withDefault(const Constant(0))();
  IntColumn get tajweedMistakesCount =>
      integer().withDefault(const Constant(0))();
  TextColumn get audioFilePath => text().nullable()();
  TextColumn get notes => text().nullable()();
}

/// Individual memorization or Tajweed/pronunciation mistake with audio offset.
@DataClassName('TilawaMistakeRow')
class TilawaMistakes extends Table {
  @override
  String get tableName => 'tilawa_mistakes';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get sessionId => integer()();
  IntColumn get surah => integer()();
  IntColumn get ayah => integer()();
  IntColumn get wordIndex => integer()();
  TextColumn get wordText => text()();

  /// `memorization` or `pronunciation`.
  TextColumn get category => text()();

  /// `wrong_word`, `omitted_word`, `added_word`, `skipped_passage`,
  /// `harakat`, `shadda`, `madd`, `ghunna`, `tafkheem`, `qalqalah`, `makharij`.
  TextColumn get errorType => text()();

  /// Offset from session WAV start in milliseconds.
  IntColumn get audioOffsetMs => integer().withDefault(const Constant(0))();
  BoolColumn get resolved => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
}

/// Unlimited custom Hifz daily/surah goals with local notification reminders.
@DataClassName('TilawaHifzGoalRow')
class TilawaHifzGoals extends Table {
  @override
  String get tableName => 'tilawa_hifz_goals';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();

  /// `daily_minutes`, `daily_ayahs`, `daily_pages`, or `surah_target`.
  TextColumn get type => text()();

  IntColumn get targetValue => integer()();
  BoolColumn get active => boolean().withDefault(const Constant(true))();

  /// Optional daily reminder in `HH:mm` format.
  TextColumn get reminderTime => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

/// Local-only unlockable milestone badges (streaks, Juz reviewed, error-free runs).
@DataClassName('UserBadgeRow')
class UserBadges extends Table {
  @override
  String get tableName => 'user_badges';

  TextColumn get badgeKey => text()();
  DateTimeColumn get unlockedAt => dateTime()();
  IntColumn get progressValue => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {badgeKey};
}

/// Unlimited local recent voice and text Quran search history.
@DataClassName('SearchHistoryRow')
class SearchHistoryEntries extends Table {
  @override
  String get tableName => 'search_history_entries';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get queryText => text()();

  /// `voice` or `text`.
  TextColumn get source => text()();
  IntColumn get matchedSurah => integer().nullable()();
  IntColumn get matchedAyah => integer().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}
