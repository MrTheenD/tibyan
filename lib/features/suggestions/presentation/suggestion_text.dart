import 'package:flutter/material.dart';

import '../../../core/db/content_database.dart' show SurahRow;
import '../../../l10n/app_localizations.dart';
import '../../mushaf/presentation/mushaf_screen.dart' show surahName;
import '../../mushaf/presentation/widgets/illuminated_frame.dart'
    show NumberFormatter;
import '../domain/signals.dart' show AdhanProblem;
import '../domain/suggestion.dart';

/// A suggestion's words: fixed templates from the app's translations, with
/// only numbers, surah names and verse references filled in.
class SuggestionText {
  const SuggestionText({
    required this.label,
    required this.title,
    required this.body,
    required this.action,
    required this.reasons,
    required this.icon,
    this.secondary,
  });

  final String label;
  final String title;
  final String body;
  final String action;
  final String? secondary;
  final List<String> reasons;
  final IconData icon;
}

String kindLabel(AppLocalizations l, SuggestionKind k) => switch (k) {
  SuggestionKind.adhanHealth => l.sgKindAdhanHealth,
  SuggestionKind.memoryReview => l.sgKindMemoryReview,
  SuggestionKind.mutashabihat => l.sgKindMutashabihat,
  SuggestionKind.wirdPace => l.sgKindWirdPace,
  SuggestionKind.khatmaSchedule => l.sgKindKhatmaSchedule,
  SuggestionKind.adhanIqama => l.sgKindAdhanIqama,
  SuggestionKind.reflectVerses => l.sgKindReflectVerses,
  SuggestionKind.afterLapse => l.sgKindAfterLapse,
  SuggestionKind.weeklySummary => l.sgKindWeeklySummary,
  SuggestionKind.reflectionNotes => l.sgKindReflectionNotes,
  SuggestionKind.tafsir => l.sgKindTafsir,
  SuggestionKind.adhkar => l.sgKindAdhkar,
  SuggestionKind.discover => l.sgKindDiscover,
};

IconData kindIcon(SuggestionKind k) => switch (k) {
  SuggestionKind.adhanHealth => Icons.notifications_active_outlined,
  SuggestionKind.memoryReview => Icons.replay,
  SuggestionKind.mutashabihat => Icons.compare_arrows,
  SuggestionKind.wirdPace => Icons.menu_book_outlined,
  SuggestionKind.khatmaSchedule => Icons.event_repeat_outlined,
  SuggestionKind.adhanIqama => Icons.mosque_outlined,
  SuggestionKind.reflectVerses => Icons.lightbulb_outline,
  SuggestionKind.afterLapse => Icons.spa_outlined,
  SuggestionKind.weeklySummary => Icons.insights_outlined,
  SuggestionKind.reflectionNotes => Icons.edit_note,
  SuggestionKind.tafsir => Icons.auto_stories_outlined,
  SuggestionKind.adhkar => Icons.wb_twilight_outlined,
  SuggestionKind.discover => Icons.star_outline,
};

/// Counted words («٩ أيام», "9 days") with the reader's digits.
class Counts {
  Counts(this.l, this.digits);

  final AppLocalizations l;
  final NumberFormatter digits;

  String days(int n) => l.sgDays(n, digits(n));
  String pages(int n) => l.sgPages(n, digits(n));

  /// Pages as an object or after a preposition («متأخر صفحتين»).
  String pagesObl(int n) => l.sgPagesObl(n, digits(n));

  /// Days after a preposition («منذ يومين», «في يومين»).
  String daysObl(int n) => l.sgDaysObl(n, digits(n));
  String daysBy(int n) => l.sgDaysBy(n, digits(n));
  String words(int n) => l.sgWords(n, digits(n));
  String sessions(int n) => l.sgSessions(n, digits(n));
  String notes(int n) => l.sgNotes(n, digits(n));
  String minutes(int n) => l.sgMinutes(n, digits(n));
  String times(int n) => l.sgTimes(n, digits(n));
  String surahs(int n) => l.sgSurahs(n, digits(n));
}

SuggestionText suggestionText(
  BuildContext context,
  Suggestion s,
  List<SurahRow>? surahRows,
) {
  final digits = NumberFormatter(Localizations.localeOf(context));
  return suggestionTextOf(
    AppLocalizations.of(context),
    digits,
    (id) => surahRows == null || id < 1 || id > surahRows.length
        ? digits(id)
        : surahName(context, surahRows[id - 1]),
    s,
  );
}

