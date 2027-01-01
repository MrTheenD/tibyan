import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:ui' show Rect;

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart' show setEquals;
import 'package:path/path.dart' as p;

import '../../../core/db/content_database.dart';
import 'pack_ink_fixes.dart';
import 'riwaya_quarters.dart';

/// A verse identified by surah and number, in some riwaya's count.
typedef RiwayaKey = ({int surah, int ayah});

/// One verse of a riwaya edition, as printed.
class RiwayaVerse {
  const RiwayaVerse({
    required this.surah,
    required this.ayah,
    required this.page,
    required this.juz,
    required this.hafsFrom,
    required this.hafsTo,
    required this.text,
  });

  final int surah;
  final int ayah;

  /// Page where the verse starts.
  final int page;

  /// Juz (1..30). In [RiwayaData.verses], by the printed division (see
  /// [riwayaQuarterStarts]).
  final int juz;

  RiwayaVerse _inJuz(int juz) => juz == this.juz
      ? this
      : RiwayaVerse(
          surah: surah,
          ayah: ayah,
          page: page,
          juz: juz,
          hafsFrom: hafsFrom,
          hafsTo: hafsTo,
          text: text,
        );

  /// The Hafs verses of the same surah this verse covers, [hafsFrom] to
  /// [hafsTo]; both 0 when it covers none.
  final int hafsFrom;
  final int hafsTo;

  /// The KFGQPC text of the riwaya, verbatim, for the riwaya's own font.
  final String text;

  RiwayaKey get key => (surah: surah, ayah: ayah);

  /// The Hafs verses this verse covers, in order.
  List<RiwayaKey> get hafs => [
    if (hafsFrom > 0)
      for (var a = hafsFrom; a <= hafsTo; a++) (surah: surah, ayah: a),
  ];
}

/// Line cuts and the marks that cross them, for one page.
class RiwayaPageLines {
  const RiwayaPageLines(this.cuts, this.overflow);

  final List<double> cuts;

  /// (line, outline) of each mark that crosses a cut.
  final List<(int, String)> overflow;
}

/// The letters of a word, each with its signs.
typedef _Letters = List<(String, Set<int>)>;

/// The words beside a word in its verse, in a riwaya and in Hafs; null at the
/// verse's ends.
typedef _Around = ({
  _Letters? ownBefore,
  _Letters? hafsBefore,
  _Letters? ownAfter,
  _Letters? hafsAfter,
});

/// A riwaya edition's verses, verse map and page geometry, read from its
/// page pack (`riwaya.json.xz`, built by tools/build_riwaya_packs.py).
///
/// Its verses are numbered by the riwaya's own count. [toHafs] and
/// [fromHafs] go between that count and Hafs's, from the map in the pack
/// (worked out from the KFGQPC texts of both riwayat, and checked against
/// Quranpedia's published map).
class RiwayaData {
  RiwayaData({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.pageCount,
    required this.firstLine,
    required this.pitch,
    required this.openingInk,
    required this.openingBody,
    required this.fontFile,
    required this.surahCounts,
    required this.surahStartPages,
    required List<RiwayaVerse> verses,
    required this.polygonsByPage,
    required this.linesByPage,
    this.wordBoxesByPage = const {},
    this.packQuarterStarts = const [],
    this.inkFixes = const {},
    this.inkCues = const {},
  }) {
    // A riwaya built into the app keeps the app's own table.
    final quarterStarts = riwayaQuarterStarts(id) ?? packQuarterStarts;
    var quarter = 0;
    for (var i = 0; i < verses.length; i++) {
      final v = verses[i];
      while (quarter < quarterStarts.length &&
          _notAfter(quarterStarts[quarter], v)) {
        quarter++;
      }
      _quarters.add(quarter);
      // The packs carry the juz of the KFGQPC data files, which starts a
      // few verses before the printed sign in al-Duri's juz 11 and 26 and
      // Qalun's 20 and 22. The print is followed.
      this.verses.add(quarter == 0 ? v : v._inJuz((quarter - 1) ~/ 8 + 1));
      _index[v.key] = i;
      (_byPage[v.page] ??= []).add(i);
      for (var h = v.hafsFrom; h > 0 && h <= v.hafsTo; h++) {
        final k = (surah: v.surah, ayah: h);
        _fromHafs.putIfAbsent(k, () => v.key);
        _hafsCovers[k] = (_hafsCovers[k] ?? 0) + 1;
      }
    }
  }

  final String id;
  final String nameAr;
  final String nameEn;
  final int pageCount;

  /// Line grid of the pages (page units): first line centre and pitch.
  final double firstLine;
  final double pitch;

  /// Pages 1 and 2: the ink of their text block, and the block without its
  /// printed surah header.
  final List<Rect> openingInk;
  final List<Rect> openingBody;

  /// The riwaya's KFGQPC font, a file in the pack.
  final String fontFile;

