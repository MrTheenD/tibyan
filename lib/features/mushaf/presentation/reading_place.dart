import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/user_database.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../mushaf_providers.dart';

/// The reading screens on the stack (the page view, «آية آية», the
/// continuous view), the one on top last.
///
/// A jump (the search, the index, a bookmark, a link …) opens a *visit*:
/// the reader looks around and the place «تابع القراءة» opens stays where
/// it was, however many pages are turned, until «تابع من هنا».
class ReadingPlaces extends ChangeNotifier {
  final _open = <ReadingPlace>[];

  /// The visits whose [VisitBar] the reader closed.
  final _closed = <int>{};
  var _lastVisit = 0;

  /// The reading screen on top is on a visit.
  bool get visitingOnTop => _open.isNotEmpty && _open.last.visiting;

  /// The visit of the reading screen on top, for the view that opens from
  /// it (see [ReadingPlace.visitId]).
  int? get visitOnTop => visitingOnTop ? _open.last.visitId : null;

  void _close(int visit) {
    if (_closed.add(visit)) notifyListeners();
  }
}

/// One reading screen's place in [ReadingPlaces].
class ReadingPlace {
  ReadingPlace(this._places, {this.visiting = false, int? visitId})
    : _visitId = visitId ?? ++_places._lastVisit {
    _places._open.add(this);
  }

  final ReadingPlaces _places;

  /// A visit: the saved position stays where it is.
  bool visiting;

  /// The visit this is. Each jump is a new one; another view opened from
  /// this one is given its number (`vid=` in the route), so the bar closed
  /// in one of them is closed in all.
  int get visitId => _visitId;
  int _visitId;

  /// A jump made on this screen, or ([visitId]) a visit carried to it.
  void startVisit([int? visitId]) {
    visiting = true;
    _visitId = visitId ?? ++_places._lastVisit;
  }

  /// «أغلق»: [VisitBar] is hidden for the rest of this visit. Still a visit
  /// in everything else: the saved position stays.
  bool get barClosed => _places._closed.contains(_visitId);
  void closeBar() => _places._close(_visitId);

  /// Tells of a bar closed.
  Listenable get changes => _places;

  /// What the route of another view adds to stay in this visit.
  String get visitQuery => visiting ? '&jump=1&vid=$_visitId' : '';

  /// The saved position was moved by another reading screen (one opened
  /// over this one): this one shows an older place.
  bool behind = false;

  /// Whether this screen may move the saved position: not on a visit, nor
  /// while a visit is open over it (a recitation heard there turns the
  /// pages under it too).
  bool get maySave {
    final at = _places._open.indexOf(this);
    return at >= 0 && !_places._open.skip(at).any((p) => p.visiting);
  }

  /// No other reading screen is open.
  bool get alone => _places._open.length == 1;

  /// This screen moved the saved position (or went back to it).
  void moved() {
    for (final p in _places._open) {
      p.behind = p != this;
    }
  }

  void dispose() => _places._open.remove(this);
}

final readingPlacesProvider = Provider<ReadingPlaces>((ref) {
  final places = ReadingPlaces();
  ref.onDispose(places.dispose);
  return places;
});

/// The saved position, and its page in the edition being read; null while
/// nothing is saved.
Future<({ReadingPositionRow row, int page})?> savedPlace(
  ProviderContainer container,
) async {
  final row = await container.read(userDatabaseProvider).position();
  if (row == null) return null;
  final page = row.edition == container.read(editionProvider).name
      ? row.page
      : await container.read(versePageProvider((row.surah, row.ayah)).future);
  return (row: row, page: page);
}

/// Under the page while the reader is on a visit: «موضعك محفوظ · ارجع
/// لموضعي · تابع من هنا · أغلق». It takes its own room, so it never lies over
/// the text, the reading bar or the player; closed, it takes none.
class VisitBar extends StatelessWidget {
  const VisitBar({
    super.key,
    required this.onReturn,
    required this.onContinue,
    required this.onClose,
  });

  /// Back to the saved position.
  final VoidCallback onReturn;

  /// The place on screen becomes the reading position.
  final VoidCallback onContinue;

  /// Only hides the bar ([ReadingPlace.closeBar]).
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens.colors;
    final theme = Theme.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final kept = TextStyle(fontSize: 12.5, height: 1.3, color: t.ink);
    const pad = 10.0, closePad = 16.0;

    double wide(String s, TextStyle? style) {
      final p = TextPainter(
        text: TextSpan(text: s, style: style),
        textDirection: Directionality.of(context),
        textScaler: scaler,
      )..layout();
      final width = p.width;
      p.dispose();
      return width.ceilToDouble();
    }

    double button(String s, ButtonStyle? themed, double pad) => math.max(
      48,
      wide(
            s,
            (themed?.textStyle?.resolve(const {}) ?? theme.textTheme.labelLarge)
                ?.copyWith(fontSize: 13),
          ) +
          2 * pad +
          2,
    );

    Widget quiet(String label, String hint, VoidCallback onPressed) => _Hinted(
      hint: hint,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: t.control,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: pad),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13),
        ),
      ),
    );
    final buttons = [
      quiet(l.visitBack, l.visitBackHint, onReturn),
      quiet(l.visitContinue, l.visitContinueHint, onContinue),
      _Hinted(
        hint: l.visitCloseHint,
        child: FilledButton(
          onPressed: onClose,
          style: FilledButton.styleFrom(
            minimumSize: const Size(48, 40),
            padding: const EdgeInsets.symmetric(horizontal: closePad),
            tapTargetSize: MaterialTapTargetSize.padded,
            visualDensity: VisualDensity.standard,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            l.visitClose,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13),
          ),
        ),
      ),
    ];

    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Container(
          margin: const EdgeInsets.fromLTRB(8, 2, 8, 4),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: t.paper,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: t.border),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: LayoutBuilder(
              builder: (context, box) {
                final needed =
                    button(l.visitBack, theme.textButtonTheme.style, pad) +
                    button(l.visitContinue, theme.textButtonTheme.style, pad) +
                    button(
                      l.visitClose,
                      theme.filledButtonTheme.style,
                      closePad,
                    );
                // Large text on a phone: the buttons go on to a second row,
                // each label at its full size.
                if (needed > box.maxWidth) {
                  return Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 4,
                    children: buttons,
                  );
                }
                // «موضعك محفوظ» on one line or two, where there is room for
                // it: «ارجع لموضعي» says by itself that the place is kept.
                final style = DefaultTextStyle.of(context).style.merge(kept);
                final longest = l.visitKept
                    .split(' ')
                    .map((w) => wide(w, style))
                    .reduce(math.max);
                const icon = 6 + 18 + 6;
                final one = needed + icon + wide(l.visitKept, style) + 2;
                final two = needed + icon + longest + 2;
                final says =
                    one <= box.maxWidth ||
                    // Two lines, and no more, at the ordinary text size.
                    (l.visitKept.split(' ').length == 2 &&
                        two <= box.maxWidth &&
                        2 * scaler.scale(12.5) * 1.3 <= 48);
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (says) ...[
                      const SizedBox(width: 6),
                      Icon(
                        Icons.bookmark_added_outlined,
                        size: 18,
                        color: t.control,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(l.visitKept, maxLines: 2, style: kept),
                      ),
                    ],
                    ...buttons,
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// A button read together with what it does.
class _Hinted extends StatelessWidget {
  const _Hinted({required this.hint, required this.child});

  final String hint;
  final Widget child;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(hint: hint, child: child),
  );
}
