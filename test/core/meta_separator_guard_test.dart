import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The key screens draw their metadata separators as stars ([MetaText]):
/// no middle dot is written into their source, and each renders through
/// MetaText. A dot next to Arabic-Indic digits reads as a zero («٨٤ · ٣٠٣»).
void main() {
  const screens = {
    'home continue card': 'lib/features/home/home_screen.dart',
    'mushaf banner':
        'lib/features/mushaf/presentation/widgets/illuminated_frame.dart',
    'mushaf art banner':
        'lib/features/mushaf/presentation/widgets/art_frame.dart',
    'player bar': 'lib/features/audio/player_bar.dart',
    'khatma cards': 'lib/features/khatma/presentation/khatma_screen.dart',
    'search results': 'lib/features/search/semantic/meaning_results.dart',
    'download rows':
        'lib/features/mushaf/presentation/background_downloads_list.dart',
    'storage sizes': 'lib/features/settings/storage_screen.dart',
    'index': 'lib/features/mushaf/presentation/index_screen.dart',
  };
  for (final MapEntry(key: name, value: path) in screens.entries) {
    test('$name renders separators as stars', () {
      final src = File(path).readAsStringSync();
      expect(src.contains('MetaText('), isTrue, reason: path);
      // Code-built separators use the token only through MetaText; no
      // other dot-like separators are left.
      for (final dot in ['•', '∙', '⋅', '・']) {
        expect(src.contains(dot), isFalse, reason: '$path has $dot');
      }
    });
  }

  // A string with the token drawn by a plain [Text] shows the dot itself.
  // The token is in the code, or in the ARB string the code names.
  test('no Text draws a string with the separator token', () {
    final keys = {
      for (final lang in ['ar', 'en'])
        for (final MapEntry(:key, :value) in (jsonDecode(
          File('lib/l10n/app_$lang.arb').readAsStringSync(),
        ) as Map<String, dynamic>).entries)
          if (!key.startsWith('@') && '$value'.contains('·')) key,
    };
    final token = RegExp('·|metaSep|\\.(${keys.join('|')})\\b');
    final text = RegExp(r'(?<![A-Za-z_.])(Text|SelectableText)\(');
    final found = <String>[];
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      if (f.path.contains('l10n') || f.path.endsWith('meta_separator.dart')) {
        continue;
      }
      final src = f.readAsStringSync();
      for (final m in text.allMatches(src)) {
        final arg = _firstArgument(src, m.end);
        if (arg.contains('plainMeta(') || !token.hasMatch(arg)) continue;
        final line = '\n'.allMatches(src.substring(0, m.start)).length + 1;
        found.add('${f.path}:$line');
      }
    }
    expect(found, isEmpty, reason: 'use MetaText (or plainMeta) there');
  });

  test('plain-text platform strings carry no middle dot', () {
    for (final path in [
      'apple/TibyanActions/TibyanActions.swift',
      'android/app/src/main/kotlin/app/tibyan/tibyan/TasbihWidgetProvider.kt',
      'ios/Runner/AppDelegate.swift',
    ]) {
      expect(
        File(path).readAsStringSync().contains('·'),
        isFalse,
        reason: path,
      );
    }
  });
}

/// The first argument of the call whose arguments start at [start].
String _firstArgument(String src, int start) {
  var depth = 0;
  String? quote;
  var i = start;
  for (; i < src.length; i++) {
    final c = src[i];
    if (quote != null) {
      if (c == r'\') {
        i++;
      } else if (c == quote) {
        quote = null;
      }
    } else if (c == "'" || c == '"') {
      quote = c;
    } else if ('([{'.contains(c)) {
      depth++;
    } else if (')]}'.contains(c)) {
      if (depth-- == 0) break;
    } else if (c == ',' && depth == 0) {
      break;
    }
  }
  return src.substring(start, i);
}
