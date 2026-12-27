import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/settings/app_settings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../mushaf_providers.dart';

/// «جديد», beside a riwaya that came from the server and was not seen yet.
class NewBadge extends StatelessWidget {
  const NewBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final color = context.tokens.colors.control;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        AppLocalizations.of(context).newBadge,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// A place that lists the mushafs: the new riwayat it showed count as seen
/// once the reader leaves it.
class SeesNewRiwayat extends ConsumerStatefulWidget {
  const SeesNewRiwayat({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<SeesNewRiwayat> createState() => _SeesNewRiwayatState();
}

class _SeesNewRiwayatState extends ConsumerState<SeesNewRiwayat> {
  final _shown = <MushafEdition>{};
  late final SeenRiwayat _seen;

  @override
  void initState() {
    super.initState();
    _seen = ref.read(seenRiwayatProvider.notifier);
  }

  @override
  void dispose() {
    // No provider may change while the tree is being taken down.
    scheduleMicrotask(() => _seen.see(_shown));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _shown.addAll(ref.watch(newRiwayatProvider));
    return widget.child;
  }
}
