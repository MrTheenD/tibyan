import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../data/adhan_catalog.dart';
import '../domain/prayer_calc.dart';
import '../domain/prayer_settings.dart';
import '../prayer_providers.dart';
import '../services/prayer_alarms.dart';
import '../services/adhan_presenter.dart';
import '../services/prayer_native.dart';
import '../services/prayer_runtime.dart';
import '../../../core/router/app_router.dart' show openOverHome;
import 'adhan_portrait.dart';
import 'adhan_scene.dart';
import 'prayer_times_screen.dart' show prayerTimesLocation;
import 'prayer_widgets.dart';
import 'salawat_reciter_tile.dart' show salawatReciterName;
import '../../../core/ui/meta_separator.dart';

export 'adhan_scene.dart' show AdhanScene, AdhanBackdrop;

/// The full-screen adhan: the prayer's scene, its name and time, the
/// muezzin, «إيقاف الأذان» and «فتح المواقيت». Opened from the alert (the
/// full adhan starts if its time was within the last minutes and nothing
/// plays yet) or by the app when it starts the adhan itself.
class AdhanScreen extends ConsumerStatefulWidget {
  const AdhanScreen({
    super.key,
    required this.prayer,
    this.at,
    this.test = false,
    this.missed,
    this.missedAt,
  });

  /// An earlier adhan this one replaced (named, info only).
  final PrayerKind? missed;
  final DateTime? missedAt;

  /// «جرّب الأذان»: the scene only, no claim of a prayer time.
  final bool test;

  final PrayerKind prayer;
  final DateTime? at;

  /// How late a tap on the alert still starts the full adhan.
  static const startWithin = Duration(minutes: 10);

  /// With the adhan alone, the scene never stays longer than this: it
  /// leaves when the adhan ends, and this is for a player that never says
  /// so. Longer than every recording (the longest is 254 s;
  /// `tools/prepare_fajr_adhan.py` refuses one over 4:45).
  static const maxShown = Duration(minutes: 5);

  /// With the dua or the salawat after it: the scene stays while they
  /// play, up to their known length and this margin (a stuck player).
  static const followUpMargin = Duration(seconds: 30);

  /// … or this long when the lengths are unknown.
  static const followUpCap = Duration(minutes: 15);

  @override
  ConsumerState<AdhanScreen> createState() => _AdhanScreenState();
}

class _AdhanScreenState extends ConsumerState<AdhanScreen> {
  Timer? _limit;
  Timer? _tick;

  /// Whether the dua or the salawat follows this prayer's adhan.
  bool get _followUp {
    final session = ref.read(prayerNativeProvider).session.value;
    if (session != null) return session.hasFollowUp;
    final s = ref.read(prayerSettingsProvider);
    return s.duaAfter || s.salawatFor(widget.prayer) != SalawatPlacement.off;
  }

  /// [AdhanScreen.maxShown] passed. The adhan alone: closes (and stops) as it
  /// always did. With a follow-up, nothing is cut: the scene stays until
  /// all of it ends ([_onPlaying]), with a cap only for a stuck player.
  void _onLimit() {
    if (ref.read(prayerNativeProvider).toneEnded.value) return;
    if (!_followUp || !ref.read(prayerNativeProvider).playing.value) {
      unawaited(_close());
      return;
    }
    final total = ref.read(prayerNativeProvider).session.value?.total;
    final cap = total == null
        ? AdhanScreen.followUpCap
        : total + AdhanScreen.followUpMargin;
    final left = cap - AdhanScreen.maxShown;
    _limit = Timer(left.isNegative ? Duration.zero : left, () {
      unawaited(_close());
    });
  }

  ValueNotifier<bool>? _playing;
  bool _heard = false;
  bool _closing = false;

  /// Closes the scene when the adhan ends, or after [AdhanScreen.maxShown]
  /// at the latest, on every platform.
  void _onPlaying() {
    final playing = _playing!.value;
    if (playing) _heard = true;
    // Only the fallback tone played: the scene stays until it is closed.
    if (!playing && _heard && !ref.read(prayerNativeProvider).toneEnded.value) {
      unawaited(_close(stopAudio: false));
    }
  }

  /// Stops the adhan (if any) and leaves, as «إيقاف الأذان» does.
  Future<void> _close({bool stopAudio = true}) async {
    if (_closing || !mounted) return;
    _closing = true;
    _limit?.cancel();
    final native = ref.read(prayerNativeProvider);
    // The scene leaves even if the platform side fails to answer.
    try {
      if (stopAudio) await native.stop().timeout(const Duration(seconds: 2));
    } catch (_) {}
    // The scene goes first, then the lock screen: leaving it first sent
    // the app to the background with the scene still open, and reopening
    // the app showed it again, with a button that no longer answered.
    if (mounted) {
      final nav = Navigator.of(context);
      final router = GoRouter.maybeOf(context);
      if (nav.canPop()) {
        nav.pop();
      } else if (router != null) {
        await openOverHome(router, prayerTimesLocation);
      }
    }
    try {
      await native.leaveLockScreen().timeout(const Duration(seconds: 2));
    } catch (_) {}
    // Still here (the route could not leave): the button works again.
    _closing = false;
  }

