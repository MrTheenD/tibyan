import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/ui/look_kit.dart';
import '../../l10n/app_localizations.dart';
import 'print_page.dart';

/// What a long press on a surah's name, the juz or the hizb opens: sharing
/// it, and printing it. Its [title] names it.
Future<void> showScopeSheet(
  BuildContext context, {
  required String title,
  required VoidCallback onImage,
  required VoidCallback? onText,
  required VoidCallback onVideo,
  required ValueChanged<PrintContent> onPrint,
  required VoidCallback onPrintOptions,
}) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (_) => LookTheme(
    child: ScopeSheet(
      title: title,
      onImage: onImage,
      onText: onText,
      onVideo: onVideo,
      onPrint: onPrint,
      onPrintOptions: onPrintOptions,
    ),
  ),
);

class ScopeSheet extends StatelessWidget {
  const ScopeSheet({
    super.key,
    required this.title,
    required this.onImage,
    required this.onText,
    required this.onVideo,
    required this.onPrint,
    required this.onPrintOptions,
  });

  final String title;
  final VoidCallback onImage;

  /// Null where the edition's text does not read right outside the app (the
  /// riwaya editions): the button is left out.
  final VoidCallback? onText;
  final VoidCallback onVideo;
  final ValueChanged<PrintContent> onPrint;
  final VoidCallback onPrintOptions;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    VoidCallback then(VoidCallback f) => () {
      Navigator.of(context).pop();
      f();
    };
    Widget section(String name) => Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Semantics(
        header: true,
        child: Text(name, style: Theme.of(context).textTheme.titleSmall),
      ),
    );
    return SafeArea(
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LookSheetHeader(title: title),
                section(l.shareButton),
                _Tiles([
                  (Icons.image_outlined, l.scopeShareImage, then(onImage)),
                  if (onText case final f?)
                    (Icons.notes, l.scopeShareText, then(f)),
                  (Icons.movie_outlined, l.scopeShareVideo, then(onVideo)),
                ]),
                section(l.printTitle),
                _Tiles([
                  for (final c in const [
                    PrintContent.asIs,
                    PrintContent.lines,
                    PrintContent.faint,
                  ])
                    (
                      printContentIcon(c),
                      printContentLabel(l, c),
                      then(() => onPrint(c)),
                    ),
                ]),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: then(onPrintOptions),
                  icon: const Icon(Icons.tune),
                  label: Text(l.printOptions),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String printContentLabel(AppLocalizations l, PrintContent c) => switch (c) {
  PrintContent.asIs => l.printAsIs,
  PrintContent.lines => l.placeLines,
  PrintContent.faint => l.placeFaint,
  PrintContent.hidden => l.printHidden,
};

IconData printContentIcon(PrintContent c) => switch (c) {
  PrintContent.asIs => Icons.menu_book_outlined,
  PrintContent.lines => Icons.edit_outlined,
  PrintContent.faint => Icons.gradient,
  PrintContent.hidden => Icons.visibility_off_outlined,
};

class _Tiles extends StatelessWidget {
  const _Tiles(this.tiles);

  final List<(IconData, String, VoidCallback)> tiles;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens.colors;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, (icon, label, onTap)) in tiles.indexed) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: Material(
                color: Color.alphaBlend(
                  t.control.withValues(alpha: .10),
                  t.paper,
                ),
                borderRadius: BorderRadius.circular(14),
                child: Semantics(
                  button: true,
                  child: InkWell(
                    onTap: onTap,
                    borderRadius: BorderRadius.circular(14),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 68),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(icon, color: t.control),
                            const SizedBox(height: 4),
                            Text(
                              label,
                              textAlign: TextAlign.center,
                              style: TextStyle(color: t.ink, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
