import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/features/tasmee/data/tasmee_backend.dart';
import 'package:tibyan/features/tasmee/data/tasmee_feedback.dart';
import 'package:tibyan/features/tasmee/domain/alignment_engine.dart';
import 'package:tibyan/features/tasmee/domain/expected_words.dart';
import 'package:tibyan/features/tasmee/domain/follow_window.dart';
import 'package:tibyan/features/tasmee/domain/recitation_engine.dart';
import 'package:tibyan/features/tasmee/domain/recitation_range.dart';
import 'package:tibyan/features/tasmee/domain/tasmee_session_request.dart';
import 'package:tibyan/features/tasmee/domain/tilawa_mushaf_state.dart';
import 'package:tibyan/features/tasmee/domain/transcript_stabilizer.dart';
import 'package:tibyan/features/tasmee/domain/word_match.dart';
import 'package:tibyan/features/tasmee/presentation/tasmee_session_controller.dart';

/// Three ayahs of four distinct words each, built in memory (no
/// content.db): indices 0-3, 4-7, 8-11.
List<ExpectedWord> _words() {
  const keys = [
    'كتاب', 'قلم', 'باب', 'نور', //
    'شمس', 'قمر', 'بحر', 'جبل', //
    'نهر', 'ريح', 'مطر', 'ثلج',
  ];
  return [
    for (var i = 0; i < keys.length; i++)
      ExpectedWord(
        index: i,
        verseId: i ~/ 4 + 1,
        surah: 2,
        ayah: i ~/ 4 + 1,
        word: i % 4 + 1,
        page: 1,
        display: keys[i],
        matching: keys[i],
        isLastInVerse: i % 4 == 3,
      ),
  ];
}

RecitationPositionEvent _position(int index, {List<int> withdrawn = const []}) {
  final w = _words()[index];
  return RecitationPositionEvent(
    word: (surah: w.surah, ayah: w.ayah, word: w.word),
    elapsedAudioMs: 0,
    withdrawn: [
      for (final i in withdrawn)
        (
          surah: _words()[i].surah,
          ayah: _words()[i].ayah,
          word: _words()[i].word,
        ),
    ],
  );
}

RecitationMistakeEvent _mistake(
  String id,
  int index, {
  RecitationMistakeState state = RecitationMistakeState.confirmed,
  RecitationErrorCategory category = RecitationErrorCategory.memorization,
  String errorClass = 'wrong_word',
  bool due = false,
}) {
  final w = _words()[index];
  return RecitationMistakeEvent(
    RecitationMistake(
      id: id,
      location: (surah: w.surah, ayah: w.ayah, word: w.word),
      category: category,
      errorClass: errorClass,
      state: state,
      due: due,
      confidence: 0.9,
      elapsedAudioMs: 0,
    ),
  );
}

