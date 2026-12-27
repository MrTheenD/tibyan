import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart' show adhanSceneOnTop;

import '../../../core/theme/app_theme.dart';
import '../../../core/ui/app_toast.dart';
import '../../../core/ui/look_kit.dart';
import '../../../core/ui/responsive.dart';
import '../../../core/ui/settings_guide.dart';
import '../../../core/ui/settings_guides.dart';
import '../../../l10n/app_localizations.dart';
import '../../mushaf/presentation/widgets/illuminated_frame.dart'
    show NumberFormatter;
import '../../suggestions/presentation/adhan_health_row.dart';
import '../data/adhan_catalog.dart';
import '../data/adhan_downloads.dart';
import '../domain/iqama.dart';
import '../domain/prayer_settings.dart';
import '../prayer_providers.dart';
import '../../settings/desktop_background.dart';
import '../services/prayer_desktop.dart';
import '../services/prayer_runtime.dart';
import '../services/prayer_alarms.dart' show prayerName;
import 'adhan_library_screen.dart' show MuezzinAvatar;
import 'adhan_preview_button.dart';
import 'prayer_alert_sheet.dart' show PrayerAdhanRow;
import 'prayer_enable.dart';
import 'prayer_widgets.dart';
import 'salawat_reciter_tile.dart';
import '../../../core/ui/meta_separator.dart';

/// «إعدادات المواقيت»: the place, the calculation, the adhan, the extra
/// alerts, Ramadan, and on the desktops the tray and login item.
class PrayerSettingsScreen extends ConsumerWidget {
  const PrayerSettingsScreen({super.key, this.embedded = false});

  /// Inside a settings card: the controls only, no bar, not scrolling
  /// by themselves.
  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    final s = ref.watch(prayerSettingsProvider);
    final ctrl = ref.read(prayerSettingsProvider.notifier);
    final adhan = ref.watch(adhanDownloadsProvider);
    final digits = NumberFormatter(Localizations.localeOf(context));
    final arabic = l.localeName == 'ar';
    final m = muezzinOf(s.muezzin);
    final countryMethod = defaultMethodFor(s.place?.country);

