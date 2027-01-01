import 'package:flutter/widgets.dart';

/// Where what lies over the pages (the zoom buttons) learns the place of
/// each page's text, to keep off it.
class PageTextScope extends InheritedWidget {
  const PageTextScope({super.key, required this.report, required super.child});

  /// The text's block, its verse markers with it: `rect` in `from`'s own
  /// box, null when it has none or is gone.
  final void Function(BuildContext from, Rect? rect) report;

  static PageTextScope? of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<PageTextScope>();

  @override
  bool updateShouldNotify(PageTextScope old) => false;
}