  /// Verses per surah, and the page of each surah's first verse (1..114).
  final List<int> surahCounts;
  final List<int> surahStartPages;
  final verses = <RiwayaVerse>[];

  /// Verse outlines and line cuts, by page.
  final Map<int, List<AyahPolygonRow>> polygonsByPage;
  final Map<int, RiwayaPageLines> linesByPage;

  /// The box of each word, by page, keyed by (surah, verse, word) in the
  /// riwaya's count, in page units (`words.json.xz`, from
  /// tools/build_riwaya_word_boxes.py). Empty for a pack built before the
  /// word boxes (v1).
  final Map<int, Map<(int, int, int), Rect>> wordBoxesByPage;

  /// First verse of each hizb quarter as the pack gives it (`quarters`):
  /// used for a riwaya the app has no table of ([riwayaQuarterStarts]).
  final List<(int, int)> packQuarterStarts;

  /// The pack's ink fixes (`ink_fixes.json.xz`), by page (edition/page).
  final Map<String, String> inkFixes;

  /// The pack's cues of the verses' first words (`ink_cues.json.xz`).
  final Map<String, String> inkCues;
  final _index = <RiwayaKey, int>{};

  /// The hizb quarter of each verse, as [verses]; 0 when not known.
  final _quarters = <int>[];
  final _byPage = <int, List<int>>{};
  final _fromHafs = <RiwayaKey, RiwayaKey>{};
  final _hafsCovers = <RiwayaKey, int>{};

  static bool _notAfter((int, int) start, RiwayaVerse v) =>
      start.$1 < v.surah || (start.$1 == v.surah && start.$2 <= v.ayah);

  /// The hizb quarter (1..240) a verse is in, by the riwaya's own division
  /// (see [riwayaQuarterStarts]); null when it is not known.
  int? quarterOf(int surah, int ayah) {
    final i = _index[(surah: surah, ayah: ayah)];
    return i == null || _quarters[i] == 0 ? null : _quarters[i];
  }

  /// Whether a hizb quarter starts in the verse.
  bool startsQuarter(int surah, int ayah) {
    final i = _index[(surah: surah, ayah: ayah)];
    return i != null &&
        _quarters[i] > 0 &&
        (i == 0 || _quarters[i - 1] != _quarters[i]);
  }

  /// First verse of each hizb, by the riwaya's own division.
  List<RiwayaVerse> hizbStarts() => [
    for (final v in verses)
      if (startsQuarter(v.surah, v.ayah) &&
          quarterOf(v.surah, v.ayah)! % 4 == 1)
        v,
  ];

  /// Whether the pack carries word boxes.
  bool get hasWordBoxes => wordBoxesByPage.isNotEmpty;

  /// The word boxes on [page]; empty without them.
  Map<(int, int, int), Rect> wordBoxes(int page) =>
      wordBoxesByPage[page] ?? const {};

  /// The words of a verse, numbered from 1 as in [wordBoxes]: its text
  /// split at its spaces, without the verse number and without ۞.
  List<String> words(int surah, int ayah) {
    final v = verse(surah, ayah);
    return v == null ? const [] : riwayaWords(v.text);
  }

  /// The Hafs word (surah, verse, word) that word [word] of a riwaya verse
  /// is, only when that is certain: the verse is the whole of one Hafs
  /// verse and no other riwaya verse shares it, both have the same number
  /// of words, and the two words have the same letters ([hafsWords] are
  /// the Hafs verse's words, numbered as the word study numbers them).
  /// Otherwise null, and no Hafs word data is shown for it.
  (int, int, int)? hafsWord(
    int surah,
    int ayah,
    int word,
    List<String> hafsWords,
  ) {
    final v = verse(surah, ayah);
    if (v == null || v.hafsFrom == 0 || v.hafsFrom != v.hafsTo) return null;
    if (_hafsCovers[(surah: surah, ayah: v.hafsFrom)] != 1) return null;
    final own = riwayaWords(v.text);
    if (own.length != hafsWords.length || word < 1 || word > own.length) {
      return null;
    }
    if (wordLetters(own[word - 1]) != wordLetters(hafsWords[word - 1])) {
      return null;
    }
    return (surah, v.hafsFrom, word);
  }

  RiwayaVerse? verse(int surah, int ayah) {
    final i = _index[(surah: surah, ayah: ayah)];
    return i == null ? null : verses[i];
  }

  /// Verses that start on [page], in order.
  List<RiwayaVerse> versesOnPage(int page) => [
    for (final i in _byPage[page] ?? const <int>[]) verses[i],
  ];

  /// Verse outlines on [page] (verses running over from the page before
  /// included), in page units.
  List<AyahPolygonRow> polygons(int page) => polygonsByPage[page] ?? const [];

  RiwayaPageLines lines(int page) =>
      linesByPage[page] ?? const RiwayaPageLines([], []);

  int pageOf(int surah, int ayah) => verse(surah, ayah)?.page ?? 1;

  /// The Hafs verses a riwaya verse covers.
  List<RiwayaKey> toHafs(int surah, int ayah) =>
      verse(surah, ayah)?.hafs ?? const [];

