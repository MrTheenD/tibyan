import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/settings/settings_controller.dart';
import '../../../l10n/app_localizations.dart';
import '../../khatma/khatma_providers.dart'
    show homeWidgetSyncProvider, reminderSchedulerProvider;
import '../../khatma/services/reminder_scheduler.dart';
import '../../home_widgets/widget_look_sync.dart';
import '../data/adhan_catalog.dart';
import '../data/adhan_downloads.dart';
import '../domain/prayer_calc.dart' show hijriOf, placeToday;
import '../domain/prayer_plan.dart';
import '../domain/prayed_ask.dart' show prayedAskLookBack;
import '../domain/prayer_settings.dart';
import '../domain/salawat_cues.dart';
import '../prayer_providers.dart';
import 'prayer_alarms.dart';
import 'prayed_asks.dart';
import '../data/prayer_log_repository.dart'
    show prayerLogChangesProvider, prayerLogRepositoryProvider;
import '../presentation/prayed_card.dart' show dueAsksProvider;

import 'package:path_provider/path_provider.dart';

import 'prayer_desktop.dart';
import 'occasion_reminders.dart';
import 'prayer_native.dart';
import 'prayer_widget_feed.dart';
import '../../adhkar/adhkar_providers.dart';
import '../../adhkar/domain/adhkar_settings.dart' show planSalawat;
import '../../adhkar/services/adhkar_reminders.dart';

final prayerNativeProvider = Provider<PrayerNative>((ref) => PrayerNative());

final prayerAlarmsProvider = Provider<PrayerAlarms>((ref) {
  final reminders = ref.watch(reminderSchedulerProvider);
  return PrayerAlarms(
    plugin: () async =>
        reminders is LocalReminderScheduler ? reminders.plugin() : null,
    native: ref.watch(prayerNativeProvider),
    adhan: ref.watch(adhanDownloadsProvider),
    readLate: () =>
        (ref.read(sharedPreferencesProvider).getStringList(_lateKey) ?? [])
            .toSet(),
    writeLate: (v) =>
        ref.read(sharedPreferencesProvider).setStringList(_lateKey, v.toList()),
    extraNatives: () async {
      final adhan = ref.read(adhanDownloadsProvider);
      final s = ref.read(adhkarSettingsProvider);
      final reciter = ref.read(prayerSettingsProvider).salawatReciter;
      final audio = s.salawatOn && adhan.isInstalled(reciter)
          ? (await adhan.fileOf(reciter, salawatFileName(reciter))).path
          : null;
      return salawatNatives(
        s,
        ref.read(prayerSettingsProvider),
        lookupAppLocalizations(ref.read(settingsProvider).resolvedLocale),
        audio,
      );
    },
  );
});

/// «هل صليت؟» and what its «نعم، صليت» marked.
final prayedAsksProvider = Provider<PrayedAsks>((ref) {
  final reminders = ref.watch(reminderSchedulerProvider);
  return PrayedAsks(
    native: ref.watch(prayerNativeProvider),
    plugin: () async =>
        reminders is LocalReminderScheduler ? reminders.plugin() : null,
    queueFile: () async {
      try {
        final dir = await getApplicationSupportDirectory();
        return File('${dir.path}/prayed_queue.jsonl');
      } catch (_) {
        return null;
      }
    },
  );
});

final adhkarRemindersProvider = Provider<AdhkarReminders>((ref) {
  final reminders = ref.watch(reminderSchedulerProvider);
  return AdhkarReminders(
    plugin: () async =>
        reminders is LocalReminderScheduler ? reminders.plugin() : null,
    adhan: ref.watch(adhanDownloadsProvider),
  );
});

const _lateKey = 'prayer.lateFired.v1';

final prayerDesktopProvider = Provider<PrayerDesktop>(
  (ref) => PrayerDesktop(ref.watch(prayerNativeProvider)),
);

/// Whether the app plays the adhan itself at its time: the desktops (the
/// tray), and iOS / macOS while the app is in front (the notification
/// sounds the short cut otherwise). Android's adhan service plays it.
bool get playsAdhanInApp => !kIsWeb && !Platform.isAndroid;

/// Keeps the prayer alerts planned and plays the adhan in the app where
/// it does: started once at launch.
class PrayerRuntime {
  PrayerRuntime(this._c, {this.onAdhan});

  final ProviderContainer _c;

  /// Called when the app itself starts the adhan (to show its screen).
  final void Function(PrayerKind prayer, DateTime at)? onAdhan;

  Timer? _tick;
  Timer? _debounce;
  List<PlannedAlert> _plan = const [];
  DateTime _last = DateTime.now();
  DateTime _planned = DateTime.now();

