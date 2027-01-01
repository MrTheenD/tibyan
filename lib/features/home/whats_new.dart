import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/db/content_database.dart' show ReciterRow;
import '../../core/settings/app_settings.dart' show MushafEdition;
import '../../core/theme/interface_style.dart';
import '../../core/theme/ornaments.dart';
import '../../core/ui/look_kit.dart';
import '../../core/ui/meta_separator.dart';
import '../../core/ui/responsive.dart';
import '../../l10n/app_localizations.dart';
import '../audio/recitation.dart' show allRecitersProvider;
import '../audio/reciter_avatar.dart';
import '../mushaf/data/server_riwayat.dart' show ServerRiwayat;
import '../mushaf/presentation/widgets/illuminated_frame.dart'
    show NumberFormatter;

export 'whats_new_seen.dart';

/// One note: a short title, one or two lines, and where a place of its own
/// exists in the app, the route «جرّبها» opens.
@immutable
class WhatsNewItem {
  const WhatsNewItem({
    required this.icon,
    required this.title,
    required this.body,
    this.route,
    this.reciters = const [],
  });

  final IconData icon;
  final String title;
  final String body;
  final String? route;

  /// Reciters shown under the note, each with their own «استمع الآن».
  final List<ReciterRow> reciters;
}

/// The notes of one version.
typedef WhatsNewGroup = ({String version, List<WhatsNewItem> items});

/// The riwayat shown in the release notes, in their order on the card.
enum WhatsNewRiwaya { susi, bazzi, qunbul, khalaf, hisham }

/// The riwayat that ARE in this build: list each one here when its mushaf
/// is merged. The card's words follow the list; empty, there is no card.
const whatsNewRiwayat = <WhatsNewRiwaya>[WhatsNewRiwaya.susi];

/// The new reciters, by their ids in content.db, in their order on the card:
/// Ahmad Naina, then Mahmoud Abdulhakam. An id the database does not have is left
/// out; with none, there is no card.
const whatsNewReciters = <int>[18, 19];

