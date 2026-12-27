import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:tibyan/core/db/content_database.dart';
import 'package:tibyan/core/settings/app_settings.dart';
import 'package:tibyan/core/settings/settings_controller.dart';
import 'package:tibyan/core/theme/theme_registry.dart';
import 'package:tibyan/features/audio/ayah_repeat_sheet.dart';
import 'package:tibyan/features/audio/cumulative.dart';
import 'package:tibyan/features/audio/recitation.dart';
import 'package:tibyan/features/mushaf/data/mushaf_repository.dart';
import 'package:tibyan/features/mushaf/mushaf_providers.dart';
import 'package:tibyan/l10n/app_localizations.dart';

import 'player_test.dart' as player;

List<VerseRef> _verses(int surah, int from, int to) => [
  for (var a = from; a <= to; a++) (surah: surah, ayah: a),
];

/// Every part played, to the end: «surah:from-to».
List<String> _all(
  List<VerseRef> verses, {
  int verseRepeat = 1,
  int repeat = 1,
  int limit = 100000,
}) {
  final out = <String>[];
  var c = CumulativeRepeat(verses);
  while (!c.finished && out.length < limit) {
    out.add('${c.surah}:${c.from}${c.from == c.to ? '' : '-${c.to}'}');
    c = c.next(verseRepeat: verseRepeat, repeat: repeat);
  }
  return out;
}

/// The verses heard, one by one, as [CumulativeRepeat] leads them.
List<VerseRef> _heard(List<VerseRef> verses, int verseRepeat, int repeat) {
  final out = <VerseRef>[];
  var c = CumulativeRepeat(verses);
  while (!c.finished) {
    for (var a = c.from; a <= c.to; a++) {
      out.add((surah: c.surah, ayah: a));
    }
    c = c.next(verseRepeat: verseRepeat, repeat: repeat);
  }
  return out;
}

