import 'dart:math' as math;

import 'signals.dart';
import 'suggestion.dart';
import 'suggestion_routes.dart';

/// What the app learned about one key (a `suggestion_state` row).
class LearnedState {
  const LearnedState({
    this.shownAt,
    this.dismissedAt,
    this.actedAt,
    this.snoozeUntil,
    this.snoozes = 0,
    this.enabled,
    this.seenFeature = false,
  });

  final DateTime? shownAt;
  final DateTime? dismissedAt;
  final DateTime? actedAt;
  final DateTime? snoozeUntil;
  final int snoozes;
  final bool? enabled;
  final bool seenFeature;
}

/// «لاحقًا»: 24 hours the first time, doubling each time after (at most
/// 8 days).
Duration snoozeFor(int previousSnoozes) =>
    Duration(hours: 24 * (1 << math.min(previousSnoozes, 3)));

/// After the button was used, the same key waits this long.
const actedQuiet = Duration(hours: 20);

/// How much each kind matters when several are due.
const importance = <SuggestionKind, double>{
  SuggestionKind.adhanHealth: 1.0,
  SuggestionKind.memoryReview: 1.0,
  SuggestionKind.mutashabihat: 0.9,
  SuggestionKind.adhanIqama: 0.95,
  SuggestionKind.khatmaSchedule: 0.85,
  SuggestionKind.wirdPace: 0.8,
  SuggestionKind.afterLapse: 0.9,
  SuggestionKind.adhkar: 0.75,
  SuggestionKind.weeklySummary: 0.7,
  SuggestionKind.reflectVerses: 0.6,
  SuggestionKind.reflectionNotes: 0.55,
  SuggestionKind.tafsir: 0.5,
  SuggestionKind.discover: 0.4,
};

/// The on-device engine: every kind's trigger, scored by urgency ×
/// importance × freshness, minus repetition. Nothing here leaves the
/// device, and no text is made: only kinds, numbers and verse refs.
class SuggestionEngine {
  const SuggestionEngine();

  /// Every suggestion due now, best first, with disabled kinds, snoozed
  /// keys and used-up discoveries left out.
  List<Suggestion> rank(
    SuggestionSignals s,
    Map<String, LearnedState> learned,
  ) {
    final out = <Suggestion>[];
    // «الأذان»: above every score, never switched off, never snoozed away.
    final adhan = adhanHealth(s);
    if (adhan != null) out.add(adhan.withScore(adhanHealthScore));
    for (final c in candidates(s)) {
      if (c.kind == SuggestionKind.adhanHealth) continue;
      if (learned[c.kind.switchKey]?.enabled == false) continue;
      final st = learned[c.key];
      final score = scoreOf(c, st, s.now);
      if (score <= 0) continue;
      out.add(c.withScore(score));
    }
    out.sort((a, b) => b.score.compareTo(a.score));
    return out;
  }

  /// Higher than any scored kind can reach.
  static const adhanHealthScore = 10.0;

  Suggestion? adhanHealth(SuggestionSignals s) {
    final p = s.adhanHealth?.blocking;
    if (p == null) return null;
    return Suggestion(
      kind: SuggestionKind.adhanHealth,
      subject: p.name,
      route: '',
      score: adhanHealthScore,
      args: {'problem': p.name},
      reasons: const [SuggestionReason(ReasonId.adhanBlocked)],
    );
  }

  /// The final score of [c] given what was learned about its key; 0 hides.
  double scoreOf(Suggestion c, LearnedState? st, DateTime now) {
    if (st != null) {
      final until = st.snoozeUntil;
      if (until != null && until.isAfter(now)) return 0;
      if (c.kind == SuggestionKind.discover &&
          (st.seenFeature || st.dismissedAt != null || st.actedAt != null)) {
        return 0;
      }
      final acted = st.actedAt;
      if (acted != null && now.difference(acted) < actedQuiet) return 0;
    }
    // Freshness: shown in the last day weighs less, so the card turns.
    var fresh = 1.0;
    final shown = st?.shownAt;
    if (shown != null) {
      final h = now.difference(shown).inHours;
      if (h < 24) fresh = 0.6 + 0.4 * (h / 24);
    }
    final repeat = 0.1 * (st?.snoozes ?? 0);
    return math.max(0, c.score * (importance[c.kind] ?? 0.5) * fresh - repeat);
  }