/// What the sheet shows, newest version first.
///
/// 2.1.0: each block between comments is one feature and its own strings
/// (`wn210…` in both arb files). A feature that is not in the release:
/// delete its block and its strings, nothing else depends on them.
///
/// [large]: a tablet or a computer ([Responsive.isLargeDevice]).
List<WhatsNewGroup> whatsNewGroups(
  AppLocalizations l, {
  required bool large,
  List<WhatsNewRiwaya> riwayat = whatsNewRiwayat,
  List<WhatsNewRiwaya> serverRiwayat = const [],
  List<ReciterRow> reciters = const [],
}) => [
  for (final group in <WhatsNewGroup>[
    // 2.2.2: the redesigned salawat reminder, word timing for three reciters,
    // and fixes in «صلواتي» and the adhan screen (`wn222…` in both arb files).
    (
      version: '2.2.2',
      items: [
        WhatsNewItem(
          icon: Icons.notifications_active_outlined,
          title: l.wn222Salawat,
          body: l.wn222SalawatBody,
        ),
        WhatsNewItem(
          icon: Icons.graphic_eq,
          title: l.wn222WordTiming,
          body: l.wn222WordTimingBody,
        ),
        WhatsNewItem(
          icon: Icons.build_outlined,
          title: l.wn222Fixes,
          body: l.wn222FixesBody,
        ),
      ],
    ),
    // 2.2.0: cross-device sync, the redesigned downloads center, recitation
    // printing and bundled reciter portraits (`wn220…` in both arb files).
    (
      version: '2.2.0',
      items: [
        ?_riwayatNote(l, serverRiwayat),
        WhatsNewItem(
          icon: Icons.sync_outlined,
          title: l.wn220Sync,
          body: l.wn220SyncBody,
          route: '/settings/sync',
        ),
        WhatsNewItem(
          icon: Icons.graphic_eq,
          title: l.wn220WordTiming,
          body: l.wn220WordTimingBody,
        ),
        WhatsNewItem(
          icon: Icons.print_outlined,
          title: l.wn220RecitePrint,
          body: l.wn220RecitePrintBody,
        ),
        WhatsNewItem(
          icon: Icons.edit_outlined,
          title: l.wn220WritingLines,
          body: l.wn220WritingLinesBody,
        ),
        WhatsNewItem(
          icon: Icons.download_for_offline_outlined,
          title: l.wn220Downloads,
          body: l.wn220DownloadsBody,
          route: '/downloads',
        ),
        WhatsNewItem(
          icon: Icons.schedule_outlined,
          title: l.wn220Prayer,
          body: l.wn220PrayerBody,
        ),
        if (defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.macOS)
          WhatsNewItem(
            icon: Icons.widgets_outlined,
            title: l.wn220Widgets,
            body: l.wn220WidgetsBody,
          ),
        WhatsNewItem(
          icon: Icons.headphones_outlined,
          title: l.wn220Surahs,
          body: l.wn220SurahsBody,
          route: '/mushaf/audio',
        ),
        WhatsNewItem(
          icon: Icons.donut_large_outlined,
          title: l.wn220Percent,
          body: l.wn220PercentBody,
        ),
        WhatsNewItem(
          icon: Icons.label_outline,
          title: l.wn220Names,
          body: l.wn220NamesBody,
        ),
        WhatsNewItem(
          icon: Icons.handyman_outlined,
          title: l.wn220Fixes,
          body: l.wn220FixesBody,
        ),
        WhatsNewItem(
          icon: Icons.person_outline,
          title: l.wn220ReciterPortraits,
          body: l.wn220ReciterPortraitsBody,
        ),
      ],
    ),
    (
      version: '2.1.0',
      items: [
        // The new riwayat: driven by [whatsNewRiwayat].
        ?_riwayatNote(l, riwayat),
        // The new reciters: driven by [whatsNewReciters].
        if (reciters.isNotEmpty)
          WhatsNewItem(
            icon: Icons.headphones_outlined,
            title: l.wn210RecitersTitle(reciters.length),
            body: l.wn210RecitersBody(reciters.length),
            reciters: reciters,
          ),
        // Hidden words erased whole: fix/memorize-hides-everything.
        WhatsNewItem(
          icon: Icons.visibility_off_outlined,
          title: l.wn210Hidden,
          body: l.wn210HiddenBody,
        ),
        // Writing lines or faint text: feat/print-writing-lines.
        WhatsNewItem(
          icon: Icons.edit_note_outlined,
          title: l.wn210Writing,
          body: l.wn210WritingBody,
        ),
        // Print and PDF: feat/print-writing-lines.
        WhatsNewItem(
          icon: Icons.print_outlined,
          title: l.wn210Print,
          body: l.wn210PrintBody,
        ),
        // Press and hold a surah, juz or hizb name: feat/print-writing-lines.
        WhatsNewItem(
          icon: Icons.touch_app_outlined,
          title: l.wn210Hold,
          body: l.wn210HoldBody,
        ),
        WhatsNewItem(
          icon: Icons.manage_search,
          title: l.wn210SearchServices,
          body: l.wn210SearchServicesBody,
          route: '/search',
        ),
        // The tajweed rules of a verse, in its services.
        WhatsNewItem(
          icon: Icons.format_color_text,
          title: l.wn210Tajweed,
          body: l.wn210TajweedBody,
        ),
        // I'rab and sarf of a word: feat/word-irab-sarf.
        WhatsNewItem(
          icon: Icons.account_tree_outlined,
          title: l.wn210Irab,
          body: l.wn210IrabBody,
        ),
        // Several khatmas at once: feat/khatmas-cumulative-repeat.
        WhatsNewItem(
          icon: Icons.flag_outlined,
          title: l.wn210Khatmas,
          body: l.wn210KhatmasBody,
          route: '/khatma',
        ),
        // Cumulative repeat: feat/khatmas-cumulative-repeat.
        WhatsNewItem(
          icon: Icons.repeat,
          title: l.wn210Cumulative,
          body: l.wn210CumulativeBody,
        ),
        // Auto-scroll with a phone sideways: a tablet's page was never squeezed.
        if (!large)
          WhatsNewItem(
            icon: Icons.keyboard_double_arrow_down,
            title: l.wn210AutoScroll,
            body: l.wn210AutoScrollBody,
          ),
      ],
    ),
    (
      version: '2.0.5',
      items: [
        WhatsNewItem(
          icon: Icons.incomplete_circle,
          title: l.wn205Quarter,
          body: l.wn205QuarterBody,
        ),
        WhatsNewItem(
          icon: Icons.bookmark_added_outlined,
          title: l.wn205Place,
          body: l.wn205PlaceBody,
        ),
        WhatsNewItem(
          icon: Icons.apps_outlined,
          title: l.wn205Services,
          body: l.wn205ServicesBody,
        ),
        WhatsNewItem(
          icon: Icons.center_focus_strong_outlined,
          title: l.wn205Glow,
          body: l.wn205GlowBody,
        ),
        // The buttons are on tablets and computers only, and each
        // computer reads its own keys.
        if (large)
          WhatsNewItem(
            icon: Icons.zoom_in,
            title: l.wn205Zoom,
            body: switch (defaultTargetPlatform) {
              TargetPlatform.macOS => l.wn205ZoomBodyMac,
              TargetPlatform.windows ||
              TargetPlatform.linux => l.wn205ZoomBodyCtrl,
              _ => l.wn205ZoomBody,
            },
            route: '/settings/section/mushaf?focus=zoomControls',
          ),
        WhatsNewItem(
          icon: Icons.handyman_outlined,
          title: l.wn205Fixes,
          body: l.wn205FixesBody,
        ),
      ],
    ),
  ])
    if (group.items.isNotEmpty) group,
];

