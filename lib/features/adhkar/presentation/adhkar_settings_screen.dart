import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/ui/look_kit.dart';
import '../../../core/ui/responsive.dart';
import '../../../l10n/app_localizations.dart';
import '../../khatma/khatma_providers.dart' show reminderSchedulerProvider;
import '../../mushaf/presentation/widgets/illuminated_frame.dart'
    show NumberFormatter;
import '../../prayer/data/adhan_catalog.dart';
import '../../prayer/data/adhan_downloads.dart';
import '../../prayer/presentation/salawat_reciter_tile.dart';
import '../../prayer/prayer_providers.dart';
import '../../prayer/services/prayer_runtime.dart' show prayerNativeProvider;
import '../adhkar_providers.dart';
import '../domain/adhkar_health.dart' show salawatSupported;
import '../domain/adhkar_settings.dart';
import 'adhkar_enable.dart';

/// «إعدادات الأذكار»: the morning and evening reminders and the
/// «الصلاة على النبي» reminder, all off until turned on.
class AdhkarSettingsScreen extends ConsumerWidget {
  const AdhkarSettingsScreen({super.key, this.salawat, this.embedded = false});

  /// Inside a settings card: the controls only, no bar, not scrolling
  /// by themselves.
  final bool embedded;

  /// Shows the salawat section regardless of the platform (tests).
  final bool? salawat;

  String _time(BuildContext context, int minute) =>
      TimeOfDay(hour: minute ~/ 60, minute: minute % 60).format(context);

  /// One tap of the repeat stepper: 5 minutes, or one hour.
  static int _salawatStep(RepeatUnit unit) => AdhkarSettings.stepOf(unit);

