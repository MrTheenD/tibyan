import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tibyan/core/router/app_router.dart';
import 'package:tibyan/features/suggestions/domain/engine.dart';
import 'package:tibyan/features/suggestions/domain/signals.dart';
import 'package:tibyan/features/suggestions/domain/suggestion.dart';
import 'package:tibyan/features/suggestions/domain/suggestion_routes.dart';

/// Thursday 10 Dec 2026, 20:00, and a Friday morning for the summary.
final thursday = DateTime(2026, 12, 10, 20);
final friday = DateTime(2026, 12, 11, 10);

const wird = WirdSignal(
  khatmaUuid: 'k1',
  title: 'ختمة',
  fromPage: 240,
  toPage: 249,
  pagesLeft: 6,
  nextPage: 244,
  first: (surah: 12, ayah: 30),
  juz: 12,
);

/// Signals under which every kind is due.
SuggestionSignals all(DateTime now) => SuggestionSignals(
  now: now,
  adhanHealth: const AdhanHealth(exact: false),
  due: [
    DueReview(
      from: (surah: 67, ayah: 1),
      to: (surah: 67, ayah: 30),
      dueAt: now.subtract(const Duration(days: 3)),
    ),
  ],
  confused: [
    ConfusedPair(
      a: (surah: 2, ayah: 48),
      b: (surah: 2, ayah: 123),
      sessions: 3,
      lastAt: now,
    ),
  ],
  wird: wird,
  late: const KhatmaLate(
    khatmaUuid: 'k1',
    title: 't',
    daysLate: 3,
    pagesBehind: 20,
  ),
  adhanAt: now.subtract(const Duration(minutes: 5)),
  adhanPrayer: 'isha',
  latestNote: (verse: (surah: 2, ayah: 286), at: now),
  nearVerse: (surah: 3, ayah: 8),
  lastReadAt: now.subtract(const Duration(days: 4)),
  readingNights: 5,
  week: const WeekSignal(
    pages: 30,
    days: 5,
    surahsRecited: 3,
    weakest: (surah: 36, ayahs: 83),
  ),
  notesOnWirdSurah: 2,
  features: {
    FeatureId.tafsir: FeatureUse(first: now, last: now, uses: 9),
    FeatureId.qibla: FeatureUse(first: now, last: now, uses: 4),
  },
  discover: const DiscoverFacts(
    widgetsSupported: true,
    lightLook: true,
    qiblaPlacesSupported: true,
    readingDays: 9,
    syncSupported: true,
  ),
);