/// One card for all the new riwayat, or none.
WhatsNewItem? _riwayatNote(AppLocalizations l, List<WhatsNewRiwaya> riwayat) {
  final there = riwayat.toSet();
  if (there.isEmpty) return null;
  final ibnKathir =
      there.contains(WhatsNewRiwaya.bazzi) &&
      there.contains(WhatsNewRiwaya.qunbul);
  final names = [
    for (final r in WhatsNewRiwaya.values)
      if (there.contains(r))
        ?switch (r) {
          WhatsNewRiwaya.susi => l.wn210RiwayaSusi,
          // Both riwayat of Ibn Kathir are named together.
          WhatsNewRiwaya.bazzi =>
            ibnKathir ? l.wn210RiwayaBazziQunbul : l.wn210RiwayaBazzi,
          WhatsNewRiwaya.qunbul => ibnKathir ? null : l.wn210RiwayaQunbul,
          WhatsNewRiwaya.khalaf => l.wn210RiwayaKhalaf,
          WhatsNewRiwaya.hisham => l.wn210RiwayaHisham,
        },
  ];
  // «أ، وب، وج»: the comma keeps the «و» between two riwayat apart from
  // the one inside «البزي وقنبل».
  final (comma, last) = l.localeName == 'ar'
      ? ('، و', '، و')
      : (', ', ', and ');
  final joined = names.length == 1
      ? names.single
      : names.sublist(0, names.length - 1).join(comma) + last + names.last;
  return WhatsNewItem(
    icon: Icons.auto_stories_outlined,
    title: l.wn210RiwayatTitle(there.length),
    body: l.wn210RiwayatBody(there.length, joined),
    route: '/settings/section/mushaf?focus=edition',
  );
}

/// Opens the notes. [onShown] is called once, when the sheet is really on
/// the screen: callers mark the notes seen there ([markWhatsNewSeen]).
Future<void> showWhatsNew(
  BuildContext context, {
  VoidCallback? onShown,
  List<WhatsNewRiwaya> riwayat = whatsNewRiwayat,
  List<int> reciters = whatsNewReciters,
}) {
  final router = GoRouter.maybeOf(context);
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: ContentWidth.narrow),
    builder: (_) => LookTheme(
      child: _WhatsNewSheet(
        router: router,
        onShown: onShown,
        riwayat: riwayat,
        reciters: reciters,
      ),
    ),
  );
}

class _WhatsNewSheet extends ConsumerStatefulWidget {
  const _WhatsNewSheet({
    required this.router,
    required this.onShown,
    required this.riwayat,
    required this.reciters,
  });

  final GoRouter? router;
  final VoidCallback? onShown;
  final List<WhatsNewRiwaya> riwayat;
  final List<int> reciters;

  @override
  ConsumerState<_WhatsNewSheet> createState() => _WhatsNewSheetState();
}

