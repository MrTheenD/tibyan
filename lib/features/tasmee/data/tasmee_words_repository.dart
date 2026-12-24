import 'package:drift/drift.dart' show Variable;

import '../../../core/db/content_database.dart';
import '../../../core/settings/app_settings.dart';
import '../domain/expected_words.dart';
import '../domain/recitation_range.dart';

/// The edition Tasmee renders in: the reader's active Hafs edition
/// (1441, 1405, or Shamarly), falling back to 1441 for non-Hafs riwayat.
MushafEdition tasmeeEditionOf(MushafEdition edition) =>
    edition.isRiwaya ? MushafEdition.madina1441 : edition;

/// Reads the words of a recitation range from content.db: the verse index
/// (`ayah`), the KFGQPC text (`ayah.display_text`) and the page of every
/// word for the chosen Hafs edition (1441H, 1405H, or Shamarly). Read only.
class TasmeeWordsRepository {
  TasmeeWordsRepository(this._db);

  final ContentDatabase _db;
  final Map<MushafEdition, List<VerseIndexEntry>> _indexByEdition = {};

  /// Every verse, in mushaf order (read once per edition).
  Future<List<VerseIndexEntry>> verseIndex({
    MushafEdition edition = MushafEdition.madina1441,
  }) async {
    final eff = tasmeeEditionOf(edition);
    final cached = _indexByEdition[eff];
    if (cached != null) return cached;
    final pageCol = switch (eff) {
      MushafEdition.madina1405 => 'page_1405',
      MushafEdition.shamarly => 'page_shamarly',
      _ => 'page',
    };
    final entries = [
      for (final r
          in await _db
              .customSelect(
                'SELECT id, surah, number, juz, hizb_quarter, '
                '$pageCol AS page FROM ayah ORDER BY id',
              )
              .get())
        VerseIndexEntry(
          id: r.read<int>('id'),
          surah: r.read<int>('surah'),
          ayah: r.read<int>('number'),
          juz: r.read<int>('juz'),
          hizbQuarter: r.read<int>('hizb_quarter'),
          page: r.read<int>('page'),
        ),
    ];
    return _indexByEdition[eff] = entries;
  }

  /// The words the reader is expected to say for [range], in order.
  Future<List<ExpectedWord>> expectedWords(
    RecitationRange range, {
    MushafEdition edition = MushafEdition.madina1441,
  }) async {
    final eff = tasmeeEditionOf(edition);
    final verses = range.versesIn(await verseIndex(edition: eff));
    if (verses.isEmpty) return const [];
    final first = verses.first.id, last = verses.last.id;
    final text = {
      for (final r
          in await _db
              .customSelect(
                'SELECT id, display_text FROM ayah WHERE id BETWEEN ? AND ?',
                variables: [Variable.withInt(first), Variable.withInt(last)],
              )
              .get())
        r.read<int>('id'): r.read<String>('display_text'),
    };
    final pages = <int, List<int>>{};
    final wordBoxTable = switch (eff) {
      MushafEdition.madina1441 => 'word_box',
      MushafEdition.shamarly => 'shamarly_word_box',
      _ => null,
    };
    if (wordBoxTable != null) {
      for (final r
          in await _db
              .customSelect(
                'SELECT a.id, w.page FROM $wordBoxTable w '
                'JOIN ayah a ON a.surah = w.surah AND a.number = w.ayah '
                'WHERE a.id BETWEEN ? AND ? ORDER BY a.id, w.word',
                variables: [Variable.withInt(first), Variable.withInt(last)],
              )
              .get()) {
        (pages[r.read<int>('id')] ??= []).add(r.read<int>('page'));
      }
    }
    return buildExpectedWords(range, [
      for (final v in verses)
        VerseSource(v, text[v.id]!, _wordPagesFor(v, text[v.id]!, pages[v.id])),
    ]);
  }

  /// Per-word page numbers for [v]: uses the edition's word-box rows when
  /// present and aligned 1:1 with [displayWords], otherwise falls back to the
  /// verse's page (pre-1441 has no word-box table, and a handful of Shamarly
  /// verses have no word boxes).
  List<int> _wordPagesFor(
    VerseIndexEntry v,
    String displayText,
    List<int>? wordPages,
  ) {
    final count = displayWords(displayText).length;
    if (wordPages != null && wordPages.length == count) return wordPages;
    return List<int>.filled(count, v.page);
  }
}
