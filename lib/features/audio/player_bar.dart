import 'package:flutter/material.dart';

import '../../core/ui/look_kit.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/db/content_database.dart';
import '../../core/settings/app_settings.dart';
import '../../core/settings/settings_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../content_extras/credits.dart';
import '../content_extras/verse_audio_index.dart';
import '../mushaf/mushaf_providers.dart';
import '../mushaf/presentation/mushaf_screen.dart';
import '../mushaf/presentation/widgets/illuminated_frame.dart';
import 'ayah_repeat_sheet.dart';
import 'recitation.dart';
import 'reciter_avatar.dart';
import 'verse_queue.dart';
import '../../core/ui/meta_separator.dart';

String reciterLabel(BuildContext context, ReciterRow r) {
  final l = AppLocalizations.of(context);
  final ar = Localizations.localeOf(context).languageCode == 'ar';
  // Every recitation offered is murattal: the mujawwad readings were removed
  // and their ids are never reused, so there is nothing to branch on.
  return '${ar ? r.nameAr : r.nameEn} · ${l.murattal}';
}

/// The recitation controls shown over the mushaf while listening.
class PlayerBar extends ConsumerWidget {
  const PlayerBar({super.key, this.sheetContext});

  /// Where the player's sheet opens: the app's navigator when the bar is
  /// drawn above it (the global player, [GlobalPlayer]).
  final BuildContext? Function()? sheetContext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    final digits = NumberFormatter(Localizations.localeOf(context));
    final s = ref.watch(recitationProvider);
    final c = ref.read(recitationProvider.notifier);
    final surahs = ref.watch(surahsProvider).value;
    final reciter = ref.watch(playingReciterProvider).value;
    final surah = surahs == null ? '' : surahName(context, surahs[s.surah - 1]);
    final lang = Localizations.localeOf(context).languageCode;
    final clip = s.clip;
    // A clip (the translation after a verse, or a tafsir) is named with
    // its source's credit line under it while it plays.
    final where = clip != null
        ? clip.kind == VerseAudioKind.translation
              ? '${l.surahWord(surah)} | ${l.clipTranslationOf(digits(clip.ayah))}'
              : clip.wholeSurah
              ? '${clip.title(lang)} · ${l.surahWord(surah)}'
              : '${clip.title(lang)} · ${l.surahWord(surah)} | ${digits(clip.ayah)}'
        : s.ayah == null
        ? l.surahWord(surah)
        : '${l.surahWord(surah)} | ${digits(s.ayah!)}';
    final repeating = s.timed && (s.repeat != 1 || s.repeatsVerseInRange);
    final cumulative = s.cumulative;
    final times =
        cumulative?.times(verseRepeat: s.verseRepeat, repeat: s.repeat) ?? 1;
    // Verses go right to left in Arabic: "previous" points right there.
    final rtl = Directionality.of(context) == TextDirection.rtl;

    // On a narrow bar the surah's name goes without the word «سورة», and
    // the cumulative repeat's progress in a short form; a screen reader
    // hears both in full.
    final briefWhere = clip != null
        ? where
        : s.ayah == null
        ? surah
        : '$surah | ${digits(s.ayah!)}';
    String progress(String Function(String, String, String, String) form) =>
        form(
          digits(cumulative!.step),
          digits(cumulative.steps),
          digits(cumulative.pass + 1),
          times == 0 ? '∞' : digits(times),
        );
    final line = s.error != null
        ? l.playerError
        : clip != null
        ? contentCredit(clip.source, lang)
        : cumulative != null
        ? progress(l.repeatProgressCumulative)
        : repeating && s.repeatsVerseInRange
        ? l.repeatProgressVerse(
            digits(s.verseRepeatDone + 1),
            s.verseRepeat == 0 ? '∞' : digits(s.verseRepeat),
            digits(s.repeatDone + 1),
            s.repeat == 0 ? '∞' : digits(s.repeat),
          )
        : repeating
        ? l.repeatProgress(
            digits(s.repeatDone + 1),
            s.repeat == 0 ? '∞' : digits(s.repeat),
          )
        : reciter == null
        ? ''
        : reciterLabel(context, reciter);
    final briefLine = s.error == null && clip == null && cumulative != null
        ? progress(l.repeatProgressCumulativeShort)
        : line;

