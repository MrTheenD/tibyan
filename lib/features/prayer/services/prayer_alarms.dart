import 'dart:async';
import 'dart:io';
import 'dart:ui' show Color, Locale;

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../core/platform/in_app_notices.dart';
import '../../../l10n/app_localizations.dart';
import '../../mushaf/presentation/widgets/illuminated_frame.dart'
    show NumberFormatter;
import '../data/adhan_catalog.dart';
import '../data/adhan_downloads.dart';
import '../domain/prayer_calc.dart';
import '../domain/prayer_plan.dart';
import '../domain/prayer_settings.dart';
import '../domain/salawat_cues.dart';
import '../data/m4a_duration.dart';
import 'prayer_native.dart';

/// The name of a time in the interface language.
String prayerName(AppLocalizations l, PrayerKind p) => switch (p) {
  PrayerKind.fajr => l.prayerFajr,
  PrayerKind.shuruq => l.prayerShuruq,
  PrayerKind.duha => l.prayerDuha,
  PrayerKind.dhuhr => l.prayerDhuhr,
  PrayerKind.asr => l.prayerAsr,
  PrayerKind.maghrib => l.prayerMaghrib,
  PrayerKind.isha => l.prayerIsha,
};

/// The name the adhan gets: on Friday the noon adhan is the Jumu'ah adhan
/// («أذان الجمعة»). Every other time keeps [prayerName].
String adhanPrayerName(
  AppLocalizations l,
  PrayerKind p, {
  required bool friday,
}) => p == PrayerKind.dhuhr && friday ? l.prayerJumuah : prayerName(l, p);

/// A prayer's name on its own day and time: the noon time on Friday is
/// «الجمعة»; every other is [prayerName].
String dayPrayerName(
  AppLocalizations l,
  PrayerKind p,
  DateTime at,
  PrayerPlace? place,
) => adhanPrayerName(l, p, friday: isFridayAt(at, place));

/// Whether [at] is a Friday at the place (this device's day when no place).
bool isFridayAt(DateTime at, PrayerPlace? place) {
  final day = place == null
      ? at.toLocal()
      : tz.TZDateTime.from(at.toUtc(), locationOf(place));
  return day.weekday == DateTime.friday;
}

/// A time of day at the place, in the interface language («٤:٥٩ م»).
String formatPrayerTime(AppLocalizations l, DateTime at, PrayerPlace place) {
  final local = tz.TZDateTime.from(at.toUtc(), locationOf(place));
  final h = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final m = local.minute.toString().padLeft(2, '0');
  final digits = NumberFormatter(Locale(l.localeName));
  return '${digits.decimal('$h:$m')} ${local.hour < 12 ? l.timeAm : l.timePm}';
}

/// The link a prayer alert opens.
String alertPayload(PlannedAlert a) => a.kind == AlertKind.atTime
    ? 'tibyan://prayer/adhan?p=${a.prayer.name}'
          '&at=${a.prayerAt.millisecondsSinceEpoch}'
    : 'tibyan://prayer';

/// An alert's title and body.
({String title, String body}) alertTexts(
  AppLocalizations l,
  PlannedAlert a,
  PrayerPlace place,
) {
  final city = place.label(l.localeName == 'ar');
  final time = formatPrayerTime(l, a.prayerAt, place);
  final name = prayerName(l, a.prayer);
  final adhan = adhanPrayerName(
    l,
    a.prayer,
    friday: isFridayAt(a.prayerAt, place),
  );
  final n = NumberFormatter(Locale(l.localeName))(a.minutes);
  return switch (a.kind) {
    AlertKind.atTime when a.ramadan => (
      title: l.prayerIftarNow,
      body: '$city – $time',
    ),
    AlertKind.atTime
        when a.prayer == PrayerKind.shuruq || a.prayer == PrayerKind.duha =>
      (title: l.prayerTimeOf(name), body: '$city – $time'),
    AlertKind.atTime => (title: l.prayerAdhanNow(adhan), body: '$city – $time'),
    AlertKind.before => (
      title: l.prayerBefore(a.minutes, n, adhan),
      body: '$city – $time',
    ),
    AlertKind.suhoor => (
      title: l.prayerBeforeImsak(a.minutes, n),
      body: '${l.prayerFajr} $time – $city',
    ),
    AlertKind.iftar => (
      title: l.prayerBeforeIftar(a.minutes, n),
      body: '${l.prayerMaghrib} $time – $city',
    ),
  };
}

