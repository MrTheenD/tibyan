import '../../tafsir/tafsir_screen.dart';

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;

import '../../khatm_dua/khatm_dua.dart';
import '../../../core/review/review_prompt.dart';
import '../../../core/ui/app_toast.dart';
import '../../../core/ui/meta_separator.dart';
import '../../../core/ui/on_screen.dart';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/interface_style.dart';
import '../../../core/ui/look_kit.dart';
import '../../../core/ui/hover_halo.dart';

import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../core/db/content_database.dart';
import '../../../core/db/user_database.dart';
import '../../../core/settings/app_settings.dart';
import '../../../core/settings/settings_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/reveal.dart';
import '../../../l10n/app_localizations.dart';
import '../../audio/floating_player.dart';
import '../../audio/player_bar.dart';
import '../../audio/recitation.dart';
import '../../hifz/data/hifz_repository.dart';
import '../../hifz/data/memorize_prefs.dart';
import '../../hifz/domain/memorize_session.dart';
import '../../hifz/presentation/memorize_voice.dart';
import '../../tasmee/data/tasmee_backend.dart';
import '../../tasmee/data/tilawa_model_manager.dart';
import '../../tasmee/data/tasmee_settings.dart';
import '../../tasmee/data/model_auto_updater.dart';
import '../../tasmee/data/tasmee_words_repository.dart';
import '../../tasmee/domain/expected_words.dart';
import '../../tasmee/domain/recitation_range.dart';
import '../../tasmee/domain/tasmee_session_request.dart';
import '../../tasmee/presentation/tasmee_session_controller.dart';
import '../../tasmee/presentation/tasmee_style.dart';
import '../../hifz/data/recitation_service.dart';
import '../../hifz/domain/recitation_record.dart';
import '../../hifz/presentation/mastery_line.dart';
import '../../hifz/domain/recitation_test.dart';
import '../../hifz/domain/strength.dart';
import '../../hifz/hifz_providers.dart';
import '../../hifz/presentation/hifz_sheets.dart';
import '../../hifz/presentation/similar_sheet.dart';
import '../../word_study/data/word_study_repository.dart';
import '../../word_study/word_pick.dart';
import '../../word_study/word_study_providers.dart';
import '../../word_study/word_study_sheet.dart';
import '../../khatma/domain/khatmah.dart' show EntryPoint;
import 'continue_snapshot.dart';
import '../../khatma/domain/reading_tracker.dart';
import '../../../core/router/cover_observer.dart';
import '../../../core/router/app_back_scope.dart';
import '../../khatma/khatma_providers.dart';
import '../../khatma/presentation/journal_screen.dart';
import '../../khatma/data/activity_repository.dart' show reflectionVerses;
import '../../khatma/presentation/reader_khatma.dart';
import '../../../core/ui/size_reporter.dart';
import '../data/mushaf_repository.dart';
import '../data/tajweed.dart';
import '../data/riwaya_data.dart';
import '../data/writing_lines.dart';
import '../../share_image/share_preview_screen.dart';
import '../../share_video/share_video_screen.dart';
import '../../print/print_page.dart';
import '../../print/print_scope.dart';
import '../../print/print_screen.dart';
import '../../print/scope_sheet.dart';
import '../../reading/under_verse.dart';
import '../../sajdah/sajdah_card.dart';
import '../../sajdah/sajdah_positions.dart';
import '../mushaf_providers.dart';
import 'download_screen.dart';
import '../../../core/ui/responsive.dart';
import 'page_spreads.dart';
import 'reading_place.dart';
import 'widgets/page_turn_effect.dart';
import 'widgets/page_zoom.dart';
import 'mushaf_zoom_memory.dart';
import 'navigation.dart' show MushafVerseAction;
import 'widgets/art_frame.dart';
import 'widgets/fasil_bookmarks.dart';
import 'widgets/fasil_sheet.dart';
import 'widgets/go_to_page.dart';
import 'widgets/illuminated_frame.dart';
import '../../search/voice_ayah_matcher.dart';
import 'widgets/mushaf_page.dart';
import 'widgets/mushaf_inline_tasmee.dart';
import 'widgets/mushaf_voice_search_overlay.dart';
import 'widgets/ornate_pages.dart';
import 'widgets/old_mushaf_page.dart';
import 'study_preview.dart';
import 'verse_services_actions.dart';
import 'mushaf_page_recitation.dart';
import 'widgets/page_interaction.dart';
import 'widgets/reading_bar.dart';
import 'widgets/shamarly_page.dart';
import 'widgets/tajweed_legend.dart';

part 'mushaf_screen_controls.dart';
part 'mushaf_screen_focus.dart';
part 'mushaf_screen_hifz.dart';
part 'mushaf_screen_memorize.dart';
part 'mushaf_screen_panes.dart';

/// Name of a surah in the interface language (names from Tanzil metadata).
String surahName(BuildContext context, SurahRow s) =>
    Localizations.localeOf(context).languageCode == 'ar' ? s.nameAr : s.nameEn;

final _reflectionMarkersProvider = StreamProvider<Set<(int, int)>>(
  (ref) => ref
      .watch(activityRepositoryProvider)
      .watchReflections()
      .map((notes) => {for (final note in notes) ...reflectionVerses(note)}),
);

/// The page view of the chosen edition.
class MushafScreen extends ConsumerStatefulWidget {
  /// How many times the screen was built; tests check that a recitation
  /// moving word by word does not build it again.
  @visibleForTesting
  static int debugBuildCount = 0;

  /// The measuring harness's switch back to a new fawasil list per page on
  /// every build (no reuse), to time both in one run.
  @visibleForTesting
  static bool debugFreshFawasil = false;

  const MushafScreen({
    super.key,
    this.initialPage,
    this.verseSurah,
    this.verseAyah,
    this.jump = false,
    this.visitId,
    this.hifzUnit,
    this.hifzFrom,
    this.hifzTo,
    this.listen = false,
    this.memorize = false,
    this.entry = EntryPoint.other,
    this.visit,
    this.study = false,
    this.verseAction,
  });

  /// Open the reflection space on the selected verse (a suggestion's
  /// link, `study=1`): the study sheet in the preview, else the note.
  final bool study;

  final MushafVerseAction? verseAction;

  /// The address's visit counter (`v=`): a new one asks the open page view
  /// to go to [initialPage] again, even the same page.
  final String? visit;

  /// Open in memorization mode (hidden words), over [hifzFrom]..[hifzTo]
  /// when both are given (`surah:ayah`), else over the pages.
  final bool memorize;

  /// Where the reading was opened from: from a search, a tafsir or the
  /// hifz, the khatma counts only the pages after the one it landed on.
  final EntryPoint entry;

  /// Start the recitation from the first verse of the opening page (the
  /// home screen widget's «استماع» button).
  final bool listen;

  final int? initialPage;

  /// The verse the address names (Hafs numbers): where a listening starts,
  /// the one a study opens on, or else the one looked for, which is
  /// outlined in gold on arrival. It is never selected.
  final int? verseSurah;
  final int? verseAyah;

  /// Opened by a jump from elsewhere (`jump=1`): a visit, which leaves the
  /// saved reading position alone ([ReadingPlaces]).
  final bool jump;

  /// The visit carried over from another view ([ReadingPlace.visitId]);
  /// null: a new one.
  final int? visitId;

  /// A hifz test: the unit kind (`page`, `quarter`, `surah`) and its first
  /// and last verse (`surah:ayah`). The page opens with its verses
  /// covered, revealed word by word, and the unit is graded at the end.
  final String? hifzUnit;
  final String? hifzFrom;
  final String? hifzTo;

  @override
  ConsumerState<MushafScreen> createState() => _MushafScreenState();
}

