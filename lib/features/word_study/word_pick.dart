import 'dart:ui';

/// The word under [point] on a page, from the page's word boxes keyed by
/// (surah, verse, word) in the same units as [point]. A box that holds
/// [point] comes before one it only lies within [slop] of; of several, the
/// one whose centre is nearest wins. When [verse] is known (the verse under
/// the point), only its words are considered. Null when no box is close
/// enough.
(int, int, int)? wordUnder(
  Map<(int, int, int), List<Rect>> boxes,
  Offset point, {
  ({int surah, int ayah})? verse,
  double slop = 0,
}) {
  (int, int, int)? best;
  var bestHolds = false;
  var bestDistance = double.infinity;
  for (final MapEntry(key: key, value: pieces) in boxes.entries) {
    if (verse != null && (key.$1 != verse.surah || key.$2 != verse.ayah)) {
      continue;
    }
    for (final r in pieces) {
      if (!r.inflate(slop).contains(point)) continue;
      final holds = r.contains(point);
      if (bestHolds && !holds) continue;
      final d = (r.center - point).distance;
      if (holds && !bestHolds || d < bestDistance) {
        bestHolds = holds;
        bestDistance = d;
        best = key;
      }
    }
  }
  return best;
}

/// The word a tap at [point] on a page is on, [verse] being the verse there
/// if known. Its own words come first. A word of another verse is taken only
/// where its box holds [point], and never when [verse] has no box on the
/// page: nothing there says which of its words was meant, and a neighbour's
/// word would be the wrong one. Null then, for the verse to open with its
/// words to choose from.
(int, int, int)? wordTapped(
  Map<(int, int, int), List<Rect>> boxes,
  Offset point, {
  ({int surah, int ayah})? verse,
  double slop = 0,
}) {
  if (verse == null) return wordUnder(boxes, point, slop: slop);
  if (!boxes.keys.any((k) => k.$1 == verse.surah && k.$2 == verse.ayah)) {
    return null;
  }
  return wordUnder(boxes, point, verse: verse, slop: slop) ??
      wordUnder(boxes, point);
}