  /// Each kind's trigger. [Suggestion.score] here is the urgency (0…1).
  List<Suggestion> candidates(SuggestionSignals s) => [
    ?adhanHealth(s),
    ?memoryReview(s),
    ?mutashabihat(s),
    ?wirdPace(s),
    ?khatmaSchedule(s),
    ?adhanIqama(s),
    ?reflectVerses(s),
    ?afterLapse(s),
    ?weeklySummary(s),
    ?reflectionNotes(s),
    ?tafsir(s),
    ?adhkar(s),
    ...discover(s),
  ];

  Suggestion? memoryReview(SuggestionSignals s) {
    final due = s.due.where((d) => !d.dueAt.isAfter(s.now)).toList()
      ..sort((a, b) => a.dueAt.compareTo(b.dueAt));
    if (due.isNotEmpty) {
      final d = due.first;
      final days = s.now.difference(d.dueAt).inDays;
      return Suggestion(
        kind: SuggestionKind.memoryReview,
        subject: '${d.from.surah}:${d.from.ayah}-${d.to.surah}:${d.to.ayah}',
        route: tasmeeRoute(d.from.surah, d.from.ayah, d.to.surah, d.to.ayah),
        score: math.min(1, 0.6 + days / 10),
        args: {'surah': d.from.surah, 'days': days},
        reasons: [
          SuggestionReason(ReasonId.srsDue, {'days': days}),
        ],
      );
    }
    final recent =
        s.mistakes
            .where(
              (m) => m.words >= 3 && s.now.difference(m.lastAt).inDays <= 7,
            )
            .toList()
          ..sort((a, b) => b.words.compareTo(a.words));
    if (recent.isEmpty) return null;
    final m = recent.first;
    return Suggestion(
      kind: SuggestionKind.memoryReview,
      subject: 'surah:${m.surah}',
      route: tasmeeRoute(m.surah, m.fromAyah, m.surah, m.toAyah),
      score: math.min(1, 0.5 + m.words / 20),
      args: {'surah': m.surah, 'words': m.words},
      reasons: [
        SuggestionReason(ReasonId.recentMistakes, {
          'surah': m.surah,
          'words': m.words,
        }),
      ],
    );
  }

  Suggestion? mutashabihat(SuggestionSignals s) {
    final pairs = s.confused.where((p) => p.sessions >= 2).toList()
      ..sort((a, b) => b.sessions.compareTo(a.sessions));
    if (pairs.isEmpty) return null;
    final p = pairs.first;
    return Suggestion(
      kind: SuggestionKind.mutashabihat,
      subject: '${p.a.surah}:${p.a.ayah}|${p.b.surah}:${p.b.ayah}',
      route: compareRoute(p.a.surah, p.a.ayah, p.b.surah, p.b.ayah),
      score: math.min(1, 0.5 + p.sessions / 6),
      args: {
        'surahA': p.a.surah,
        'ayahA': p.a.ayah,
        'surahB': p.b.surah,
        'ayahB': p.b.ayah,
        'sessions': p.sessions,
      },
      reasons: [
        SuggestionReason(ReasonId.confusedTwice, {'sessions': p.sessions}),
      ],
    );
  }

  Suggestion? wirdPace(SuggestionSignals s) {
    final w = s.wird;
    if (w == null || w.pagesLeft <= 0) return null;
    final minutes = ((w.minutesPerPage ?? 2) * w.pagesLeft).ceil();
    // More pressing as the day goes on.
    final hour = s.now.hour;
    return Suggestion(
      kind: SuggestionKind.wirdPace,
      subject: '${w.khatmaUuid}:${_day(s.now)}',
      route: pageRoute(w.nextPage),
      score: math.min(1, 0.4 + hour / 40),
      args: {'pages': w.pagesLeft, 'juz': w.juz ?? 0, 'minutes': minutes},
      reasons: [
        SuggestionReason(ReasonId.wirdLeft, {
          'pages': w.pagesLeft,
          'minutes': minutes,
        }),
      ],
    );
  }