  /// All verses that overlap an exact Hafs reference, including split verses.
  Iterable<RiwayaKey> versesOnHafs(int surah, int ayah) sync* {
    final key = (surah: surah, ayah: ayah);
    final first = _fromHafs[key];
    if (first == null) return;
    if (_hafsCovers[key] == 1) {
      yield first;
      return;
    }
    for (final verse in verses) {
      if (verse.surah == surah &&
          verse.hafsFrom <= ayah &&
          verse.hafsTo >= ayah) {
        yield verse.key;
      }
    }
  }

  /// The riwaya verse that holds the start of a Hafs verse. A Hafs verse
  /// the riwaya does not count (the basmala of al-Fatiha) goes to the
  /// riwaya verse that follows it.
  RiwayaKey fromHafs(int surah, int ayah) {
    final hit = _fromHafs[(surah: surah, ayah: ayah)];
    if (hit != null) return hit;
    for (var a = ayah + 1; a <= ayah + 3; a++) {
      final next = _fromHafs[(surah: surah, ayah: a)];
      if (next != null) return next;
    }
    return (surah: surah, ayah: 1);
  }

  /// The first Hafs verse of a riwaya verse, for what is kept in Hafs
  /// numbers (bookmarks, the reading position, tafsir).
  RiwayaKey firstHafs(int surah, int ayah) {
    final hs = toHafs(surah, ayah);
    return hs.isEmpty ? (surah: surah, ayah: ayah) : hs.first;
  }

  /// A verse of the riwaya as a content row, so the page view can treat
  /// it like a Hafs verse. Only its numbers, page, juz, hizb quarter and
  /// text are real; it is never written anywhere.
  AyahRow row(RiwayaVerse v) => AyahRow(
    id: (_index[v.key] ?? 0) + 1,
    surah: v.surah,
    number: v.ayah,
    verseText: v.text,
    displayText: v.text,
    basmalaPrefix: 0,
    textSearch: '',
    searchBasmalaPrefix: 0,
    juz: v.juz,
    // 0 = unknown.
    hizbQuarter: quarterOf(v.surah, v.ayah) ?? 0,
    manzil: 0,
    page: v.page,
    page1405: 0,
    textSourceId: 0,
    displaySourceId: 0,
    pageSourceId: 0,
    pageShamarly: 0,
    pageShamarlyEnd: 0,
  );

  List<AyahRow> ayahsOnPage(int page) => [
    for (final v in versesOnPage(page)) row(v),
  ];

  /// Every riwaya verse with a part on [page]: those that start on it and
  /// one running over from the page before (from its outlines).
  Set<RiwayaKey> versesTouching(int page) => {
    for (final v in versesOnPage(page)) v.key,
    for (final p in polygons(page))
      if (_index.containsKey((surah: p.surah, ayah: p.number)))
        (surah: p.surah, ayah: p.number),
  };

  /// Whether Hafs verse [ayah] of [surah] is on [page]: a riwaya verse on
  /// the page covers it, or holds its start (a Hafs verse the riwaya does
  /// not count goes with the verse after it).
  bool hafsOnPage(int surah, int ayah, int page) {
    final on = versesTouching(page);
    if (on.contains(fromHafs(surah, ayah))) return true;
    for (final k in on) {
      final v = verse(k.surah, k.ayah)!;
      if (v.surah == surah && v.hafsFrom > 0) {
        if (ayah >= v.hafsFrom && ayah <= v.hafsTo) return true;
      }
    }
    return false;
  }

  /// First verse of each juz, by the riwaya's own division.
  List<RiwayaVerse> juzStarts() {
    final out = <RiwayaVerse>[];
    var last = 0;
    for (final v in verses) {
      if (v.juz != last) {
        out.add(v);
        last = v.juz;
      }
    }
    return out;
  }

  static final _spaces = RegExp('[  ]');
  static final _numberGlyphs = RegExp('[ﰀ-﷿]+\$');
  static final _arabicDigits = RegExp('^[٠-٩]+\$');
  static final _notLetter = RegExp('[^ء-غف-يٱے]');

  /// A verse's words: [text] (verbatim) split at its spaces and no-break
  /// spaces, without the verse number at its end (the number glyph of the
  /// KFGQPC font, joined to the last word in Warsh 16:123; Arabic-Indic
  /// numerals in Shu'bah 2:286) and without ۞. As
  /// tools/build_riwaya_word_boxes.py splits it.
  static List<String> riwayaWords(String text) {
    final tokens = [
      for (final t in text.split(_spaces))
        if (t.isNotEmpty) t,
    ];
    if (tokens.isEmpty) return const [];
    final last = tokens.removeLast().replaceAll(_numberGlyphs, '');
    if (last.isNotEmpty && !_arabicDigits.hasMatch(last)) tokens.add(last);
    return [
      for (final t in tokens)
        if (t != '۞') t,
    ];
  }