  /// The desktop kept in the tray for days: the plan is made again this
  /// often (Windows shows a daily reminder once per scheduling).
  static const replanEvery = Duration(hours: 3);
  bool _front = true;
  final _played = <int>{};

  AppLocalizations get _l =>
      lookupAppLocalizations(_c.read(settingsProvider).resolvedLocale);

  /// The running one (screens play the adhan through it).
  static PrayerRuntime? instance;

  void start() {
    instance = this;
    AdhanDownloads.displayName = _l.adhanLibraryTitle;
    AdhanDownloads.fajrLabel = _l.prayerFajr;
    _c.read(prayerNativeProvider).stopLabel = _l.adhanStop;
    _c.listen(prayerSettingsProvider, (_, _) => schedule());
    _c.listen(adhkarSettingsProvider, (_, _) => schedule());
    _c.listen(iqamaProvider, (_, _) => schedule());
    // A mark in «صلواتي» (from the app, a notification or another device)
    // takes its «هل صليت؟» off the schedule and off the screen at once.
    _c.listen(prayerLogChangesProvider, (_, _) {
      _c.invalidate(dueAsksProvider);
      schedule();
    });
    // Android: «نعم، صليت» pressed while the app is running: taken in now,
    // not on the next resume.
    _c
        .read(prayerNativeProvider)
        .prayedMarked
        .addListener(() => unawaited(takeInPrayed()));
    unawaited(takeInPrayed());
    final adhan = _c.read(adhanDownloadsProvider);
    adhan.changes.addListener(schedule);
    AppLifecycleListener(
      onResume: () {
        _front = true;
        unawaited(takeInPrayed());
        schedule();
      },
      onHide: () => _front = false,
    );
    if (playsAdhanInApp) {
      _tick = Timer.periodic(const Duration(seconds: 15), (_) => _onTick());
    }
    schedule();
  }

  /// «نعم، صليت» pressed while the app was away: into «صلواتي».
  Future<void> takeInPrayed() async {
    try {
      await _c
          .read(prayedAsksProvider)
          .takeIn(_c.read(prayerLogRepositoryProvider));
    } catch (e) {
      debugPrint('prayed marks: $e');
    }
  }