/// Which downloaded recording an adhan plays: the chosen muezzin when it
/// is on the device, else [general] (the general muezzin, when a prayer
/// chose its own), else the default one, else none (the alert then sounds
/// the gentle tone). Never a server link.
String? adhanSlugFor(
  String chosen,
  bool Function(String slug) installed, {
  String? general,
}) {
  if (installed(chosen)) return chosen;
  if (general != null && installed(general)) return general;
  if (installed(PrayerSettings.defaultMuezzin)) {
    return PrayerSettings.defaultMuezzin;
  }
  return null;
}

/// Schedules the prayer alerts on the device. Nothing runs in the
/// background to keep them: they are planned [prayerDaysAhead] days ahead
/// and planned again whenever the app opens or a setting changes.
///
/// - iOS and macOS: plain scheduled notifications. An adhan alert's sound
///   is the muezzin's short cut (`short.caf`, under 30 s; at Fajr his
///   `fajr_short.caf` when he has one) copied into Library/Sounds;
///   the full adhan plays only in the app (a tap on the alert, or the app
///   in front).
/// - Android: an adhan alert is an exact alarm that starts the adhan
///   service (MediaSession and «إيقاف»). Without the
///   exact-alarm permission it falls back to a notification with the tone.
/// - Windows: scheduled toasts as a fallback for the tray's adhan.
/// - Linux: no system schedule: the running app shows the alerts itself
///   ([InAppNotices]) and the tray plays the adhan.
class PrayerAlarms {
  PrayerAlarms({
    required this.plugin,
    required this.native,
    required this.adhan,
    this.readLate,
    this.writeLate,
    this.extraNatives,
    Future<Directory> Function()? libraryDir,
  }) : _libraryDir = libraryDir ?? getLibraryDirectory;

  /// Apple: the app's Library folder, where the alerts' sounds go.
  final Future<Directory> Function() _libraryDir;

  /// Android: other alarms that go through the adhan service and its rules
  /// (the salawat reminder), scheduled with the adhans.
  final Future<List<NativeAdhan>> Function()? extraNatives;

  /// The late alerts that already fired (kept on the device), so a plan
  /// made again within their minute never fires them twice.
  final Set<String> Function()? readLate;
  final Future<void> Function(Set<String>)? writeLate;

  /// The shared notifications plugin, or null where there is none.
  final Future<FlutterLocalNotificationsPlugin?> Function() plugin;
  final PrayerNative native;
  final AdhanDownloads adhan;

  static const _silent = 'app.tibyan.prayer.silent';
  static const _tone = 'app.tibyan.prayer.tone';
  static const _reminder = 'app.tibyan.prayer.reminder';

  bool get _android => native.isAndroid;
  bool get _apple => !_android && adhan.apple;
  bool get _linux => !_android && !_apple && Platform.isLinux;

  /// The muezzin [prayer]'s adhan plays (its own, then the general one,
  /// then the default), or null when none is downloaded.
  String? slugFor(PrayerSettings s, PrayerKind? prayer) => adhanSlugFor(
    s.forPrayer(prayer).muezzin,
    adhan.isInstalled,
    general: s.muezzin,
  );