  /// A word's letters only (no marks, signs or small letters), as
  /// written: two words are the same word only when these are equal. The
  /// alif wasla is an alif with a sign (ٱ = ا), and [_signedLetters] sets
  /// aside the ways the texts write one letter; every other letter must be
  /// the same (يؤمنون and يومنون differ).
  static String wordLetters(String word) => [
    for (final (letter, _) in _signedLetters(word))
      if (letter != 'ـ') letter == 'ٱ' ? 'ا' : letter,
  ].join();

  // Marks of the KFGQPC texts, by code point.
  static const _shadda = 0x0651;
  static const _madd = 0x0653;
  static const _fatha = 0x064E, _damma = 0x064F, _kasra = 0x0650;
  static const _shortVowels = {_fatha, _damma, _kasra};
  static const _tanwin = {0x064B, 0x064C, 0x064D};
  static const _vowels = {..._shortVowels, ..._tanwin};
  static const _hamzaAbove = 0x0654, _hamzaBelow = 0x0655;
  static const _smallAlif = 0x0670, _smallWaw = 0x06E5, _smallMim = 0x06E2;

  /// Under a letter with a vowel, the small mim; under one without, a tilted
  /// fatha.
  static const _lowMim = 0x06ED;
  static const _tilts = {_lowMim, 0x06EA, 0x065C};

  /// Over an alif said only when one stops on it (أَنَا۠).
  static const _saidInPause = 0x06E0;

  /// The dots the other scripts put where a hamza is joined or eased, by
  /// the vowel each stands for.
  static const _dotOf = {_fatha: 0x06EC, _kasra: 0x06EA, _damma: 0x06DF};

  /// Pause and prostration signs, and the two shapes of the sukun: a letter
  /// without a vowel is one with a sukun.
  static bool _noSound(int c) =>
      (c >= 0x06D6 && c <= 0x06DB) ||
      const {0x06DD, 0x06DE, 0x06E9, 0x0652, 0x06E1}.contains(c);

  /// Shapes of one sign: the tanwin before an assimilated letter.
  static int _sign(int c) => switch (c) {
    0x0657 => 0x064B,
    0x065E => 0x064C,
    0x0656 => 0x064D,
    _ => c,
  };

  /// The letters of a word, each with its signs. What the KFGQPC texts of
  /// the riwayat only write otherwise is made one:
  ///  - the yeh barree is a yeh;
  ///  - a hamza put right after a letter that can seat it is one letter
  ///    with it (canonically so); put after that letter's own signs, it is
  ///    a hamza without a seat, as is one over or under a tatweel;
  ///  - a yeh with nothing but the small alif is the alif drawn as a yeh;
  ///  - the small mim of a tanwin is above or below;
  ///  - the tanwin before an alif may be put on that alif.
  static _Letters _signedLetters(String word) {
    final _Letters out = [];
    var bare = false; // Nothing yet on the last letter.
    for (final c in word.runes) {
      final char = String.fromCharCode(c);
      final after = bare;
      bare = !_notLetter.hasMatch(char) || c == 0x0640;
      if (bare) {
        out.add((char == 'ے' ? 'ي' : char, <int>{}));
      } else if (out.isNotEmpty && !_noSound(c)) {
        final (letter, signs) = out.last;
        if (c == _hamzaAbove && letter != 'ـ') {
          final seated = const {'ا': 'أ', 'و': 'ؤ', 'ي': 'ئ'}[letter];
          if (after && seated != null) {
            out.last = (seated, signs);
          } else {
            out.add(('ـ', {_hamzaAbove}));
          }
        } else {
          signs.add(c == _hamzaBelow && letter == 'ـ' ? _hamzaAbove : _sign(c));
        }
      }
    }
    for (final (i, (letter, signs)) in out.indexed) {
      if (letter == 'ي' &&
          signs.contains(_smallAlif) &&
          signs.difference(const {_smallAlif, _madd}).isEmpty) {
        out[i] = ('ى', signs);
      }
      if (signs.any(_vowels.contains) && signs.remove(_lowMim)) {
        signs.add(_smallMim);
      }
      if (i == 0 || letter != 'ا' && letter != 'ى') continue;
      final before = out[i - 1].$2;
      final tanwin = signs.contains(0x064B)
          ? const {0x064B}
          : const {_fatha, _smallMim};
      if (signs.containsAll(tanwin) &&
          before.intersection(_shortVowels).isEmpty) {
        signs.removeAll(tanwin);
        before.addAll(tanwin);
      }
    }
    // The first letter's shadda joins it to the word before.
    if (out.isNotEmpty) out.first.$2.remove(_shadda);
    return out;
  }

