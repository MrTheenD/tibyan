import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/ui/look_kit.dart';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../core/db/content_database.dart';
import '../../core/router/cover_observer.dart';
import '../../core/settings/app_settings.dart';
import '../../core/settings/settings_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../audio/recitation.dart';
import '../khatma/domain/khatmah.dart' show EntryPoint;
import '../khatma/domain/reading_tracker.dart';
import '../khatma/khatma_providers.dart';
import '../mushaf/data/mushaf_repository.dart';
import '../mushaf/mushaf_providers.dart';
import '../mushaf/presentation/mushaf_screen.dart' show surahName;
import '../mushaf/presentation/navigation.dart';
import '../mushaf/presentation/reading_place.dart';
import '../mushaf/presentation/widgets/illuminated_frame.dart'
    show NumberFormatter;
import '../mushaf/presentation/widgets/verse_glow.dart';
import '../sajdah/sajdah_card.dart';
import '../sajdah/sajdah_positions.dart';

/// Every verse, by its row id (1 = al-Fatiha 1 … 6236 = an-Nas 6).
final verseByIdProvider = FutureProvider.family<AyahRow, int>(
  (ref, id) => ref.watch(mushafRepositoryProvider).ayahById(id),
);

/// How many verses there are (6236).
const verseCount = 6236;

/// The largest font size, between [min] and [max], at which [text] fits in
/// [box] (rtl, KFGQPC Hafs). Long verses get [min] and scroll.
double fitFontSize(
  String text,
  Size box, {
  double min = 28,
  double max = 120,
  double height = 1.9,
  TextScaler scaler = TextScaler.noScaling,
}) {
  bool fits(double size) {
    final p = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'UthmanicHafs',
          fontSize: size,
          height: height,
        ),
      ),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
      textScaler: scaler,
    )..layout(maxWidth: box.width);
    final ok = p.height <= box.height;
    p.dispose();
    return ok;
  }

  if (!fits(min)) return min;
  var lo = min, hi = max;
  while (hi - lo > 1) {
    final mid = (lo + hi) / 2;
    fits(mid) ? lo = mid : hi = mid;
  }
  return lo;
}

/// «آية آية»: reading for older eyes. The phone turns sideways and each
/// screen holds one verse, as large as it fits; a swipe or the big
/// buttons go to the next or the previous verse. The verse can be heard,
/// and while the recitation plays the screen follows it. Leaving goes back
/// to the mushaf at the last verse shown. The text is the Hafs text.
class OneVerseScreen extends ConsumerStatefulWidget {
  const OneVerseScreen({
    super.key,
    required this.surah,
    required this.ayah,
    this.entry = EntryPoint.other,
    this.jump = false,
    this.visitId,
    this.glow = false,
  });

  /// A visit carried over from the page view: the saved position stays
  /// where it is ([ReadingPlaces]).
  final bool jump;

  /// Which visit it is ([ReadingPlace.visitId]).
  final int? visitId;

  /// The verse was looked for: it glows on arrival ([VerseGlow]).
  final bool glow;

  final int surah;
  final int ayah;

  /// Where the reading was opened from (see [MushafScreen.entry]).
  final EntryPoint entry;

  @override
  ConsumerState<OneVerseScreen> createState() => _OneVerseScreenState();
}

class _OneVerseScreenState extends ConsumerState<OneVerseScreen> {
  PageController? _controller;
  int _id = 1;

  /// Turns to the next verse by itself (no recitation playing).
  Timer? _auto;

  /// The verse the screen is turning to because the recitation got there
  /// (not the reader): its sajdah card is the recitation's own.
  int? _following;

  /// The steps the auto-turn button goes through, in seconds (0: off).
  static const autoSteps = [0, 10, 20, 30, 60];

  /// The reader's own choice, put back on leaving.
  late final bool _keepScreenOn = ref.read(settingsProvider).keepScreenOn;

  /// Counts each verse read (after its share of a page's time) for the
  /// khatma, and the time spent reading.
  late final ReadingTracker _tracker;
  late final AppLifecycleListener _lifecycle;
  Route<dynamic>? _route;

