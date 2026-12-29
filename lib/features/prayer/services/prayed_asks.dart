import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../l10n/app_localizations.dart';
import '../data/prayer_log_repository.dart';
import '../domain/iqama.dart';
import '../domain/prayed_ask.dart';
import '../domain/prayer_plan.dart';
import '../domain/prayer_settings.dart';
import 'prayer_alarms.dart' show dayPrayerName;
import 'prayer_native.dart';

/// The Apple category of «هل صليت؟» (its «نعم، صليت» action).
const prayedAskCategory = 'prayedAsk';

/// The link of a «هل صليت؟»: its body opens the prayer times over home;
/// [file] is where its «نعم، صليت» is kept when the app is not running.
String prayedAskPayload({
  required PrayerKind prayer,
  required String day,
  String? file,
}) => Uri(
  scheme: 'tibyan',
  host: 'prayer',
  path: '/times',
  queryParameters: {'p': prayer.name, 'day': day, 'q': ?file},
).toString();

/// «نعم، صليت» from a notification: [payload]'s prayer and day added to
/// its queue file, with dart:io only (it may run in the plugin's
/// background isolate, where no other plugin is ready).
bool keepPrayedFromPayload(String? payload) {
  final u = Uri.tryParse(payload ?? '');
  final q = u?.queryParameters;
  final file = q?['q'];
  final day = q?['day'];
  final prayer = q?['p'];
  if (file == null || day == null || prayer == null) return false;
  try {
    File(file).writeAsStringSync(
      '${jsonEncode({'day': day, 'prayer': prayer})}\n',
      mode: FileMode.append,
      flush: true,
    );
    return true;
  } catch (_) {
    return false;
  }
}

/// The plugin's background entry point (iOS, macOS): «نعم، صليت» without
/// opening the app.
@pragma('vm:entry-point')
void prayedAskBackground(NotificationResponse r) {
  if (r.actionId == prayedAskAction) keepPrayedFromPayload(r.payload);
}

/// The marks kept in [file], which is emptied.
List<({String day, String prayer})> drainPrayedFile(File file) {
  if (!file.existsSync()) return const [];
  final lines = file.readAsLinesSync();
  file.writeAsStringSync('');
  return [
    for (final l in lines)
      if (l.trim().isNotEmpty) ...decodePrayedQueue('[$l]'),
  ];
}

/// «هل صليت؟» five minutes after each iqama, and taking in what
/// «نعم، صليت» marked into «صلواتي».
class PrayedAsks {
  PrayedAsks({
    required this.native,
    required this.plugin,
    required this.queueFile,
  });

  final PrayerNative native;
  final Future<FlutterLocalNotificationsPlugin?> Function() plugin;

  /// Where the Apple and Windows «نعم، صليت» is kept until taken in.
  final Future<File?> Function() queueFile;

  @visibleForTesting
  static bool? androidForTest;

  bool get _android => androidForTest ?? Platform.isAndroid;

  Future<List<PrayedAskPlan>> sync(
    List<PlannedAlert> plan,
    IqamaDelays iqama,
    AppLocalizations l, {
    DateTime? now,
    PrayerPlace? place,
    PrayerLogRepository? log,
  }) async {
    var asks = planPrayedAsks(plan, iqama, now ?? DateTime.now());
    if (log != null) asks = await withoutLogged(asks, log);
    if (_android) {
      await native.schedulePrayedAsks([
        for (final a in asks)
          {
            'id': a.id,
            'at': a.at.millisecondsSinceEpoch,
            'day': a.day,
            'prayer': a.prayer.name,
            'title': l.prayedAskTitle(dayPrayerName(l, a.prayer, a.at, place)),
            'body': l.prayedAskBody,
            'yes': l.prayedAskYes,
            'channel': l.prayedAskChannel,
          },
      ]);
      return asks;
    }
    if (Platform.isLinux) return asks;
    final fln = await plugin();
    if (fln == null) return asks;
    final file = (await queueFile())?.path;
    var old = {for (var i = prayedAskIdBase; i < prayedAskIdLimit; i++) i};
    if (Platform.isMacOS || Platform.isIOS) {
      // Each cancel waits for the system's notification service on the main
      // thread; one per possible id held a slow Mac for seconds at launch.
      // Only the ones that exist, then.
      try {
        old = old.intersection({
          for (final r in await fln.pendingNotificationRequests()) r.id,
          for (final r in await fln.getActiveNotifications()) ?r.id,
        });
      } catch (_) {
        // Not told which exist: all of them, as elsewhere.
      }
    }
    for (final id in old) {
      try {
        await fln.cancel(id: id);
      } catch (_) {}
    }
    // Apple keeps the app's 64 soonest pending notifications and drops the
    // rest. The prayer alerts are scheduled first and take up to
    // [appleMaxPrayerAlerts]; the asks get only the slots left, so they
    // cannot push the end of the prayer plan out of the system's window.
    var room = asks.length;
    if (Platform.isMacOS || Platform.isIOS) {
      try {
        final pending = await fln.pendingNotificationRequests();
        final others = pending
            .where((r) => r.id < prayedAskIdBase || r.id >= prayedAskIdLimit)
            .length;
        room = (64 - others).clamp(0, asks.length);
      } catch (_) {
        room = 0;
      }
    }
    for (final a in asks.take(room)) {
      try {
        await fln.zonedSchedule(
          id: a.id,
          scheduledDate: tz.TZDateTime.from(a.at, tz.UTC),
          notificationDetails: NotificationDetails(
            iOS: const DarwinNotificationDetails(
              categoryIdentifier: prayedAskCategory,
            ),
            macOS: const DarwinNotificationDetails(
              categoryIdentifier: prayedAskCategory,
            ),
            windows: WindowsNotificationDetails(
              actions: [
                WindowsAction(
                  content: l.prayedAskYes,
                  arguments: prayedAskAction,
                ),
              ],
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          title: l.prayedAskTitle(dayPrayerName(l, a.prayer, a.at, place)),
          body: l.prayedAskBody,
          payload: prayedAskPayload(prayer: a.prayer, day: a.day, file: file),
        );
      } catch (_) {}
    }
    return asks;
  }

  /// [asks] without the prayers already marked in «صلواتي»: marking one
  /// from the app takes its notification off the schedule (and off the
  /// screen) at once, and it never comes back.
  static Future<List<PrayedAskPlan>> withoutLogged(
    List<PrayedAskPlan> asks,
    PrayerLogRepository log,
  ) async {
    if (asks.isEmpty) return asks;
    final marks = <String, Map<PrayerKind, PrayedHow>>{};
    final out = <PrayedAskPlan>[];
    for (final a in asks) {
      final d = DateTime.tryParse(a.day);
      if (d == null) {
        out.add(a);
        continue;
      }
      final m = marks[a.day] ??= await log.dayMarks(d);
      if (!m.containsKey(a.prayer)) out.add(a);
    }
    return out;
  }

  /// Marks every prayer «نعم، صليت» kept, unless it is already marked
  /// (another way of praying chosen in «صلواتي» stays). Returns how many.
  Future<int> takeIn(PrayerLogRepository log) async {
    final marks = [
      ...await native.drainPrayed(),
      if (await queueFile() case final File f) ...drainPrayedFile(f),
    ];
    var n = 0;
    for (final m in marks) {
      final p = PrayerKind.values.where((k) => k.name == m.prayer).firstOrNull;
      final d = DateTime.tryParse(m.day);
      if (p == null || d == null) continue;
      if ((await log.dayMarks(d)).containsKey(p)) continue;
      await log.mark(d, p, PrayedHow.onTime);
      n++;
    }
    return n;
  }
}