  /// Whether a riwaya's word [own] is read as the Hafs word [hafs] is: the
  /// same letters, each with the same vowels and signs. Besides the shapes
  /// above, three ways of writing one sound are accepted, each only where
  /// the Hafs text shows that it is that sound:
  ///  - where Hafs has a hamzat wasl (ٱ), an alif with the vowel and dot
  ///    the other scripts give it;
  ///  - the Name, and the likes of ٱلَّذِينَ and ٱلَّيۡلِ, written without the
  ///    signs of the doubled lam;
  ///  - the length of a madd, except on an alif after a hamza, where the
  ///    sign may stand for a second hamza.
  /// Any other difference counts: words that are the same may be told
  /// apart, never the other way round.
  static bool sameReading(String own, String hafs) => _agree(own, hafs, null);

  /// Whether word [w] (from 0) of a riwaya's verse [own] is the word at its
  /// place in the Hafs verse [hafs], but for the differences known to be
  /// only pronunciation ([_pronunciation]). What stands around a word tells
  /// a hamza dropped or eased in reading from another word.
  static bool sameButPronounced(List<String> own, List<String> hafs, int w) {
    _Letters? at(List<String> verse, int i) =>
        i < 0 || i >= verse.length ? null : _signedLetters(verse[i]);
    return _agree(own[w], hafs[w], (
      ownBefore: at(own, w - 1),
      hafsBefore: at(hafs, w - 1),
      ownAfter: at(own, w + 1),
      hafsAfter: at(hafs, w + 1),
    ));
  }

  static bool _agree(String own, String hafs, _Around? around) {
    final a = _signedLetters(own), b = _signedLetters(hafs);
    if (around != null && _hamzaBeforeAlif(a, b, around)) {
      a.replaceRange(0, 1, b.take(2));
    }
    if (a.length != b.length || a.isEmpty) return false;
    for (var i = 0; i < a.length; i++) {
      final (letter, signs) = a[i];
      final (hafsLetter, hafsSigns) = b[i];
      if (hafsLetter == 'ٱ') {
        if (letter == 'ٱ' && signs.isEmpty && hafsSigns.isEmpty) continue;
        final vowels = signs.intersection(_shortVowels).length;
        final dots = signs.where(_dotOf.containsValue).length;
        if (letter != 'ا' ||
            hafsSigns.isNotEmpty ||
            vowels > 1 ||
            dots > 1 ||
            vowels + dots != signs.length) {
          return false;
        }
        continue;
      }
      final afterHamza =
          i > 0 && letter == 'ا' && const {'ء', 'أ'}.contains(b[i - 1].$1);
      final missing = hafsSigns.difference(signs);
      final added = signs.difference(hafsSigns);
      if (!afterHamza) {
        missing.remove(_madd);
        added.remove(_madd);
      }
      if (letter == hafsLetter) {
        if (missing.isEmpty && added.isEmpty) continue;
        if (letter == 'ل' &&
            signs.isEmpty &&
            setEquals(missing, const {_shadda, _fatha}) &&
            _bareDoubledLam(a, b, i)) {
          continue;
        }
      }
      if (around == null || !_pronunciation(a, b, i, missing, added, around)) {
        return false;
      }
    }
    return true;
  }

  /// Whether lam [i], without a sign in [a], is the doubled one of [b], and
  /// not the article's before another letter: in the Name, or before a
  /// letter that is not doubled for it (ٱلَّذِينَ, ٱلَّتِي) or has no vowel
  /// (ٱلَّيۡلِ).
  static bool _bareDoubledLam(_Letters a, _Letters b, int i) {
    if (i == 0 || i + 1 >= b.length) return false;
    final before = b[i - 1].$1, after = b[i + 1].$1;
    if (before == 'ل' && after == 'ه') return true;
    if (before != 'ٱ' && before != 'ل') return false;
    return const {'ذ', 'ت'}.contains(after) && !a[i + 1].$2.contains(_shadda) ||
        after == 'ي' && a[i + 1].$2.isEmpty && b[i + 1].$2.isEmpty;
  }

