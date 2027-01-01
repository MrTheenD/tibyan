import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/features/suggestions/domain/journey.dart';
import 'package:tibyan/features/suggestions/domain/mushaf_map.dart';
import 'package:tibyan/features/suggestions/domain/ramadan_plan.dart';
import 'package:tibyan/features/suggestions/domain/signals.dart';

void main() {
  group('surah journey', () {
    SurahJourney j({
      double share = 0,
      int listened = 0,
      int tafsir = 0,
      int notes = 0,
      int memorized = 0,
      int recited = 0,
    }) => buildJourney(
      surah: 67,
      ayahs: 30,
      readSessions: share > 0 ? 3 : 0,
      readShare: share,
      listened: listened,
      tafsirOpened: tafsir,
      notes: notes,
      memorized: memorized,
      recited: recited,
    );

    test('steps are found from the records; the next is the first left', () {
      expect(j().next, JourneyStep.read);
      final some = j(share: 1, listened: 1, tafsir: 2);
      expect(some.next, JourneyStep.tadabbur);
      expect(some.doneCount, 3);
      expect(
        j(share: 1, listened: 1, tafsir: 1, notes: 1, memorized: 29).next,
        JourneyStep.memorize,
      );
      expect(
        j(
          share: 1,
          listened: 1,
          tafsir: 1,
          notes: 1,
          memorized: 30,
          recited: 1,
        ).next,
        isNull,
      );
    });

    test('each step opens its own place', () {
      final x = j();
      expect(x.routeOf(JourneyStep.read), '/mushaf?s=67&a=1&entry=home&jump=1');
      expect(
        x.routeOf(JourneyStep.listen),
        '/mushaf?s=67&a=1&listen=1&entry=home&jump=1',
      );
      expect(x.routeOf(JourneyStep.tafsir), '/mushaf/tafsir?s=67&a=1');
      expect(
        x.routeOf(JourneyStep.tadabbur),
        '/mushaf?s=67&a=1&study=1&entry=home&jump=1',
      );
      expect(
        Uri.parse(x.routeOf(JourneyStep.memorize)).queryParameters,
        containsPair('to', '67:30'),
      );
      expect(x.routeOf(JourneyStep.tasmee), '/tasmee?fs=67&fa=1&ts=67&ta=30');
    });
  });

  group('mushaf map', () {
    // Four verses over three pages.
    final verses = <VerseRef>[
      (surah: 1, ayah: 1),
      (surah: 1, ayah: 2),
      (surah: 2, ayah: 1),
      (surah: 2, ayah: 2),
    ];
    MushafMap build({bool bySurah = false}) => buildMushafMap(
      cellsOfVerse: bySurah
          ? [
              [1],
              [1],
              [2],
              [2],
            ]
          : [
              [1],
              [2],
              [2],
              [3],
            ],
      verses: verses,
      firstCell: 1,
      lastCell: bySurah ? 2 : 4,
      bySurah: bySurah,
      readIds: {1, 2},
      memorizedIds: {3},
      reviewIds: {4},
    );

    test('a cell shows its most pressing state', () {
      final m = build();
      expect(m.cells.map((c) => c.state), [
        CellState.read,
        CellState.memorized,
        CellState.review,
        CellState.unread,
      ]);
      expect(m.read, 3);
    });

    test('a tap opens the page, or the tasmee of a page to review', () {
      final m = build();
      expect(m.routeOf(m.cells[0]), '/mushaf?page=1&entry=home&jump=1');
      expect(m.routeOf(m.cells[2]), '/tasmee?fs=2&fa=2&ts=2&ta=2');
      final s = build(bySurah: true);
      expect(s.routeOf(s.cells[0]), '/mushaf?s=1&a=1&entry=home&jump=1');
    });
  });

  group('Ramadan plan', () {
    // A fake calendar: 1 Ramadan is 1 March, 30 days, then Shawwal.
    ({int month, int day, int year}) h(DateTime d) {
      final diff = d.difference(DateTime(2027, 3, 1)).inDays;
      if (diff < 0) return (month: 8, day: 30 + diff, year: 1448);
      if (diff < 30) return (month: 9, day: diff + 1, year: 1448);
      return (month: 10, day: diff - 29, year: 1448);
    }

    test('two weeks before, from the Hijri engine', () {
      expect(ramadanAhead(DateTime(2027, 2, 10), h), isNull);
      final a = ramadanAhead(DateTime(2027, 2, 15), h)!;
      expect(a.days, 14);
      expect(a.start, DateTime(2027, 3, 1));
      expect(a.year, 1448);
      expect(a.readingDays, ramadanReadingDays);
    });

    test('on 1 Ramadan: the whole month left', () {
      final a = ramadanAhead(DateTime(2027, 3, 1, 15), h)!;
      expect(a.days, 0);
      expect(a.start, DateTime(2027, 3, 1));
      expect(a.readingDays, 30);
    });

    test('mid-Ramadan: spread over the days left', () {
      final a = ramadanAhead(DateTime(2027, 3, 16), h)!;
      expect(a.days, 0);
      expect(a.readingDays, 15);
      final p = buildRamadanPlan(
        khatmas: 1,
        start: a.start,
        daysBefore: a.days,
        hijriYear: a.year,
        readingDays: a.readingDays,
      );
      expect(p.during, isTrue);
      expect(p.pagesPerDay, 41);
      expect(p.readingEnd, DateTime(2027, 3, 30));
    });

    test('three days left still shows; fewer hides', () {
      expect(ramadanAhead(DateTime(2027, 3, 28), h)!.readingDays, 3);
      expect(ramadanAhead(DateTime(2027, 3, 29), h), isNull);
      expect(ramadanAhead(DateTime(2027, 3, 30), h), isNull);
    });

    test('never after Ramadan: Shawwal and later', () {
      expect(ramadanAhead(DateTime(2027, 3, 31), h), isNull);
      expect(ramadanAhead(DateTime(2027, 4, 10), h), isNull);
    });

    test('pages a day from the speed; the last ten for review', () {
      final p = buildRamadanPlan(
        khatmas: 2,
        start: DateTime(2027, 3, 1),
        daysBefore: 14,
        hijriYear: 1448,
        minutesPerPage: 2,
      );
      expect(p.pagesPerDay, 61);
      expect(p.perPrayer, 13);
      expect(p.minutesEach, 26);
      expect(p.readingEnd, DateTime(2027, 3, 20));
      final one = buildRamadanPlan(
        khatmas: 1,
        start: DateTime(2027, 3, 1),
        daysBefore: 14,
        hijriYear: 1448,
      );
      expect(one.pagesPerDay, 31);
      expect(one.minutesPerPage, 2);
    });
  });
}