    Widget whereText({bool brief = false}) => Semantics(
      liveRegion: true,
      child: MetaText(
        brief ? briefWhere : where,
        semanticsLabel: brief ? spokenMeta(where) : null,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: t.playerFg, fontWeight: FontWeight.w700),
      ),
    );
    // Live: an error or the repeat count is announced.
    Widget lineText({bool brief = false}) => Semantics(
      liveRegion: true,
      child: MetaText(
        brief ? briefLine : line,
        semanticsLabel: brief ? spokenMeta(line) : null,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: t.playerFg.withValues(alpha: 0.8),
          fontSize: _lineSize,
        ),
      ),
    );
    final counts =
        s.error == null && clip == null && (cumulative != null || repeating);
    void openSheet() => showPlayerSheet(sheetContext?.call() ?? context);

    final close = IconButton(
      tooltip: l.stopListening,
      onPressed: c.stop,
      icon: Icon(Icons.close, color: t.playerFg),
    );
    // The reciter's photo in a circle, while a recitation (not a clip from
    // another source) plays. Their name is read beside it.
    final avatar = reciter == null || clip != null
        ? null
        : DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: t.playerFg.withValues(alpha: .35),
                width: 1.5,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: ReciterAvatar(
                id: reciter.id,
                name: reciterLabel(context, reciter),
                size: 40,
              ),
            ),
          );
    final controls = [
      if (s.timed)
        IconButton(
          tooltip: l.previousVerse,
          onPressed: () => c.step(-1),
          icon: Icon(
            rtl ? Icons.skip_next : Icons.skip_previous,
            color: t.playerFg,
          ),
        ),
      s.loading
          ? Padding(
              padding: const EdgeInsets.all(12),
              child: SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: t.playerFg,
                  semanticsLabel: l.loadingLabel,
                ),
              ),
            )
          : IconButton.filled(
              tooltip: s.playing ? l.pause : l.resume,
              isSelected: s.playing,
              onPressed: c.toggle,
              style: IconButton.styleFrom(
                backgroundColor: t.playerFg,
                foregroundColor: t.player,
              ),
              icon: Icon(s.playing ? Icons.pause : Icons.play_arrow),
            ),
      if (s.timed)
        IconButton(
          tooltip: l.nextVerse,
          onPressed: () => c.step(1),
          icon: Icon(
            rtl ? Icons.skip_previous : Icons.skip_next,
            color: t.playerFg,
          ),
        ),
      IconButton(
        tooltip: l.playerSettings,
        onPressed: openSheet,
        icon: Icon(Icons.tune, color: t.playerFg),
      ),
    ];

    return Material(
      color: t.player,
      elevation: 8,
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 4, 6, 4),
        child: LayoutBuilder(
          builder: (context, box) {
            final scaler = MediaQuery.textScalerOf(context);
            if (_stacks(box.maxWidth + 12, scaler)) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // «ضبط المشغل» below does the same for a screen reader.
                  InkWell(
                    excludeFromSemantics: true,
                    onTap: openSheet,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: _twoLines(scaler)
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                whereText(brief: true),
                                lineText(brief: true),
                              ],
                            )
                          : Row(
                              children: [
                                // A count is read whole; a name or a credit
                                // gives way to the surah and the verse.
                                if (counts) ...[
                                  Expanded(child: whereText(brief: true)),
                                  const SizedBox(width: 12),
                                  ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxWidth: box.maxWidth * .62,
                                    ),
                                    child: lineText(brief: true),
                                  ),
                                ] else ...[
                                  ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxWidth: box.maxWidth * .62,
                                    ),
                                    child: whereText(brief: true),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Align(
                                      alignment: AlignmentDirectional.centerEnd,
                                      child: lineText(brief: true),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                    ),
                  ),
                  Row(
                    children: [
                      close,
                      if (avatar != null && box.maxWidth >= 292) avatar,
                      const Spacer(),
                      ...controls,
                    ],
                  ),
                ],
              );
            }
            return Row(
              children: [
                close,
                if (avatar != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 10),
                    child: avatar,
                  ),
                Expanded(
                  child: InkWell(
                    onTap: openSheet,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [whereText(), lineText()],
                      ),
                    ),
                  ),
                ),
                ...controls,
              ],
            );
          },
        ),
      ),
    );
  }

  static const double _lineSize = 12;

  /// Whether a bar [width] wide has its text above its buttons: beside
  /// them and the photo (about 310) there is no room to read it.
  static bool _stacks(double width, TextScaler scaler) =>
      width < 320 + scaler.scale(180);

  /// Whether that text is on two lines, for larger text.
  static bool _twoLines(TextScaler scaler) => scaler.scale(100) > 105;

  /// The room a bar [width] wide takes at the foot of a screen, with a small
  /// gap above it: for the screens that keep their content clear of it.
  static double roomFor(BuildContext context, double width) {
    final scaler = MediaQuery.textScalerOf(context);
    if (!_stacks(width, scaler)) return 68;
    double height(double size) {
      final painter = TextPainter(
        text: TextSpan(
          text: ' ',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(fontSize: size),
        ),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
      )..layout();
      final h = painter.height;
      painter.dispose();
      return h;
    }

    return height(14) +
        (_twoLines(scaler) ? height(_lineSize) : 0) +
        48 +
        8 +
        12;
  }
}

