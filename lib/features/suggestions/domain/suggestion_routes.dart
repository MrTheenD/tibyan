/// Where each suggestion opens: app routes (go_router locations) with their
/// arguments. Built only here, so the routing tests cover every one.
library;

/// The tasmee setup, filled with a verse range (`/tasmee?fs=&fa=&ts=&ta=`).
String tasmeeRoute(int fromSurah, int fromAyah, int toSurah, int toAyah) => Uri(
  path: '/tasmee',
  queryParameters: {
    'fs': '$fromSurah',
    'fa': '$fromAyah',
    'ts': '$toSurah',
    'ta': '$toAyah',
  },
).toString();

/// Two verses side by side, then their tasmee.
String compareRoute(int s1, int a1, int s2, int a2) => Uri(
  path: '/hifz/similar',
  queryParameters: {'a': '$s1:$a1', 'b': '$s2:$a2'},
).toString();

/// The page view at [page] of the edition being read. [visit]: a look at
/// it that leaves the reading position (`jump=1`); the wird's next page is
/// reading by the plan, which moves it.
String pageRoute(int page, {bool visit = false}) =>
    '/mushaf?page=$page&entry=home${visit ? '&jump=1' : ''}';

/// The page view at a verse (outlined), as a visit.
String verseRoute(
  int surah,
  int ayah, {
  bool listen = false,
  bool memorize = false,
}) => Uri(
  path: '/mushaf',
  queryParameters: {
    's': '$surah',
    'a': '$ayah',
    if (listen) 'listen': '1',
    if (memorize) 'memorize': '1',
    'entry': 'home',
    'jump': '1',
  },
).toString();

/// The reflection (study) space on a verse.
String studyRoute(int surah, int ayah) =>
    '/mushaf?s=$surah&a=$ayah&study=1&entry=home&jump=1';

String khatmaRoute(String uuid) => '/khatma?plan=$uuid';
String tafsirRoute(int surah, int ayah) => '/mushaf/tafsir?s=$surah&a=$ayah';
String journalRoute(int surah) => '/khatma/journal?s=$surah';
String adhkarRoute({required bool evening}) =>
    '/adhkar?tab=${evening ? 'evening' : 'morning'}';
const weeklyRoute = '/khatma/reports/weekly';
const suggestionsSettingsRoute = '/settings/suggestions';
String journeyRoute(int surah) => '/journey?s=$surah';
const mushafMapRoute = '/map';
const hifzPlanRoute = '/hifz/plan';
const ramadanRoute = '/ramadan';

/// A suggestion notification's payload: `tibyan://suggest?to=<route>`.
String suggestionNotificationLink(String route) => Uri(
  scheme: 'tibyan',
  host: 'suggest',
  queryParameters: {'to': route},
).toString();

/// The route a suggestion notification opens; null when [link] is not one,
/// or names anything but one of the app's own routes.
String? suggestionLinkTarget(Uri link) {
  if (link.scheme != 'tibyan' || link.host != 'suggest') return null;
  final to = link.queryParameters['to'];
  if (to == null || !to.startsWith('/') || to.startsWith('//')) return null;
  return to;
}
