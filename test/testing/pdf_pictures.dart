import 'dart:io';

/// Runs [tool] (pdftoppm or gs) and returns the pictures it must have made,
/// [files], in their order.
///
/// Ghostscript can end with 0 on a file that it does not take, saying why on
/// its standard output alone: so a run counts only with every picture there,
/// and an error holds all that the tool said, and its version.
Future<List<File>> drawPdf(
  String tool,
  List<String> args,
  List<File> files, {
  required File pdf,
}) async {
  // One left from before is not this run's.
  for (final f in files) {
    if (f.existsSync()) f.deleteSync();
  }
  final run = await Process.run('nice', ['-n', '15', tool, ...args]);
  final missing = [
    for (final f in files)
      if (!f.existsSync() || f.lengthSync() == 0) f.path,
  ];
  if (run.exitCode == 0 && missing.isEmpty) return files;
  final version = await Process.run(tool, [
    if (tool == 'gs') '--version' else '-v',
  ]);
  final where = await Process.run('which', [tool]);
  throw StateError(
    '$tool made ${files.length - missing.length} of ${files.length} pictures, '
    'exit code ${run.exitCode}; missing: ${missing.join(', ')}\n'
    'Error: version: ${'${version.stdout}${version.stderr}'.trim()} '
    'at ${'${where.stdout}'.trim()}\n'
    'Error: arguments: ${args.join(' ')}\n'
    'Error: file: ${pdf.path}, '
    '${pdf.existsSync() ? '${pdf.lengthSync()} bytes' : 'not there'}\n'
    'Error: stdout: ${_line(run.stdout)}\n'
    'Error: stderr: ${_line(run.stderr)}',
  );
}

/// On one line, for the scripts' summary; its end when very long.
String _line(Object? said) {
  final s = '$said'.trim().replaceAll(RegExp(r'\s*\n\s*'), ' | ');
  if (s.isEmpty) return '(nothing)';
  return s.length > 3000 ? '...${s.substring(s.length - 3000)}' : s;
}

/// Ghostscript's arguments: not quiet, for its words are the only account of
/// a page left out, and stopping at any fault of the file, as a strict
/// printer would.
const ghostscript = [
  '-dNOPAUSE',
  '-dBATCH',
  '-dSAFER',
  '-dPDFSTOPONERROR',
  '-sDEVICE=pgmraw',
  '-dGraphicsAlphaBits=4',
];
