import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/settings/app_settings.dart';
import '../mushaf/data/mushaf_repository.dart';
import '../mushaf/data/riwaya_data.dart';
import '../mushaf/mushaf_providers.dart';

enum PrintScopeKind { page, quarter, hizb, juz, surah, range }

/// What is printed: a page, a quarter (1..240), a hizb, a juz, a surah, or
/// the pages from [number] to [to].
class PrintScope {
  const PrintScope(this.kind, this.number) : to = number;
  const PrintScope.range(this.number, this.to) : kind = PrintScopeKind.range;

  final PrintScopeKind kind;
  final int number;
  final int to;

  @override
  bool operator ==(Object other) =>
      other is PrintScope &&
      other.kind == kind &&
      other.number == number &&
      other.to == to;

  @override
  int get hashCode => Object.hash(kind, number, to);
}

/// A verse of an edition: its place in the edition's own division, and its
/// first and last page.
typedef DivisionVerse = ({
  int surah,
  int ayah,
  int juz,
  int quarter,
  int page,
  int lastPage,
});

/// Where the surahs, juz, hizbs and quarters of the edition being read are,
/// by its own verses, pages and division.
class MushafDivisions {
  MushafDivisions(this.verses, this.pageCount);

  final List<DivisionVerse> verses;
  final int pageCount;

  Iterable<DivisionVerse> _versesOf(PrintScope s) => switch (s.kind) {
    PrintScopeKind.surah => verses.where((v) => v.surah == s.number),
    PrintScopeKind.juz => verses.where((v) => v.juz == s.number),
    PrintScopeKind.hizb => verses.where(
      (v) => v.quarter > 0 && (v.quarter - 1) ~/ 4 + 1 == s.number,
    ),
    PrintScopeKind.quarter => verses.where((v) => v.quarter == s.number),
    _ => const [],
  };

  /// The verses of a surah, a juz, a hizb or a quarter.
  List<({int surah, int ayah})> versesOf(PrintScope s) => [
    for (final v in _versesOf(s)) (surah: v.surah, ayah: v.ayah),
  ];

  /// The whole pages [s] is on, in order: one that begins or ends inside a
  /// page takes all of it.
  List<int> pagesOf(PrintScope s) {
    int first, last;
    if (s.kind == PrintScopeKind.page || s.kind == PrintScopeKind.range) {
      first = math.min(s.number, s.to);
      last = math.max(s.number, s.to);
    } else {
      final on = _versesOf(s);
      if (on.isEmpty) return const [];
      first = on.map((v) => v.page).reduce(math.min);
      last = on.map((v) => v.lastPage).reduce(math.max);
    }
    first = math.max(first, 1);
    last = math.min(last, pageCount);
    return [for (var p = first; p <= last; p++) p];
  }

  /// The number of the [kind] that [page] is named by: the surah at its
  /// top, the last quarter that starts on it (as the frame names it).
  int numberOn(PrintScopeKind kind, int page) {
    final on = [
      for (final v in verses)
        if (v.page <= page && v.lastPage >= page) v,
    ];
    if (on.isEmpty) return 1;
    return switch (kind) {
      PrintScopeKind.surah => on.first.surah,
      PrintScopeKind.juz => on.last.juz,
      PrintScopeKind.hizb => math.max(1, (on.last.quarter - 1) ~/ 4 + 1),
      PrintScopeKind.quarter => math.max(1, on.last.quarter),
      _ => page,
    };
  }
}

/// [MushafDivisions] of a riwaya's own mushaf.
MushafDivisions riwayaDivisions(RiwayaData data) {
  // A verse ends on the last page that has a part of it.
  final last = <RiwayaKey, int>{};
  for (var page = 1; page <= data.pageCount; page++) {
    for (final k in data.versesTouching(page)) {
      last[k] = page;
    }
  }
  return MushafDivisions([
    for (final v in data.verses)
      (
        surah: v.surah,
        ayah: v.ayah,
        // By the marks printed in the mushaf's margins, as the frame names
        // a page: a few verses of the Qalun and Duri files have another.
        juz: switch (data.quarterOf(v.surah, v.ayah)) {
          final q? => (q - 1) ~/ 8 + 1,
          null => v.juz,
        },
        quarter: data.quarterOf(v.surah, v.ayah) ?? 0,
        page: v.page,
        lastPage: last[v.key] ?? v.page,
      ),
  ], data.pageCount);
}

final mushafDivisionsProvider = FutureProvider<MushafDivisions>((ref) async {
  final edition = ref.watch(editionProvider);
  if (edition.isRiwaya) {
    final data = await ref.watch(riwayaDataProvider.future);
    if (data != null) return riwayaDivisions(data);
  }
  final rows = await ref.watch(mushafRepositoryProvider).searchRows();
  return MushafDivisions([
    for (final a in rows)
      (
        surah: a.surah,
        ayah: a.number,
        juz: a.juz,
        quarter: a.hizbQuarter,
        page: a.pageIn(edition),
        lastPage: edition == MushafEdition.shamarly
            ? a.pageShamarlyEnd
            : a.pageIn(edition),
      ),
  ], edition.pageCount);
});