  late final ReadingPlace _place;

  /// The saved position was read, and this is a visit away from it.
  bool _visitKnown = false;

  /// The verse (its row id) that glows, until the first touch or turn.
  int? _glow;

  /// See the page view's: a recitation playing elsewhere leads again once
  /// it comes to the verse shown.
  bool _detached = false;

  /// «تابع من هنا»: the verse shown becomes the reading position.
  void _continueHere() {
    unawaited(HapticFeedback.selectionClick());
    setState(() => _place.visiting = false);
    unawaited(_shown(_id));
  }

  /// «ارجع لموضعي»: the saved verse, read on from.
  Future<void> _goToSaved() async {
    _detached = ref.read(recitationProvider).active;
    final saved = await savedPlace(
      ProviderScope.containerOf(context, listen: false),
    );
    if (saved == null || !mounted) return;
    final row = await ref
        .read(mushafRepositoryProvider)
        .ayah(saved.row.surah, saved.row.ayah);
    if (!mounted) return;
    _tracker.onlyAfterVerse = null;
    setState(() {
      _place.visiting = false;
      _glow = null;
    });
    final pages = _controller;
    if (pages == null || !pages.hasClients || row.id == _id) return;
    // A return, not a verse read on to: no sajdah card for it.
    _following = row.id;
    pages.jumpToPage(row.id - 1);
  }

