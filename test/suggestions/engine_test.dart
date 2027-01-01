import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/features/suggestions/domain/engine.dart';
import 'package:tibyan/features/suggestions/domain/signals.dart';
import 'package:tibyan/features/suggestions/domain/suggestion.dart';

/// A Thursday evening, 20:00.
final now = DateTime(2026, 12, 10, 20);

const wird = WirdSignal(
  khatmaUuid: 'k1',
  title: 'ختمة',
  fromPage: 240,
  toPage: 249,
  pagesLeft: 6,
  nextPage: 244,
  first: (surah: 12, ayah: 30),
  juz: 12,
  minutesPerPage: 2,
);

void main() {
  const engine = SuggestionEngine();

  Suggestion? only(SuggestionSignals s, SuggestionKind k) =>
      engine.candidates(s).where((c) => c.kind == k).firstOrNull;

  group('triggers', () {
    test('memory review: a due review unit, then recent mistakes', () {
      final s = SuggestionSignals(
        now: now,
        due: [
          DueReview(
            from: (surah: 67, ayah: 1),
            to: (surah: 67, ayah: 30),
            dueAt: now.subtract(const Duration(days: 9)),
          ),
        ],
      );
      final c = only(s, SuggestionKind.memoryReview)!;
      expect(c.route, '/tasmee?fs=67&fa=1&ts=67&ta=30');
      expect(c.args['days'], 9);
      expect(c.score, closeTo(1, 1e-9));

      final m = SuggestionSignals(
        now: now,
        mistakes: [
          SurahMistakes(
            surah: 36,
            words: 4,
            lastAt: now.subtract(const Duration(days: 2)),
            fromAyah: 10,
            toAyah: 20,
          ),
        ],
      );
      expect(
        only(m, SuggestionKind.memoryReview)!.route,
        '/tasmee?fs=36&fa=10&ts=36&ta=20',
      );
      // A review not due yet and old mistakes: nothing.
      final none = SuggestionSignals(
        now: now,
        due: [
          DueReview(
            from: (surah: 1, ayah: 1),
            to: (surah: 1, ayah: 7),
            dueAt: now.add(const Duration(days: 1)),
          ),
        ],
        mistakes: [
          SurahMistakes(
            surah: 2,
            words: 9,
            lastAt: now.subtract(const Duration(days: 10)),
            fromAyah: 1,
            toAyah: 5,
          ),
        ],
      );
      expect(only(none, SuggestionKind.memoryReview), isNull);
    });

    test('mutashabihat: a pair confused in two sessions or more', () {
      ConfusedPair pair(int n) => ConfusedPair(
        a: (surah: 2, ayah: 48),
        b: (surah: 2, ayah: 123),
        sessions: n,
        lastAt: now,
      );
      expect(
        only(
          SuggestionSignals(now: now, confused: [pair(1)]),
          SuggestionKind.mutashabihat,
        ),
        isNull,
      );
      final c = only(
        SuggestionSignals(now: now, confused: [pair(2)]),
        SuggestionKind.mutashabihat,
      )!;
      expect(c.route, '/hifz/similar?a=2%3A48&b=2%3A123');
    });

    test('wird pace: pages left of today', () {
      final c = only(
        SuggestionSignals(now: now, wird: wird),
        SuggestionKind.wirdPace,
      )!;
      expect(c.route, '/mushaf?page=244&entry=home');
      expect(c.args['minutes'], 12);
      expect(
        only(
          SuggestionSignals(
            now: now,
            wird: const WirdSignal(
              khatmaUuid: 'k',
              title: '',
              fromPage: 1,
              toPage: 2,
              pagesLeft: 0,
              nextPage: 3,
              first: (surah: 1, ayah: 1),
            ),
          ),
          SuggestionKind.wirdPace,
        ),
        isNull,
      );
    });

    test('khatma late: opens that khatma', () {
      final c = only(
        SuggestionSignals(
          now: now,
          late: const KhatmaLate(
            khatmaUuid: 'k9',
            title: 't',
            daysLate: 3,
            pagesBehind: 20,
          ),
        ),
        SuggestionKind.khatmaSchedule,
      )!;
      expect(c.route, '/khatma?plan=k9');
    });

    test('between adhan and iqama: only inside the window', () {
      SuggestionSignals at(int minutes) => SuggestionSignals(
        now: now,
        wird: wird,
        adhanPrayer: 'isha',
        adhanAt: now.subtract(Duration(minutes: minutes)),
      );
      expect(only(at(5), SuggestionKind.adhanIqama)!.args['minutes'], 15);
      expect(only(at(25), SuggestionKind.adhanIqama), isNull);
    });

    test('verses to reflect on: the verse found near the latest note', () {
      final c = only(
        SuggestionSignals(
          now: now,
          latestNote: (verse: (surah: 2, ayah: 286), at: now),
          nearVerse: (surah: 3, ayah: 8),
        ),
        SuggestionKind.reflectVerses,
      )!;
      expect(c.route, '/mushaf?s=3&a=8&study=1&entry=home&jump=1');
    });

    test('after a lapse: three days without reading, half the wird', () {
      final c = only(
        SuggestionSignals(
          now: now,
          wird: wird,
          lastReadAt: now.subtract(const Duration(days: 4)),
        ),
        SuggestionKind.afterLapse,
      )!;
      expect(c.args['pages'], 5);
      expect(c.args['usual'], 10);
      expect(
        only(
          SuggestionSignals(
            now: now,
            wird: wird,
            lastReadAt: now.subtract(const Duration(days: 2)),
          ),
          SuggestionKind.afterLapse,
        ),
        isNull,
      );
    });

    test('weekly summary: Fridays only, to the weakest surah', () {
      const week = WeekSignal(
        pages: 32,
        days: 5,
        surahsRecited: 4,
        weakest: (surah: 36, ayahs: 83),
      );
      expect(
        only(
          SuggestionSignals(now: now, week: week),
          SuggestionKind.weeklySummary,
        ),
        isNull,
      );
      final c = only(
        SuggestionSignals(now: DateTime(2026, 12, 11, 10), week: week),
        SuggestionKind.weeklySummary,
      )!;
      expect(c.route, '/tasmee?fs=36&fa=1&ts=36&ta=83');
      expect(c.secondaryRoute, '/khatma/reports/weekly');
    });

    test('an empty week has no summary («٠ صفحة في ٠ يوم»)', () {
      expect(
        only(
          SuggestionSignals(
            now: DateTime(2026, 12, 25, 20),
            week: const WeekSignal(pages: 0, days: 0, surahsRecited: 0),
          ),
          SuggestionKind.weeklySummary,
        ),
        isNull,
      );
    });

    test('reflection notes on the surah of today\'s wird', () {
      final c = only(
        SuggestionSignals(now: now, wird: wird, notesOnWirdSurah: 4),
        SuggestionKind.reflectionNotes,
      )!;
      expect(c.route, '/khatma/journal?s=12');
    });

    test('tafsir: a reader who opens tafsir, at the wird\'s first verse', () {
      final use = {
        FeatureId.tafsir: FeatureUse(first: now, last: now, uses: 3),
      };
      final c = only(
        SuggestionSignals(now: now, wird: wird, features: use),
        SuggestionKind.tafsir,
      )!;
      expect(c.route, '/mushaf/tafsir?s=12&a=30');
      expect(
        only(SuggestionSignals(now: now, wird: wird), SuggestionKind.tafsir),
        isNull,
      );
    });

    test('adhkar: the evening ones after their usual time', () {
      final c = only(SuggestionSignals(now: now), SuggestionKind.adhkar)!;
      expect(c.route, '/adhkar?tab=evening');
      expect(
        only(
          SuggestionSignals(now: now, eveningAdhkarDone: true),
          SuggestionKind.adhkar,
        ),
        isNull,
      );
      final morning = only(
        SuggestionSignals(now: DateTime(2026, 12, 10, 9)),
        SuggestionKind.adhkar,
      )!;
      expect(morning.route, '/adhkar?tab=morning');
    });

    test('discover: each feature while unused and its condition met', () {
      final s = SuggestionSignals(
        now: now,
        readingNights: 4,
        features: {
          FeatureId.tafsir: FeatureUse(first: now, last: now, uses: 6),
          FeatureId.qibla: FeatureUse(first: now, last: now, uses: 3),
        },
        discover: const DiscoverFacts(
          widgetsSupported: true,
          lightLook: true,
          qiblaPlacesSupported: true,
          readingDays: 5,
          syncSupported: true,
        ),
      );
      final routes = {for (final c in engine.discover(s)) c.subject: c.route};
      expect(routes, {
        'tasmee': '/tasmee',
        'widget': '/settings/section/appearance?focus=homeWidgets',
        'nightLook': '/settings/section/appearance?focus=lightMode',
        'tafsirDownloads': '/downloads?section=tafsir',
        'qiblaPlaces': '/prayer/qibla/places',
        'sync': '/settings/sync',
      });
      final used = SuggestionSignals(
        now: now,
        features: {
          FeatureId.tasmee: FeatureUse(first: now, last: now, uses: 1),
        },
      );
      expect(
        engine.discover(used).map((c) => c.subject),
        isNot(contains('tasmee')),
      );
    });
  });

  group('scoring and learning', () {
    final s = SuggestionSignals(now: now, wird: wird, notesOnWirdSurah: 2);

    test('the highest score first', () {
      final ranked = engine.rank(s, const {});
      expect(ranked.first.kind, SuggestionKind.wirdPace);
      for (var i = 1; i < ranked.length; i++) {
        expect(ranked[i - 1].score >= ranked[i].score, isTrue);
      }
    });

    test('«لاحقًا» hides the key until the snooze ends; it doubles', () {
      expect(snoozeFor(0), const Duration(hours: 24));
      expect(snoozeFor(1), const Duration(hours: 48));
      expect(snoozeFor(5), const Duration(hours: 192));
      final key = engine.rank(s, const {}).first.key;
      final snoozed = engine.rank(s, {
        key: LearnedState(
          snoozeUntil: now.add(const Duration(hours: 1)),
          snoozes: 1,
        ),
      });
      expect(snoozed.map((c) => c.key), isNot(contains(key)));
      final back = engine.rank(s, {
        key: LearnedState(
          snoozeUntil: now.subtract(const Duration(hours: 1)),
          snoozes: 1,
        ),
      });
      expect(back.map((c) => c.key), contains(key));
    });

    test('a kind turned off is never suggested', () {
      final off = engine.rank(s, {
        SuggestionKind.wirdPace.switchKey: const LearnedState(enabled: false),
      });
      expect(off.map((c) => c.kind), isNot(contains(SuggestionKind.wirdPace)));
    });

    test('a discovery shown once never returns', () {
      final d = SuggestionSignals(now: now);
      final key = engine
          .rank(d, const {})
          .firstWhere((c) => c.kind == SuggestionKind.discover)
          .key;
      final after = engine.rank(d, {
        key: LearnedState(seenFeature: true, shownAt: now),
      });
      expect(after.map((c) => c.key), isNot(contains(key)));
    });

    test('shown in the last day weighs less (freshness)', () {
      final c = engine.candidates(s).first;
      final fresh = engine.scoreOf(c, null, now);
      final shown = engine.scoreOf(
        c,
        LearnedState(shownAt: now.subtract(const Duration(hours: 1))),
        now,
      );
      expect(shown, lessThan(fresh));
    });

    test('acted on: quiet for the rest of the day', () {
      final c = engine.candidates(s).first;
      expect(
        engine.scoreOf(
          c,
          LearnedState(actedAt: now.subtract(const Duration(hours: 2))),
          now,
        ),
        0,
      );
    });
  });
}