    Widget header(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 6),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: TextStyle(
            color: t.goldText,
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),
    );

    Future<void> pickMethod() async {
      final chosen = await showDialog<Object>(
        context: context,
        builder: (context) => SimpleDialog(
          title: Text(l.prayerMethod),
          children: [
            _Option(
              label: l.prayerMethodAuto(methodName(l, countryMethod)),
              selected: s.method == null,
              onTap: () => Navigator.pop(context, 'auto'),
            ),
            for (final method in CalcMethod.values)
              _Option(
                label: methodName(l, method),
                selected: s.method == method,
                onTap: () => Navigator.pop(context, method),
              ),
          ],
        ),
      );
      if (chosen == 'auto') {
        await ctrl.update((x) => x.copyWith(clearMethod: true));
      } else if (chosen is CalcMethod) {
        await ctrl.update((x) => x.copyWith(method: chosen));
      }
    }

    Widget minutesRow({
      required Key key,
      required String title,
      required bool on,
      required int minutes,
      required ValueChanged<bool> onToggle,
      required ValueChanged<int> onMinutes,
    }) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          key: key,
          title: Text(title),
          value: on,
          onChanged: onToggle,
        ),
        if (on)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 16, bottom: 8),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final n in const [5, 10, 15, 20, 30])
                  ChoiceChip(
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                    label: Text(l.reminderMinutes(digits(n))),
                    selected: minutes == n,
                    onSelected: (_) => onMinutes(n),
                  ),
              ],
            ),
          ),
      ],
    );

    final Widget list = ListenableBuilder(
      listenable: adhan.changes,
      builder: (context, _) => ListView(
        shrinkWrap: embedded,
        physics: embedded ? const NeverScrollableScrollPhysics() : null,
        padding: embedded
            ? const EdgeInsets.fromLTRB(8, 0, 8, 8)
            : const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          const AdhanHealthRow(),
          SwitchListTile(
            key: const ValueKey('prayer-enabled'),
            title: Text(l.prayerEnabledSwitch),
            value: s.enabled,
            onChanged: (v) => v
                ? enablePrayerTimes(context, ref)
                : ctrl.update((x) => x.copyWith(enabled: false)),
          ),
          if (s.enabled) const FullScreenAdhanTile(),
          header(l.prayerSectionPlace),
          ListTile(
            key: const ValueKey('prayer-settings-place'),
            minTileHeight: 56,
            leading: const Icon(Icons.place_outlined),
            title: Text(s.place?.label(arabic) ?? l.prayerChooseCity),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final place = await choosePlace(context, ref);
              if (place != null) {
                await ctrl.update((x) => x.copyWith(place: place));
              }
            },
          ),
          header(l.prayerSectionCalc),
          ListTile(
            key: const ValueKey('prayer-settings-method'),
            minTileHeight: 56,
            title: Text(l.prayerMethod),
            subtitle: Text(
              s.method == null
                  ? l.prayerMethodAuto(methodName(l, countryMethod))
                  : methodName(l, s.method!),
            ),
            onTap: pickMethod,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(l.prayerAsrRule),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: SegmentedButton<AsrRule>(
              segments: [
                for (final r in AsrRule.values)
                  ButtonSegment(value: r, label: Text(asrName(l, r))),
              ],
              selected: {s.asr},
              onSelectionChanged: (v) =>
                  ctrl.update((x) => x.copyWith(asr: v.first)),
            ),
          ),
          ListTile(
            title: Text(l.prayerHijriOffset),
            subtitle: Text(l.prayerHijriOffsetNote),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: SegmentedButton<int>(
              segments: [
                for (final n in const [-2, -1, 0, 1, 2])
                  ButtonSegment(
                    value: n,
                    label: Text(signedMinutes(l, n)),
                    tooltip: l.prayerDays(signedMinutes(l, n)),
                  ),
              ],
              selected: {s.hijriOffset},
              onSelectionChanged: (v) =>
                  ctrl.update((x) => x.copyWith(hijriOffset: v.first)),
            ),
          ),
          header(l.prayerSectionAdhan),
          ListTile(
            key: const ValueKey('prayer-settings-muezzin'),
            minTileHeight: 60,
            leading: MuezzinAvatar(muezzin: m, size: 40),
            title: Text(l.prayerMuezzin),
            subtitle: MetaText(
              l.prayerMuezzinState(
                m.name(arabic),
                adhan.isInstalled(m.slug)
                    ? l.adhanDownloaded
                    : l.adhanNotDownloaded,
              ),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/prayer/library'),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(l.adhanLength),
          ),
          for (final len in AdhanLength.values)
            // ignore: deprecated_member_use
            RadioListTile<AdhanLength>(
              key: ValueKey('prayer-length-${len.name}'),
              title: Text(len == AdhanLength.full ? l.adhanFull : l.adhanShort),
              value: len,
              // ignore: deprecated_member_use
              groupValue: s.length,
              // ignore: deprecated_member_use
              onChanged: (v) => ctrl.update((x) => x.copyWith(length: v)),
            ),
          // Android only: Apple plays the notification's own
          // sound, and the desktops play it from the tray.
          if (Theme.of(context).platform == TargetPlatform.android) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Text(l.adhanInUseTitle),
            ),
            for (final u in InUseAdhan.values)
              // ignore: deprecated_member_use
              RadioListTile<InUseAdhan>(
                key: ValueKey('prayer-inuse-${u.name}'),
                title: Text(switch (u) {
                  InUseAdhan.notify => l.adhanInUseNotify,
                  InUseAdhan.short => l.adhanInUseShort,
                  InUseAdhan.full => l.adhanInUseFull,
                }),
                value: u,
                // ignore: deprecated_member_use
                groupValue: s.inUse,
                // ignore: deprecated_member_use
                onChanged: (v) => ctrl.update((x) => x.copyWith(inUse: v)),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                l.adhanInUseNote,
                style: TextStyle(color: t.muted, fontSize: 12, height: 1.6),
              ),
            ),
          ],
          if (isApplePlatform)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                l.adhanAppleNote,
                style: TextStyle(color: t.muted, fontSize: 12, height: 1.6),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(l.adhanVolume),
          ),
          Row(
            children: [
              Expanded(
                child: Slider(
                  key: const ValueKey('prayer-volume'),
                  value: s.adhanVolume,
                  divisions: 10,
                  label: '${digits((s.adhanVolume * 100).round())}٪',
                  semanticFormatterCallback: (v) =>
                      '${l.adhanVolume} ${digits((v * 100).round())}٪',
                  onChanged: (v) =>
                      ctrl.update((x) => x.copyWith(adhanVolume: v)),
                ),
              ),
              // Becomes «stop» while the adhan sounds.
              ValueListenableBuilder<bool>(
                valueListenable: ref.watch(prayerNativeProvider).playing,
                builder: (context, playing, _) => IconButton(
                  key: const ValueKey('prayer-volume-preview'),
                  tooltip: playing ? l.adhanStop : l.adhanVolumePreview,
                  onPressed: () async {
                    if (playing) {
                      await ref.read(prayerNativeProvider).stop();
                      return;
                    }
                    final messenger = ScaffoldMessenger.maybeOf(context);
                    final ok = await PrayerRuntime.instance?.playAdhan(
                      PrayerKind.maghrib,
                      full: false,
                      general: true,
                    );
                    if (ok == false) {
                      messenger?.showSnackBar(
                        appToast(content: Text(l.adhanPreviewMissing)),
                      );
                    }
                  },
                  icon: Icon(
                    playing
                        ? Icons.stop_circle_outlined
                        : Icons.volume_up_outlined,
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              isApplePlatform ? l.adhanVolumeAppleNote : l.adhanVolumeNote,
              style: TextStyle(color: t.muted, fontSize: 12, height: 1.6),
            ),
          ),
          SwitchListTile(
            key: const ValueKey('prayer-dua'),
            secondary: AdhanPreviewButton(
              key: const ValueKey('prayer-dua-play'),
              slug: duaSlug,
              name: l.duaAudioName,
            ),
            title: Text(l.prayerDuaAfter),
            subtitle: Text(l.prayerDuaAfterNote),
            value: s.duaAfter,
            onChanged: (v) async {
              await ctrl.update((x) => x.copyWith(duaAfter: v));
              if (v && !adhan.isInstalled(duaSlug)) {
                unawaited(adhan.download(duaSlug, label: l.prayerDuaAfter));
              }
            },
          ),
          SwitchListTile(
            key: const ValueKey('prayer-salawat'),
            secondary: AdhanPreviewButton(
              key: const ValueKey('prayer-salawat-play'),
              slug: s.salawatReciter,
              name: salawatReciterName(
                l,
                s.salawatReciter,
                l.localeName == 'ar',
              ),
            ),
            title: Text(l.salawatAdhanTitle),
            subtitle: Text(l.salawatAdhanNote),
            value: s.salawatAdhan != SalawatPlacement.off,
            onChanged: (v) async {
              await ctrl.update(
                (x) => x.copyWith(
                  salawatAdhan: v
                      ? SalawatPlacement.before
                      : SalawatPlacement.off,
                ),
              );
              if (v && !adhan.isInstalled(s.salawatReciter)) {
                unawaited(
                  adhan.download(
                    s.salawatReciter,
                    label: salawatReciterName(
                      l,
                      s.salawatReciter,
                      l.localeName == 'ar',
                    ),
                  ),
                );
              }
            },
          ),
          if (s.salawatAdhan != SalawatPlacement.off)
            const SalawatReciterTile(),
          if (s.salawatAdhan != SalawatPlacement.off)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SegmentedButton<SalawatPlacement>(
                    key: const ValueKey('prayer-salawat-place'),
                    segments: [
                      ButtonSegment(
                        value: SalawatPlacement.before,
                        label: Text(l.salawatBeforeAdhan),
                      ),
                      ButtonSegment(
                        value: SalawatPlacement.after,
                        label: Text(l.salawatAfterAdhan),
                      ),
                    ],
                    selected: {s.salawatAdhan},
                    onSelectionChanged: (v) =>
                        ctrl.update((x) => x.copyWith(salawatAdhan: v.first)),
                  ),
                  // With the dua too: which comes first after
                  // the adhan (also when «before» had no time).
                  if (s.duaAfter) ...[
                    const SizedBox(height: 10),
                    Text(l.salawatOrderTitle),
                    const SizedBox(height: 6),
                    SegmentedButton<bool>(
                      key: const ValueKey('prayer-salawat-order'),
                      segments: [
                        ButtonSegment(
                          value: false,
                          label: Text(l.salawatOrderDuaFirst),
                        ),
                        ButtonSegment(
                          value: true,
                          label: Text(l.salawatOrderSalawatFirst),
                        ),
                      ],
                      selected: {s.salawatFirst},
                      onSelectionChanged: (v) =>
                          ctrl.update((x) => x.copyWith(salawatFirst: v.first)),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    s.salawatAdhan == SalawatPlacement.before
                        ? l.salawatBeforeNote
                        : l.salawatAfterNote,
                    style: TextStyle(color: t.muted, fontSize: 12),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            // While the adhan sounds, the same button stops it.
            child: ValueListenableBuilder<bool>(
              valueListenable: ref.watch(prayerNativeProvider).playing,
              builder: (context, playing, _) => playing
                  ? OutlinedButton.icon(
                      key: const ValueKey('prayer-stop-adhan'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      icon: const Icon(Icons.stop_circle_outlined),
                      label: Text(l.adhanStop),
                      onPressed: () => ref.read(prayerNativeProvider).stop(),
                    )
                  : OutlinedButton.icon(
                      key: const ValueKey('prayer-test-adhan'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      icon: const Icon(Icons.play_circle_outline),
                      label: Text(l.adhanTest),
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.maybeOf(context);
                        final router = GoRouter.of(context);
                        // The salawat chosen but not on the device: the
                        // test runs without it, so say so and fetch it.
                        final missing =
                            s.salawatAdhan != SalawatPlacement.off &&
                            !adhan.isInstalled(s.salawatReciter);
                        if (missing) {
                          unawaited(
                            adhan.download(
                              s.salawatReciter,
                              label: salawatReciterName(
                                l,
                                s.salawatReciter,
                                l.localeName == 'ar',
                              ),
                            ),
                          );
                        }
                        await ref
                            .read(prayerAlarmsProvider)
                            .testAdhan(
                              s.copyWith(custom: const {}),
                              l,
                              showScene: (loc) {
                                if (adhanSceneOnTop(router)) return;
                                unawaited(router.push(loc));
                              },
                            );
                        messenger?.showSnackBar(
                          appToast(
                            content: Text(
                              missing
                                  ? '${l.adhanTestScheduled}\n${l.salawatTestMissing}'
                                  : l.adhanTestScheduled,
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
          header(l.prayerPerPrayerTitle),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Text(
              l.prayerPerPrayerNote,
              style: TextStyle(color: t.muted, fontSize: 12),
            ),
          ),
          for (final p in obligatoryPrayers) PrayerAdhanRow(prayer: p),
          // Each prayer's own salawat switch, when it is on.
          if (s.salawatAdhan != SalawatPlacement.off)
            for (final p in obligatoryPrayers)
              SwitchListTile(
                key: ValueKey('prayer-salawat-${p.name}'),
                dense: true,
                title: Text(prayerName(l, p)),
                subtitle: Text(
                  s.salawatAdhan == SalawatPlacement.before
                      ? l.salawatBeforeAdhanOf
                      : l.salawatAfterAdhanOf,
                ),
                value: !s.salawatSkip.contains(p),
                onChanged: (v) => ctrl.update(
                  (x) => x.copyWith(
                    salawatSkip: v
                        ? ({...x.salawatSkip}..remove(p))
                        : {...x.salawatSkip, p},
                  ),
                ),
              ),
          header(l.iqamaSection),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Text(
              l.iqamaNote,
              style: TextStyle(color: t.muted, fontSize: 12, height: 1.6),
            ),
          ),
          for (final p in obligatoryPrayers) IqamaRow(prayer: p),
          header(l.prayerSectionExtra),
          SwitchListTile(
            key: const ValueKey('prayer-shuruq'),
            title: Text(l.prayerShuruqAlert),
            value: s.shuruqAlert,
            onChanged: (v) => ctrl.update((x) => x.copyWith(shuruqAlert: v)),
          ),
          SwitchListTile(
            key: const ValueKey('prayer-duha'),
            title: Text(l.prayerDuhaAlert),
            subtitle: Text(l.prayerDuhaNote),
            value: s.duhaAlert,
            onChanged: (v) => ctrl.update((x) => x.copyWith(duhaAlert: v)),
          ),
          header(l.prayerSectionRamadan),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              l.prayerRamadanNote,
              style: TextStyle(color: t.muted, fontSize: 12),
            ),
          ),
          minutesRow(
            key: const ValueKey('prayer-suhoor'),
            title: l.prayerSuhoorAlert,
            on: s.suhoorAlert,
            minutes: s.suhoorMinutes,
            onToggle: (v) => ctrl.update((x) => x.copyWith(suhoorAlert: v)),
            onMinutes: (n) => ctrl.update((x) => x.copyWith(suhoorMinutes: n)),
          ),
          minutesRow(
            key: const ValueKey('prayer-iftar'),
            title: l.prayerIftarAlert,
            on: s.iftarAlert,
            minutes: s.iftarMinutes,
            onToggle: (v) => ctrl.update((x) => x.copyWith(iftarAlert: v)),
            onMinutes: (n) => ctrl.update((x) => x.copyWith(iftarMinutes: n)),
          ),
          if (PrayerDesktop.supported) ...[
            header(l.prayerSectionDesktop),
            const DesktopBackgroundTiles(),
          ],
        ],
      ),
    );
    if (embedded) return list;
    return LookScaffold(
      maxWidth: ContentWidth.text,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            LookTopBar(title: l.prayerSettingsTitle),
            Expanded(child: list),
          ],
        ),
      ),
    );
  }
}

