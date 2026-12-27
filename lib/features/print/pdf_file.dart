import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// A PDF written to disk object by object, so a long print job (a juz, the
/// longest surah) never holds more than the page being made. Only what the
/// print feature needs: pages, drawings and images.
class PdfFile {
  PdfFile._(this._out);

  final RandomAccessFile _out;
  final _offsets = <int>[];
  final _pages = <int>[];
  var _length = 0;

  /// The page tree and the catalog, written last.
  static const _tree = 1, _catalog = 2;

  static Future<PdfFile> create(File file) async {
    final pdf = PdfFile._(await file.open(mode: FileMode.write));
    pdf._offsets.addAll([0, 0]);
    // The second line's high bytes mark the file as binary.
    await pdf._write([
      ...ascii.encode('%PDF-1.5\n%'),
      0xE2, 0xE3, 0xCF, 0xD3, 0x0A, //
    ]);
    return pdf;
  }

  Future<void> _write(List<int> bytes) async {
    await _out.writeFrom(bytes);
    _length += bytes.length;
  }

  Future<void> _object(int id, String dict, [Uint8List? stream]) async {
    _offsets[id - 1] = _length;
    if (stream == null) {
      await _write(ascii.encode('$id 0 obj\n<<$dict>>\nendobj\n'));
      return;
    }
    await _write(
      ascii.encode('$id 0 obj\n<<$dict/Length ${stream.length}>>\nstream\n'),
    );
    await _write(stream);
    await _write(ascii.encode('\nendstream\nendobj\n'));
  }

  Future<int> _add(String dict, [Uint8List? stream]) async {
    _offsets.add(0);
    final id = _offsets.length;
    await _object(id, dict, stream);
    return id;
  }

  /// An image; its number.
  Future<int> addImage(PdfImageData image) => _add(
    '/Type/XObject/Subtype/Image/Width ${image.width}/Height ${image.height}'
    '/ColorSpace/${image.color ? 'DeviceRGB' : 'DeviceGray'}'
    '/BitsPerComponent ${image.bits}/Filter/FlateDecode',
    image.deflated,
  );

  /// A drawing ([deflated] page operators) that pages place; its number.
  /// [images] are those it draws, by the names it gives them.
  Future<int> addDrawing(
    Uint8List deflated, {
    required (double, double, double, double) box,
    Map<String, int> images = const {},
  }) => _add(
    '/Type/XObject/Subtype/Form'
    '/BBox[${box.$1} ${box.$2} ${box.$3} ${box.$4}]'
    '/Resources<<${_objects(images)}>>/Filter/FlateDecode',
    deflated,
  );

  /// A page of [width] by [height] points with the operators [content],
  /// which draws [objects] by their names.
  Future<void> addPage(
    double width,
    double height,
    String content,
    Map<String, int> objects,
  ) async {
    final stream = await _add('', ascii.encode(content));
    _pages.add(
      await _add(
        '/Type/Page/Parent $_tree 0 R/MediaBox[0 0 $width $height]'
        '/Resources<<${_objects(objects)}>>/Contents $stream 0 R',
      ),
    );
  }

  static String _objects(Map<String, int> named) => named.isEmpty
      ? ''
      : '/XObject<<${[for (final e in named.entries) '/${e.key} ${e.value} 0 R'].join()}>>';

  /// Writes the page list and closes the file.
  Future<void> finish() async {
    await _object(
      _tree,
      '/Type/Pages/Count ${_pages.length}'
      '/Kids[${[for (final p in _pages) '$p 0 R'].join(' ')}]',
    );
    await _object(
      _catalog,
      '/Type/Catalog/Pages $_tree 0 R/ViewerPreferences<</Direction/R2L>>',
    );
    final start = _length;
    final table = StringBuffer(
      'xref\n0 ${_offsets.length + 1}\n0000000000 65535 f \n',
    );
    for (final o in _offsets) {
      table.write('${o.toString().padLeft(10, '0')} 00000 n \n');
    }
    table.write(
      'trailer\n<</Size ${_offsets.length + 1}/Root $_catalog 0 R>>\n'
      'startxref\n$start\n%%EOF\n',
    );
    await _write(ascii.encode(table.toString()));
    await _out.close();
  }

  /// Closes the file unfinished (a cancelled job; the caller deletes it).
  Future<void> abandon() => _out.close();
}

/// An image's rows, packed and deflated for a PDF.
class PdfImageData {
  const PdfImageData(
    this.width,
    this.height,
    this.deflated, {
    this.color = false,
    this.bits = 8,
  });

  final int width;
  final int height;
  final Uint8List deflated;

  /// RGB, else grey.
  final bool color;
  final int bits;
}

/// A number as PDF operators take it: [digits] decimals at most.
String pdfNumber(double v, [int digits = 2]) {
  final s = v.toStringAsFixed(digits);
  if (!s.contains('.')) return s;
  var end = s.length;
  while (s.codeUnitAt(end - 1) == 0x30) {
    end--;
  }
  if (s.codeUnitAt(end - 1) == 0x2E) end--;
  final cut = s.substring(0, end);
  return cut == '-0' ? '0' : cut;
}

Uint8List deflate(List<int> bytes) =>
    Uint8List.fromList(ZLibCodec(level: 6).encode(bytes));
