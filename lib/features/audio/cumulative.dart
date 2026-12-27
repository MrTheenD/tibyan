import 'package:flutter/foundation.dart';

/// A verse as the recitation numbers it: its own riwaya's count.
typedef VerseRef = ({int surah, int ayah});

/// Where «تراكمي» has got to: a range of verses memorized by adding one
/// verse at a time. The first verse; the second alone, then the first and
/// second; the third alone, then the first to the third; and so on to the
/// end of the range, where it stops.
///
/// A step is a verse alone ([solo]) or the verses gathered so far. A step
/// plays a number of times ([pass]): a verse alone as many times as «each
/// verse» is set to, the verses gathered as many as the range is. A step
/// that crosses into another surah plays in parts, one surah file each.
@immutable
class CumulativeRepeat {
  const CumulativeRepeat._(
    this.verses, {
    required this.stage,
    required this.solo,
    required this.pass,
    required this.start,
    this.finished = false,
  });

  /// Before the first step. [verses] are in the order they are recited.
  const CumulativeRepeat(List<VerseRef> verses)
    : this._(verses, stage: 0, solo: true, pass: 0, start: 0);

  final List<VerseRef> verses;

  /// The newest verse, an index into [verses].
  final int stage;

  /// The newest verse alone, not yet with those before it.
  final bool solo;

  /// Times this step has already played.
  final int pass;

  /// The first verse of the part playing, an index into [verses].
  final int start;

  /// Every step has played.
  final bool finished;

  int get stepStart => solo ? stage : 0;

  /// The step now, from 1, and how many there are.
  int get step => stage == 0
      ? 1
      : solo
      ? 2 * stage
      : 2 * stage + 1;
  int get steps => 2 * verses.length - 1;

  /// The last step: the whole range (or its only verse).
  bool get isLast =>
      stage == verses.length - 1 && (!solo || verses.length == 1);

  int get surah => verses[start].surah;

  /// The part playing: verses [from]..[to] of [surah].
  int get from => verses[start].ayah;
  int get to => verses[_end].ayah;

  int get _end {
    var i = start;
    while (i < stage && verses[i + 1].surah == surah) {
      i++;
    }
    return i;
  }

  /// This part ends inside the step: the next surah's part follows it.
  bool get _carriesOn => _end < stage;

  /// Times this step plays; 0 is until stopped, which only the last step
  /// may be: the ones before it lead on to it.
  int times({required int verseRepeat, required int repeat}) {
    final n = solo ? verseRepeat : repeat;
    return n > 0 ? n : (isLast && !solo ? 0 : 1);
  }

  /// The last time the last step plays.
  bool lastPass({required int verseRepeat, required int repeat}) {
    final n = times(verseRepeat: verseRepeat, repeat: repeat);
    return isLast && n != 0 && pass >= n - 1;
  }

  /// What follows this part: the same step's next surah, the step again,
  /// or the next step; [finished] after the last.
  CumulativeRepeat next({required int verseRepeat, required int repeat}) {
    if (finished) return this;
    if (_carriesOn) return _at(start: _end + 1);
    final n = times(verseRepeat: verseRepeat, repeat: repeat);
    if (n == 0 || pass + 1 < n) return _at(start: stepStart, pass: pass + 1);
    return nextStep ?? _at(start: start, finished: true);
  }

  /// Whether what follows this part is the same step going on into the
  /// next surah, with no pause between.
  bool get continues => _carriesOn;

  /// The step after this one; null after the last.
  CumulativeRepeat? get nextStep => isLast
      ? null
      : solo && stage > 0
      ? _step(stage, solo: false)
      : _step(stage + 1, solo: true);

  /// The step before this one; null before the first.
  CumulativeRepeat? get previousStep => stage == 0
      ? null
      : !solo
      ? _step(stage, solo: true)
      : _step(stage - 1, solo: stage == 1);

  CumulativeRepeat get first => _step(0, solo: true);

  /// The place of a verse in the range; -1 when it is not in it.
  int indexOf(int surah, int ayah) =>
      verses.indexOf((surah: surah, ayah: ayah));

  /// The part holding verse [index] of [verses]: in this step when it is
  /// one of its verses, the step gathering them when it was learned
  /// before, and its own step when it is still to come.
  CumulativeRepeat holding(int index) {
    final step = index > stage
        ? _step(index, solo: true)
        : index < stepStart
        ? _step(stage, solo: false)
        : _at(start: start, finished: false);
    var i = index;
    while (i > step.stepStart && verses[i - 1].surah == verses[index].surah) {
      i--;
    }
    return step._at(start: i);
  }

  CumulativeRepeat _step(int stage, {required bool solo}) => CumulativeRepeat._(
    verses,
    stage: stage,
    solo: solo,
    pass: 0,
    start: solo ? stage : 0,
  );

  CumulativeRepeat _at({required int start, int? pass, bool? finished}) =>
      CumulativeRepeat._(
        verses,
        stage: stage,
        solo: solo,
        pass: pass ?? this.pass,
        start: start,
        finished: finished ?? this.finished,
      );
}