/// Android 14+: «شاشة الأذان الكاملة» while the system keeps full-screen
/// notifications off for Tibyan, with a button to the page that allows
/// them. Checked again whenever the reader comes back to the app, so it
/// goes away once allowed. Nothing elsewhere (always allowed there).
class FullScreenAdhanTile extends ConsumerStatefulWidget {
  const FullScreenAdhanTile({super.key});

  @override
  ConsumerState<FullScreenAdhanTile> createState() =>
      _FullScreenAdhanTileState();
}

class _FullScreenAdhanTileState extends ConsumerState<FullScreenAdhanTile> {
  bool _allowed = true;
  late final AppLifecycleListener _life;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(onResume: _check);
    _check();
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    final allowed = await ref.read(prayerNativeProvider).canFullScreen();
    if (mounted && allowed != _allowed) setState(() => _allowed = allowed);
  }

  @override
  Widget build(BuildContext context) {
    if (_allowed) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Material(
        color: t.goldText.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 8, 8),
          child: Row(
            children: [
              Icon(Icons.fullscreen, color: t.goldText),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.prayerFullScreenTitle,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(l.prayerFullScreenTile),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SettingsGuideButton(
                guide: (context) => buildSettingsGuide(
                  context,
                  GuideTopic.fullScreen,
                  open: ref.read(prayerNativeProvider).requestFullScreen,
                  isFixed: ref.read(prayerNativeProvider).canFullScreen,
                ),
              ),
              FilledButton(
                key: const ValueKey('prayer-fullscreen-on'),
                onPressed: () =>
                    ref.read(prayerNativeProvider).requestFullScreen(),
                child: Text(l.prayerFullScreenOn),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: SimpleDialogOption(
      onPressed: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            Expanded(child: Text(label)),
            if (selected) const Icon(Icons.check),
          ],
        ),
      ),
    ),
  );
}