  /// The files [prayer]'s adhan plays (the cut or the whole adhan, its own
  /// length or the general one, then the salawat when [salawatAfter], then
  /// the dua when chosen), or none when no recording is on the device. No
  /// [prayer]: the general settings. At Fajr, the Fajr recording of that
  /// same muezzin when he has one here.
  Future<List<String>> adhanFiles(
    PrayerSettings s, {
    bool? full,
    PrayerKind? prayer,
    bool salawatAfter = false,
  }) async {
    final slug = slugFor(s, prayer);
    if (slug == null) return const [];
    final whole = full ?? s.forPrayer(prayer).length == AdhanLength.full;
    final name = whole ? 'full.m4a' : 'short.m4a';
    final main =
        (prayer == PrayerKind.fajr ? await adhan.fajrFile(slug, name) : null) ??
        await adhan.fileOf(slug, name);
    if (!await main.exists()) return const [];
    final dua = await adhan.fileOf(duaSlug, 'dua_shaarawy.m4a');
    final salawat = salawatAfter ? await salawatFile(s.salawatReciter) : null;
    return afterAdhanQueue(
      main.path,
      salawat: salawat,
      dua: s.duaAfter && adhan.isInstalled(duaSlug) && await dua.exists()
          ? dua.path
          : null,
      salawatFirst: s.salawatFirst,
    );
  }

  /// The chosen reciter's salawat on the device, or null.
  Future<String?> salawatFile(String reciter) async {
    if (!adhan.isInstalled(reciter)) return null;
    final f = await adhan.fileOf(reciter, salawatFileName(reciter));
    return await f.exists() ? f.path : null;
  }

  /// The salawat's length (read once per file), for «before the adhan».
  Future<Duration?> salawatLength(String reciter) async {
    final path = await salawatFile(reciter);
    if (path == null) return null;
    if (_lengthOf?.$1 == path) return _lengthOf!.$2;
    final d = await m4aDuration(File(path));
    _lengthOf = (path, d);
    return d;
  }

  (String, Duration?)? _lengthOf;

  /// Apple: copies each muezzin's PCM cut where the notification can play
  /// it; its name changes with the muezzin (the system caches sounds by
  /// name). Returns slug → sound name for those downloaded; the sounds of
  /// muezzins no longer used are removed, unless [keepOthers].
  /// [fajr]: the muezzin heard at Fajr, whose Fajr cut comes under
  /// [AdhanDownloads.fajrKey] when he has one here.
  Future<Map<String, String>> _appleSounds(
    Set<String> slugs, {
    String? fajr,
    bool keepOthers = false,
  }) async {
    final out = <String, String>{};
    try {
      final lib = await _libraryDir();
      final dir = Directory(p.join(lib.path, 'Sounds'));
      await dir.create(recursive: true);
      Future<void> put(String key, String name, File source) async {
        try {
          await _copyIfChanged(source, File(p.join(dir.path, name)));
          out[key] = name;
        } on FileSystemException {
          // This one cannot be copied: the others still sound.
        }
      }

      for (final slug in slugs) {
        if (!adhan.isInstalled(slug)) continue;
        await put(
          slug,
          'tibyan_adhan_$slug.caf',
          await adhan.fileOf(slug, 'short.caf'),
        );
      }
      final cut = fajr == null || !adhan.isInstalled(fajr)
          ? null
          : await adhan.fajrFile(fajr, 'short.caf');
      if (cut != null) {
        await put(
          AdhanDownloads.fajrKey(fajr!),
          'tibyan_adhan_${fajr}_fajr.caf',
          cut,
        );
      }
      if (keepOthers) return out;
      await for (final f in dir.list()) {
        final b = p.basename(f.path);
        if (b.startsWith('tibyan_adhan_') && !out.containsValue(b)) {
          await f.delete();
        }
      }
    } catch (_) {}
    return out;
  }