BuildContext? _activePlayerSheetContext;
bool _isPlayerSheetOpening = false;

Future<void> showPlayerSheet(BuildContext context) {
  if (_activePlayerSheetContext != null && _activePlayerSheetContext!.mounted) {
    Navigator.of(_activePlayerSheetContext!).pop();
    _activePlayerSheetContext = null;
    return Future.value();
  }
  if (_isPlayerSheetOpening) {
    return Future.value();
  }

  _isPlayerSheetOpening = true;
  final t = context.tokens.colors;
  final panel = playerPanelTheme(Theme.of(context), t);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: t.player,
    builder: (sheetContext) {
      _activePlayerSheetContext = sheetContext;
      _isPlayerSheetOpening = false;
      return LookTheme(
        child: Builder(
          builder: (_) => Theme(data: panel, child: const _PlayerSheet()),
        ),
      );
    },
  ).whenComplete(() {
    _activePlayerSheetContext = null;
    _isPlayerSheetOpening = false;
  });
}

/// The player sheet wears the player bar's colours, which each theme sets
/// for each mode: [ModeTokens.player] as the surface, [ModeTokens.playerFg]
/// for text, icons and selected controls (the pair is kept at 4.5:1).
ThemeData playerPanelTheme(ThemeData base, ModeTokens t) {
  final fg = t.playerFg;
  final bg = t.player;
  final muted = playerPanelMuted(t);
  final scheme = base.colorScheme.copyWith(
    brightness: ThemeData.estimateBrightnessForColor(bg),
    primary: fg,
    onPrimary: bg,
    secondary: fg,
    onSecondary: bg,
    secondaryContainer: fg,
    onSecondaryContainer: bg,
    surface: bg,
    onSurface: fg,
    onSurfaceVariant: muted,
    surfaceContainerLowest: bg,
    surfaceContainerLow: bg,
    surfaceContainer: bg,
    surfaceContainerHigh: bg,
    surfaceContainerHighest: bg,
    outline: muted,
    outlineVariant: fg.withValues(alpha: 0.3),
  );
  WidgetStateProperty<Color> selected(Color on, Color off) =>
      WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? on : off,
      );
  return base.copyWith(
    colorScheme: scheme,
    textTheme: base.textTheme.apply(bodyColor: fg, displayColor: fg),
    iconTheme: base.iconTheme.copyWith(color: fg),
    dividerTheme: DividerThemeData(color: fg.withValues(alpha: 0.3), space: 1),
    listTileTheme: base.listTileTheme.copyWith(textColor: fg, iconColor: fg),
    radioTheme: RadioThemeData(fillColor: selected(fg, muted)),
    switchTheme: SwitchThemeData(
      thumbColor: selected(bg, muted),
      trackColor: selected(fg, bg),
      trackOutlineColor: selected(fg, muted),
    ),
    chipTheme: base.chipTheme.copyWith(
      color: selected(fg, bg),
      checkmarkColor: bg,
      side: BorderSide(color: muted),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: fg,
        disabledForegroundColor: fg.withValues(alpha: 0.45),
        side: BorderSide(color: muted),
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: fg),
  );
}

