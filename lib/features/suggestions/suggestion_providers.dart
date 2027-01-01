import 'dart:async';
import 'dart:math' as math;

import 'package:drift/drift.dart' show Variable;
import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/theme_tokens.dart' show ThemeModeId;
import '../../core/settings/app_settings.dart' show HomeCard;
import '../../core/settings/settings_controller.dart';
import '../adhkar/adhkar_providers.dart';
import '../adhkar/data/adhkar_data.dart' show AdhkarTime;
import '../content_extras/tafsir_library.dart'
    show installedTafsirPacksProvider;
import '../khatma/khatma_providers.dart';
import '../khatma/services/home_widget_sync.dart' show homeWidgetsSupported;
import '../mushaf/mushaf_providers.dart';
import '../prayer/data/adhan_downloads.dart' show adhanDownloadsProvider;
import '../prayer/data/qibla_places_repository.dart' show qiblaPlacesProvider;
import '../prayer/domain/prayer_calc.dart' show computeDay;
import '../prayer/domain/prayer_settings.dart';
import '../prayer/presentation/qibla_places_widgets.dart'
    show qiblaPlacesSupportedProvider;
import '../prayer/prayer_providers.dart';
import '../prayer/services/prayer_runtime.dart' show prayerNativeProvider;
import '../search/semantic/meaning_providers.dart' show meaningSearcherProvider;
import 'data/signals_reader.dart';
import 'data/suggestion_store.dart';
import 'domain/engine.dart';
import 'domain/feature_routes.dart';
import 'domain/signals.dart';
import 'domain/suggestion.dart';

/// The platforms that have a cloud to sync through (see
/// `lib/core/sync/cloud/sync_providers.dart`); the web has none.
const kSyncPlatforms = {
  TargetPlatform.android,
  TargetPlatform.iOS,
  TargetPlatform.macOS,
  TargetPlatform.windows,
  TargetPlatform.linux,
};

/// The card on home («الاقتراحات في الرئيسية»): on by default. It is the
/// same setting as Settings › المظهر › «كروت الرئيسية» › «الاقتراحات».
const suggestionsCardKey = 'settings.home.suggestions';

/// «الخطة والخريطة والرحلة» on home: its own switch, on by default (not
/// hidden with the suggestions card). The same setting as the home cards
/// group's «الخطة والخريطة والرحلة».
const homePlansCardKey = 'settings.home.plans';

/// The daily notification: off by default.
const suggestionsNotifyKey = 'suggestions.notify';

/// The clock the suggestions read (tests and the Ramadan preview).
final suggestionClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

final suggestionStoreProvider = Provider<SuggestionStore>(
  (ref) => SuggestionStore(
    ref.watch(userDatabaseProvider),
    clock: ref.watch(suggestionClockProvider),
  ),
);

final learnedStateProvider = StreamProvider<Map<String, LearnedState>>(
  (ref) => ref.watch(suggestionStoreProvider).watchLearned(),
);

final verseTableProvider = FutureProvider<VerseTable>(
  (ref) => VerseTable.load(ref.watch(contentDatabaseProvider)),
);

final signalsReaderProvider = FutureProvider<SignalsReader>(
  (ref) async => SignalsReader(
    ref.watch(userDatabaseProvider),
    ref.watch(contentDatabaseProvider),
    await ref.watch(verseTableProvider.future),
  ),
);

/// A home card's switch. It is the reader's setting ([settingsProvider]),
/// so it is in the backup and syncs like the rest of their settings — one
/// source of truth for the «كروت الرئيسية» group and the suggestions
/// screen's own switches.
class HomeCardToggle extends Notifier<bool> {
  HomeCardToggle(this.card);

  final HomeCard card;

  @override
  bool build() => card.of(ref.watch(settingsProvider));

  Future<void> set(bool on) =>
      ref.read(settingsProvider.notifier).setHomeCard(card, on);
}

final suggestionsCardProvider = NotifierProvider<HomeCardToggle, bool>(
  () => HomeCardToggle(HomeCard.suggestions),
);

final homePlansCardProvider = NotifierProvider<HomeCardToggle, bool>(
  () => HomeCardToggle(HomeCard.plans),
);

/// The daily notification: off by default (a device preference, not a home
/// card).
final suggestionsNotifyProvider = NotifierProvider<SuggestionToggle, bool>(
  () => SuggestionToggle(suggestionsNotifyKey, false),
);

/// Whether a plain device preference is on (the notification, not a card).
class SuggestionToggle extends Notifier<bool> {
  SuggestionToggle(this.key, this.fallback);

  final String key;
  final bool fallback;

  @override
  bool build() => ref.read(sharedPreferencesProvider).getBool(key) ?? fallback;