  /// Whether what tells letter [i] of a riwaya's word [a] from that of the
  /// Hafs word [b] ([missing] and [added] signs, or a hamza's seat) is one
  /// of the known ways the riwayat pronounce the same word:
  ///  - a fatha tilted (imala, taqlil), by its sign;
  ///  - the plural mim given its damma and small waw, or a kasra after
  ///    that of its ha before a hamzat wasl (بِهِمِ ٱلۡأَسۡبَابُ);
  ///  - the speaker's ya given a fatha, after its kasra. The other way
  ///    round is not accepted: a ya without its fatha may be a verb in
  ///    another mood (فَيُوحِيَ in 42:51);
  ///  - a hamza dropped or eased ([_easedHamza]), and its vowel given to the
  ///    letter without a vowel before it: the lam of the article, or the end
  ///    of the word before;
  ///  - هۡوَ and هۡيَ after و, ف or ل;
  ///  - ذ or ث joined into the ta after it (ٱتَّخَذتُّمُ);
  ///  - an alif without the sign that it is said only in pause (أَنَا۠).
  static bool _pronunciation(
    _Letters a,
    _Letters b,
    int i,
    Set<int> missing,
    Set<int> added,
    _Around around,
  ) {
    final (letter, _) = a[i];
    final (hafsLetter, hafsSigns) = b[i];
    if (letter != hafsLetter) return _easedHamza(a, b, i, around);
    if (setEquals(missing, const {_fatha}) &&
        added.length == 1 &&
        _tilts.contains(added.single)) {
      return true;
    }
    final last = i == b.length - 1;
    if (setEquals(missing, const {_saidInPause})) {
      return added.isEmpty && last && letter == 'ا';
    }
    if (setEquals(added, const {_shadda})) {
      return missing.isEmpty &&
          letter == 'ت' &&
          i > 0 &&
          const {'ذ', 'ث'}.contains(b[i - 1].$1) &&
          b[i - 1].$2.isEmpty;
    }
    if (last &&
        letter == 'م' &&
        setEquals(missing, const {_damma}) &&
        setEquals(added, const {_kasra})) {
      return i > 0 &&
          b[i - 1].$1 == 'ه' &&
          b[i - 1].$2.contains(_kasra) &&
          around.hafsAfter?.first.$1 == 'ٱ';
    }
    if (missing.isEmpty && hafsSigns.intersection(_vowels).isEmpty) {
      if (last) {
        if (letter == 'م' && setEquals(added, const {_damma, _smallWaw})) {
          return true;
        }
        if (letter == 'ي' &&
            i > 0 &&
            setEquals(added, const {_fatha}) &&
            a[i - 1].$2.contains(_kasra) &&
            b[i - 1].$2.contains(_kasra)) {
          return true;
        }
      }
      final end = i == _lastSaid(b);
      if (!end && letter != 'ل') return false;
      final hamza = end ? around.hafsAfter?.first : b[i + 1];
      final seat = end ? around.ownAfter?.first : a[i + 1];
      return hamza != null &&
          const {'ء', 'أ', 'إ'}.contains(hamza.$1) &&
          seat?.$1 == 'ا' &&
          setEquals(added, _vowelOf(hamza));
    }
    if (letter == 'ه' &&
        added.isEmpty &&
        (setEquals(missing, const {_damma}) ||
            setEquals(missing, const {_kasra}))) {
      return b.length == 3 &&
          i == 1 &&
          const {'و', 'ف', 'ل'}.contains(b[0].$1) &&
          const {'و', 'ي'}.contains(b[2].$1);
    }
    return false;
  }

  /// Whether [a] is [b] without its first hamza, dropped before an alif:
  /// one letter with the small alif is left of two (اٰمَنَ for ءَامَنَ).
  static bool _hamzaBeforeAlif(_Letters a, _Letters b, _Around around) =>
      a.length + 1 == b.length &&
      a.isNotEmpty &&
      a[0].$1 == 'ا' &&
      setEquals(a[0].$2, const {_smallAlif}) &&
      b[0].$1 == 'ء' &&
      setEquals(b[0].$2, const {_fatha}) &&
      b[1].$1 == 'ا' &&
      b[1].$2.isEmpty &&
      _passedBack(const {_fatha}, around);

  /// Whether letter [i] of [a], a bare alif, waw or ya, is the hamza that
  /// [b] has there, as the riwayat drop or ease it. The text must show it,
  /// or it may be another word (فَٱسۡرِ for فَأَسۡرِ, أَوۡ أَمِنَ for أَوَأَمِنَ,
  /// لِيَهَبَ for لِأَهَبَ, حَٰمِيَةٖ for حَمِئَةٖ):
  ///  - without a vowel, it is a long vowel (يُومِنُونَ);
  ///  - at the start of a word it keeps its vowel, or the dot that stands
  ///    for it, and the word before ends as one a hamza is dropped or eased
  ///    after;
  ///  - after the lam of the article it is bare, and the lam has its vowel;
  ///  - on a waw or a ya it has the dot of its vowel.
  static bool _easedHamza(_Letters a, _Letters b, int i, _Around around) {
    final (letter, signs) = a[i];
    final (hafsLetter, hafsSigns) = b[i];
    final seat = switch (hafsLetter) {
      'أ' || 'إ' => 'ا',
      'ؤ' => 'و',
      'ئ' => 'ي',
      _ => null,
    };
    if (letter != seat) return false;
    final own = signs.difference(const {_madd});
    final had = hafsSigns.difference(const {_madd});
    final vowel = _vowelOf(b[i]);
    final dot = _dotOf[vowel.firstOrNull];
    final dotted = own.remove(dot);
    final kept = setEquals(own, had) || dotted && own.isEmpty;
    if (i == 0) {
      return kept &&
          (_passedBack(vowel, around) ||
              dotted && _endsInHamza(around.hafsBefore!));
    }
    if (vowel.isEmpty) return own.isEmpty && had.isEmpty;
    if (seat != 'ا') return dotted && kept;
    return !dotted &&
        own.isEmpty &&
        b[i - 1].$1 == 'ل' &&
        b[i - 1].$2.intersection(_vowels).isEmpty &&
        setEquals(a[i - 1].$2.intersection(_vowels), vowel);
  }

