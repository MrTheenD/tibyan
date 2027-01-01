import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import 'catchword_view.dart';
import 'illuminated_frame.dart';

/// The strip under the pages: the hizb quarter that starts on the page at
/// the start side (right in Arabic), the reading tools in the middle, and
/// the next page's first word at the end side.
///
/// There is one for the screen, outside the pager: it stays put while the
/// pages turn under it, and the screen gives it the page the pager has
/// settled on. A two-page spread has one strip, for both pages.
class ReadingBar extends StatelessWidget {
  const ReadingBar({
    super.key,
    required this.page,
    this.quarter,
    this.catchword,
    this.cutCatchword = false,
    this.tools,
  });

  /// The strip of [infos], the frame details of the pages on screen (right
  /// to left; null while loading): the latest quarter starting on them,
  /// and the catchword of the last one unless [showCatchword] is off
  /// (recitation mode and hifz tests, where it would give a word away).
  /// A cover has no details, only its [coverCatchword].
  factory ReadingBar.of(
    List<FrameInfo?> infos, {
    Key? key,
    required int page,
    bool showCatchword = true,
    String? coverCatchword,
    Widget? tools,
  }) {
    final quarter = [
      for (final i in infos)
        if (i != null && i.quarters.isNotEmpty) i.quarters.last.quarter,
    ].lastOrNull;
    final last = infos.lastOrNull;
    final word = showCatchword && (last?.hasCatchword ?? false);
    return ReadingBar(
      key: key,
      page: last?.page ?? page,
      quarter: quarter,
      catchword: !showCatchword
          ? null
          : word
          ? last!.catchword
          : coverCatchword,
      cutCatchword: word,
      tools: tools,
    );
  }

  /// Height of the strip.
  static const height = 26.0;

  /// The page the strip stands under (in a spread, the left one).
  final int page;

  /// The hizb quarter (1..240) starting on the page, named at the start.
  final int? quarter;

  /// The next page's first word.
  final String? catchword;

  /// The catchword is the page's own ([CatchwordView]: cut from the next
  /// page's image in the Shamarly edition), not a cover's plain text.
  final bool cutCatchword;

  /// The small reading tools, centred; none in elderly mode, where they
  /// are labelled buttons in the bottom controls.
  final Widget? tools;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens.colors;
    final l = AppLocalizations.of(context);
    final digits = NumberFormatter(Localizations.localeOf(context));
    final style = TextStyle(
      fontFamily: 'UthmanicHafs',
      fontSize: 15,
      height: 1.4,
      color: t.muted,
    );
    final word = catchword;
    final direction = Directionality.of(context);
    // A name or word too long for its room shrinks to it.
    Widget fit(Widget child, AlignmentDirectional at) =>
        FittedBox(fit: BoxFit.scaleDown, alignment: at, child: child);
    return SizedBox(
      height: height,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: CustomMultiChildLayout(
          delegate: _BarLayout(direction),
          children: [
            if (tools case final tools?)
              LayoutId(
                id: _BarPart.tools,
                // On the narrowest phones they shrink a little, to leave the
                // quarter its name.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(height: height, child: tools),
                ),
              ),
            if (cutCatchword || word != null)
              LayoutId(
                id: _BarPart.catchword,
                child: fit(
                  cutCatchword
                      ? CatchwordView(page: page, text: word, style: style)
                      : Text(
                          word!,
                          semanticsLabel: l.catchwordLabel(word),
                          style: style,
                        ),
                  AlignmentDirectional.centerEnd,
                ),
              ),
            if (quarter case final quarter?)
              LayoutId(
                id: _BarPart.quarter,
                child: LayoutBuilder(
                  builder: (context, box) {
                    final full = quarterName(l, digits, quarter);
                    final painter = TextPainter(
                      text: TextSpan(text: full, style: style),
                      textDirection: direction,
                      textScaler: MediaQuery.textScalerOf(context),
                      maxLines: 1,
                    )..layout();
                    // Its short name («٣/٤ الحزب ٢») where the full one
                    // would shrink too much to read.
                    final long = painter.width > box.maxWidth * 1.25;
                    painter.dispose();
                    return fit(
                      QuarterLabel(
                        text: long
                            ? hizbShort(
                                l,
                                digits,
                                (quarter - 1) ~/ 4 + 1,
                                quarter,
                              )
                            : full,
                        color: t.muted,
                      ),
                      AlignmentDirectional.centerStart,
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

enum _BarPart { quarter, tools, catchword }

/// The tools in the middle, moved aside only as far as the quarter's name
/// or the catchword needs, and those two in the room left: none of the
/// three ever lies on another.
class _BarLayout extends MultiChildLayoutDelegate {
  _BarLayout(this.direction);

  final TextDirection direction;

  /// Room kept between two of the parts.
  static const _gap = 6.0;

  /// Room left beside the tools for the quarter's name and the catchword.
  static const _names = 130.0;

  @override
  void performLayout(Size size) {
    final tools = hasChild(_BarPart.tools)
        ? layoutChild(
            _BarPart.tools,
            BoxConstraints(
              maxWidth: math.max(size.width - _names, size.width * 0.68),
              maxHeight: size.height,
            ),
          )
        : Size.zero;
    final sides = math.max(0.0, size.width - tools.width);
    double room(double width) => width == 0 ? 0 : width + _gap;
    final word = hasChild(_BarPart.catchword)
        ? layoutChild(
            _BarPart.catchword,
            BoxConstraints(
              // Less than half: the name is the longer of the two.
              maxWidth: math.max(0, sides * 0.4 - _gap),
              maxHeight: size.height,
            ),
          )
        : Size.zero;
    final name = hasChild(_BarPart.quarter)
        ? layoutChild(
            _BarPart.quarter,
            BoxConstraints(
              maxWidth: math.max(0, sides - room(word.width) - _gap),
              maxHeight: size.height,
            ),
          )
        : Size.zero;
    // From the start side: the name, the tools, the word.
    final least = room(name.width);
    final most = math.max(least, sides - room(word.width));
    void place(_BarPart part, double start, Size s) {
      if (!hasChild(part)) return;
      positionChild(
        part,
        Offset(
          direction == TextDirection.ltr ? start : size.width - start - s.width,
          (size.height - s.height) / 2,
        ),
      );
    }

    place(_BarPart.quarter, 0, name);
    place(_BarPart.tools, (sides / 2).clamp(least, most), tools);
    place(_BarPart.catchword, size.width - word.width, word);
  }

  @override
  bool shouldRelayout(_BarLayout old) => old.direction != direction;
}