class _WhatsNewSheetState extends ConsumerState<_WhatsNewSheet> {
  ModalRoute<Object?>? _route;
  bool _shown = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != _route) {
      _route?.animation?.removeListener(_checkShown);
      _route = route;
      _route?.animation?.addListener(_checkShown);
    }
    // Also when a screen that had come over it goes away.
    _checkShown();
  }

  /// The first frame with some of the sheet above the screen's edge and
  /// nothing over it: once it is drawn, the notes have been shown. A frame
  /// earlier nothing was visible; any later, a crash in between would open
  /// them again.
  void _checkShown() {
    if (_shown || !_route!.isCurrent || _route!.animation!.value <= 0) return;
    _shown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.onShown?.call());
  }

  @override
  void dispose() {
    _route?.animation?.removeListener(_checkShown);
    super.dispose();
  }

  void _try(String route) {
    Navigator.pop(context);
    widget.router!.push(route);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final look = context.look;
    final digits = NumberFormatter(Localizations.localeOf(context));
    final all = widget.reciters.isEmpty
        ? const <ReciterRow>[]
        : ref.watch(allRecitersProvider).value ?? const <ReciterRow>[];
    final offered = {
      for (final edition
          in ServerRiwayat.list?.riwayat.keys ?? const <MushafEdition>[])
        edition.name,
    };
    final groups = whatsNewGroups(
      l,
      serverRiwayat: [
        for (final riwaya in WhatsNewRiwaya.values)
          if (offered.contains(riwaya.name)) riwaya,
      ],
      large: context.isLargeDevice,
      riwayat: widget.riwayat,
      reciters: [
        for (final id in widget.reciters) ...all.where((r) => r.id == id),
      ],
    );
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: .85,
      minChildSize: .5,
      maxChildSize: 1,
      // Pulled down from its top, it goes to the lower end, which closes it.
      snap: true,
      snapSizes: const [.85],
      builder: (context, controller) => Column(
        children: [
          // Where the notes slide under the handle.
          ListenableBuilder(
            listenable: controller,
            builder: (context, _) => Divider(
              color: controller.hasClients && controller.offset > 0
                  ? look.line
                  : Colors.transparent,
            ),
          ),
          Expanded(
            child: ListView(
              key: const Key('whatsNewList'),
              controller: controller,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              children: [
                LookSheetHeader(
                  title: l.whatsNewTitle,
                  icon: Icons.auto_awesome,
                ),
                const SizedBox(height: 4),
                Text(
                  l.whatsNewIntro,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: look.sub, height: 1.5),
                ),
                for (final group in groups) ...[
                  _VersionHeader(
                    label: l.versionLabel(digits.decimal(group.version)),
                  ),
                  for (final item in group.items)
                    _WhatsNewCard(
                      item: item,
                      open: widget.router == null ? null : _try,
                    ),
                ],
              ],
            ),
          ),
          // Always in reach, wherever the list is.
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: look.line)),
            ),
            child: SafeArea(
              top: false,
              minimum: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: const Key('whatsNewDone'),
                    onPressed: () => Navigator.pop(context),
                    child: Text(l.whatsNewDone),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A version's heading between gold lines, with the metadata star on each
/// side: «─ ✶ الإصدار ٢٫١٫٠ ✶ ─».
class _VersionHeader extends StatelessWidget {
  const _VersionHeader({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    final line = Expanded(
      child: Divider(color: look.gold.withValues(alpha: .45), thickness: 1),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 10),
      child: Semantics(
        header: true,
        child: LayoutBuilder(
          builder: (context, box) => Row(
            children: [
              line,
              const MetaSeparator(),
              // In very large text it wraps, and the lines keep their place.
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: box.maxWidth - 80),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: look.goldText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const MetaSeparator(),
              line,
            ],
          ),
        ),
      ),
    );
  }
}

class _WhatsNewCard extends StatelessWidget {
  const _WhatsNewCard({required this.item, this.open});
  final WhatsNewItem item;

  /// Closes the sheet and opens a route of the app.
  final ValueChanged<String>? open;

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    final l = AppLocalizations.of(context);
    // The small button's own touch target already leaves room around it.
    final route = open == null ? null : item.route;
    final button = route != null || open != null && item.reciters.isNotEmpty;
    final small = button && !look.elderly;
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.fromLTRB(14, 14, 14, small ? 8 : 14),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          look.control.withValues(alpha: .05),
          look.surface,
        ),
        borderRadius: BorderRadius.circular(look.isMakhtuta ? 4 : 14),
        border: Border.all(color: look.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: SizedBox.square(
              dimension: 40,
              child: CustomPaint(
                painter: StarPainter(
                  look.control.withValues(alpha: .10),
                  look.isHandasi ? look.control : look.gold,
                ),
                child: Icon(
                  item.icon,
                  size: 20,
                  color: look.isLayli ? look.goldText : look.accent,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: look.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.body,
                        style: TextStyle(color: look.sub, height: 1.5),
                      ),
                    ],
                  ),
                ),
                if (route != null)
                  _CardButton(
                    label: l.whatsNewTry,
                    of: item.title,
                    onPressed: () => open!(route),
                  ),
                for (final r in item.reciters)
                  _ReciterLine(
                    id: r.id,
                    name: arabic ? r.nameAr : r.nameEn,
                    open: open,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A new reciter: photo (or initials), name, and «استمع الآن», which opens
/// the listening screen on them.
class _ReciterLine extends StatelessWidget {
  const _ReciterLine({required this.id, required this.name, this.open});
  final int id;
  final String name;
  final ValueChanged<String>? open;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final look = context.look;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: look.gold),
            ),
            child: ReciterAvatar(id: id, name: name, size: 56),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.wn210RecitersSheikh(name),
                  style: TextStyle(
                    color: look.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (open != null)
                  _CardButton(
                    label: l.wn210RecitersListen,
                    of: l.wn210RecitersSheikh(name),
                    onPressed: () => open!('/mushaf/audio?reciter=$id'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A card's small button; full size in elderly mode. [of] tells a screen
/// reader which of the like-named buttons this one is.
class _CardButton extends StatelessWidget {
  const _CardButton({
    required this.label,
    required this.of,
    required this.onPressed,
  });
  final String label, of;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final elderly = context.look.elderly;
    return Padding(
      padding: EdgeInsets.only(top: elderly ? 12 : 4),
      child: OutlinedButton(
        onPressed: onPressed,
        style: elderly
            ? null
            : OutlinedButton.styleFrom(
                minimumSize: const Size(64, 36),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          semanticsLabel: '$label: $of',
        ),
      ),
    );
  }
}