  /// Copies [source] over [target] when there is none, or it is another
  /// recording than the one copied; never leaves half a copy there.
  static Future<void> _copyIfChanged(File source, File target) async {
    final from = await source.stat();
    final to = await target.stat();
    if (to.type == FileSystemEntityType.file &&
        to.size == from.size &&
        !from.modified.isAfter(to.modified)) {
      return;
    }
    final part = await source.copy('${target.path}.part');
    await part.rename(target.path);
  }

  /// The sound of one alert of [prayer] («جرّب الأذان»), leaving those of
  /// the scheduled alerts in place.
  @visibleForTesting
  Future<String?> appleSoundOf(PrayerSettings s, PrayerKind? prayer) async {
    final slug = slugFor(s, prayer);
    if (slug == null) return null;
    final sounds = await _appleSounds(
      {slug},
      fajr: prayer == PrayerKind.fajr ? slug : null,
      keepOthers: true,
    );
    return sounds[AdhanDownloads.fajrKey(slug)] ?? sounds[slug];
  }

  NotificationDetails _details(
    AlertSound sound, {
    required bool reminder,
    String? appleSound,
    required String channelName,
  }) {
    final channel = reminder
        ? _reminder
        : sound == AlertSound.silent
        ? _silent
        : _tone;
    final android = AndroidNotificationDetails(
      channel,
      channelName,
      icon: 'ic_stat_tibyan',
      color: const Color(0xFF0F6660),
      importance: sound == AlertSound.silent ? Importance.low : Importance.high,
      priority: sound == AlertSound.silent ? Priority.low : Priority.high,
      playSound: sound != AlertSound.silent,
      category: AndroidNotificationCategory.reminder,
    );
    final adhanSound = sound == AlertSound.adhan ? appleSound : null;
    final darwin = DarwinNotificationDetails(
      presentSound: sound != AlertSound.silent && adhanSound == null,
      // In the background the alert sounds; in front, the app plays the
      // full adhan itself instead of the cut.
      sound: adhanSound,
    );
    return NotificationDetails(
      android: android,
      iOS: darwin,
      macOS: darwin,
      windows: WindowsNotificationDetails(
        audio: sound == AlertSound.silent
            ? WindowsNotificationAudio.silent()
            : null,
      ),
    );
  }

