import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/downloads/download_notices_host.dart' show appMessengerKey;
import '../../core/router/app_router.dart';
import '../../core/settings/settings_controller.dart';
import '../../l10n/app_localizations.dart';
import '../audio/recitation.dart';
import '../adhkar/domain/adhkar_health.dart' show adhkarHealthProvider;
import '../khatma/khatma_providers.dart';
import '../mushaf/mushaf_providers.dart';
import '../prayer/services/prayer_runtime.dart' show prayerNativeProvider;
import '../mushaf/presentation/widgets/illuminated_frame.dart'
    show NumberFormatter;
import 'data/signals_reader.dart';
import 'domain/feature_routes.dart';
import 'domain/notice_plan.dart';
import 'domain/signals.dart';
import 'domain/suggestion.dart';
import 'domain/suggestion_routes.dart';
import 'presentation/suggestion_text.dart';
import 'suggestion_merge.dart';
import 'suggestion_providers.dart';
import '../../core/ui/app_toast.dart';

/// The one suggestion notification's id.
const suggestionNoticeId = 7800;

/// The Android channel of the suggestion notification.
const suggestionChannelId = 'app.tibyan.suggestions';

/// Keeps the suggestions' quiet work going while the app runs: notes the
/// features used (by the screens opened and the surah listened to), and
/// plans the day's single notification, at launch, on resume and when its
/// switch changes. All on the device.
class SuggestionRuntime {
  SuggestionRuntime(this.container);

  final ProviderContainer container;
  AppLifecycleListener? _life;
  String? _lastLocation;
  int? _lastSurah;

  void start() {
    final router = container.read(appRouterProvider);
    router.routerDelegate.addListener(() => _onRoute(router));
    container.listen(recitationProvider, (_, s) {
      if (!s.active || s.surah == _lastSurah) return;
      _lastSurah = s.surah;
      _note(FeatureId.listenSurah(s.surah));
    });
    container.listen(suggestionsNotifyProvider, (_, _) => unawaited(plan()));
    _life = AppLifecycleListener(
      onResume: () {
        unawaited(checkAdhan());
        unawaited(checkAdhkar());
        unawaited(plan());
      },
    );
    unawaited(checkAdhan());
    unawaited(checkAdhkar());
    unawaited(plan());
  }

  /// «صحة الأذكار»: like the adhan's, a problem posts its native notice
  /// (once a day), and the last one fixed shows «تمّ».
  Future<void> checkAdhkar() async {
    try {
      container.invalidate(adhkarHealthProvider);
      final h = await container.read(adhkarHealthProvider.future);
      final blocked = h?.blocking != null;
      if (blocked) {
        await container.read(prayerNativeProvider).adhkarHealthNotice();
      } else if (_adhkarBlocked) {
        final l = lookupAppLocalizations(
          container.read(settingsProvider).resolvedLocale,
        );
        appMessengerKey.currentState?.showSnackBar(
          appToast(content: Text(l.sgAdhkarFixed)),
        );
      }
      _adhkarBlocked = blocked;
    } catch (e) {
      debugPrint('adhkar health: $e');
    }
  }

  bool _adhkarBlocked = false;

  bool _adhanBlocked = false;

  /// «صحة الأذان»: reads the checks again; a problem posts the native
  /// notice (once a day), and the last one fixed shows «تمّ».
  Future<void> checkAdhan() async {
    try {
      container.invalidate(adhanHealthProvider);
      final h = await container.read(adhanHealthProvider.future);
      final blocked = h?.blocking != null;
      if (blocked) {
        await container.read(prayerNativeProvider).adhanHealthNotice();
      } else if (_adhanBlocked) {
        final l = lookupAppLocalizations(
          container.read(settingsProvider).resolvedLocale,
        );
        appMessengerKey.currentState?.showSnackBar(
          appToast(content: Text(l.sgAdhanFixed)),
        );
      }
      if (blocked != _adhanBlocked) {
        container.read(suggestionsRefreshProvider.notifier).bump();
      }
      _adhanBlocked = blocked;
    } catch (e) {
      debugPrint('adhan health: $e');
    }
  }