/// «الإقامة»: one prayer's minutes from the adhan to the iqama (0–60),
/// with «استعادة الافتراضي» once changed.
class IqamaRow extends ConsumerWidget {
  const IqamaRow({super.key, required this.prayer});

  final PrayerKind prayer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    final digits = NumberFormatter(Localizations.localeOf(context));
    final d = ref.watch(iqamaProvider);
    final ctrl = ref.read(iqamaProvider.notifier);
    final m = d.of(prayer);
    final name = prayerName(l, prayer);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 2, 4, 2),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name),
                if (!d.isDefault(prayer))
                  TextButton(
                    key: ValueKey('iqama-reset-${prayer.name}'),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 32),
                      foregroundColor: t.goldText,
                    ),
                    onPressed: () => ctrl.reset(prayer),
                    child: Text(
                      l.iqamaReset(
                        l.reminderMinutes(digits(defaultIqama[prayer]!)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            key: ValueKey('iqama-less-${prayer.name}'),
            tooltip: l.iqamaLess(name),
            onPressed: m <= 0 ? null : () => ctrl.set(prayer, m - 1),
            icon: const Icon(Icons.remove_circle_outline),
          ),
          Semantics(
            label: l.iqamaValue(name, l.reminderMinutes(digits(m))),
            excludeSemantics: true,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 44),
              child: Text(
                l.reminderMinutes(digits(m)),
                key: ValueKey('iqama-value-${prayer.name}'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          IconButton(
            key: ValueKey('iqama-more-${prayer.name}'),
            tooltip: l.iqamaMore(name),
            onPressed: m >= maxIqama ? null : () => ctrl.set(prayer, m + 1),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
    );
  }
}
