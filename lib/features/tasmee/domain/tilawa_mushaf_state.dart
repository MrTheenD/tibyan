import 'alignment_engine.dart';
import 'expected_words.dart';
import 'follow_window.dart';
import 'recitation_engine.dart';

/// Pure, unit-testable Mushaf word-state reducer driven by [RecitationEngineEvent]s.
///
/// Maps 1-based `(surah, ayah, word)` events from Tilawa onto Tibyan's
/// [ExpectedWord] list for both Memorization (hide-and-reveal) and Follow-Along
/// modes, differentiating:
/// - Revealed / correct words
/// - Memorization errors (red) — including early `due: true` omissions
/// - Pronunciation / Tajweed errors (amber/orange) with tap-to-inspect metadata
/// - Self-corrected slips (subtle resolved state)
/// - Peek Next Word / Peek Ayah hints
class TilawaMushafState {
  TilawaMushafState(this.words, {this.hideVerses = true}) {
    for (final w in words) {
      _indexByRef[(surah: w.surah, ayah: w.ayah, word: w.word)] = w.index;
    }
  }

  final List<ExpectedWord> words;
  final bool hideVerses;

  final Map<RecitationWordRef, int> _indexByRef = {};
  final Map<int, WordStatus> _statuses = {};
  final Map<String, RecitationMistake> _mistakesById = {};
  final Map<int, RecitationMistake> _pronunciationByWord = {};
  final Set<int> _dueOmissions = {};
  final Set<int> _selfCorrected = {};
  final Set<int> _hinted = {};

  int _cursor = 0;

  int get cursor => _cursor;
  Set<int> get hinted => Set.unmodifiable(_hinted);
  Set<int> get dueOmissions => Set.unmodifiable(_dueOmissions);
  Set<int> get selfCorrected => Set.unmodifiable(_selfCorrected);
  Map<int, RecitationMistake> get pronunciationMistakes =>
      Map.unmodifiable(_pronunciationByWord);
  List<RecitationMistake> get allMistakes =>
      List.unmodifiable(_mistakesById.values);

  int? indexOf(RecitationWordRef ref) => _indexByRef[ref];

  WordStatus statusOf(int index) {
    final s = _statuses[index];
    if (s != null) return s;
    return hideVerses ? WordStatus.hidden : WordStatus.correct;
  }