/// [suggestionText] without a widget (the notification): [surah] names a
/// surah by its number.
SuggestionText suggestionTextOf(
  AppLocalizations l,
  NumberFormatter digits,
  String Function(int) surah,
  Suggestion s,
) {
  final c = Counts(l, digits);
  int n(String k) => (s.args[k] as num?)?.toInt() ?? 0;
  String verse(int su, int a) => l.sgVerse(surah(su), digits(a));

  final reasons = <String>[
    for (final r in s.reasons)
      switch (r.id) {
        ReasonId.srsDue =>
          (r.args['days'] as int? ?? 0) <= 0
              ? l.sgRsSrsToday
              : l.sgRsSrsDue(c.daysObl(r.args['days']! as int)),
        ReasonId.recentMistakes => l.sgRsMistakes(
          surah(r.args['surah']! as int),
          c.words(r.args['words']! as int),
        ),
        ReasonId.confusedTwice => l.sgRsConfused(
          c.sessions(r.args['sessions']! as int),
        ),
        ReasonId.wirdLeft => l.sgRsWirdLeft(
          c.pages(r.args['pages']! as int),
          c.minutes(r.args['minutes']! as int),
        ),
        ReasonId.khatmaLate => l.sgRsLate(c.daysBy(r.args['days']! as int)),
        ReasonId.afterAdhan => l.sgRsAdhan,
        ReasonId.latestNote => l.sgRsLatestNote(
          verse(r.args['surah']! as int, r.args['ayah']! as int),
        ),
        ReasonId.meaningSearch => l.sgRsMeaning,
        ReasonId.noReading => l.sgRsNoReading(
          c.daysObl(r.args['days']! as int),
        ),
        ReasonId.friday => l.sgRsFriday,
        ReasonId.notesOnSurah => l.sgRsNotes(
          c.notes(r.args['notes']! as int),
          surah(r.args['surah']! as int),
        ),
        ReasonId.usualTafsir => l.sgRsTafsir(c.times(r.args['uses']! as int)),
        ReasonId.adhkarTime =>
          r.args['evening'] == 1 ? l.sgRsAdhkarEvening : l.sgRsAdhkarMorning,
        ReasonId.featureUnused => l.sgRsUnused,
        ReasonId.onDevice => l.sgOnDevice,
        ReasonId.adhanBlocked => l.sgRsAdhanBlocked,
      },
  ];

  final (title, body, action, secondary) = switch (s.kind) {
    SuggestionKind.adhanHealth => () {
      final t = adhanProblemText(
        l,
        AdhanProblem.values.byName(s.args['problem']! as String),
      );
      return (t.title, t.body, t.action, null);
    }(),
    SuggestionKind.memoryReview => (
      l.sgMemoryTitle(surah(n('surah'))),
      s.args.containsKey('words')
          ? l.sgMemorySlipsBody(c.words(n('words')))
          : n('days') > 0
          ? l.sgMemoryDueBody(c.daysObl(n('days')))
          : l.sgMemoryDueToday,
      l.sgTasmeeNow,
      null,
    ),
    SuggestionKind.mutashabihat => (
      l.sgMutTitle,
      l.sgMutBody(
        verse(n('surahA'), n('ayahA')),
        verse(n('surahB'), n('ayahB')),
      ),
      l.sgMutAction,
      null,
    ),
    SuggestionKind.wirdPace => (
      n('juz') > 0
          ? l.sgWirdTitle(c.pages(n('pages')), digits(n('juz')))
          : l.sgWirdTitleNoJuz(c.pages(n('pages'))),
      l.sgWirdBody(c.minutes(n('minutes'))),
      l.sgReadNow,
      null,
    ),
    SuggestionKind.khatmaSchedule => (
      l.sgLateTitle(c.daysBy(n('days'))),
      l.sgLateBody(c.pagesObl(n('pages'))),
      l.sgLateAction,
      null,
    ),
    SuggestionKind.adhanIqama => (
      l.sgIqamaTitle(c.minutes(n('minutes')), c.pages(n('pages'))),
      l.sgIqamaBody,
      l.sgReadNow,
      null,
    ),
    SuggestionKind.reflectVerses => (
      l.sgReflectTitle,
      l.sgReflectBody(verse(n('surah'), n('ayah'))),
      l.sgReflectAction,
      l.sgReflectRead,
    ),
    SuggestionKind.afterLapse => (
      l.sgLapseTitle,
      l.sgLapseBody(c.pages(n('pages')), c.pagesObl(n('usual'))),
      l.sgStart,
      null,
    ),
    SuggestionKind.weeklySummary => (
      l.sgWeekTitle,
      [
        n('surahs') > 0
            ? l.sgWeekBody(
                c.pages(n('pages')),
                c.daysObl(n('days')),
                l.sgSurahsObl(n('surahs'), c.digits(n('surahs'))),
              )
            : l.sgWeekBodyRead(c.pages(n('pages')), c.daysObl(n('days'))),
        if (n('weakest') > 0) l.sgWeekWeakest(surah(n('weakest'))),
      ].join(' '),
      n('weakest') > 0 ? l.sgWeekAction(surah(n('weakest'))) : l.sgWeekOpen,
      n('weakest') > 0 ? l.sgWeekOpen : null,
    ),
    SuggestionKind.reflectionNotes => (
      l.sgNotesTitle(c.notes(n('notes')), surah(n('surah'))),
      l.sgNotesBody,
      l.sgNotesAction,
      null,
    ),
    SuggestionKind.tafsir => (
      l.sgTafsirTitle,
      l.sgTafsirBody(verse(n('surah'), n('ayah'))),
      l.sgTafsirAction,
      null,
    ),
    SuggestionKind.adhkar => (
      n('evening') == 1 ? l.sgAdhkarEveningTitle : l.sgAdhkarMorningTitle,
      l.sgAdhkarBody,
      l.sgAdhkarAction,
      null,
    ),
    SuggestionKind.discover => switch (DiscoverFeature.values[n('feature')]) {
      DiscoverFeature.tasmee => (
        l.sgDiscTasmeeTitle,
        l.sgDiscTasmeeBody,
        l.sgDiscTasmeeAction,
        null,
      ),
      DiscoverFeature.widget => (
        l.sgDiscWidgetTitle,
        l.sgDiscWidgetBody,
        l.sgDiscWidgetAction,
        null,
      ),
      DiscoverFeature.nightLook => (
        l.sgDiscNightTitle,
        l.sgDiscNightBody,
        l.sgDiscNightAction,
        null,
      ),
      DiscoverFeature.tafsirDownloads => (
        l.sgDiscTafsirTitle,
        l.sgDiscTafsirBody,
        l.sgDiscTafsirAction,
        null,
      ),
      DiscoverFeature.qiblaPlaces => (
        l.sgDiscQiblaTitle,
        l.sgDiscQiblaBody,
        l.sgDiscQiblaAction,
        null,
      ),
      DiscoverFeature.sync => (
        l.sgDiscSyncTitle,
        l.sgDiscSyncBody,
        l.sgDiscSyncAction,
        null,
      ),
    },
  };
  return SuggestionText(
    label: kindLabel(l, s.kind),
    title: title,
    body: body,
    action: action,
    secondary: secondary,
    reasons: [...reasons, l.sgOnDevice],
    icon: kindIcon(s.kind),
  );
}