  @override
  void initState() {
    super.initState();
    _place = ReadingPlace(
      ref.read(readingPlacesProvider),
      visiting: widget.jump,
      visitId: widget.visitId,
    );
    // Sideways, the whole screen for the verse.
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    unawaited(WakelockPlus.enable().catchError((_) {}));
    _keepScreenOn; // read now: ref is not usable in dispose
    // The tracker's callbacks also run from dispose, when ref is no longer
    // usable: they read through the container.
    final c = ProviderScope.containerOf(context, listen: false);
    final service = ref.read(khatmaServiceProvider);
    String edition() => c.read(editionProvider).name;
    _tracker = ReadingTracker(
      mode: 'verse',
      onPageRead: (_) {},
      onVersesRead: (r) => unawaited(
        service
            .versesRead(r, entry: widget.entry, edition: edition())
            .catchError((_) {}),
      ),
      onSessionEnd: (s) => unawaited(
        service.sessionEnded(s, entry: widget.entry).catchError((_) {}),
      ),
      verseWeight: (id) =>
          c.read(quranIndexProvider).value?.weight(id) ?? 1 / 15,
      minDwell: Duration(
        seconds: ref.read(settingsProvider).readingSpeed.secondsPerPage,
      ),
    );
    ref.read(quranIndexProvider.future).ignore();
    _lifecycle = AppLifecycleListener(
      onHide: _tracker.end,
      onShow: () => _tracker.showVerse(_id, edition: edition()),
    );
    _open();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null && route != _route) {
      if (_route != null) coverObserver.unsubscribe(_route!);
      _route = route;
      coverObserver.subscribe(route, _tracker.freeze);
    }
  }

  /// Verse [id] is on screen: the tracker waits on it, and it is the last
  /// place read (as the page view keeps it).
  Future<void> _shown(int id) async {
    final edition = ref.read(editionProvider);
    _tracker.showVerse(id, edition: edition.name);
    try {
      final row = await ref.read(verseByIdProvider(id).future);
      if (!mounted) return;
      final page = await ref.read(
        versePageProvider((row.surah, row.number)).future,
      );
      if (!mounted || id != _id || !_place.maySave) return;
      _place.moved();
      await ref
          .read(userDatabaseProvider)
          .savePosition(
            edition: edition.name,
            view: 'verse',
            surah: row.surah,
            ayah: row.number,
            page: page,
          );
    } catch (_) {
      // The position stays where it was.
    }
  }

  /// (Re)starts the auto-turn wait for the verse now shown.
  void _restartAuto() {
    _auto?.cancel();
    final seconds = ref.read(settingsProvider).oneVerseAutoSeconds;
    if (seconds <= 0) return;
    // The sajdah card holds the auto-turn; it starts again once it closes.
    if (ref.read(sajdahCardProvider) != null) return;
    _auto = Timer(Duration(seconds: seconds), () {
      if (!mounted) return;
      // The recitation leads while it plays.
      if (ref.read(recitationProvider).playing) return _restartAuto();
      if (_id < verseCount) _go(1);
    });
  }

  void _cycleAuto() {
    final now = ref.read(settingsProvider).oneVerseAutoSeconds;
    final i = autoSteps.indexOf(now);
    final next = autoSteps[(i + 1) % autoSteps.length];
    unawaited(ref.read(settingsProvider.notifier).setOneVerseAutoSeconds(next));
    // The setting is written; the timer follows the new value.
    Future<void>.microtask(_restartAuto);
  }

  Future<void> _open() async {
    final row = await ref
        .read(mushafRepositoryProvider)
        .ayah(widget.surah, widget.ayah);
    if (!mounted) return;
    var away = false;
    if (widget.jump) {
      _detached = ref.read(recitationProvider).active;
      final container = ProviderScope.containerOf(context, listen: false);
      final saved = await savedPlace(container);
      final page = await container.read(
        versePageProvider((row.surah, row.number)).future,
      );
      if (!mounted) return;
      away = saved != null && saved.page != page;
    }
    setState(() {
      _place.visiting = away;
      _visitKnown = true;
      _glow = widget.glow ? row.id : null;
      _id = row.id;
      _controller = PageController(initialPage: row.id - 1);
    });
    if (widget.entry.countsOnlyAfterLanding) _tracker.onlyAfterVerse = row.id;
    unawaited(_shown(row.id));
    _restartAuto();
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations(const []);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    if (!_keepScreenOn) {
      unawaited(WakelockPlus.disable().catchError((_) {}));
    }
    _auto?.cancel();
    _lifecycle.dispose();
    if (_route != null) coverObserver.unsubscribe(_route!);
    _tracker.end();
    _place.dispose();
    _controller?.dispose();
    super.dispose();
  }

  /// The reader (a swipe, the arrows, the auto-turn) came to verse [id]:
  /// after a verse of prostration, with the timer on, the sajdah card
  /// shows. Not when the recitation leads (its own card shows at the
  /// verse's end).
  Future<void> _sajdahAfterMove(int id, {required bool followed}) async {
    if (followed || !ref.read(settingsProvider).sajdahTimer) return;
    if (ref.read(recitationProvider).playing) return;
    final positions = await ref.read(hafsSajdahPositionsProvider.future);
    if (!mounted) return;
    final row = await ref.read(verseByIdProvider(id).future);
    if (!mounted || id != _id || ref.read(recitationProvider).playing) return;
    final sajdah = positions.before(row.surah, row.number);
    if (sajdah == null || ref.read(sajdahCardProvider)?.verse == sajdah) {
      return;
    }
    ref.read(sajdahCardProvider.notifier).show(sajdah, SajdahFrom.reading);
  }

  void _go(int by) {
    final next = (_id + by).clamp(1, verseCount);
    final pages = _controller;
    if (pages == null || !pages.hasClients) return;
    pages.animateToPage(
      next - 1,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _leave() async {
    final row = ref.read(verseByIdProvider(_id)).value;
    if (row == null) {
      if (mounted) Navigator.of(context).maybePop();
      return;
    }
    await openVerse(
      context,
      ref,
      surah: row.surah,
      ayah: row.number,
      visit: _place.visiting,
      visitId: _place.visitId,
      replace: context.canPop(),
    );
  }

  void _listen(AyahRow row) {
    final r = ref.read(recitationProvider);
    final c = ref.read(recitationProvider.notifier);
    if (r.active && r.surah == row.surah && r.ayah == row.number) {
      unawaited(c.toggle());
      return;
    }
    // From this verse on; the screen follows the recitation.
    unawaited(c.play(row.surah, from: row.number));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    // Follow the recitation: the verse being recited is the one shown.
    ref.listen(recitationProvider, (before, now) {
      final a = now.ayah;
      if (!now.active || a == null) return;
      if (before?.ayah == a && before?.surah == now.surah) return;
      unawaited(() async {
        final row = await ref.read(mushafRepositoryProvider).ayah(now.surah, a);
        final pages = _controller;
        if (!mounted || pages == null || !pages.hasClients) return;
        if (row.id == _id) _detached = false;
        if (row.id != _id && !_detached) {
          _following = row.id;
          pages.animateToPage(
            row.id - 1,
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeInOut,
          );
        }
      }());
    });

    // While the sajdah card is up, the auto-turn waits; it starts again
    // when the card closes.
    ref.listen(sajdahCardProvider, (before, now) {
      if (now != null) {
        _auto?.cancel();
      } else if (before != null) {
        _restartAuto();
      }
    });

    final c = _controller;
    _tracker.minDwell = Duration(
      seconds: ref
          .watch(settingsProvider.select((s) => s.readingSpeed))
          .secondsPerPage,
    );
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) {
        _tracker.touch();
        if (_glow != null) setState(() => _glow = null);
      },
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) unawaited(_leave());
        },
        child: Scaffold(
          backgroundColor: t.paper,
          body: Stack(
            children: [
              const Positioned.fill(child: LookBackground()),
              Positioned.fill(
                child: c == null
                    ? Center(
                        child: CircularProgressIndicator(
                          semanticsLabel: l.loadingLabel,
                        ),
                      )
                    : CallbackShortcuts(
                        bindings: {
                          const SingleActivator(
                            LogicalKeyboardKey.arrowLeft,
                          ): () =>
                              _go(1),
                          const SingleActivator(
                            LogicalKeyboardKey.arrowRight,
                          ): () =>
                              _go(-1),
                          const SingleActivator(LogicalKeyboardKey.escape):
                              _leave,
                        },
                        child: Focus(
                          autofocus: true,
                          child: Column(
                            children: [
                              Expanded(
                                child: Directionality(
                                  // Verses run from right to left: the next is on the left.
                                  textDirection: TextDirection.rtl,
                                  child: PageView.builder(
                                    controller: c,
                                    itemCount: verseCount,
                                    onPageChanged: (i) {
                                      // Pages passed on the way to the recited verse
                                      // are the recitation's too.
                                      final followed = _following != null;
                                      if (_following == i + 1) {
                                        _following = null;
                                      }
                                      setState(() {
                                        _id = i + 1;
                                        _glow = null;
                                      });
                                      unawaited(_shown(i + 1));
                                      _restartAuto();
                                      unawaited(
                                        _sajdahAfterMove(
                                          i + 1,
                                          followed: followed,
                                        ),
                                      );
                                    },
                                    itemBuilder: (context, i) => _VersePage(
                                      id: i + 1,
                                      glow: _glow == i + 1,
                                      onListen: _listen,
                                      onAuto: _cycleAuto,
                                      onNext: () => _go(1),
                                      onPrevious: () => _go(-1),
                                      onLeave: _leave,
                                    ),
                                  ),
                                ),
                              ),
                              if (_place.visiting && _visitKnown)
                                ListenableBuilder(
                                  listenable: _place.changes,
                                  builder: (_, _) => _place.barClosed
                                      ? const SizedBox.shrink()
                                      : SafeArea(
                                          top: false,
                                          child: VisitBar(
                                            onReturn: _goToSaved,
                                            onContinue: _continueHere,
                                            onClose: _place.closeBar,
                                          ),
                                        ),
                                ),
                            ],
                          ),
                        ),
                      ),
              ),
              // The sajdah card, over the verse.
              const SajdahCardLayer(),
            ],
          ),
        ),
      ),
    );
  }
}

