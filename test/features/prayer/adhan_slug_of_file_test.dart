import 'package:flutter_test/flutter_test.dart';
import 'package:tibyan/features/prayer/services/prayer_native.dart';

void main() {
  test('the scene names the muezzin of the file playing', () {
    expect(adhanSlugOfFile('/data/files/adhan/tobar/full.m4a'), 'tobar');
    expect(
      adhanSlugOfFile('/data/files/adhan/ali_mahmoud/short.m4a'),
      'ali_mahmoud',
    );
  });

  test('a file outside the muezzin library has no muezzin', () {
    expect(adhanSlugOfFile('/data/files/adhan/extras/dua_shaarawy.m4a'), null);
    expect(adhanSlugOfFile('/data/files/adhan/dhikr_fashni/short.m4a'), null);
  });
}
