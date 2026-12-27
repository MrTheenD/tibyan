import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/ui/look_kit.dart';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/db/content_database.dart';
import '../../core/router/cover_observer.dart';
import '../../core/settings/settings_controller.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../khatma/domain/khatmah.dart' show EntryPoint;
import '../khatma/domain/reading_tracker.dart';
import '../khatma/khatma_providers.dart';
import '../mushaf/data/mushaf_repository.dart';
import '../mushaf/mushaf_providers.dart';
import '../mushaf/presentation/mushaf_screen.dart' show surahName;
import '../mushaf/presentation/navigation.dart';
import '../mushaf/presentation/reading_place.dart';
import '../mushaf/presentation/widgets/verse_glow.dart';
import 'under_verse.dart';

/// The continuous view: a surah verse after verse in the KFGQPC text, with
/// the reader's choice under each verse (a translation or two, al-Muyassar,
/// or nothing). It opens at [ayah]. The text is the Hafs text whatever
/// edition is being read (docs/features/translation_under_ayah.md).
class ContinuousScreen extends ConsumerWidget {
  const ContinuousScreen({
    super.key,
    required this.surah,
    this.ayah = 1,
    this.entry = EntryPoint.other,
    this.jump = false,
    this.visitId,
    this.glow = false,
    this.returned = false,
  });

  /// A visit carried over from the page view: the saved position stays
  /// where it is ([ReadingPlaces]).
  final bool jump;
  final int? visitId;

  /// The verse was looked for: it glows on arrival ([VerseGlow]).
  final bool glow;

  /// Opened by «ارجع لموضعي»: [ayah] is the saved position already.
  final bool returned;

  final int surah;
  final int ayah;

  /// Where the reading was opened from (see [MushafScreen.entry]).
  final EntryPoint entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final surahs = ref.watch(surahsProvider).value;
    final row = surahs == null || surah < 1 || surah > surahs.length
        ? null
        : surahs[surah - 1];
    final ayahs = ref.watch(surahAyahsProvider(surah)).value;
    final riwaya = ref.watch(editionProvider).isRiwaya;