class _VersePage extends ConsumerWidget {
  const _VersePage({
    required this.id,
    required this.onListen,
    required this.onAuto,
    required this.onNext,
    required this.onPrevious,
    required this.onLeave,
    this.glow = false,
  });

  final int id;
  final bool glow;
  final void Function(AyahRow row) onListen;

  /// Steps the auto-turn through off, 10, 20, 30 and 60 seconds.
  final VoidCallback onAuto;
  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    final row = ref.watch(verseByIdProvider(id)).value;
    final surahs = ref.watch(surahsProvider).value;
    final digits = NumberFormatter(Localizations.localeOf(context));
    final riwaya = ref.watch(editionProvider).isRiwaya;
    if (row == null) return const SizedBox.shrink();
    final r = ref.watch(recitationProvider);
    final playing =
        r.active && r.playing && r.surah == row.surah && r.ayah == row.number;
    final auto = ref.watch(
      settingsProvider.select((s) => s.oneVerseAutoSeconds),
    );
    final name = surahs == null
        ? ''
        : surahName(context, surahs[row.surah - 1]);

    Widget big(IconData icon, String label, VoidCallback? onTap) => Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: SizedBox(
        width: 72,
        height: 72,
        child: IconButton.filledTonal(
          onPressed: onTap,
          iconSize: 40,
          tooltip: label,
          icon: Icon(icon),
        ),
      ),
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Column(
          children: [
            // Where this verse is, in large print.
            Row(
              children: [
                big(
                  Icons.close,
                  MaterialLocalizations.of(context).closeButtonTooltip,
                  onLeave,
                ),
                Expanded(
                  child: Column(
                    children: [
                      // One line, made smaller rather than broken.
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${l.surahWord(name)} | ${digits(row.number)}',
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: t.goldText,
                          ),
                        ),
                      ),
                      if (riwaya)
                        Text(
                          l.hafsTextNote,
                          style: TextStyle(fontSize: 14, color: t.muted),
                        ),
                    ],
                  ),
                ),
                // Auto-turn: off, or the seconds each verse stays.
                Semantics(
                  button: true,
                  label: auto == 0
                      ? l.oneVerseAutoOff
                      : l.oneVerseAutoOn(auto, digits(auto)),
                  excludeSemantics: true,
                  child: SizedBox(
                    height: 72,
                    child: FilledButton.tonalIcon(
                      onPressed: onAuto,
                      // Tonal, not the style's solid control colour.
                      style: FilledButton.styleFrom(
                        backgroundColor: Theme.of(context)
                            .colorScheme
                            .secondaryContainer,
                        foregroundColor: Theme.of(context)
                            .colorScheme
                            .onSecondaryContainer,
                      ),
                      icon: Icon(
                        auto == 0 ? Icons.timer_off_outlined : Icons.timer,
                        size: 32,
                      ),
                      label: Text(
                        auto == 0
                            ? l.oneVerseAutoShort
                            : l.secondsShort(digits(auto)),
                        style: const TextStyle(fontSize: 20),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                big(
                  playing ? Icons.pause : Icons.play_arrow,
                  playing ? l.pause : l.listen,
                  () => onListen(row),
                ),
              ],
            ),
            Expanded(
              child: Row(
                children: [
                  // Right: back to the verse before (reading order). The
                  // chevrons mirror in Arabic: chevron_left points right.
                  big(
                    Icons.chevron_left,
                    l.previousVerse,
                    id > 1 ? onPrevious : null,
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, box) {
                        final text = '${row.displayBody} ${row.displayNumber}';
                        final scaler = MediaQuery.textScalerOf(context);
                        final size = fitFontSize(
                          text,
                          Size(box.maxWidth - 16, box.maxHeight - 8),
                          scaler: scaler,
                        );
                        return Stack(
                          children: [
                            if (glow)
                              const Positioned.fill(child: VerseGlow.box()),
                            Center(
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                child: Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(text: '${row.displayBody} '),
                                      TextSpan(
                                        text: row.displayNumber,
                                        style: TextStyle(color: t.marker),
                                      ),
                                    ],
                                  ),
                                  textDirection: TextDirection.rtl,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'UthmanicHafs',
                                    fontSize: size,
                                    height: 1.9,
                                    color: t.ink,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  big(
                    Icons.chevron_right,
                    l.nextVerse,
                    id < verseCount ? onNext : null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