void main() {
  late GoRouter router;
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
    router = container.read(appRouterProvider);
  });
  tearDown(() => container.dispose());

  /// The route [location] resolves to (its full path pattern), failing on
  /// an unknown one.
  String resolve(String location) {
    final m = router.configuration.findMatch(Uri.parse(location));
    expect(m.isError, isFalse, reason: location);
    expect(m.matches, isNotEmpty, reason: location);
    return m.fullPath;
  }

  const engine = SuggestionEngine();
  final candidates = [
    ...engine.candidates(all(thursday)),
    ...engine
        .candidates(all(friday))
        .where((c) => c.kind == SuggestionKind.weeklySummary),
  ];

  test('«معاينة خطة رمضان» opens the Ramadan plan in preview', () {
    expect(resolve('/ramadan?preview=1'), '/ramadan');
  });

  test('every kind has a suggestion under these signals', () {
    expect(
      candidates.map((c) => c.kind).toSet(),
      SuggestionKind.values.toSet(),
    );
  });

  /// What each kind's button must open: the route pattern and arguments.
  final expected = <SuggestionKind, (String, Map<String, String>)>{
    SuggestionKind.memoryReview: (
      '/tasmee',
      {'fs': '67', 'fa': '1', 'ts': '67', 'ta': '30'},
    ),
    SuggestionKind.mutashabihat: ('/hifz/similar', {'a': '2:48', 'b': '2:123'}),
    SuggestionKind.wirdPace: ('/mushaf', {'page': '244'}),
    SuggestionKind.khatmaSchedule: ('/khatma', {'plan': 'k1'}),
    SuggestionKind.adhanIqama: ('/mushaf', {'page': '244'}),
    SuggestionKind.reflectVerses: (
      '/mushaf',
      {'s': '3', 'a': '8', 'study': '1'},
    ),
    SuggestionKind.afterLapse: ('/mushaf', {'page': '244'}),
    SuggestionKind.weeklySummary: (
      '/tasmee',
      {'fs': '36', 'fa': '1', 'ts': '36', 'ta': '83'},
    ),
    SuggestionKind.reflectionNotes: ('/khatma/journal', {'s': '12'}),
    SuggestionKind.tafsir: ('/mushaf/tafsir', {'s': '12', 'a': '30'}),
    SuggestionKind.adhkar: ('/adhkar', {'tab': 'evening'}),
  };

  for (final MapEntry(key: kind, value: (path, args)) in expected.entries) {
    test('${kind.name} opens $path with its arguments', () {
      final c = candidates.firstWhere((c) => c.kind == kind);
      expect(resolve(c.route), path);
      final q = Uri.parse(c.route).queryParameters;
      for (final MapEntry(:key, :value) in args.entries) {
        expect(q[key], value, reason: '${kind.name}: $key');
      }
    });
  }

  test('the weekly summary\'s second button opens the weekly report', () {
    final c = candidates.firstWhere(
      (c) => c.kind == SuggestionKind.weeklySummary,
    );
    expect(resolve(c.secondaryRoute!), '/khatma/reports/weekly');
  });

  test('«اقرأ الآية» opens the page at the same verse, not the study', () {
    final c = candidates.firstWhere(
      (c) => c.kind == SuggestionKind.reflectVerses,
    );
    expect(resolve(c.secondaryRoute!), '/mushaf');
    final q = Uri.parse(c.secondaryRoute!).queryParameters;
    expect(q['s'], '3');
    expect(q['a'], '8');
    expect(q.containsKey('study'), isFalse);
  });

  test('every discovery opens its own place', () {
    final routes = {
      for (final c in candidates.where(
        (c) => c.kind == SuggestionKind.discover,
      ))
        c.subject: c.route,
    };
    expect(routes.keys.toSet(), {
      'tasmee',
      'widget',
      'nightLook',
      'tafsirDownloads',
      'qiblaPlaces',
      'sync',
    });
    expect(resolve(routes['tasmee']!), '/tasmee');
    expect(resolve(routes['widget']!), '/settings/section/:id');
    expect(
      Uri.parse(routes['widget']!).queryParameters['focus'],
      'homeWidgets',
    );
    expect(resolve(routes['nightLook']!), '/settings/section/:id');
    expect(
      Uri.parse(routes['nightLook']!).queryParameters['focus'],
      'lightMode',
    );
    expect(resolve(routes['tafsirDownloads']!), '/downloads');
    expect(resolve(routes['qiblaPlaces']!), '/prayer/qibla/places');
    expect(resolve(routes['sync']!), '/settings/sync');
  });

  test('the bigger features and the settings have their routes', () {
    expect(resolve(journeyRoute(67)), '/journey');
    expect(resolve(mushafMapRoute), '/map');
    expect(resolve(hifzPlanRoute), '/hifz/plan');
    expect(resolve(ramadanRoute), '/ramadan');
    expect(resolve(suggestionsSettingsRoute), '/settings/suggestions');
    expect(resolve(verseRoute(67, 1, listen: true)), '/mushaf');
    expect(resolve(verseRoute(67, 1, memorize: true)), '/mushaf');
  });

  test('a notification link opens its route over home', () {
    final link = suggestionNotificationLink('/hifz/similar?a=2:48&b=2:123');
    expect(
      suggestionLinkTarget(Uri.parse(link)),
      '/hifz/similar?a=2:48&b=2:123',
    );
    // Only the app's own routes: nothing else is opened from a link.
    expect(
      suggestionLinkTarget(Uri.parse('tibyan://suggest?to=https://x.y')),
      isNull,
    );
  });
}
