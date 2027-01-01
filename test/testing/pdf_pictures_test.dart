import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'pdf_pictures.dart';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('pdf_pictures'));
  tearDown(() => dir.deleteSync(recursive: true));

  /// A tool that says [said], ends with [code] and makes [made] pictures.
  Future<List<File>> draw(String said, int code, int made) {
    final tool = File('${dir.path}/tool')
      ..writeAsStringSync(
        '#!/bin/sh\n[ "\$1" = -v ] && exit\necho "$said"\n'
        '${[for (var i = 1; i <= made; i++) 'echo x >"\$1-$i"'].join('\n')}\n'
        'exit $code\n',
      );
    Process.runSync('chmod', ['+x', tool.path]);
    return drawPdf(
      tool.path,
      ['${dir.path}/p'],
      [for (var i = 1; i <= 3; i++) File('${dir.path}/p-$i')],
      pdf: tool,
    );
  }

  test('every picture made: they are returned', () async {
    expect(await draw('', 0, 3), hasLength(3));
  }, skip: Platform.isWindows);

  test('a picture missing is a fault whatever the exit code, with what the '
      'tool said on its standard output', () async {
    // One of an earlier run does not stand for it.
    File('${dir.path}/p-3').writeAsStringSync('old');
    for (final made in [0, 2]) {
      await expectLater(
        draw('the reason', 0, made),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            allOf(contains('$made of 3'), contains('stdout: the reason')),
          ),
        ),
      );
    }
    await expectLater(draw('the reason', 1, 3), throwsA(isA<StateError>()));
  }, skip: Platform.isWindows);
}