  /// The adhan the screen follows is on Android, played by the service
  /// which reports each file as it starts (its [AdhanPart] changes the
  /// title, the voice line and the sheikh's photo).
  void _onPart() {
    if (mounted) setState(() {});
  }

  /// The service's current part (Android): read now, as `ref` is not
  /// usable in dispose.
  ValueNotifier<String?>? _part;

  @override
  void dispose() {
    _part?.removeListener(_onPart);
    if (!widget.test) AdhanPresenter.instance?.closed(widget.at);
    _limit?.cancel();
    _tick?.cancel();
    _playing?.removeListener(_onPlaying);
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _limit = Timer(AdhanScreen.maxShown, _onLimit);
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && ref.read(prayerNativeProvider).session.value != null) {
        setState(() {});
      }
    });
    _part = ref.read(prayerNativeProvider).playingPart;
    _part!.addListener(_onPart);
    unawaited(ref.read(prayerNativeProvider).syncPlayingPart());
    _playing = ref.read(prayerNativeProvider).playing..addListener(_onPlaying);
    _heard = _playing!.value;
    // Opened again (the lock screen's link) after the reader stopped it,
    // with nothing playing: the scene does not come back.
    final stopped = ref.read(prayerNativeProvider);
    if (!widget.test && !stopped.playing.value && stopped.stoppedRecently) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => unawaited(_close(stopAudio: false)),
      );
    }
    final at = widget.at;
    if (at != null) {
      final late = DateTime.now().difference(at);
      final native = ref.read(prayerNativeProvider);
      // Android's adhan service is already playing it.
      if (!Platform.isAndroid &&
          !late.isNegative &&
          late < AdhanScreen.startWithin &&
          !native.playing.value &&
          // Stopped moments ago: reopening the screen does not restart it.
          !native.stoppedRecently &&
          PrayerRuntime.instance?.wasPlayed(at) != true) {
        PrayerRuntime.instance?.markPlayed(at);
        final runtime = PrayerRuntime.instance;
        unawaited(
          runtime?.playAdhan(
            widget.prayer,
            salawatAfter: runtime.salawatAfterFor(widget.prayer, at),
          ),
        );
      }
    }
  }

  /// The muezzin this prayer's adhan resolves to (its own, the general
  /// one, then the default).
  String _resolvedSlug(PrayerSettings s) =>
      ref.read(prayerAlarmsProvider).slugFor(s, widget.prayer) ??
      s.forPrayer(widget.prayer).muezzin;

  /// The part sounding now: on Android the service reports each file of
  /// its queue; elsewhere the session counts them from their lengths.
  AdhanPart? _currentPart(PrayerSettings s) {
    final native = ref.read(prayerNativeProvider);
    final file = native.playingPart.value;
    if (file != null) {
      return (
        kind: adhanPartKindOf(file),
        slug: adhanSlugOfFile(file) ?? _resolvedSlug(s),
        length: null,
      );
    }
    return native.session.value?.partAt(DateTime.now());
  }

  /// The prayer's name in the adhan's own phrase: «أذان الجمعة» on Friday.
  String _adhanName(AppLocalizations l, PrayerSettings s) => adhanPrayerName(
    l,
    widget.prayer,
    friday: isFridayAt(widget.missedAt ?? DateTime.now(), s.place),
  );

  /// The scene's heading: the prayer's adhan, or while the dua or the
  /// salawat sounds, its own title (the test shows it too).
  String _title(AppLocalizations l, PrayerSettings s) {
    final kind = _currentPart(s)?.kind;
    return switch (kind) {
      AdhanPartKind.dua => l.adhanDuaTitle(_adhanName(l, s)),
      AdhanPartKind.salawat => l.adhanSalawatTitle,
      _ => widget.test ? l.adhanTestBody : l.adhanOf(_adhanName(l, s)),
    };
  }

  /// Who is heard now: the muezzin the player resolved (this prayer's own,
  /// or the general one, or the default), then the dua or the salawat
  /// while each plays.
  String _voiceLine(AppLocalizations l, PrayerSettings s, bool arabic) {
    final part = _currentPart(s);
    return switch (part?.kind) {
      AdhanPartKind.dua => l.adhanVoiceShaarawy,
      // The reciter the reader chose (Minshawi by default).
      AdhanPartKind.salawat => l.adhanByMuezzin(
        salawatReciterName(l, s.salawatReciter, arabic),
      ),
      _ => l.adhanByMuezzin(
        muezzinOf(part?.slug ?? _resolvedSlug(s)).name(arabic),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(prayerSettingsProvider);
    final native = ref.watch(prayerNativeProvider);
    final scene = AdhanScene.of(widget.prayer);
    final place = s.place;
    final at = widget.at;
    final arabic = l.localeName == 'ar';
    final ink = TextStyle(color: scene.ink);
    return Scaffold(
      backgroundColor: scene.sky3,
      body: Stack(
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(
            child: AdhanBackdrop(
              prayer: widget.prayer,
              hijriDay: hijriOf(
                place == null
                    ? DateTime.now()
                    : placeToday(place, DateTime.now()),
                s.hijriOffset,
              ).hDay,
              night: place == null
                  ? (widget.prayer == PrayerKind.fajr ? .92 : .15)
                  : nightFraction(place, at ?? DateTime.now(), s),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight:
                      MediaQuery.sizeOf(context).height -
                      MediaQuery.paddingOf(context).vertical -
                      64,
                ),
                child: Column(
                  children: [
                    if (place != null)
                      MetaText(
                        '${place.label(arabic)} · ${dateLine(l, placeToday(place, DateTime.now()), s.hijriOffset)}',
                        textAlign: TextAlign.center,
                        style: ink.copyWith(fontSize: 14),
                      ),
                    const SizedBox(height: 56),
                    if (!widget.test)
                      Text(l.adhanNowLabel, style: ink.copyWith(fontSize: 18)),
                    // The part sounding now (the adhan, the dua, the
                    // salawat) sets the heading, the voice line and the
                    // sheikh's photo: the session arrives after the scene
                    // opens, and Android reports each part as it starts.
                    ListenableBuilder(
                      listenable: Listenable.merge([
                        native.session,
                        native.playingPart,
                      ]),
                      builder: (context, _) {
                        final part = _currentPart(s);
                        return Column(
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                _title(l, s),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: scene.title,
                                  fontSize: 54,
                                  height: 1.2,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (!widget.test && at != null && place != null)
                              Text(
                                formatPrayerTime(l, at, place),
                                style: ink.copyWith(
                                  fontSize: 40,
                                  fontWeight: FontWeight.w300,
                                ),
                              ),
                            Text(
                              key: const ValueKey('adhan-voice'),
                              _voiceLine(l, s, arabic),
                              style: ink.copyWith(fontSize: 14),
                            ),
                            if (!widget.test && widget.missed != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 14),
                                child: Text(
                                  l
                                      .adhanMissedEarlier(
                                        dayPrayerName(
                                          l,
                                          widget.missed!,
                                          widget.missedAt ?? DateTime.now(),
                                          place,
                                        ),
                                        widget.missedAt != null && place != null
                                            ? formatPrayerTime(
                                                l,
                                                widget.missedAt!,
                                                place,
                                              )
                                            : '',
                                      )
                                      .replaceAll(' ()', ''),
                                  key: const ValueKey('adhan-missed'),
                                  textAlign: TextAlign.center,
                                  style: ink.copyWith(fontSize: 13),
                                ),
                              ),
                            // The sheikh sounding now (the muezzin,
                            // al-Sha'rawi for the dua, al-Minshawi for the
                            // salawat), above the buttons.
                            SizedBox(
                              height: 186,
                              child: Center(
                                child: AdhanPortrait(
                                  key: const ValueKey('adhan-portrait'),
                                  kind: part?.kind ?? AdhanPartKind.adhan,
                                  adhanSlug: part?.slug ?? _resolvedSlug(s),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    ValueListenableBuilder<bool>(
                      valueListenable: native.playing,
                      builder: (context, playing, _) => FilledButton(
                        key: const ValueKey('adhan-stop'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(56),
                          backgroundColor: scene.accent,
                          foregroundColor: const Color(0xFF17130C),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        // Always enabled: over the lock screen the app may
                        // not know yet that the service plays.
                        onPressed: _close,
                        child: Text(
                          l.adhanStop,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      key: const ValueKey('adhan-open-times'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        foregroundColor: const Color(0xFFF6F1E8),
                        backgroundColor: Colors.black.withValues(alpha: .18),
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: .4),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      onPressed: () async {
                        await native.leaveLockScreen(open: true);
                        if (!context.mounted) return;
                        // Over home: back returns to Tibyan, not out of it.
                        await openOverHome(
                          GoRouter.of(context),
                          prayerTimesLocation,
                        );
                      },
                      child: Text(l.adhanOpenTimes),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