  /// Applies a [RecitationEngineEvent] and returns `true` if UI state changed.
  bool apply(RecitationEngineEvent event) {
    switch (event) {
      case RecitationPositionEvent(:final word, :final withdrawn):
        final idx = _indexByRef[word];
        // Memorization only follows the next two words (see
        // follow_window.dart): a position further ahead — whole ayahs
        // skipped — reveals nothing and does not move the cursor, and
        // its withdrawn list must not touch far words either.
        // Follow-along (hideVerses == false) is free recitation and is
        // deliberately not gated.
        if (hideVerses &&
            idx != null &&
            isBeyondFollowWindow(cursor: _cursor, index: idx)) {
          return false;
        }
        var changed = false;
        for (final w in withdrawn) {
          final wIdx = _indexByRef[w];
          if (wIdx != null &&
              !(hideVerses &&
                  isBeyondFollowWindow(cursor: _cursor, index: wIdx)) &&
              _statuses[wIdx] == WordStatus.correct) {
            _statuses.remove(wIdx);
            changed = true;
          }
        }
        if (idx != null) {
          // Reveal every unjudged word up through the observed position.
          // In memorization the gate above bounds this to the cursor
          // word and the one after it.
          for (var i = 0; i <= idx; i++) {
            if (_statuses[i] == null || _statuses[i] == WordStatus.hidden) {
              _statuses[i] = WordStatus.correct;
              changed = true;
            }
          }
          var nextCursor = (idx + 1).clamp(0, words.length);
          // A report behind the cursor never rewinds memorization;
          // follow-along keeps following the reader wherever they go.
          if (hideVerses && nextCursor < _cursor) nextCursor = _cursor;
          if (nextCursor != _cursor) {
            _cursor = nextCursor;
            changed = true;
          }
        }
        return changed;

      case RecitationMistakeEvent(:final mistake):
        final idx = _indexByRef[mistake.location];
        // A mistake beyond the follow window belongs to a passage the
        // reader jumped to without reciting what is in between: it is
        // ignored entirely, not stored. A mistake already accepted
        // in-window still resolves/uncertains normally even after the
        // cursor has moved past it.
        if (hideVerses &&
            idx != null &&
            !_mistakesById.containsKey(mistake.id)) {
          if (isBeyondFollowWindow(cursor: _cursor, index: idx)) {
            return false;
          }
          // If the cursor word is already flagged with an unresolved error,
          // do not let cascading omission/mistake events unpeek the words
          // ahead of it.
          if (mistake.category == RecitationErrorCategory.memorization &&
              _cursor < words.length &&
              statusOf(_cursor).isError &&
              idx > _cursor) {
            return false;
          }
        }
        _mistakesById[mistake.id] = mistake;
        if (idx == null) return true;

        if (mistake.state == RecitationMistakeState.uncertain) {
          _dueOmissions.remove(idx);
          if (_pronunciationByWord[idx]?.id == mistake.id) {
            _pronunciationByWord.remove(idx);
          }
          if (_statuses[idx] == WordStatus.wrong ||
              _statuses[idx] == WordStatus.skipped) {
            _statuses[idx] = WordStatus.correct;
          }
          return true;
        }

        if (mistake.state == RecitationMistakeState.resolved) {
          _dueOmissions.remove(idx);
          _selfCorrected.add(idx);
          if (_pronunciationByWord[idx]?.id == mistake.id) {
            _pronunciationByWord.remove(idx);
          }
          _statuses[idx] = WordStatus.correctedAfterError;
          return true;
        }

        if (!mistake.isVisible) {
          return false;
        }

        if (mistake.category == RecitationErrorCategory.pronunciation) {
          _pronunciationByWord[idx] = mistake;
          if (_statuses[idx] == null || _statuses[idx] == WordStatus.hidden) {
            _statuses[idx] = WordStatus.correct;
          }
        } else {
          final isOmission =
              mistake.errorClass == 'omitted_word' ||
              mistake.errorClass == 'skipped_passage';
          if (isOmission) {
            _statuses[idx] = WordStatus.skipped;
            if (mistake.due &&
                mistake.state == RecitationMistakeState.suspected) {
              _dueOmissions.add(idx);
            } else {
              _dueOmissions.remove(idx);
            }
          } else {
            _statuses[idx] = WordStatus.wrong;
          }
        }
        return true;

      case RecitationRtfEvent _:
        return false;
    }
  }

  /// Reveals the next unrevealed word as a hint.
  int? peekNextWord() {
    var i = _cursor;
    while (i < words.length &&
        (_hinted.contains(i) ||
            (_statuses[i] != null && _statuses[i] != WordStatus.hidden))) {
      i++;
    }
    if (i >= words.length) return null;
    _hinted.add(i);
    return i;
  }

  /// Reveals all remaining words of the current ayah as a hint.
  List<int> peekCurrentAyah() {
    if (words.isEmpty) return const [];
    final clamped = _cursor.clamp(0, words.length - 1);
    final verseId = words[clamped].verseId;
    final revealed = <int>[];
    for (final w in words) {
      if (w.verseId == verseId &&
          !_hinted.contains(w.index) &&
          (_statuses[w.index] == null ||
              _statuses[w.index] == WordStatus.hidden)) {
        _hinted.add(w.index);
        revealed.add(w.index);
      }
    }
    return revealed;
  }

  int get memorizationMistakeCount => _mistakesById.values
      .where(
        (m) =>
            m.category == RecitationErrorCategory.memorization &&
            m.state == RecitationMistakeState.confirmed,
      )
      .length;

  int get tajweedMistakeCount => _mistakesById.values
      .where(
        (m) =>
            m.category == RecitationErrorCategory.pronunciation &&
            m.state == RecitationMistakeState.confirmed,
      )
      .length;
}