  /// The vowel of a hamza: أٓ is one with a fatha, and an alif after it.
  static Set<int> _vowelOf((String, Set<int>) hamza) {
    final vowel = hamza.$2.intersection(_vowels);
    return vowel.isEmpty && hamza.$2.contains(_madd) ? const {_fatha} : vowel;
  }

  /// Whether the [vowel] of a hamza that starts a word can have passed to
  /// the word before: that word ends without a vowel in Hafs and with this
  /// one here, or in a tanwin in both. The first word of a verse is joined
  /// to the verse before, which is not looked at.
  static bool _passedBack(Set<int> vowel, _Around around) {
    final own = around.ownBefore, hafs = around.hafsBefore;
    if (own == null || hafs == null) return true;
    final e = _lastSaid(hafs) - hafs.length;
    if (own.length + e < 0) return false;
    final had = hafs[hafs.length + e].$2.intersection(_vowels);
    final has = own[own.length + e].$2.intersection(_vowels);
    if (had.any(_tanwin.contains)) return setEquals(had, has);
    return had.isEmpty && setEquals(has, vowel);
  }

  /// Whether [word] ends in a hamza with a vowel.
  static bool _endsInHamza(_Letters word) {
    final (letter, signs) = word[_lastSaid(word)];
    return const {'ء', 'أ', 'إ', 'ؤ', 'ئ'}.contains(letter) &&
        signs.intersection(_vowels).isNotEmpty;
  }

  /// The place of the last letter of [word] that is said: a bare alif after
  /// a tanwin, or after the waw of a plural or of a hamza, is not.
  static int _lastSaid(_Letters word) {
    final last = word.length - 1;
    if (last == 0) return last;
    final (letter, signs) = word[last];
    final (before, its) = word[last - 1];
    final silent =
        (letter == 'ا' || letter == 'ى') &&
        signs.intersection(_vowels).isEmpty &&
        (its.contains(0x064B) ||
            letter == 'ا' && const {'و', 'ؤ'}.contains(before));
    return silent ? last - 1 : last;
  }

  /// The words of Hafs verse [ayah] of [surah] ([hafsWords]) that this
  /// riwaya reads the same at the same place, by number: those [hafsWord]
  /// is certain of, with the same vowels ([sameReading]).
  Set<int> wordsReadAsHafs(int surah, int ayah, List<String> hafsWords) {
    final v = fromHafs(surah, ayah);
    final own = words(v.surah, v.ayah);
    return {
      for (var w = 1; w <= hafsWords.length; w++)
        if (hafsWord(v.surah, v.ayah, w, hafsWords) == (surah, ayah, w) &&
            sameReading(own[w - 1], hafsWords[w - 1]))
          w,
    };
  }

  /// Whether the i'rab of Hafs verse [ayah] can stand in this riwaya. A
  /// word's i'rab also depends on the words around it: in 2:177, with
  /// ٱلۡبِرُّ for ٱلۡبِرَّ, the words after it change place though they are
  /// the same words. So it stands only when every word of the verse is the
  /// Hafs word, but for the differences known to be pronunciation
  /// ([_pronunciation]).
  bool irabHolds(int surah, int ayah, List<String> hafsWords) {
    final v = fromHafs(surah, ayah);
    final own = words(v.surah, v.ayah);
    if (own.length != hafsWords.length) return false;
    for (var w = 0; w < own.length; w++) {
      if (!sameButPronounced(own, hafsWords, w)) return false;
    }
    return true;
  }

  static Rect _rect(List<dynamic> v) => Rect.fromLTRB(
    (v[0] as num).toDouble(),
    (v[1] as num).toDouble(),
    (v[2] as num).toDouble(),
    (v[3] as num).toDouble(),
  );

