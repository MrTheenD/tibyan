import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/core/db/content_database.dart';
import 'package:tibyan/features/word_study/data/word_grammar.dart';
import 'package:tibyan/features/word_study/data/word_study_repository.dart';

/// The bundled i'rab and sarf describe the words they are stored at. One
/// word too many or too few in a verse would put wrong grammar on every
/// word after it, so what the entries say of their own word is read off
/// the word itself. tools/check_word_grammar.py does the same, and more,
/// against the source.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final marks = RegExp('[\u064B-\u0652\u0670]');
  final notConsonant = RegExp('[^ب-غف-ن]|ة');
  // مِمَّا opens with {مِنْ}, أَلَّا with {أَنْ}: the nun is assimilated.
  const assimilated = {'من', 'عن', 'أن', 'إن', 'إذن', 'لن', 'أم'};
  const prefixes = {
    'الواو': 'و',
    'الفاء': 'ف',
    'الباء': 'ب',
    'اللام': 'ل',
    'الهمزة': 'أءإ',
    'همزة': 'أءإ',
    'الكاف': 'ك',
    'التاء': 'ت',
  };
  final namedInSarf = RegExp(r'^\{([^}]*)\}');
  final namedInIrab = RegExp('^(?:\\([^)]*\\)[^﴿(]{0,60}،? و)?﴿([^﴾]*)﴾');
  final prefix = RegExp(r'^\((\S+?)(?: \S+)?\)');
  final caseSign = RegExp('علامة (?:رفعه|نصبه|جره) (الضمة|الفتحة|الكسرة) ');
  const caseVowels = {
    'الضمة': '\u064F\u064C\u065E',
    'الفتحة': '\u064E\u064B\u0657',
    'الكسرة': '\u0650\u064D\u0656',
  };
  final vowels = RegExp('[\u064B-\u0650\u0656\u0657\u065E]');

  /// Whether the consonants of [named] are in [word], in order.
  bool holds(String word, String named) {
    if (assimilated.contains(named)) return true;
    final own = word.replaceAll(notConsonant, '');
    var i = 0;
    for (final c
        in named.replaceAll(notConsonant, '').replaceAll('لل', 'ل').split('')) {
      i = own.indexOf(c, i) + 1;
      if (i == 0) return false;
    }
    return true;
  }

  /// Whether anything [e] says of its word is not so of [word].
  bool misfits(String word, WordGrammar e) {
    if (e.irab == null || e.sarf == null) return false;
    final irab = e.irab!.replaceAll(marks, '');
    final sarf = e.sarf!.replaceAll(marks, '');
    for (final named in [
      namedInSarf.firstMatch(sarf)?[1],
      namedInIrab.firstMatch(irab)?[1],
    ]) {
      if (named != null && !holds(word, named)) return true;
    }
    final letters = prefixes[prefix.firstMatch(irab)?[1]];
    if (letters != null && !letters.contains(word[0])) return true;
    // The case of a word without a joined pronoun shows on its end.
    final sign = caseSign.firstMatch(irab);
    if (sign != null &&
        irab.startsWith('الظاهرة', sign.end) &&
        !irab.contains('ضمير متصل') &&
        !irab.contains('﴿إذ﴾') &&
        !irab.contains('(ياء')) {
      final last = vowels.allMatches(word).lastOrNull?[0];
      if (last != null && !caseVowels[sign[1]]!.contains(last)) return true;
    }
    return false;
  }

  test("every entry fits its word, and a verse's entries moved by one word "
      'would not', () async {
    final db = ContentDatabase(
      NativeDatabase(
        File('assets/db/content.db'),
        setup: (raw) => raw.execute('PRAGMA query_only = ON'),
      ),
    );
    addTearDown(db.close);
    final wrong = <(int, int, int)>[];
    final unseen = <(int, int)>[];
    var verses = 0;
    SurahGrammar? g;
    var surah = 0;
    for (final a in await db.select(db.ayah).get()) {
      if (a.surah != surah) g = await SurahGrammar.load(surah = a.surah);
      final words = verseWords(a);
      final entries = [
        for (var w = 1; w <= words.length; w++)
          g!.of(a.number, w, words: words.length)!,
      ];
      for (final (i, w) in words.indexed) {
        if (misfits(w, entries[i])) wrong.add((a.surah, a.number, i + 1));
      }
      if (words.length < 2) continue;
      verses++;
      bool seen(int by) => [
        for (var i = 0; i < words.length; i++)
          if (i + by >= 0 && i + by < words.length)
            misfits(words[i], entries[i + by]),
      ].any((x) => x);
      if (!seen(1) || !seen(-1)) unseen.add((a.surah, a.number));
    }
    // The word as the source spells it (ص read as س, the light nun written
    // as a tanwin, a nun left out of the drawing), and مَا of كُلَّ مَا and
    // أَيْنَ مَا, which the source describes with the word before it.
    expect(wrong, const [
      (2, 245, 14),
      (4, 91, 9),
      (7, 69, 22),
      (12, 32, 17),
      (19, 31, 4),
      (21, 88, 7),
      (23, 44, 6),
      (58, 7, 35),
      (96, 15, 5),
    ]);
    expect(verses, 6208);
    // Short verses whose words look alike (وَٱلتِّينِ وَٱلزَّيۡتُونِ).
    expect(unseen.length, lessThan(40), reason: '$unseen');
  });
}
