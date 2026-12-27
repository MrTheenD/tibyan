import 'dart:async';

import '../../prayer/services/prayer_runtime.dart' show prayerNativeProvider;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/db/content_database.dart' show SurahRow;
import '../../../core/theme/interface_style.dart';
import '../../../core/ui/look_kit.dart';
import '../../../core/ui/swipe_pager.dart';
import '../../../l10n/app_localizations.dart';
import '../../mushaf/mushaf_providers.dart' show surahsProvider;
import '../domain/signals.dart' show AdhanProblem;
import '../domain/suggestion.dart';
import 'adhan_fix.dart';
import '../suggestion_providers.dart';
import 'suggestion_text.dart';
import '../../../core/ui/app_toast.dart';

/// Home's «الاقتراحات» card, under «متابعة القراءة»: the best suggestion,
/// with dots to the next two. Nothing when the card is off or nothing is
/// due. [surface] draws the home card's own frame for the current look.
class SuggestionCarousel extends ConsumerWidget {
  const SuggestionCarousel({super.key, required this.surface});

  final Widget Function(Widget child) surface;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(suggestionsProvider).value ?? const [];
    // With the card off, «الأذان» still shows: it cannot be switched off.
    final list = ref.watch(suggestionsCardProvider)
        ? all
        : [
            for (final s in all)
              if (s.kind == SuggestionKind.adhanHealth) s,
          ];
    if (list.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: SuggestionPager(
        suggestions: list.take(3).toList(),
        surface: surface,
      ),
    );
  }
}

/// Up to three suggestions, one at a time, with dots. It turns by itself
/// every ten seconds while the reader is not touching it.
class SuggestionPager extends ConsumerStatefulWidget {
  const SuggestionPager({
    super.key,
    required this.suggestions,
    required this.surface,
  });

  final List<Suggestion> suggestions;
  final Widget Function(Widget child) surface;

  @override
  ConsumerState<SuggestionPager> createState() => _SuggestionPagerState();
}

class _SuggestionPagerState extends ConsumerState<SuggestionPager> {
  final _marked = <String>{};

  void _mark(Suggestion s) {
    if (!_marked.add(s.key)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(ref.read(suggestionStoreProvider).shown(s).catchError((_) {}));
    });
  }

  @override
  Widget build(BuildContext context) {
    final list = widget.suggestions;
    final look = context.look;
    final surahs = ref.watch(surahsProvider).value;
    _mark(list.first);
    return widget.surface(
      SwipePager(
        count: list.length,
        identity: (i) => list[i].key,
        onShown: (i) {
          if (i < list.length) _mark(list[i]);
        },
        itemBuilder: (context, i) => SuggestionCardBody(
          key: ValueKey(list[i].key),
          suggestion: list[i],
          surahs: surahs,
        ),
        footer: (context, at, go) => PagerDots(
          count: list.length,
          at: at,
          onPick: go,
          accent: look.accent,
          idle: look.sub.withValues(alpha: .35),
        ),
      ),
    );
  }
}

/// Opens a suggestion's place: always pushed over the current screen, so
/// back returns to it.
Future<void> openSuggestion(
  BuildContext context,
  WidgetRef ref,
  Suggestion s, {
  String? route,
}) async {
  if (s.kind == SuggestionKind.adhanHealth) {
    // A system page; the check runs again when the app resumes.
    await fixAdhanProblem(
      ref.read(prayerNativeProvider),
      AdhanProblem.values.byName(s.args['problem']! as String),
      download: () => downloadSelectedAdhan(ref),
    );
    return;
  }
  final store = ref.read(suggestionStoreProvider);
  unawaited(store.acted(s).catchError((_) {}));
  ref.read(suggestionsRefreshProvider.notifier).bump();
  await context.push(route ?? s.route);
}

/// One suggestion: its kind, title, words and buttons, and «لماذا؟».
class SuggestionCardBody extends ConsumerWidget {
  const SuggestionCardBody({
    super.key,
    required this.suggestion,
    required this.surahs,
  });

  final Suggestion suggestion;
  final List<SurahRow>? surahs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final look = context.look;
    final t = suggestionText(context, suggestion, surahs);
    final s = suggestion;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(t.icon, size: 18, color: look.accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  t.label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: look.accent,
                  ),
                ),
              ),
              _WhyChip(onTap: () => showWhySheet(context, ref, s, t)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            t.title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: look.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(t.body, style: TextStyle(fontSize: 13, color: look.sub)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton(
                key: const ValueKey('suggestion-action'),
                style: FilledButton.styleFrom(
                  backgroundColor: look.accent,
                  foregroundColor: look.onControl,
                ),
                onPressed: () => openSuggestion(context, ref, s),
                child: Text(t.action),
              ),
              if (s.kind == SuggestionKind.adhanHealth)
                AdhanGuideButton(
                  problem: AdhanProblem.values.byName(
                    s.args['problem']! as String,
                  ),
                ),
              if (t.secondary != null && s.secondaryRoute != null)
                OutlinedButton(
                  onPressed: () =>
                      openSuggestion(context, ref, s, route: s.secondaryRoute),
                  child: Text(t.secondary!),
                ),
              if (s.kind != SuggestionKind.adhanHealth)
                OutlinedButton(
                  key: const ValueKey('suggestion-later'),
                  style: OutlinedButton.styleFrom(foregroundColor: look.ink),
                  onPressed: () async {
                    final refresh = ref.read(
                      suggestionsRefreshProvider.notifier,
                    );
                    await ref.read(suggestionStoreProvider).snooze(s);
                    refresh.bump();
                  },
                  child: Text(l.sgLater),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WhyChip extends StatelessWidget {
  const _WhyChip({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    return Semantics(
      button: true,
      child: InkWell(
        key: const ValueKey('suggestion-why'),
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          constraints: const BoxConstraints(minHeight: 28),
          decoration: BoxDecoration(
            border: Border.all(color: look.line),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            AppLocalizations.of(context).sgWhy,
            style: TextStyle(fontSize: 12, color: look.sub),
          ),
        ),
      ),
    );
  }
}

/// «لماذا؟»: the signals behind the suggestion, in plain words, and a
/// button that turns its kind off.
Future<void> showWhySheet(
  BuildContext context,
  WidgetRef ref,
  Suggestion s,
  SuggestionText t,
) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (sheet) => LookTheme(
    child: WhySheet(suggestion: s, text: t),
  ),
);

class WhySheet extends ConsumerWidget {
  const WhySheet({super.key, required this.suggestion, required this.text});

  final Suggestion suggestion;
  final SuggestionText text;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final look = context.look;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l.sgWhyTitle,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: look.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(text.label, style: TextStyle(color: look.accent)),
          const SizedBox(height: 12),
          for (final r in text.reasons)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 7),
                    child: Icon(Icons.circle, size: 6, color: look.sub),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(r, style: TextStyle(color: look.ink)),
                  ),
                ],
              ),
            ),
          if (suggestion.kind != SuggestionKind.adhanHealth) ...[
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                key: const ValueKey('suggestion-kind-off'),
                onPressed: () async {
                  final messenger = ScaffoldMessenger.maybeOf(context);
                  final done = l.sgKindOffDone;
                  final refresh = ref.read(suggestionsRefreshProvider.notifier);
                  await ref
                      .read(suggestionStoreProvider)
                      .setKindEnabled(suggestion.kind, false);
                  refresh.bump();
                  if (context.mounted) Navigator.of(context).pop();
                  messenger?.showSnackBar(appToast(content: Text(done)));
                },
                child: Text(l.sgKindOff),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
