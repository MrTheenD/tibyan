import 'signals.dart';
import 'suggestion_routes.dart';

enum CellState { unread, read, memorized, review }

/// One cell of the map: a page (or a surah, in a riwaya), its state and
/// its first and last verse.
class MapCell {
  const MapCell({
    required this.number,
    required this.state,
    required this.first,
    required this.last,
  });

  final int number;
  final CellState state;
  final VerseRef first;
  final VerseRef last;
}

/// «خريطة المصحف»: every page of the edition being read (or every surah
/// where the pages are the riwaya's own), read, memorized or in need of
/// review, from the reader's own records.
class MushafMap {
  const MushafMap({required this.cells, required this.bySurah});

  final List<MapCell> cells;
  final bool bySurah;

  int count(CellState s) => cells.where((c) => c.state == s).length;

  /// Pages (or surahs) read at least: read, memorized or to review.
  int get read => cells.where((c) => c.state != CellState.unread).length;

  /// Where a tap on [c] goes: its tasmee when it needs review, else the
  /// page (the surah) itself.
  String routeOf(MapCell c) => c.state == CellState.review
      ? tasmeeRoute(c.first.surah, c.first.ayah, c.last.surah, c.last.ayah)
      : bySurah
      ? verseRoute(c.number, 1)
      : pageRoute(c.number, visit: true);
}

/// Builds the map. [cellsOfVerse] gives each verse (`ayah.id - 1`) its
/// cells (pages, or its surah); [verses] the verses' refs, same order.
MushafMap buildMushafMap({
  required List<List<int>> cellsOfVerse,
  required List<VerseRef> verses,
  required int firstCell,
  required int lastCell,
  required bool bySurah,
  required Set<int> readIds,
  required Set<int> memorizedIds,
  required Set<int> reviewIds,
}) {
  const rank = {
    CellState.unread: 0,
    CellState.read: 1,
    CellState.memorized: 2,
    CellState.review: 3,
  };
  final state = <int, CellState>{};
  final first = <int, VerseRef>{};
  final last = <int, VerseRef>{};
  for (var i = 0; i < cellsOfVerse.length && i < verses.length; i++) {
    final id = i + 1;
    final s = reviewIds.contains(id)
        ? CellState.review
        : memorizedIds.contains(id)
        ? CellState.memorized
        : readIds.contains(id)
        ? CellState.read
        : CellState.unread;
    for (final c in cellsOfVerse[i]) {
      first.putIfAbsent(c, () => verses[i]);
      last[c] = verses[i];
      final old = state[c];
      // A cell shows its most pressing verse: review, then memorized…
      if (old == null || rank[s]! > rank[old]!) state[c] = s;
    }
  }
  return MushafMap(
    bySurah: bySurah,
    cells: [
      for (var n = firstCell; n <= lastCell; n++)
        MapCell(
          number: n,
          state: state[n] ?? CellState.unread,
          first: first[n] ?? (surah: 1, ayah: 1),
          last: last[n] ?? (surah: 1, ayah: 1),
        ),
    ],
  );
}
