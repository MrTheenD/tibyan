import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/settings/app_settings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/app_toast.dart';
import '../../../core/ui/look_kit.dart';
import '../../../core/ui/meta_separator.dart';
import '../../../l10n/app_localizations.dart';
import '../../mushaf/mushaf_providers.dart';
import '../../mushaf/presentation/widgets/illuminated_frame.dart'
    show NumberFormatter;
import '../domain/khatmah.dart';
import '../khatma_providers.dart';

/// Makes [khatmah] the primary khatma and says so.
Future<void> switchKhatma(
  BuildContext context,
  KhatmaService service,
  Khatmah khatmah,
) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  try {
    await service.setPrimary(khatmah.uuid);
    messenger.showSnackBar(
      appToast(content: Text(l.khatmaSwitched(khatmah.title))),
    );
  } catch (error) {
    messenger.showSnackBar(
      appToast(content: Text(l.khatmaSaveFailed(error.toString()))),
    );
  }
}

/// «تبديل الختمة»: the open khatmas, the primary one marked; a tap makes
/// another the primary one.
Future<void> showKhatmaSwitcher(BuildContext context, WidgetRef ref) async {
  final service = ref.read(khatmaServiceProvider);
  final picked = await showModalBottomSheet<Khatmah>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const LookTheme(child: _SwitcherSheet()),
  );
  if (picked == null || picked.isPrimary || !context.mounted) return;
  await switchKhatma(context, service, picked);
}

class _SwitcherSheet extends ConsumerWidget {
  const _SwitcherSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    final digits = NumberFormatter(Localizations.localeOf(context));
    final statuses = ref.watch(khatmaStatusesProvider).value ?? const [];
    final primary = statuses
        .where((s) => s.khatmah.isPrimary)
        .firstOrNull
        ?.khatmah
        .uuid;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .7,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        l.khatmaSwitch,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l.khatmaPrimaryHint,
                      style: TextStyle(color: t.muted, fontSize: 13),
                    ),
                  ],
                ),
              ),
              RadioGroup<String>(
                groupValue: primary,
                onChanged: (uuid) => Navigator.of(context).pop(
                  statuses
                      .where((s) => s.khatmah.uuid == uuid)
                      .firstOrNull
                      ?.khatmah,
                ),
                child: Column(
                  children: [
                    for (final s in statuses)
                      RadioListTile<String>(
                        value: s.khatmah.uuid,
                        title: Text(s.khatmah.title),
                        subtitle: MetaText(
                          khatmaSummary(l, digits, s),
                          style: TextStyle(color: t.muted, fontSize: 13),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

/// A khatma's mushaf and progress in one line.
String khatmaSummary(
  AppLocalizations l,
  NumberFormatter digits,
  KhatmaStatus s,
) => [
  [
    editionName(l, s.edition),
    l.khatmaProgress(digits(s.done), s.total, digits(s.total)),
  ].join(' · '),
  // On a line of its own: with the rest it wraps on a phone.
  if (!s.khatmah.isActive) l.khatmaPaused,
].join('\n');

/// «مصحف الختمة»: the mushafs on the device, or the one open (null).
class KhatmaMushafField extends ConsumerWidget {
  const KhatmaMushafField({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final MushafEdition? value;
  final ValueChanged<MushafEdition?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    final here = ref.watch(installedEditionsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<MushafEdition?>(
          initialValue: value,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: l.khatmaMushafLabel,
            border: const OutlineInputBorder(),
          ),
          items: [
            for (final e in MushafEdition.values)
              // One chosen on another device may not be on this one yet.
              if (here.contains(e) || e == value)
                DropdownMenuItem(value: e, child: Text(editionName(l, e))),
            DropdownMenuItem(value: null, child: Text(l.khatmaMushafOpen)),
          ],
          onChanged: onChanged,
        ),
        const SizedBox(height: 6),
        Text(
          l.khatmaMushafHint,
          style: TextStyle(color: t.muted, fontSize: 12, height: 1.5),
        ),
      ],
    );
  }
}