  Future<void> set(bool on) async {
    state = on;
    await ref.read(sharedPreferencesProvider).setBool(key, on);
  }
}

/// Bumped after the card's buttons, so the suggestions are read again.
final suggestionsRefreshProvider = NotifierProvider<_Bump, int>(_Bump.new);

class _Bump extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

/// Everything the engine reads, from the app's own records.
final suggestionSignalsProvider = FutureProvider<SuggestionSignals>((
  ref,
) async {
  ref.watch(suggestionsRefreshProvider);
  final now = ref.watch(suggestionClockProvider)();
  final reader = await ref.watch(signalsReaderProvider.future);
  final store = ref.watch(suggestionStoreProvider);
  final verses = reader.verses;
  final month = await reader.sessionsSince(
    now.subtract(const Duration(days: 30)),
  );

  // Today's wird and a late khatma, from the khatma's own status.
  WirdSignal? wird;
  KhatmaLate? late;
  int? wirdSurah;
  try {
    final k = await ref.watch(readerKhatmaStatusProvider.future);
    final p = k?.todayPortion;
    if (k != null && p != null) {
      final w = k.wird!;
      final first = verses.of(w.from) ?? (surah: 1, ayah: 1);
      wirdSurah = first.surah;
      final frontier = k.ledger.frontier ?? w.from;
      // The juz as the mushaf open divides the Quran.
      final riwaya = await ref.watch(
        editionRiwayaDataProvider(k.edition).future,
      );
      final at = verses.of(frontier);
      final own = riwaya == null || at == null
          ? null
          : riwaya.fromHafs(at.surah, at.ayah);
      final juz = own != null
          ? riwaya!.verse(own.surah, own.ayah)?.juz
          : (await reader.content
                    .customSelect(
                      'SELECT juz FROM ayah WHERE id = ?',
                      variables: [Variable.withInt(frontier)],
                    )
                    .getSingleOrNull())
                ?.read<int>('juz');
      wird = WirdSignal(
        khatmaUuid: k.khatmah.uuid,
        title: k.khatmah.title,
        fromPage: p.range.from,
        toPage: p.range.to,
        pagesLeft: p.pages,
        nextPage: k.nextPage ?? p.range.from,
        first: first,
        juz: juz,
        minutesPerPage: SignalsReader.minutesPerPage(month),
      );
    }
    if (k != null && k.behind > 0) {
      final daily = p == null ? 20 : math.max(1, p.range.to - p.range.from + 1);
      late = KhatmaLate(
        khatmaUuid: k.khatmah.uuid,
        title: k.khatmah.title,
        daysLate: math.max(1, (k.behind / daily).ceil()),
        pagesBehind: k.behind,
      );
    }
  } catch (_) {
    // No khatma data yet: the kinds that need it stay quiet.
  }

  // The latest adhan today, when prayer times are set up.
  DateTime? adhanAt;
  String? adhanPrayer;
  final ps = ref.watch(prayerSettingsProvider);
  final place = ps.place;
  if (ps.enabled && place != null) {
    try {
      final day = computeDay(place, now, ps);
      for (final p in obligatoryPrayers) {
        final t = day[p].toLocal();
        if (!t.isAfter(now)) {
          adhanAt = t;
          adhanPrayer = p.name;
        }
      }
    } catch (_) {}
  }

  // The latest note and a verse near it in meaning (the app's own search).
  final note = await reader.latestNote();
  VerseRef? near;
  if (note != null && note.text.trim().isNotEmpty) {
    try {
      final searcher = await ref
          .watch(meaningSearcherProvider.future)
          .timeout(const Duration(seconds: 3));
      final hits = await searcher
          .search(note.text, limit: 5)
          .timeout(const Duration(seconds: 3));
      final hit = hits
          .where(
            (h) => h.surah != note.verse.surah || h.ayah != note.verse.ayah,
          )
          .firstOrNull;
      if (hit != null) near = (surah: hit.surah, ayah: hit.ayah);
    } catch (_) {}
  }

  final adhkar = ref.watch(adhkarProgressProvider);
  final settings = ref.watch(settingsProvider);
  final brightness =
      WidgetsBinding.instance.platformDispatcher.platformBrightness;
  final mode = settings.resolveMode(brightness);
  final recitations = await reader.recitations();
  final readingDays = {
    for (final s in month)
      DateTime(s.startedAt.year, s.startedAt.month, s.startedAt.day),
  }.length;
  final nights = month
      .where(
        (s) =>
            s.startedAt.isAfter(now.subtract(const Duration(days: 14))) &&
            (s.startedAt.hour >= 21 || s.startedAt.hour < 5),
      )
      .length;

  return SuggestionSignals(
    now: now,
    due: await reader.due(),
    mistakes: await reader.mistakes(now.subtract(const Duration(days: 14))),
    confused: await reader.confused(now.subtract(const Duration(days: 30))),
    wird: wird,
    late: late,
    adhanAt: adhanAt,
    adhanPrayer: adhanPrayer,
    latestNote: note == null ? null : (verse: note.verse, at: note.at),
    nearVerse: near,
    lastReadAt: await reader.lastReadAt(),
    readingNights: nights,
    week: await reader.week(now),
    notesOnWirdSurah: wirdSurah == null ? 0 : await reader.notesOn(wirdSurah),
    features: await store.features(),
    morningAdhkarDone: (adhkar[AdhkarTime.morning] ?? const {}).isNotEmpty,
    eveningAdhkarDone: (adhkar[AdhkarTime.evening] ?? const {}).isNotEmpty,
    discover: DiscoverFacts(
      recitations: recitations.length,
      widgetsSupported: homeWidgetsSupported(),
      lightLook: mode == ThemeModeId.light || mode == ThemeModeId.white,
      tafsirPacks: ref.watch(installedTafsirPacksProvider).length,
      qiblaPlacesSupported: ref.watch(qiblaPlacesSupportedProvider),
      qiblaPlaces: ref.watch(qiblaPlacesProvider).value?.length ?? 0,
      readingDays: readingDays,
      syncSupported: !kIsWeb && kSyncPlatforms.contains(defaultTargetPlatform),
    ),
    surahAyahs: verses.ayahs,
    iqamaMinutes: adhanPrayer == null
        ? null
        : ref.watch(iqamaProvider).of(PrayerKind.values.byName(adhanPrayer)),
    adhanHealth: await ref
        .watch(adhanHealthProvider.future)
        .catchError((_) => null),
  );
});

