import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// What a PDF made by the app holds, read back from the file: for each of
/// its pages the operators of the page and, by name, of the drawings it
/// places. Only what lib/features/print/pdf_file.dart writes.
typedef PdfPageRead = ({
  double width,
  double height,
  String content,
  Map<String, String> drawings,
});

List<PdfPageRead> readPdf(File file) {
  final bytes = file.readAsBytesSync();
  final text = latin1.decode(bytes);
  // Objects by the file's own table, as a reader finds them.
  final table = int.parse(
    RegExp(r'startxref\n(\d+)\n%%EOF\n$').firstMatch(text)![1]!,
  );
  final offsets = [
    for (final m in RegExp(
      r'(\d{10}) \d{5} [nf] \n',
    ).allMatches(text.substring(table)))
      int.parse(m[1]!),
  ];
  String dict(int id) {
    final at = offsets[id];
    if (!text.startsWith('$id 0 obj\n<<', at)) {
      throw FormatException('object $id is not at $at');
    }
    return text.substring(at, text.indexOf(RegExp(r'\n(stream|endobj)'), at));
  }

  Uint8List stream(int id) {
    final d = dict(id);
    final length = int.parse(RegExp(r'/Length (\d+)').firstMatch(d)![1]!);
    final from = offsets[id] + d.length + '\nstream\n'.length;
    final raw = Uint8List.sublistView(bytes, from, from + length);
    return d.contains('/FlateDecode')
        ? Uint8List.fromList(zlib.decode(raw))
        : raw;
  }

  final root = int.parse(RegExp(r'/Root (\d+) 0 R').allMatches(text).last[1]!);
  final tree = int.parse(
    RegExp(r'/Pages (\d+) 0 R').firstMatch(dict(root))![1]!,
  );
  final kids = RegExp(r'/Kids\[([^\]]*)\]').firstMatch(dict(tree))![1]!;
  return [
    for (final kid in RegExp(r'(\d+) 0 R').allMatches(kids))
      () {
        final page = dict(int.parse(kid[1]!));
        final box = RegExp(r'/MediaBox\[0 0 ([\d.]+) ([\d.]+)\]')
            .firstMatch(page)!;
        final names = RegExp(r'/XObject<<([^>]*)>>').firstMatch(page)?[1] ?? '';
        return (
          width: double.parse(box[1]!),
          height: double.parse(box[2]!),
          content: latin1.decode(
            stream(int.parse(RegExp(r'/Contents (\d+)').firstMatch(page)![1]!)),
          ),
          drawings: {
            for (final m in RegExp(r'/(\w+) (\d+) 0 R').allMatches(names))
              if (dict(int.parse(m[2]!)).contains('/Subtype/Form'))
                m[1]!: latin1.decode(stream(int.parse(m[2]!))),
          },
        );
      }(),
  ];
}