  Suggestion? khatmaSchedule(SuggestionSignals s) {
    final l = s.late;
    if (l == null || l.daysLate <= 0) return null;
    return Suggestion(
      kind: SuggestionKind.khatmaSchedule,
      subject: l.khatmaUuid,
      route: khatmaRoute(l.khatmaUuid),
      score: math.min(1, 0.4 + l.daysLate / 10),
      args: {'days': l.daysLate, 'pages': l.pagesBehind},
      reasons: [
        SuggestionReason(ReasonId.khatmaLate, {'days': l.daysLate}),
      ],
    );
  }

  /// Within [iqamaWindow] after an adhan, with a wird to read.
  Suggestion? adhanIqama(SuggestionSignals s) {
    final at = s.adhanAt;
    final w = s.wird;
    if (at == null || w == null || w.pagesLeft <= 0) return null;
    final since = s.now.difference(at);
    final window = s.iqamaMinutes == null
        ? iqamaWindow
        : Duration(minutes: s.iqamaMinutes!);
    if (since.isNegative || since >= window) return null;
    final left = (window - since).inMinutes;
    if (left <= 0) return null;
    final pages = math.max(1, math.min(w.pagesLeft, left ~/ 4));
    return Suggestion(
      kind: SuggestionKind.adhanIqama,
      subject: '${s.adhanPrayer ?? ''}:${_day(s.now)}',
      route: pageRoute(w.nextPage),
      score: 1,
      args: {'minutes': left, 'pages': pages},
      reasons: [
        SuggestionReason(ReasonId.afterAdhan, {'prayer': s.adhanPrayer ?? ''}),
      ],
    );
  }

  Suggestion? reflectVerses(SuggestionSignals s) {
    final note = s.latestNote;
    final near = s.nearVerse;
    if (note == null || near == null) return null;
    return Suggestion(
      kind: SuggestionKind.reflectVerses,
      subject: '${near.surah}:${near.ayah}',
      route: studyRoute(near.surah, near.ayah),
      // «اقرأ الآية»: the page at the verse, shaded.
      secondaryRoute: verseRoute(near.surah, near.ayah),
      score: 0.6,
      args: {'surah': near.surah, 'ayah': near.ayah},
      reasons: [
        SuggestionReason(ReasonId.latestNote, {
          'surah': note.verse.surah,
          'ayah': note.verse.ayah,
        }),
        const SuggestionReason(ReasonId.meaningSearch),
      ],
    );
  }

  /// No reading for three days or more: a lighter wird for two days.
  Suggestion? afterLapse(SuggestionSignals s) {
    final last = s.lastReadAt;
    final w = s.wird;
    if (last == null || w == null) return null;
    final days = s.now.difference(last).inDays;
    if (days < 3) return null;
    final usual = math.max(1, w.toPage - w.fromPage + 1);
    final light = math.max(1, (usual / 2).ceil());
    return Suggestion(
      kind: SuggestionKind.afterLapse,
      subject: '${w.khatmaUuid}:${_day(last)}',
      route: pageRoute(w.nextPage),
      score: math.min(1, 0.6 + days / 14),
      args: {'pages': light, 'usual': usual, 'days': days},
      reasons: [
        SuggestionReason(ReasonId.noReading, {'days': days}),
      ],
    );
  }

  Suggestion? weeklySummary(SuggestionSignals s) {
    final w = s.week;
    if (s.now.weekday != DateTime.friday || w == null) return null;
    // Nothing read or recited: no summary (after a lapse, its own card).
    if (w.days == 0 && w.surahsRecited == 0) return null;
    final weak = w.weakest;
    return Suggestion(
      kind: SuggestionKind.weeklySummary,
      subject: _day(s.now),
      route: weak == null
          ? weeklyRoute
          : tasmeeRoute(weak.surah, 1, weak.surah, weak.ayahs),
      secondaryRoute: weeklyRoute,
      score: 0.8,
      args: {
        'pages': w.pages,
        'days': w.days,
        'surahs': w.surahsRecited,
        'weakest': weak?.surah ?? 0,
      },
      reasons: const [SuggestionReason(ReasonId.friday)],
    );
  }