  Future<int?> _pick(BuildContext context, int minute) async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minute ~/ 60, minute: minute % 60),
    );
    return t == null ? null : t.hour * 60 + t.minute;
  }

  Future<bool> _permit(WidgetRef ref) =>
      ref.read(reminderSchedulerProvider).requestPermission();

  /// «جرّب التذكير»: the chosen clip plays (as the reminder plays it) and
  /// its screen opens on it, like a tap on the notification.
  Future<void> _tryReminder(
    BuildContext context,
    WidgetRef ref,
    String reciter,
    String name,
  ) async {
    final l = AppLocalizations.of(context);
    final adhan = ref.read(adhanDownloadsProvider);
    if (!adhan.isInstalled(reciter)) {
      await adhan.download(reciter, label: name);
    }
    final file = await adhan.fileOf(reciter, salawatFileName(reciter));
    if (!context.mounted) return;
    await ref
        .read(prayerNativeProvider)
        .play(
          [file.path],
          title: l.salawatNoticeTitle,
          body: l.salawatAudioName(name),
          volume: ref.read(prayerSettingsProvider).adhanVolume,
          quiet: true,
        );
    if (!context.mounted) return;
    await context.push('/prayer/salawat');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    final s = ref.watch(adhkarSettingsProvider);
    final ctrl = ref.read(adhkarSettingsProvider.notifier);
    final adhan = ref.watch(adhanDownloadsProvider);
    final digits = NumberFormatter(Locale(l.localeName));
    final showSalawat = salawat ?? salawatSupported;

    Widget reminder({
      required String key,
      required String title,
      required bool on,
      required int at,
      required AdhkarSettings Function(bool) toggle,
      required AdhkarSettings Function(int) setAt,
    }) => Card(
      child: Column(
        children: [
          SwitchListTile(
            key: ValueKey('adhkar-$key'),
            title: Text(title),
            value: on,
            onChanged: (v) async {
              if (v && !await _permit(ref)) return;
              await ctrl.update((_) => toggle(v));
            },
          ),
          if (on)
            ListTile(
              key: ValueKey('adhkar-$key-time'),
              minTileHeight: 48,
              leading: const Icon(Icons.schedule),
              title: Text(l.adhkarReminderTime(_time(context, at))),
              onTap: () async {
                final m = await _pick(context, at);
                if (m != null) await ctrl.update((_) => setAt(m));
              },
            ),
        ],
      ),
    );

    final Widget list = ListView(
      shrinkWrap: embedded,
      physics: embedded ? const NeverScrollableScrollPhysics() : null,
      padding: embedded
          ? const EdgeInsets.fromLTRB(8, 0, 8, 8)
          : const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        AdhkarHealthRow(enabled: showSalawat),
        reminder(
          key: 'morning',
          title: l.adhkarMorningReminder,
          on: s.morningOn,
          at: s.morningAt,
          toggle: (v) => s.copyWith(morningOn: v),
          setAt: (m) => s.copyWith(morningAt: m),
        ),
        const SizedBox(height: 12),
        reminder(
          key: 'evening',
          title: l.adhkarEveningReminder,
          on: s.eveningOn,
          at: s.eveningAt,
          toggle: (v) => s.copyWith(eveningOn: v),
          setAt: (m) => s.copyWith(eveningAt: m),
        ),
        const SizedBox(height: 12),
        if (!showSalawat)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              l.salawatUnsupported,
              style: TextStyle(color: t.muted, height: 1.6),
            ),
          )
        else
          // Only the reciter's row follows the downloads (its own
          // listener): the card is not rebuilt on every progress tick.
          Builder(
            builder: (context) {
              final reciter = ref.watch(
                prayerSettingsProvider.select((x) => x.salawatReciter),
              );
              final name = salawatReciterName(l, reciter, l.localeName == 'ar');
              return Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SwitchListTile(
                      key: const ValueKey('adhkar-salawat'),
                      title: Text(l.salawatTitle),
                      subtitle: Text(l.salawatNote),
                      value: s.salawatOn,
                      onChanged: (v) async {
                        if (v && !await _permit(ref)) return;
                        if (v && !adhan.isInstalled(reciter)) {
                          await adhan.download(reciter, label: name);
                        }
                        await ctrl.update((x) => x.copyWith(salawatOn: v));
                      },
                    ),
                    const SalawatReciterTile(),
                    if (s.salawatOn) ...[
                      // «جرّب التذكير»: plays the chosen clip and opens its
                      // screen, to review both at once.
                      ListTile(
                        key: const ValueKey('salawat-try'),
                        leading: const Icon(Icons.play_circle_outline),
                        title: Text(l.salawatTryReminder),
                        onTap: () async {
                          await _tryReminder(context, ref, reciter, name);
                        },
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(l.salawatEvery),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          12,
                          0,
                          12,
                          8,
                        ),
                        child: Row(
                          children: [
                            // The stepper: − [15] + (minutes start at 15,
                            // hours at 1; the minus stops at the minimum).
                            IconButton(
                              key: const ValueKey('salawat-less'),
                              tooltip: l.salawatLess,
                              visualDensity: VisualDensity.compact,
                              onPressed: !s.salawatAtMin
                                  ? () => ctrl.update(
                                      (x) => x.copyWith(
                                        salawatEvery:
                                            x.salawatEvery -
                                            _salawatStep(x.salawatUnit),
                                      ),
                                    )
                                  : null,
                              icon: const Icon(Icons.remove_circle_outline),
                            ),
                            ConstrainedBox(
                              constraints: const BoxConstraints(minWidth: 28),
                              child: Text(
                                digits(s.salawatEvery),
                                key: const ValueKey('salawat-every'),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            IconButton(
                              key: const ValueKey('salawat-more'),
                              tooltip: l.salawatMore,
                              visualDensity: VisualDensity.compact,
                              onPressed: () => ctrl.update(
                                (x) => x.copyWith(
                                  salawatEvery:
                                      x.salawatEvery +
                                      _salawatStep(x.salawatUnit),
                                ),
                              ),
                              icon: const Icon(Icons.add_circle_outline),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: SegmentedButton<RepeatUnit>(
                                  key: const ValueKey('salawat-unit'),
                                  showSelectedIcon: true,
                                  style: SegmentedButton.styleFrom(
                                    visualDensity: VisualDensity.compact,
                                    shape: const StadiumBorder(),
                                    side: BorderSide(color: t.border),
                                  ),
                                  segments: [
                                    ButtonSegment(
                                      value: RepeatUnit.minutes,
                                      label: Text(l.salawatMinutes),
                                    ),
                                    ButtonSegment(
                                      value: RepeatUnit.hours,
                                      label: Text(l.salawatHours),
                                    ),
                                  ],
                                  selected: {s.salawatUnit},
                                  onSelectionChanged: (v) => ctrl.update(
                                    (x) => x.copyWith(
                                      salawatUnit: v.first,
                                      salawatEvery: AdhkarSettings.minEvery(
                                        v.first,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SwitchListTile(
                        key: const ValueKey('salawat-window'),
                        title: Text(l.salawatWindow),
                        value: s.windowOn,
                        onChanged: (v) =>
                            ctrl.update((x) => x.copyWith(windowOn: v)),
                      ),
                      if (s.windowOn) ...[
                        ListTile(
                          key: const ValueKey('salawat-from'),
                          minTileHeight: 48,
                          title: Text(
                            l.salawatFrom(_time(context, s.windowFrom)),
                          ),
                          onTap: () async {
                            final m = await _pick(context, s.windowFrom);
                            if (m != null) {
                              await ctrl.update(
                                (x) => x.copyWith(windowFrom: m),
                              );
                            }
                          },
                        ),
                        ListTile(
                          key: const ValueKey('salawat-to'),
                          minTileHeight: 48,
                          title: Text(l.salawatTo(_time(context, s.windowTo))),
                          onTap: () async {
                            final m = await _pick(context, s.windowTo);
                            if (m != null) {
                              await ctrl.update((x) => x.copyWith(windowTo: m));
                            }
                          },
                        ),
                      ],
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                        child: Text(
                          l.salawatRulesNote,
                          style: TextStyle(
                            color: t.muted,
                            fontSize: 12,
                            height: 1.6,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
      ],
    );
    if (embedded) return list;
    return LookScaffold(
      maxWidth: ContentWidth.text,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            LookTopBar(title: l.adhkarSettingsTitle),
            Expanded(child: list),
          ],
        ),
      ),
    );
  }
}
