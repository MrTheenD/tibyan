import '../../tasmee/data/model_manifest.dart';
import 'credits_registry.dart';

/// How each source is named in the interface, in Arabic and English:
/// title, publisher, licence and credit line. The wording lives in
/// assets/config/credits.json (bundled) and may be updated from our server
/// without a release (credits_service.dart). A source's published notice
/// (for example Tanzil's) is never translated; it is shown exactly as
/// published.
export 'credits_registry.dart' show SourceText, Credits, resolveCredit;

/// Sources that are not in content.db (bundled with the app), listed after
/// the database's own: key, link and version.
const bundledSources = [
  (
    key: 'kfgqpc-qcf4-surah-names',
    url: 'https://github.com/nuqayah/qpc-fonts/tree/8a4f39d563ea69c994416a1692827e38156c548d/mushaf-v4-hafs',
    version: '8a4f39d563ea69c994416a1692827e38156c548d',
  ),
  (
    key: 'quran-assets',
    url: 'https://github.com/quran-ws/quran-assets',
    version: 'd4cae845c9aae1fbe56ee69d04bc7d8964419373',
  ),
  (
    key: 'multilingual-e5-small',
    url: 'https://huggingface.co/intfloat/multilingual-e5-small',
    version: '614241f622f53c4eeff9890bdc4f31cfecc418b3',
  ),
  // «الأذكار»: bundled verbatim (assets/adhkar, checked by SHA256SUMS).
  (
    key: 'seen-arabic-adhkar',
    url: 'https://github.com/Seen-Arabic/Morning-And-Evening-Adhkar-DB',
    version: '39d422fb3e3a',
  ),
  // I'rab and sarf in the word study (assets/word_grammar); the version is
  // the start of quran.db's SHA-256.
  (
    key: 'tafsir-center-quran-db',
    url: 'https://huggingface.co/datasets/tafsircenter/tafsir-mcp-data',
    version: '10e61f615ab5',
  ),
  (key: 'hisn-almuslim', url: 'https://www.hisnmuslim.com', version: '1436 AH'),
  // The tasmee's model (downloaded on first use, not bundled): credited
  // here, in one place, rather than on the tasmee screens.
  (
    key: 'nvidia-stt-ar-fastconformer',
    url: 'https://huggingface.co/nvidia/stt_ar_fastconformer_hybrid_large_pcd_v1.0',
    version: '7f32349',
  ),
];

/// Who took each reciter photo in assets/reciters and under what licence,
/// as Wikimedia Commons records it (assets/reciters/README.md). A null
/// author is unknown. Photos whose licence does not let us ship them are
/// not listed (docs/MISSING_DATA.md).
const reciterPhotoCredits = [
  (
    reciter: 1,
    author: null,
    license: 'Public domain',
    url: 'https://commons.wikimedia.org/wiki/File:Elminshwey.jpg',
  ),
  (
    reciter: 2,
    author: 'Zubairkhan1',
    license: 'Public domain',
    url: 'https://commons.wikimedia.org/wiki/File:Hussary.jpg',
  ),
  (
    reciter: 3,
    author: 'Prasar Bharati (India)',
    license: 'GODL-India',
    url: 'https://commons.wikimedia.org/wiki/File:Abdul_Basit_Abdul_Samad_at_Centenary_Celebration_Of_Darul_Uloom_Deoband_1980.jpg',
  ),
  (
    reciter: 5,
    author: null,
    license: 'Public domain',
    url: 'https://commons.wikimedia.org/wiki/File:Mustafa_Ismail_(1).jpg',
  ),
  (
    reciter: 10,
    author: 'MAL MALDIVE',
    license: 'CC BY-SA 4.0',
    url: 'https://commons.wikimedia.org/wiki/File:Yasser_Al-Dosari_(cropped).jpg',
  ),
  (
    reciter: 11,
    author: "Prime Minister's Office (India)",
    license: 'GODL-India',
    url: 'https://commons.wikimedia.org/wiki/File:Abdul-Rahman_Al-Sudais_(Cropped,_2011).jpg',
  ),
  (
    reciter: 12,
    author: 'quranic.ru',
    license: 'Copyrighted free use',
    url: 'https://commons.wikimedia.org/wiki/File:Мишари_Рашид.jpg',
  ),
  (
    reciter: 13,
    author: 'الشيخ هيثم الدخين',
    license: 'CC BY-SA 4.0',
    url: 'https://commons.wikimedia.org/wiki/File:Saad_al_Ghamdi.jpg',
  ),
  (
    reciter: 15,
    author: 'وليد أيوب',
    license: 'CC BY-SA 3.0',
    url: 'https://commons.wikimedia.org/wiki/File:Maher_Al_Mueaqly.png',
  ),
];

/// Reciters whose photo is a Creative Commons–licensed photo without a
/// per-photo credit line (assets/reciters/README.md).
const reciterPhotosWithPermission = [
  16,
  102,
  103,
  104,
  105,
  112,
  113,
  122,
  123,
  131,
  132,
];

/// The interface text of a source, or null for one not listed here (it is
/// then shown as stored).
SourceText? sourceText(String key, String languageCode) {
  final entry = Credits.entry(key);
  if (entry == null) return null;
  final t = entry.of(languageCode);
  return (
    title: t.title,
    publisher: t.publisher,
    license: t.license,
    credit: resolveCredit(
      t.credit,
      languageCode,
      version: entry.editionVersion,
      link: entry.url,
    ),
  );
}

/// The credit line of [key] with [version] (or the source's own edition)
/// and [link] in place; null for a source not listed.
String? creditLine(
  String key,
  String languageCode, {
  String? version,
  String? link,
}) {
  final entry = Credits.entry(key);
  if (entry == null) return null;
  return resolveCredit(
    entry.of(languageCode).credit,
    languageCode,
    version:
        Credits.remoteEntry(key)?.editionVersion ??
        version ??
        entry.editionVersion,
    link: link ?? entry.url,
  );
}

/// The key of the tasmee's recognition model in [bundledSources].
const recitationModelSourceKey = 'nvidia-stt-ar-fastconformer';

/// The recognition model as About › Sources shows it: what the INSTALLED
/// model's manifest says (its version, licence, published attribution and
/// any `credits`), or the static entry when no model is installed.
/// [published] is the manifest's attribution exactly as published (shown
/// untranslated); [credits] are the extra names in the interface language.
({
  SourceText text,
  String version,
  bool installed,
  String? published,
  List<String> credits,
})
recitationModelSource(ModelManifest? installed, String languageCode) {
  final named = sourceText(recitationModelSourceKey, languageCode)!;
  final fallbackVersion = bundledSources
      .firstWhere((s) => s.key == recitationModelSourceKey)
      .version
      .substring(0, 7);
  if (installed == null) {
    return (
      text: named,
      version: fallbackVersion,
      installed: false,
      published: null,
      credits: const [],
    );
  }
  var credits = installed.credits;
  final attribution = installed.attribution;
  // A version trained on the volunteers' recitations names them in its
  // attribution even before its manifest carries `credits`.
  if (credits.isEmpty &&
      attribution != null &&
      attribution.contains('Tibyan volunteers')) {
    credits = const [ModelCredit(ar: 'متطوعو تبيان', en: 'Tibyan volunteers')];
  }
  final license = installed.license == 'CC-BY-4.0'
      ? named.license
      : installed.license;
  return (
    text: (
      title: named.title,
      publisher: named.publisher,
      license: license,
      credit: named.credit,
    ),
    version: installed.version,
    installed: true,
    published: attribution,
    credits: [for (final c in credits) c.name(languageCode)],
  );
}