  /// Plans and schedules every alert again; cancels them all when prayer
  /// times are off. Returns what was planned.
  Future<List<PlannedAlert>> sync(
    PrayerSettings s,
    AppLocalizations l, {
    DateTime? now,
  }) async {
    final when = now ?? DateTime.now();
    final apple = _apple;
    final plan = planAlerts(
      settings: s,
      now: when,
      adhanReady: slugFor(s, null) != null,
      readyFor: (p) => slugFor(s, p) != null,
      limit: apple ? appleMaxPrayerAlerts : null,
      lateFired: readLate?.call() ?? const {},
    );
    if (plan.any((a) => a.late)) {
      await writeLate?.call(
        recordLate(readLate?.call() ?? const {}, plan, when),
      );
    }
    final place = s.place;
    final fln = await plugin();
    final inApp = _linux ? InAppNotices.instance : null;
    inApp?.cancelWhere((id) => id >= prayerIdBase && id < prayerIdLimit);
    if (fln != null && inApp == null) {
      final pending = await fln.pendingNotificationRequests();
      for (final r in pending) {
        if (r.id >= prayerIdBase && r.id < prayerIdLimit ||
            r.id >= salawatAdhanIdBase &&
                r.id < salawatAdhanIdBase + salawatAdhanNativeMax) {
          await fln.cancel(id: r.id);
        }
      }
    }
    var exact = false;
    if (_android) exact = await native.canScheduleExact();
    final natives = <NativeAdhan>[];
    if (place == null || plan.isEmpty) {
      await native.scheduleAdhans(await _extras());
      return plan;
    }
    // Each prayer's own files, volume and Apple sound.
    final files = <PrayerKind, List<String>>{};
    final withSalawat = <PrayerKind, List<String>>{};
    final shortFiles = <PrayerKind, List<String>>{};
    final shortWithSalawat = <PrayerKind, List<String>>{};
    final slugs = <PrayerKind, String?>{};
    // «الصلاة على النبي قبل الأذان»: its own alarm, timed to finish before the
    // adhan starts; an adhan with no time left for it gets it after.
    final length = s.salawatAdhan == SalawatPlacement.off
        ? null
        : await salawatLength(s.salawatReciter);
    final cues = length == null
        ? const <SalawatCue>[]
        : planSalawatBefore(plan, s, length, when);
    final cued = {for (final c in cues) c.adhanAt};
    for (final p in obligatoryPrayers) {
      files[p] = await adhanFiles(s, prayer: p);
      withSalawat[p] = s.salawatFor(p) == SalawatPlacement.off
          ? files[p]!
          : await adhanFiles(s, prayer: p, salawatAfter: true);
      shortFiles[p] = await adhanFiles(s, prayer: p, full: false);
      shortWithSalawat[p] = s.salawatFor(p) == SalawatPlacement.off
          ? shortFiles[p]!
          : await adhanFiles(s, prayer: p, full: false, salawatAfter: true);
      slugs[p] = slugFor(s, p);
    }
    final appleSounds = apple
        ? await _appleSounds({
            ...slugs.values.nonNulls,
          }, fajr: slugs[PrayerKind.fajr])
        : const <String, String>{};
    for (final a in plan) {
      final t = alertTexts(l, a, place);
      final salawatAfter = salawatAfterAdhan(
        s,
        a.prayer,
        // Android checks completion at playback time. A scheduled cue
        // can still be delayed or skipped by the system.
        beforePlayed: !_android && cued.contains(a.at),
      );
      final mine =
          (salawatAfter ? withSalawat[a.prayer] : files[a.prayer]) ??
          const <String>[];
      final slug = slugs[a.prayer];
      final appleSound =
          (slug != null &&
                  a.prayer == PrayerKind.fajr &&
                  a.kind == AlertKind.atTime
              ? appleSounds[AdhanDownloads.fajrKey(slug)]
              : null) ??
          appleSounds[slug];
      if (_android &&
          exact &&
          a.kind == AlertKind.atTime &&
          a.sound == AlertSound.adhan &&
          mine.isNotEmpty) {
        natives.add(
          NativeAdhan(
            id: a.id,
            at: a.at,
            title: t.title,
            body: t.body,
            files: mine,
            payload: alertPayload(a),
            volume: s.forPrayer(a.prayer).adhanVolume,
            stopLabel: l.adhanStop,
            playLabel: l.adhanPlay,
            prayerAt: a.prayerAt,
            shortFiles:
                (salawatAfter ? shortWithSalawat : shortFiles)[a.prayer] ??
                const [],
            salawatCueFor: cued.contains(a.at) ? a.at : null,
            inUse: s.inUse.name,
          ),
        );
        continue;
      }
      if (inApp != null) {
        inApp.schedule(
          InAppNotice(
            id: a.id,
            at: a.at,
            title: t.title,
            body: t.body,
            payload: alertPayload(a),
          ),
        );
        continue;
      }
      if (fln == null) continue;
      var sound = a.sound;
      if (sound == AlertSound.adhan && !apple) sound = AlertSound.tone;
      try {
        await fln.zonedSchedule(
          id: a.id,
          scheduledDate: tz.TZDateTime.from(a.at, tz.UTC),
          notificationDetails: _details(
            sound,
            reminder: a.kind != AlertKind.atTime,
            appleSound: appleSound,
            channelName: a.kind == AlertKind.atTime
                ? l.prayerChannel
                : l.prayerReminderChannel,
          ),
          androidScheduleMode: exact
              ? AndroidScheduleMode.exactAllowWhileIdle
              : AndroidScheduleMode.inexactAllowWhileIdle,
          title: t.title,
          body: t.body,
          payload: alertPayload(a),
        );
      } catch (_) {
        // One alert the system refused: the others still go.
      }
    }
    final salawat = await salawatFile(s.salawatReciter);
    if (salawat != null && cues.isNotEmpty) {
      await _salawatCues(cues, s, l, salawat, fln, exact, natives);
    }
    await native.scheduleAdhans([
      ...natives,
      ...await _extras(),
    ], adhanOn: plansAdhan(plan));
    return plan;
  }