/// Secondary text in the player sheet: [ModeTokens.playerFg] softened over
/// [ModeTokens.player], still at 4.5:1 in every theme and mode.
Color playerPanelMuted(ModeTokens t) =>
    Color.alphaBlend(t.playerFg.withValues(alpha: 0.86), t.player);

class _PlayerSheet extends StatelessWidget {
  const _PlayerSheet();

  @override
  Widget build(BuildContext context) {
    final fg = Theme.of(context).colorScheme.onSurfaceVariant;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // The drag handle, in the sheet's own colours.
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Container(
                width: 32,
                height: 4,
                decoration: BoxDecoration(
                  color: fg,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const Flexible(child: PlayerOptions(inSheet: true)),
          ],
        ),
      ),
    );
  }
}

/// The player's options: in the sheet over the mushaf ([inSheet]), with
/// the controls of what is playing, and in the settings, where only the
/// options kept for the next time are shown.
class PlayerOptions extends ConsumerWidget {
  const PlayerOptions({super.key, required this.inSheet});

  final bool inSheet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final digits = NumberFormatter(Localizations.localeOf(context));
    final s = ref.watch(recitationProvider);
    final c = ref.read(recitationProvider.notifier);
    final settings = ref.watch(settingsProvider);
    final riwaya = ref.watch(editionProvider.select((e) => e.riwaya));
    final all = ref.watch(allRecitersProvider).value ?? const [];
    final reciters = [
      for (final r in all)
        if (r.riwaya == riwaya.name) r,
    ];
    final others = [
      for (final r in all)
        if (r.riwaya != riwaya.name) r,
    ];
    final current = ref.watch(currentReciterProvider).value;
    final title = Theme.of(context).textTheme.titleSmall;
    final hint = TextStyle(color: muted, fontSize: 12);
    final playing = inSheet && s.active;