  /// Parses the pack's `riwaya.json`, and its `words.json`, `ink_fixes.json`
  /// and `ink_cues.json` when the pack has them.
  static RiwayaData parse(
    String json, [
    String? wordsJson,
    String? inkFixesJson,
    String? inkCuesJson,
  ]) {
    final d = jsonDecode(json) as Map<String, dynamic>;
    final grid = d['grid'] as List<dynamic>;
    final opening = d['opening'] as List<dynamic>;
    final surahs = d['surahs'] as List<dynamic>;
    final polygons = <int, List<AyahPolygonRow>>{};
    for (final raw in d['polygons'] as List<dynamic>) {
      final q = raw as List<dynamic>;
      final page = q[0] as int;
      (polygons[page] ??= []).add(
        AyahPolygonRow(
          page: page,
          surah: q[1] as int,
          number: q[2] as int,
          path: q[3] as String,
          markerX: (q[4] as num?)?.toDouble(),
          markerY: (q[5] as num?)?.toDouble(),
        ),
      );
    }
    final cuts = d['cuts'] as Map<String, dynamic>;
    final overflow = d['overflow'] as Map<String, dynamic>;
    final lines = <int, RiwayaPageLines>{
      for (final e in cuts.entries)
        int.parse(e.key): RiwayaPageLines(
          [for (final c in e.value as List<dynamic>) (c as num).toDouble()],
          [
            for (final o in (overflow[e.key] as List<dynamic>?) ?? const [])
              ((o as List<dynamic>)[0] as int, o[1] as String),
          ],
        ),
    };
    final data = RiwayaData(
      id: d['id'] as String,
      nameAr: d['name_ar'] as String,
      nameEn: d['name_en'] as String,
      pageCount: d['pages'] as int,
      firstLine: (grid[0] as num).toDouble(),
      pitch: (grid[1] as num).toDouble(),
      openingInk: [for (final o in opening) _rect((o as List)[0] as List)],
      openingBody: [for (final o in opening) _rect((o as List)[1] as List)],
      fontFile: d['font'] as String,
      surahCounts: [for (final s in surahs) (s as List)[0] as int],
      surahStartPages: [for (final s in surahs) (s as List)[1] as int],
      verses: [
        for (final raw in d['verses'] as List<dynamic>)
          RiwayaVerse(
            surah: (raw as List)[0] as int,
            ayah: raw[1] as int,
            page: raw[2] as int,
            juz: raw[3] as int,
            hafsFrom: raw[4] as int,
            hafsTo: raw[5] as int,
            text: raw[6] as String,
          ),
      ],
      polygonsByPage: polygons,
      linesByPage: lines,
      packQuarterStarts: [
        for (final q in (d['quarters'] as List<dynamic>?) ?? const [])
          ((q as List<dynamic>)[0] as int, q[1] as int),
      ],
      inkFixes: inkFixesJson == null
          ? const {}
          : parsePackInkFixes(jsonDecode(inkFixesJson), d['id'] as String),
      inkCues: inkCuesJson == null
          ? const {}
          : parsePackInkCues(jsonDecode(inkCuesJson), d['id'] as String),
    );
    if (wordsJson == null) return data;
    return RiwayaData(
      id: data.id,
      nameAr: data.nameAr,
      nameEn: data.nameEn,
      pageCount: data.pageCount,
      firstLine: data.firstLine,
      pitch: data.pitch,
      openingInk: data.openingInk,
      openingBody: data.openingBody,
      fontFile: data.fontFile,
      surahCounts: data.surahCounts,
      surahStartPages: data.surahStartPages,
      verses: data.verses,
      polygonsByPage: data.polygonsByPage,
      linesByPage: data.linesByPage,
      wordBoxesByPage: parseWordBoxes(wordsJson, data),
      packQuarterStarts: data.packQuarterStarts,
      inkFixes: data.inkFixes,
      inkCues: data.inkCues,
    );
  }

  /// The boxes of `words.json` (boxes in tenths of the page's units), by
  /// page. A verse is kept only when it has one box for each of its words
  /// in [data] ([words]); a format this version does not know gives none.
  static Map<int, Map<(int, int, int), Rect>> parseWordBoxes(
    String json,
    RiwayaData data,
  ) {
    final d = jsonDecode(json) as Map<String, dynamic>;
    if (d['format'] != 1) return const {};
    final out = <int, Map<(int, int, int), Rect>>{};
    for (final raw in d['verses'] as List<dynamic>) {
      final v = raw as List<dynamic>;
      final surah = v[0] as int;
      final ayah = v[1] as int;
      final boxes = v[4] as List<dynamic>;
      final count = data.words(surah, ayah).length;
      if (count == 0 || v[3] != count || boxes.length != count) continue;
      for (var i = 0; i < boxes.length; i++) {
        final b = boxes[i] as List<dynamic>;
        (out[b[0] as int] ??= {})[(surah, ayah, i + 1)] = Rect.fromLTRB(
          (b[1] as num) / 10,
          (b[2] as num) / 10,
          (b[3] as num) / 10,
          (b[4] as num) / 10,
        );
      }
    }
    return out;
  }

  /// Reads and parses `riwaya.json.xz`, and `words.json.xz` (packs v2) and
  /// `ink_fixes.json.xz` and `ink_cues.json.xz` when the pack has them, from
  /// an installed pack,
  /// off the UI thread.
  static Future<RiwayaData> load(Directory packDir) {
    final path = p.join(packDir.path, 'riwaya.json.xz');
    final wordsPath = p.join(packDir.path, 'words.json.xz');
    final fixesPath = p.join(packDir.path, 'ink_fixes.json.xz');
    final cuesPath = p.join(packDir.path, 'ink_cues.json.xz');
    return Isolate.run(() {
      String read(String path) =>
          utf8.decode(XZDecoder().decodeBytes(File(path).readAsBytesSync()));
      String? ifThere(String path) =>
          File(path).existsSync() ? read(path) : null;
      return parse(
        read(path),
        ifThere(wordsPath),
        ifThere(fixesPath),
        ifThere(cuesPath),
      );
    });
  }
}