  /// The «before» cues on the platforms that schedule them: Android, an
  /// exact alarm through the adhan service (the adhan's own alarm starts
  /// at its time whatever plays); iOS, a notification with the salawat as
  /// its sound. The desktops and macOS play them from the running app
  /// (`PrayerRuntime`), as they do the adhan.
  Future<void> _salawatCues(
    List<SalawatCue> cues,
    PrayerSettings s,
    AppLocalizations l,
    String salawat,
    FlutterLocalNotificationsPlugin? fln,
    bool exact,
    List<NativeAdhan> natives,
  ) async {
    for (final c in cues) {
      if (_android && exact) {
        natives.add(
          NativeAdhan(
            id: c.id,
            at: c.start,
            title: l.salawatNoticeTitle,
            body: l.salawatAudioName(
              salawatReciterName(l, s.salawatReciter, l.localeName == 'ar'),
            ),
            files: [salawat],
            payload: 'tibyan://prayer',
            volume: s.forPrayer(c.prayer).adhanVolume,
            stopLabel: l.adhanStop,
            playLabel: l.salawatPlay,
            inUse: s.inUse.name,
            quiet: true,
            salawatCueFor: c.adhanAt,
          ),
        );
      } else if (Platform.isIOS &&
          fln != null &&
          c.id < salawatAdhanIdBase + salawatAdhanAppleMax) {
        final sound = await _salawatAppleSound(s.salawatReciter);
        final darwin = DarwinNotificationDetails(
          sound: sound,
          // The in-app cue plays while iOS is in the foreground.
          presentSound: false,
        );
        try {
          await fln.zonedSchedule(
            id: c.id,
            scheduledDate: tz.TZDateTime.from(c.start, tz.UTC),
            notificationDetails: NotificationDetails(iOS: darwin),
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            title: l.salawatNoticeTitle,
            body: l.salawatAudioName(
              salawatReciterName(l, s.salawatReciter, l.localeName == 'ar'),
            ),
            payload: 'tibyan://prayer',
          );
        } catch (_) {}
      }
    }
  }

  /// iOS: the salawat's PCM cut where a notification can play it (the one
  /// the salawat reminder uses).
  Future<String?> _salawatAppleSound(String reciter) async {
    try {
      const name = 'tibyan_salawat.caf';
      final lib = await getLibraryDirectory();
      final dir = Directory(p.join(lib.path, 'Sounds'));
      await dir.create(recursive: true);
      final target = File(p.join(dir.path, name));
      // The chosen reciter's cut replaces an older one.
      final source = await adhan.fileOf(reciter, salawatAppleFileName(reciter));
      if (await source.exists()) await source.copy(target.path);
      return name;
    } catch (_) {
      return null;
    }
  }

  Future<List<NativeAdhan>> _extras() async {
    if (!_android) return const [];
    try {
      return await extraNatives?.call() ?? const [];
    } catch (_) {
      return const [];
    }
  }

  /// How long after «جرّب الأذان» the test alert fires.
  static const testDelay = Duration(seconds: 10);

