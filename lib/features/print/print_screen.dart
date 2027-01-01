import 'dart:async';
import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart' show ShareParams, SharePlus;

import '../../core/settings/app_settings.dart';
import '../../core/settings/settings_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_tokens.dart';
import '../../core/ui/app_toast.dart';
import '../../core/ui/look_kit.dart';
import '../../core/ui/meta_separator.dart';
import '../../core/ui/responsive.dart';
import '../../l10n/app_localizations.dart';
import '../mushaf/mushaf_providers.dart';
import '../mushaf/presentation/widgets/illuminated_frame.dart'
    show NumberFormatter;
import 'print_job.dart';
import 'print_page.dart';
import 'print_scope.dart';
import 'scope_sheet.dart';

/// Opens «طباعة» for [scope]; [page] is the page on screen, for the other
/// scopes the reader can choose. With [start] it goes straight to the print
/// dialog, with the paper and frame last chosen.
Future<void> showPrintScreen(
  BuildContext context, {
  required int page,
  required PrintScope scope,
  PrintContent content = PrintContent.asIs,
  bool start = false,
}) {
  // The page's own theme, read here: the screen is dressed in the
  // interface style.
  final style = context.tokens.style;
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => LookTheme(
        child: PrintScreen(
          page: page,
          scope: scope,
          content: content,
          pageStyle: style,
          start: start,
        ),
      ),
    ),
  );
}

/// Opens the current recitation page with the reader's writing-line choice.
Future<void> showRecitePagePrint(
  BuildContext context, {
  required int page,
  required bool lines,
}) => showPrintScreen(
  context,
  page: page,
  scope: PrintScope(PrintScopeKind.page, page),
  content: lines ? PrintContent.lines : PrintContent.hidden,
);

/// The paper and look last chosen, kept between sessions.
class PrintPrefs extends Notifier<PrintOptions> {
  static const _kPaper = 'print.paper', _kFrame = 'print.frame';
  static const _kOriginal = 'print.original', _kGrey = 'print.blackWhite';

  @override
  PrintOptions build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return PrintOptions(
      original: prefs.getBool(_kOriginal) ?? true,
      paper:
          PrintPaper.values.asNameMap()[prefs.getString(_kPaper) ?? ''] ??
          PrintPaper.a4,
      frame:
          PrintFrame.values.asNameMap()[prefs.getString(_kFrame) ?? ''] ??
          PrintFrame.line,
      blackWhite: prefs.getBool(_kGrey) ?? false,
    );
  }

  Future<void> set(PrintOptions options) async {
    state = options;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kOriginal, options.original);
    await prefs.setString(_kPaper, options.paper.name);
    await prefs.setString(_kFrame, options.frame.name);
    await prefs.setBool(_kGrey, options.blackWhite);
  }
}

final printPrefsProvider = NotifierProvider<PrintPrefs, PrintOptions>(
  PrintPrefs.new,
);

class PrintScreen extends ConsumerStatefulWidget {
  const PrintScreen({
    super.key,
    required this.page,
    required this.scope,
    required this.pageStyle,
    this.content = PrintContent.asIs,
    this.start = false,
  });

  final int page;
  final PrintScope scope;
  final PrintContent content;
  final TibyanStyle pageStyle;
  final bool start;

  /// The print dialog takes a file whole, in memory: a larger one is only
  /// saved.
  static const maxPrintBytes = 160 * 1024 * 1024;

  @override
  ConsumerState<PrintScreen> createState() => _PrintScreenState();
}

class _PrintScreenState extends ConsumerState<PrintScreen> {
  late PrintScopeKind _kind = widget.scope.kind;
  late int _number = widget.scope.number;
  late int _to = widget.scope.to;
  late PrintContent _content = widget.content;

  /// The theme whose frame is printed: the reader's, when it has one.
  late TibyanStyle _style = styleHasFrame(widget.pageStyle)
      ? widget.pageStyle
      : ref.read(themeRegistryProvider).styles.firstWhere(styleHasFrame);