  void dispose() => _life?.dispose();

  void _onRoute(GoRouter router) {
    final uri = topLocation(router.routerDelegate.currentConfiguration);
    final at = uri.toString();
    if (at == _lastLocation) return;
    _lastLocation = at;
    for (final f in featuresAt(uri)) {
      _note(f);
    }
  }

  void _note(String id) => unawaited(
    container.read(suggestionStoreProvider).noteFeature(id).catchError((_) {}),
  );

  /// A home screen widget opened the app.
  void widgetOpened() => _note(FeatureId.widget);

  /// Plans (or cancels) the day's notification, or merges it into the
  /// wird reminder.
  Future<void> plan() async {
    try {
      final scheduler = container.read(reminderSchedulerProvider);
      final enabled = container.read(suggestionsNotifyProvider);
      final merge = container.read(suggestionWirdLineProvider.notifier);
      final before = container.read(suggestionWirdLineProvider);
      if (!enabled) {
        await scheduler.cancelOnce(suggestionNoticeId);
        merge.set(null);
        if (before != null) {
          await container.read(khatmaServiceProvider).refresh();
        }
        return;
      }
      final list = noticeCandidates(
        await container.read(suggestionsProvider.future),
      );
      final now = container.read(suggestionClockProvider)();
      final reader = await container.read(signalsReaderProvider.future);
      final month = await reader.sessionsSince(
        now.subtract(const Duration(days: 30)),
      );
      final khatma = await container.read(khatmaStatusProvider.future);
      final plan = planNotice(
        now: now,
        enabled: enabled,
        hasSuggestion: list.isNotEmpty,
        usualMinute: SignalsReader.usualMinute(month),
        wirdMinute: khatma?.row.reminderTime,
      );
      final l = lookupAppLocalizations(
        container.read(settingsProvider).resolvedLocale,
      );
      final surahs = await container.read(surahsProvider.future);
      final digits = NumberFormatter(Locale(l.localeName));
      String surah(int id) {
        if (id < 1 || id > surahs.length) return digits(id);
        final r = surahs[id - 1];
        return l.localeName == 'ar' ? r.nameAr : r.nameEn;
      }

      switch (plan) {
        case NoNotice():
          await scheduler.cancelOnce(suggestionNoticeId);
          merge.set(null);
        case MergeWithWird():
          await scheduler.cancelOnce(suggestionNoticeId);
          final t = suggestionTextOf(l, digits, surah, list.first);
          merge.set(t.title);
        case SeparateNotice(:final at):
          merge.set(null);
          final s = list.first;
          final t = suggestionTextOf(l, digits, surah, s);
          await scheduler.scheduleOnce(
            id: suggestionNoticeId,
            at: at,
            title: t.title,
            body: t.body,
            payload: suggestionNotificationLink(s.route),
            channel: l.sgNotifyChannel,
            channelId: suggestionChannelId,
          );
      }
      if (before != container.read(suggestionWirdLineProvider)) {
        await container.read(khatmaServiceProvider).refresh();
      }
    } catch (e) {
      debugPrint('suggestions: $e');
    }
  }
}

/// The suggestions the day's notification may carry: not «الأذان» (it has
/// its own native notice), nor «بين الأذان والإقامة», true only for the
/// minutes after an adhan, never at the reading time hours later.
List<Suggestion> noticeCandidates(List<Suggestion> all) => [
  for (final s in all)
    if (s.kind != SuggestionKind.adhanHealth &&
        s.kind != SuggestionKind.adhanIqama)
      s,
];

/// The location on top: a pushed screen's own, not the one under it
/// (`RouteMatchList.uri` stays on the last `go`, so pushed screens such as
/// the tafsir were never counted as used).
@visibleForTesting
Uri topLocation(RouteMatchList config) {
  if (config.isEmpty) return config.uri;
  final last = config.last;
  return last is ImperativeRouteMatch ? last.matches.uri : config.uri;
}
