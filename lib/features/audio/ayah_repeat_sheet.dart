import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/settings/settings_controller.dart';
import '../../l10n/app_localizations.dart';
import '../mushaf/mushaf_providers.dart';
import '../mushaf/presentation/mushaf_screen.dart' show surahName;
import '../mushaf/presentation/widgets/illuminated_frame.dart';
import 'recitation.dart';

/// Counts offered for each verse and for the whole stretch; 0 is «∞».
const repeatCounts = [1, 3, 5, 10, 0];

/// Seconds of silence offered between repetitions.
const repeatPauses = [0, 1, 2, 3, 4, 5];

/// The verses of [surah] the reader's recitation times (numbered by the
/// recitation's riwaya, as the mushaf of that riwaya is): only those can
/// be repeated. Empty when the recitation has no timing for the surah.
final repeatableVersesProvider = FutureProvider.autoDispose
    .family<List<int>, ({int surah, int? reciterId})>((ref, k) async {
      final id =
          k.reciterId ?? (await ref.watch(currentReciterProvider.future))?.id;
      if (id == null) return const [];
      final timings = await ref
          .read(mushafRepositoryProvider)
          .timings(id, k.surah);
      return {
        for (final t in timings)
          if (t.ayah > 0) t.ayah,
      }.toList()..sort();
    });