  final _field = TextEditingController();
  final _toField = TextEditingController();
  var _filled = false;

  /// Pages done of a file being made; null when none is.
  int? _done;
  bool _cancel = false;
  bool _dialog = false;

  PrintScope get _scope => _kind == PrintScopeKind.range
      ? PrintScope.range(_number, _to)
      : PrintScope(_kind, _number);

  NumberFormatter get _digits =>
      NumberFormatter(Localizations.localeOf(context));

  @override
  void initState() {
    super.initState();
    if (widget.start) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        await ref.read(mushafDivisionsProvider.future);
        if (mounted) await _print();
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // In the interface's digits, once the locale is known.
    if (!_filled) _fill();
    _filled = true;
  }

  @override
  void dispose() {
    _cancel = true;
    _field.dispose();
    _toField.dispose();
    super.dispose();
  }

  void _fill() {
    _field.text = _digits(_number);
    _toField.text = _digits(_to);
  }

  int get _max => switch (_kind) {
    PrintScopeKind.quarter => 240,
    PrintScopeKind.hizb => 60,
    PrintScopeKind.juz => 30,
    PrintScopeKind.surah => 114,
    _ => ref.read(editionProvider).pageCount,
  };

  /// The pages to print; empty while a number is missing or out of range.
  List<int> _pages(MushafDivisions? all) {
    if (all == null) return const [];
    int? read(TextEditingController c) {
      final n = NumberFormatter.parse(c.text);
      return n != null && n >= 1 && n <= _max ? n : null;
    }

    if (_kind != PrintScopeKind.surah) {
      final a = read(_field);
      if (a == null) return const [];
      _number = a;
      if (_kind == PrintScopeKind.range) {
        final b = read(_toField);
        if (b == null) return const [];
        _to = b;
      }
    }
    return all.pagesOf(_scope);
  }

  void _choose(PrintScopeKind kind, MushafDivisions? all) => setState(() {
    _kind = kind;
    _number = kind == widget.scope.kind
        ? widget.scope.number
        : all?.numberOn(kind, widget.page) ?? 1;
    _to = _number;
    _fill();
  });

