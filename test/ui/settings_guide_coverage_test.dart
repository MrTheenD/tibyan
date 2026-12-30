import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Every place that sends the reader to the system settings (or to a
/// permission) also offers the «كيف؟» guide.
void main() {
  test('every system-settings entry point has a guide', () {
    final opens = RegExp(
      r'\.(openNotificationSettings|openChannelSettings|openBatterySettings|'
      r'requestExact|requestFullScreen|openDeviceSettings|'
      r'openAppSystemSettings)\(|fixAdhanProblem\(|onOpenSettings\b|'
      r'prayerLocateFailed\b|qiblaCameraDenied\b|prayerNotifDenied\b',
    );
    final guide = RegExp(
      r'SettingsGuideButton|buildSettingsGuide|AdhanGuideButton|'
      r'showLocationGuide|showSettingsGuide',
    );
    // Where the links are defined, not offered.
    const defs = {
      'lib/features/prayer/services/prayer_native.dart',
      'lib/features/suggestions/presentation/adhan_fix.dart',
      'lib/core/ui/settings_guides.dart',
      'lib/features/tasmee/data/tasmee_backend.dart',
      // fixAdhkarProblem holds the links; AdhkarHealthRow has the «كيف؟» button.
      'lib/features/adhkar/domain/adhkar_health.dart',
      // Passes its opener to the recording panel, which has the guide.
      'lib/features/tasmee/presentation/tasmee_session_screen.dart',
    };
    final missing = <String>[];
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      if (f.path.startsWith('lib/l10n/') || defs.contains(f.path)) continue;
      final s = f.readAsStringSync();
      if (opens.hasMatch(s) && !guide.hasMatch(s)) missing.add(f.path);
    }
    expect(missing, isEmpty);
  });
}
