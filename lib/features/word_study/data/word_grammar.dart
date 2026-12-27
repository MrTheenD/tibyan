import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/services.dart';

/// The i'rab and the sarf of one word, verbatim from the source; null where
/// it has no entry for the word.
typedef WordGrammar = ({String? irab, String? sarf});

/// The i'rab and sarf of a surah's words, from the database of Tafsir Center
/// for Quranic Studies (`assets/word_grammar`, built by
/// tools/build_word_grammar.py). They are those of the Hafs reading; words
/// are numbered as in the word boxes.
class SurahGrammar {
  const SurahGrammar._(this._irab, this._sarf, this._verses, this._rests);

  factory SurahGrammar.parse(String json) {
    final d = jsonDecode(json) as Map<String, dynamic>;
    Map<int, List<int>> byVerse(String name) => {
      for (final MapEntry(:key, :value)
          in (d[name] as Map<String, dynamic>).entries)
        int.parse(key): (value as List).cast<int>(),
    };
    return SurahGrammar._(
      (d['irab'] as List).cast<String>(),
      (d['sarf'] as List).cast<String>(),
      byVerse('verses'),
      byVerse('rests'),
    );
  }

  static Future<SurahGrammar> load(int surah, {AssetBundle? bundle}) async {
    final name = '$surah'.padLeft(3, '0');
    final data = await (bundle ?? rootBundle).load(
      'assets/word_grammar/$name.json.gz',
    );
    final bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );
    return Isolate.run(
      () => SurahGrammar.parse(utf8.decode(gzip.decode(bytes))),
    );
  }

  final List<String> _irab;
  final List<String> _sarf;

  /// For each verse, two numbers per word: its texts in [_irab] and
  /// [_sarf], or -1.
  final Map<int, List<int>> _verses;
  final Map<int, List<int>> _rests;

  /// The other verses of the surah that the i'rab of [ayah] rests on: a word
  /// of it may qualify or join one of theirs, so it is only true where they
  /// too are read as in Hafs.
  List<int> restsOn(int ayah) => _rests[ayah] ?? const [];

  /// Words of [ayah] the data was aligned with; 0 for no such verse.
  int wordCount(int ayah) => (_verses[ayah]?.length ?? 0) ~/ 2;

  /// The entries of word [word] of [ayah], a verse of [words] words. Null
  /// when the data was aligned with another number of words: its places
  /// would not be certain.
  WordGrammar? of(int ayah, int word, {required int words}) {
    final row = _verses[ayah];
    if (row == null || row.length != words * 2 || word < 1 || word > words) {
      return null;
    }
    String? text(List<String> from, int i) => i < 0 ? null : from[i];
    return (
      irab: text(_irab, row[2 * word - 2]),
      sarf: text(_sarf, row[2 * word - 1]),
    );
  }
}