  /// Makes the file with its progress on screen; null when it was cancelled
  /// or failed (which says so).
  Future<File?> _make() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final digits = _digits;
    final pages = _pages(ref.read(mushafDivisionsProvider).value);
    if (pages.isEmpty || _done != null) return null;
    final options = ref.read(printPrefsProvider).copyWith(content: _content);
    setState(() {
      _done = 0;
      _cancel = false;
    });
    try {
      final surahs = await ref.read(surahsProvider.future);
      final name = switch (_kind) {
        PrintScopeKind.surah => l.surahWord(surahs[_number - 1].nameAr),
        PrintScopeKind.juz => l.juzLabel(digits(_number)),
        PrintScopeKind.hizb => l.hizbLabel(digits(_number)),
        PrintScopeKind.quarter => '${l.printScopeQuarter} ${digits(_number)}',
        PrintScopeKind.range => l.pagesRange(
          digits(pages.first),
          digits(pages.last),
        ),
        PrintScopeKind.page => l.pageOf(digits(_number)),
      };
      final dir = Directory(
        p.join((await getTemporaryDirectory()).path, 'print'),
      );
      // Only the last file is kept.
      if (dir.existsSync()) await dir.delete(recursive: true);
      await dir.create(recursive: true);
      final file = File(p.join(dir.path, '$name.pdf'));
      final made = await makePrintFile(
        ref,
        file,
        pages: pages,
        options: options,
        style: _style,
        l: l,
        onPage: (n) {
          if (mounted) setState(() => _done = n);
        },
        cancelled: () => _cancel,
      );
      return made && mounted ? file : null;
    } on Object catch (e) {
      debugPrint('print: $e');
      if (mounted) {
        messenger.showSnackBar(appToast(content: Text(l.printFailed)));
      }
      return null;
    } finally {
      if (mounted) setState(() => _done = null);
    }
  }

  Future<void> _print() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final size = ref.read(printPrefsProvider).paper.size;
    void say(String text) =>
        messenger.showSnackBar(appToast(content: Text(text)));
    bool can;
    try {
      can = (await Printing.info()).canPrint;
    } on Object {
      can = false;
    }
    if (!mounted) return;
    if (!can) return say(l.printUnavailable);
    final file = await _make();
    if (file == null || !mounted) return;
    if (await file.length() > PrintScreen.maxPrintBytes) {
      return say(l.printTooLarge);
    }
    setState(() => _dialog = true);
    try {
      await Printing.layoutPdf(
        name: p.basenameWithoutExtension(file.path),
        format: PdfPageFormat(size.width, size.height),
        dynamicLayout: false,
        onLayout: (_) => file.readAsBytes(),
      );
    } on Object catch (e) {
      debugPrint('print dialog: $e');
      say(l.printUnavailable);
    } finally {
      if (mounted) setState(() => _dialog = false);
    }
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final box = context.findRenderObject();
    final origin = box is RenderBox
        ? box.localToGlobal(Offset.zero) & box.size
        : null;
    final file = await _make();
    if (file == null) return;
    try {
      if (isDesktopPlatform) {
        final to = await getSaveLocation(
          suggestedName: p.basename(file.path),
          acceptedTypeGroups: const [
            XTypeGroup(
              label: 'PDF',
              extensions: ['pdf'],
              mimeTypes: ['application/pdf'],
              uniformTypeIdentifiers: ['com.adobe.pdf'],
            ),
          ],
        );
        if (to == null) return;
        final path = p.extension(to.path).toLowerCase() == '.pdf'
            ? to.path
            : '${to.path}.pdf';
        await file.copy(path);
        messenger.showSnackBar(appToast(content: Text(l.printSaved)));
      } else {
        await SharePlus.instance.share(
          ShareParams(
            files: [XFile(file.path, mimeType: 'application/pdf')],
            sharePositionOrigin: origin,
          ),
        );
      }
    } on Object catch (e) {
      debugPrint('save pdf: $e');
      messenger.showSnackBar(appToast(content: Text(l.printFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return LookScaffold(
      maxWidth: ContentWidth.narrow,
      body: SafeArea(
        child: Column(
          children: [
            LookTopBar(title: l.printTitle),
            Expanded(
              child: _done == null ? _options(context) : _progress(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _progress(BuildContext context) {
    final l = AppLocalizations.of(context);
    final total = _pages(ref.read(mushafDivisionsProvider).value).length;
    final done = _done!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(
                l.printPreparing(
                  _digits(done < total ? done + 1 : total),
                  _digits(total),
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(value: total == 0 ? null : done / total),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: _cancel ? null : () => setState(() => _cancel = true),
              child: Text(l.cancel),
            ),
          ],
        ),
      ),
    );
  }

  Widget _options(BuildContext context) {
    final l = AppLocalizations.of(context);
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final digits = _digits;
    final all = ref.watch(mushafDivisionsProvider).value;
    final surahs = ref.watch(surahsProvider).value ?? const [];
    final options = ref.watch(printPrefsProvider).copyWith(content: _content);
    final prefs = ref.read(printPrefsProvider.notifier);
    final pages = _pages(all);
    final sheets = options.sheets(pages.length);
    final sheetsText = l.printSheets(sheets, digits(sheets));
    final ready = pages.isNotEmpty && !_dialog;

    Widget chips<T>(
      List<T> values,
      T chosen,
      String Function(T) label,
      ValueChanged<T> onChosen,
    ) => Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final v in values)
          ChoiceChip(
            label: Text(label(v)),
            selected: v == chosen,
            onSelected: (_) => onChosen(v),
          ),
      ],
    );
    Widget title(String text) => Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Semantics(
        header: true,
        child: Text(text, style: Theme.of(context).textTheme.titleSmall),
      ),
    );
    Widget number(TextEditingController c, String label) => TextField(
      controller: c,
      keyboardType: TextInputType.number,
      inputFormatters: [NumberFormatter.digitsInput],
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      onChanged: (_) => setState(() {}),
    );

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              title(l.printWhat),
              chips(
                PrintScopeKind.values,
                _kind,
                (k) => switch (k) {
                  PrintScopeKind.page => l.printScopePage,
                  PrintScopeKind.quarter => l.printScopeQuarter,
                  PrintScopeKind.hizb => l.printScopeHizb,
                  PrintScopeKind.juz => l.printScopeJuz,
                  PrintScopeKind.surah => l.printScopeSurah,
                  PrintScopeKind.range => l.printScopeRange,
                },
                (k) => _choose(k, all),
              ),
              const SizedBox(height: 12),
              if (_kind == PrintScopeKind.surah)
                DropdownButtonFormField<int>(
                  key: const ValueKey('print-surah'),
                  initialValue: _number,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l.printScopeSurah,
                    border: const OutlineInputBorder(),
                  ),
                  items: [
                    for (final s in surahs)
                      DropdownMenuItem(
                        value: s.id,
                        child: Text(
                          '${digits(s.id)}. ${arabic ? s.nameAr : s.nameEn}',
                        ),
                      ),
                  ],
                  onChanged: (v) => setState(() => _number = v ?? _number),
                )
              else if (_kind == PrintScopeKind.range)
                Row(
                  children: [
                    Expanded(child: number(_field, l.printFrom)),
                    const SizedBox(width: 12),
                    Expanded(child: number(_toField, l.printTo)),
                  ],
                )
              else
                number(_field, l.hifzNumberRange(digits(_max))),
              title(l.printContent),
              chips(
                PrintContent.values,
                _content,
                (c) => printContentLabel(l, c),
                (c) => setState(() => _content = c),
              ),
              if (_content != PrintContent.asIs)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: options.original,
                  onChanged: (v) => prefs.set(options.copyWith(original: v)),
                  title: Text(l.printOriginal),
                ),
              title(l.printPaper),
              chips(
                PrintPaper.values,
                options.paper,
                (v) => switch (v) {
                  PrintPaper.a4 => 'A4',
                  PrintPaper.a4Two => l.printPaperTwo,
                  PrintPaper.a5 => 'A5',
                },
                (v) => prefs.set(options.copyWith(paper: v)),
              ),
              title(l.printFrame),
              chips(
                PrintFrame.values,
                options.frame,
                (v) => switch (v) {
                  PrintFrame.line => l.printFrameLine,
                  PrintFrame.theme => l.printFrameTheme,
                  PrintFrame.none => l.printFrameNone,
                },
                (v) => prefs.set(options.copyWith(frame: v)),
              ),
              if (options.frame == PrintFrame.theme) ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: const ValueKey('print-theme'),
                  initialValue: _style.id,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l.themeLabel,
                    border: const OutlineInputBorder(),
                  ),
                  items: [
                    for (final s in ref.watch(themeRegistryProvider).styles)
                      if (styleHasFrame(s))
                        DropdownMenuItem(
                          value: s.id,
                          child: Text(s.localizedName(l.localeName)),
                        ),
                  ],
                  onChanged: (id) => setState(
                    () => _style = ref.read(themeRegistryProvider).byId(id!),
                  ),
                ),
              ],
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: options.blackWhite,
                onChanged: (v) => prefs.set(options.copyWith(blackWhite: v)),
                title: Text(l.printBlackWhite),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            children: [
              if (pages.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: MetaText(
                    '${l.printPages(pages.length, digits(pages.length))} · '
                    '${options.withOriginal ? l.printWithOriginal(sheetsText) : sheetsText}',
                    style: TextStyle(color: context.tokens.colors.muted),
                  ),
                ),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: ready ? _print : null,
                      icon: const Icon(Icons.print_outlined),
                      label: Text(l.printTitle),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: ready ? _save : null,
                      icon: const Icon(Icons.picture_as_pdf_outlined),
                      label: Text(l.printSavePdf),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
