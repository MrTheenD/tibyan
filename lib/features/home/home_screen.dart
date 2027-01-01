import 'dart:math' as math;
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderProxyBox;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/crash/crash_consent.dart';
import '../../core/privacy/store_privacy_prompt.dart';
import '../../core/db/content_database.dart' show SurahRow;
import '../../core/settings/settings_controller.dart' show settingsProvider;
import '../../core/theme/app_theme.dart';
import '../../core/theme/interface_style.dart';
import '../../core/theme/ornaments.dart';
import '../../core/ui/look_kit.dart';
import '../../core/ui/look_tile.dart' show LookCardInset, lookCardShape;
import '../../core/ui/surah_name.dart';
import '../../l10n/app_localizations.dart';
import '../hifz/hifz_providers.dart';
import '../khatma/domain/khatma_plan.dart' show PageRange;
import '../khatma/domain/khatmah.dart' show EntryPoint;
import '../khatma/khatma_providers.dart';
import '../khatma/presentation/khatma_switcher.dart';
import '../prayer/presentation/prayer_times_screen.dart'
    show prayerTimesLocation;
import '../tasbih/presentation/tasbih_screen.dart'
    show tasbihIcon, tasbihLocation;
import '../tasbih/tasbih_providers.dart' show tasbihTodayProvider;
import '../mushaf/mushaf_providers.dart';
import '../mushaf/presentation/continue_snapshot.dart';
import '../mushaf/presentation/mushaf_screen.dart';
import '../mushaf/presentation/widgets/illuminated_frame.dart';
import '../tasmee/presentation/tasmee_setup_screen.dart' show showTasmeeSetup;
import 'back_twice_to_exit.dart';
import 'hijri_chip.dart';
import 'khatma_card_pager.dart';
import 'next_prayer_card.dart';
import '../prayer/presentation/prayed_card.dart' show PrayedAskPager;
import 'whats_new_host.dart';
import '../adhkar/presentation/adhkar_screen.dart' show adhkarLocation;
import '../prayer/presentation/prayer_tracker_screen.dart'
    show prayerTrackerLocation;
import '../prayer/presentation/qibla_screen.dart' show qiblaLocation;
import '../../core/ui/responsive.dart';
import 'home_sections.dart';
import '../suggestions/presentation/home_plans_card.dart';
import '../suggestions/presentation/suggestion_card.dart';
import '../../core/ui/meta_separator.dart';