  /// «جرّب الأذان»: the whole flow of a prayer's adhan, through the same
  /// path as a real alert, [testDelay] from now: the salawat before the
  /// adhan when chosen (it plays first, then the adhan), or the salawat
  /// after it in the reader's order with the dua. Android: the exact
  /// alarm and the adhan service. Apple: a notification with the short
  /// cut as its sound (heard in front too); macOS and the desktops: the
  /// app plays the queue. Returns when it is scheduled.
  /// [prayer]: that prayer's own adhan («جرّب» in its sheet).
  Future<void> testAdhan(
    PrayerSettings s,
    AppLocalizations l, {
    PrayerKind? prayer,
    void Function(String location)? showScene,
  }) async {
    final at = DateTime.now().add(testDelay);
    final placement = prayer == null ? s.salawatAdhan : s.salawatFor(prayer);
    final salawat = placement == SalawatPlacement.off
        ? null
        : await salawatFile(s.salawatReciter);
    final files = [
      if (salawat != null && placement == SalawatPlacement.before) salawat,
      ...await adhanFiles(
        s,
        prayer: prayer,
        salawatAfter: salawat != null && placement == SalawatPlacement.after,
      ),
    ];
    // A test never claims a real prayer time: its own title, the next
    // prayer's scene.
    final place = s.place;
    final scene =
        prayer ??
        (place == null
            ? PrayerKind.maghrib
            : nextPrayer(place, DateTime.now(), s)?.prayer ??
                  PrayerKind.maghrib);
    final title = l.adhanTestBody;
    final slugNow = slugFor(s, prayer);
    final body = slugNow == null
        ? l.soundTone
        : l.adhanByMuezzin(muezzinOf(slugNow).name(l.localeName == 'ar'));
    final payload = 'tibyan://prayer/adhan?p=${scene.name}&test=1';
    // The full-screen scene comes with the test, like the real adhan's.
    if (showScene != null) {
      Timer(testDelay, () => showScene('/prayer/adhan?p=${scene.name}&test=1'));
    }
    if (_android) {
      await native.testAdhan(
        NativeAdhan(
          id: prayerTestId,
          at: at,
          title: title,
          body: body,
          files: files,
          payload: payload,
          volume: s.forPrayer(prayer).adhanVolume,
          stopLabel: l.adhanStop,
        ),
      );
      return;
    }
    if (_apple) {
      // macOS plays the adhan in the app (as the real one does from the
      // runtime's check); the notice comes silent. iOS: the notification's
      // own sound.
      final mac = Platform.isMacOS;
      final fln = await plugin();
      final sound = mac ? null : await appleSoundOf(s, prayer);
      final darwin = DarwinNotificationDetails(
        sound: sound,
        presentSound: !mac,
      );
      await fln?.zonedSchedule(
        id: prayerTestId,
        scheduledDate: tz.TZDateTime.from(at.toUtc(), tz.UTC),
        notificationDetails: NotificationDetails(iOS: darwin, macOS: darwin),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: title,
        body: body,
        payload: payload,
      );
      if (mac) {
        Timer(
          testDelay,
          () => unawaited(_playTest(files, slugNow, s, prayer, title, body)),
        );
      }
      return;
    }
    Timer(
      testDelay,
      () => unawaited(_playTest(files, slugNow, s, prayer, title, body)),
    );
  }

  /// The test's queue played by the app (macOS, the desktops), with its
  /// parts so the scene names each one as it sounds.
  Future<void> _playTest(
    List<String> files,
    String? slug,
    PrayerSettings s,
    PrayerKind? prayer,
    String title,
    String body,
  ) async {
    if (files.isEmpty) return;
    final parts = await adhanPartsOf(files, slug ?? s.muezzin);
    await native.play(
      files,
      title: title,
      body: body,
      volume: s.forPrayer(prayer).adhanVolume,
      parts: parts,
    );
  }
}

/// What each of [files] is, with its length: the dua and the salawat by
/// their file names, the rest the adhan of [slug] (the muezzin the
/// player resolved).
Future<List<AdhanPart>> adhanPartsOf(List<String> files, String slug) async => [
  for (final f in files)
    (
      kind: adhanPartKindOf(f),
      slug: adhanSlugOfFile(f) ?? slug,
      length: await m4aDuration(File(f)),
    ),
];
