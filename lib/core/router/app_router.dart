import '../../features/group_khatma/presentation/group_khatma_list_screen.dart';
import '../../features/group_khatma/presentation/group_khatma_screen.dart';

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/assistant/assistant_screen.dart';
import '../../features/assistant/help_topics.dart';
import '../../features/settings/report/report_screen.dart';
import '../../features/assistant/tajweed_marks_screen.dart';
import '../../features/hifz/presentation/hifz_map_screen.dart';
import '../../features/khatm_dua/khatm_dua.dart';
import '../../features/khatma/domain/khatmah.dart' show EntryPoint, enumNamed;
import '../../features/hifz/presentation/hifz_screen.dart';
import '../../features/hifz/presentation/progress_tabs.dart'
    show RecitationSessionScreen;
import '../../features/audio/audio_downloads_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/prayer/domain/prayer_settings.dart' show PrayerKind;
import '../../features/prayer/presentation/adhan_library_screen.dart';
import '../../features/prayer/presentation/salawat_reciter_tile.dart'
    show AdhkarLibraryScreen;
import '../../features/prayer/presentation/salawat_reminder_screen.dart';
import '../../features/prayer/presentation/adhan_screen.dart';
import '../../features/prayer/presentation/hijri_calendar_screen.dart';
import '../../features/prayer/presentation/prayer_settings_screen.dart';
import '../../features/prayer/presentation/prayer_times_screen.dart';
import '../../features/adhkar/data/adhkar_data.dart' show AdhkarTime;
import '../../features/adhkar/presentation/adhkar_screen.dart';
import '../../features/adhkar/presentation/adhkar_settings_screen.dart';
import '../../features/prayer/presentation/prayer_tracker_screen.dart';
import '../../features/prayer/presentation/qibla_places_screen.dart';
import '../../features/prayer/presentation/qibla_screen.dart';
import '../../features/search/search_screen.dart';
import '../../features/khatma/presentation/journal_screen.dart';
import '../../features/khatma/presentation/khatma_screen.dart';
import '../../features/khatma/presentation/new_khatma_screen.dart';
import '../../features/khatma/presentation/reports_screen.dart';
import '../../features/khatma/presentation/weekly_report_screen.dart';
import '../../features/mushaf/presentation/about_mushaf_screen.dart';
import '../../features/mushaf/presentation/downloads_center_screen.dart';
import '../../features/mushaf/presentation/download_screen.dart';
import '../../features/mushaf/presentation/fawasil_screen.dart';
import '../../features/mushaf/presentation/index_screen.dart';
import '../../features/mushaf/presentation/index_transition.dart';
import '../../features/mushaf/data/tajweed.dart';
import '../../features/mushaf/presentation/continue_snapshot.dart';
import '../../features/mushaf/presentation/mushaf_screen.dart';
import '../../features/mushaf/presentation/navigation.dart'
    show MushafVerseAction;
