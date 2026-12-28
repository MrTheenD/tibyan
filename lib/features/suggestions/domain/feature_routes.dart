import 'signals.dart';

/// The features a screen at [location] counts as used (`feature_usage`),
/// for «اكتشف تبيان» and the surah journey. Only places, never content.
List<String> featuresAt(Uri location) {
  final q = location.queryParameters;
  final s = int.tryParse(q['s'] ?? '');
  return switch (location.path) {
    '/mushaf/tafsir' => [
      FeatureId.tafsir,
      if (s != null) FeatureId.tafsirSurah(s),
    ],
    '/prayer/qibla' => [FeatureId.qibla],
    '/prayer/qibla/places' => [FeatureId.qiblaPlaces],
    '/tasmee/session' => [FeatureId.tasmee],
    '/adhkar' => [
      q['tab'] == 'evening' ? FeatureId.adhkarEvening : FeatureId.adhkarMorning,
    ],
    '/downloads' when q['section'] == 'tafsir' => [FeatureId.tafsirDownloads],
    '/settings/section/appearance' => [FeatureId.looks],
    '/settings/sync' => [FeatureId.sync],
    _ => const [],
  };
}