/// «الأذان»: the exact problem, its words and its one button (the card
/// and the row at the top of «إعدادات الأذان»).
({String title, String body, String action}) adhanProblemText(
  AppLocalizations l,
  AdhanProblem p,
) => switch (p) {
  AdhanProblem.notifications => (
    title: l.sgAdhanNotifTitle,
    body: l.sgAdhanNotifBody,
    action: l.sgAdhanNotifAction,
  ),
  AdhanProblem.exact => (
    title: l.sgAdhanExactTitle,
    body: l.sgAdhanExactBody,
    action: l.sgAdhanExactAction,
  ),
  AdhanProblem.channel => (
    title: l.sgAdhanChannelTitle,
    body: l.sgAdhanChannelBody,
    action: l.sgAdhanChannelAction,
  ),
  AdhanProblem.fullScreen => (
    title: l.sgAdhanFullTitle,
    body: l.sgAdhanFullBody,
    action: l.sgAdhanFullAction,
  ),
  AdhanProblem.audio => (
    title: l.sgAdhanAudioTitle,
    body: l.sgAdhanAudioBody,
    action: l.sgAdhanAudioAction,
  ),
  AdhanProblem.battery => (
    title: l.sgAdhanBatteryTitle,
    body: l.sgAdhanBatteryBody,
    action: l.sgAdhanBatteryAction,
  ),
};