import '../../features/mushaf/presentation/verse_tajweed.dart';
import '../../features/onboarding/onboarding_edition_screen.dart';
import '../../features/onboarding/onboarding_frame.dart';
import '../../features/onboarding/onboarding_language_screen.dart';
import '../../features/onboarding/onboarding_page_screen.dart';
import '../../features/onboarding/onboarding_page_turn_screen.dart';
import '../../features/onboarding/onboarding_prayer_screen.dart';
import '../../features/onboarding/onboarding_adhkar_screen.dart';
import '../../features/onboarding/onboarding_reciter_screen.dart';
import '../../features/onboarding/onboarding_style_screen.dart';
import '../../features/onboarding/onboarding_tasmee_screen.dart';
import '../../features/settings/settings_catalog.dart';
import '../../features/settings/settings_section_screen.dart';
import '../../features/settings/player_settings_screen.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/tafsir/tafsir_screen.dart';
import '../../features/tasbih/presentation/tasbih_log_screen.dart';
import '../../features/tasbih/presentation/tasbih_screen.dart';
import '../../features/reading/continuous_screen.dart';
import '../../features/reading/one_verse_screen.dart';
import '../../features/tasmee/domain/recitation_range.dart' show VerseRange;
import '../../features/tasmee/domain/tasmee_session_request.dart';
import '../../features/tasmee/presentation/tasmee_session_screen.dart';
import '../../features/tasmee/presentation/tasmee_settings_screen.dart';
import '../../features/tasmee/presentation/tasmee_setup_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/settings/storage_screen.dart';
import '../../features/sync/sync_screen.dart';
import '../../features/suggestions/presentation/compare_verses_screen.dart';
import '../../features/suggestions/presentation/hifz_plan_screen.dart';
import '../../features/suggestions/presentation/journey_screen.dart';
import '../../features/suggestions/presentation/mushaf_map_screen.dart';
import '../../features/suggestions/presentation/ramadan_plan_screen.dart';
import '../../features/suggestions/presentation/suggestions_settings_screen.dart';
import '../settings/app_settings.dart';
import '../ui/look_kit.dart';
import '../settings/settings_controller.dart';
import 'app_back_scope.dart';
import 'cover_observer.dart';
import 'keyboard_dismiss.dart';

final appRouterReadyProvider = Provider<Completer<void>>(
  (ref) => Completer<void>(),
);

/// Set when the app is opened for a link, a shortcut, a notification or a
/// widget: the splash then hands over at once instead of playing, and the
/// target follows.
final launchTargetProvider = Provider<ValueNotifier<bool>>((ref) {
  final v = ValueNotifier(false);
  ref.onDispose(v.dispose);
  return v;
});

/// When a link, a notification or a widget last opened the app or came to
/// it: set as it arrives, before its own screen is known. What home would
/// offer by itself («what's new») gives way to it.
final linkArrivedProvider = Provider<ValueNotifier<DateTime?>>((ref) {
  final v = ValueNotifier<DateTime?>(null);
  ref.onDispose(v.dispose);
  return v;
});

/// Whether the adhan scene is already the top screen: a test adhan is
/// opened both by its native full-screen alert and by the app itself, and
/// must not stack twice.
bool adhanSceneOnTop(GoRouter router) =>
    router.routerDelegate.currentConfiguration.uri.path == '/prayer/adhan';

/// Opens [location] from outside the app's own navigation (a
/// notification, the full-screen adhan, a widget tap, a link or a
/// shortcut): always on top of home, so the screen has a back button and
/// back returns to home instead of closing the app.
Future<void> openOverHome(GoRouter router, String location) async {
  // A cold start hands the same link over twice (the launch intent and
  // the link stream): it opens once, so one back press goes home.
  final now = DateTime.now();
  final last = _lastOverHome;
  if (last != null &&
      last.location == location &&
      now.difference(last.at) < const Duration(seconds: 3)) {
    return;
  }
  _lastOverHome = (location: location, at: now);
  final path = Uri.parse(location).path;
  if (path == '/' || path.isEmpty) return router.go('/');
  router.go('/');
  // The push builds on the stack the go above leaves, once it is in place.
  await WidgetsBinding.instance.endOfFrame;
  unawaited(router.push(location));
}

({String location, DateTime at})? _lastOverHome;

void markAppRouterReady(Completer<void> ready) {
  if (!ready.isCompleted) ready.complete();
}

/// The measuring harness's switch back to a page view keyed by its whole
/// address (built anew on every jump), to time both in one run.
@visibleForTesting
bool debugMushafKeyedByUri = false;