void main() {
  group('follow window gate', () {
    test('only the cursor word and the next are inside', () {
      expect(isWithinFollowWindow(cursor: 4, index: 3), isTrue);
      expect(isWithinFollowWindow(cursor: 4, index: 4), isTrue);
      expect(isWithinFollowWindow(cursor: 4, index: 5), isTrue);
      expect(isBeyondFollowWindow(cursor: 4, index: 6), isTrue);
      expect(isBeyondFollowWindow(cursor: 4, index: 11), isTrue);
    });
  });

  group('TilawaMushafState follow window', () {
    test('jumping two ayahs ahead reveals nothing, then in-window works', () {
      final state = TilawaMushafState(_words(), hideVerses: true);
      // Recite the third ayah first: position at index 8, then 10.
      expect(state.apply(_position(8)), isFalse);
      expect(state.apply(_position(10)), isFalse);
      expect(state.cursor, 0);
      for (var i = 0; i < 12; i++) {
        expect(state.statusOf(i), WordStatus.hidden, reason: 'word $i');
      }
      // Back at the cursor: normal reveal resumes.
      expect(state.apply(_position(0)), isTrue);
      expect(state.statusOf(0), WordStatus.correct);
      expect(state.cursor, 1);
      // One recogniser-dropped word is tolerated (index 2 == cursor + 1).
      expect(state.apply(_position(2)), isTrue);
      expect(state.statusOf(1), WordStatus.correct);
      expect(state.statusOf(2), WordStatus.correct);
      expect(state.cursor, 3);
      expect(state.statusOf(3), WordStatus.hidden);
    });

    test('a position behind the cursor does not rewind it', () {
      final state = TilawaMushafState(_words(), hideVerses: true);
      state.apply(_position(1));
      expect(state.cursor, 2);
      state.apply(_position(0));
      expect(state.cursor, 2);
    });

    test('far mistakes are ignored entirely; in-window ones apply', () {
      final state = TilawaMushafState(_words(), hideVerses: true);
      expect(state.apply(_mistake('far', 9)), isFalse);
      expect(state.allMistakes, isEmpty);
      expect(state.statusOf(9), WordStatus.hidden);
      // Pronunciation beyond the window is ignored too.
      expect(
        state.apply(
          _mistake(
            'far-tajweed',
            9,
            category: RecitationErrorCategory.pronunciation,
            errorClass: 'madd',
          ),
        ),
        isFalse,
      );
      expect(state.pronunciationMistakes, isEmpty);
      expect(state.statusOf(9), WordStatus.hidden);
      // The cursor word and the next word still take mistakes.
      state.apply(_position(0));
      expect(state.cursor, 1);
      expect(state.apply(_mistake('near', 2)), isTrue);
      expect(state.statusOf(2), WordStatus.wrong);
      expect(state.allMistakes.single.id, 'near');
      // And the accepted mistake still resolves after the cursor passes it.
      state.apply(_position(2));
      expect(state.cursor, 3);
      expect(state.statusOf(1), WordStatus.correct);
      expect(state.statusOf(2), WordStatus.wrong);
      expect(
        state.apply(
          _mistake('near', 2, state: RecitationMistakeState.resolved),
        ),
        isTrue,
      );
      expect(state.statusOf(2), WordStatus.correctedAfterError);
    });

    test('withdrawn far words are not touched', () {
      final state = TilawaMushafState(_words(), hideVerses: true);
      state.apply(_position(0));
      // A far position carrying withdrawn entries changes nothing.
      expect(state.apply(_position(9, withdrawn: [0, 9])), isFalse);
      expect(state.statusOf(0), WordStatus.correct);
      expect(state.cursor, 1);
    });

    test('follow-along is not gated', () {
      final state = TilawaMushafState(_words(), hideVerses: false);
      expect(state.apply(_position(9)), isTrue);
      expect(state.cursor, 10);
    });

    test('peek hints are unchanged', () {
      final state = TilawaMushafState(_words(), hideVerses: true);
      expect(state.peekNextWord(), 0);
      expect(state.peekCurrentAyah(), [1, 2, 3]);
    });
  });

  group('legacy alignment engine follow window', () {
    TasmeeEngine engine() => TasmeeEngine(
      _words(),
      options: const TasmeeEngineOptions(followWindow: tasmeeFollowWindow),
    );

    test('reciting from two ayahs ahead settles nothing', () {
      final e = engine();
      final events = e.addWords(['نهر ريح مطر ثلج']);
      expect(
        events.whereType<IgnoredWord>().map((w) => w.reason),
        everyElement(IgnoredReason.farAhead),
      );
      expect(events.whereType<WordSettled>(), isEmpty);
      expect(e.cursor, 0);
      expect(e.statuses, everyElement(WordStatus.hidden));
      expect(e.pending, 0);
      // Returning to the cursor works as normal.
      e.addWords(['كتاب قلم']);
      expect(e.statusOf(0), WordStatus.correct);
      expect(e.statusOf(1), WordStatus.correct);
      expect(e.cursor, 2);
    });

    test('a one-word skip still settles after confirmation', () {
      final e = engine();
      e.addWords(['قلم باب نور']);
      expect(e.statusOf(0), WordStatus.skipped);
      expect(e.statusOf(1), WordStatus.correct);
      expect(e.statusOf(2), WordStatus.correct);
      expect(e.statusOf(3), WordStatus.correct);
      expect(e.cursor, 4);
    });

    test('a wrong word then continuing still settles as wrong', () {
      final e = engine();
      e.addWords(['خطا قلم باب نور']);
      expect(e.statusOf(0), WordStatus.wrong);
      expect(e.statusOf(1), WordStatus.correct);
      expect(e.cursor, 4);
    });

    test('al-Fatiha basmala forgiveness survives the window', () {
      const keys = [
        'بسم',
        'الله',
        'الرحمن',
        'الرحيم',
        'الحمد',
        'لله',
        'رب',
        'العالمين',
      ];
      final words = [
        for (var i = 0; i < keys.length; i++)
          ExpectedWord(
            index: i,
            verseId: i < 4 ? 1 : 2,
            surah: 1,
            ayah: i < 4 ? 1 : 2,
            word: i % 4 + 1,
            page: 1,
            display: keys[i],
            matching: keys[i],
            isLastInVerse: i % 4 == 3,
          ),
      ];
      final e = TasmeeEngine(
        words,
        options: const TasmeeEngineOptions(followWindow: tasmeeFollowWindow),
      );
      // The recogniser did not write the basmala.
      e.addWords(['الحمد لله رب العالمين']);
      expect(e.statuses.take(4), everyElement(WordStatus.doubtful));
      expect(e.statusOf(4), WordStatus.correct);
      expect(e.cursor, 8);
    });

    test('the segment joiner releases a whole verse at once', () {
      // The joiner holds a segment's last word back only when it is not
      // a whole expected word. That word stands past the follow window,
      // so the similarity it checks must not be window-narrowed, or a
      // finished verse never completes (and a wrong word never
      // confirms) until the next segment arrives.
      final e = engine();
      final joiner = SegmentJoiner(
        similarity: e.expectedSimilarity,
        threshold: MatchStrictness.medium.threshold,
      );
      final out = joiner.add(['كتاب', 'قلم', 'باب', 'نور']);
      expect(out, ['كتاب', 'قلم', 'باب', 'نور']);
      expect(joiner.held, isNull);
      final events = e.addWords(out);
      expect(events.whereType<VerseCompleted>(), hasLength(1));
      expect(e.cursor, 4);

      final stopped = TasmeeEngine(
        _words(),
        options: const TasmeeEngineOptions(
          followWindow: tasmeeFollowWindow,
          onError: ErrorBehavior.stopToCorrect,
        ),
      );
      final joiner2 = SegmentJoiner(
        similarity: stopped.expectedSimilarity,
        threshold: MatchStrictness.medium.threshold,
      );
      stopped.addWords(joiner2.add(['كتاب', 'قلم', 'خطا', 'نور']));
      expect(stopped.statusOf(2), WordStatus.wrong);
      expect(stopped.waitingAt, 2);
    });

    test('without followWindow the old jump behaviour is kept', () {
      final e = TasmeeEngine(_words());
      e.addWords(['نهر ريح مطر ثلج']);
      e.finish();
      expect(e.cursor, greaterThan(8));
    });
  });

  group('live controller follow window', () {
    TasmeeSessionController controller(_SpyFeedback spy) =>
        TasmeeSessionController(
          request: TasmeeSessionRequest(
            range: const VerseRange(
              fromSurah: 2,
              fromAyah: 1,
              toSurah: 2,
              toAyah: 3,
            ),
            words: _words(),
            mode: TasmeeMode.continuous,
          ),
          backend: TasmeeBackend(),
          onError: ErrorBehavior.continueReading,
          strictness: MatchStrictness.medium,
          toastSeconds: 2,
          vibration: true,
          feedback: spy,
        );

    test('far position reveals nothing and alerts once per episode', () {
      final spy = _SpyFeedback();
      final ctrl = controller(spy);
      addTearDown(ctrl.dispose);

      // Skip two ayahs and recite the third.
      ctrl.handleTilawaEventForTest(_position(8), phase: TasmeePhase.listening);
      ctrl.handleTilawaEventForTest(_position(9));
      ctrl.handleTilawaEventForTest(_position(11));
      expect(ctrl.engine.cursor, 0);
      expect(ctrl.engine.statuses, everyElement(WordStatus.hidden));
      expect(spy.mistakeCalls, 1);

      // Far mistakes are not stored and do not alert again.
      ctrl.handleTilawaEventForTest(_mistake('far', 9));
      expect(ctrl.mistakesByWord, isEmpty);
      expect(ctrl.tilawaMistakes, isEmpty);
      expect(spy.mistakeCalls, 1);

      // Back inside the window: reveal resumes, episode resets.
      ctrl.handleTilawaEventForTest(_position(0));
      expect(ctrl.engine.statusOf(0), WordStatus.correct);
      expect(ctrl.engine.cursor, 1);

      // A new jump alerts again.
      ctrl.handleTilawaEventForTest(_position(9));
      expect(spy.mistakeCalls, 2);
      expect(ctrl.engine.cursor, 1);
      expect(ctrl.engine.statusOf(1), WordStatus.hidden);
    });

    test('position at cursor + 1 and in-window mistakes still apply', () {
      final spy = _SpyFeedback();
      final ctrl = controller(spy);
      addTearDown(ctrl.dispose);

      ctrl.handleTilawaEventForTest(_position(1), phase: TasmeePhase.listening);
      expect(ctrl.engine.statusOf(0), WordStatus.correct);
      expect(ctrl.engine.statusOf(1), WordStatus.correct);
      expect(ctrl.engine.cursor, 2);
      expect(spy.mistakeCalls, 0);

      ctrl.handleTilawaEventForTest(_mistake('near', 3));
      expect(ctrl.engine.statusOf(3), WordStatus.wrong);
      expect(ctrl.mistakesByWord[3]?.id, 'near');
      expect(spy.mistakeCalls, 1);
    });

    test(
      'skipping 3 ayahs persists on the same wrong word and does not unpeek ayahs in between',
      () {
        final spy = _SpyFeedback();
        final ctrl = controller(spy);
        addTearDown(ctrl.dispose);

        // Reader is at word 0 (ayah 1) and skips to ayah 3 (index 8).
        // Tilawa emits cascading omitted_word / skipped_passage / due mistakes
        // for the skipped ayahs in between, plus a far position event.
        ctrl.handleTilawaEventForTest(
          _mistake(
            'm0',
            0,
            errorClass: 'omitted_word',
            state: RecitationMistakeState.suspected,
            due: true,
          ),
          phase: TasmeePhase.listening,
        );
        for (var i = 1; i < 8; i++) {
          ctrl.handleTilawaEventForTest(
            _mistake('m$i', i, errorClass: 'omitted_word'),
          );
        }
        ctrl.handleTilawaEventForTest(_position(8));
        ctrl.handleTilawaEventForTest(_position(9));

        // Cursor persists on word 0; none of the words in between (1..11) unpeek.
        expect(ctrl.engine.cursor, 0);
        expect(ctrl.engine.statusOf(0), WordStatus.skipped);
        for (var i = 1; i < 12; i++) {
          expect(
            ctrl.engine.statusOf(i),
            WordStatus.hidden,
            reason: 'word $i must remain hidden',
          );
        }

        // Once the reader comes back and corrects word 0, unpeeking resumes.
        ctrl.handleTilawaEventForTest(
          _mistake(
            'm0',
            0,
            errorClass: 'omitted_word',
            state: RecitationMistakeState.resolved,
          ),
        );
        expect(ctrl.engine.statusOf(0), WordStatus.correctedAfterError);
        expect(ctrl.engine.cursor, 1);
        expect(ctrl.engine.statusOf(1), WordStatus.hidden);

        ctrl.handleTilawaEventForTest(_position(1));
        expect(ctrl.engine.statusOf(1), WordStatus.correct);
        expect(ctrl.engine.cursor, 2);
      },
    );
  });
}

class _SpyFeedback extends TasmeeFeedback {
  int mistakeCalls = 0;

  @override
  Future<void> warmUp() async {}

  @override
  Future<void> onWordMistake({required bool vibrate}) async {
    mistakeCalls++;
  }

  @override
  Future<void> dispose() async {}
}