  Suggestion? reflectionNotes(SuggestionSignals s) {
    final w = s.wird;
    if (w == null || s.notesOnWirdSurah <= 0) return null;
    return Suggestion(
      kind: SuggestionKind.reflectionNotes,
      subject: '${w.first.surah}:${_day(s.now)}',
      route: journalRoute(w.first.surah),
      score: 0.6,
      args: {'surah': w.first.surah, 'notes': s.notesOnWirdSurah},
      reasons: [
        SuggestionReason(ReasonId.notesOnSurah, {
          'surah': w.first.surah,
          'notes': s.notesOnWirdSurah,
        }),
      ],
    );
  }

  Suggestion? tafsir(SuggestionSignals s) {
    final w = s.wird;
    final use = s.feature(FeatureId.tafsir);
    if (w == null || w.pagesLeft <= 0 || use == null || use.uses < 3) {
      return null;
    }
    return Suggestion(
      kind: SuggestionKind.tafsir,
      subject: '${w.first.surah}:${w.first.ayah}',
      route: tafsirRoute(w.first.surah, w.first.ayah),
      score: 0.5,
      args: {'surah': w.first.surah, 'ayah': w.first.ayah},
      reasons: [
        SuggestionReason(ReasonId.usualTafsir, {'uses': use.uses}),
      ],
    );
  }

  /// The usual time of the morning or evening adhkar has passed, not read.
  Suggestion? adhkar(SuggestionSignals s) {
    final minute = s.now.hour * 60 + s.now.minute;
    int usual(String id, int fallback) {
      final f = s.feature(id);
      return f == null ? fallback : f.last.hour * 60 + f.last.minute;
    }

    final morning = usual(FeatureId.adhkarMorning, 7 * 60);
    final evening = usual(FeatureId.adhkarEvening, 17 * 60);
    bool due(int at, int end) => minute >= at + 30 && minute < end;
    final evening_ = !s.eveningAdhkarDone && due(evening, 23 * 60);
    final morning_ = !s.morningAdhkarDone && due(morning, 12 * 60);
    if (!evening_ && !morning_) return null;
    return Suggestion(
      kind: SuggestionKind.adhkar,
      subject: '${evening_ ? 'evening' : 'morning'}:${_day(s.now)}',
      route: adhkarRoute(evening: evening_),
      score: 0.8,
      args: {'evening': evening_ ? 1 : 0},
      reasons: [
        SuggestionReason(ReasonId.adhkarTime, {'evening': evening_ ? 1 : 0}),
      ],
    );
  }

  List<Suggestion> discover(SuggestionSignals s) {
    final f = s.discover;
    final out = <Suggestion>[];
    void add(DiscoverFeature d, String route, bool when) {
      if (!when || s.used(FeatureId.of(d))) return;
      out.add(
        Suggestion(
          kind: SuggestionKind.discover,
          subject: d.name,
          route: route,
          score: 0.5,
          args: {'feature': d.index},
          reasons: const [SuggestionReason(ReasonId.featureUnused)],
        ),
      );
    }

    add(DiscoverFeature.tasmee, '/tasmee', f.recitations == 0);
    add(
      DiscoverFeature.widget,
      '/settings/section/appearance?focus=homeWidgets',
      f.widgetsSupported && f.readingDays >= 3,
    );
    add(
      DiscoverFeature.nightLook,
      '/settings/section/appearance?focus=lightMode',
      f.lightLook && s.readingNights >= 3,
    );
    add(
      DiscoverFeature.tafsirDownloads,
      '/downloads?section=tafsir',
      f.tafsirPacks == 0 && (s.feature(FeatureId.tafsir)?.uses ?? 0) >= 5,
    );
    add(
      DiscoverFeature.qiblaPlaces,
      '/prayer/qibla/places',
      f.qiblaPlacesSupported &&
          f.qiblaPlaces == 0 &&
          (s.feature(FeatureId.qibla)?.uses ?? 0) >= 3,
    );
    add(DiscoverFeature.sync, '/settings/sync', f.syncSupported);
    return out;
  }
}

/// How long after an adhan «بين الأذان والإقامة» lasts.
/// Without the reader's own iqama delay.
const iqamaWindow = Duration(minutes: 20);

String _day(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
