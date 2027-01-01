import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/prayer_settings.dart' show PrayerKind;

/// Shows the full-screen adhan one at a time. After a long idle (the
/// computer asleep, the app in the tray) several adhans can come due
/// together — the timer, a notification tap, the launch link — and each
/// used to push its own screen, so they piled up and had to be closed one
/// by one. Only the latest due adhan is shown; an earlier one it replaces
/// is named on it as missed (`missed`/`missedAt` in the link).
class AdhanPresenter {
  AdhanPresenter({required this.show});

  /// Opens [location] over home (replacing what is there).
  final Future<void> Function(String location) show;

  /// The adhan on screen or about to be.
  ({PrayerKind prayer, DateTime? at})? _current;
  ({PrayerKind prayer, DateTime at})? _missed;
  String? _queued;
  bool _busy = false;

  /// An adhan is on screen, or on its way there.
  bool get showing => _current != null;

  @visibleForTesting
  ({PrayerKind prayer, DateTime at})? get missed => _missed;

  /// The address of the scene for [prayer] at [at], [base] its route.
  static String location(
    String base,
    PrayerKind prayer,
    DateTime? at, {
    ({PrayerKind prayer, DateTime at})? missed,
    String? extra,
  }) {
    final q = <String>[
      'p=${prayer.name}',
      if (at != null) 'at=${at.millisecondsSinceEpoch}',
      if (missed != null) ...[
        'missed=${missed.prayer.name}',
        'missedAt=${missed.at.millisecondsSinceEpoch}',
      ],
      ?extra,
    ];
    return '$base?${q.join('&')}';
  }

  /// Shows the adhan of [prayer] at [at]. An older adhan than the one
  /// shown is not stacked: it is only recorded as missed.
  Future<void> present(
    String base,
    PrayerKind prayer,
    DateTime? at, {
    String? extra,
  }) async {
    final cur = _current;
    if (cur != null && at != null) {
      final curAt = cur.at;
      if (curAt != null && curAt.isAtSameMomentAs(at)) return;
      if (curAt != null && at.isBefore(curAt)) {
        // A late tap on an earlier alert: the newer scene stays.
        _missed ??= (prayer: prayer, at: at);
        return;
      }
      if (curAt != null) _missed = (prayer: cur.prayer, at: curAt);
    }
    _current = (prayer: prayer, at: at);
    _queued = location(base, prayer, at, missed: _missed, extra: extra);
    if (_busy) return;
    _busy = true;
    try {
      while (_queued != null) {
        final next = _queued!;
        _queued = null;
        await show(next);
      }
    } finally {
      _busy = false;
    }
  }

  /// The scene of [at] left (closed, or the adhan ended). A scene that a
  /// newer one replaced changes nothing.
  void closed(DateTime? at) {
    final cur = _current;
    if (cur == null) return;
    final same = cur.at == null
        ? at == null
        : at != null && cur.at!.isAtSameMomentAs(at);
    if (!same) return;
    _current = null;
    _missed = null;
  }

  static AdhanPresenter? instance;
}