/// «التكرار للحفظ»: the reader picks one verse or a stretch of [surah]
/// (by default [from]..[to]), how many times each verse plays, how many
/// times the whole stretch plays, and the silence between repetitions;
/// then the recitation starts. With «تراكمي» the verses are added one at a
/// time instead, and the range may end in a later surah ([toSurah]). The
/// choices are remembered.
Future<void> showAyahRepeatSheet(
  BuildContext context, {
  required int surah,
  required int from,
  int? to,
  int? toSurah,
  int? reciterId,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => AyahRepeatSheet(
    surah: surah,
    from: from,
    to: to ?? from,
    toSurah: toSurah,
    reciterId: reciterId,
  ),
);

class AyahRepeatSheet extends ConsumerStatefulWidget {
  const AyahRepeatSheet({
    super.key,
    required this.surah,
    required this.from,
    required this.to,
    this.toSurah,
    this.reciterId,
  });

  final int surah;
  final int from;
  final int to;

  /// The surah of [to]; null for [surah].
  final int? toSurah;
  final int? reciterId;

  @override
  ConsumerState<AyahRepeatSheet> createState() => _AyahRepeatSheetState();
}

class _AyahRepeatSheetState extends ConsumerState<AyahRepeatSheet> {
  late int _from = widget.from;
  late int _to = widget.to;
  late int _toSurah = widget.toSurah ?? widget.surah;
  late bool _cumulative;
  late int _verseRepeat;
  late int _repeat;
  late int _pause;

  @override
  void initState() {
    super.initState();
    final s = ref.read(settingsProvider);
    _verseRepeat = repeatCounts.contains(s.verseRepeat) ? s.verseRepeat : 3;
    _repeat = repeatCounts.contains(s.repeat) ? s.repeat : 1;
    _pause = s.repeatSilence.clamp(0, 5);
    _cumulative = s.repeatCumulative;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final digits = NumberFormatter(Localizations.localeOf(context));
    final theme = Theme.of(context);
    final title = theme.textTheme.titleSmall;
    final verses = ref.watch(
      repeatableVersesProvider((
        surah: widget.surah,
        reciterId: widget.reciterId,
      )),
    );
    final last = _cumulative && _toSurah != widget.surah
        ? ref.watch(
            repeatableVersesProvider((
              surah: _toSurah,
              reciterId: widget.reciterId,
            )),
          )
        : verses;
    final surahs = ref.watch(surahsProvider).value ?? const [];
    final hint = theme.textTheme.bodySmall;
    String count(int n) => n == 0 ? l.repeatForever : l.repeatTimes(digits(n));

    Widget chips(
      List<int> values,
      int selected,
      String Function(int) label,
      ValueChanged<int> on,
    ) => Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final v in values)
          ChoiceChip(
            label: Text(label(v)),
            selected: v == selected,
            onSelected: (_) => setState(() => on(v)),
          ),
      ],
    );

    Widget picker(
      String label,
      int value,
      List<int> options,
      ValueChanged<int> on,
    ) => Expanded(
      child: DropdownButtonFormField<int>(
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        items: [
          for (final a in options)
            DropdownMenuItem(value: a, child: Text(digits(a))),
        ],
        onChanged: (v) {
          if (v != null) setState(() => on(v));
        },
      ),
    );

    final body = switch (verses) {
      AsyncData(:final value) when value.isEmpty => [Text(l.noTiming)],
      AsyncData(:final value) => () {
        if (!value.contains(_from)) _from = value.first;
        final across = _cumulative && _toSurah != widget.surah;
        final ends = [
          for (final a in last.value ?? const <int>[])
            if (across || a >= _from) a,
        ];
        if (ends.isNotEmpty && !ends.contains(_to)) {
          _to = across ? ends.last : _from;
        }
        final one = !across && _from == _to;
        // The new verse leads on to the verses gathered, so it never plays
        // without end.
        if (_cumulative && _verseRepeat == 0) _verseRepeat = 1;
        return [
          Semantics(header: true, child: Text(l.repeatPattern, style: title)),
          const SizedBox(height: 6),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: false, label: Text(l.repeatPatternUsual)),
              ButtonSegment(
                value: true,
                label: Text(l.repeatPatternCumulative),
              ),
            ],
            selected: {_cumulative},
            onSelectionChanged: (v) => setState(() => _cumulative = v.single),
          ),
          if (_cumulative) ...[
            const SizedBox(height: 6),
            Text(l.repeatCumulativeHint, style: hint),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              picker(l.repeatFromVerse, _from, value, (v) {
                _from = v;
                if (!across && _to < v) _to = v;
              }),
              const SizedBox(width: 12),
              if (ends.isEmpty)
                Expanded(
                  child: last.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : Text(l.noTiming),
                )
              else
                picker(l.repeatToVerse, _to, ends, (v) => _to = v),
            ],
          ),
          if (_cumulative && surahs.isNotEmpty) ...[
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _toSurah,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l.repeatToSurah,
                border: const OutlineInputBorder(),
              ),
              items: [
                for (final s in surahs)
                  if (s.id >= widget.surah)
                    DropdownMenuItem(
                      value: s.id,
                      child: Text(
                        surahName(context, s),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
              ],
              onChanged: (v) {
                if (v == null || v == _toSurah) return;
                setState(() {
                  _toSurah = v;
                  // The whole of a later surah, until a verse is chosen.
                  _to = v == widget.surah ? _from : 0;
                });
              },
            ),
          ],
          const SizedBox(height: 16),
          Semantics(
            header: true,
            child: Text(
              _cumulative && !one ? l.repeatNewVerse : l.repeatEachVerse,
              style: title,
            ),
          ),
          const SizedBox(height: 6),
          chips(
            [
              for (final n in repeatCounts)
                if (n != 0 || !_cumulative) n,
            ],
            _verseRepeat,
            count,
            (v) => _verseRepeat = v,
          ),
          if (!one) ...[
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: Text(
                _cumulative ? l.repeatGathered : l.repeatWholeRange,
                style: title,
              ),
            ),
            const SizedBox(height: 6),
            chips(repeatCounts, _repeat, count, (v) => _repeat = v),
            if (_cumulative && _repeat == 0) ...[
              const SizedBox(height: 4),
              Text(l.repeatGatheredForeverHint, style: hint),
            ],
          ],
          const SizedBox(height: 16),
          Semantics(header: true, child: Text(l.repeatPause, style: title)),
          const SizedBox(height: 6),
          chips(
            repeatPauses,
            _pause,
            (n) => n == 0 ? l.silenceNone : l.seconds(digits(n)),
            (v) => _pause = v,
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            icon: const Icon(Icons.repeat),
            label: Text(l.repeatStart),
            onPressed: ends.isEmpty
                ? null
                : () {
                    Navigator.pop(context);
                    final player = ref.read(recitationProvider.notifier);
                    final silence = Duration(seconds: _pause);
                    if (_cumulative) {
                      player.playCumulative(
                        from: (surah: widget.surah, ayah: _from),
                        to: (surah: _toSurah, ayah: _to),
                        verseRepeat: _verseRepeat,
                        repeat: _repeat,
                        silence: silence,
                      );
                      return;
                    }
                    player.playRepeat(
                      widget.surah,
                      from: _from,
                      to: _to,
                      verseRepeat: _verseRepeat,
                      repeat: _repeat,
                      silence: silence,
                    );
                  },
          ),
        ];
      }(),
      AsyncError() => [Text(l.playerError)],
      _ => [const Center(child: CircularProgressIndicator())],
    };

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              header: true,
              child: Text(
                l.hifzRepeatTitle,
                style: theme.textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 12),
            ...body,
          ],
        ),
      ),
    );
  }
}