/// «صحة الأذان»: read again on every open and resume (the runtime
/// invalidates it). Null when the adhan is off or nothing can be checked.
final adhanHealthProvider = FutureProvider<AdhanHealth?>((ref) async {
  if (!ref.watch(prayerSettingsProvider).enabled) return null;
  // A muezzin's download ending (the quiet one after first setup too)
  // reads the checks again, so «صوت الأذان غير محمَّل» goes by itself.
  final adhan = ref.watch(adhanDownloadsProvider);
  bool? audioNow;
  void onChange() {
    final ready = ref
        .read(prayerSettingsProvider)
        .adhanMuezzins
        .every(adhan.isInstalled);
    if (audioNow != null && ready != audioNow) ref.invalidateSelf();
  }

  adhan.changes.addListener(onChange);
  ref.onDispose(() => adhan.changes.removeListener(onChange));
  final m = await ref.watch(prayerNativeProvider).adhanHealth();
  if (m == null) return null;
  audioNow = await adhanAudioReady(ref);
  return AdhanHealth(
    notifications: m['notifications'] ?? true,
    channel: m['channel'] ?? true,
    exact: m['exact'] ?? true,
    fullScreen: m['fullScreen'] ?? true,
    battery: m['battery'] ?? true,
    audio: audioNow,
  );
});

/// Every muezzin an alert can play is on the device.
Future<bool> adhanAudioReady(Ref ref) async {
  final adhan = ref.read(adhanDownloadsProvider);
  await adhan.refresh();
  return ref
      .read(prayerSettingsProvider)
      .adhanMuezzins
      .every(adhan.isInstalled);
}

/// The suggestions due now, best first (the card shows up to three).
final suggestionsProvider = FutureProvider<List<Suggestion>>((ref) async {
  final signals = await ref.watch(suggestionSignalsProvider.future);
  // Read, not watched: marking a card shown must not swap it at once.
  // The buttons bump [suggestionsRefreshProvider] instead.
  final learned = await ref.read(suggestionStoreProvider).learned();
  return const SuggestionEngine().rank(signals, learned);
});

/// The tafsir opened in the mushaf's half sheet, which has no route of its
/// own: counted like `/mushaf/tafsir` (the reader's main way in).
Future<void> noteTafsirSheet(ProviderContainer c, int surah) async {
  final at = Uri(path: '/mushaf/tafsir', queryParameters: {'s': '$surah'});
  try {
    final store = c.read(suggestionStoreProvider);
    for (final f in featuresAt(at)) {
      await store.noteFeature(f);
    }
  } catch (_) {
    // Never in the way of the tafsir.
  }
}

/// Records a feature's use, quietly (never in the way of the feature).
void noteFeatureUse(WidgetRef ref, String id) => unawaited(
  ref.read(suggestionStoreProvider).noteFeature(id).catchError((_) {}),
);
