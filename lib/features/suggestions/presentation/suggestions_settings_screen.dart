import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../sync/sync_controller.dart' show cloudSyncProvider;

import 'package:go_router/go_router.dart';

import '../../../core/theme/interface_style.dart';
import '../../../core/ui/look_kit.dart';
import '../../../core/ui/responsive.dart';
import '../../../l10n/app_localizations.dart';
import '../../khatma/khatma_providers.dart' show reminderSchedulerProvider;
import '../../mushaf/presentation/study_preview.dart' show studyPreviewEnabled;
import '../domain/suggestion.dart';
import '../domain/suggestion_routes.dart';
import '../suggestion_providers.dart';
import 'suggestion_text.dart';
import '../../../core/ui/app_toast.dart';

/// Settings › «الاقتراحات»: the card, the notification, each kind, and
/// «امسح ما تعلّمه التطبيق».
class SuggestionsSettingsScreen extends ConsumerWidget {
  const SuggestionsSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final look = context.look;
    final learned = ref.watch(learnedStateProvider).value ?? const {};
    final card = ref.watch(suggestionsCardProvider);
    final notify = ref.watch(suggestionsNotifyProvider);
    final plans = ref.watch(homePlansCardProvider);

    Widget group(String title, List<Widget> children) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4, bottom: 6),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: look.goldText,
              ),
            ),
          ),
          Material(
            color: look.surface,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(look.radius),
              side: BorderSide(color: look.line),
            ),
            child: Column(children: children),
          ),
        ],
      ),
    );

    return LookScaffold(
      maxWidth: ContentWidth.text,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            LookTopBar(title: l.sgSettingsTitle),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                children: [
                  group(l.sgSettingsTitle, [
                    SwitchListTile(
                      key: const ValueKey('sg-card'),
                      title: Text(l.sgSettingsCard),
                      value: card,
                      onChanged: (v) =>
                          ref.read(suggestionsCardProvider.notifier).set(v),
                    ),
                    SwitchListTile(
                      key: const ValueKey('sg-plans-card'),
                      title: Text(l.sgSettingsPlansCard),
                      value: plans,
                      onChanged: (v) =>
                          ref.read(homePlansCardProvider.notifier).set(v),
                    ),
                    SwitchListTile(
                      key: const ValueKey('sg-notify'),
                      title: Text(l.sgSettingsNotify),
                      subtitle: Text(
                        l.sgSettingsNotifyHint,
                        style: TextStyle(color: look.sub),
                      ),
                      value: notify,
                      onChanged: (v) async {
                        final wanted = ref.read(
                          suggestionsNotifyProvider.notifier,
                        );
                        if (v) {
                          await ref
                              .read(reminderSchedulerProvider)
                              .requestPermission();
                        }
                        await wanted.set(v);
                      },
                    ),
                  ]),
                  group(l.sgSettingsKinds, [
                    for (final k in SuggestionKind.values)
                      if (k != SuggestionKind.adhanHealth)
                        SwitchListTile(
                          key: ValueKey('sg-kind-${k.name}'),
                          secondary: Icon(kindIcon(k), color: look.accent),
                          title: Text(kindLabel(l, k)),
                          value: learned[k.switchKey]?.enabled ?? true,
                          onChanged: (v) async {
                            await ref
                                .read(suggestionStoreProvider)
                                .setKindEnabled(k, v);
                            ref
                                .read(suggestionsRefreshProvider.notifier)
                                .bump();
                          },
                        ),
                  ]),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.shield_outlined, size: 18, color: look.accent),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l.sgSettingsPrivacy,
                          style: TextStyle(fontSize: 13, color: look.sub),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (studyPreviewEnabled)
                    group(l.sgPreviewGroup, [
                      ListTile(
                        key: const ValueKey('sg-ramadan-preview'),
                        leading: Icon(
                          Icons.nightlight_outlined,
                          color: look.accent,
                        ),
                        title: Text(l.sgRamadanPreview),
                        subtitle: Text(l.sgRamadanPreviewNote),
                        trailing: Icon(Icons.chevron_right, color: look.sub),
                        onTap: () => context.push('$ramadanRoute?preview=1'),
                      ),
                    ]),
                  FilledButton.icon(
                    key: const ValueKey('sg-clear'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      backgroundColor: look.accent,
                      foregroundColor: look.onControl,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(look.radius),
                      ),
                    ),
                    icon: const Icon(Icons.delete_sweep_outlined),
                    onPressed: () => _clear(context, ref),
                    label: Text(l.sgClear),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _clear(BuildContext context, WidgetRef ref) async {
    final app = ref.container;
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(l.sgClear),
        content: Text(l.sgClearConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: Text(l.sgCancel),
          ),
          TextButton(
            key: const ValueKey('sg-clear-confirm'),
            onPressed: () => Navigator.pop(d, true),
            child: Text(l.sgClear),
          ),
        ],
      ),
    );
    if (ok != true) return;
    // What the other devices learned since the last sync is fetched first,
    // so the clear reaches it too; then the clear goes out.
    final sync = app.read(cloudSyncProvider.notifier);
    final synced = app.read(cloudSyncProvider).enabled;
    if (synced) await sync.syncNow();
    await app.read(suggestionStoreProvider).clearAll();
    if (synced) unawaited(sync.syncNow());
    app.read(suggestionsRefreshProvider.notifier).bump();
    if (!context.mounted) return;
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(appToast(content: Text(l.sgClearDone)));
    unawaited(Future.value());
  }
}