/// The same, written straight from the description of the pattern and
/// knowing nothing of [CumulativeRepeat]: verse 1; 2; 1–2; 3; 1–3; …
List<VerseRef> _expected(List<VerseRef> verses, int verseRepeat, int repeat) =>
    [
      for (var n = 1; n <= verses.length; n++) ...[
        for (var i = 0; i < verseRepeat; i++) verses[n - 1],
        if (n > 1)
          for (var i = 0; i < repeat; i++) ...verses.take(n),
      ],
    ];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async => player.registry = await ThemeRegistry.load(rootBundle));

  group('the sequence', () {
    test('1, 2, 1–2, 3, 1–3, 4, 1–4', () {
      expect(_all(_verses(2, 1, 4)), [
        '2:1',
        '2:2',
        '2:1-2',
        '2:3',
        '2:1-3',
        '2:4',
        '2:1-4',
      ]);
    });

    test('ranges of 1 to 30 verses, by several counts, as a simple reading '
        'of the pattern gives them', () {
      for (var n = 1; n <= 30; n++) {
        for (final from in [1, 7]) {
          final verses = _verses(2, from, from + n - 1);
          for (final each in [1, 2, 3, 5, 10]) {
            for (final all in [1, 2, 3, 5, 10]) {
              expect(
                _heard(verses, each, all),
                _expected(verses, each, all),
                reason: '$n verses, each $each, gathered $all',
              );
            }
          }
        }
      }
    });

    test('and across surahs, wherever the range is cut', () {
      // Surahs of 1 to 8 verses, two to five of them.
      const lengths = [
        [3, 3],
        [1, 5],
        [5, 1, 4],
        [4, 5, 6],
        [2, 1, 1, 8],
        [3, 6, 3, 5, 4],
      ];
      for (final counts in lengths) {
        final all = [
          for (final (i, n) in counts.indexed) ..._verses(105 + i, 1, n),
        ];
        for (var from = 0; from < counts.first; from++) {
          for (var end = from + 1; end <= all.length; end++) {
            final verses = all.sublist(from, end);
            for (final (each, times) in [(1, 1), (2, 1), (1, 3), (3, 2)]) {
              expect(
                _heard(verses, each, times),
                _expected(verses, each, times),
                reason: '$verses',
              );
            }
          }
        }
      }
    });

    test('one verse: only that verse, as many times as each verse', () {
      expect(_all(_verses(2, 5, 5)), ['2:5']);
      expect(_all(_verses(2, 5, 5), verseRepeat: 3, repeat: 10), [
        '2:5',
        '2:5',
        '2:5',
      ]);
    });

    test('until stopped: only the whole range at the end', () {
      final all = _all(_verses(2, 1, 3), verseRepeat: 0, repeat: 0, limit: 9);
      expect(all, [
        '2:1',
        '2:2',
        '2:1-2',
        '2:3',
        '2:1-3',
        '2:1-3',
        '2:1-3',
        '2:1-3',
        '2:1-3',
      ]);
    });

    test('across surahs a step plays in parts, one surah each', () {
      expect(_all([..._verses(113, 4, 5), ..._verses(114, 1, 2)], repeat: 2), [
        '113:4',
        '113:5', '113:4-5', '113:4-5', //
        '114:1', '113:4-5', '114:1', '113:4-5', '114:1', //
        '114:2', '113:4-5', '114:1-2', '113:4-5', '114:1-2',
      ]);
    });

    test('steps are numbered to the last, and back', () {
      for (var n = 1; n <= 30; n++) {
        var c = CumulativeRepeat(_verses(2, 1, n));
        final steps = <int>[];
        for (CumulativeRepeat? s = c; s != null; s = s.nextStep) {
          steps.add(s.step);
          c = s;
        }
        expect(steps, [for (var i = 1; i <= 2 * n - 1; i++) i]);
        expect(c.steps, 2 * n - 1);
        expect(c.isLast, isTrue);
        final back = <int>[];
        for (CumulativeRepeat? s = c; s != null; s = s.previousStep) {
          back.add(s.step);
        }
        expect(back, steps.reversed);
      }
    });

    test('a verse chosen lands on a part that holds it', () {
      final verses = [
        ..._verses(112, 2, 4),
        ..._verses(113, 1, 5),
        ..._verses(114, 1, 3),
      ];
      for (
        CumulativeRepeat? s = CumulativeRepeat(verses);
        s != null;
        s = s.nextStep
      ) {
        for (final (i, v) in verses.indexed) {
          final h = s.holding(i);
          expect(h.surah, v.surah);
          expect(v.ayah, inInclusiveRange(h.from, h.to));
          expect(h.finished, isFalse);
          // Learned already: the stage does not go back.
          expect(h.stage, i > s.stage ? i : s.stage);
        }
      }
    });
  });

  group('playing', () {
    late ProviderContainer c;
    late player.FakeAudio audio;
    late RecitationController ctrl;
    RecitationState s() => c.read(recitationProvider);
    (int, int, int) part() => (s().surah, s().rangeFrom!, s().rangeTo!);

    Future<void> start({
      int surah = 2,
      int from = 1,
      int? toSurah,
      required int to,
      int verseRepeat = 1,
      int repeat = 1,
      Duration silence = Duration.zero,
      Map<String, Object> prefs = const {'settings.versePause': 0},
    }) async {
      (c, audio) = await player.recitation(prefs: prefs);
      ctrl = c.read(recitationProvider.notifier);
      await ctrl.playCumulative(
        from: (surah: surah, ayah: from),
        to: (surah: toSurah ?? surah, ayah: to),
        verseRepeat: verseRepeat,
        repeat: repeat,
        silence: silence,
      );
    }

    /// Plays to the end of the part (verses of 10 s each).
    Future<List<VerseRef>> toEnd(WidgetTester tester) async {
      final heard = <VerseRef>[];
      final last = s().rangeTo!;
      final surah = s().surah;
      for (var a = s().ayah!; a <= last; a++) {
        audio.at((a - 1) * 10000 + 5000);
        expect(s().ayah, a, reason: 'the verse recited is followed');
        expect(s().surah, surah);
        heard.add((surah: surah, ayah: a));
      }
      audio.at(last * 10000 - 30);
      await tester.pumpAndSettle();
      return heard;
    }

    /// Plays all of it; the verses in the order they were recited.
    Future<List<VerseRef>> playAll(WidgetTester tester) async {
      final heard = <VerseRef>[];
      for (var i = 0; i < 500 && !s().cumulative!.finished; i++) {
        expect(audio.playing, isTrue);
        heard.addAll(await toEnd(tester));
      }
      return heard;
    }

    testWidgets('the player recites the pattern, verse by verse', (
      tester,
    ) async {
      for (final (from, to, each, all) in [
        (1, 5, 1, 1),
        (1, 1, 3, 2),
        (2, 4, 2, 3),
        (3, 5, 3, 1),
        (4, 5, 1, 5),
      ]) {
        await start(from: from, to: to, verseRepeat: each, repeat: all);
        expect(
          await playAll(tester),
          _expected(_verses(2, from, to), each, all),
        );
        expect(audio.playing, isFalse);
        expect(audio.loads, hasLength(1), reason: 'one surah, one file');
      }
    });

    testWidgets('and across surahs', (tester) async {
      await start(surah: 112, from: 4, toSurah: 114, to: 2, repeat: 2);
      final verses = [
        ..._verses(112, 4, 5),
        ..._verses(113, 1, 5),
        ..._verses(114, 1, 2),
      ];
      expect(await playAll(tester), _expected(verses, 1, 2));
      expect(audio.playing, isFalse);
      expect(player.keepAlive.open, 0);
    });

    testWidgets('verses are added one at a time, and it stops at the end', (
      tester,
    ) async {
      await start(from: 2, to: 4);
      expect(part(), (2, 2, 2));
      expect(audio.loads.single.$2, const Duration(milliseconds: 10000));
      for (final (from, to) in [(3, 3), (2, 3), (4, 4), (2, 4)]) {
        await toEnd(tester);
        expect(part(), (2, from, to));
        expect(s().ayah, from);
        expect(audio.seeks.last, Duration(milliseconds: (from - 1) * 10000));
        expect(audio.playing, isTrue);
      }
      final seeks = audio.seeks.length;
      await toEnd(tester);
      expect(s().cumulative!.finished, isTrue);
      expect(audio.playing, isFalse);
      expect(s().playing, isFalse);
      // Nothing after it: not the next verse, nor again.
      audio.at(40100);
      await tester.pump(const Duration(minutes: 1));
      expect(audio.seeks.length, seeks);
      expect(audio.playing, isFalse);
      // Play starts the whole of it again.
      await ctrl.toggle();
      expect(part(), (2, 2, 2));
      expect(audio.playing, isTrue);
      expect(s().cumulative!.finished, isFalse);
    });

    testWidgets('until stopped: the whole range goes on until stop', (
      tester,
    ) async {
      await start(to: 2, repeat: 0);
      await toEnd(tester);
      await toEnd(tester);
      for (var i = 0; i < 12; i++) {
        expect((part(), s().cumulative!.pass), ((2, 1, 2), i));
        await toEnd(tester);
      }
      expect(audio.playing, isTrue);
      await ctrl.stop();
      expect(audio.playing, isFalse);
      expect(s().active, isFalse);
    });

    testWidgets('the last verse of the file ends by the file ending', (
      tester,
    ) async {
      await start(from: 4, to: 5);
      await toEnd(tester);
      expect(part(), (2, 5, 5));
      audio.at(45000);
      audio.complete();
      await tester.pump();
      expect(part(), (2, 4, 5));
      expect(audio.playing, isTrue);
      expect(audio.loads, hasLength(1));
      audio.at(45000);
      // Both the last position and the end of the file: one end.
      audio.at(49980);
      audio.complete();
      await tester.pump();
      expect(s().cumulative!.finished, isTrue);
      expect(audio.playing, isFalse);
      expect(s().surah, 2, reason: 'the next surah does not follow');
    });

    testWidgets('across two surahs, each step loads the file it needs', (
      tester,
    ) async {
      await start(surah: 113, from: 5, toSurah: 114, to: 1);
      expect(part(), (113, 5, 5));
      await toEnd(tester);
      expect(part(), (114, 1, 1));
      expect(audio.loads, hasLength(2));
      expect(audio.playing, isTrue);
      await toEnd(tester);
      expect(part(), (113, 5, 5));
      expect(s().cumulative!.solo, isFalse);
      expect(audio.loads.last.$2, const Duration(milliseconds: 40000));
      await toEnd(tester);
      expect(part(), (114, 1, 1));
      await toEnd(tester);
      expect(s().cumulative!.finished, isTrue);
      expect(audio.playing, isFalse);
      // The app was kept running through each gap.
      expect(player.keepAlive.begun, 3);
      expect(player.keepAlive.open, 0);
      // Again from the first surah's file.
      await ctrl.toggle();
      await tester.pumpAndSettle();
      expect(part(), (113, 5, 5));
      expect(audio.playing, isTrue);
    });

    testWidgets('the silence is kept between steps, and a pause holds it', (
      tester,
    ) async {
      await start(to: 2, silence: const Duration(seconds: 3));
      audio.at(9970);
      await tester.pump();
      expect(audio.playing, isFalse);
      expect(s().playing, isTrue, reason: 'the silence counts as playing');
      expect(player.keepAlive.open, 1);
      await tester.pump(const Duration(seconds: 3));
      expect(audio.playing, isTrue);
      expect(part(), (2, 2, 2));
      audio.at(19970);
      await tester.pump();
      await ctrl.toggle();
      // A last position of the paused player does not skip a step.
      audio.at(19980);
      await tester.pump(const Duration(seconds: 10));
      expect(audio.playing, isFalse);
      expect(part(), (2, 1, 2));
      await ctrl.toggle();
      expect(audio.playing, isTrue);
      expect(s().ayah, 1);
      expect(audio.seeks.last, Duration.zero);
    });

    testWidgets('a pause while the next surah waits loads it when played', (
      tester,
    ) async {
      await start(
        surah: 113,
        from: 5,
        toSurah: 114,
        to: 1,
        silence: const Duration(seconds: 2),
      );
      audio.at(49970);
      await tester.pump();
      await ctrl.toggle();
      audio.at(49990);
      await tester.pump(const Duration(seconds: 5));
      expect(audio.loads, hasLength(1));
      expect(s().playing, isFalse);
      await ctrl.toggle();
      await tester.pumpAndSettle();
      expect(part(), (114, 1, 1));
      expect(audio.playing, isTrue);
    });

    testWidgets('paused by a call, and back: the same verse, the same step', (
      tester,
    ) async {
      await start(to: 3, repeat: 2);
      await toEnd(tester);
      await toEnd(tester);
      audio.at(4000);
      // The system pauses the player itself.
      await audio.pause();
      await tester.pump();
      expect(s().playing, isFalse);
      final before = (part(), s().ayah, s().cumulative!.pass);
      final seeks = audio.seeks.length;
      await tester.pump(const Duration(minutes: 5));
      expect((part(), s().ayah, s().cumulative!.pass), before);
      // And plays it again when the call ends (or the reader does).
      await audio.play();
      await tester.pump();
      expect(s().playing, isTrue);
      expect(audio.seeks, hasLength(seeks), reason: 'from where it was');
      await toEnd(tester);
      expect((part(), s().cumulative!.pass), ((2, 1, 2), 1));
      await audio.pause();
      await tester.pump();
      await ctrl.toggle();
      expect(audio.playing, isTrue);
      expect(audio.seeks, hasLength(seeks + 1));
    });

    testWidgets('a call during the silence: the step that waits is held, '
        'and plays when the reader resumes', (tester) async {
      for (final (toSurah, to, waits) in [
        (113, 5, (113, 5, 5)),
        (114, 1, (114, 1, 1)),
      ]) {
        await start(
          surah: 113,
          from: toSurah == 113 ? 4 : 5,
          toSurah: toSurah,
          to: to,
          silence: const Duration(seconds: 3),
        );
        audio.at(toSurah == 113 ? 39970 : 49970);
        await tester.pump();
        audio.refuses = true;
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();
        expect(audio.playing, isFalse);
        expect(s().playing, isFalse, reason: 'shown as paused');
        expect(part(), waits);
        expect(player.keepAlive.open, 0);
        await tester.pump(const Duration(minutes: 3));
        expect(part(), waits);
        audio.refuses = false;
        await ctrl.toggle();
        await tester.pumpAndSettle();
        expect(audio.playing, isTrue);
        expect(s().playing, isTrue);
        expect(part(), waits);
        await toEnd(tester);
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();
        expect(s().cumulative!.step, 3);
        expect(audio.playing, isTrue);
        await ctrl.stop();
      }
    });

    testWidgets('paused by the reader inside a step: it goes on from there', (
      tester,
    ) async {
      await start(to: 3);
      await toEnd(tester);
      await toEnd(tester);
      audio.at(14000);
      await ctrl.toggle();
      await tester.pump();
      expect(audio.playing, isFalse);
      final seeks = audio.seeks.length;
      await ctrl.toggle();
      await tester.pump();
      expect(audio.playing, isTrue);
      expect(audio.seeks, hasLength(seeks));
      expect((part(), s().ayah), ((2, 1, 2), 2));
      await toEnd(tester);
      expect(part(), (2, 3, 3));
    });

    testWidgets('giving the pattern up while the next surah waits', (
      tester,
    ) async {
      await start(
        surah: 113,
        from: 5,
        toSurah: 114,
        to: 1,
        silence: const Duration(seconds: 2),
      );
      audio.at(49970);
      await tester.pump();
      ctrl.clearRange();
      await tester.pump(const Duration(seconds: 2));
      expect(s().cumulative, isNull);
      expect(s().surah, 113);
      expect(audio.playing, isTrue);
    });

    testWidgets('next and previous', (tester) async {
      await start(to: 3);
      Future<void> next() async {
        await ctrl.step(1);
        await tester.pumpAndSettle();
      }

      Future<void> previous() async {
        await ctrl.step(-1);
        await tester.pumpAndSettle();
      }

      // From the start, back stays at the start.
      await previous();
      expect((part(), s().ayah), ((2, 1, 1), 1));
      await next();
      expect((part(), s().ayah), ((2, 2, 2), 2));
      await next();
      expect((part(), s().ayah), ((2, 1, 2), 1));
      // Inside a step, by verse.
      await next();
      expect((part(), s().ayah), ((2, 1, 2), 2));
      await previous();
      expect((part(), s().ayah), ((2, 1, 2), 1));
      await previous();
      expect((part(), s().ayah), ((2, 2, 2), 2));
      for (var i = 0; i < 6; i++) {
        await next();
      }
      expect((part(), s().ayah), ((2, 1, 3), 3));
      // The end: nothing further.
      await next();
      expect((part(), s().ayah), ((2, 1, 3), 3));
      expect(audio.playing, isTrue);
      await toEnd(tester);
      expect(s().cumulative!.finished, isTrue);
      // Back from the end: into the last step, still stopped.
      await previous();
      expect((part(), s().ayah), ((2, 1, 3), 2));
      expect(s().cumulative!.finished, isFalse);
      expect(audio.playing, isFalse);
    });

    testWidgets('next and previous over the end of a surah', (tester) async {
      await start(surah: 113, from: 5, toSurah: 114, to: 1);
      Future<void> move(int d) async {
        await ctrl.step(d);
        await tester.pumpAndSettle();
      }

      await move(1);
      expect((part(), s().ayah), ((114, 1, 1), 1));
      await move(1);
      expect((part(), s().cumulative!.step), ((113, 5, 5), 3));
      await move(1);
      expect((part(), s().cumulative!.step), ((114, 1, 1), 3));
      await move(-1);
      expect((part(), s().cumulative!.step), ((113, 5, 5), 3));
      await move(-1);
      expect((part(), s().cumulative!.step), ((114, 1, 1), 2));
      await move(-1);
      expect((part(), s().cumulative!.step), ((113, 5, 5), 1));
      expect(audio.playing, isTrue);
    });

    testWidgets('next leaves the repetitions left; in the silence it starts '
        'what waits', (tester) async {
      await start(
        to: 2,
        verseRepeat: 5,
        repeat: 5,
        silence: const Duration(seconds: 3),
      );
      await ctrl.step(1);
      expect(part(), (2, 2, 2));
      audio.at(19970);
      await tester.pump();
      expect(s().cumulative!.pass, 1);
      await ctrl.step(1);
      expect(audio.playing, isTrue);
      expect((part(), s().cumulative!.pass), ((2, 2, 2), 1));
      await tester.pump(const Duration(seconds: 3));
      expect((part(), s().cumulative!.pass), ((2, 2, 2), 1));
      await ctrl.step(1);
      expect(part(), (2, 1, 2));
      // In the silence before a step, back plays the one just heard.
      audio.at(9000);
      audio.at(19970);
      await tester.pump();
      expect(s().cumulative!.pass, 1);
      await ctrl.step(-1);
      expect((part(), s().ayah), ((2, 1, 2), 1));
      expect(audio.playing, isTrue);
      await tester.pump(const Duration(seconds: 3));
      expect(audio.playing, isTrue);
    });

    testWidgets('next while paused moves and stays paused', (tester) async {
      await start(to: 3);
      await tester.pump();
      await ctrl.toggle();
      await tester.pump();
      await ctrl.step(1);
      await tester.pump();
      expect(part(), (2, 2, 2));
      expect(audio.playing, isFalse);
      await ctrl.toggle();
      expect(audio.playing, isTrue);
      expect(part(), (2, 2, 2));
    });

    testWidgets('a tap on a verse of the range keeps the pattern; outside '
        'it, the recitation goes on from there', (tester) async {
      await start(to: 4);
      expect(await ctrl.jumpTo(2, 3), VerseJump.jumped);
      expect(part(), (2, 3, 3));
      expect(await ctrl.jumpTo(2, 2), VerseJump.jumped);
      expect((part(), s().ayah), ((2, 1, 3), 2));
      expect(await ctrl.jumpTo(2, 5), VerseJump.jumped);
      expect(s().cumulative, isNull);
      expect(s().rangeTo, isNull);
      expect(s().ayah, 5);
    });

    testWidgets('another speed changes nothing of the pattern', (tester) async {
      await start(to: 3);
      await toEnd(tester);
      ctrl.setSpeed(1.5);
      expect(audio.speed, 1.5);
      expect(part(), (2, 2, 2));
      expect(await playAll(tester), [
        ..._verses(2, 2, 2),
        ..._verses(2, 1, 2),
        ..._verses(2, 3, 3),
        ..._verses(2, 1, 3),
      ]);
    });

    testWidgets('another reciter goes on from the same step', (tester) async {
      await start(to: 3, repeat: 2);
      await ctrl.step(1);
      await ctrl.step(1);
      await ctrl.changeReciter(2);
      expect(s().reciterId, 2);
      expect((part(), s().ayah), ((2, 1, 2), 1));
      expect(s().cumulative!.step, 3);
      expect(s().repeat, 2);
      expect(audio.playing, isTrue);
      // His verses are of 12 s.
      audio.at(23970);
      await tester.pump();
      expect((part(), s().cumulative!.pass), ((2, 1, 2), 1));
    });

    testWidgets('a reciter with no verse timing: the pattern is left, and '
        'nothing breaks', (tester) async {
      await start(to: 3);
      await ctrl.changeReciter(3);
      expect(s().reciterId, 3);
      expect(s().timed, isFalse);
      expect(s().cumulative, isNull);
      expect(s().rangeTo, isNull);
      expect(audio.playing, isTrue);
    });

    testWidgets('the counts changed on the way are followed', (tester) async {
      await start(to: 2, verseRepeat: 1, repeat: 1);
      ctrl.setVerseRepeat(3);
      ctrl.setRepeat(2);
      expect(await playAll(tester), _expected(_verses(2, 1, 2), 3, 2));
    });

    testWidgets('with shorter pauses each step starts near its speech', (
      tester,
    ) async {
      await start(from: 2, to: 3, prefs: const {});
      final keep = c.read(settingsProvider).versePause;
      expect(keep, greaterThan(0));
      audio.at(17000 + keep - 30);
      await tester.pump();
      expect(part(), (2, 3, 3));
      expect(audio.seeks.last, Duration(milliseconds: 21000 - keep ~/ 2));
    });

    testWidgets('a range given backwards is read forwards', (tester) async {
      await start(surah: 114, from: 2, toSurah: 113, to: 4);
      expect(s().cumulative!.verses, [
        ..._verses(113, 4, 5),
        ..._verses(114, 1, 2),
      ]);
    });

    testWidgets('stop clears it; the choices are kept, and the usual way of '
        'playing is as it was', (tester) async {
      await start(to: 3, verseRepeat: 3, repeat: 5);
      await ctrl.stop();
      expect(s().cumulative, isNull);
      expect(s().active, isFalse);
      final saved = c.read(settingsProvider);
      expect(
        (saved.repeatCumulative, saved.verseRepeat, saved.repeat),
        (true, 3, 5),
      );
      await ctrl.play(2, from: 2, to: 3);
      expect(s().cumulative, isNull);
      expect(s().repeatsVerseInRange, isTrue);
      expect(audio.processingState, ProcessingState.ready);
    });
  });

  // The recitations the app ships, with their own timings: the verses are
  // those of the reciter's riwaya, and al-Baqara ends where it counts.
  group('real recitations', () {
    late ContentDatabase content;
    late MushafRepository repo;
    setUpAll(() {
      content = ContentDatabase(
        NativeDatabase(
          File('assets/db/content.db'),
          setup: (raw) => raw.execute('PRAGMA query_only = ON'),
        ),
      );
      repo = MushafRepository(content);
    });
    tearDownAll(() => content.close());

    for (final (edition, last) in [
      (MushafEdition.madina1441, 286),
      (MushafEdition.madina1405, 286),
      (MushafEdition.shamarly, 286),
      (MushafEdition.warsh, 285),
      (MushafEdition.qalun, 285),
      (MushafEdition.douri, 285),
      (MushafEdition.shubah, 286),
    ]) {
      test('${edition.name}: from al-Baqara $last into Al Imran, by its own '
          'numbers', () async {
        final (c, audio) = await player.recitation(
          prefs: {'settings.versePause': 0, 'settings.edition': edition.name},
          repo: repo,
          installed: MushafEdition.values.toSet(),
        );
        expect(c.read(editionProvider), edition);
        RecitationState s() => c.read(recitationProvider);
        final ctrl = c.read(recitationProvider.notifier);
        await ctrl.playCumulative(
          from: (surah: 2, ayah: last - 1),
          to: (surah: 3, ayah: 2),
          verseRepeat: 2,
          repeat: 1,
          silence: Duration.zero,
        );
        expect(s().reciterId, isNotNull);
        final riwaya = (await c.read(currentReciterProvider.future))!.riwaya;
        expect(riwaya, edition.riwaya.name);
        final verses = [..._verses(2, last - 1, last), ..._verses(3, 1, 2)];
        expect(s().cumulative!.verses, verses);
        final heard = <VerseRef>[];
        for (var i = 0; i < 100 && !s().cumulative!.finished; i++) {
          final surah = s().surah;
          final times = {
            for (final t in await repo.timings(s().reciterId!, surah))
              t.ayah: t,
          };
          final to = s().rangeTo!;
          for (var a = s().ayah!; a <= to; a++) {
            audio.at((times[a]!.startMs + times[a]!.endMs) ~/ 2);
            expect((s().surah, s().ayah), (surah, a));
            heard.add((surah: surah, ayah: a));
          }
          audio.at(times[to]!.endMs - 30);
          final loads = audio.loads.length;
          for (var j = 0; j < 50; j++) {
            await Future<void>.delayed(const Duration(milliseconds: 2));
            if (s().cumulative!.finished) break;
            final now = s().cumulative!;
            if (now.surah == s().surah && audio.playing && !s().loading) {
              if (now.surah == surah || audio.loads.length > loads) break;
            }
          }
        }
        expect(heard, _expected(verses, 2, 1));
        expect(audio.playing, isFalse);
      });
    }
  });

  group('the sheet', () {
    Future<ProviderContainer> pumpSheet(
      WidgetTester tester, {
      double textScale = 1,
      Map<String, Object> prefs = const {'settings.versePause': 0},
    }) async {
      tester.view
        ..physicalSize = const Size(360, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final (c, _) = await player.recitation(prefs: prefs);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: MaterialApp(
            locale: const Locale('ar'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            ),
            home: const Scaffold(
              body: AyahRepeatSheet(surah: 2, from: 2, to: 3, reciterId: 1),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return c;
    }

    testWidgets('«تراكمي», to a later surah', (tester) async {
      final c = await pumpSheet(tester);
      expect(find.text('إلى سورة'), findsNothing);
      await tester.tap(find.text('تراكمي'));
      await tester.pumpAndSettle();
      expect(find.text('إلى سورة'), findsOneWidget);
      await tester.ensureVisible(find.text('سورة 2'));
      await tester.tap(find.text('سورة 2'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('سورة 3').last);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byIcon(Icons.repeat));
      await tester.tap(find.byIcon(Icons.repeat));
      await tester.pumpAndSettle();
      final r = c.read(recitationProvider).cumulative!;
      expect(r.verses.first, (surah: 2, ayah: 2));
      expect(r.verses.last, (surah: 3, ayah: 5));
      expect(r.verses, hasLength(9));
    });

    testWidgets('no overflow and full targets at 200% text', (tester) async {
      await pumpSheet(
        tester,
        textScale: 2,
        prefs: const {'settings.repeatCumulative': true, 'settings.repeat': 0},
      );
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    });
  });
}
