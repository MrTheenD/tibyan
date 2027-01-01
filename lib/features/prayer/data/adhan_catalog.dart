import 'package:flutter/foundation.dart';

import '../../../l10n/app_localizations.dart';

/// Where the adhan recordings are kept: one folder per muezzin with
/// `full.m4a`, `short.m4a` (under 30 s),
/// `short.caf` (the same cut as PCM, the Apple notification sound) and
/// `photo.jpg`; a muezzin with a Fajr recording ([Muezzin.hasFajr]) has
/// the same three sounds again as `fajr_…`; `extras/` holds the
/// after-prayer dua. One `SHA256SUMS` lists every file. Nothing is bundled
/// with the app.
const adhanBaseUrl = 'https://tibyan.ahmedhelal.dev/mirror/packs/adhan/v1';

/// The licence of every recording in the library.
const adhanLicense = 'CC BY-NC-SA 4.0';
const adhanLicenseUrl = 'https://creativecommons.org/licenses/by-nc-sa/4.0/';

@immutable
class Muezzin {
  const Muezzin(this.slug, this.arabic, this.english, {this.hasFajr = false});

  /// The device slug (the server folder for the adhan; for the adhkar
  /// reciters it carries [dhikrPrefix], see [serverFolderOf]).
  final String slug;
  final String arabic;
  final String english;

  /// He has a recording of the Fajr adhan («الصلاة خير من النوم») on the
  /// server: it plays at Fajr by itself, and only then.
  final bool hasFajr;

  String name(bool arabicUi) => arabicUi ? arabic : english;
}

/// The library, in the order shown. Names as the recordings' folders give
/// them; Sheikh Muhammad Refaat is the default.
const muezzins = [
  Muezzin('refaat', 'محمد رفعت', 'Muhammad Refaat'),
  Muezzin('ali_mahmoud', 'علي محمود', 'Ali Mahmoud'),
  Muezzin('minshawi', 'محمد صديق المنشاوي', 'Muhammad Siddiq al-Minshawi'),
  Muezzin('mm_ramadan', 'محمد محمود رمضان', 'Muhammad Mahmoud Ramadan'),
  Muezzin('mustafa_ismail', 'مصطفى إسماعيل', 'Mustafa Ismail'),
  Muezzin(
    'abdulbasit',
    'عبد الباسط عبد الصمد',
    'Abdul Basit Abdul Samad',
    hasFajr: true,
  ),
  Muezzin('bahtimi', 'كامل يوسف البهتيمي', 'Kamel Youssef al-Bahtimi'),
  Muezzin('tobar', 'نصر الدين طوبار', 'Nasr al-Din Tobar', hasFajr: true),
  Muezzin('fashni', 'طه الفشني', 'Taha al-Fashni', hasFajr: true),
  Muezzin('banna', 'محمود علي البنا', 'Mahmoud Ali al-Banna'),
  Muezzin('omran', 'محمد عمران', 'Muhammad Omran'),
  Muezzin('gazy', 'محمد جازي', 'Muhammad Gazy', hasFajr: true),
  Muezzin('ali_mulla', 'أحمد علي ملا', 'Ahmed Ali Mulla', hasFajr: true),
];

Muezzin muezzinOf(String slug) =>
    muezzins.firstWhere((m) => m.slug == slug, orElse: () => muezzins.first);

/// The files a muezzin's download fetches. The Apple platforms take the
/// PCM cut for their notification sound; the others play the m4a cut.
List<String> adhanFilesFor({required bool apple}) => [
  'full.m4a',
  'short.m4a',
  if (apple) 'short.caf',
  'photo.jpg',
];

/// The Fajr counterpart of one of a muezzin's sounds.
String fajrFileName(String usual) => 'fajr_$usual';

/// What a muezzin with a Fajr recording has besides [adhanFilesFor].
List<String> fajrFilesFor({required bool apple}) => [
  for (final f in adhanFilesFor(apple: apple))
    if (f != 'photo.jpg') fajrFileName(f),
];

/// The muezzins with a Fajr recording.
final fajrMuezzinSlugs = {
  for (final m in muezzins)
    if (m.hasFajr) m.slug,
};

/// The after-prayer dua (Sheikh al-Sha'rawi), downloaded with the first
/// adhan when the reader turns it on.
const duaSlug = 'extras';

/// Sheikh al-Sha'rawi's photo (public domain), bundled with the app so
/// the dua always shows it, even offline.
const shaarawyPhotoAsset = 'assets/prayer/shaarawy.jpg';
List<String> duaFilesFor({required bool apple}) => [
  'dua_shaarawy.m4a',
  if (apple) 'dua_shaarawy.caf',
];

/// «الصلاة على النبي» (Sheikh al-Minshawi), downloaded when the reader
/// turns its reminder on. Kept in the server's `extras/` folder beside
/// the dua; a download of its own.
const salawatSlug = 'salawat';
List<String> salawatFilesFor({required bool apple}) => [
  'salawat_minshawi.m4a',
  if (apple) 'salawat_minshawi.caf',
];