    Widget chips<T>(
      List<(T, String)> options,
      T selected,
      void Function(T) on,
    ) => Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final (v, label) in options)
          ChoiceChip(
            label: Text(label),
            selected: v == selected,
            onSelected: (_) => on(v),
          ),
      ],
    );

    final sleep = s.sleep;
    final sleepKey = switch (sleep) {
      null => 0,
      SleepAtSurahEnd() => -1,
      SleepAfter(:final duration) => duration.inMinutes,
    };

    // A tafsir heard on its own: no reciters, repeats or verse settings,
    // only how it plays (speed, the sleep timer) and the player's look.
    final tafsirOnly = inSheet && s.clip?.standalone == true;
    final speed = [
      Semantics(header: true, child: Text(l.playbackSpeedLabel, style: title)),
      const SizedBox(height: 6),
      chips<double>(
        [
          for (final v in [0.75, 1.0, 1.25, 1.5, 2.0])
            (
              v,
              l.playbackSpeedValue(
                v == v.roundToDouble() ? digits(v.toInt()) : v.toString(),
              ),
            ),
        ],
        settings.playbackSpeed,
        c.setSpeed,
      ),
      const SizedBox(height: 12),
    ];
    final sleepTimer = [
      Semantics(header: true, child: Text(l.sleepLabel, style: title)),
      const SizedBox(height: 6),
      chips<int>(
        [
          (0, l.sleepOff),
          for (final n in [15, 30, 60]) (n, l.minutes(digits(n))),
          if (!tafsirOnly) (-1, l.sleepSurahEnd),
        ],
        sleepKey,
        (n) => c.setSleep(
          n == 0
              ? null
              : n < 0
              ? const SleepAtSurahEnd()
              : SleepAfter(Duration(minutes: n)),
        ),
      ),
      const SizedBox(height: 12),
    ];
    final style = [
      Semantics(header: true, child: Text(l.playerStyleLabel, style: title)),
      const SizedBox(height: 6),
      chips<PlayerStyle>(
        [
          (PlayerStyle.auto, l.playerStyleAuto),
          (PlayerStyle.normal, l.playerStyleNormal),
          (PlayerStyle.pill, l.playerStylePill),
          (PlayerStyle.button, l.playerStyleButton),
        ],
        settings.playerStyle,
        ref.read(settingsProvider.notifier).setPlayerStyle,
      ),
      const SizedBox(height: 8),
      const PlayerOpacitySlider(),
      const SizedBox(height: 12),
    ];
    if (tafsirOnly) {
      return ListView(
        key: const ValueKey('player-options-tafsir'),
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [...speed, ...sleepTimer, ...style],
      );
    }

    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        // A riwaya edition lists that riwaya's recitations only.
        Semantics(
          header: true,
          child: Text(
            riwaya == Riwaya.hafs
                ? l.reciterLabel
                : l.riwayaRecitersNote(riwayaName(l, riwaya)),
            style: title,
          ),
        ),
        RadioGroup<int>(
          groupValue: current?.id ?? settings.reciterId,
          onChanged: (id) => id == null ? null : c.changeReciter(id),
          child: Column(
            children: [
              for (final r in reciters)
                RadioListTile<int>(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  value: r.id,
                  title: MetaText(reciterLabel(context, r)),
                  secondary: ReciterAvatar(
                    id: r.id,
                    name: reciterLabel(context, r),
                    size: 36,
                  ),
                ),
              // Shown greyed out: their verses are numbered by another
              // riwaya, so they play only from that riwaya's mushaf.
              if (others.isNotEmpty) ...[
                const SizedBox(height: 8),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(l.otherRiwayaReciters, style: title),
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(l.otherRiwayaHint, style: hint),
                ),
                for (final r in others)
                  Opacity(
                    opacity: 0.45,
                    child: RadioListTile<int>(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      enabled: false,
                      value: r.id,
                      title: MetaText(reciterLabel(context, r)),
                      // The name already reads «رواية ورش عن نافع».
                      subtitle: Text(
                        riwayaName(l, Riwaya.values.byName(r.riwaya)),
                      ),
                      secondary: ReciterAvatar(
                        id: r.id,
                        name: reciterLabel(context, r),
                        size: 36,
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
        if (playing && !s.timed) ...[
          Text(l.noTiming, style: hint),
          const SizedBox(height: 8),
        ],
        if (playing && s.timed) ...[
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: c.repeatCurrentVerse,
                  child: Text(l.repeatVerse),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: s.rangeTo == null ? null : c.clearRange,
                  child: Text(l.playToEnd),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            icon: const Icon(Icons.repeat),
            label: Text(l.chooseRepeatRange),
            onPressed: () => showAyahRepeatSheet(
              context,
              surah: s.cumulative?.verses.first.surah ?? s.surah,
              from:
                  s.cumulative?.verses.first.ayah ?? s.rangeFrom ?? s.ayah ?? 1,
              to: s.cumulative?.verses.last.ayah ?? s.rangeTo ?? s.ayah,
              toSurah: s.cumulative?.verses.last.surah,
              reciterId: s.reciterId,
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (!playing || s.timed) ...[
          Semantics(
            header: true,
            child: Text(
              s.cumulative == null ? l.repeatLabel : l.repeatGathered,
              style: title,
            ),
          ),
          Text(
            s.cumulative == null ? l.repeatHint : l.repeatGatheredForeverHint,
            style: hint,
          ),
          const SizedBox(height: 6),
          chips<int>(
            [
              for (final n in [1, 2, 3, 5, 10]) (n, l.repeatTimes(digits(n))),
              (0, l.repeatForever),
            ],
            s.repeat,
            c.setRepeat,
          ),
          const SizedBox(height: 12),
          if (s.rangeTo != null) ...[
            Semantics(
              header: true,
              child: Text(
                s.cumulative == null ? l.repeatEachVerse : l.repeatNewVerse,
                style: title,
              ),
            ),
            const SizedBox(height: 6),
            chips<int>(
              [
                for (final n in repeatCounts)
                  // The new verse leads on to the verses gathered.
                  if (n != 0 || s.cumulative == null)
                    (n, n == 0 ? l.repeatForever : l.repeatTimes(digits(n))),
              ],
              s.verseRepeat,
              c.setVerseRepeat,
            ),
            const SizedBox(height: 12),
          ],
          Semantics(header: true, child: Text(l.silenceLabel, style: title)),
          const SizedBox(height: 6),
          chips<int>(
            [
              (0, l.silenceNone),
              for (final n in [2, 5, 10, 20]) (n, l.seconds(digits(n))),
            ],
            s.silence.inSeconds,
            (n) => c.setSilence(Duration(seconds: n)),
          ),
          const SizedBox(height: 12),
        ],
        ...speed,
        // A sleep timer belongs to one listening, so it is set only then.
        if (playing) ...sleepTimer,
        Semantics(header: true, child: Text(l.versePauseLabel, style: title)),
        Text(l.versePauseHint, style: hint),
        const SizedBox(height: 6),
        chips<int>(
          [
            (0, l.versePauseAsRecorded),
            (1000, l.versePauseSecond),
            (500, l.versePauseHalf),
          ],
          settings.versePause,
          ref.read(settingsProvider.notifier).setVersePause,
        ),
        const SizedBox(height: 12),
        Semantics(header: true, child: Text(l.tapJumpLabel, style: title)),
        Text(l.tapJumpHint, style: hint),
        const SizedBox(height: 6),
        chips<bool>(
          [(false, l.tapJumpVerseStart), (true, l.tapJumpFromWord)],
          settings.tapJumpFromWord,
          ref.read(settingsProvider.notifier).setTapJumpFromWord,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.followRecitation),
          value: settings.followRecitation,
          onChanged: ref.read(settingsProvider.notifier).setFollowRecitation,
        ),
        // Offered only while its flag is on and its index is available, and
        // for Hafs, whose verse numbers the translation follows.
        if (riwaya == Riwaya.hafs)
          if (ref.watch(translationAudioIndexProvider).value case final idx?)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.translationAudioAfterVerse),
              subtitle: MetaText(
                '${l.translationAudioHint}\n'
                '${contentCredit(idx.source, Localizations.localeOf(context).languageCode)}',
              ),
              value: ref.watch(translationAudioChoiceProvider),
              onChanged: c.setTranslationAfterVerses,
            ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.sajdahTimer),
          subtitle: Text(l.sajdahTimerHint),
          value: settings.sajdahTimer,
          onChanged: ref.read(settingsProvider.notifier).setSajdahTimer,
        ),
        // The length shows only while the timer is on.
        if (settings.sajdahTimer) ...[
          Semantics(
            header: true,
            child: Text(l.sajdahTimerLength, style: title),
          ),
          const SizedBox(height: 6),
          chips<int>(
            [for (final n in sajdahTimerLengths) (n, l.seconds(digits(n)))],
            settings.sajdahSeconds,
            ref.read(settingsProvider.notifier).setSajdahSeconds,
          ),
          const SizedBox(height: 12),
        ],
        // «شكل المشغل», as on the settings screen: every listening setting
        // is here too, so the reader need not leave the page.
        ...style,
        OutlinedButton.icon(
          onPressed: () {
            if (inSheet) Navigator.pop(context);
            context.push('/mushaf/audio');
          },
          icon: const Icon(Icons.download_outlined),
          label: Text(l.audioDownloads),
        ),
        const SizedBox(height: 8),
        Text(l.audioCredit, style: hint.copyWith(fontSize: 11)),
      ],
    );
  }
}

/// «وضوح المشغل العائم»: how visible focus mode's pill and the single
/// button are while untouched. Hidden for the normal bar, which never fades.
class PlayerOpacitySlider extends ConsumerWidget {
  const PlayerOpacitySlider({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final (style, value) = ref.watch(
      settingsProvider.select((s) => (s.playerStyle, s.playerIdleOpacity)),
    );
    if (style == PlayerStyle.normal) return const SizedBox.shrink();
    final percent = NumberFormatter(Localizations.localeOf(context))(
      (value * 100).round(),
    );
    return Column(
      key: const ValueKey('player-opacity'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(l.playerOpacityLabel)),
            Text(l.playerOpacityValue(percent)),
          ],
        ),
        Slider(
          value: value,
          min: minPlayerIdleOpacity,
          max: 1,
          divisions: 17,
          label: l.playerOpacityValue(percent),
          semanticFormatterCallback: (_) => l.playerOpacityValue(percent),
          onChanged: ref.read(settingsProvider.notifier).setPlayerIdleOpacity,
        ),
        Text(l.playerOpacityHint, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