/// The page view's identity: what it opens with besides its page (a hifz
/// test, listening, memorization, and the verse those start at); not the
/// page, the verse a jump outlines, the visit counter, where it was opened
/// from, nor a child route's own parameters (the index's tab). A jump to another page from the
/// index or the home screen, while the page view is there, keeps it and
/// turns its pager to the page instead of building it all again; any other
/// change (a hifz test, listening, memorization) opens
/// it anew.
@visibleForTesting
String mushafSessionOf(Uri uri) {
  if (debugMushafKeyedByUri) return uri.toString();
  const modes = ['hifz', 'listen', 'memorize', 'study'];
  final starts = modes.any(uri.queryParameters.containsKey);
  final q = {
    for (final e in uri.queryParameters.entries)
      if (const {'from', 'to', ...modes}.contains(e.key) ||
          starts && const {'s', 'a'}.contains(e.key))
        e.key: e.value,
  };
  return Uri(path: '/mushaf', queryParameters: q.isEmpty ? null : q).toString();
}

bool _on(GoRouterState s, String key) => s.uri.queryParameters[key] == '1';

int? _int(GoRouterState s, String key) =>
    int.tryParse(s.uri.queryParameters[key] ?? '');

/// `fs`, `fa`, `ts`, `ta`: a verse range, when all four are there.
VerseRange? _verseRange(GoRouterState s) {
  final fs = _int(s, 'fs'), fa = _int(s, 'fa');
  final ts = _int(s, 'ts'), ta = _int(s, 'ta');
  if (fs == null || fa == null || ts == null || ta == null) return null;
  return VerseRange(fromSurah: fs, fromAyah: fa, toSurah: ts, toAyah: ta);
}

/// The pattern of the screen on top (`/surah/:id`), without its values.
String openScreenPattern(RouteMatchList open) => switch (open.lastOrNull) {
  final ImperativeRouteMatch pushed => pushed.matches.fullPath,
  _ => open.fullPath,
};

