import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/features/onboarding/background_downloads.dart';

void main() {
  test('the size shown for a whole recitation is that of its files', () {
    final reciters = jsonDecode(
      File('data/timing/reciters.json').readAsStringSync(),
    );
    final list = ((reciters as Map)['reciters'] as List).cast<Map>();
    final seen = <int>{};
    for (final r in list) {
      final f = File('data/timing/${r['slug']}/audio.json');
      if (!f.existsSync()) continue;
      final files =
          ((jsonDecode(f.readAsStringSync()) as Map)['files'] as Map).values;
      if (files.any((v) => (v as Map)['bytes'] == null)) continue;
      final mb =
          files.fold<int>(0, (n, v) => n + ((v as Map)['bytes'] as int)) / 1e6;
      final id = r['id'] as int;
      seen.add(id);
      expect(fullMushafAudioMb(id), closeTo(mb, 10), reason: '$id: $mb');
    }
    expect(seen, containsAll([18, 19]));
  });
}
