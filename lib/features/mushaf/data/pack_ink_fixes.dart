/// The ink fixes that came inside a riwaya's pack (`ink_fixes.json.xz`), by
/// page (edition/page), each written as the compiled table writes it: the
/// mark of the shares it was made for, then piece:word for each, in base 36;
/// and the cues of its verses' first words, as `ink_cues.dart` writes them.
///
/// The compiled table (`ink_fixes.dart`) keeps the built-in editions: a pack
/// is asked only for a page the table does not have. The page's ink is read
/// on a worker isolate, which does not see this: ask here first, and pass
/// what is found to it.
PackInk packInkOf(String page) => (fixes: _fixes[page], cues: _cues[page]);

/// What a pack says of one page's ink.
typedef PackInk = ({String? fixes, String? cues});

const noPackInk = (fixes: null, cues: null);

final _fixes = <String, String>{}, _cues = <String, String>{};

/// Takes the fixes and cues of [edition]'s pack in place of those held for it.
void setPackInk(
  String edition, {
  required Map<String, String> fixes,
  required Map<String, String> cues,
}) {
  for (final (held, own) in [(_fixes, fixes), (_cues, cues)]) {
    held
      ..removeWhere((page, _) => page.startsWith('$edition/'))
      ..addAll(own);
  }
}

final _fix = RegExp(r'^\d+/[0-9a-z]+( [0-9a-z]+:-?[0-9a-z]+)+$');
final _cue = RegExp(r'^\d+/[0-9a-z]+( [0-9a-z]+[:!][0-9a-z]+(,[0-9a-z]+)*)+$');

/// The fixes in a pack's `ink_fixes.json`, only those of [edition]'s own
/// pages and in the form above; a format this version does not know gives
/// none.
Map<String, String> parsePackInkFixes(Object? json, String edition) =>
    _pages(json, edition, _fix);

/// The cues in a pack's `ink_cues.json`, in the same way.
Map<String, String> parsePackInkCues(Object? json, String edition) =>
    _pages(json, edition, _cue);

Map<String, String> _pages(Object? json, String edition, RegExp form) {
  if (json is! Map || json['format'] != 1) return const {};
  final pages = json['pages'];
  if (pages is! Map) return const {};
  return {
    for (final MapEntry(:key, :value) in pages.entries)
      if (key is String &&
          key.startsWith('$edition/') &&
          value is String &&
          form.hasMatch(value))
        key: value,
  };
}
