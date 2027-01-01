import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/features/print/print_scope.dart';

/// Two surahs over five pages. Quarters 4 and 5 (hizbs 1 and 2) meet inside
/// page 2, the juz inside page 4; verse 2:2 runs from page 3 to page 4.
final _all = MushafDivisions([
  for (final (surah, ayah, juz, quarter, page, last) in const [
    (1, 1, 1, 4, 1, 1),
    (1, 2, 1, 4, 2, 2),
    (1, 3, 1, 5, 2, 2),
    (2, 1, 1, 5, 3, 3),
    (2, 2, 1, 5, 3, 4),
    (2, 3, 2, 9, 4, 4),
    (2, 4, 2, 9, 5, 5),
  ])
    (
      surah: surah,
      ayah: ayah,
      juz: juz,
      quarter: quarter,
      page: page,
      lastPage: last,
    ),
], 5);

void main() {
  test('a division that begins or ends inside a page takes all of it', () {
    List<int> pages(PrintScopeKind k, int n) => _all.pagesOf(PrintScope(k, n));
    expect(pages(PrintScopeKind.surah, 1), [1, 2]);
    expect(pages(PrintScopeKind.surah, 2), [3, 4, 5]);
    expect(pages(PrintScopeKind.quarter, 4), [1, 2]);
    expect(pages(PrintScopeKind.quarter, 5), [2, 3, 4]);
    expect(pages(PrintScopeKind.hizb, 1), [1, 2]);
    expect(pages(PrintScopeKind.hizb, 2), [2, 3, 4]);
    expect(pages(PrintScopeKind.juz, 1), [1, 2, 3, 4]);
    expect(pages(PrintScopeKind.juz, 2), [4, 5]);
    expect(pages(PrintScopeKind.juz, 3), isEmpty);
  });

  test('a page and a range, either way round, inside the mushaf', () {
    expect(_all.pagesOf(const PrintScope(PrintScopeKind.page, 3)), [3]);
    expect(_all.pagesOf(const PrintScope.range(2, 4)), [2, 3, 4]);
    expect(_all.pagesOf(const PrintScope.range(4, 2)), [2, 3, 4]);
    expect(_all.pagesOf(const PrintScope.range(4, 9)), [4, 5]);
  });

  test('a page is named by the surah at its top and the division that '
      'starts on it last', () {
    expect(_all.numberOn(PrintScopeKind.surah, 4), 2);
    expect(_all.numberOn(PrintScopeKind.hizb, 2), 2);
    expect(_all.numberOn(PrintScopeKind.quarter, 2), 5);
    expect(_all.numberOn(PrintScopeKind.juz, 4), 2);
    expect(_all.numberOn(PrintScopeKind.page, 4), 4);
  });

  test('the verses of a division', () {
    expect(_all.versesOf(const PrintScope(PrintScopeKind.juz, 2)), [
      (surah: 2, ayah: 3),
      (surah: 2, ayah: 4),
    ]);
  });
}