  /// Plans the alerts again (soon, once for a burst of changes).
  void schedule() {
    _planned = DateTime.now();
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      try {
        _plan = await _c
            .read(prayerAlarmsProvider)
            .sync(_c.read(prayerSettingsProvider), _l);
        await _planCues();
      } catch (e) {
        debugPrint('prayer alerts: $e');
      }
      // «هل صليت؟» five minutes after each iqama. Planned from prayers that
      // began up to [prayedAskLookBack] ago too: the app opened between a
      // prayer's adhan and its ask must keep that ask.
      try {
        final now = DateTime.now();
        final askPlan = planAlerts(
          settings: _c.read(prayerSettingsProvider),
          now: now.subtract(prayedAskLookBack),
          adhanReady: true,
        );
        await _c
            .read(prayedAsksProvider)
            .sync(
              askPlan,
              _c.read(iqamaProvider),
              _l,
              now: now,
              place: _c.read(prayerSettingsProvider).place,
              log: _c.read(prayerLogRepositoryProvider),
            );
      } catch (e) {
        debugPrint('prayer alerts: $e');
      }
      // «الصلاة القادمة» on the home screen: the coming days' times.
      try {
        await _c
            .read(homeWidgetSyncProvider)
            .writePrayers(
              prayerWidgetEntries(
                _c.read(prayerSettingsProvider),
                _l,
                DateTime.now(),
              ),
            );
        // Its pictures: the adhan scene before each prayer, with the moon
        // of today's Hijri date (drawn again when the day or language
        // changes).
        final s = _c.read(prayerSettingsProvider);
        final now = DateTime.now();
        final place = s.place;
        await _c
            .read(widgetLookSyncProvider)
            .drawPrayers(
              l: _l,
              hijriDay: hijriOf(
                place == null ? now : placeToday(place, now),
                s.hijriOffset,
              ).hDay,
            );
      } catch (e) {
        debugPrint('prayer widget: $e');
      }
      try {
        await _c
            .read(adhkarRemindersProvider)
            .sync(
              _c.read(adhkarSettingsProvider),
              _l,
              reciter: _c.read(prayerSettingsProvider).salawatReciter,
            );
      } catch (e) {
        debugPrint('adhkar reminders: $e');
      }
      try {
        await syncOccasionReminders(
          _c.read(reminderSchedulerProvider),
          _c.read(prayerSettingsProvider),
          _l,
        );
      } catch (e) {
        debugPrint('occasion reminders: $e');
      }
    });
  }

  /// «الصلاة على النبي قبل الأذان» where the app plays the adhan itself.
  List<SalawatCue> _cues = const [];
  final _cueTimers = <int, Timer>{};
  final _cueAdhanTimers = <int, Timer>{};
  final _cuePlayed = <int>{};

  Future<void> _planCues() async {
    if (!playsAdhanInApp) return;
    final s = _c.read(prayerSettingsProvider);
    final length = s.salawatAdhan == SalawatPlacement.off
        ? null
        : await _c.read(prayerAlarmsProvider).salawatLength(s.salawatReciter);
    for (final timer in _cueTimers.values) {
      timer.cancel();
    }
    _cueTimers.clear();
    _cueAdhanTimers.removeWhere((key, timer) {
      if (_plan.any(
        (alert) =>
            alert.at.millisecondsSinceEpoch == key &&
            alert.kind == AlertKind.atTime &&
            alert.sound == AlertSound.adhan,
      )) {
        return false;
      }
      timer.cancel();
      return true;
    });
    _cues = length == null
        ? const []
        : planSalawatBefore(_plan, s, length, DateTime.now());
  }

  /// Whether [prayer]'s adhan at [at] ends with the salawat: «after», or
  /// «before» that had no time to play whole first.
  bool salawatAfterFor(PrayerKind prayer, DateTime at) => salawatAfterAdhan(
    _c.read(prayerSettingsProvider),
    prayer,
    beforePlayed: _cuePlayed.contains(at.millisecondsSinceEpoch),
  );

  /// Arms the cues starting before the next check: exact timers for the
  /// salawat and for its adhan, with startup time allowed before the adhan.
  void _armCues(DateTime now) {
    for (final c in _cues) {
      final key = c.adhanAt.millisecondsSinceEpoch;
      if (_cueTimers.containsKey(key) || wasPlayed(c.adhanAt)) continue;
      final lead = c.start.difference(now);
      if (lead > const Duration(seconds: 20)) continue;
      // Too late to play it whole: the adhan brings it after.
      if (-lead > salawatStartGrace) continue;
      _cueTimers[key] = Timer(lead.isNegative ? Duration.zero : lead, () {
        _cueTimers.remove(key);
        unawaited(_playCue(c));
      });
      final alert = _plan
          .where(
            (a) =>
                a.at == c.adhanAt &&
                a.prayer == c.prayer &&
                a.kind == AlertKind.atTime &&
                a.sound == AlertSound.adhan,
          )
          .firstOrNull;
      if (alert != null) {
        _cueAdhanTimers[key]?.cancel();
        _cueAdhanTimers[key] = Timer(c.adhanAt.difference(DateTime.now()), () {
          _cueAdhanTimers.remove(key);
          if (Platform.isIOS && !_front) return;
          if (_c.read(prayerNativeProvider).adhanHeld) return;
          if (wasPlayed(alert.prayerAt)) return;
          markPlayed(alert.prayerAt);
          unawaited(
            playAdhan(
              alert.prayer,
              salawatAfter: salawatAfterFor(alert.prayer, alert.at),
            ).then((_) => onAdhan?.call(alert.prayer, alert.prayerAt)),
          );
        });
      }
    }
  }

  Future<void> _playCue(SalawatCue c) async {
    if (Platform.isIOS && !_front) return;
    final native = _c.read(prayerNativeProvider);
    final key = c.adhanAt.millisecondsSinceEpoch;
    if (_cuePlayed.contains(key) ||
        native.stoppedRecently ||
        native.adhanPlaying) {
      return;
    }
    // Late: it would run into the adhan, which always starts on time.
    if (DateTime.now().difference(c.start) > salawatStartGrace) return;
    final path = await _c
        .read(prayerAlarmsProvider)
        .salawatFile(_c.read(prayerSettingsProvider).salawatReciter);
    if (path == null ||
        DateTime.now().difference(c.start) > salawatStartGrace) {
      return;
    }
    _cuePlayed.add(key);
    final l = _l;
    await native.play(
      [path],
      title: l.salawatNoticeTitle,
      body: l.salawatAudioName(
        salawatReciterName(
          l,
          _c.read(prayerSettingsProvider).salawatReciter,
          l.localeName == 'ar',
        ),
      ),
      volume: _c.read(prayerSettingsProvider).forPrayer(c.prayer).adhanVolume,
      quiet: true,
    );
  }

  /// Wall-clock check (a timer would drift while the computer sleeps):
  /// plays an adhan whose time came since the last check, if not late.
  Future<void> _onTick() async {
    final now = DateTime.now();
    final since = _last;
    _last = now;
    final desktop = PrayerDesktop.supported;
    if (desktop && now.difference(_planned) > replanEvery) schedule();
    if (desktop && !Platform.isMacOS) await _salawat(since, now);
    // iOS: only in front; the notification has the sound otherwise.
    if (!desktop && !_front) return;
    _armCues(now);
    for (final a in _plan) {
      if (a.kind != AlertKind.atTime || a.sound != AlertSound.adhan) continue;
      if (wasPlayed(a.prayerAt)) continue;
      if (_c.read(prayerNativeProvider).adhanHeld) continue;
      if (a.at.isAfter(now) || !a.at.isAfter(since)) continue;
      if (now.difference(a.at) > const Duration(minutes: 2)) continue;
      markPlayed(a.prayerAt);
      await playAdhan(a.prayer, salawatAfter: salawatAfterFor(a.prayer, a.at));
      onAdhan?.call(a.prayer, a.prayerAt);
    }
  }

  /// Windows and Linux: the salawat reminder whose time came, played by the
  /// app (Apple's notification sounds it; Android's adhan service plays
  /// it). Never over an adhan that is playing.
  Future<void> _salawat(DateTime since, DateTime now) async {
    final s = _c.read(adhkarSettingsProvider);
    if (!s.salawatOn) return;
    final adhan = _c.read(adhanDownloadsProvider);
    final reciter = _c.read(prayerSettingsProvider).salawatReciter;
    if (!adhan.isInstalled(reciter)) return;
    final due = planSalawat(s, since, limit: 4).where(
      (t) => !t.isAfter(now) && now.difference(t) <= const Duration(minutes: 2),
    );
    if (due.isEmpty) return;
    final native = _c.read(prayerNativeProvider);
    if (native.playing.value) return;
    final file = await adhan.fileOf(reciter, salawatFileName(reciter));
    if (!await file.exists()) return;
    final l = _l;
    await native.play(
      [file.path],
      title: l.salawatNoticeTitle,
      body: l.salawatAudioName(
        salawatReciterName(l, reciter, l.localeName == 'ar'),
      ),
      volume: _c.read(prayerSettingsProvider).adhanVolume,
    );
  }

  /// Plays the chosen adhan now (and the dua after it when chosen).
  /// Whether the adhan of the prayer at [prayerAt] already played (each
  /// prayer's adhan starts by itself once).
  bool wasPlayed(DateTime prayerAt) =>
      _played.contains(prayerAt.millisecondsSinceEpoch);

  void markPlayed(DateTime prayerAt) =>
      _played.add(prayerAt.millisecondsSinceEpoch);

  /// [general]: the general settings, not [prayer]'s own (the general
  /// previews).
  /// Plays the adhan in the app. False when its recording isn't on the
  /// device, so the caller can say so instead of staying silent.
  Future<bool> playAdhan(
    PrayerKind prayer, {
    bool? full,
    bool general = false,
    bool salawatAfter = false,
  }) async {
    final all = _c.read(prayerSettingsProvider);
    final s = general ? all.copyWith(custom: const {}) : all;
    final alarms = _c.read(prayerAlarmsProvider);
    final files = await alarms.adhanFiles(
      s,
      full: full,
      prayer: prayer,
      salawatAfter: salawatAfter,
    );
    if (files.isEmpty) return false;
    final slug = alarms.slugFor(s, prayer) ?? s.muezzin;
    final l = _l;
    _c.read(prayerNativeProvider).stopLabel = l.adhanStop;
    final parts = await adhanParts(files, slug);
    await _c
        .read(prayerNativeProvider)
        .play(
          files,
          title: l.prayerAdhanNow(
            adhanPrayerName(
              l,
              prayer,
              friday: isFridayAt(DateTime.now(), s.place),
            ),
          ),
          body: l.adhanByMuezzin(muezzinOf(slug).name(l.localeName == 'ar')),
          volume: s.forPrayer(prayer).adhanVolume,
          parts: parts,
        );
    return true;
  }

  /// What each of [files] is, with its length: the dua and the salawat by
  /// their file names, the rest the adhan of [slug] (the muezzin the
  /// player resolved).
  static Future<List<AdhanPart>> adhanParts(List<String> files, String slug) =>
      adhanPartsOf(files, slug);

  void _cancelCueTimers() {
    for (final timer in [..._cueTimers.values, ..._cueAdhanTimers.values]) {
      timer.cancel();
    }
    _cueTimers.clear();
    _cueAdhanTimers.clear();
  }

  void dispose() {
    _cancelCueTimers();
    _tick?.cancel();
    _debounce?.cancel();
  }
}