/// The server (and device) folder of a download.
String adhanFolderOf(String slug) => slug == salawatSlug ? duaSlug : slug;

/// «أذكار وإبتهالات»: the recitations of the adhkar library, on the server
/// under `packs/adhkar/v1/<folder>/` with the same file names as a muezzin.
/// Their slugs carry [dhikrPrefix] on the device, so a reciter who is also
/// a muezzin (Fashni, Omran…) keeps two folders.
const adhkarBaseUrl = 'https://tibyan.ahmedhelal.dev/mirror/packs/adhkar/v1';
const dhikrPrefix = 'dhikr_';

/// The adhkar library, in the order shown.
const dhikrReciters = [
  Muezzin('dhikr_fashni', 'طه الفشني', 'Taha al-Fashni'),
  Muezzin(
    'dhikr_abdulbasit',
    'عبد الباسط عبد الصمد',
    'Abdul Basit Abdul Samad',
  ),
  Muezzin('dhikr_omran', 'محمد عمران', 'Muhammad Omran'),
  Muezzin('dhikr_naqshbandi', 'سيد النقشبندي', 'Sayed al-Naqshbandi'),
  Muezzin('dhikr_bahtimi', 'كامل يوسف البهتيمي', 'Kamel Youssef al-Bahtimi'),
  Muezzin('dhikr_dosari', 'ياسر الدوسري', 'Yasser al-Dosari'),
];

bool isDhikrSlug(String slug) => slug.startsWith(dhikrPrefix);

/// The salawat's reciters the user can pick (with the adhan and the
/// salawat reminder): Minshawi, then the library. The dua is never here.
final salawatReciterSlugs = [salawatSlug, ...dhikrSlugs];

/// A salawat reciter id as stored: a known one as it is; anything else (an
/// old or unknown id, a broken value, null) becomes the default, Minshawi.
/// An unknown id never names or plays another sheikh's recording.
String normalizeSalawatReciter(String? slug) =>
    slug != null && salawatReciterSlugs.contains(slug) ? slug : salawatSlug;

/// The sheikh of a salawat reciter: Minshawi for his salawat, else the
/// library's reciter (as the adhan's muezzin). An unknown id is Minshawi's,
/// the same as the file that plays for it.
Muezzin salawatReciterOf(String slug) {
  final id = normalizeSalawatReciter(slug);
  return id == salawatSlug
      ? muezzinOf('minshawi')
      : dhikrReciters.firstWhere((m) => m.slug == id);
}

/// The chosen salawat reciter's name, as the alerts name him.
String salawatReciterName(AppLocalizations l, String slug, bool arabic) =>
    salawatReciterOf(slug).name(arabic);

/// The recording of [slug] played as the salawat: Minshawi's clip, or the
/// ≤30 s clip of a library reciter (its `short.m4a`).
String salawatFileName(String slug) =>
    isDhikrSlug(slug) ? 'short.m4a' : 'salawat_minshawi.m4a';

/// The Apple notification cut (≤30 s .caf) of [slug]'s salawat.
String salawatAppleFileName(String slug) =>
    isDhikrSlug(slug) ? 'short.caf' : 'salawat_minshawi.caf';

/// Each library reciter's slug, in the order shown.
final dhikrSlugs = [for (final m in dhikrReciters) m.slug];

/// The base URL a slug's files come from.
String baseUrlOf(String slug) =>
    isDhikrSlug(slug) ? adhkarBaseUrl : adhanBaseUrl;

/// The folder on the server (the device folder keeps the prefix).
String serverFolderOf(String slug) => isDhikrSlug(slug)
    ? slug.substring(dhikrPrefix.length)
    : adhanFolderOf(slug);

/// Muezzins who are also reciters in the bundled library
/// (`assets/reciters/<id>.webp`): their photo shows even offline, and
/// Sheikh al-Minshawi's shows with the salawat.
const _bundledMuezzinPhotos = {
  'minshawi': 1,
  'abdulbasit': 3,
  'banna': 4,
  'mustafa_ismail': 5,
};

/// The bundled photo of a muezzin, or null when the app has none.
String? muezzinPhotoAsset(String slug) {
  final id = _bundledMuezzinPhotos[slug];
  return id == null ? null : 'assets/reciters/$id.webp';
}

/// Parses a `SHA256SUMS` file: `<hex>  <path>` per line.
Map<String, String> parseSums(String text) {
  final out = <String, String>{};
  for (final line in text.split('\n')) {
    final m = RegExp(r'^([0-9a-fA-F]{64})\s+\*?(.+)$').firstMatch(line.trim());
    if (m != null) out[m.group(2)!.trim()] = m.group(1)!.toLowerCase();
  }
  return out;
}
