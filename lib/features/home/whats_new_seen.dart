import 'package:shared_preferences/shared_preferences.dart';

/// The version whose notes the «what's new» sheet opens with. Raise it to
/// the released version when notes are added for it.
const whatsNewId = '2.2.2';

/// Where the last notes seen are remembered.
const whatsNewSeenKey = 'app.whatsNewSeen';

final _version = RegExp(r'^\d+(\.\d+)+$');

/// Orders two kept values by version. The ids used before versions
/// («build-42b», «2026-10-e») and no value at all come before any version.
int _compare(String? a, String? b) {
  List<int> parts(String? id) => id != null && _version.hasMatch(id)
      ? [for (final p in id.split('.')) int.parse(p)]
      : const [];
  final x = parts(a), y = parts(b);
  for (var i = 0; i < x.length || i < y.length; i++) {
    final d = (i < x.length ? x[i] : 0) - (i < y.length ? y[i] : 0);
    if (d != 0) return d;
  }
  return 0;
}

/// Whether the notes are still to be shown: the reader has used the app
/// before (the same test as the settings' `onboardingDone`) and has not
/// seen these notes, on whichever earlier version they come from.
bool shouldShowWhatsNew(SharedPreferences prefs) =>
    (prefs.getBool('settings.onboardingDone') ??
        prefs.containsKey(whatsNewSeenKey)) &&
    _compare(prefs.getString(whatsNewSeenKey), whatsNewId) < 0;

/// Marks the notes as seen: once they are on screen, and at the end of the
/// first run, so they never show for what a new reader meets anyway.
Future<void> markWhatsNewSeen(SharedPreferences prefs) async {
  await _raise(prefs, whatsNewId);
}

/// A backup's or another device's [seen] mark, taken only when it is newer
/// than this device's: an old backup never brings seen notes back.
/// Returns whether it was taken.
Future<bool> restoreWhatsNewSeen(SharedPreferences prefs, String seen) =>
    _raise(prefs, seen);

Future<bool> _raise(SharedPreferences prefs, String id) async {
  final kept = prefs.getString(whatsNewSeenKey);
  if (kept != null && _compare(id, kept) <= 0) return false;
  return prefs.setString(whatsNewSeenKey, id);
}