class _MushafScreenState extends ConsumerState<MushafScreen>
    with TickerProviderStateMixin {
  PageController? _controller;
  int _page = 1;

  /// The pager's index the reading bar shows while a page is being turned:
  /// the bar follows [_page] only once the pager settles.
  int? _barHold;

  /// Reading is immersive: no bars until the reader touches the page.
  bool _chrome = false;

  /// Focus mode: the reading tools under the page are shown (the top
  /// bar's tools button); a tap on the page hides them. The reader's
  /// choice is kept ([AppSettings.focusToolsShown]); «القائمة» has no such
  /// tools.
  bool get _focusTools {
    // The build watches this setting, so this follows it.
    final s = ref.read(settingsProvider);
    return s.focusToolsShown && s.focusTools == FocusTools.button;
  }

  void _setFocusTools(bool shown) =>
      ref.read(settingsProvider.notifier).setFocusToolsShown(shown);

  /// The verse the «القائمة» window was opened on, shaded while it is open.
  VerseKey? _menuVerse;

  /// Focus mode is on (see [AppSettings.focusMode]).
  bool get _focus => ref.read(settingsProvider).focusMode;
  int? _scrubPage;

  /// The selection: two ends on the current page, in either order.
  VerseKey? _selA;
  VerseKey? _selB;

  /// Multi-verse selection: the handles are shown and every other control
  /// waits until the reader taps Done.
  bool _multi = false;

  /// The pages of the selection's two ends: a stretch of verses may run
  /// over page breaks (turn the page while selecting, tap a verse to extend).
  int _pageA = 1;
  int _pageB = 1;

  /// Most pages one selection may cover.
  static const _maxSelectionPages = 6;

  /// Two pages side by side, like an open mushaf (a wide screen held
  /// sideways); [_controller]'s index is then a spread, not a page.
  bool _spread = false;

  /// Recitation mode: verses stay covered until revealed.
  bool _recite = false;
  final Set<VerseKey> _revealed = {};

  /// Word-by-word Unpeek/Hide mode on the Mushaf screen (mirrors Tasmee).
  bool _mushafHidden = false;

  /// Words peeked one-by-one when [_mushafHidden] is on without active Tasmee.
  final Map<VerseKey, int> _peekedWordCounts = {};

  /// Live voice ayah search & follow-along overlay on the Mushaf screen.
  bool _voiceSearchOpen = false;
  bool _voiceSearchFollowing = false;
  int _voiceSearchGeneration = 0;
  (int, int, int)? _voiceFollowWord;
  (int, int, int)? _voiceSearchStartCoord;
  (int, int, int)? _voiceSearchReachedCoord;
  int? _voiceSearchStartPage;

  /// Active inline Tasmee session (mic when ayahs are hidden).
  TasmeeSessionController? _inlineTasmee;
  ModelAutoUpdater? _inlineTasmeeUpdater;
  Map<int, List<ExpectedWord>> _inlineTasmeeWordsByPage = const {};
  bool _inlineTasmeePeek = false;
  bool _inlineTasmeeSaving = false;
  bool _startingInlineTasmee = false;
  int? _inlineTasmeeLastAutoPage;

  /// Hifz test (word by word): unlike recitation mode, it goes on across
  /// pages (a unit may span several) until it is graded or closed.
  late bool _testing = _hifzKind != null && widget.hifzFrom != null;
  final RecitationTest _test = RecitationTest();

  /// Memorization mode (hidden words); null while off. It goes on across
  /// pages until it is closed.
  MemorizeSession? _memo;

  /// Memorization mode: reveal by reciting, while listening.
  MemorizeVoice? _voice;

  /// Something on the page is covered (recitation or memorization mode).
  bool get _hiding => _recite || _memo != null;

  HifzUnitKind? get _hifzKind =>
      HifzUnitKind.values.asNameMap()[widget.hifzUnit ?? ''];

  /// Word study: the next tap on the page picks a word to study.
  bool _pickWord = false;

  /// Touch reading: the verse the reader last tapped is shaded.
  bool get _touchReading => ref.read(settingsProvider).touchReading;
  VerseKey? _touched;

  /// Auto-scroll: pages stacked vertically, moving at [_speed].
  bool _autoScroll = false;
  bool _paused = false;

  /// The reader's speed, kept between openings
  /// ([AppSettings.autoScrollSpeed]).
  int get _speed => ref.read(settingsProvider).autoScrollSpeed;
  ScrollController? _vertical;
  Ticker? _ticker;

  /// Fades the pager out and back in around a jump to a faraway page (a
  /// folded fasil on another page): a light, quick fade whatever the
  /// reader's page-turn effect, never a curl through every page between.
  late final AnimationController _jumpFade = AnimationController(
    vsync: this,
    value: 1,
    duration: const Duration(milliseconds: 140),
    reverseDuration: const Duration(milliseconds: 110),
  );

  /// Opens [page] at once. While the pages are not on screen (the screen is
  /// being laid out again, as on unfolding a phone) there is nothing to jump:
  /// they are built again opening at it.
  void _jumpTo(int page) {
    final controller = _controller;
    // Still opening: [_open] reads the page.
    if (controller == null) return;
    if (controller.hasClients) {
      controller.jumpToPage(_indexOf(page));
      return;
    }
    controller.dispose();
    _zoomedIndex = null;
    _zoomedController = null;
    setState(() {
      _controller = PageController(initialPage: _indexOf(page));
      _page = page;
    });
  }

  Future<void> _fadeJumpTo(int page) async {
    if (_controller == null) return;
    await _jumpFade.reverse();
    if (!mounted) return;
    _jumpTo(page);
    await _jumpFade.forward();
  }

  Duration _lastTick = Duration.zero;
  double _pageExtent = 1;

  /// How much faster the pages move than in a phone held upright, being taller.
  double _scrollPace = 1;

  /// The fawasil as last built, and each page's share of them, kept while
  /// they do not change: a page's list is then the same list, so its
  /// [FasilPageLayer] reuses the bookmarks it built.
  List<FasilMark> _fawasil = const [];
  final _fawasilByPage = <int, List<FasilMark>>{};

  static bool _sameFawasil(List<FasilMark> a, List<FasilMark> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i] || a[i].placedAt != b[i].placedAt) return false;
    }
    return true;
  }

  /// Counts pages read (for the khatma) and the time spent reading (for
  /// the reports).
  late final ReadingTracker _tracker;
  late final AppLifecycleListener _lifecycle;

  /// Each page's remembered zoom and pan, on the device.
  late final MushafZoomMemory _zoomMemory;

  /// No sajdah card during a hifz test; read now, as ref is not usable in
  /// dispose.
  late final SajdahMuted _sajdahMuted = ref.read(sajdahMutedProvider.notifier);

  /// Whether the saved position follows this screen (see [ReadingPlaces]).
  late final ReadingPlace _place;

  /// The saved position was read, and this is known to be a visit away
  /// from it: [VisitBar] shows.
  bool _visitKnown = false;
  int _visitAsk = 0;

  /// «أغلق», here or in a view opened over this one: the page takes the
  /// bar's room.
  void _barClosed() => setState(() {});

  /// Going back to the saved position: that page's turn does not save it
  /// again (it may be a verse in the middle of the page).
  int? _returningTo;

  /// The first verse of the page shown (Hafs numbers): where another
  /// edition opens.
  VerseKey? _hereHafs;

  /// The verse the last jump landed on (Hafs numbers) and its page; «آية
  /// آية» and the continuous view open at it while the page is on screen.
  ({VerseKey hafs, int page})? _landed;

  /// The verse outlined now (the edition's numbers): until the first touch
  /// or page turn.
  VerseKey? _glow;

  /// A recitation was playing when the reader went elsewhere: the pages
  /// follow it again only once it comes to the page on screen.
  bool _detached = false;

  VerseKey? get _named {
    final s = widget.verseSurah, a = widget.verseAyah;
    return s == null || a == null ? null : (surah: s, ayah: a);
  }

  /// The verse named is one looked for, not where a listening or a
  /// memorization starts.
  bool get _glowsOnArrival =>
      !widget.listen && !widget.memorize && widget.hifzUnit == null;

  void _clearGlow() {
    if (_glow != null) setState(() => _glow = null);
  }

  /// How many times each page was opened whole ([_showWhole]).
  final _whole = <int, int>{};

  /// A page left enlarged opens whole for a verse looked for, which may be
  /// outside the part that was shown. The pager may have built it already.
  void _showWhole(int page) {
    final index = _indexOf(page);
    final first = _pagesAt(index).first;
    _zoomMemory.save(ref.read(editionProvider).name, first, 1, Offset.zero);
    _whole.update(first, (n) => n + 1, ifAbsent: () => 1);
    if (_zoomedIndex == index) {
      _zoomedIndex = null;
      _zoomedController = null;
    }
  }

  bool _isAway(int landing, int saved) =>
      !_pagesAt(_indexOf(landing)).contains(saved);

  /// A jump from the page shown to [landing] (call it before the pages
  /// move): the saved position stays where it is, unless nothing is saved
  /// yet (then the new page is saved, as any page turned to) or the jump
  /// lands on the saved page itself.
  Future<void> _startVisit(int landing, {int? visitId}) async {
    final ask = ++_visitAsk;
    _detached = ref.read(recitationProvider).active;
    // Read here without a page turned (the khatma's «متابعة»): this page is
    // the position to keep, not the one saved before it.
    final from = _place.visiting || _testing || _memo != null
        ? null
        : _hereHafs;
    final fromPage = _page;
    if (!_place.visiting) _visitKnown = false;
    _place.startVisit(visitId);
    final edition = ref.read(editionProvider);
    final saved = await savedPlace(_container);
    if (!mounted || ask != _visitAsk) return;
    var kept = saved?.page;
    if (kept != null && from != null && _isAway(fromPage, kept)) {
      kept = fromPage;
      await _save(from, fromPage, edition);
      if (!mounted || ask != _visitAsk) return;
    }
    setState(() {
      _visitKnown = true;
      _place.visiting = kept != null && _isAway(landing, kept);
    });
    if (saved == null) await _saveHere();
  }

  /// Goes to [page] at the reader's own request while the mushaf is open
  /// (the page slider, «اذهب إلى صفحة», a folded fasil): a visit too.
  void _visitPage(int page, {bool fade = false}) {
    if (_controller != null && !_onScreen(page)) unawaited(_startVisit(page));
    fade ? unawaited(_fadeJumpTo(page)) : _jumpTo(page);
  }

  /// «تابع من هنا»: the page on screen becomes the reading position.
  Future<void> _continueHere() async {
    unawaited(HapticFeedback.selectionClick());
    _visitAsk++;
    setState(() => _place.visiting = false);
    await _saveHere();
  }

  /// «ارجع لموضعي»: back to the saved position, which is read on from.
  Future<void> _goToSaved() async {
    _place.behind = false;
    _detached = ref.read(recitationProvider).active;
    final ask = ++_visitAsk;
    final saved = await savedPlace(_container);
    if (!mounted || ask != _visitAsk || saved == null) return;
    // What is read from here on counts for the khatma again.
    _tracker.onlyAfterPage = null;
    setState(() {
      _place.visiting = false;
      _glow = null;
      _selA = _selB = null;
    });
    if (_onScreen(saved.page)) return;
    _returningTo = saved.page;
    await _fadeJumpTo(saved.page);
  }

  /// Another screen covers the page, or is gone from over it. A reading
  /// screen opened over it may have moved the reading position: the page
  /// follows it.
  void _onCover(bool covered) {
    _tracker.freeze(covered);
    if (covered) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _applySystemBars();
      if (!_place.behind || _testing || _memo != null || _autoScroll) return;
      unawaited(_goToSaved());
    });
  }

  /// Saves the first verse of the page shown as the reading position,
  /// unless it is a visit.
  Future<void> _saveHere() async {
    final page = _page;
    final edition = _container.read(editionProvider);
    final hafs = await _firstVerseOf(page);
    if (hafs == null || page != _page) return;
    _hereHafs = hafs;
    if (_returningTo == page) {
      _returningTo = null;
      return;
    }
    if (_place.maySave) await _save(hafs, page, edition);
  }

  Future<void> _save(VerseKey hafs, int page, MushafEdition edition) {
    _place.moved();
    return _container
        .read(userDatabaseProvider)
        .savePosition(
          edition: edition.name,
          view: 'page',
          surah: hafs.surah,
          ayah: hafs.ayah,
          page: page,
        );
  }

  /// The first verse of [page], in Hafs numbers, so any edition can reopen
  /// at the same verse; null on a cover.
  Future<VerseKey?> _firstVerseOf(int page) async {
    if (page < 1) return null;
    final ayahs = await _container.read(pageAyahsProvider(page).future);
    if (ayahs.isEmpty) return null;
    return hafsKeyOf(await _container.read(riwayaDataProvider.future), (
      surah: ayahs.first.surah,
      ayah: ayahs.first.number,
    ));
  }

  Future<void> _noteHere() async {
    final page = _page;
    final hafs = await _firstVerseOf(page);
    if (page == _page) _hereHafs = hafs;
  }

  /// How far the page is lifted so the verse services do not cover the
  /// verse they are open on.
  final _lift = ValueNotifier<double>(0);

  /// The height of the khatma's lines at the foot (the portion's end, the
  /// «ask» line), as laid out; 0 without one. The page and its tools are
  /// kept above it: it never lies over the Quran's text.
  final _foot = ValueNotifier<double>(0);
  final _pagesKey = GlobalKey();
  final _selectionMark = GlobalKey();
  final _servicesKey = GlobalKey();

  void _measureLift() {
    double lift() {
      if (_selA == null || _multi) return 0;
      final pages = _pagesKey.currentContext?.findRenderObject();
      final verse = _selectionMark.currentContext?.findRenderObject();
      final sheet = _servicesKey.currentContext?.findRenderObject();
      // The verse's page may still be loading, or is in the next one.
      if (pages is! RenderBox || verse is! RenderBox || sheet is! RenderBox) {
        return 0;
      }
      if (!pages.hasSize || !verse.hasSize || !sheet.hasSize) return 0;
      // Where the page stands without its lift.
      final rest = pages.parent;
      if (rest is! RenderBox) return 0;
      final top = rest.localToGlobal(Offset.zero).dy;
      final at = MatrixUtils.transformRect(
        verse.getTransformTo(pages),
        Offset.zero & verse.size,
      ).translate(0, top);
      final media = MediaQuery.of(context);
      final covered = at.bottom + 10 - (media.size.height - sheet.size.height);
      // The verse's first line never leaves the screen.
      final room = at.top - media.padding.top - 6;
      return covered <= 0 || room <= 0 ? 0 : math.min(covered, room);
    }

    if (mounted) _lift.value = lift();
  }

  Widget _lifted(Widget child) => ValueListenableBuilder<double>(
    valueListenable: _lift,
    child: KeyedSubtree(key: _pagesKey, child: child),
    builder: (context, lift, child) => TweenAnimationBuilder<double>(
      tween: Tween(end: lift),
      duration: reduceMotion(context)
          ? Duration.zero
          : const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      child: child,
      builder: (_, dy, child) =>
          Transform.translate(offset: Offset(0, -dy), child: child),
    ),
  );

  @override
  void initState() {
    super.initState();
    _place = ReadingPlace(
      ref.read(readingPlacesProvider),
      visiting: widget.jump,
      visitId: widget.visitId,
    )..changes.addListener(_barClosed);
    if (_testing) _muteSajdah(true);
    _container; // read now: ref is not usable in dispose
    final service = ref.read(khatmaServiceProvider);
    final review = ref.read(reviewPromptProvider);
    _tracker = ReadingTracker(
      onPageRead: (r) => unawaited(
        service.pageRead(r, entry: widget.entry).catchError((_) {}),
      ),
      onSessionEnd: (s) {
        unawaited(
          service.sessionEnded(s, entry: widget.entry).catchError((_) {}),
        );
        // A reading day for the store's review sheet; asked only while
        // the app is in front (a session also ends when it is hidden).
        unawaited(
          review.readingSession(
            ask:
                WidgetsBinding.instance.lifecycleState ==
                AppLifecycleState.resumed,
          ),
        );
      },
      pageWeight: _pageWeight,
      minDwell: Duration(
        seconds: ref.read(settingsProvider).readingSpeed.secondsPerPage,
      ),
    );
    // The weights of the pages, at hand before the first page counts.
    ref.read(quranIndexProvider.future).ignore();
    ref.read(editionPagesProvider(ref.read(editionProvider)).future).ignore();
    _zoomMemory = MushafZoomMemory(ref.read(sharedPreferencesProvider));
    // The picture is taken on leaving focus elsewhere. On Android even
    // «inactive» is too late: the engine draws the picture after the call,
    // when the surface may be gone, and Impeller's OpenGL backend crashed
    // then (GlitchTip 14/15, raster_guard.dart). There it is taken once the
    // page has settled instead (_scheduleSnapshot).
    _lifecycle = AppLifecycleListener(
      onInactive: defaultTargetPlatform == TargetPlatform.android
          ? null
          : _captureSnapshot,
      onHide: () {
        _tracker.end();
        _zoomMemory.flush();
      },
      onShow: _trackPage,
    );
    // Opened by «متابعة القراءة» with a picture of the page left: shown at
    // once, until the page itself is ready.
    if (widget.entry == EntryPoint.home && widget.initialPage == null) {
      final armed = _snapshots.armed;
      if (armed != null) _placeholder = (armed.$1, armed.$2.clone());
    }
    _snapshots.disarm();
    _open();
    if (widget.memorize && !_testing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _startMemorize(scope: _routeScope());
      });
    }
    if (ref.read(settingsProvider).keepScreenOn) WakelockPlus.enable();
    _applySystemBars();
  }

  @override
  void didUpdateWidget(MushafScreen old) {
    super.didUpdateWidget(old);
    // The same page view opened again at a page (from the index, the home
    // screen): the pager goes there, the rest of the reader stays.
    final page = widget.initialPage;
    if (page == null) {
      // «متابعة القراءة» while a visit is open: back to the saved position.
      if (_place.visiting &&
          _named == null &&
          old.initialPage != null &&
          (widget.entry == EntryPoint.home ||
              widget.entry == EntryPoint.widget)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) unawaited(_goToSaved());
        });
      }
      return;
    }
    if (page == old.initialPage && widget.visit == old.visit) return;
    final start = page.clamp(_first, ref.read(editionProvider).pageCount);
    if (widget.entry.countsOnlyAfterLanding) _tracker.onlyAfterPage = start;
    // Nothing chosen on the page left behind follows to the new one.
    _selA = _selB = null;
    final named = _named;
    _landed = named == null ? null : (hafs: named, page: start);
    _glow = named == null || !_glowsOnArrival
        ? null
        : editionKeyOf(_riwaya, named.surah, named.ayah);
    if (_glow != null) _showWhole(start);
    if (widget.jump) {
      unawaited(_startVisit(start, visitId: widget.visitId));
    } else {
      // Read on from there, by the reader's plan.
      _visitAsk++;
      _place.visiting = false;
    }
    final controller = _controller;
    // Still opening: [_open] reads the new page.
    if (controller == null) return;
    if (!controller.hasClients) {
      controller.dispose();
      _zoomedIndex = null;
      _zoomedController = null;
      _controller = PageController(initialPage: _indexOf(start));
      _page = start;
      return;
    }
    controller.jumpToPage(_indexOf(start));
  }

  /// The system's bars show with the menus; focus mode keeps them hidden
  /// (immersive) all the time, unless the reader asked them always shown.
  void _applySystemBars() {
    SystemChrome.setEnabledSystemUIMode(
      _chrome || (ref.read(settingsProvider).focusSystemBars && _focus)
          ? SystemUiMode.edgeToEdge
          : SystemUiMode.immersiveSticky,
    );
  }

  /// A tap on the page, its frame or the space around it: clears the
  /// selection, or shows and hides the menus. In focus mode it hides what
  /// is shown (the tools, the menus); with nothing shown it opens «القائمة»
  /// (touch reading off: a tap on a verse then reads nothing).
  void _onPageTap() {
    if (_multi) return;
    if (_selA != null) {
      setState(() => _selA = _selB = null);
    } else if (_focus) {
      if (_focusTools || _chrome) {
        if (_focusTools) _setFocusTools(false);
        _setChrome(false);
      } else if (!_touchReading) {
        unawaited(_openFocusMenu(_page, null));
      }
    } else {
      _setChrome(!_chrome);
    }
  }

  /// Something Back takes down before it leaves the page: a selection
  /// (and its handles), the word picker, the menus, focus mode's tools.
  bool get _backUnwinds =>
      _voiceSearchOpen ||
      _inlineTasmee != null ||
      _multi ||
      _selA != null ||
      _pickWord ||
      _chrome ||
      _focusTools;

  /// Android's Back while [_backUnwinds]: one layer at a time, the
  /// voice search overlay or selection first, then the word picker, then the
  /// menus and tools.
  void _unwindOnBack() {
    if (_voiceSearchOpen && !_voiceSearchFollowing) {
      setState(() {
        _voiceSearchOpen = false;
        _voiceSearchFollowing = false;
        _voiceFollowWord = null;
      });
    } else if (_inlineTasmee != null) {
      unawaited(_stopAndSaveInlineTasmee());
    } else if (_multi || _selA != null) {
      setState(() {
        _multi = false;
        _selA = _selB = null;
      });
    } else if (_pickWord) {
      setState(() => _pickWord = false);
    } else if (_focusTools || _chrome) {
      if (_focusTools) _setFocusTools(false);
      _setChrome(false);
    } else if (_voiceSearchOpen) {
      setState(() {
        _voiceSearchOpen = false;
        _voiceSearchFollowing = false;
        _voiceFollowWord = null;
      });
    }
  }

  void _onMushafMicTap() {
    unawaited(HapticFeedback.selectionClick());
    if (_mushafHidden) {
      unawaited(_startInlineTasmee());
    } else {
      _openVoiceSearch();
    }
  }

  void _openVoiceSearch() {
    _setChrome(false);
    setState(() {
      _selA = _selB = null;
      _multi = false;
      _pickWord = false;
      _voiceSearchOpen = true;
      _voiceSearchFollowing = false;
      _voiceFollowWord = null;
      _voiceSearchStartCoord = null;
      _voiceSearchReachedCoord = null;
      _voiceSearchStartPage = null;
      _voiceSearchGeneration++;
    });
  }

  void _toggleMushafHide() {
    unawaited(HapticFeedback.selectionClick());
    if (_inlineTasmee != null) {
      setState(() => _inlineTasmeePeek = !_inlineTasmeePeek);
      return;
    }
    setState(() {
      _mushafHidden = !_mushafHidden;
      if (_mushafHidden && _voiceSearchOpen) {
        _voiceSearchOpen = false;
        _voiceSearchFollowing = false;
        _voiceFollowWord = null;
      }
      _peekedWordCounts.clear();
      if (_mushafHidden &&
          _voiceSearchStartCoord != null &&
          _voiceSearchReachedCoord != null) {
        final start = _voiceSearchStartCoord!;
        final reached = _voiceSearchReachedCoord!;
        for (final v in _pageKeys(_page)) {
          final afterStart =
              v.surah > start.$1 || (v.surah == start.$1 && v.ayah >= start.$2);
          final beforeReached =
              v.surah < reached.$1 ||
              (v.surah == reached.$1 && v.ayah <= reached.$2);
          if (afterStart && beforeReached) {
            _peekedWordCounts[v] =
                (v.surah == reached.$1 && v.ayah == reached.$2)
                ? reached.$3
                : 999;
          }
        }
      }
      _selA = _selB = null;
      _multi = false;
      _pickWord = false;
    });
  }

  void _peekNextWord(int pg, VerseKey v) {
    final boxes = ref.read(pageWordBoxesProvider(pg)).value;
    if (boxes == null || boxes.isEmpty) {
      setState(() {
        final cur = _peekedWordCounts[v] ?? 0;
        _peekedWordCounts[v] = cur > 0 ? 0 : 1;
      });
      return;
    }
    var count = 0;
    for (final k in boxes.keys) {
      if (k.$1 == v.surah && k.$2 == v.ayah) count++;
    }
    setState(() {
      final cur = _peekedWordCounts[v] ?? 0;
      if (count <= 0) {
        _peekedWordCounts[v] = cur > 0 ? 0 : 1;
      } else if (cur >= count) {
        _peekedWordCounts[v] = 0;
      } else {
        _peekedWordCounts[v] = cur + 1;
      }
    });
  }

  Future<void> _startInlineTasmee({int? overridePage}) async {
    if (_inlineTasmee != null || _startingInlineTasmee) return;
    _startingInlineTasmee = true;
    _setChrome(false);
    if (_voiceSearchOpen) {
      setState(() {
        _voiceSearchOpen = false;
        _voiceSearchFollowing = false;
        _voiceFollowWord = null;
      });
      await Future<void>.delayed(const Duration(milliseconds: 180));
      if (!mounted) {
        _startingInlineTasmee = false;
        return;
      }
    }
    try {
      final edition = ref.read(editionProvider);
      final seedStart = _voiceSearchStartCoord;
      final seedReached = _voiceSearchReachedCoord;
      final seedPage = _voiceSearchStartPage;
      final currentPage = (overridePage ?? _page).clamp(1, lastMushafPage);
      final startPage =
          (seedStart != null &&
              seedReached != null &&
              seedPage != null &&
              seedPage >= 1 &&
              seedPage <= currentPage &&
              currentPage - seedPage <= 5)
          ? seedPage
          : currentPage;
      final endPage = math.min(currentPage + 29, lastMushafPage);
      final words = await TasmeeWordsRepository(
        ref.read(contentDatabaseProvider),
      ).expectedWords(PageRange(startPage, endPage), edition: edition);
      if (!mounted || words.isEmpty) return;

      final byPage = <int, List<ExpectedWord>>{};
      for (final w in words) {
        (byPage[w.page] ??= []).add(w);
      }

      final settings = ref.read(tasmeeSettingsProvider);
      final updater = ref.read(tasmeeModelAutoUpdaterProvider)
        ..sessionStarted();
      final session = TasmeeSessionController(
        request: TasmeeSessionRequest(
          range: PageRange(startPage, endPage),
          mode: settings.mode,
          words: words,
          onError: settings.onError,
        ),
        backend: ref.read(tasmeeBackendProvider),
        onError: settings.onError,
        strictness: settings.strictness,
        toastSeconds: settings.toastSeconds,
        vibration: settings.vibration,
        tilawaManager: ref.read(tilawaModelManagerProvider.notifier),
        readTilawaState: () => ref.read(tilawaModelManagerProvider),
        dynamicStart: true,
      )..addListener(_onInlineTasmeeChanged);
      if (seedStart != null && seedReached != null) {
        session.seedRecitedSpan(
          startCoord: seedStart,
          reachedCoord: seedReached,
        );
      }

      setState(() {
        _selA = _selB = null;
        _glow = null;
        _voiceFollowWord = null;
        _multi = false;
        _pickWord = false;
        _mushafHidden = true;
        _inlineTasmee = session;
        _inlineTasmeeUpdater = updater;
        _inlineTasmeeWordsByPage = byPage;
        _inlineTasmeePeek = false;
        _inlineTasmeeSaving = false;
        _inlineTasmeeLastAutoPage = currentPage;
        _voiceSearchStartCoord = null;
        _voiceSearchReachedCoord = null;
        _voiceSearchStartPage = null;
      });

      await session.load();
      if (!mounted || _inlineTasmee != session) return;
      if (session.modelReady) {
        await session.listen();
      }
    } finally {
      _startingInlineTasmee = false;
    }
  }

  void _onInlineTasmeeChanged() {
    final session = _inlineTasmee;
    if (!mounted || session == null) return;
    setState(() {});
    final targetPage = session.page;
    if (session.phase == TasmeePhase.listening &&
        targetPage != _inlineTasmeeLastAutoPage &&
        !_onScreen(targetPage)) {
      _inlineTasmeeLastAutoPage = targetPage;
      _jumpTo(targetPage);
    }
    if (session.phase == TasmeePhase.finished && !_inlineTasmeeSaving) {
      unawaited(_finalizeInlineTasmee(session));
    }
  }

  void _toggleInlineTasmeeListen() {
    final session = _inlineTasmee;
    if (session == null) return;
    if (session.phase == TasmeePhase.listening) {
      if (session.mode == TasmeeMode.verseByVerse) {
        unawaited(session.finishVerse());
      } else {
        unawaited(session.pause());
      }
    } else if (session.modelReady) {
      unawaited(session.listen());
    }
  }

  Future<void> _stopAndSaveInlineTasmee() async {
    final session = _inlineTasmee;
    if (session == null || _inlineTasmeeSaving) return;
    setState(() => _inlineTasmeeSaving = true);
    await session.end();
    if (!mounted) return;
    if (_inlineTasmee == session) {
      await _finalizeInlineTasmee(session);
    }
  }

  Future<void> _finalizeInlineTasmee(TasmeeSessionController session) async {
    if (_inlineTasmee != session) return;
    if (!_inlineTasmeeSaving && mounted) {
      setState(() => _inlineTasmeeSaving = true);
    }
    final summary = await recordInlineTasmeeSession(ref, session);
    session
      ..removeListener(_onInlineTasmeeChanged)
      ..dispose();
    final updater = _inlineTasmeeUpdater;
    _inlineTasmeeUpdater = null;
    if (updater != null) unawaited(updater.sessionEnded());
    if (!mounted) return;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    setState(() {
      _inlineTasmee = null;
      _inlineTasmeeWordsByPage = const {};
      _inlineTasmeePeek = false;
      _inlineTasmeeSaving = false;
      _inlineTasmeeLastAutoPage = null;
      _mushafHidden = false;
      _peekedWordCounts.clear();
    });
    if (summary.verses > 0) {
      final accStr = summary.accuracy != null
          ? (isAr ? ' · دقة ${summary.accuracy}٪' : ' · ${summary.accuracy}%')
          : '';
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          appToast(
            behavior: SnackBarBehavior.floating,
            content: Text(
              isAr
                  ? 'تم حفظ التسميع في السجل (${summary.verses} آية$accStr)'
                  : 'Saved to Tasmee journal (${summary.verses} verses$accStr)',
            ),
          ),
        );
    }
  }

  Future<void> _navigateToVoiceAyah(
    VoiceAyahCandidate candidate, {
    required bool keepListening,
    int? word,
  }) async {
    final targetPage = candidate.page.clamp(
      1,
      ref.read(editionProvider).pageCount,
    );
    final key = editionKeyOf(_riwaya, candidate.surah, candidate.ayah);
    if (!mounted) return;
    final reachedWord = word ?? 1;
    setState(() {
      _place.visiting = false;
      _glow = null;
      _voiceSearchOpen = false;
      _voiceSearchFollowing = false;
      _voiceFollowWord = null;
      _voiceSearchStartCoord = (key.surah, key.ayah, 1);
      _voiceSearchReachedCoord = (key.surah, key.ayah, reachedWord);
      _voiceSearchStartPage = targetPage;
    });
    if (!_onScreen(targetPage)) {
      _jumpTo(targetPage);
    }
    unawaited(_saveHere());
    unawaited(_startInlineTasmee(overridePage: targetPage));
  }

  void _followVoiceAyah(VoiceAyahCandidate candidate, {int? word}) {
    final targetPage = candidate.page.clamp(
      1,
      ref.read(editionProvider).pageCount,
    );
    final key = editionKeyOf(_riwaya, candidate.surah, candidate.ayah);
    if (!mounted) return;
    setState(() {
      _place.visiting = false;
      _glow = key;
      _voiceFollowWord = word != null ? (key.surah, key.ayah, word) : null;
      _voiceSearchStartCoord ??= (key.surah, key.ayah, 1);
      _voiceSearchStartPage ??= targetPage;
      if (word != null) {
        _voiceSearchReachedCoord = (key.surah, key.ayah, word);
      }
    });
    if (!_onScreen(targetPage)) {
      _jumpTo(targetPage);
    }
  }

  /// Focus mode's tools button: shows the reading tools under the page, or
  /// hides them.
  void _toggleFocusTools() {
    _setChrome(false);
    _setFocusTools(!_focusTools);
  }

  /// The small reading tools (touch reading, listening, recitation mode,
  /// tajweed colours), as [r] sees them; [before] runs ahead of each (it
  /// closes focus mode's window).
  _ReadingTools _readingTools(
    WidgetRef r, {
    bool labelled = false,
    VoidCallback? before,
  }) {
    final settings = r.watch(
      settingsProvider.select(
        (s) => (
          touchReading: s.touchReading,
          tajweedColors: s.tajweedColors,
          focusMode: s.focusMode,
        ),
      ),
    );
    VoidCallback act(VoidCallback f) => () {
      before?.call();
      f();
    };
    return _ReadingTools(
      labelled: labelled,
      touchReading: settings.touchReading,
      onTouchReading: act(_toggleTouchReading),
      listening: r.watch(recitationProvider.select((s) => s.active)),
      onListen: act(_listenFromPage),
      recite: _recite || _testing,
      onRecite: act(
        () => _testing
            ? _closeTest()
            : _recite
            ? setState(() {
                _recite = false;
                _revealed.clear();
              })
            : _startRecite(),
      ),
      tajweed: editionHasTajweed(r.watch(editionProvider))
          ? settings.tajweedColors
          : null,
      onTajweed: act(
        () => ref
            .read(settingsProvider.notifier)
            .setTajweedColors(!settings.tajweedColors),
      ),
      onTajweedLegend: act(() => showTajweedLegend(context)),
      focus: settings.focusMode,
      onFocus: act(
        () => settings.focusMode
            ? _exitFocus()
            : ref.read(settingsProvider.notifier).setFocusMode(true),
      ),
    );
  }

  /// «القائمة»: the window with every tool, opened by a long press on
  /// [page]: today's top bar (and the exit from focus mode), the services
  /// of the [verse] pressed (none off a verse), the page's tools, and the
  /// reading tools with the page number. A tap outside closes it.
  Future<void> _openFocusMenu(int page, VerseKey? verse) async {
    unawaited(HapticFeedback.selectionClick());
    _setChrome(false);
    setState(() {
      _selA = _selB = null;
      _menuVerse = verse;
      // The services read the verse's page from here (copy, marks).
      _pageA = _pageB = page;
      _pickWord = false;
    });
    final l = AppLocalizations.of(context);
    final screen = context;
    await showDialog<void>(
      context: context,
      builder: (_) => LookTheme(
        child: Builder(
          builder: (dialog) {
            void close() => Navigator.of(dialog).pop();
            VoidCallback then(VoidCallback f) => () {
              close();
              f();
            };
            return Consumer(
              builder: (_, r, _) {
                final info = r.watch(frameInfoProvider(page)).value;
                return _FocusMenu(
                  header: [
                    (
                      Icons.list_alt,
                      l.indexTitle,
                      then(() => screen.push('/mushaf/index')),
                    ),
                    (
                      railIcon(RailItem.listen),
                      l.sectionListen,
                      then(_listenFromPage),
                    ),
                    (
                      Icons.home_outlined,
                      l.homeTitle,
                      then(() => screen.go('/')),
                    ),
                    (
                      Icons.search_outlined,
                      l.sectionSearch,
                      then(() => screen.push('/search')),
                    ),
                    (
                      Icons.tune,
                      l.settingsTitle,
                      then(() => screen.push('/settings')),
                    ),
                    (Icons.fullscreen_exit, l.focusExit, then(_exitFocus)),
                  ],
                  verse: verse == null
                      ? null
                      : _verseServices(
                          r,
                          [verse],
                          onClose: close,
                          before: close,
                          embedded: true,
                        ),
                  pageTools: [
                    (Icons.menu_book_outlined, l.goToPage, then(_goToPage)),
                    (
                      Icons.screen_rotation_outlined,
                      l.oneVerse,
                      then(_openOneVerse),
                    ),
                    (
                      Icons.view_agenda_outlined,
                      l.continuousView,
                      then(_openContinuous),
                    ),
                    (
                      Icons.keyboard_double_arrow_down,
                      l.autoScroll,
                      then(_startAutoScroll),
                    ),
                    (
                      Icons.print_outlined,
                      l.printPdf,
                      then(
                        () => unawaited(
                          showPrintScreen(
                            screen,
                            page: page,
                            scope: PrintScope(PrintScopeKind.page, page),
                          ),
                        ),
                      ),
                    ),
                  ],
                  bar: info == null
                      ? null
                      : Directionality(
                          textDirection: TextDirection.rtl,
                          child: ReadingBar.of(
                            [info],
                            page: page,
                            showCatchword: !_hiding && !_testing,
                          ),
                        ),
                  tools: _readingTools(
                    r,
                    labelled: screen.tokens.elderly,
                    before: close,
                  ),
                  page: page,
                  onPage: then(_goToPage),
                );
              },
            );
          },
        ),
      ),
    );
    if (mounted) setState(() => _menuVerse = null);
  }

  /// Leaves focus mode (its bar's exit button), back to the normal page.
  void _exitFocus() {
    ref.read(settingsProvider.notifier).setFocusMode(false);
  }

  void _setChrome(bool on) {
    if (on == _chrome) return;
    setState(() => _chrome = on);
    _applySystemBars();
  }

  /// Opens the page asked for, or the saved one; [again]: another edition
  /// was chosen, which opens at the verse that was on screen.
  Future<void> _open({bool again = false}) async {
    final edition = ref.read(editionProvider);
    final landed = _landed;
    final keepsLanding = again && landed != null && _onScreen(landed.page);
    final saved = await savedPlace(_container);
    if (!mounted) return;
    // Positions and verses from elsewhere in the app are in Hafs numbers; a
    // riwaya edition shows the riwaya verse that holds them.
    final riwaya = await ref.read(riwayaDataProvider.future);
    if (!mounted) return;
    final target = !again
        ? _named
        : keepsLanding
        ? landed.hafs
        : _hereHafs;
    final inEdition = target == null
        ? null
        : editionKeyOf(riwaya, target.surah, target.ayah);
    var page = again && target != null ? null : widget.initialPage;
    // A verse named without its page (a suggestion's link): its page in
    // this edition.
    if (page == null && target != null) {
      page = await ref.read(
        versePageProvider((target.surah, target.ayah)).future,
      );
      if (!mounted) return;
    }
    page ??= saved?.page;
    final start = (page ?? 1).clamp(_first, edition.pageCount);
    if (!mounted) return;
    // Never the picture of another page.
    final shot = _placeholder;
    if (shot != null &&
        (shot.$1.page != start || shot.$1.edition != edition.name)) {
      _dropPlaceholder();
    }
    // Opened at a verse found elsewhere: the page it landed on is not
    // counted, only what is read on from there.
    if (!again && widget.entry.countsOnlyAfterLanding) {
      _tracker.onlyAfterPage = start;
    }
    if (!again) _detached = ref.read(recitationProvider).active && widget.jump;
    setState(() {
      _page = start;
      _selA = _selB = null;
      if (!again && inEdition != null) {
        switch (widget.verseAction) {
          case MushafVerseAction.wordStudy:
            _pickWord = !edition.isRiwaya || riwaya?.hasWordBoxes == true;
          case MushafVerseAction.multiSelect:
            _selA = _selB = inEdition;
            _multi = true;
          case null:
            break;
        }
      }
      _landed = target != null && (!again || keepsLanding)
          ? (hafs: target, page: start)
          : null;
      _glow = (again ? keepsLanding && _glow != null : _glowsOnArrival)
          ? inEdition
          : null;
      if (widget.jump && !again) {
        _visitKnown = true;
        _place.visiting = saved != null && _isAway(start, saved.page);
      }
      _barHold = null;
      _zoomedIndex = null;
      _zoomedController = null;
      if (_glow != null) _showWhole(start);
      _controller = PageController(initialPage: _indexOf(start));
    });
    _trackPage();
    unawaited(_noteHere());
    if (_placeholder != null) unawaited(_revealPage(start));
    if (again) return;
    if (_pickWord || _multi) _setChrome(false);
    if (widget.study) unawaited(_openStudyFromLink());
    if (widget.listen) {
      // After the page's verses are loaded.
      await ref.read(pageAyahsProvider(_page).future);
      if (!mounted) return;
      // A verse named with it («استمع» on «آية اليوم»): recited from that
      // verse, not selected (a selection would stop the page following).
      final from = inEdition;
      if (from != null) {
        _setChrome(false);
        unawaited(
          ref
              .read(recitationProvider.notifier)
              .play(from.surah, from: from.ayah),
        );
      } else {
        _listenFromPage();
      }
    }
  }

  /// `study=1`: the reflection space on the selected verse, once the page
  /// is open.
  Future<void> _openStudyFromLink() async {
    final s = widget.verseSurah;
    final a = widget.verseAyah;
    await WidgetsBinding.instance.endOfFrame;
    if (s == null || a == null || !mounted) return;
    if (!studyPreviewEnabled) {
      await showReflectionSheet(context, surah: s, ayah: a);
      return;
    }
    final row = ref
        .read(surahsProvider)
        .value
        ?.where((r) => r.id == s)
        .firstOrNull;
    final name = row == null ? '$s' : surahName(context, row);
    final action = await showStudyPreview(
      context,
      reference:
          '$name · ${studyText(context, 'الآية', 'Verse')} '
          '${NumberFormatter(Localizations.localeOf(context))(a)}',
    );
    if (!mounted || action == null) return;
    switch (action) {
      case StudyAction.tafsir:
        unawaited(context.push('/mushaf/tafsir?s=$s&a=$a'));
      case StudyAction.words:
        await showVerseMeanings(context, verses: [(surah: s, ayah: a)]);
      case StudyAction.note:
        await showReflectionSheet(context, surah: s, ayah: a);
    }
  }

  /// A page's weight in Madina pages (1 until the verse index is loaded):
  /// a page of the Shamarly edition needs more time than a Madina page.
  double _pageWeight(int page, String edition) {
    // Also called from dispose (the page on screen counts then), when ref
    // is no longer usable: the container is.
    final c = _container;
    final index = c.read(quranIndexProvider).value;
    final e = MushafEdition.values.asNameMap()[edition];
    final pages = e == null ? null : c.read(editionPagesProvider(e)).value;
    if (index == null || pages == null) return 1;
    final w = pages.weightOfPage(page, index);
    return w > 0 ? w : 1;
  }

  Route<dynamic>? _route;

  late final ProviderContainer _container = ProviderScope.containerOf(
    context,
    listen: false,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null && route != _route) {
      if (_route != null) coverObserver.unsubscribe(_route!);
      _route = route;
      // The tafsir, the index or the continuous view pushed over the page:
      // nothing counts until the page is back on top.
      coverObserver.subscribe(route, _onCover);
    }
  }

  void _trackPage() {
    if (_page >= 1) {
      final shown = _pagesAt(_indexOf(_page));
      _tracker.show(
        _page,
        ref.read(editionProvider).name,
        also: shown.length > 1 ? shown.last : null,
      );
    } else {
      _tracker.leavePage();
    }
  }

  /// The picture of the page left, shown while the mushaf opens
  /// ([ContinueSnapshots]); owned here.
  (SnapshotKey, ui.Image)? _placeholder;

  /// The picture is fading out over the page, now ready.
  bool _placeholderFading = false;

  late final ContinueSnapshots _snapshots = ref.read(continueSnapshotsProvider);

  /// The pages and the reading bar, pictured when the mushaf is left.
  final _shotKey = GlobalKey();

  /// The window as last built: a picture is taken where `context` can no
  /// longer be read (leaving the screen).
  ({Size size, Brightness brightness, double ratio})? _window;

  Widget _withPlaceholder(Widget child) {
    final shot = _placeholder;
    if (shot == null) return child;
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        IgnorePointer(
          child: ExcludeSemantics(
            child: AnimatedOpacity(
              opacity: _placeholderFading ? 0 : 1,
              duration: const Duration(milliseconds: 220),
              onEnd: _placeholderFading ? _dropPlaceholder : null,
              child: RawImage(image: shot.$2, fit: BoxFit.fill),
            ),
          ),
        ),
      ],
    );
  }

  /// Fades the picture out once [page]'s text and frame are in and the
  /// page has had a few frames to draw itself.
  Future<void> _revealPage(int page) async {
    try {
      await (
        ref.read(pageAyahsProvider(page).future),
        ref.read(frameInfoProvider(page).future),
      ).wait.timeout(const Duration(seconds: 2));
    } on Object catch (_) {
      // Slow or failed loads: reveal the page anyway after the wait.
    }
    for (var i = 0; i < 3 && mounted; i++) {
      await WidgetsBinding.instance.endOfFrame;
    }
    await Future<void>.delayed(const Duration(milliseconds: 120));
    if (mounted && _placeholder != null) {
      setState(() => _placeholderFading = true);
    }
  }

  void _dropPlaceholder() {
    final shot = _placeholder;
    if (shot == null) return;
    _placeholder = null;
    _placeholderFading = false;
    if (mounted) setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) => shot.$2.dispose());
  }

  /// Keeps a picture of the page on screen for the next «متابعة القراءة».
  /// Not of a test, recitation or memorizing (their verses are hidden),
  /// nor of the continuous view.
  void _captureSnapshot() {
    final window = _window;
    if (window == null ||
        _controller == null ||
        _autoScroll ||
        _page < 1 ||
        // «متابعة القراءة» does not open a page only visited.
        !_place.maySave ||
        _testing ||
        _recite ||
        widget.memorize ||
        widget.hifzUnit != null) {
      return;
    }
    final c = _container;
    final settings = c.read(settingsProvider);
    final edition = c.read(editionProvider);
    final key = SnapshotKey(
      edition: edition.name,
      page: _page,
      look: snapshotLook(settings, window.brightness),
      landscape: window.size.width > window.size.height,
      width: window.size.width.round(),
      height: window.size.height.round(),
    );
    final boundary = _shotKey.currentContext?.findRenderObject();
    captureContinueSnapshot(
      _snapshots,
      key,
      boundary is RenderRepaintBoundary ? boundary : null,
      window.ratio,
    );
  }

  Timer? _shotTimer;

  /// Android: the picture for «متابعة القراءة» is taken while the app is
  /// in front, [_shotDelay] after the last turn (not on leaving it).
  void _scheduleSnapshot() {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    _shotTimer?.cancel();
    _shotTimer = Timer(_shotDelay, () {
      if (mounted) _captureSnapshot();
    });
  }

  static const _shotDelay = Duration(milliseconds: 1500);

  @override
  void deactivate() {
    _shotTimer?.cancel();
    _captureSnapshot();
    super.deactivate();
  }

  @override
  void dispose() {
    _turnPos?.isScrollingNotifier.removeListener(_onTurning);
    MushafPage.turning.value = false;
    final shot = _placeholder;
    _placeholder = null;
    shot?.$2.dispose();
    unawaited(_voice?.close());
    _inlineTasmee
      ?..removeListener(_onInlineTasmeeChanged)
      ..dispose();
    _inlineTasmee = null;
    if (_inlineTasmeeUpdater != null) {
      unawaited(_inlineTasmeeUpdater!.sessionEnded());
      _inlineTasmeeUpdater = null;
    }
    _jumpFade.dispose();
    if (_testing) _muteSajdah(false);
    _lifecycle.dispose();
    if (_route != null) coverObserver.unsubscribe(_route!);
    _tracker.end();
    // Another reading screen (the one this was opened over, or the one that
    // took its place) keeps the screen on and full.
    if (_place.alone) {
      WakelockPlus.disable();
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    _place.changes.removeListener(_barClosed);
    _place.dispose();
    _lift.dispose();
    _foot.dispose();
    _ticker?.dispose();
    _vertical?.dispose();
    _controller?.dispose();
    _zoomMemory.dispose();
    super.dispose();
  }

  /// A turn starts: the reading bar keeps the page it shows until the
  /// pager comes to rest, then takes the page settled on.
  bool _onPagerScroll(ScrollNotification n) {
    if (n.depth != 0) return false;
    if (n is ScrollStartNotification) {
      if (n.dragDetails != null) _userTurn = true;
      _barHold ??= _indexOf(_page);
    } else if (n is ScrollEndNotification) {
      final settled = _pendingIndex;
      _pendingIndex = null;
      if (settled != null) {
        _barHold = null;
        _showPage(_pagesAt(settled).first);
      } else if (_barHold != null) {
        setState(() => _barHold = null);
      }
    }
    return false;
  }

  /// The page the pager crossed to mid-turn, shown once it comes to rest.
  int? _pendingIndex;

  int? _zoomedIndex;
  PageController? _zoomedController;

  bool get _isPageZoomed =>
      _zoomedIndex != null && identical(_zoomedController, _controller);

  /// The pager's index now (the page turned to, while a turn settles).
  int get _pagerIndex {
    final c = _controller;
    if (c != null && c.hasClients) {
      final p = c.page;
      if (p != null) return p.round();
    }
    return _indexOf(_page);
  }

  Widget _zoomablePage(
    int index,
    Widget child, {
    bool spread = false,
    double? fitWidthHeight,
    PageStorageKey<String>? fitWidthStorageKey,
  }) {
    final edition = ref.read(editionProvider).name;
    final page = _pagesAt(index).first;
    final saved = _zoomMemory.of(edition, page);
    return MushafPageZoom(
      resetToken: (_zoomMemory, _whole[page]),
      controls: ref.read(settingsProvider).zoomControls,
      layout: (edition, ref.read(settingsProvider).focusMode, page <= 2),
      isCurrent: () => index == _pagerIndex,
      spread: spread,
      fitWidthHeight: fitWidthHeight,
      fitWidthStorageKey: fitWidthStorageKey,
      initialScale: saved?.scale,
      initialOffset: saved == null ? null : Offset(saved.dx, saved.dy),
      onTransform: (scale, normalized) =>
          _zoomMemory.save(edition, page, scale, normalized),
      onZoomChanged: (zoomed) {
        // A neighbouring page restored from memory says nothing about the
        // page on screen.
        if (zoomed && index != _pagerIndex) return;
        setState(() {
          _zoomedIndex = zoomed ? index : null;
          _zoomedController = zoomed ? _controller : null;
        });
      },
      child: child,
    );
  }

  /// The pager turned to [index] (a page, or a spread). The pager reports
  /// this half way through the turn; the page's state, overlays and saved
  /// position wait for the turn to finish, so the animation keeps the
  /// frame budget.
  Future<void> _onPageChanged(int index) async {
    // A page left zoomed shows its remembered zoom again; the pager stays
    // still while it does.
    final zoomed =
        index < _spreads.count &&
        _zoomMemory.of(ref.read(editionProvider).name, _pagesAt(index).first) !=
            null;
    final want = zoomed ? index : null;
    if (_zoomedIndex != want) {
      setState(() {
        _zoomedIndex = want;
        _zoomedController = zoomed ? _controller : null;
      });
    }
    // The khatm dua after the last page: the reading place stays on the
    // last page.
    if (index >= _spreads.count) {
      _pendingIndex = null;
      return;
    }
    if (_barHold != null) {
      _pendingIndex = index;
      return;
    }
    await _showPage(_pagesAt(index).first);
  }

  /// The congratulation sheet was shown in this reading.
  bool _khatmCongratsShown = false;

  /// The reader turned the page (a swipe, a key, the wheel), not a jump
  /// from the index or a link.
  bool _userTurn = false;

  Future<void> _showPage(int page) async {
    final before = _page;
    setState(() {
      _page = page;
      // Turning the page while selecting keeps the selection, so it can be
      // extended onto the next page.
      if (!_multi) _selA = _selB = null;
      _pickWord = false;
      if (_landed != null && !_onScreen(_landed!.page)) {
        _landed = null;
        _glow = null;
      }
      // Recitation mode is for one page: turning the page ends it.
      _recite = false;
      _revealed.clear();
      _test.newPage();
    });
    _trackPage();
    _scheduleSnapshot();
    unawaited(_memoPageTurned());
    _maybeKhatmCongrats(before, page);
    if (_page < 1) return;
    if (await _firstVerseOf(_page) == null) return;
    // Screen readers hear where the turn landed: the surah and the page.
    if (mounted && MediaQuery.accessibleNavigationOf(context)) {
      unawaited(
        SemanticsService.sendAnnouncement(
          View.of(context),
          _scrubLabel(context, _page, ref.read(surahsProvider).value),
          Directionality.of(context),
        ),
      );
    }
    await _saveHere();
  }

  /// Turning onto the last page (al-Nas) from the page before it: the
  /// congratulation sheet, with the khatm dua, once per reading.
  void _maybeKhatmCongrats(int before, int page) {
    final last = ref.read(editionProvider).pageCount;
    final turned = _userTurn;
    _userTurn = false;
    if (!turned || _khatmCongratsShown || _testing || page == before) return;
    if (!_pagesAt(_indexOf(page)).contains(last)) return;
    if (before >= page || before < last - 3) return;
    _khatmCongratsShown = true;
    final l = AppLocalizations.of(context);
    unawaited(showKhatmCongrats(context, title: l.khatmDuaEndTitle));
  }

  /// The riwaya data of the edition being read, once loaded; null in the
  /// Hafs editions.
  RiwayaData? get _riwaya => ref.read(riwayaDataProvider).value;

  /// The first page that opens a spread: pages 1 and 2 (the opening
  /// pages) face each other in the Madina editions, 2 and 3 in the
  /// Shamarly; the pages before it (the covers) stand alone.
  int get _spreadBase =>
      ref.read(editionProvider) == MushafEdition.shamarly ? 2 : 1;

  PageSpreads get _spreads => PageSpreads(
    first: _first,
    base: _spreadBase,
    pageCount: ref.read(editionProvider).pageCount,
    spread: _spread,
  );

  /// The pager's index of [page].
  int _indexOf(int page) => _spreads.indexOf(page);

  /// The pages shown at the pager's [index], right to left.
  List<int> _pagesAt(int index) => _spreads.pagesAt(index);

  /// Whether [page] is on screen now (in a spread, either page).
  bool _onScreen(int page) => _pagesAt(_indexOf(_page)).contains(page);

  /// Switches between single pages and spreads, keeping the page.
  void _setSpread(bool on) {
    if (on == _spread || !mounted) return;
    final page = _page;
    final old = _controller;
    setState(() {
      _spread = on;
      _barHold = null;
      _zoomedIndex = null;
      _zoomedController = null;
      _controller = PageController(initialPage: _indexOf(page));
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => old?.dispose());
    // The facing page, now on screen too, may be the saved one.
    if (_place.visiting && _visitKnown) {
      unawaited(() async {
        final saved = await savedPlace(_container);
        if (!mounted || saved == null || !_onScreen(saved.page)) return;
        setState(() => _place.visiting = false);
      }());
    }
  }

  /// Room kept around a page in focus mode, so its ink does not touch the
  /// screen's edges.
  static const _focusPagePadding = EdgeInsets.symmetric(
    horizontal: 6,
    vertical: 4,
  );

  /// In the Zakhrafa style the mushaf opens with a cover as page 0.
  /// The Madina editions open with the app's cover as page 0. The
  /// Shamarly edition has its own cover as page 1, shown in the same frame,
  /// so it starts there.
  int get _first => ref.read(editionProvider) == MushafEdition.shamarly ? 1 : 0;

  /// The pager position whose turns [MushafPage.turning] follows.
  ScrollPosition? _turnPos;

  void _onTurning() =>
      MushafPage.turning.value = _turnPos?.isScrollingNotifier.value ?? false;

  /// Follows the pager's position (a new controller brings a new one), so
  /// page bakes wait until a turn settles.
  void _watchTurns() {
    final c = _controller;
    final pos = c != null && c.hasClients ? c.position : null;
    if (identical(pos, _turnPos)) return;
    _turnPos?.isScrollingNotifier.removeListener(_onTurning);
    _turnPos = pos;
    pos?.isScrollingNotifier.addListener(_onTurning);
    _onTurning();
  }

  @override
  Widget build(BuildContext context) {
    MushafScreen.debugBuildCount++;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _watchTurns();
      _measureLift();
    });
    if (!ref.watch(pagesInstalledProvider)) return const DownloadScreen();
    _window = (
      size: MediaQuery.sizeOf(context),
      brightness: MediaQuery.platformBrightnessOf(context),
      ratio: MediaQuery.devicePixelRatioOf(context),
    );
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    final surahs = ref.watch(surahsProvider).value;
    final edition = ref.watch(editionProvider);
    final pageCount = edition.pageCount;
    // Page numbers differ between editions: reopen at the same verse.
    ref.listen(editionProvider, (_, _) => _open(again: true));
    ref.listen(noRecitationProvider, (_, _) {
      final l = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          appToast(
            content: Text(
              l.riwayaNoRecitation(
                riwayaName(l, ref.read(editionProvider).riwaya),
              ),
            ),
          ),
        );
    });
    // Focus mode turned on or off (here, or in the settings), or the
    // reader asking the system's own bar to stay: the bars follow.
    ref.listen(
      settingsProvider.select((s) => (s.focusMode, s.focusSystemBars)),
      (_, _) => _applySystemBars(),
    );

    // Bookmarks are kept in Hafs numbers; a riwaya page shows each on the
    // riwaya verse that holds it.
    final riwaya = ref.watch(riwayaDataProvider).value;
    // Only the fawasil's own settings rebuild the screen.
    ref.watch(
      settingsProvider.select(
        (s) => (s.fasilStyle, s.fasilPlace, s.fasilMaterial, s.fasilTassel),
      ),
    );
    final fasilLook = FasilLook.of(context, ref.read(settingsProvider));
    final allMarks =
        ref.watch(bookmarkSetsProvider).value ?? const <BookmarkSetRow>[];
    // One path for every fasil, the four fixed ones and the named alike:
    // the tinted verse, or ribbons and tabs in the chosen look.
    final marks = fasilTints(allMarks, fasilLook, (m) {
      return editionKeyOf(riwaya, m.surah, m.ayah);
    });
    // Verses with a reflection note: their text shaded (not their
    // numbers), in every edition; a tap shows the note.
    final reflected = <VerseKey>{
      for (final (surah, ayah)
          in ref.watch(_reflectionMarkersProvider).value ??
              const <(int, int)>{})
        if (riwaya == null)
          (surah: surah, ayah: ayah)
        else
          ...riwaya.versesOnHafs(surah, ayah),
    };
    final reflectionColor = context.look.accent.withValues(
      alpha: context.tokens.mode.isLight ? .16 : .22,
    );
    final fawasil = fasilMarksOf(
      allMarks,
      fasilLook,
      (m) => ref.watch(versePageProvider((m.surah, m.ayah))).value ?? m.page,
    );
    if (MushafScreen.debugFreshFawasil || !_sameFawasil(fawasil, _fawasil)) {
      _fawasil = fawasil;
      _fawasilByPage.clear();
    }
    List<FasilMark> fawasilOn(int pg) => _fawasilByPage[pg] ??= [
      for (final f in _fawasil)
        if (f.page == pg) f,
    ];

    // Only what the screen shows: a change to any other setting does not
    // build it again.
    final settings = ref.watch(
      settingsProvider.select(
        (s) => (
          readingSpeed: s.readingSpeed,
          focusMode: s.focusMode,
          sajdahTimer: s.sajdahTimer,
          markerStyle: s.markerStyle,
          markerTint: s.markerTint,
          focusTools: s.focusTools,
          highlightDivineNames: s.highlightDivineNames,
          tajweedColors: s.tajweedColors,
          tajweedHues: s.tajweedHues,
          pageFill: s.pageFill,
          effectivePlayerStyle: s.effectivePlayerStyle,
          splitTranslation: s.splitTranslation,
          underVerse: s.underVerse,
          twoPageSpread: s.twoPageSpread,
          landscapeFit: s.landscapeFit,
          // Read in _zoomablePage.
          zoomControls: s.zoomControls,
          announceVerseNumber: s.announceVerseNumber,
          pageTurn: s.pageTurn,
          // Read through getters in the build (_focusTools, _touchReading).
          focusToolsShown: s.focusToolsShown,
          touchReading: s.touchReading,
          autoScrollSpeed: s.autoScrollSpeed,
        ),
      ),
    );
    // The khatma counts nothing in a hifz test or recitation mode, and
    // follows the reading speed and the view.
    _tracker
      ..suspend(_hiding || _testing)
      ..mode = _autoScroll ? 'scroll' : 'page'
      ..minDwell = Duration(seconds: settings.readingSpeed.secondsPerPage);
    // Focus mode: the page alone, with no frame and nothing under it.
    final focus = settings.focusMode;
    // The current page's verses: recitation mode hides them, and after an
    // edition change they arrive later, so the page must rebuild then.
    ref.watch(pageAyahsProvider(_page));
    // Whether a recitation plays, not where it is: the verse and the word
    // being recited are drawn by each page's [RecitedPage], so the screen
    // is not built again for every word.
    final reciting = ref.watch(
      recitationProvider.select(
        (r) => (active: r.active, standalone: r.clip?.standalone ?? false),
      ),
    );
    // The verses of prostration, at hand for touch reading.
    if (settings.sajdahTimer) ref.watch(sajdahPositionsProvider);
    ref.listen(
      recitationProvider.select((r) => (r.surah, r.ayah, r.word, r.loading)),
      (before, now) {
        if (now.$2 == null) return;
        // A recitation of another riwaya (from the listening screen): its
        // verse numbers are not this mushaf's.
        if (ref.read(recitationProvider).foreign) return;
        // While a file loads, the verse reported is the new file's start
        // until it is placed at the verse: following it turned the page to
        // the surah's first page whenever the reader changed reciter.
        if (!recitationTurnsPage(before, now, edition)) return;
        _follow((surah: now.$1, ayah: now.$2!), now.$3);
      },
    );
    final markerImages = ref.watch(markerImagesProvider).value;
    // «Follows the theme»: the theme's own marker, or Zakhrafa's rosette.
    final themeArt = settings.markerStyle == MarkerStyle.theme
        ? watchThemeArt(context, ref)
        : null;
    final markerStyle = settings.markerStyle != MarkerStyle.theme
        ? settings.markerStyle
        : context.tokens.style.art != null
        ? MarkerStyle.theme
        : MarkerStyle.rosette16;
    final markerLook =
        markerStyle == MarkerStyle.traditional && settings.markerTint == null
        ? null
        : MarkerLook(
            style: markerStyle,
            image: markerImages?[markerStyle],
            art: themeArt?.marker,
            tint: settings.markerTint == null
                ? null
                : Color(settings.markerTint!),
            paper: t.paper,
            ink: t.ink,
            artTint: t.artTint,
          );

    // Elderly mode: no small icon-only tools on the page; the same tools
    // are labelled buttons in the bottom bar (in focus mode, in its tools).
    _ReadingTools readingTools({bool labelled = false}) =>
        _readingTools(ref, labelled: labelled);
    final tools = context.tokens.elderly ? null : readingTools();
    // Focus mode's «القائمة»: a long press on the page opens the window
    // with every tool.
    final menu = focus && settings.focusTools == FocusTools.menu;

    bool isCoverPage(int pg) =>
        pg == 0 || (edition == MushafEdition.shamarly && pg == 1);

    Widget bareOf(int pg) {
      if (isCoverPage(pg)) {
        return CoverPage(onTap: _onPageTap);
      }
      // The first two pages of the text (al-Fatiha, the opening of
      // al-Baqarah) sit in the ornate opening frame.
      final openingSurah = switch (edition) {
        MushafEdition.shamarly => pg == 2 || pg == 3 ? pg - 1 : null,
        _ => pg <= 2 ? pg : null,
      };
      final testUnits = _testing && pg == _page
          ? ref.watch(pageRevealUnitsProvider(pg)).value ??
                const <VerseKey, RevealUnits>{}
          : const <VerseKey, RevealUnits>{};
      final testCovers = _testing && pg == _page
          ? _test.covers(_pageKeys(pg), testUnits)
          : null;
      final jumps = _tapJumps(reciting.active, standalone: reciting.standalone);
      final memo = _testing ? null : _memo;
      final memoBoxes = memo == null
          ? const <MemoWord, List<Rect>>{}
          : ref.watch(pageWordBoxesProvider(pg)).value ??
                const <MemoWord, List<Rect>>{};
      final memoWhole = memo?.wholeVersesOn(_pageKeys(pg), memoBoxes);
      final tasmeeWordBoxes = (_inlineTasmee != null || _mushafHidden)
          ? ref.watch(pageWordBoxesProvider(pg)).value
          : null;
      final tasmeeOverlay = _inlineTasmee != null
          ? buildInlineTasmeeOverlayForPage(
              pageWords: _inlineTasmeeWordsByPage[pg] ?? const [],
              boxes: tasmeeWordBoxes,
              session: _inlineTasmee!,
              peekAll: _inlineTasmeePeek,
              tasmeeColors: context.tasmeeColors,
              gold: context.tokens.colors.goldText,
              paper: context.tokens.colors.paper,
              muted: context.tokens.colors.muted,
            )
          : _mushafHidden
          ? buildWordPeekOverlayForPage(
              pageKeys: _pageKeys(pg),
              boxes: tasmeeWordBoxes,
              peekedWordCounts: _peekedWordCounts,
            )
          : null;
      final voiceFollowBoxes =
          (_voiceFollowWord != null &&
              _inlineTasmee == null &&
              !reciting.active)
          ? ref.watch(pageWordBoxesProvider(pg)).value
          : null;
      final voiceActiveWord = _voiceFollowWord == null
          ? null
          : voiceFollowBoxes?[_voiceFollowWord!]?.reduce(
              (a, b) => a.expandToInclude(b),
            );
      final interaction = PageInteraction(
        // The reader's selection, or else (set by [RecitedPage]) the verse
        // being recited.
        selection: _selA != null
            ? _selectionOn(pg)
            : _menuVerse != null
            ? {_menuVerse!}
            : const {},
        marks: marks,
        glow: _glow,
        activeWord: voiceActiveWord,
        selectionMark: _selA != null && !_multi && pg == _firstSelPage
            ? _selectionMark
            : null,
        onTap: _onPageTap,
        onVerseLongPress: (v) {
          void openMenu() {
            if (menu) {
              unawaited(_openFocusMenu(pg, v));
              return;
            }
            _setChrome(false);
            setState(() {
              _selA = _selB = v;
              _pageA = _pageB = pg;
              _pickWord = false;
            });
          }

          // A verse with a reflection note: the note first, the verse's
          // menu one tap away.
          if (reflected.contains(v) && !_multi) {
            HapticFeedback.selectionClick();
            final h = hafsKeyOf(_riwaya, v);
            unawaited(
              showReflectionNotes(
                context,
                surah: h.surah,
                ayah: h.ayah,
                onVerseMenu: openMenu,
              ),
            );
            return;
          }
          if (menu) {
            unawaited(_openFocusMenu(pg, v));
            return;
          }
          HapticFeedback.selectionClick();
          _setChrome(false);
          setState(() {
            _selA = _selB = v;
            _pageA = _pageB = pg;
            _pickWord = false;
          });
        },
        onPageLongPress: menu
            ? () => unawaited(_openFocusMenu(pg, null))
            : null,
        onMarkerTap: (v) => _toggleMark(v, pg),
        // Selecting several verses: a tap on a verse (on this page or a later
        // or earlier one) extends the selection to it. While listening, it
        // moves the recitation there.
        onVerseTap: _multi
            ? (v, _) => _extendTo(v, pg)
            // The verse services are open: a tap on any verse closes them,
            // as a tap anywhere else on the page does.
            : _selA != null
            ? (_, _) => setState(() => _selA = _selB = null)
            : jumps
            ? (v, point) => _listenFrom(v, pg, point)
            : reflected.isNotEmpty || _touchReading
            ? (v, _) {
                // A verse with a reflection note shows it, in touch
                // reading too.
                if (reflected.contains(v)) {
                  final h = hafsKeyOf(_riwaya, v);
                  unawaited(
                    showReflectionNotes(context, surah: h.surah, ayah: h.ayah),
                  );
                  return;
                }
                if (_touchReading) return _touch(v);
                _onPageTap();
              }
            : null,
        // Screen readers: while listening, the action moves the
        // recitation to the verse; otherwise it starts it there.
        onListenFrom: jumps
            ? (v) => _listenFrom(v, pg, null)
            : (v) => ref
                  .read(recitationProvider.notifier)
                  .play(v.surah, from: v.ayah),
        onTafsir: (v) {
          final h = hafsKeyOf(_riwaya, v);
          final riwaya = edition.riwaya;
          // A half sheet over the page; the route stays for other entries.
          showTafsirSheet(
            context,
            surah: h.surah,
            ayah: h.ayah,
            riwaya: riwaya == Riwaya.hafs ? null : riwaya,
            riwayaAyah: riwaya == Riwaya.hafs ? null : v.ayah,
          );
        },
        touched: _touchReading ? _touched : null,
        shaded: reflected,
        shadeColor: reflected.isEmpty ? null : reflectionColor,
        onShadeRemove: _selA != null || _multi
            ? null
            : (v) {
                final h = hafsKeyOf(_riwaya, v);
                unawaited(
                  removeReflectionsOn(
                    context,
                    ref,
                    surah: h.surah,
                    ayah: h.ayah,
                  ),
                );
              },
        touchColor: _touchReading
            ? (context.tokens.mode.isLight
                  ? const Color(0x33D0453B)
                  : const Color(0x40FF8A80))
            : null,
        onHandleDrag: (start, v) => setState(() {
          if (start) {
            _selA = v;
            _pageA = pg;
          } else {
            _selB = v;
            _pageB = pg;
          }
        }),
        markerLook: markerLook,
        // Recitation mode covers the page being drawn, whatever the page
        // count says: after an edition change the two can differ for a
        // moment (turning the page ends the mode anyway).
        hidden: tasmeeOverlay != null
            ? tasmeeOverlay.hidden
            : _testing
            ? testCovers?.hidden
            : _recite
            ? _hiddenOn(pg)
            : memoWhole != null && memoWhole.isNotEmpty
            ? memoWhole
            : null,
        revealedWords: tasmeeOverlay != null
            ? tasmeeOverlay.revealedWords
            : _testing
            ? _test.shownPieces(_pageKeys(pg), testUnits)
            : const {},
        wordTints: tasmeeOverlay?.wordTints ?? const {},
        wordOverlay: tasmeeOverlay?.wordOverlay,
        // A hifz test follows the last word shown.
        follow: _testing
            ? _test
                  .shownPieces(_pageKeys(pg), testUnits)
                  .values
                  .lastWhere((w) => w.isNotEmpty, orElse: () => const [])
                  .lastOrNull
            : null,
        // A tap shows a covered verse, or covers it again; in a hifz test
        // it shows the verse's next word.
        onHiddenTap: (v) {
          if (_inlineTasmee != null) {
            _inlineTasmee?.hint();
            return;
          }
          if (_mushafHidden) {
            _peekNextWord(pg, v);
            return;
          }
          setState(
            () => memo != null
                ? memo.revealVerse(v)
                : _testing
                ? _test.revealPiece(v, testUnits[v])
                : _revealed.contains(v)
                ? _revealed.remove(v)
                : _revealed.add(v),
          );
        },
        ornateOpening: openingSurah != null,
        showHandles: _multi,
        divineNames: settings.highlightDivineNames && _inlineTasmee == null
            ? ref.watch(divineNameBoxesProvider(pg)).value ?? const []
            : const [],
        divineColor: settings.highlightDivineNames && _inlineTasmee == null
            ? (context.tokens.mode.isLight
                  ? const Color(0xFFC62828)
                  : const Color(0xFFFF8A80))
            : null,
        emphasisLines:
            ref.watch(frameInfoProvider(pg)).value?.basmalaLines ?? const {},
        onPick: _pickWord && pg == _page
            ? (point, verse) => _pickAt(pg, point, verse)
            : memo != null
            ? (point, verse) => _memoTap(pg, point, verse)
            : null,
        coveredWords: memo?.hiddenOn(memoBoxes) ?? const {},
        cueWords: memo?.cuesOn(memoBoxes) ?? const {},
        hiddenPlace: (_inlineTasmee != null || _mushafHidden || _recite)
            ? ref.watch(memorizePrefsProvider.select((p) => p.reciteLines))
                  ? HiddenPlace.lines
                  : HiddenPlace.blank
            : ref.watch(memorizePrefsProvider.select((p) => p.place)),
        onPickDrag: memo == null || _pickWord
            ? null
            : (a, b) => _memoDrag(pg, a, b),
        // Screen readers: each verse by its surah and number, then its
        // text as stored (Tanzil's plain text, which reads aloud well).
        // Without «announce the verse number» the text alone is read
        // (the name stays while the text is not loaded yet).
        verseLabel: (v) =>
            !settings.announceVerseNumber &&
                ref
                        .read(pageAyahsProvider(pg))
                        .value
                        ?.any(
                          (a) => a.surah == v.surah && a.number == v.ayah,
                        ) ==
                    true
            ? ''
            : l.verseLabel(
                surahs == null ? '' : surahName(context, surahs[v.surah - 1]),
                NumberFormatter(Localizations.localeOf(context))(v.ayah),
              ),
        verseText: (v) => ref
            .read(pageAyahsProvider(pg))
            .value
            ?.where((a) => a.surah == v.surah && a.number == v.ayah)
            .firstOrNull
            ?.textSearch,
        tajweedColor: settings.tajweedColors
            ? (rule) => tajweedHueOf(
                rule,
                settings.tajweedHues,
              )?.on(darkPaper: !context.tokens.mode.isLight)
            : null,
        tajweed: settings.tajweedColors
            ? ref.watch(tajweedPageProvider(pg)).value ?? ''
            : '',
        fill: focus ? settings.pageFill : null,
      );
      final pageBody = RecitedPage(
        page: pg,
        interaction: interaction,
        followVerse: _selA == null && _menuVerse == null,
        builder: (interaction) => switch (edition) {
          MushafEdition.madina1405 => OldMushafPage(
            page: pg,
            interaction: interaction,
          ),
          MushafEdition.shamarly => ShamarlyMushafPage(
            page: pg,
            interaction: interaction,
          ),
          // The new Madina edition and the riwaya editions: KFGQPC's SVG
          // page artwork. Keyed by edition so a switch loads the other
          // pages.
          _ => MushafPage(
            key: ValueKey('${edition.name}/$pg'),
            page: pg,
            interaction: interaction,
          ),
        },
      );
      final pageWidget = pageBody;
      final info = ref.watch(frameInfoProvider(pg)).value;
      void openIndex(String tab) {
        final a = ref.read(pageAyahsProvider(pg)).value?.firstOrNull;
        context.push(
          '/mushaf/index?tab=$tab&p=$pg'
          '${a == null ? '' : '&s=${a.surah}'}'
          '${info == null ? '' : '&j=${info.juz}'}'
          '${info?.hizb == null ? '' : '&h=${info!.hizb}'}',
        );
      }

      // Focus mode: no frame at all. The opening pages keep their text
      // only (the top bar names the surah), as wide as the screen and
      // centred; the cover stays as it is.
      if (focus) {
        return Padding(
          padding: _focusPagePadding,
          // No frame and no paper: the page lies on the screen's background.
          child: pageWidget,
        );
      }

      if (openingSurah != null) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(4, 14, 4, 0),
          child: OpeningPage(
            page: pg,
            surah: openingSurah,
            onPageTap: _goToPage,
            onSurahTap: () => openIndex('surahs'),
            onSurahLongPress: () => _surahSheet(pg),
            child: pageWidget,
          ),
        );
      }

      return Padding(
        padding: const EdgeInsets.fromLTRB(4, 14, 4, 0),
        child: IlluminatedFrame(
          info: info,
          onJuzTap: () => openIndex('juz'),
          onHizbTap: () => openIndex('hizb'),
          onSurahTap: () => openIndex('surahs'),
          onSurahLongPress: () => _surahSheet(pg),
          onJuzLongPress: info == null
              ? null
              : () => _scopeSheet(PrintScope(PrintScopeKind.juz, info.juz), pg),
          onHizbLongPress: info?.hizb == null
              ? null
              : () => _scopeSheet(
                  PrintScope(PrintScopeKind.hizb, info!.hizb!),
                  pg,
                ),
          onBannerLongPress: (surah) =>
              _scopeSheet(PrintScope(PrintScopeKind.surah, surah), pg),
          onPageTap: _goToPage,
          linePadding: edition == MushafEdition.shamarly
              ? shamarlyLinePadding
              : null,
          child: pageWidget,
        ),
      );
    }

    // A page with its fawasil over it, inside the page turn's boundary, so
    // they turn with it. In a spread they lie in the spine instead.
    Widget pageOf(int pg, {bool bookmarks = true}) {
      final page = bareOf(pg);
      if (!bookmarks || isCoverPage(pg)) return page;
      return FasilPageLayer(
        marks: fawasilOn(pg),
        look: fasilLook,
        outerRight: _spreads.isRightPage(pg),
        focus: focus,
        onLongPress: _fasilActions,
        child: page,
      );
    }

    // Past the last page: the khatm dua, in every edition.
    Widget pageAt(int i) =>
        i + _first > pageCount ? const KhatmDuaPage() : pageOf(i + _first);

    bool isCover(int pg) =>
        pg == 0 || (edition == MushafEdition.shamarly && pg == 1);

    /// The strip under the pages, for the page (or spread) the pager has
    /// settled on: it does not change while a page is being turned.
    Widget readingBar() {
      final pages = _pagesAt(_barHold ?? _indexOf(_page));
      final cover = pages.every(isCover);
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        // Laid out as the mushaf is: the quarter on the right, the next
        // page's first word on the left.
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: ReadingBar.of(
            [
              for (final pg in pages)
                isCover(pg) ? null : ref.watch(frameInfoProvider(pg)).value,
            ],
            key: const ValueKey('reading-bar'),
            page: pages.last,
            // Recitation mode: the next page's first word would give it away.
            showCatchword: !_hiding && !_testing,
            coverCatchword: cover
                ? (ref.watch(basmalaProvider).value ?? '')
                      .split(' ')
                      .take(2)
                      .join(' ')
                : null,
            tools: cover ? null : tools,
          ),
        ),
      );
    }

    // A visit: the way back, and «تابع من هنا», under the page. Not during
    // a hifz test, memorizing or auto-scroll, which have bars of their own.
    final onVisit =
        _place.visiting &&
        _visitKnown &&
        !_testing &&
        _memo == null &&
        !_autoScroll;
    final visitBar = onVisit && !_place.barClosed;
    final scrubbing = _scrubPage ?? _page;
    final range = _range();
    final shownPages = _pagesAt(_barHold ?? _indexOf(_page));
    final playerStyle = settings.effectivePlayerStyle;
    final focusBar = !focus
        ? null
        : _FocusTopBar(
            key: const ValueKey('focus-bar'),
            onIndex: () => context.push('/mushaf/index'),
            onGoTo: _goToPage,
            onLongPress: (kind, info) => kind == PrintScopeKind.surah
                ? _surahSheet(info.page)
                : _scopeSheet(
                    PrintScope(
                      kind,
                      kind == PrintScopeKind.juz ? info.juz : info.hizb!,
                    ),
                    info.page,
                  ),
            wird: const WirdIndicator(dense: true),
            infos: [
              for (final pg in shownPages)
                isCover(pg) ? null : ref.watch(frameInfoProvider(pg)).value,
            ],
            actions: [
              (Icons.fullscreen_exit, l.focusExit, _exitFocus),
              if (settings.focusTools == FocusTools.button) ...[
                (
                  Icons.tune,
                  _focusTools ? l.focusHideTools : l.focusShowTools,
                  _toggleFocusTools,
                ),
                (Icons.menu, l.showMenus, () => _setChrome(true)),
              ],
            ],
          );
    return AppBackScope(
      // Back first takes down what the reader put up on the page.
      busy: _backUnwinds,
      onUnwind: _unwindOnBack,
      child: Theme(
        data: withMushafFonts(
          Theme.of(context),
          ref.watch(settingsProvider.select((s) => s.uiFont)),
        ),
        child: _keyboard(
          Scaffold(
            backgroundColor: t.bg,
            // The keyboard (go to page, a fasil's name, …) rises over the page
            // and never moves or shrinks it: laying the page out anew at every
            // step of the keyboard's slide re-baked it each frame. The dialogs
            // and sheets that hold the fields lift themselves above it.
            resizeToAvoidBottomInset: false,
            body: _WithoutKeyboard(
              child: Listener(
                behavior: HitTestBehavior.translucent,
                onPointerDown: (_) => _clearGlow(),
                child: Stack(
                  children: [
                    // The frame and the space above and below the page open the
                    // menus too; a tap on the page itself or on a frame label is
                    // taken by that (deeper) widget first.
                    // Wide screens may show the chosen texts beside the page.
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: _onPageTap,
                            onLongPress: menu
                                ? () => unawaited(_openFocusMenu(_page, null))
                                : null,
                            child: ValueListenableBuilder<double>(
                              valueListenable: _foot,
                              builder: (context, foot, page) => SafeArea(
                                // Focus mode's bar stands in the room above the page.
                                top: !focus,
                                // While listening, the page sits above the player bar so the
                                // catchword and the reading tools stay visible. The
                                // floating players stay over the page instead.
                                minimum: EdgeInsets.only(
                                  bottom: math.max(
                                    reciting.active &&
                                            !_autoScroll &&
                                            playerStyle == PlayerStyle.normal
                                        ? MediaQuery.paddingOf(context).bottom +
                                              12 +
                                              PlayerBar.roomFor(
                                                context,
                                                MediaQuery.sizeOf(context)
                                                        .width -
                                                    24,
                                              )
                                        : 0,
                                    foot == 0 ? 0 : 12 + foot + 8,
                                  ),
                                ),
                                child: page!,
                              ),
                              child: _lifted(
                                Column(
                                  children: [
                                    ?focusBar,
                                    Expanded(
                                      child: _autoScroll
                                          ? LayoutBuilder(
                                              builder: (context, box) {
                                                // Sideways a page is as wide as the screen,
                                                // as it is when the pages are turned.
                                                final fit = fitWidthHeight(
                                                  box.biggest,
                                                  largeDevice:
                                                      context.isLargeDevice,
                                                  fit: settings.landscapeFit,
                                                );
                                                final scroll = _scrollFor(
                                                  box.biggest,
                                                  fit ?? box.maxHeight,
                                                );
                                                return ListView.builder(
                                                  key: ObjectKey(scroll),
                                                  controller: scroll,
                                                  itemExtent: _pageExtent,
                                                  itemCount:
                                                      pageCount + 2 - _first,
                                                  itemBuilder: (context, i) =>
                                                      pageAt(i),
                                                );
                                              },
                                            )
                                          // Opening: the picture of the page left
                                          // (when it is this one), not a spinner.
                                          : _controller == null
                                          ? _withPlaceholder(
                                              Semantics(
                                                label: l.loadingLabel,
                                                child: const SizedBox.expand(),
                                              ),
                                            )
                                          // The pages turn under one reading bar, which
                                          // stays put.
                                          : _withPlaceholder(
                                              RepaintBoundary(
                                                key: _shotKey,
                                                child: Column(
                                                  children: [
                                                    Expanded(
                                                      child: Stack(
                                                        children: [
                                                          Positioned.fill(
                                                            child: NotificationListener<ScrollNotification>(
                                                              onNotification:
                                                                  _onPagerScroll,
                                                              child:
                                                                  // The mushaf opens from the right in every interface language.
                                                                  Directionality(
                                                                    textDirection:
                                                                        TextDirection
                                                                            .rtl,
                                                                    child: LayoutBuilder(
                                                                      builder: (context, box) {
                                                                        // A wide screen held sideways shows two
                                                                        // pages; not in a hifz test, which is one
                                                                        // page at a time.
                                                                        final spread =
                                                                            settings.twoPageSpread &&
                                                                            !_testing &&
                                                                            showsSpread(
                                                                              box.biggest,
                                                                              largeDevice: context.isLargeDevice,
                                                                            );
                                                                        if (spread !=
                                                                            _spread) {
                                                                          WidgetsBinding.instance.addPostFrameCallback(
                                                                            (
                                                                              _,
                                                                            ) => _setSpread(
                                                                              spread,
                                                                            ),
                                                                          );
                                                                        }
                                                                        // A mouse and a trackpad drag the pages
                                                                        // like a finger; the wheel turns them.
                                                                        return Listener(
                                                                          onPointerSignal:
                                                                              _onWheel,
                                                                          child: FadeTransition(
                                                                            opacity:
                                                                                _jumpFade,
                                                                            child: ScrollConfiguration(
                                                                              behavior: ScrollConfiguration.of(
                                                                                context,
                                                                              ).copyWith(dragDevices: PointerDeviceKind.values.toSet()),
                                                                              child: PageView.builder(
                                                                                // A new controller (spreads turned on or off, another
                                                                                // edition) starts a new pager: the old one would keep its
                                                                                // place, now another page.
                                                                                key: ObjectKey(_controller),
                                                                                controller: _controller,
                                                                                physics: _isPageZoomed ? const NeverScrollableScrollPhysics() : null,
                                                                                // One more index after the last page: the khatm dua.
                                                                                itemCount: _spreads.count + 1,
                                                                                // The pages either side are built and their images
                                                                                // decoded before they are turned to, so a page turn
                                                                                // does not stop on a spinner.
                                                                                allowImplicitScrolling: true,
                                                                                onPageChanged: _onPageChanged,
                                                                                itemBuilder: (context, i) => PageTurnEffect(
                                                                                  controller: _controller,
                                                                                  index: i,
                                                                                  effect: settings.pageTurn,
                                                                                  isSpread: (j) => _spread && j >= 0 && j < _spreads.count && _pagesAt(j).length == 2,
                                                                                  child: () {
                                                                                    if (i >= _spreads.count) {
                                                                                      return const KhatmDuaPage();
                                                                                    }
                                                                                    final pages = _pagesAt(i);
                                                                                    if (pages.length == 1) {
                                                                                      final one = pageOf(pages.single);
                                                                                      final fit = fitWidthHeight(box.biggest, largeDevice: context.isLargeDevice, fit: settings.landscapeFit);
                                                                                      // In landscape fit-width mode, the page
                                                                                      // continues below the viewport.
                                                                                      return _zoomablePage(
                                                                                        i,
                                                                                        one,
                                                                                        fitWidthHeight: fit,
                                                                                        fitWidthStorageKey: PageStorageKey('fit-width-${pages.single}'),
                                                                                      );
                                                                                    }
                                                                                    // Right page first: the mushaf opens
                                                                                    // from the right.
                                                                                    return _zoomablePage(
                                                                                      i,
                                                                                      spread: true,
                                                                                      FasilSpineLayer(
                                                                                        right: fawasilOn(pages.first),
                                                                                        left: fawasilOn(pages.last),
                                                                                        look: fasilLook,
                                                                                        onLongPress: _fasilActions,
                                                                                        child: Row(
                                                                                          textDirection: TextDirection.rtl,
                                                                                          children: [for (final pg in pages) Expanded(child: pageOf(pg, bookmarks: false))],
                                                                                        ),
                                                                                      ),
                                                                                    );
                                                                                  }(),
                                                                                ),
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        );
                                                                      },
                                                                    ),
                                                                  ),
                                                            ),
                                                          ),
                                                          // The fawasil kept on other
                                                          // pages, folded at the top edge
                                                          // on the inner side.
                                                          if (fawasil
                                                              .isNotEmpty)
                                                            Positioned(
                                                              top: 0,
                                                              left:
                                                                  _spreads.isRightPage(
                                                                    shownPages
                                                                        .first,
                                                                  )
                                                                  ? 4
                                                                  : null,
                                                              right:
                                                                  _spreads.isRightPage(
                                                                    shownPages
                                                                        .first,
                                                                  )
                                                                  ? null
                                                                  : 4,
                                                              child: FoldedFawasil(
                                                                marks: [
                                                                  for (final f
                                                                      in fawasil)
                                                                    if (!shownPages
                                                                        .contains(
                                                                          f.page,
                                                                        ))
                                                                      f,
                                                                ],
                                                                look: fasilLook,
                                                                onTap: (f) =>
                                                                    _visitPage(
                                                                      f.page,
                                                                      fade:
                                                                          true,
                                                                    ),
                                                                onLongPress:
                                                                    _fasilActions,
                                                                semanticLabel: (f) =>
                                                                    l.fasilOnPage(
                                                                      f.name,
                                                                      NumberFormatter(
                                                                        Localizations.localeOf(
                                                                          context,
                                                                        ),
                                                                      )(f.page),
                                                                    ),
                                                              ),
                                                            ),
                                                        ],
                                                      ),
                                                    ),
                                                    if (!_autoScroll && !focus)
                                                      readingBar(),
                                                    // Focus mode's tools, while shown, take
                                                    // their own room under the page: the
                                                    // page's lines close up above them. At
                                                    // once, not animated: the page is drawn
                                                    // into an image of its exact size
                                                    // (MushafPage's bake), so every frame of
                                                    // a size animation drew it all again.
                                                    // The menus lie over it rather than
                                                    // resizing the page again.
                                                    if (!_autoScroll &&
                                                        focus &&
                                                        _focusTools)
                                                      _FocusToolsPanel(
                                                        key: const ValueKey(
                                                          'focus-tools',
                                                        ),
                                                        bar: readingBar(),
                                                        labelledTools:
                                                            context
                                                                .tokens
                                                                .elderly
                                                            ? readingTools(
                                                                labelled: true,
                                                              )
                                                            : null,
                                                      ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                    ),
                                    if (visitBar)
                                      VisitBar(
                                        onReturn: _goToSaved,
                                        onContinue: _continueHere,
                                        onClose: _place.closeBar,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (settings.splitTranslation &&
                            settings.underVerse.isNotEmpty &&
                            !_autoScroll &&
                            MediaQuery.sizeOf(context).width >= 900)
                          _SidePane(page: _page, riwaya: _riwaya),
                      ],
                    ),
                    // The menus come and go with a short fade and slide (at once
                    // when less motion is asked for).
                    // A light veil so the controls read as a layer over the page.
                    Positioned.fill(
                      child: Reveal(
                        visible: _chrome,
                        from: Offset.zero,
                        child: Semantics(
                          button: true,
                          label: l.hideMenus,
                          onTap: () => _setChrome(false),
                          excludeSemantics: true,
                          child: GestureDetector(
                            onTap: () => _setChrome(false),
                            child: ColoredBox(
                              color: context.look.frame.withValues(alpha: 0.32),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: Reveal(
                        visible: _chrome,
                        from: const Offset(0, -0.25),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _TopControls(
                              // Home in the middle, set apart.
                              emphasized: 2,
                              items: [
                                (
                                  Icons.list_alt,
                                  l.indexTitle,
                                  () => context.push('/mushaf/index'),
                                ),
                                (
                                  railIcon(RailItem.listen),
                                  l.sectionListen,
                                  _listenFromPage,
                                ),
                                (
                                  Icons.home_rounded,
                                  l.homeTitle,
                                  () => context.go('/'),
                                ),
                                (
                                  Icons.search_outlined,
                                  l.sectionSearch,
                                  () => context.push('/search'),
                                ),
                                (
                                  Icons.tune,
                                  l.settingsTitle,
                                  () => context.push('/settings'),
                                ),
                              ],
                            ),
                            // «ورد اليوم · 18 / 20» under the menus; a tap
                            // continues the khatma.
                            const Padding(
                              padding: EdgeInsets.only(top: 8),
                              child: WirdIndicator(),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Reveal(
                        visible: _chrome,
                        child: !_chrome
                            ? null
                            : _BottomControls(
                                page: scrubbing,
                                pageCount: pageCount,
                                label: _scrubLabel(context, scrubbing, surahs),
                                onChanged: (p) =>
                                    setState(() => _scrubPage = p),
                                onChangeEnd: (p) {
                                  setState(() => _scrubPage = null);
                                  _visitPage(p);
                                },
                              ),
                      ),
                    ),
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: 16,
                      child: Reveal(
                        visible: _autoScroll,
                        child: SafeArea(
                          top: false,
                          child: _AutoScrollBar(
                            paused: _paused,
                            speed: _speed,
                            onPause: () => setState(() => _paused = !_paused),
                            onSlower: () => ref
                                .read(settingsProvider.notifier)
                                .setAutoScrollSpeed(_speed - 1),
                            onFaster: () => ref
                                .read(settingsProvider.notifier)
                                .setAutoScrollSpeed(_speed + 1),
                            onClose: _stopAutoScroll,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 12,
                      child: Reveal(
                        visible:
                            playerStyle == PlayerStyle.normal &&
                            reciting.active &&
                            range == null &&
                            !_multi &&
                            !_chrome &&
                            !(focus && _focusTools),
                        from: const Offset(0, 0.4),
                        child: const SafeArea(top: false, child: PlayerBar()),
                      ),
                    ),
                    // «شكل المشغل»: the pill or the single button, over the page
                    // wherever the reader left it.
                    Positioned.fill(
                      child: Reveal(
                        visible:
                            playerStyle != PlayerStyle.normal &&
                            reciting.active &&
                            range == null &&
                            !_multi &&
                            !_chrome,
                        from: Offset.zero,
                        child: playerStyle == PlayerStyle.normal
                            ? null
                            : FloatingPlayer(style: playerStyle),
                      ),
                    ),
                    // The chosen edition is still downloading: say so, and that the
                    // new Madina edition is read meanwhile.
                    Positioned(
                      top: 0,
                      left: 24,
                      right: 24,
                      child: Reveal(
                        visible:
                            ref.watch(chosenEditionProvider) != edition &&
                            !_chrome,
                        from: const Offset(0, -0.25),
                        child: const SafeArea(child: DownloadingBanner()),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      left: 16,
                      right: 16,
                      child: Reveal(
                        visible: _multi,
                        from: const Offset(0, -0.25),
                        child: SafeArea(
                          child: _MultiSelectBar(
                            count: range?.length ?? 1,
                            onDone: () => setState(() => _multi = false),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 12,
                      child: Reveal(
                        visible: _testing && !_chrome,
                        from: const Offset(0, 0.4),
                        child: !_testing
                            ? null
                            : SafeArea(
                                top: false,
                                child: _testBar(context, surahs),
                              ),
                      ),
                    ),
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 12,
                      child: Reveal(
                        visible: _memo != null && !_testing && !_chrome,
                        from: const Offset(0, 0.4),
                        child: _memo == null || _testing
                            ? null
                            : SafeArea(
                                top: false,
                                child: _memoBar(context, surahs),
                              ),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      left: 16,
                      right: 16,
                      child: Reveal(
                        visible: _pickWord,
                        from: const Offset(0, -0.25),
                        child: SafeArea(
                          child: _WordPickBar(
                            onCancel: () => setState(() => _pickWord = false),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Reveal(
                        visible: range != null && !_multi,
                        from: const Offset(0, 0.15),
                        child: range == null || _multi
                            ? null
                            : NotificationListener<
                                SizeChangedLayoutNotification
                              >(
                                onNotification: (_) {
                                  WidgetsBinding.instance.addPostFrameCallback(
                                    (_) => _measureLift(),
                                  );
                                  return true;
                                },
                                child: SizeChangedLayoutNotifier(
                                  key: _servicesKey,
                                  child: _verseServices(
                                    ref,
                                    range,
                                    onClose: () =>
                                        setState(() => _selA = _selB = null),
                                  ),
                                ),
                              ),
                      ),
                    ),
                    // «ask»: a khatma that asks before counting, once a session
                    // has ended; never over the player, the menus or the sajdah
                    // card.
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 12,
                      // Seen once its room has been made (the next frame).
                      child: ValueListenableBuilder<double>(
                        valueListenable: _foot,
                        builder: (_, foot, child) => Opacity(
                          key: const ValueKey('khatma-foot'),
                          opacity: foot == 0 ? 0 : 1,
                          child: child,
                        ),
                        child: SizeReporter(
                          onSize: (size) {
                            if (mounted) _foot.value = size.height;
                          },
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              WirdCompletionBanner(
                                shownPages: shownPages,
                                allowed:
                                    !_chrome &&
                                    !_testing &&
                                    !_hiding &&
                                    !_autoScroll &&
                                    !_multi &&
                                    range == null &&
                                    !onVisit &&
                                    !reciting.active &&
                                    !(focus && _focusTools) &&
                                    ref.watch(sajdahCardProvider) == null,
                              ),
                              AskCreditLine(
                                currentSession: () => _tracker.session,
                                allowed:
                                    !_chrome &&
                                    !_testing &&
                                    !_hiding &&
                                    !_autoScroll &&
                                    !_multi &&
                                    range == null &&
                                    !onVisit &&
                                    !reciting.active &&
                                    !(focus && _focusTools) &&
                                    ref.watch(sajdahCardProvider) == null,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SajdahCardLayer(),
                    // Morphing stock tools button on the opposite side of the
                    // Unpeek/Peek & Mic controls, hidden/shown with UI chrome.
                    PositionedDirectional(
                      start: 14,
                      bottom: 112,
                      child: Reveal(
                        visible:
                            _chrome &&
                            !_autoScroll &&
                            !_multi &&
                            !_pickWord &&
                            (!_voiceSearchOpen || _voiceSearchFollowing) &&
                            _inlineTasmee == null &&
                            !_testing &&
                            !shownPages.every(isCover),
                        from: const Offset(-0.35, 0),
                        child: SafeArea(
                          top: false,
                          child: MushafStockToolsFab(
                            chromeVisible: _chrome,
                            items: [
                              MushafStockToolItem(
                                icon: Icons.screen_rotation_outlined,
                                label: l.oneVerse,
                                onTap: _openOneVerse,
                              ),
                              MushafStockToolItem(
                                icon: Icons.headphones_outlined,
                                label: l.listen,
                                active: reciting.active,
                                onTap: _listenFromPage,
                              ),
                              MushafStockToolItem(
                                icon: Icons.menu_book_outlined,
                                label: l.goToPage,
                                onTap: _goToPage,
                              ),
                              MushafStockToolItem(
                                icon: Icons.visibility_outlined,
                                label: l.reciteMode,
                                active: _recite,
                                onTap: _startRecite,
                              ),
                              MushafStockToolItem(
                                icon: Icons.psychology_outlined,
                                label: l.memorizeMode,
                                active: _memo != null,
                                onTap: _toggleMemorize,
                              ),
                              MushafStockToolItem(
                                icon: _touchReading
                                    ? Icons.touch_app
                                    : Icons.touch_app_outlined,
                                label: l.touchReading,
                                active: _touchReading,
                                onTap: _toggleTouchReading,
                              ),
                              MushafStockToolItem(
                                icon: Icons.keyboard_double_arrow_down,
                                label: l.autoScroll,
                                onTap: _startAutoScroll,
                              ),
                              MushafStockToolItem(
                                icon: Icons.view_agenda_outlined,
                                label: l.continuousView,
                                onTap: _openContinuous,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // On-screen Unpeek/Peek and unified Mic (Search / Tasmee)
                    // buttons with explanatory labels, hidden/shown with chrome.
                    PositionedDirectional(
                      end: 14,
                      bottom: 112,
                      child: Reveal(
                        visible:
                            _chrome &&
                            !_autoScroll &&
                            !_multi &&
                            !_pickWord &&
                            (!_voiceSearchOpen || _voiceSearchFollowing) &&
                            _inlineTasmee == null &&
                            !_testing &&
                            !shownPages.every(isCover),
                        from: const Offset(0.35, 0),
                        child: SafeArea(
                          top: false,
                          child: MushafFloatingControls(
                            hidden: _mushafHidden,
                            onToggleHide: _toggleMushafHide,
                            onMicTap: _onMushafMicTap,
                          ),
                        ),
                      ),
                    ),
                    if (_inlineTasmee != null)
                      Positioned(
                        left: 12,
                        right: 12,
                        bottom: 12,
                        child: SafeArea(
                          top: false,
                          child: MushafInlineTasmeeBar(
                            session: _inlineTasmee!,
                            peeking: _inlineTasmeePeek,
                            saving: _inlineTasmeeSaving,
                            onTogglePeek: () => setState(
                              () => _inlineTasmeePeek = !_inlineTasmeePeek,
                            ),
                            onHint: () => _inlineTasmee?.hint(),
                            onToggleListen: _toggleInlineTasmeeListen,
                            onSkipWaiting: () => _inlineTasmee?.skipWaiting(),
                            onStopAndSave: _stopAndSaveInlineTasmee,
                          ),
                        ),
                      ),
                    if (_voiceSearchOpen)
                      MushafVoiceSearchOverlay(
                        key: ValueKey(_voiceSearchGeneration),
                        onNavigateToAyah: _navigateToVoiceAyah,
                        onFollowAyah: _followVoiceAyah,
                        onClose: () => setState(() {
                          _voiceSearchOpen = false;
                          _voiceSearchFollowing = false;
                          _voiceFollowWord = null;
                        }),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The services of [range] (a verse or a stretch): the panel under the
  /// page, or ([embedded]) the verse part of focus mode's window, which
  /// [before] closes ahead of each service. [r] watches what the panel
  /// shows (the window watches from its own route).
  Widget _verseServices(
    WidgetRef r,
    List<VerseKey> range, {
    required VoidCallback onClose,
    VoidCallback? before,
    bool embedded = false,
  }) => buildVerseServices(
    context,
    r,
    range,
    riwayaData: _riwaya,
    page: () => _rangeFirstPage(range),
    onClose: onClose,
    before: before,
    embedded: embedded,
    verseText: () => _verseText(range),
    clearSelection: () => setState(() => _selA = _selB = null),
    onMultiSelect: () {
      _setChrome(false);
      setState(() {
        _selA = range.first;
        _selB = range.last;
        _multi = true;
      });
    },
    onWordStudy: () {
      _setChrome(false);
      setState(() {
        _selA = _selB = null;
        _pickWord = true;
      });
    },
    onMemorize: _testing
        ? null
        : () => _startMemorize(
            scope: MemorizeScope.verses(range.first, range.last),
          ),
  );

  /// Keys for a keyboard (desktop, or a tablet's): the arrows and page
  /// keys turn the page (the mushaf opens from the right, so left is
  /// forward), space starts and pauses the recitation, G goes to a page,
  /// / or Ctrl/Cmd+F searches, Escape clears the selection or the menus.
  /// Turns [by] pages (positive is forward: to the left).
  void _turn(int by) {
    final c = _controller;
    if (c == null || !c.hasClients || _autoScroll) return;
    _userTurn = true;
    c.animateToPage(
      (c.page?.round() ?? 0) + by,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  /// When the mouse wheel last turned a page: one notch, one page.
  DateTime _lastWheelTurn = DateTime(0);

  /// The mouse wheel turns the page: down or right is forward. A trackpad
  /// swipe comes as a drag instead (see the page view's scroll behaviour).
  void _onWheel(PointerSignalEvent e) {
    if (_isPageZoomed) return;
    if (e is! PointerScrollEvent || e.kind == PointerDeviceKind.trackpad) {
      return;
    }
    final now = DateTime.now();
    if (now.difference(_lastWheelTurn) < const Duration(milliseconds: 350)) {
      return;
    }
    final d = e.scrollDelta.dy.abs() >= e.scrollDelta.dx.abs()
        ? e.scrollDelta.dy
        : -e.scrollDelta.dx;
    if (d.abs() < 1) return;
    _lastWheelTurn = now;
    _turn(d > 0 ? 1 : -1);
  }

  Widget _keyboard(Widget child) {
    void turn(int by) => _turn(by);

    // Any touch keeps the reading time going (it stops after 3 minutes
    // without one).
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _tracker.touch(),
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () => turn(1),
          const SingleActivator(LogicalKeyboardKey.pageDown): () => turn(1),
          const SingleActivator(LogicalKeyboardKey.arrowRight): () => turn(-1),
          const SingleActivator(LogicalKeyboardKey.pageUp): () => turn(-1),
          const SingleActivator(LogicalKeyboardKey.space): () {
            final r = ref.read(recitationProvider);
            r.active
                ? unawaited(ref.read(recitationProvider.notifier).toggle())
                : _listenFromPage();
          },
          const SingleActivator(LogicalKeyboardKey.keyG): _goToPage,
          const SingleActivator(LogicalKeyboardKey.slash): () =>
              context.push('/search'),
          const SingleActivator(LogicalKeyboardKey.keyF, control: true): () =>
              context.push('/search'),
          const SingleActivator(LogicalKeyboardKey.keyF, meta: true): () =>
              context.push('/search'),
          const SingleActivator(LogicalKeyboardKey.escape): () {
            if (_selA != null || _multi) {
              setState(() {
                _selA = _selB = null;
                _multi = false;
              });
            } else {
              _setChrome(!_chrome);
            }
          },
        },
        child: Focus(autofocus: true, child: child),
      ),
    );
  }

  /// Extends the selection to [v] on [page] (selecting several verses).
  void _extendTo(VerseKey v, int page) {
    if ((page - _pageA).abs() >= _maxSelectionPages) return;
    setState(() {
      _selB = v;
      _pageB = page;
    });
  }

  int get _firstSelPage => _pageA < _pageB ? _pageA : _pageB;
  int get _lastSelPage => _pageA < _pageB ? _pageB : _pageA;

  /// The verses between the two selection ends, in order, over the pages
  /// they lie on.
  List<VerseKey>? _range() {
    if (_selA == null || _selB == null) return null;
    final keys = <VerseKey>[];
    for (var p = _firstSelPage; p <= _lastSelPage; p++) {
      final ayahs = ref.watch(pageAyahsProvider(p)).value;
      if (ayahs == null) return [_selA!];
      keys.addAll([for (final a in ayahs) (surah: a.surah, ayah: a.number)]);
    }
    final ia = keys.indexOf(_selA!);
    final ib = keys.indexOf(_selB!);
    if (ia < 0 || ib < 0) return [_selA!];
    return keys.sublist(ia < ib ? ia : ib, (ia < ib ? ib : ia) + 1);
  }

  /// The page the selection's first verse is on.
  int _rangeFirstPage(List<VerseKey> range) {
    for (var p = _firstSelPage; p <= _lastSelPage; p++) {
      final ayahs = ref.read(pageAyahsProvider(p)).value ?? const [];
      if (ayahs.any(
        (a) => a.surah == range.first.surah && a.number == range.first.ayah,
      )) {
        return p;
      }
    }
    return _page;
  }

  Set<VerseKey> _selectionOn(int page) => {...?_range()};

  /// Word study: the word under [point] (edition units) on [page]. A verse
  /// without word boxes there opens with its words to choose from; a tap
  /// outside any verse keeps waiting for a word. On a riwaya's pages only
  /// a word is taken ([_pickRiwayaWord]): the verse's words to choose
  /// from would be Hafs's.
  void _pickAt(int page, Offset point, VerseKey? verse) {
    final boxes = ref.read(pageWordBoxesProvider(page)).value ?? const {};
    final edition = ref.read(editionProvider);
    final hit = wordTapped(boxes, point, verse: verse, slop: _wordSlop);
    final riwaya = _riwaya;
    if (edition.isRiwaya && riwaya != null) {
      if (hit != null) unawaited(_pickRiwayaWord(riwaya, hit));
      return;
    }
    if (hit == null && verse == null) return;
    HapticFeedback.selectionClick();
    setState(() => _pickWord = false);
    showWordStudy(
      context,
      surah: hit?.$1 ?? verse!.surah,
      ayah: hit?.$2 ?? verse!.ayah,
      word: hit?.$3,
    );
  }

  /// Word study from a riwaya's page: the word picked is studied as the
  /// Hafs word it is when that is certain ([RiwayaData.hafsWord]: the
  /// same verse, word and letters); any other word says why it has none.
  Future<void> _pickRiwayaWord(RiwayaData riwaya, (int, int, int) hit) async {
    final (surah, ayah, word) = hit;
    unawaited(HapticFeedback.selectionClick());
    setState(() => _pickWord = false);
    final hafs = riwaya.toHafs(surah, ayah);
    (int, int, int)? target;
    if (hafs.length == 1) {
      final row = await ref.read(
        verseRowProvider((surah: hafs.first.surah, ayah: hafs.first.ayah))
            .future,
      );
      target = riwaya.hafsWord(surah, ayah, word, verseWords(row));
    }
    if (!mounted) return;
    if (target == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        appToast(content: Text(AppLocalizations.of(context).riwayaWordNoStudy)),
      );
      return;
    }
    unawaited(
      showWordStudy(
        context,
        surah: target.$1,
        ayah: target.$2,
        word: target.$3,
      ),
    );
  }

  /// How near a word's box a touch counts as on it: page units in the SVG
  /// editions, image pixels in the others.
  double get _wordSlop {
    final edition = ref.read(editionProvider);
    return edition == MushafEdition.madina1441 || edition.isRiwaya ? 2.0 : 6.0;
  }

  /// Touch reading: shades [v]; when it follows a verse of prostration,
  /// the sajdah card shows (with the timer on, not in a hifz test).
  void _touch(VerseKey v) {
    setState(() => _touched = v);
    if (!ref.read(settingsProvider).sajdahTimer || _testing) return;
    final sajdah = ref
        .read(sajdahPositionsProvider)
        .value
        ?.before(v.surah, v.ayah);
    if (sajdah == null) return;
    // Already up for it: it keeps counting.
    if (ref.read(sajdahCardProvider)?.verse == sajdah) return;
    ref.read(sajdahCardProvider.notifier).show(sajdah, SajdahFrom.reading);
  }

  /// A hifz test mutes the sajdah card (set after the frame: not while
  /// widgets build or unmount).
  void _muteSajdah(bool muted) {
    final notifier = _sajdahMuted;
    Future.microtask(() => notifier.set(muted));
  }

  /// Whether a tap on a verse moves the recitation there: while listening
  /// (playing or paused) in plain reading. Selecting, recitation mode, a
  /// hifz test, word picking and a tafsir played on its own keep their
  /// own taps.
  bool _tapJumps(bool active, {required bool standalone}) =>
      active &&
      !standalone &&
      !_multi &&
      _selA == null &&
      !_hiding &&
      !_testing &&
      !_pickWord;

  /// While listening, a tap on [v] (at [point] on [page], edition units)
  /// moves the recitation there: to the word tapped when the reader chose
  /// so and the page has that word's box, else to the verse's start. Touch
  /// reading shades the verse too. Verse and word numbers are those of
  /// the page, which a riwaya's recitations share.
  Future<void> _listenFrom(VerseKey v, int page, Offset? point) async {
    if (_touchReading) setState(() => _touched = v);
    int? word;
    if (point != null && ref.read(settingsProvider).tapJumpFromWord) {
      try {
        final boxes = await ref.read(pageWordBoxesProvider(page).future);
        word = wordUnder(boxes, point, verse: v, slop: _wordSlop)?.$3;
      } on Object {
        // No word boxes: from the verse's start.
      }
      if (!mounted) return;
    }
    final result = await ref
        .read(recitationProvider.notifier)
        .jumpTo(v.surah, v.ayah, word: word);
    if (!mounted) return;
    switch (result) {
      case VerseJump.jumped:
        unawaited(HapticFeedback.lightImpact());
      case VerseJump.noTiming:
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            appToast(
              behavior: SnackBarBehavior.floating,
              duration: const Duration(milliseconds: 1800),
              content: Text(AppLocalizations.of(context).tapJumpNoTiming),
            ),
          );
      case VerseJump.ignored:
        break;
    }
  }

  /// Starts listening from the first verse on the current page.
  void _listenFromPage() {
    final a = ref.read(pageAyahsProvider(_page)).value?.firstOrNull;
    if (a == null) return;
    _setChrome(false);
    ref.read(recitationProvider.notifier).play(a.surah, from: a.number);
  }

  /// Turns to the page of the verse being recited. A Shamarly verse may
  /// run over a page break: the page then follows the recited [word] when
  /// its box is known, and otherwise stays where the verse starts.
  Future<void> _follow(VerseKey v, int? word) async {
    // The reader went elsewhere meanwhile: until it is heard on this page.
    if (_detached) {
      final heard = {
        for (final p in _pagesAt(_indexOf(_page)))
          for (final a
              in ref.read(pageAyahsProvider(p)).value ?? const <AyahRow>[])
            (surah: a.surah, ayah: a.number),
      };
      if (!heard.contains(v)) return;
      _detached = false;
    }
    if (!ref.read(settingsProvider).followRecitation || _autoScroll) return;
    if (_selA != null || _multi) return;
    final edition = ref.read(editionProvider);
    final repo = ref.read(mushafRepositoryProvider);
    if (edition.isRiwaya) {
      // A riwaya's recitations are numbered by the riwaya, like its pages.
      final page = _riwaya?.pageOf(v.surah, v.ayah);
      if (!mounted || page == null || _onScreen(page)) return;
      _turnTo(page, const Duration(milliseconds: 350));
      return;
    }
    final row = await repo.ayah(v.surah, v.ayah);
    var page = row.pageIn(edition);
    if (edition == MushafEdition.shamarly && row.pageShamarlyEnd != page) {
      final pages = await repo.shamarlyWordPages(v.surah, v.ayah);
      if (word != null && pages[word] != null) {
        page = pages[word]!;
      } else if (_page >= row.pageShamarly && _page <= row.pageShamarlyEnd) {
        return; // already on a page of this verse
      }
    }
    if (!mounted || _onScreen(page)) return;
    // Elderly mode: a slower turn that is easy to follow.
    _turnTo(page, Duration(milliseconds: context.tokens.elderly ? 700 : 350));
  }

  /// Turns the pager to [page] for the recitation; at once, without an
  /// animation, while the app is in the background ([appOnScreen]).
  void _turnTo(int page, Duration duration) {
    final controller = _controller;
    if (controller == null || !controller.hasClients) return;
    if (!appOnScreen) {
      controller.jumpToPage(_indexOf(page));
      return;
    }
    controller.animateToPage(
      _indexOf(page),
      duration: duration,
      curve: Curves.easeInOut,
    );
  }

  Future<void> _setMark(
    MarkKind kind,
    VerseKey v,
    int page, {
    bool auto = false,
  }) => placeVerseServiceMark(
    context,
    _container,
    kind,
    v,
    hafsKeyOf(_riwaya, v),
    page,
    auto: auto,
  );

  /// The verses of [page]; watched, so the page rebuilds when they arrive.
  List<VerseKey> _pageKeys(int page) =>
      ref.watch(pageVersesProvider(page)).value ?? const [];

  Set<VerseKey> _hiddenOn(int page) => {
    for (final k in _pageKeys(page))
      if (!_revealed.contains(k)) k,
  };

  void _toggleTouchReading() {
    HapticFeedback.selectionClick();
    final on = !_touchReading;
    ref.read(settingsProvider.notifier).setTouchReading(on);
    setState(() => _touched = null);
    if (on) {
      final l = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          appToast(
            behavior: SnackBarBehavior.floating,
            duration: const Duration(milliseconds: 1800),
            content: Text(l.touchReadingOn),
          ),
        );
    }
  }

  /// Hifz test toolbar: reveal word by word or verse by verse, judge
  /// each verse, see its similar verses, and grade the unit.
  Widget _testBar(BuildContext context, List<SurahRow>? surahs) {
    final l = AppLocalizations.of(context);
    final digits = NumberFormatter(Localizations.localeOf(context));
    final units = ref.watch(pageRevealUnitsProvider(_page)).value ?? const {};
    final current = _test.current;
    final remembered = _test.results.values
        .where((r) => r == VerseResult.remembered)
        .length;
    final missed = _test.results.length - remembered;
    return _TestBar(
      verse: current == null || surahs == null
          ? null
          : '${surahName(context, surahs[current.surah - 1])} ${digits(current.ayah)}',
      result: current == null ? null : _test.results[current],
      byLine: current != null && units[current]?.byWord == false,
      counts: _test.results.isEmpty
          ? null
          : l.testCounts(digits(remembered), digits(missed)),
      similar: current == null
          ? 0
          : ref
                    .watch(similarCountProvider((current.surah, current.ayah)))
                    .value ??
                0,
      onSimilar: current == null
          ? null
          : () => showSimilarSheet(
              context,
              surah: current.surah,
              ayah: current.ayah,
            ),
      onNextWord: () =>
          setState(() => _test.revealNext(_pageKeys(_page), _units)),
      onNextVerse: () =>
          setState(() => _test.revealNextVerse(_pageKeys(_page), _units)),
      onAll: () => setState(() => _test.revealAll(_pageKeys(_page), _units)),
      onRemembered: current == null
          ? null
          : () => _judge(current, VerseResult.remembered),
      onMissed: current == null
          ? null
          : () => _judge(current, VerseResult.missed),
      onGrade: _gradeUnit,
      onClose: _closeTest,
    );
  }

  /// The reader judged a verse: kept for the unit's grade, and saved to
  /// the verse's strength on the hifz map.
  Future<void> _judge(VerseKey v, VerseResult r) async {
    unawaited(HapticFeedback.selectionClick());
    _testStartedAt ??= DateTime.now();
    setState(() => _test.grade(v, r, _pageKeys(_page), _units));
    await saveVerseResults(ref.read(userDatabaseProvider), {v: r});
  }

  /// Grades the unit under test (in a hifz test) or else the current page,
  /// and schedules its next review.
  Future<void> _gradeUnit() async {
    final repo = ref.read(hifzRepositoryProvider);
    final edition = ref.read(editionProvider);
    final kind = _hifzKind;
    final HifzUnit? unit;
    if (kind != null && widget.hifzFrom != null && widget.hifzTo != null) {
      final verses = await repo.versesOf(widget.hifzFrom!, widget.hifzTo!);
      unit = verses.isEmpty ? null : HifzUnit(kind, verses.first, verses.last);
    } else {
      unit = await repo.unit(HifzUnitKind.page, _page, edition);
    }
    if (unit == null || !mounted) return;
    final l = AppLocalizations.of(context);
    final digits = NumberFormatter(Localizations.localeOf(context));
    final surahs = ref.read(surahsProvider).value;
    final title = switch (unit.kind) {
      HifzUnitKind.page => l.pageOf(digits(_page)),
      HifzUnitKind.quarter => l.hifzQuarter(digits(unit.from.hizbQuarter)),
      HifzUnitKind.surah => l.surahWord(
        surahs == null ? '' : surahName(context, surahs[unit.from.surah - 1]),
      ),
    };
    final inUnit = {
      for (final e in _test.results.entries)
        if (_inRange(e.key, unit)) e.key: e.value,
    };
    final remembered = inUnit.values
        .where((r) => r == VerseResult.remembered)
        .length;
    final grade = await showGradeSheet(
      context,
      title: title,
      suggested: suggestGrade(inUnit.values),
      counts: inUnit.isEmpty
          ? null
          : l.testCounts(
              digits(remembered),
              digits(inUnit.length - remembered),
            ),
    );
    if (grade == null || !mounted) return;
    final review = await gradeUnit(
      db: ref.read(userDatabaseProvider),
      repo: repo,
      kind: unit.kind,
      fromRef: unit.fromRef,
      toRef: unit.toRef,
      grade: grade,
      results: inUnit,
    );
    final change = await _saveTestRecord();
    if (!mounted) return;
    final saved = change.saved ? masteryLine(context, change) : null;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        appToast(
          behavior: SnackBarBehavior.floating,
          content: MetaText(
            [l.gradeSaved(reviewDate(context, review.due)), ?saved].join('\n'),
          ),
        ),
      );
    _closeTest();
  }

  /// When the reader first judged a verse in this test.
  DateTime? _testStartedAt;

  /// Puts the test's verse results in the recitation record (once): a
  /// verse remembered counts as recited in full, one missed as not. The
  /// strengths and the review schedule were set by the test itself.
  Future<MasteryChange> _saveTestRecord() async {
    final results = Map.of(_test.results);
    final started = _testStartedAt;
    _testStartedAt = null;
    if (results.isEmpty || started == null) return MasteryChange.none;
    try {
      final index = await ref.read(quranIndexProvider.future);
      return await recordRecitation(
        ref.read(userDatabaseProvider),
        index,
        RecitationRecord(
          kind: _hifzKind != null ? RecitationKind.test : RecitationKind.touch,
          startedAt: started,
          endedAt: DateTime.now(),
          verses: [
            for (final MapEntry(key: v, value: r) in results.entries)
              VerseResultRecord(
                verse: index.idOf(v.surah, v.ayah),
                accuracy: r == VerseResult.remembered ? 1 : 0,
              ),
          ],
        ),
        applyMemory: false,
      );
    } catch (_) {
      return MasteryChange.none;
    }
  }

  static bool _inRange(VerseKey v, HifzUnit u) {
    int order(int s, int a) => s * 1000 + a;
    final x = order(v.surah, v.ayah);
    return x >= order(u.from.surah, u.from.number) &&
        x <= order(u.to.surah, u.to.number);
  }

  /// Ends the hifz test and returns to where it was opened from.
  void _closeTest() {
    unawaited(_saveTestRecord());
    _test.results.clear();
    setState(() {
      _testing = false;
      _test.newPage();
    });
    _muteSajdah(false);
    if (context.canPop()) context.pop();
  }

  // -- memorization mode (hidden words) -------------------------------------

  /// The verses a route opened in memorization mode is over.
  MemorizeScope _routeScope() {
    VerseKey? parse(String? r) {
      final parts = r?.split(':');
      if (parts == null || parts.length != 2) return null;
      final s = int.tryParse(parts[0]), a = int.tryParse(parts[1]);
      return s == null || a == null ? null : (surah: s, ayah: a);
    }

    final from = parse(widget.hifzFrom), to = parse(widget.hifzTo);
    return from == null || to == null
        ? const MemorizeScope.pages()
        : MemorizeScope.verses(from, to);
  }

  /// When the memorization session began (for the recitation record).
  DateTime? _memoStartedAt;

  /// Turns memorization mode on over [scope] (the pages by default), in
  /// the reader's hiding style.
  void _startMemorize({MemorizeScope scope = const MemorizeScope.pages()}) {
    if (_testing) return;
    unawaited(HapticFeedback.selectionClick());
    _setChrome(false);
    final prefs = ref.read(memorizePrefsProvider);
    setState(() {
      _recite = false;
      _revealed.clear();
      _selA = _selB = null;
      _multi = false;
      _pickWord = false;
      _memo = MemorizeSession(style: prefs.style, scope: scope);
    });
    _memoStartedAt = DateTime.now();
    if (prefs.byVoice && _voiceState() == _VoiceState.available) {
      unawaited(_startVoice());
    }
  }

  void _toggleMemorize() => _memo == null ? _startMemorize() : _endMemorize();

  void _endMemorize() {
    final memo = _memo;
    if (memo == null) return;
    unawaited(_saveMemoRecord(memo));
    unawaited(_voice?.close());
    setState(() {
      _voice = null;
      _memo = null;
    });
  }

  /// The pages on screen: two side by side in a spread, else one.
  List<int> get _shownPagesNow => _spread ? _pagesAt(_indexOf(_page)) : [_page];

  Map<MemoWord, List<Rect>> _boxesOn(int page) =>
      ref.read(pageWordBoxesProvider(page)).value ?? const {};

  /// A little room around the words for a touch between two of them: a
  /// third of a word's height.
  static double _slop(Map<MemoWord, List<Rect>> boxes) {
    if (boxes.isEmpty) return 0;
    final heights = [
      for (final rs in boxes.values)
        for (final r in rs) r.height,
    ]..sort();
    return heights[heights.length ~/ 2] / 3;
  }

  /// A tap in memorization mode: a hidden word is revealed; a verse
  /// covered whole (no word boxes) is revealed whole; anything else is a
  /// tap on the page.
  void _memoTap(int page, Offset point, VerseKey? verse) {
    final memo = _memo;
    if (memo == null) return;
    final boxes = _boxesOn(page);
    final w = memoWordAt(point, boxes, slop: _slop(boxes));
    if (w != null && memo.isHidden(w)) {
      unawaited(HapticFeedback.selectionClick());
      setState(() => memo.reveal(w));
      return;
    }
    if (w == null &&
        verse != null &&
        memo.wholeVersesOn([verse], boxes).isNotEmpty) {
      setState(() => memo.revealVerse(verse));
      return;
    }
    if (w == null && verse != null && memo.inScope(verse.surah, verse.ayah)) {
      // A screen reader's double tap on a verse (no word under it).
      final words = [
        for (final k in boxes.keys)
          if (k.$1 == verse.surah && k.$2 == verse.ayah && memo.isHidden(k)) k,
      ];
      if (words.isNotEmpty) {
        setState(() => memo.revealVerse(verse));
        return;
      }
    }
    _onPageTap();
  }

  /// The word a long press began on (memorization mode).
  MemoWord? _dragFrom;

  /// A long press dragged across words: every word from the first to the
  /// one under the finger is revealed.
  void _memoDrag(int page, Offset start, Offset end) {
    final memo = _memo;
    if (memo == null) return;
    final boxes = _boxesOn(page);
    final slop = _slop(boxes);
    final a = memoWordAt(start, boxes, slop: slop);
    if (a == null) return;
    if (a != _dragFrom && start == end) {
      _dragFrom = a;
      unawaited(HapticFeedback.selectionClick());
    }
    final b = memoWordAt(end, boxes, slop: slop) ?? a;
    final words = wordsBetween(a, b, boxes.keys);
    if (words.every((w) => !memo.isHidden(w))) return;
    setState(() {
      memo.revealAll(words);
      memo.current = (surah: b.$1, ayah: b.$2);
    });
  }

  /// The verses on screen in scope, in reading order.
  List<VerseKey> _memoVerses() => [
    for (final pg in _shownPagesNow)
      for (final v in _pageKeys(pg))
        if (_memo?.inScope(v.surah, v.ayah) ?? false) v,
  ];

  /// Whether anything of [v] is still covered on screen.
  bool _memoHides(VerseKey v) {
    final memo = _memo;
    if (memo == null) return false;
    for (final pg in _shownPagesNow) {
      final boxes = _boxesOn(pg);
      if (memo.wholeVersesOn([v], boxes).isNotEmpty) return true;
      for (final w in boxes.keys) {
        if (w.$1 == v.surah && w.$2 == v.ayah && memo.isHidden(w)) {
          return true;
        }
      }
    }
    return false;
  }

  /// «اكشف الآية»: the verse being memorized, if anything of it is still
  /// covered, else the first verse on screen with words covered.
  void _memoRevealVerse() {
    final memo = _memo;
    if (memo == null) return;
    final current = memo.current;
    final target = current != null && _memoHides(current)
        ? current
        : _memoVerses().where(_memoHides).firstOrNull;
    if (target == null) return;
    setState(() => memo.revealVerse(target));
  }

  /// The reader judged a verse: kept for the record and saved to the
  /// verse's strength on the hifz map (by its Hafs number, which the map
  /// uses, from a riwaya too).
  Future<void> _memoJudge(VerseKey v, VerseResult r) async {
    final memo = _memo;
    if (memo == null) return;
    unawaited(HapticFeedback.selectionClick());
    final db = ref.read(userDatabaseProvider);
    final hafs = hafsKeyOf(_riwaya, v);
    if (memo.results[v] == r) {
      // The chosen judgment tapped again: taken back.
      setState(() => memo.ungrade(v));
      await restoreVerseStrength(db, hafs, memo.strengthBefore.remove(v));
      return;
    }
    if (!memo.strengthBefore.containsKey(v)) {
      memo.strengthBefore[v] = await verseStrengthOf(db, hafs);
    }
    setState(() {
      memo.grade(v, r);
      // On to the next verse in scope, if any.
      final order = _memoVerses();
      final i = order.indexOf(v);
      memo.current = i >= 0 && i + 1 < order.length ? order[i + 1] : v;
    });
    await saveVerseResults(db, {hafs: r});
  }

  /// Puts the verses judged in the recitation record, once, as a touch
  /// recitation; the strengths were set as each was judged.
  Future<void> _saveMemoRecord(MemorizeSession memo) async {
    final started = _memoStartedAt;
    _memoStartedAt = null;
    if (memo.results.isEmpty || started == null) return;
    try {
      final index = await ref.read(quranIndexProvider.future);
      await recordRecitation(
        ref.read(userDatabaseProvider),
        index,
        RecitationRecord(
          kind: RecitationKind.touch,
          startedAt: started,
          endedAt: DateTime.now(),
          verses: [
            for (final MapEntry(key: v, value: r) in memo.results.entries)
              VerseResultRecord(
                verse: index.idOf(
                  hafsKeyOf(_riwaya, v).surah,
                  hafsKeyOf(_riwaya, v).ayah,
                ),
                accuracy: r == VerseResult.remembered ? 1 : 0,
              ),
          ],
        ),
        applyMemory: false,
      );
    } catch (e) {
      debugPrint('mushaf: saving review result failed: $e');
    }
  }

  /// What reveal by reciting can do in this edition, on this device.
  _VoiceState _voiceState() {
    if (ref.read(editionProvider).isRiwaya) return _VoiceState.edition;
    final tilawa = ref.read(tilawaModelManagerProvider);
    if (tilawa.engineType == RecitationEngineType.tilawa) {
      return tilawa.isReadyOffline
          ? _VoiceState.available
          : _VoiceState.needsModel;
    }
    return switch (ref.read(installedRecitationModelProvider)) {
      AsyncData(value: _?) => _VoiceState.available,
      _ => _VoiceState.needsModel,
    };
  }

  /// Reveal by reciting over the verses in scope on screen.
  Future<void> _startVoice() async {
    final verses = _memoVerses();
    if (verses.isEmpty) return;
    final voice = await MemorizeVoice.open(
      backend: ref.read(tasmeeBackendProvider),
      db: ref.read(contentDatabaseProvider),
      settings: ref.read(tasmeeSettingsProvider),
      tilawaManager: ref.read(tilawaModelManagerProvider.notifier),
      readTilawaState: () => ref.read(tilawaModelManagerProvider),
      range: VerseRange(
        fromSurah: verses.first.surah,
        fromAyah: verses.first.ayah,
        toSurah: verses.last.surah,
        toAyah: verses.last.ayah,
      ),
      onWord: (w) {
        final memo = _memo;
        if (!mounted || memo == null || !memo.isHidden(w)) return;
        setState(() => memo.reveal(w));
      },
    );
    if (!mounted || _memo == null) {
      unawaited(voice?.close());
      return;
    }
    setState(() => _voice = voice?..addListener(_voiceChanged));
  }

  void _voiceChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _toggleVoice() async {
    final voice = _voice;
    if (voice != null) {
      setState(() => _voice = null);
      await voice.close();
      return;
    }
    await _startVoice();
  }

  /// Turning the page with reveal by reciting on (over the pages): it
  /// listens over the new page's verses.
  Future<void> _memoPageTurned() async {
    final voice = _voice;
    if (voice == null || !(_memo?.scope.wholePage ?? false)) return;
    _voice = null;
    await voice.close();
    if (!mounted) return;
    // The new page's verses must be known first.
    await ref.read(pageAyahsProvider(_page).future);
    if (mounted && _memo != null) await _startVoice();
  }

  Future<void> _openMemoStyles() async {
    final voice = _voiceState();
    final before = ref.read(memorizePrefsProvider).byVoice;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => LookTheme(
        child: _MemorizeStylesSheet(
          voice: voice,
          onStyle: (s) => setState(() => _memo?.style = s),
          onPrint: () => unawaited(
            showPrintScreen(
              context,
              page: _page,
              scope: PrintScope(PrintScopeKind.page, _page),
              content:
                  ref.read(memorizePrefsProvider).place == HiddenPlace.faint
                  ? PrintContent.faint
                  : PrintContent.lines,
            ),
          ),
        ),
      ),
    );
    if (!mounted || _memo == null) return;
    final after = ref.read(memorizePrefsProvider).byVoice;
    if (after != before && voice == _VoiceState.available) {
      if (after && _voice == null) {
        await _startVoice();
      } else if (!after && _voice != null) {
        await _toggleVoice();
      }
    }
  }

  Widget _memoBar(BuildContext context, List<SurahRow>? surahs) {
    final memo = _memo!;
    final l = AppLocalizations.of(context);
    final digits = NumberFormatter(Localizations.localeOf(context));
    // Watched, so the bar follows the model and the pages' words.
    ref.watch(tilawaModelManagerProvider);
    ref.watch(installedRecitationModelProvider);
    final pages = _shownPagesNow;
    final boxes = {for (final pg in pages) pg: _watchBoxes(pg)};
    final verses = _memoVerses();
    final whole = {
      for (final pg in pages)
        ...memo.wholeVersesOn([
          for (final v in _pageKeys(pg))
            if (memo.inScope(v.surah, v.ayah)) v,
        ], boxes[pg]!),
    };
    final hasWords = boxes.values.any((b) => b.isNotEmpty);
    final note = verses.isEmpty
        ? l.memorizeOutOfScope
        : !hasWords && whole.isNotEmpty
        ? l.memorizeNoWords
        : whole.isNotEmpty
        ? l.memorizeSomeVerses
        : memo.style == MaskStyle.progressive
        ? '${l.memorizeLevel(digits(memo.level), digits(MemorizeSession.maxLevel))} · ${memo.level == 0 ? l.memorizeProgressiveHint : l.memorizeHint}'
        : l.memorizeHint;
    final current = memo.current;
    final voiceState = _voiceState();
    final voice = _voice;
    return _MemorizeBar(
      verse: current == null || surahs == null
          ? null
          : '${surahName(context, surahs[current.surah - 1])} ${digits(current.ayah)}'
                '${voice != null && voice.listening ? ' · ${l.memorizeListening}' : ''}',
      result: current == null ? null : memo.results[current],
      note: note,
      style: memo.style,
      listening: voiceState == _VoiceState.available
          ? voice != null && voice.listening
          : null,
      onRevealVerse: _memoRevealVerse,
      onRevealAll: () => setState(() => memo.revealVerses(verses)),
      onHideAll: () => setState(memo.hideAll),
      onRepeat: () => setState(memo.nextRound),
      onMastered: current == null
          ? null
          : () => _memoJudge(current, VerseResult.remembered),
      onMissed: current == null
          ? null
          : () => _memoJudge(current, VerseResult.missed),
      onStyles: _openMemoStyles,
      onVoice: _toggleVoice,
      onClose: _endMemorize,
    );
  }

  Map<MemoWord, List<Rect>> _watchBoxes(int page) =>
      ref.watch(pageWordBoxesProvider(page)).value ?? const {};

  Map<VerseKey, RevealUnits> get _units =>
      ref.read(pageRevealUnitsProvider(_page)).value ?? const {};

  void _startRecite() {
    _setChrome(false);
    _endMemorize();
    setState(() {
      _recite = true;
      _revealed.clear();
      _selA = _selB = null;
      _multi = false;
    });
    final messenger = ScaffoldMessenger.of(context);
    final shape = Theme.of(context).snackBarTheme.shape;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        appToast(
          behavior: SnackBarBehavior.floating,
          duration: kToastActionDuration,
          shape: RoundedRectangleBorder(
            side: shape is OutlinedBorder ? shape.side : BorderSide.none,
            borderRadius: BorderRadius.circular(10),
          ),
          content: _ReciteLinesSwitch(
            onPrint: (lines) {
              messenger.hideCurrentSnackBar();
              unawaited(
                showRecitePagePrint(context, page: _page, lines: lines),
              );
            },
          ),
        ),
      );
  }

  void _startAutoScroll() {
    _setChrome(false);
    setState(() {
      _autoScroll = true;
      _paused = false;
      _recite = false;
      _selA = _selB = null;
      _multi = false;
      _vertical?.dispose();
      _vertical = null;
    });
    _ticker ??= createTicker(_tick);
    _lastTick = Duration.zero;
    _ticker!.start();
  }

  /// The auto-scroll's controller for pages [extent] tall in a box of [size].
  /// Turning the phone changes both: the place in the page is kept.
  ScrollController _scrollFor(Size size, double extent) {
    final old = _vertical;
    // The same time for a page, whichever way the phone is held.
    _scrollPace = math.max(1, extent / size.longestSide);
    if (old != null && extent == _pageExtent) return old;
    final at = old != null && old.hasClients
        ? old.offset / _pageExtent
        : (_page - _first).toDouble();
    if (old != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
    _pageExtent = extent;
    return _vertical = ScrollController(initialScrollOffset: at * extent);
  }

  void _tick(Duration elapsed) {
    final dt = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;
    final c = _vertical;
    if (_paused || c == null || !c.hasClients) return;
    final next = (c.offset + dt * 7.0 * _speed * _scrollPace).clamp(
      0.0,
      c.position.maxScrollExtent,
    );
    c.jumpTo(next);
    // The page in the middle of the screen.
    final middle = next + c.position.viewportDimension / 2;
    final page = (middle / _pageExtent).floor() + _first;
    if (page != _page) _showPage(page);
  }

  void _stopAutoScroll() {
    _ticker?.stop();
    final page = _page;
    setState(() {
      _autoScroll = false;
      _barHold = null;
      _controller?.dispose();
      _controller = PageController(initialPage: _indexOf(page));
    });
  }

  /// A long press on a fasil's bookmark: rename, recolour, move here,
  /// delete.
  void _fasilActions(FasilMark mark) {
    final row = ref
        .read(bookmarkSetsProvider)
        .value
        ?.where((m) => m.id == mark.id)
        .firstOrNull;
    if (row == null) return;
    HapticFeedback.selectionClick();
    final first = ref.read(pageAyahsProvider(_page)).value?.firstOrNull;
    final digits = NumberFormatter(Localizations.localeOf(context));
    unawaited(
      showFasilActions(
        context,
        ref,
        fasil: row,
        pageLabel: digits(mark.page),
        here: first == null || mark.page == _page
            ? null
            : () {
                final h = hafsKeyOf(_riwaya, (
                  surah: first.surah,
                  ayah: first.number,
                ));
                return (surah: h.surah, ayah: h.ayah, page: _page);
              }(),
      ),
    );
  }

  /// Tapping a verse marker sets the reading mark there, or removes the
  /// marks already on that verse.
  Future<void> _toggleMark(VerseKey v, int page) async {
    final db = ref.read(userDatabaseProvider);
    final riwaya = _riwaya;
    final here = [
      for (final m
          in ref.read(bookmarkSetsProvider).value ?? const <BookmarkSetRow>[])
        if (editionKeyOf(riwaya, m.surah, m.ayah) == v) m,
    ];
    if (here.isEmpty) return _setMark(MarkKind.reading, v, page, auto: true);
    unawaited(HapticFeedback.lightImpact());
    for (final m in here) {
      await db.deleteBookmarkSet(m.id);
    }
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        appToast(
          behavior: SnackBarBehavior.floating,
          duration: const Duration(milliseconds: 1400),
          content: Text(l.markRemoved),
        ),
      );
  }

  /// The selected verses as Tanzil's rows (Hafs editions).
  String _verseText(List<VerseKey> range) {
    final ayahs = [
      for (var p = _firstSelPage; p <= _lastSelPage; p++)
        ...?ref.read(pageAyahsProvider(p)).value,
    ];
    return _composed([
      for (final k in range)
        ...ayahs.where((a) => a.surah == k.surah && a.number == k.ayah),
    ]);
  }

  String _composed(List<AyahRow> verses) =>
      formatServiceVerseText(context, verses, ref.read(surahsProvider).value);

  Rect? _shareOrigin() {
    final box = context.findRenderObject();
    return box is RenderBox ? box.localToGlobal(Offset.zero) & box.size : null;
  }

  /// A long press on the surah's name: sharing and printing the surah.
  Future<void> _surahSheet(int page) async {
    final a = ref.read(pageAyahsProvider(page)).value?.firstOrNull;
    if (a == null) return;
    await _scopeSheet(PrintScope(PrintScopeKind.surah, a.surah), page);
  }

  /// A long press on the name of a surah, a juz or a hizb: sharing it (as
  /// pictures, text or a reel) and printing it.
  Future<void> _scopeSheet(PrintScope scope, int page) async {
    unawaited(HapticFeedback.selectionClick());
    final l = AppLocalizations.of(context);
    final digits = NumberFormatter(Localizations.localeOf(context));
    final (all, surahs) = await (
      ref.read(mushafDivisionsProvider.future),
      ref.read(surahsProvider.future),
    ).wait;
    if (!mounted) return;
    final range = all.versesOf(scope);
    if (range.isEmpty) return;
    void print(PrintContent content, {required bool start}) => unawaited(
      showPrintScreen(
        context,
        page: page,
        scope: scope,
        content: content,
        start: start,
      ),
    );
    await showScopeSheet(
      context,
      title: switch (scope.kind) {
        PrintScopeKind.juz => l.juzLabel(digits(scope.number)),
        PrintScopeKind.hizb => l.hizbLabel(digits(scope.number)),
        _ => l.surahWord(surahName(context, surahs[scope.number - 1])),
      },
      onImage: () => unawaited(showSharePreview(context, range)),
      onText: _riwaya == null ? () => unawaited(_shareScopeText(range)) : null,
      // A reel is of one surah: the part of the first one.
      onVideo: () => unawaited(
        showShareVideo(context, [
          for (final v in range)
            if (v.surah == range.first.surah) v,
        ]),
      ),
      onPrint: (content) => print(content, start: true),
      onPrintOptions: () => print(PrintContent.asIs, start: false),
    );
  }

  Future<void> _shareScopeText(List<VerseKey> range) async {
    final origin = _shareOrigin();
    final wanted = range.toSet();
    final rows = await ref.read(mushafRepositoryProvider).searchRows();
    if (!mounted) return;
    await SharePlus.instance.share(
      ShareParams(
        text: _composed([
          for (final a in rows)
            if (wanted.contains((surah: a.surah, ayah: a.number))) a,
        ]),
        sharePositionOrigin: origin,
      ),
    );
  }

  /// Where another view opens: the verse a jump landed on, while its page
  /// is on screen, else the first verse of this page (Hafs numbers). A
  /// visit stays one there.
  String? _otherViewQuery() {
    final landed = _landed;
    final visit = _place.visitQuery;
    if (landed != null && _onScreen(landed.page)) {
      final (:surah, :ayah) = landed.hafs;
      return 's=$surah&a=$ayah$visit${_glowsOnArrival ? '&glow=1' : ''}';
    }
    final a = ref.read(pageAyahsProvider(_page)).value?.firstOrNull;
    if (a == null) return null;
    final h = hafsKeyOf(_riwaya, (surah: a.surah, ayah: a.number));
    return 's=${h.surah}&a=${h.ayah}$visit';
  }

  /// «آية آية» at the first verse of this page (Hafs numbers).
  Future<void> _openOneVerse() async {
    final at = _otherViewQuery();
    if (at == null) return;
    _setChrome(false);
    final location =
        '/verse?$at'
        '${widget.entry == EntryPoint.other ? '' : '&entry=${widget.entry.name}'}';
    // In this page's place: what it was opened over (the search results)
    // stays under it.
    context.canPop() ? context.pushReplacement(location) : context.go(location);
  }

  /// The continuous view at the first verse of this page (Hafs numbers).
  Future<void> _openContinuous() async {
    final at = _otherViewQuery();
    if (at == null) return;
    _setChrome(false);
    await context.push('/read?$at');
  }

  Future<void> _goToPage() async {
    final page = await showGoToPage(
      context,
      current: _page,
      max: ref.read(editionProvider).pageCount,
    );
    if (page != null && mounted) _visitPage(page);
  }

  String _scrubLabel(BuildContext context, int page, List<SurahRow>? surahs) {
    final first = ref.watch(pageAyahsProvider(page)).value?.firstOrNull;
    final digits = NumberFormatter(Localizations.localeOf(context));
    if (first == null || surahs == null) return digits(page);
    return '${surahName(context, surahs[first.surah - 1])} : ${digits(page)}';
  }
}

/// The screen below without the keyboard's room ([MediaQueryData.viewInsets]
/// at zero), so nothing in the page depends on it: only this widget
/// rebuilds while the keyboard slides, and what it hands down is unchanged.
class _WithoutKeyboard extends StatelessWidget {
  const _WithoutKeyboard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => MediaQuery.removeViewInsets(
    context: context,
    removeBottom: true,
    child: child,
  );
}

/// Whether a recitation update ([before] → [now]: surah, verse, word,
/// loading) should turn the page in [edition]. Nothing while a file loads
/// (the verse is the new file's start until it is placed); the end of a
/// load counts as a new verse: the next surah's first verse is reported
/// while its file loads and does not change once loaded, so the page did
/// not turn from al-Fatiha to al-Baqarah. Words matter only where a verse
/// can run over a page break (Shamarly).
@visibleForTesting
bool recitationTurnsPage(
  (int, int?, int?, bool)? before,
  (int, int?, int?, bool) now,
  MushafEdition edition,
) {
  if (now.$2 == null || now.$4) return false;
  final verse =
      before?.$1 != now.$1 || before?.$2 != now.$2 || before?.$4 == true;
  return verse || edition == MushafEdition.shamarly;
}

/// The small message as recitation mode begins: lines in place of the hidden
/// words, or none. The same choice is in the settings.
class _ReciteLinesSwitch extends ConsumerWidget {
  const _ReciteLinesSwitch({required this.onPrint});

  final ValueChanged<bool> onPrint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on = ref.watch(memorizePrefsProvider.select((p) => p.reciteLines));
    void set(bool on) =>
        ref.read(memorizePrefsProvider.notifier).setReciteLines(on);
    final l = AppLocalizations.of(context);
    final text = DefaultTextStyle.of(context).style;
    return Row(
      children: [
        Expanded(
          child: Tooltip(
            message: l.reciteLines,
            excludeFromSemantics: true,
            child: MergeSemantics(
              child: InkWell(
                onTap: () => set(!on),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l.placeLines,
                        semanticsLabel: l.reciteLines,
                        style: text.copyWith(
                          fontSize: (text.fontSize ?? 15) - 1,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Switch(value: on, onChanged: set),
                  ],
                ),
              ),
            ),
          ),
        ),
        IconButton(
          onPressed: () => onPrint(ref.read(memorizePrefsProvider).reciteLines),
          tooltip: l.printOptions,
          icon: const Icon(Icons.print_outlined),
          color: text.color,
        ),
      ],
    );
  }
}