    return LookScaffold(
      maxWidth: double.infinity,
      // A mushaf view: the page takes the whole window.
      rail: false,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            LookTopBar(
              titleWidget: Text(
                row == null ? '' : l.surahWord(surahName(context, row)),
              ),
              actions: [
                IconButton(
                  tooltip: l.underVerseTitle,
                  icon: const Icon(Icons.translate),
                  onPressed: () => showUnderVerseChooser(context),
                ),
                IconButton(
                  tooltip: l.sectionMushaf,
                  icon: const Icon(Icons.auto_stories_outlined),
                  onPressed: () => openVerse(
                    context,
                    ref,
                    surah: surah,
                    ayah: ayah,
                    visit: ref.read(readingPlacesProvider).visitingOnTop,
                    visitId: ref.read(readingPlacesProvider).visitOnTop,
                  ),
                ),
              ],
            ),
            Expanded(
              child: ayahs == null
                  ? Center(
                      child: CircularProgressIndicator(
                        semanticsLabel: l.loadingLabel,
                      ),
                    )
                  : _VerseList(
                      key: ValueKey('$surah:$ayah'),
                      surah: surah,
                      ayah: ayah,
                      ayahs: ayahs,
                      riwaya: riwaya,
                      surahCount: surahs?.length ?? 114,
                      entry: entry,
                      jump: jump,
                      visitId: visitId,
                      glow: glow,
                      returned: returned,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VerseList extends ConsumerStatefulWidget {
  const _VerseList({
    super.key,
    required this.surah,
    required this.ayah,
    required this.ayahs,
    required this.riwaya,
    required this.surahCount,
    required this.entry,
    required this.jump,
    required this.visitId,
    required this.glow,
    required this.returned,
  });

  final bool jump;
  final int? visitId;
  final bool glow;
  final bool returned;

  final int surah;
  final int ayah;
  final List<AyahRow> ayahs;
  final bool riwaya;
  final int surahCount;
  final EntryPoint entry;

  @override
  ConsumerState<_VerseList> createState() => _VerseListState();
}

class _VerseListState extends ConsumerState<_VerseList> {
  static const _center = ValueKey('center');

  /// The tile of each verse built, by `ayah.id`.
  final _tiles = <int, GlobalKey>{};

  /// Counts the verses that pass through the reading zone (the middle of
  /// the screen) for the khatma, and saves the place read.
  late final ReadingTracker _tracker;
  late final AppLifecycleListener _lifecycle;
  Route<dynamic>? _route;
  int? _saved;

  int get surah => widget.surah;
  int get ayah => widget.ayah;
  List<AyahRow> get ayahs => widget.ayahs;
  bool get riwaya => widget.riwaya;
  int get surahCount => widget.surahCount;

  late final ReadingPlace _place;

  /// The saved position was read, and this is a visit away from it.
  bool _visitKnown = false;
  late bool _glow = widget.glow;

  late final ProviderContainer _container = ProviderScope.containerOf(
    context,
    listen: false,
  );

  Future<void> _judgeVisit() async {
    final saved = await savedPlace(_container);
    final page = await _container.read(versePageProvider((surah, ayah)).future);
    if (!mounted) return;
    setState(() {
      _visitKnown = true;
      _place.visiting = saved != null && saved.page != page;
    });
    if (!_place.visiting) _saveAgain();
  }

  /// Saves the verse in the reading zone now, seen before it could be.
  void _saveAgain() {
    _saved = null;
    _look();
  }

  /// «تابع من هنا»: the verse read here becomes the reading position.
  void _continueHere() {
    unawaited(HapticFeedback.selectionClick());
    setState(() => _place.visiting = false);
    _saveAgain();
  }

  /// «ارجع لموضعي»: this view at the saved verse, read on from.
  Future<void> _goToSaved() async {
    final saved = await savedPlace(_container);
    if (saved == null || !mounted) return;
    context.pushReplacement(
      '/read?s=${saved.row.surah}&a=${saved.row.ayah}&back=1',
    );
  }

  @override
  void initState() {
    super.initState();
    _place = ReadingPlace(
      ref.read(readingPlacesProvider),
      visiting: widget.jump,
      visitId: widget.visitId,
    );
    if (widget.jump) unawaited(_judgeVisit());
    if (widget.returned) _place.moved();
    // The tracker's callbacks also run from dispose, when ref is no longer
    // usable: they read through the container.
    final c = ProviderScope.containerOf(context, listen: false);
    final service = ref.read(khatmaServiceProvider);
    _tracker = ReadingTracker(
      mode: 'continuous',
      onPageRead: (_) {},
      onVersesRead: (r) => unawaited(
        service
            .versesRead(
              r,
              entry: widget.entry,
              mode: 'continuous',
              edition: c.read(editionProvider).name,
            )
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
    final landed = ayahs.where((a) => a.number == ayah).firstOrNull;
    if (widget.entry.countsOnlyAfterLanding && landed != null) {
      _tracker.onlyAfterVerse = landed.id;
    }
    _lifecycle = AppLifecycleListener(
      onHide: _tracker.end,
      onShow: () => _look(),
    );
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _look(save: !widget.returned),
    );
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

  @override
  void dispose() {
    _lifecycle.dispose();
    if (_route != null) coverObserver.unsubscribe(_route!);
    _tracker.end();
    _place.dispose();
    super.dispose();
  }

  /// The verses whose tiles are in the reading zone: the middle half of
  /// the screen.
  void _look({bool save = true}) {
    if (!mounted) return;
    final height = MediaQuery.sizeOf(context).height;
    final top = height * 0.25, bottom = height * 0.75;
    final inZone = <int>[];
    for (final MapEntry(key: id, value: key) in _tiles.entries) {
      final box = key.currentContext?.findRenderObject();
      if (box is! RenderBox || !box.attached || !box.hasSize) continue;
      final y = box.localToGlobal(Offset.zero).dy;
      if (y + box.size.height > top && y < bottom) inZone.add(id);
    }
    inZone.sort();
    _tracker.showVerses(inZone, edition: ref.read(editionProvider).name);
    if (inZone.isNotEmpty && inZone.first != _saved) {
      _saved = inZone.first;
      if (save) unawaited(_save(inZone.first));
    }
  }

  /// The first verse in the zone is the last place read.
  Future<void> _save(int id) async {
    final row = ayahs.where((a) => a.id == id).firstOrNull;
    if (row == null || !_place.maySave) return;
    _place.moved();
    // Saved even if the screen is closed at once.
    final app = _container;
    final edition = app.read(editionProvider).name;
    try {
      final page = await app.read(
        versePageProvider((row.surah, row.number)).future,
      );
      await app
          .read(userDatabaseProvider)
          .savePosition(
            edition: edition,
            view: 'continuous',
            surah: row.surah,
            ayah: row.number,
            page: page,
          );
    } catch (e) {
      debugPrint('continuous: savePosition failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final basmala = ref.watch(basmalaProvider).value;
    _tracker.minDwell = Duration(
      seconds: ref
          .watch(settingsProvider.select((s) => s.readingSpeed))
          .secondsPerPage,
    );

    final visit = _place.visitQuery;

    // The list from its top: the header, the verses, the way on.
    final items = <Widget>[
      _Header(
        basmala: surah != 1 && surah != 9 ? basmala : null,
        note: riwaya ? l.hafsTextNote : null,
      ),
      for (final a in ayahs)
        _VerseTile(
          key: _tiles.putIfAbsent(a.id, GlobalKey.new),
          verse: a,
          glow: _glow && a.number == ayah,
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
        child: Row(
          children: [
            if (surah > 1)
              Expanded(
                child: OutlinedButton(
                  onPressed: () =>
                      context.pushReplacement('/read?s=${surah - 1}$visit'),
                  child: Text(l.previousSurah),
                ),
              ),
            if (surah > 1 && surah < surahCount) const SizedBox(width: 12),
            if (surah < surahCount)
              Expanded(
                child: FilledButton(
                  onPressed: () =>
                      context.pushReplacement('/read?s=${surah + 1}$visit'),
                  child: Text(l.nextSurah),
                ),
              ),
          ],
        ),
      ),
    ];
    // Opens at the verse: what is above it grows upward from the centre.
    final at = ayahs.indexWhere((a) => a.number == ayah);
    final center = at <= 0 ? 0 : at + 1;
    final above = items.sublist(0, center).reversed.toList();
    final below = items.sublist(center);

    return Column(
      children: [
        Expanded(
          child: Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: (_) {
              _tracker.touch();
              if (_glow) setState(() => _glow = false);
            },
            child: NotificationListener<ScrollNotification>(
              onNotification: (n) {
                if (n is ScrollUpdateNotification ||
                    n is ScrollEndNotification) {
                  _look();
                }
                return false;
              },
              child: SelectionArea(
                child: CustomScrollView(
                  center: _center,
                  slivers: [
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, i) => above[i],
                        childCount: above.length,
                      ),
                    ),
                    SliverList(
                      key: _center,
                      delegate: SliverChildBuilderDelegate(
                        (context, i) => below[i],
                        childCount: below.length,
                      ),
                    ),
                  ],
                ),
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
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({this.basmala, this.note});

  final String? basmala;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Column(
        children: [
          if (note != null)
            Text(note!, style: TextStyle(color: t.muted, fontSize: 12)),
          if (basmala != null)
            Text(
              basmala!,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'UthmanicHafs',
                fontSize: 24,
                height: 2,
                color: t.ink,
              ),
            ),
        ],
      ),
    );
  }
}

class _VerseTile extends StatelessWidget {
  const _VerseTile({super.key, required this.verse, this.glow = false});

  final bool glow;

  final AyahRow verse;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens.colors;
    final tile = InkWell(
      // A tap opens the verse's tafsir and translations.
      onTap: () =>
          context.push('/mushaf/tafsir?s=${verse.surah}&a=${verse.number}'),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: t.border, width: 0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: '${verse.displayBody} '),
                  TextSpan(
                    text: verse.displayNumber,
                    style: TextStyle(color: t.marker),
                  ),
                ],
              ),
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.justify,
              style: TextStyle(
                fontFamily: 'UthmanicHafs',
                fontSize: 24,
                height: 2,
                color: t.ink,
              ),
            ),
            UnderVerseTexts(surah: verse.surah, ayah: verse.number),
          ],
        ),
      ),
    );
    return Stack(
      children: [
        tile,
        if (glow) const Positioned.fill(child: VerseGlow.box()),
      ],
    );
  }
}