final appRouterProvider = Provider<GoRouter>(
  (ref) => GoRouter(
    initialLocation: '/splash',
    // A screen left or returned to never keeps the keyboard up.
    observers: [KeyboardDismissObserver(), coverObserver],
    // First launch: eight short steps, from the language to the recitation
    // model (prayer times just before it). A reader who has been through them never sees them again.
    redirect: (context, state) {
      final done = ref.read(settingsProvider).onboardingDone;
      final at = state.matchedLocation;
      if (at == '/splash') return null;
      final inOnboarding = at.startsWith('/onboarding');
      if (done) return inOnboarding ? '/' : null;
      // «Download all» is offered on the edition step, and the model's
      // source is credited in About › Sources.
      final allowed = at == '/downloads' || at == '/mushaf/about';
      if (!inOnboarding && !allowed) {
        return OnboardingStep.values.first.location;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/downloads',
        // `?section=adhan` opens that section directly.
        builder: (context, state) => AppBackScope(
          child: LookTheme(
            child: DownloadsCenterScreen(
              section: DownloadsCenterScreen.sectionNamed(
                state.uri.queryParameters['section'],
              ),
            ),
          ),
        ),
      ),
      GoRoute(
        path: '/splash',
        builder: (context, state) => const LookTheme(child: SplashScreen()),
      ),
      GoRoute(
        path: '/tasmee',
        // `?fs=&fa=&ts=&ta=`: opens on that verse range (suggestions).
        builder: (context, state) => AppBackScope(
          child: LookTheme(
            child: TasmeeSetupScreen(initial: _verseRange(state)),
          ),
        ),
        routes: [
          GoRoute(
            path: 'session',
            builder: (context, state) {
              final request = state.extra;
              return request is TasmeeSessionRequest
                  ? TasmeeSessionScreen(request: request)
                  : const TasmeeSetupScreen();
            },
          ),
        ],
      ),
      for (final (step, screen) in const [
        (OnboardingStep.language, OnboardingLanguageScreen()),
        (OnboardingStep.style, OnboardingStyleScreen()),
        (OnboardingStep.page, OnboardingPageScreen()),
        (OnboardingStep.pageTurn, OnboardingPageTurnScreen()),
        (OnboardingStep.edition, OnboardingEditionScreen()),
        (OnboardingStep.reciter, OnboardingReciterScreen()),
        (OnboardingStep.prayer, OnboardingPrayerScreen()),
        (OnboardingStep.adhkar, OnboardingAdhkarScreen()),
        (OnboardingStep.tasmee, OnboardingTasmeeScreen()),
      ])
        GoRoute(
          path: step.location,
          builder: (context, state) => LookTheme(child: screen),
        ),
      GoRoute(
        path: '/',
        // The page «متابعة القراءة» opens is prepared while home is idle.
        builder: (context, state) => const ContinuePrewarm(child: HomeScreen()),
        routes: [
          GoRoute(
            path: 'search',
            builder: (context, state) => const LookTheme(child: SearchScreen()),
          ),
          GoRoute(
            path: 'settings',
            redirect: (_, state) => switch (state.uri.queryParameters['card']) {
              'adhan' => SettingsSection.adhan.location,
              'adhkar' => SettingsSection.adhkar.location,
              _ => null,
            },
            builder: (context, state) => const SettingsScreen(),
            routes: [
              GoRoute(
                path: 'adhan',
                builder: (_, _) =>
                    const LookTheme(child: PrayerSettingsScreen()),
              ),
              GoRoute(
                path: 'adhkar',
                builder: (_, _) =>
                    const LookTheme(child: AdhkarSettingsScreen()),
              ),
              // Each tile of the settings grid; `focus=` scrolls to one
              // setting and lights it (from the settings search).
              GoRoute(
                path: 'section/:id',
                builder: (context, state) => LookTheme(
                  child: SettingsSectionScreen(
                    section:
                        SettingsSection.values
                            .asNameMap()[state.pathParameters['id']] ??
                        SettingsSection.appearance,
                    focus: state.uri.queryParameters['focus'],
                  ),
                ),
              ),
              // The old «شكل المصحف» screen now lives in the mushaf tile.
              GoRoute(
                path: 'appearance',
                redirect: (context, state) => '/settings/section/mushaf',
              ),
              GoRoute(
                path: 'report',
                builder: (context, state) =>
                    const LookTheme(child: ReportScreen()),
              ),
              GoRoute(
                path: 'storage',
                builder: (context, state) =>
                    const LookTheme(child: StorageScreen()),
              ),
              GoRoute(
                path: 'sync',
                builder: (context, state) =>
                    const LookTheme(child: SyncScreen()),
              ),
              GoRoute(
                path: 'player',
                builder: (context, state) =>
                    const LookTheme(child: PlayerSettingsScreen()),
              ),
              GoRoute(
                path: 'tasmee',
                builder: (context, state) =>
                    const LookTheme(child: TasmeeSettingsScreen()),
              ),
              // «الاقتراحات»: the card, the notification and the kinds.
              GoRoute(
                path: 'suggestions',
                builder: (context, state) =>
                    const LookTheme(child: SuggestionsSettingsScreen()),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/hifz',
        builder: (context, state) => AppBackScope(
          child: LookTheme(
            child: HifzScreen(
              tab:
                  HifzTab.values
                      .asNameMap()[state.uri.queryParameters['tab']] ??
                  HifzTab.today,
            ),
          ),
        ),
        routes: [
          GoRoute(
            path: 'map',
            builder: (context, state) =>
                const LookTheme(child: HifzMapScreen()),
          ),
          // «خطة الحفظ»: the adaptive new amount, review first.
          GoRoute(
            path: 'plan',
            builder: (context, state) =>
                const LookTheme(child: HifzPlanScreen()),
          ),
          // «المتشابهات»: two verses side by side (`?a=2:48&b=2:123`).
          GoRoute(
            path: 'similar',
            builder: (context, state) {
              final a = CompareVersesScreen.parse(
                state.uri.queryParameters['a'],
              );
              final b = CompareVersesScreen.parse(
                state.uri.queryParameters['b'],
              );
              return LookTheme(
                child: a == null || b == null
                    ? const HifzMapScreen()
                    : CompareVersesScreen(a: a, b: b),
              );
            },
          ),
          GoRoute(
            path: 'session/:uuid',
            builder: (context, state) => LookTheme(
              child: RecitationSessionScreen(
                uuid: state.pathParameters['uuid']!,
              ),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/khatma',
        builder: (context, state) => AppBackScope(
          child: LookTheme(
            child: KhatmaScreen(
              selectedPlanId: state.uri.queryParameters['plan'],
            ),
          ),
        ),
        routes: [
          GoRoute(
            path: 'new',
            builder: (context, state) =>
                const LookTheme(child: NewKhatmaScreen()),
          ),
          GoRoute(
            path: 'reports',
            builder: (context, state) =>
                const LookTheme(child: ReportsScreen()),
            routes: [
              GoRoute(
                path: 'weekly',
                builder: (context, state) =>
                    const LookTheme(child: WeeklyReportScreen()),
              ),
            ],
          ),
          GoRoute(
            path: 'journal',
            // `?s=`: only the notes on that surah.
            builder: (context, state) =>
                LookTheme(child: JournalScreen(surah: _int(state, 's'))),
          ),
          GoRoute(
            path: 'group',
            builder: (context, state) =>
                const LookTheme(child: GroupKhatmaListScreen()),
            routes: [
              GoRoute(
                path: ':id',
                builder: (context, state) => LookTheme(
                  child: GroupKhatmaScreen(id: state.pathParameters['id']!),
                ),
              ),
            ],
          ),
        ],
      ),
      // «مواقيت الصلاة», its settings, the adhan library, and the
      // full-screen adhan an alert opens.
      // «الأذكار»: the morning and evening adhkar and their settings.
      GoRoute(
        path: adhkarLocation,
        builder: (context, state) => AppBackScope(
          child: LookTheme(
            child: AdhkarScreen(
              initial: state.uri.queryParameters['tab'] == 'evening'
                  ? AdhkarTime.evening
                  : AdhkarTime.morning,
            ),
          ),
        ),
        routes: [
          GoRoute(
            path: 'settings',
            builder: (context, state) =>
                const LookTheme(child: AdhkarSettingsScreen()),
          ),
          GoRoute(
            path: 'khatm-dua',
            builder: (context, state) =>
                const LookTheme(child: KhatmDuaScreen()),
          ),
        ],
      ),
      GoRoute(
        path: prayerTimesLocation,
        builder: (context, state) =>
            AppBackScope(child: LookTheme(child: PrayerTimesScreen())),
        routes: [
          GoRoute(
            path: 'settings',
            builder: (context, state) =>
                const LookTheme(child: PrayerSettingsScreen()),
          ),
          GoRoute(
            path: 'qibla',
            // `?capture=<room>`: the camera opens to take that room's photo.
            builder: (context, state) => LookTheme(
              child: QiblaScreen(
                captureFor: state.uri.queryParameters['capture'],
              ),
            ),
            routes: [
              // «أماكني»: opened only from the qibla screen's card.
              GoRoute(
                path: 'places',
                builder: (context, state) =>
                    const LookTheme(child: QiblaPlacesScreen()),
              ),
            ],
          ),
          GoRoute(
            path: 'tracker',
            builder: (context, state) => LookTheme(
              child: PrayerTrackerScreen(
                mark: PrayerKind.values
                    .where((p) => p.name == state.uri.queryParameters['mark'])
                    .firstOrNull,
              ),
            ),
          ),
          GoRoute(
            path: 'hijri',
            builder: (context, state) =>
                const LookTheme(child: HijriCalendarScreen()),
          ),
          GoRoute(
            path: 'library',
            builder: (context, state) =>
                const LookTheme(child: AdhanLibraryScreen()),
          ),
          GoRoute(
            path: 'adhkar-library',
            builder: (context, state) =>
                const LookTheme(child: AdhkarLibraryScreen()),
          ),
          GoRoute(
            path: 'salawat',
            builder: (context, state) =>
                const LookTheme(child: SalawatReminderScreen()),
          ),
          GoRoute(
            path: 'adhan',
            builder: (context, state) {
              final q = state.uri.queryParameters;
              final prayer =
                  PrayerKind.values
                      .where((p) => p.name == q['p'])
                      .firstOrNull ??
                  PrayerKind.maghrib;
              final ms = int.tryParse(q['at'] ?? '');
              final missed = PrayerKind.values
                  .where((p) => p.name == q['missed'])
                  .firstOrNull;
              final missedMs = int.tryParse(q['missedAt'] ?? '');
              return AdhanScreen(
                prayer: prayer,
                missed: missed,
                missedAt: missedMs == null
                    ? null
                    : DateTime.fromMillisecondsSinceEpoch(
                        missedMs,
                        isUtc: true,
                      ),
                test: q['test'] == '1',
                at: ms == null
                    ? null
                    : DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true),
              );
            },
          ),
        ],
      ),
      GoRoute(
        path: tasbihLocation,
        builder: (context, state) =>
            AppBackScope(child: LookTheme(child: TasbihScreen())),
        routes: [
          GoRoute(
            path: 'log',
            builder: (context, state) =>
                const LookTheme(child: TasbihLogScreen()),
          ),
        ],
      ),
      // The reader's helpers, one card each; the first is the tajweed
      // marks (the rules, their colours and places).
      GoRoute(
        path: assistantLocation,
        builder: (context, state) =>
            AppBackScope(child: LookTheme(child: AssistantScreen())),
        routes: [
          GoRoute(
            path: 'topic',
            builder: (context, state) => LookTheme(
              child: HelpTopicScreen(
                topic:
                    helpTopicById(state.uri.queryParameters['id'] ?? '') ??
                    helpTopics.first,
              ),
            ),
          ),
          GoRoute(
            path: 'tajweed',
            builder: (context, state) =>
                const LookTheme(child: TajweedMarksScreen()),
            routes: [
              GoRoute(
                path: 'rule',
                builder: (context, state) => LookTheme(
                  child: TajweedRuleScreen(
                    rule:
                        TajweedRule.byKey(
                          state.uri.queryParameters['rule'] ?? '',
                        ) ??
                        TajweedRule.madd6,
                  ),
                ),
              ),
              // The rules of one verse, from its services.
              GoRoute(
                path: 'verse',
                builder: (context, state) => LookTheme(
                  child: VerseTajweedScreen(
                    surah: _int(state, 's') ?? 1,
                    ayah: _int(state, 'a') ?? 1,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      // «رحلة السورة» (`?s=`), «خريطة المصحف» and «خطة رمضان»
      // (`?preview=1`: the next Ramadan from two weeks before).
      GoRoute(
        path: '/journey',
        builder: (context, state) => AppBackScope(
          child: LookTheme(child: JourneyScreen(surah: _int(state, 's') ?? 1)),
        ),
      ),
      GoRoute(
        path: '/map',
        builder: (context, state) =>
            const AppBackScope(child: LookTheme(child: MushafMapScreen())),
      ),
      GoRoute(
        path: '/ramadan',
        builder: (context, state) => AppBackScope(
          child: LookTheme(
            child: RamadanPlanScreen(
              preview: state.uri.queryParameters['preview'] == '1',
            ),
          ),
        ),
      ),
      GoRoute(
        path: '/verse',
        builder: (context, state) => LookTheme(
          child: OneVerseScreen(
            surah: _int(state, 's') ?? 1,
            ayah: _int(state, 'a') ?? 1,
            entry:
                enumNamed(
                  EntryPoint.values,
                  state.uri.queryParameters['entry'],
                ) ??
                EntryPoint.other,
            jump: _on(state, 'jump'),
            visitId: _int(state, 'vid'),
            glow: _on(state, 'glow'),
          ),
        ),
      ),
      GoRoute(
        path: '/read',
        builder: (context, state) => AppBackScope(
          child: LookTheme(
            child: ContinuousScreen(
              key: ValueKey(state.uri.toString()),
              surah: _int(state, 's') ?? 1,
              ayah: _int(state, 'a') ?? 1,
              entry:
                  enumNamed(
                    EntryPoint.values,
                    state.uri.queryParameters['entry'],
                  ) ??
                  EntryPoint.other,
              jump: _on(state, 'jump'),
              visitId: _int(state, 'vid'),
              glow: _on(state, 'glow'),
              returned: _on(state, 'back'),
            ),
          ),
        ),
      ),
      GoRoute(
        path: '/mushaf',
        builder: (context, state) => MushafScreen(
          key: ValueKey(mushafSessionOf(state.uri)),
          initialPage: _int(state, 'page'),
          visit: state.uri.queryParameters['v'],
          verseSurah: _int(state, 's'),
          verseAyah: _int(state, 'a'),
          jump: _on(state, 'jump'),
          visitId: _int(state, 'vid'),
          hifzUnit: state.uri.queryParameters['hifz'],
          hifzFrom: state.uri.queryParameters['from'],
          hifzTo: state.uri.queryParameters['to'],
          listen: state.uri.queryParameters['listen'] == '1',
          memorize: state.uri.queryParameters['memorize'] == '1',
          study: state.uri.queryParameters['study'] == '1',
          verseAction: MushafVerseAction.values
              .asNameMap()[state.uri.queryParameters['verseAction']],
          // `entry=`: where the reading was opened from (the reading
          // tracker counts only past the landing page for some).
          entry:
              enumNamed(
                EntryPoint.values,
                state.uri.queryParameters['entry'],
              ) ??
              EntryPoint.other,
        ),
        routes: [
          GoRoute(
            path: 'download',
            builder: (context, state) =>
                const LookTheme(child: DownloadScreen()),
          ),
          GoRoute(
            path: 'index',
            // A light fade in and out, never a slide over the heavy page:
            // the mushaf under it is drawing the page a row just opened.
            pageBuilder: (context, state) => indexTransitionPage(
              key: state.pageKey,
              child: IndexScreen(
                // The old reading-marks tab now lives in the fawasil tab.
                tab: state.uri.queryParameters['tab'] == 'marks'
                    ? IndexTab.fawasil
                    : IndexTab.values
                              .asNameMap()[state.uri.queryParameters['tab']] ??
                          IndexTab.surahs,
                surah: _int(state, 's'),
                juz: _int(state, 'j'),
                hizb: _int(state, 'h'),
                page: _int(state, 'p'),
              ),
            ),
          ),
          GoRoute(
            path: 'fawasil',
            builder: (context, state) =>
                const LookTheme(child: FawasilScreen()),
          ),
          GoRoute(
            path: 'tafsir',
            builder: (context, state) => LookTheme(
              child: TafsirScreen(
                surah: _int(state, 's') ?? 1,
                ayah: _int(state, 'a') ?? 1,
                riwaya: Riwaya.values
                    .asNameMap()[state.uri.queryParameters['r']],
                riwayaAyah: _int(state, 'ra'),
              ),
            ),
          ),
          GoRoute(
            path: 'audio',
            // `?reciter=`: opens on that reciter's list.
            builder: (context, state) => LookTheme(
              child: AudioDownloadsScreen(
                reciter: _int(state, 'reciter'),
                onlyReciter: state.uri.queryParameters['only'] == '1',
              ),
            ),
          ),
          GoRoute(
            path: 'about',
            builder: (context, state) =>
                const LookTheme(child: AboutMushafScreen()),
          ),
        ],
      ),
    ],
  ),
);