/// How much larger the home's cards and buttons draw on a tablet or a
/// desktop window, so the extra room is used rather than left empty.
double _scale(BuildContext context) => context.isExpanded ? 1.3 : 1.0;

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      BackTwiceToExit(child: WhatsNewHost(child: _home(context, ref)));

  Widget _home(BuildContext context, WidgetRef ref) {
    // The store's privacy notice comes first, then the crash reports'
    // question; «what's new» waits for a visit without either
    // ([WhatsNewHost]).
    if (storePrivacyPending(ref)) {
      maybeShowStorePrivacy(context, ref);
    } else {
      maybeAskCrashConsent(context, ref);
    }
    if (context.tokens.elderly) return const _ElderlyHome();
    final l = AppLocalizations.of(context);
    final digits = NumberFormatter(Localizations.localeOf(context));
    final position = ref.watch(readingPositionProvider).value;
    final surahs = ref.watch(surahsProvider).value;
    final surah = position == null || surahs == null ? 1 : position.surah;
    final ayah = position?.ayah ?? 1;
    final khatma = ref.watch(khatmaStatusProvider).value;
    final portion = khatma?.todayPortion;
    // With several khatmas the card says which, and offers to switch.
    final several =
        khatma != null && (ref.watch(openKhatmaCountProvider).value ?? 0) > 1;

    final sections = <HomeSection>[
      (
        icon: railIcon(RailItem.mushaf),
        label: l.sectionMushaf,
        note: null,
        onTap: () => context.go('/mushaf?entry=home'),
      ),
      (
        icon: railIcon(RailItem.listen),
        label: l.sectionListen,
        note: null,
        onTap: () => context.push('/mushaf/audio'),
      ),
      (
        icon: railIcon(RailItem.tafsir),
        label: l.sectionTafsir,
        note: null,
        onTap: () => context.push('/mushaf/tafsir?s=$surah&a=$ayah'),
      ),
      (
        icon: railIcon(RailItem.khatma),
        label: l.sectionKhatma,
        note: null,
        onTap: () => context.push('/khatma'),
      ),
      (
        icon: railIcon(RailItem.hifz),
        label: l.sectionHifz,
        note: null,
        onTap: () => context.push('/hifz'),
      ),
      (
        icon: railIcon(RailItem.tasbih),
        label: l.sectionTasbih,
        note: null,
        onTap: () => context.push(tasbihLocation),
      ),
      (
        icon: railIcon(RailItem.tasmee),
        label: l.tasmeeTileLabel,
        note: null,
        onTap: () => showTasmeeSetup(context),
      ),
      (
        icon: Icons.search,
        label: l.sectionSearch,
        note: null,
        onTap: () => context.go('/search'),
      ),
      // The third row: المواقيت | القبلة | صلواتي | الأذكار.
      (
        icon: Icons.mosque_outlined,
        label: l.prayerTimesTitle,
        note: null,
        onTap: () => context.push(prayerTimesLocation),
      ),
      (
        icon: Icons.explore_outlined,
        label: l.qiblaTitle,
        note: null,
        onTap: () => context.push(qiblaLocation),
      ),
      (
        icon: Icons.fact_check_outlined,
        label: l.trackerTitle,
        note: null,
        onTap: () => context.push(prayerTrackerLocation),
      ),
      (
        icon: Icons.wb_twilight_outlined,
        label: l.adhkarTitle,
        note: null,
        onTap: () => context.push(adhkarLocation),
      ),
    ];

    final look = context.look;
    final prayerRadius = look.style == InterfaceStyle.makhtuta
        ? look.radius
        : null;
    final prayerCard =
        ref.watch(settingsProvider.select((s) => s.homeNextPrayer))
        ? _Depth(
            radius: prayerRadius ?? 18,
            child: NextPrayerCard(radius: prayerRadius),
          )
        : const SizedBox.shrink();
    // The page grows from this card (see [ContinueTransition]).
    Widget hero({double? fill}) => Builder(
      // Before any reading: Al-Fatiha, its first verse and page 1.
      builder: (card) => _ContinueCard(
        fill: fill,
        start: position == null,
        surahRow: surahs == null ? null : surahs[(position?.surah ?? 1) - 1],
        detail: surahs == null
            ? null
            : l.continueReadingAt(
                surahName(context, surahs[(position?.surah ?? 1) - 1]),
                digits(position?.ayah ?? 1),
                digits(position?.page ?? 1),
              ),
        onOpen: () => openContinueReading(
          card,
          ref,
          () => context.go(
            position == null
                ? '/mushaf?page=1&entry=home'
                : '/mushaf?entry=home',
          ),
        ),
      ),
    );
    // «متابعة» of a khatma: it becomes the primary one, as from the
    // switcher.
    Future<void> carryOn(KhatmaStatus s) async {
      final route = await ref
          .read(khatmaServiceProvider)
          .routeFor(
            Uri(
              scheme: 'tibyan',
              host: 'khatmah',
              path: '/${s.khatmah.uuid}/continue',
            ),
            entry: EntryPoint.home,
          );
      if (context.mounted) context.go(route);
    }

    String portionLine(({PageRange range, int pages}) p) =>
        '${l.khatmaToday}: ${l.khatmaPagesRange(digits(p.range.from), digits(p.range.to))}';
    double portionDone(({PageRange range, int pages}) p) =>
        1 - p.pages / (p.range.to - p.range.from + 1).clamp(1, 604);
    String percent(double done) => digits((done * 100).round().clamp(0, 100));

    // Two or more being read: a card for each, side by side.
    final statuses = several ? ref.watch(khatmaStatusesProvider) : null;
    final reading = [
      for (final s in statuses?.value ?? const <KhatmaStatus>[])
        if (s.khatmah.isActive && !s.complete) s,
    ];
    final Widget? today;
    if (reading.length > 1) {
      today = KhatmaCardPager(
        key: const ValueKey('home-khatmas'),
        statuses: reading,
        scale: _scale(context),
        // To the screen's edge on a phone; beside the sections, no further
        // than its column.
        bleed: MediaQuery.sizeOf(context).width < 760 ? 16 : 0,
        onSwitch: () => showKhatmaSwitcher(context, ref),
        card: (s, place, bringIn) {
          final p = s.todayPortion;
          return _TodayCard(
            title: s.khatmah.title,
            detail: p != null
                ? portionLine(p)
                : s.wird?.done ?? false
                ? l.khatmaTodayDone
                // A day of rest, or not begun: how far it is.
                : l.khatmaProgress(digits(s.done), s.total, digits(s.total)),
            done: p != null ? portionDone(p) : 1,
            percent: p != null ? percent(portionDone(p)) : null,
            place: place,
            onPeekTap: bringIn,
            onTap: () => carryOn(s),
          );
        },
      );
    } else if (statuses != null && !statuses.hasValue && !statuses.hasError) {
      // Not the one card for a moment, then the several.
      today = null;
    } else if (khatma != null && portion != null) {
      today = _TodayCard(
        title: several
            ? '${l.homeTodayTitle}: ${khatma.khatmah.title}'
            : l.homeTodayTitle,
        onSwitch: several ? () => showKhatmaSwitcher(context, ref) : null,
        detail: portionLine(portion),
        done: portionDone(portion),
        percent: percent(portionDone(portion)),
        onTap: () => carryOn(khatma),
      );
    } else {
      today = null;
    }
    // «الاقتراحات»: under «متابعة القراءة», in the home card's frame.
    final suggestion = SuggestionCarousel(
      key: const ValueKey('home-suggestion'),
      surface: (child) => _HomeCardSurface(child: child),
    );
    // «هل صليت؟»: one card that pages between the unanswered asks.
    final prayed = PrayedAskPager(
      key: const ValueKey('home-prayed'),
      radius: prayerRadius ?? 18,
    );
    final journey = _JourneyCard(
      progress: ref.watch(journeyProvider),
      ladder: ref.watch(juzLadderProvider),
    );

    return LookScaffold(
      maxWidth: double.infinity,
      selected: RailItem.home,
      hero: true,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) {
            // A laptop or tablet: the reading cards and the sections side
            // by side, so the window is used instead of a lone column.
            final twoColumns = box.maxWidth >= 760;
            // Wide: a mosaic as tall as the reading column beside it.
            // Narrow: medallions, three a row.
            Widget bento(double? height) => HomeBento(
              key: const ValueKey('home-sections'),
              sections: sections,
              height: height,
              firstHint: l.homeMushafHint,
              secondHint: l.homeListenHint,
            );
            final medallions = HomeMedallions(
              key: const ValueKey('home-sections'),
              sections: sections,
            );
            if (twoColumns) {
              return Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: ContentWidth.full,
                  ),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(32, 16, 32, 32),
                    children: [
                      const _TopBar(),
                      const SizedBox(height: 16),
                      _WideColumns(
                        hero: hero,
                        rest: Column(
                          children: [
                            prayed,
                            suggestion,
                            HomePlansCard(
                              surah: surah,
                              scale: _scale(context),
                              surface: (c) => _HomeCardSurface(child: c),
                            ),
                            const SizedBox(height: 16),
                            if (today != null) ...[
                              const SizedBox(height: 16),
                              today,
                            ],
                          ],
                        ),
                        grid: bento,
                        // The empty room under the sections: the next prayer
                        // and the memorisation journey, in that order.
                        under: Column(
                          children: [
                            const SizedBox(height: 16),
                            prayerCard,
                            const SizedBox(height: 16),
                            journey,
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 600, // the tiles grid is tuned to this width
                ),
                child: PinnedHomeBar(
                  bar: (compact) => _TopBar(compact: compact),
                  list: (controller) => ListView(
                    controller: controller,
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                    children: [
                      hero(),
                      prayed,
                      suggestion,
                      HomePlansCard(
                        surah: surah,
                        scale: _scale(context),
                        surface: (c) => _HomeCardSurface(child: c),
                      ),
                      if (today != null) ...[const SizedBox(height: 16), today],
                      const SizedBox(height: 16),
                      journey,
                      const SizedBox(height: 16),
                      prayerCard,
                      const SizedBox(height: 24),
                      medallions,
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Wide windows: the reading column ([hero] over [rest]) beside the
/// sections, which [grid] lays out in the room that column leaves once
/// [under] — the next prayer and the journey — is measured, so both
/// columns end on the same line (null until both are known).
class _WideColumns extends StatefulWidget {
  const _WideColumns({
    required this.hero,
    required this.rest,
    required this.grid,
    required this.under,
  });

  final Widget Function({double? fill}) hero;
  final Widget rest;
  final Widget Function(double? height) grid;
  final Widget under;

  @override
  State<_WideColumns> createState() => _WideColumnsState();
}

class _WideColumnsState extends State<_WideColumns> {
  double? _reading;
  double? _under;

  @override
  Widget build(BuildContext context) {
    final grid = _reading == null || _under == null
        ? null
        : _reading! - _under!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: _Measured(
            onHeight: (h) {
              if (h != _reading) setState(() => _reading = h);
            },
            // The arch at a steady height on a wide window (it never
            // shrinks below its own content).
            child: Column(children: [widget.hero(fill: 300), widget.rest]),
          ),
        ),
        const SizedBox(width: 32),
        Expanded(
          flex: 6,
          child: Column(
            children: [
              widget.grid(grid),
              _Measured(
                onHeight: (h) {
                  if (h != _under) setState(() => _under = h);
                },
                child: widget.under,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Reports its child's laid-out height after the frame.
class _Measured extends SingleChildRenderObjectWidget {
  const _Measured({required this.onHeight, required super.child});

  final ValueChanged<double> onHeight;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMeasured(onHeight);

  @override
  void updateRenderObject(BuildContext context, _RenderMeasured r) =>
      r.onHeight = onHeight;
}

class _RenderMeasured extends RenderProxyBox {
  _RenderMeasured(this.onHeight);

  ValueChanged<double> onHeight;
  double? _last;

  @override
  void performLayout() {
    super.performLayout();
    final h = size.height;
    if (h == _last) return;
    _last = h;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (attached) onHeight(h);
    });
  }
}

/// The brand and the search and settings buttons.
class _TopBar extends StatelessWidget {
  const _TopBar({this.compact = 0});

  /// 0 at the top of the page; 1 once scrolled (pinned, smaller).
  final double compact;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final look = context.look;
    final wide = isWide(context);
    final centered = wide || isDesktopPlatform;
    // 60 → 46 high, icons 24 → 20, the wordmark with them.
    final k = 1 - compact * (14 / 60);
    final iconSize = 24 - 4 * compact;
    final Widget brand = switch (look.style) {
      InterfaceStyle.makhtuta => Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
        decoration: BoxDecoration(
          color: look.frame,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: look.gold, width: 1.2),
        ),
        child: TibyanWordmark(color: look.onFrame, height: 40),
      ),
      InterfaceStyle.handasi => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: SizedBox.square(
              dimension: 28,
              child: CustomPaint(
                painter: StarPainter(look.accent, look.accent),
              ),
            ),
          ),
          const SizedBox(width: 10),
          TibyanWordmark(color: look.ink, height: 42),
        ],
      ),
      InterfaceStyle.layli => TibyanWordmark(color: look.goldText, height: 46),
    };
    final actions = [
      IconButton(
        tooltip: l.sectionSearch,
        iconSize: iconSize,
        onPressed: () => context.go('/search'),
        icon: Icon(Icons.search, color: look.ink),
      ),
      IconButton(
        tooltip: l.openSettings,
        iconSize: iconSize,
        onPressed: () => context.go('/settings'),
        icon: Icon(Icons.tune, color: look.ink),
      ),
    ];
    final chip = Align(child: HijriChip(compact: compact > .5));
    return SizedBox(
      key: centered ? const ValueKey('home-wide-top-bar') : null,
      height: 60 * k,
      child: Row(
        children: [
          if (centered) ...[
            Expanded(
              child: wide
                  ? Semantics(
                      header: true,
                      child: Text(
                        l.appTagline,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: lookTitleStyle(
                          context,
                          size: 22 * _scale(context),
                        ),
                      ),
                    )
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: brand,
                    ),
            ),
            Expanded(flex: 2, child: chip),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerEnd,
                child: Row(mainAxisSize: MainAxisSize.min, children: actions),
              ),
            ),
          ] else ...[
            Transform.scale(
              scale: k,
              alignment: AlignmentDirectional.centerStart,
              child: brand,
            ),
            const SizedBox(width: 8),
            Expanded(child: chip),
            ...actions,
          ],
        ],
      ),
    );
  }
}

/// The «continue reading» card: an illuminated panel in «مخطوطة», a
/// pointed arch in «هندسي» and «ليلي ذهبي».
class _ContinueCard extends StatelessWidget {
  const _ContinueCard({
    this.fill,
    this.start = false,
    required this.surahRow,
    required this.detail,
    required this.onOpen,
  });

  /// No reading yet: the arch offers Al-Fatiha with «ابدأ القراءة».
  final bool start;

  /// Wide windows: the height the card grows to (at least its content),
  /// so the reading column ends level with the sections grid.
  final double? fill;
  final SurahRow? surahRow;
  final String? detail;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    return Semantics(
      container: true,
      label: [
        start
            ? AppLocalizations.of(context).homeStartButton
            : AppLocalizations.of(context).continueReading,
        ?detail,
      ].join('. '),
      child: switch (look.style) {
        InterfaceStyle.makhtuta => _panel(context),
        _ => _arch(context),
      },
    );
  }

  Widget _text(
    BuildContext context,
    Color ink,
    Color sub, {
    bool center = false,
    bool compact = false,
  }) {
    final look = context.look;
    final s = surahRow;
    final k = _scale(context);
    return ExcludeSemantics(
      child: Column(
        crossAxisAlignment: center
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (s != null)
            SurahNameText(
              surah: s.id,
              name: s.nameAr,
              size: (compact ? 38 : (look.elderly ? 50 : 44)) * k,
              color: ink,
              height: compact ? 1.5 : 1.7,
            ),
          if (detail != null)
            MetaText(
              detail!,
              textAlign: center ? TextAlign.center : TextAlign.start,
              style: TextStyle(
                fontSize: 14 * k,
                fontWeight: FontWeight.w500,
                color: sub,
              ),
            ),
        ],
      ),
    );
  }

  /// «تابع القراءة» as a cream capsule with a book icon and a small
  /// circle whose arrow points the way the text reads.
  Widget _capsule(BuildContext context, Color bg, Color fg) {
    final l = AppLocalizations.of(context);
    final k = _scale(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        shadows: context.look.buttonShadows,
      ),
      child: Material(
        color: bg,
        shape: const StadiumBorder(),
        child: InkWell(
          key: const ValueKey('home-continue-button'),
          customBorder: const StadiumBorder(),
          onTap: onOpen,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: context.look.target * k),
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(14 * k, 6, 7 * k, 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.menu_book_rounded, size: 20 * k, color: fg),
                  SizedBox(width: 8 * k),
                  Flexible(
                    child: Text(
                      start ? l.homeStartButton : l.homeContinueButton,
                      style: TextStyle(
                        color: fg,
                        fontSize: 15 * k,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(width: 8 * k),
                  Container(
                    width: 30 * k,
                    height: 30 * k,
                    decoration: BoxDecoration(
                      color: fg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.arrow_forward, size: 18 * k, color: bg),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _panel(BuildContext context) {
    final look = context.look;
    return _HomeCardSurface(
      child: Container(
        padding: const EdgeInsets.fromLTRB(21, 15, 21, 21),
        constraints: fill == null ? null : BoxConstraints(minHeight: fill!),
        child: Column(
          mainAxisAlignment: fill == null
              ? MainAxisAlignment.start
              : MainAxisAlignment.spaceBetween,
          children: [
            const ExcludeSemantics(child: TazhibBand()),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _text(context, look.ink, look.sub)),
                if (surahRow != null)
                  ExcludeSemantics(
                    child: StarBadge(
                      text: NumberFormatter(Localizations.localeOf(context))(
                        surahRow!.id,
                      ),
                      fill: look.gold.withValues(alpha: .14),
                      line: look.gold,
                      textColor: look.accent,
                      size: 84,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: _capsule(context, look.control, look.onControl),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _arch(BuildContext context) {
    final look = context.look;
    final (:sky, :rim, :ink, :sub, :buttonBg, :buttonFg) = heroArchColors(look);
    final k = _scale(context);
    // Wide and low: the surah and where the reader stopped at the start,
    // the capsule at the end. Large text stacks them.
    // Grown beside the sections ([fill]): centred, the button under the
    // surah and its detail.
    final stacked =
        fill != null || MediaQuery.textScalerOf(context).scale(10) > 15;
    final text = _text(context, ink, sub, compact: true, center: true);
    final button = _capsule(context, buttonBg, buttonFg);
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: math.max((look.elderly ? 192 : 170) * k, fill ?? 0),
      ),
      child: Stack(
        // Grown to [fill]: the surah and the button sit centred in it.
        alignment: fill == null
            ? AlignmentDirectional.topStart
            : AlignmentDirectional.center,
        clipBehavior: Clip.none,
        children: [
          const Positioned.fill(child: HeroArch(spring: .3)),
          Padding(
            padding: EdgeInsets.fromLTRB(18, 62 * k, 18, 16 * k),
            child: stacked
                // Full width, as the arch always is: only its content
                // is centred.
                ? SizedBox(
                    width: double.infinity,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        text,
                        SizedBox(height: 14 * k),
                        button,
                      ],
                    ),
                  )
                : Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: text,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 14),
                          child: button,
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// «محفوظ ١٢٠ آية، منها ٨٠ متقنة», or how to begin.
String journeyLine(BuildContext context, Journey p) {
  final l = AppLocalizations.of(context);
  final digits = NumberFormatter(Localizations.localeOf(context));
  if (p.memorized == 0) return l.hifzJourneyEmpty;
  return l.hifzJourneyLine(
    p.memorized,
    digits(p.memorized),
    digits(p.mastered),
  );
}

/// «مسيرة الحفظ»: memorized and mastered verses, beside the khatma's card.
/// A calm share, no streaks or levels.
class _JourneyCard extends StatelessWidget {
  const _JourneyCard({required this.progress, required this.ladder});

  final Journey progress;
  final JuzLadder ladder;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final look = context.look;
    final k = _scale(context);
    final p = progress;
    final digits = NumberFormatter(Localizations.localeOf(context));
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final share = p.memorized == 0 ? 0.0 : p.mastered / p.memorized;
    final percent = digits((share * 100).round());
    final memColor = look.accent;
    final masColor = look.gold;
    final empty = look.ink.withValues(alpha: .08);
    void open() => context.push('/hifz?tab=progress');
    Widget swatch(Color c) => Container(
      width: 9,
      height: 9,
      decoration: BoxDecoration(
        color: c,
        borderRadius: BorderRadius.circular(2),
      ),
    );
    final legend = TextStyle(fontSize: 12 * k, color: look.sub);
    return _HomeCardSurface(
      child: InkWell(
        key: const ValueKey('home-journey'),
        onTap: open,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16 * k, 14 * k, 16 * k, 14 * k),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                button: true,
                label: '${l.hifzJourney}. ${journeyLine(context, p)}',
                excludeSemantics: true,
                onTap: open,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.hifzJourney,
                            style: TextStyle(
                              fontSize: 16 * k,
                              fontWeight: FontWeight.w600,
                              color: look.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            journeyLine(context, p),
                            style: TextStyle(fontSize: 13 * k, color: look.sub),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      arabic ? '$percent٪' : '$percent%',
                      style: TextStyle(
                        fontSize: 26 * k,
                        fontWeight: FontWeight.w800,
                        color: memColor,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10 * k),
              // One cell per juz, juz 1 at the start; each fills from the
              // bottom: memorized, then mastered over it.
              SizedBox(
                height: 22 * k,
                child: Row(
                  children: [
                    for (var j = 0; j < 30; j++) ...[
                      if (j > 0) const SizedBox(width: 3),
                      Expanded(
                        child: Semantics(
                          label: l.hifzLadderJuz(
                            digits(j + 1),
                            digits((ladder.memorized[j] * 100).round()),
                            digits((ladder.mastered[j] * 100).round()),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: ColoredBox(
                              color: empty,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  FractionallySizedBox(
                                    alignment: Alignment.bottomCenter,
                                    heightFactor: ladder.memorized[j],
                                    child: ColoredBox(color: memColor),
                                  ),
                                  FractionallySizedBox(
                                    alignment: Alignment.bottomCenter,
                                    heightFactor: ladder.mastered[j],
                                    child: ColoredBox(color: masColor),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(height: 8 * k),
              ExcludeSemantics(
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        swatch(memColor),
                        const SizedBox(width: 5),
                        Text(l.hifzLadderMemorized, style: legend),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        swatch(masColor),
                        const SizedBox(width: 5),
                        Text(l.hifzLadderMastered, style: legend),
                      ],
                    ),
                    Text(l.hifzLadderRange, style: legend),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Today's khatma portion with its progress ring.
class _TodayCard extends StatelessWidget {
  const _TodayCard({
    required this.title,
    required this.detail,
    required this.done,
    required this.percent,
    required this.onTap,
    this.onSwitch,
    this.place,
    this.onPeekTap,
  });

  final String title;
  final String detail;
  final double done;

  /// Null: nothing left to read today, or no portion today.
  final String? percent;
  final VoidCallback onTap;

  /// Which of several cards it is, for a screen reader ([KhatmaCardPager]).
  final String? place;

  /// A touch on the card while only its edge shows, instead of [onTap].
  final VoidCallback? onPeekTap;

  /// Offers the other khatmas; null with only one.
  final VoidCallback? onSwitch;

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    final k = _scale(context);
    final card = Semantics(
      button: true,
      label: place == null ? '$title. $detail' : '$title. $detail. $place',
      excludeSemantics: true,
      onTap: onTap,
      child: _HomeCardSurface(
        child: InkWell(
          onTap: onPeekTap ?? onTap,
          child: Padding(
            padding: EdgeInsets.all(16 * k),
            child: Row(
              children: [
                SizedBox.square(
                  dimension: 60 * k,
                  child: CustomPaint(
                    painter: Ring(
                      done.clamp(0, 1),
                      look.isHandasi ? look.accent2 : look.gold,
                      look.ink.withValues(alpha: .1),
                      width: 5,
                    ),
                    child: Center(
                      child: percent == null
                          ? Icon(Icons.check, size: 26 * k, color: look.ink)
                          : Text(
                              Localizations.localeOf(context).languageCode ==
                                      'ar'
                                  ? '$percent٪'
                                  : '$percent%',
                              textScaler: TextScaler.noScaling,
                              style: TextStyle(
                                fontSize: 14 * k,
                                fontWeight: FontWeight.w600,
                                color: look.ink,
                              ),
                            ),
                    ),
                  ),
                ),
                SizedBox(width: 14 * k),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        // A long name does not make every card tall.
                        maxLines: place == null ? null : 2,
                        overflow: place == null ? null : TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16 * k,
                          fontWeight: FontWeight.w600,
                          color: look.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        detail,
                        style: TextStyle(fontSize: 13 * k, color: look.sub),
                      ),
                    ],
                  ),
                ),
                // Mirrors itself: points left in Arabic, right in English.
                if (onSwitch == null)
                  Icon(Icons.chevron_right, color: look.sub)
                else
                  const SizedBox(width: 40),
              ],
            ),
          ),
        ),
      ),
    );
    if (onSwitch == null) return card;
    // Beside the card's own tap, not inside it, so a screen reader finds
    // both.
    return Stack(
      alignment: AlignmentDirectional.centerEnd,
      children: [
        card,
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 6),
          child: IconButton(
            tooltip: AppLocalizations.of(context).khatmaSwitch,
            onPressed: onSwitch,
            icon: Icon(Icons.swap_vert, color: look.sub),
          ),
        ),
      ],
    );
  }
}

/// Elderly mode's home: only the main tasks, as large labelled buttons,
/// and settings (with its name) to leave the mode.
class _ElderlyHome extends ConsumerWidget {
  const _ElderlyHome();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final look = context.look;
    final digits = NumberFormatter(Localizations.localeOf(context));
    final position = ref.watch(readingPositionProvider).value;
    final surahs = ref.watch(surahsProvider).value;
    final khatma = ref.watch(khatmaStatusProvider).value;
    final portion = khatma?.todayPortion;
    return LookScaffold(
      maxWidth: double.infinity,
      selected: RailItem.home,
      hero: true,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: ContentWidth.text),
            child: ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 32),
              children: [
                // Wraps the settings button under the wordmark when a small
                // phone at a large text size has no room for both.
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    TibyanWordmark(
                      color: look.isLayli ? look.goldText : look.ink,
                      height: 52,
                    ),
                    OutlinedButton.icon(
                      onPressed: () => context.go('/settings'),
                      icon: const Icon(Icons.tune),
                      label: Text(l.settingsTitle),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Builder(
                  builder: (button) => _BigAction(
                    icon: Icons.menu_book,
                    label: l.continueReading,
                    detail: position == null || surahs == null
                        ? null
                        : l.continueReadingAt(
                            surahName(context, surahs[position.surah - 1]),
                            digits(position.ayah),
                            digits(position.page),
                          ),
                    primary: true,
                    onTap: () => openContinueReading(
                      button,
                      ref,
                      () => context.go('/mushaf?entry=home'),
                    ),
                  ),
                ),
                // The khatma's portion for today (plan 6: elderly mode's
                // home has its own card): a tap opens the portion.
                if (khatma != null && !khatma.complete) ...[
                  const SizedBox(height: 16),
                  _BigAction(
                    icon: Icons.auto_stories_outlined,
                    label: (ref.watch(openKhatmaCountProvider).value ?? 0) > 1
                        ? '${l.homeTodayTitle}: ${khatma.khatmah.title}'
                        : l.homeTodayTitle,
                    detail: portion != null
                        ? '${l.khatmaToday}: ${l.khatmaPagesRange(digits(portion.range.from), digits(portion.range.to))}'
                        : l.khatmaTodayDone,
                    onTap: () async {
                      if (portion == null) {
                        unawaited(context.push('/khatma'));
                        return;
                      }
                      final route = await ref
                          .read(khatmaServiceProvider)
                          .routeFor(
                            Uri(
                              scheme: 'tibyan',
                              host: 'khatmah',
                              path: '/${khatma.khatmah.uuid}/continue',
                            ),
                            entry: EntryPoint.home,
                          );
                      if (context.mounted) context.go(route);
                    },
                  ),
                ],
                // «هل صليت؟», then «الاقتراحات», as on the usual home.
                PrayedAskPager(key: const ValueKey('home-prayed')),
                SuggestionCarousel(
                  key: const ValueKey('home-suggestion'),
                  surface: (child) => _HomeCardSurface(child: child),
                ),
                const SizedBox(height: 16),
                _BigAction(
                  icon: Icons.task_alt_outlined,
                  label: l.hifzJourney,
                  detail: journeyLine(context, ref.watch(journeyProvider)),
                  onTap: () => context.push('/hifz?tab=progress'),
                ),
                const SizedBox(height: 16),
                _BigAction(
                  icon: tasbihIcon,
                  label: l.sectionTasbih,
                  detail: ref.watch(tasbihTodayProvider) > 0
                      ? l.tasbihTileToday(
                          digits(ref.watch(tasbihTodayProvider)),
                        )
                      : null,
                  onTap: () => context.push(tasbihLocation),
                ),
                const SizedBox(height: 16),
                _BigAction(
                  icon: Icons.headphones_outlined,
                  label: l.sectionListen,
                  onTap: () => context.push('/mushaf/audio'),
                ),
                const SizedBox(height: 16),
                _BigAction(
                  icon: Icons.graphic_eq,
                  label: l.tasmeeTitle,
                  detail: l.tasmeeDescription,
                  onTap: () => showTasmeeSetup(context),
                ),
                HomePlansCard(
                  surah: position?.surah ?? 1,
                  surface: (c) => _HomeCardSurface(child: c),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BigAction extends StatelessWidget {
  const _BigAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.detail,
    this.primary = false,
  });

  final IconData icon;
  final String label;
  final String? detail;
  final bool primary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    final fg = primary ? look.onControl : look.ink;
    final Widget medallion = SizedBox.square(
      dimension: 60,
      child: switch (look.style) {
        InterfaceStyle.layli => CustomPaint(
          painter: ArchBorder(primary ? fg : look.gold, spring: .5, inset: 4),
          child: Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Icon(icon, size: 30, color: primary ? fg : look.goldText),
          ),
        ),
        _ => CustomPaint(
          painter: StarPainter(
            primary ? fg.withValues(alpha: .12) : look.accent,
            primary ? fg : look.gold,
          ),
          child: Icon(icon, size: 30, color: primary ? fg : look.surface),
        ),
      },
    );
    return Semantics(
      button: true,
      label: detail == null ? label : '$label. $detail',
      excludeSemantics: true,
      // The InkWell below is excluded with the rest: the action is here.
      onTap: onTap,
      child: Material(
        color: primary ? look.control : look.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(look.isMakhtuta ? 6 : 20),
          side: BorderSide(
            color: primary
                ? look.control
                : (look.isHandasi ? look.line : look.gold),
            width: 2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 96),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Row(
                children: [
                  medallion,
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: fg,
                          ),
                        ),
                        if (detail != null)
                          MetaText(
                            detail!,
                            style: TextStyle(fontSize: 17, color: fg),
                          ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, size: 30, color: fg),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The reading and progress cards share the manuscript tiles' double frame.
class _HomeCardSurface extends StatelessWidget {
  const _HomeCardSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    return _Depth(
      radius: look.radius,
      child: Material(
        color: look.surface,
        shape: look.isMakhtuta
            ? lookCardShape(context)
            : RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(look.radius),
                side: look.cardBorder
                    ? BorderSide(color: look.line)
                    : BorderSide.none,
              ),
        clipBehavior: Clip.antiAlias,
        child: look.isMakhtuta
            ? Stack(
                fit: StackFit.passthrough,
                children: [
                  const Positioned.fill(child: LookCardInset()),
                  child,
                ],
              )
            : child,
      ),
    );
  }
}

/// A home card's soft static shadow ([UiLook.cardShadows]). The card sits
/// in its own layer, so its ink, a ticking countdown or progress repaint
/// without repainting the shadow.
class _Depth extends StatelessWidget {
  const _Depth({required this.radius, required this.child});

  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      boxShadow: context.look.cardShadows,
    ),
    child: RepaintBoundary(child: child),
  );
}

/// The phone home: [bar] pinned above the scrolling [list]. Once the page
/// scrolls the bar gets a light shadow and grows compact (60 → 46 px,
/// smaller icons); with reduce motion it changes at once.
class PinnedHomeBar extends StatefulWidget {
  const PinnedHomeBar({super.key, required this.bar, required this.list});

  final Widget Function(double compact) bar;
  final Widget Function(ScrollController controller) list;

  @override
  State<PinnedHomeBar> createState() => _PinnedHomeBarState();
}

class _PinnedHomeBarState extends State<PinnedHomeBar> {
  final _controller = ScrollController();
  bool _scrolled = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final scrolled = _controller.hasClients && _controller.offset > 4;
      if (scrolled != _scrolled) setState(() => _scrolled = scrolled);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: _scrolled ? 1 : 0),
      duration: still ? Duration.zero : const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      child: widget.list(_controller),
      builder: (context, t, list) => Column(
        children: [
          Padding(
            key: const ValueKey('home-top-bar'),
            padding: EdgeInsets.fromLTRB(16, 8 - 6 * t, 16, 4 - 2 * t),
            child: widget.bar(t),
          ),
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                list!,
                if (t > 0)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 10,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        key: const ValueKey('home-top-bar-shadow'),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(
                                alpha: (dark ? .35 : .08) * t,
                              ),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
