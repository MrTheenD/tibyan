#!/usr/bin/env python3
"""The i'rab and sarf of each word (assets/word_grammar/), from the quran.db
of Tafsir Center for Quranic Studies (https://tafsir.net), CC BY 4.0.

Structure only: every text is stored byte for byte as in the source. Nothing
here writes, shortens, completes or corrects one.

Word numbers are ours: the words of the KFGQPC Hafs text in content.db
(ayah.display_text) without the verse number and without ۞, as word_box
counts them. The source numbers the words of its own Uthmani text
(word_statistics.wordText). The two are matched verse by verse (align()): a
word takes an entry only when exactly one source word stands at its place in
the verse with the same letters and the same vowels, once the two texts' ways
of writing one sound are made one (sounds() lists them all). A word the
source splits, joins to its neighbour, or writes with any other difference
takes none, and the app says there is no entry.

A second, independent check reads the entries themselves: a sarf entry
opens with the word it describes between { }. Its consonants must be in our
word; the few that are not are spelling (KNOWN_SPELLING), and any other stops
the build.

The i'rab of a verse can rest on other verses of its surah: rests_on() reads
from the source's wording which. A riwaya's page shows it only when all of
them are read there as in Hafs.

Output, one file per surah: SSS.json.gz
  {"irab": [texts], "sarf": [texts], "verses": {"1": [i, s, i, s, ...]},
   "rests": {"2": [1]}}
with a pair of text numbers for each of our words, -1 for no entry; and for
each verse whose i'rab rests on others, which.

Usage:
  python3 -I tools/build_word_grammar.py QURAN_DB [--report DIR]
QURAN_DB: https://tibyan.ahmedhelal.dev/mirror/sources/tafsir-center/quran.db
--report also writes the alignment numbers, 20 random words, the verses each
verse rests on, and how the rows of qeraat_info map to our words (nothing in
the app uses them yet).
"""
import argparse
import collections
import gzip
import hashlib
import json
import random
import re
import sqlite3
import unicodedata
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CONTENT = ROOT / 'assets/db/content.db'
OUT = ROOT / 'assets/word_grammar'
SHA256 = '10e61f615ab5e6a3440e8ecc8ba1dc2273d12cd9048752760fe53a44d191cc27'

# Entries whose quoted word is spelled otherwise than the mushaf's: ص read
# as س (2:245, 7:69), the light nun written as tanwin (12:32, 96:15), and
# the nun left out of the drawing (21:88).
KNOWN_SPELLING = {(2, 245, 14), (7, 69, 22), (12, 32, 17), (21, 88, 7), (96, 15, 5)}
# What a joined word's first part may be: its nun is assimilated (مِمَّا
# opens with {مِنْ}, أَلَّا with {أَنْ}).
ASSIMILATED = {'من', 'عن', 'ان', 'اذن', 'لن', 'ام'}


def letters(word):
    """The letters of a word: marks, small letters, tatweel, hamza seats'
    signs and the prostration sign dropped, ٱ = ا and ى = ي."""
    out = []
    for c in unicodedata.normalize('NFD', word):
        c = {'ٱ': 'ا', 'ى': 'ي'}.get(c, c)
        if 'ا' <= c <= 'ي' and c != 'ـ' and unicodedata.category(c) == 'Lo':
            out.append(c)
    return ''.join(out)


TANWIN = {'\u064e': '\u064b', '\u064f': '\u064c', '\u0650': '\u064d'}
SHAPES = {'\u0657': '\u064b', '\u065e': '\u064c', '\u0656': '\u064d',
          'أ': 'ء', 'إ': 'ء', 'ؤ': 'ء', 'ئ': 'ء', 'ى': 'ي', 'ـ': ''}
VOWELS = set('\u064b\u064c\u064d\u064e\u064f\u0650\u0651\u0670')


def sounds(word):
    """The letters of a word, each with its vowels, tanwin, shadda and small
    alif. What the two texts write differently, and nothing else, is made one:
      - the sukun, its two shapes or none; the shapes of the tanwin, and the
        tanwin written as a vowel and a small mim before a ba;
      - pause, prostration, madd and silent-letter signs, the small waw and
        ya that lengthen a pronoun, the small sin and the ishmam dot;
      - a hamza, whatever seat it is drawn on; the hamza with a madd (أٓ) for
        a hamza and an alif; ى for ي; the tatweel."""
    w = re.sub('([\u064e\u064f\u0650])([\u06d6-\u06db]?)[\u06e2\u06ed]',
               lambda m: TANWIN[m[1]], word)
    w = w.replace('أٓ', 'ءَا')
    w = re.sub('[ـيو]([\u064b-\u0653\u0670\u06d6-\u06ed]*)[\u0654\u0655]', r'ء\1', w)
    out = []
    for c in w:
        c = SHAPES.get(c, c)
        if c and ('ء' <= c <= 'ي' or c == 'ٱ') and unicodedata.category(c) == 'Lo':
            out.append([c, set()])
        elif c in VOWELS and out:
            out[-1][1].add(c)
    return [(c, frozenset(v)) for c, v in out]


def consonants(word):
    return ''.join(c for c in letters(word) if c not in 'اويةىء')


def our_words(display_text):
    """As verseWords() in the app."""
    return [w for w in re.split('[ \u00a0]', display_text)[:-1] if w and w != '۞']


def align(ours, theirs):
    """For each of [ours], the index of the word of [theirs] that is the
    same word, or None. Both are read together from the start by their
    letters; where these part, the shorter side is extended until they meet
    again, and none of the words in between is matched. When they never meet,
    the rest of the verse has none. Words that meet must also have the same
    sounds()."""
    a, b = [letters(w) for w in ours], [letters(w) for w in theirs]
    out = [None] * len(a)
    i = j = 0
    while i < len(a) and j < len(b):
        if a[i] and a[i] == b[j]:
            if sounds(ours[i]) == sounds(theirs[j]):
                out[i] = j
            i, j = i + 1, j + 1
            continue
        x, y = a[i], b[j]
        i, j = i + 1, j + 1
        while x != y:
            if len(x) <= len(y) and i < len(a):
                x += a[i]
                i += 1
            elif len(y) <= len(x) and j < len(b):
                y += b[j]
                j += 1
            else:
                return out
    # Words left over on either side: the last matches are still by letter
    # and place, so they stand.
    return out


def quoted_word_fits(sarf, word):
    """Whether the word a sarf entry opens with is in [word]; None when it
    opens with none."""
    m = re.match(r'\{([^}]*)\}', sarf)
    if not m:
        return None
    if letters(m[1]) in ASSIMILATED:
        return True
    rest = iter(consonants(word))
    # ٱلَّيۡل is written with one lam, quoted with two.
    return all(c in rest for c in consonants(m[1]).replace('لل', 'ل'))


def read_source(path):
    if hashlib.sha256(path.read_bytes()).hexdigest() != SHA256:
        raise SystemExit(f'{path}: not the pinned quran.db')
    db = sqlite3.connect(f'file:{path}?mode=ro', uri=True)

    def table(name, *cols):
        rows = {}
        for s, a, w, *rest in db.execute(
                f'SELECT surahNo, ayahNo, wordNo, {", ".join(cols)} FROM {name}'):
            if (s, a, w) in rows:
                raise SystemExit(f'{name}: two rows for {s}:{a}:{w}')
            rows[(s, a, w)] = rest[0] if len(rest) == 1 else tuple(rest)
        return rows

    text = table('word_statistics', 'wordText')
    irab = table('word_content_irab', 'irabMushakkal')
    sarf = table('word_content_sarf', 'sarf')
    qeraat = db.execute('SELECT surahNo, ayahNo, wordNo, content, note FROM qeraat_info '
                        'ORDER BY 1, 2, 3').fetchall()
    for name, t in (('irab', irab), ('sarf', sarf)):
        if t.keys() != text.keys():
            raise SystemExit(f'{name}: not the words of word_statistics')
    return text, irab, sarf, qeraat


def read_ours():
    db = sqlite3.connect(f'file:{CONTENT}?mode=ro', uri=True)
    return {(s, a): our_words(t) for s, a, t in
            db.execute('SELECT surah, number, display_text FROM ayah ORDER BY id')}


def align_all(ours, text):
    """{(surah, ayah, our word): source key or None}, and the source keys
    no word took."""
    theirs = collections.defaultdict(list)
    for key in sorted(text):
        theirs[key[:2]].append(key)
    if theirs.keys() != ours.keys():
        raise SystemExit('the source has other verses')
    out, unused = {}, []
    for v, words in ours.items():
        keys = theirs[v]
        found = align(words, [text[k] for k in keys])
        for n, j in enumerate(found, 1):
            out[(*v, n)] = None if j is None else keys[j]
        unused += [k for j, k in enumerate(keys) if j not in found]
    return out, unused


def check_quotes(match, ours, sarf):
    seen, bad = 0, []
    for (s, a, n), key in match.items():
        if key is None:
            continue
        fits = quoted_word_fits(sarf[key], ours[(s, a)][n - 1])
        seen += fits is not None
        if fits is False:
            bad.append((s, a, n))
    if set(bad) - KNOWN_SPELLING:
        raise SystemExit(f'sarf of another word: {sorted(set(bad) - KNOWN_SPELLING)}')
    return seen, bad

# ------------------------------------------------- what an i'rab rests on

def bare(text):
    return re.sub('[\u064b-\u0652\u0670]', '', text)


NEW_START = re.compile(r'(?:\([^)]*\)|﴿[^﴾]*﴾)?\s*حرف استئناف')
# A verse that opens with one of these goes on from what was said before it.
DEPENDENT = re.compile(
    'نعت|حال(?!ة)|بدل|خبر|(?<!حرف )توكيد|معطوف|مفعول|تمييز|مستثنى|استثناء|متعلق|'
    '(?<!حرف )جواب|حرف جر|مصدري|تفسير|تعليل|غاية|ظرف|جملة في محل')
# A ﴿word﴾ after one of these is not the name of another word: it opens a
# clause on a part of the word itself, or gives a meaning or an implied word.
NOT_A_NAME = re.compile(r'(?:^|^و|[،.] ?و?|\)،? و?|المصدر المؤول من|عمل|بمعنى|حذف|'
                        r'[ال]لضمير|تقدير\S*|أي|المعنى|مع)$')
# After one of these it is never the word itself (﴿يوم﴾ معطوف على ﴿يوم﴾ السابق).
ANOTHER = re.compile(r'(?:معطوف\S*(?: على (?:المصدر المؤول|محل|لفظ))? على|بدل من(?: محل)?|'
                     r'(?:نعت|توكيد)(?: \S+)? لـ)$')
NTH = {'ثان': 2, 'ثانية': 2, 'ثالث': 3, 'ثالثة': 3, 'رابع': 4, 'رابعة': 4, 'خامس': 5,
       'خامسة': 5, 'سادس': 6, 'سابع': 7, 'ثامن': 8}
COUNTED = re.compile(r'(نعت|حال|خبر|بدل)(?: لل\S+| كان| لـ﴿[^﴾]*﴾| ﴿[^﴾]*﴾)? ('
                     + '|'.join(NTH) + r')(?=[\s،.])')
JOINED_BEFORE = '[وفبلكسءي]*'
JOINED_AFTER = '(?:هم?ا?|هن|كم?ا?|كن|نا?|ني|ي|ا|ما)?'
# The other shapes of the shortest names: an assimilated nun, what ما is joined
# to, and the verbs that lose their middle letter.
SHAPED = {'ءن': 'ءلا?|ءلو|ءلن', 'عن': 'عما?', 'من': 'مما?|ممن',
          'ما': '(?:م|ع|في|كل|رب|لكن|بءس|كي)*ما', 'كان': '[ءتني]?ك[او]?ن(?:تا?|تم|وا)?',
          'ظن': 'ظننا|ظننتم?|ظنوا', 'ظل': 'ظلتم?|ظلوا', 'كاد': '[ءتني]?ك[اي]?د(?:ت|وا)?',
          'ليس': 'لستم?|لسنا|لستن|ليسوا|ليست', 'عسا': 'عسيتم'}


def plain(word):
    """The letters of a word as said: a hamza whatever its seat, the alif drawn
    as a waw or a ya an alif."""
    w = re.sub('و\u0670|ى\u0670?', 'ا', word.replace('آ', 'ءا'))
    w = ''.join(c for c, _ in sounds(w)).replace('ٱ', 'ا').replace('ة', 'ت')
    return re.sub(r'([ليو])\1+', r'\1', w)


def is_named(word, name, within=False):
    """Whether [word] is the one an i'rab names [name], but for what is joined
    to it; or, with [within], holds it. The names are in today's spelling: all
    but the shortest are compared without their alifs."""
    w, n, after = plain(word), plain(name), JOINED_AFTER
    if n not in SHAPED and len(n.replace('ا', '')) > 2:
        w, n, after = w.replace('ا', ''), n.replace('ا', ''), JOINED_AFTER.replace('ا?', '')
        if within:
            return n in w
    shapes = '|'.join([re.escape(n), *([SHAPED[n]] if n in SHAPED else [])])
    return bool(re.fullmatch(f'{JOINED_BEFORE}(?:{shapes}){after}', w))


def holds_name(words, name, but=None):
    """Whether [words] have the words of [name] in a row, other than at [but]."""
    return any(all(is_named(words[i + k], n, within) for k, n in enumerate(name))
               for within in (False, True)
               for i in range(len(words) - len(name) + 1) if i != but)


def rests_on(text, irab):
    """{(surah, ayah): {other verse: why}}: the verses of its surah that what
    the i'rab of a verse says is only true with. يَتِيمًا (90:15) is said to be
    the object of ﴿إطعام﴾ (90:14): where that is read as a verb, it is not so.
    Read from the source's wording:
      - the verse before, unless the source opens the verse with a حرف استئناف,
        or that verse is the basmala. When the verse opens with something that
        goes on from before it (DEPENDENT), what that verse rests on too;
      - the nearest verse that has a word the i'rab names between ﴿ ﴾ and this
        verse has not, what that one rests on, and the verses between;
      - for a second naat, a third khabar and so on, as many verses back as
        those before it can take.
    A verse too many does no harm: the i'rab is then shown less often."""
    words, entries = collections.defaultdict(list), collections.defaultdict(list)
    for key in sorted(text):
        words[key[:2]].append(text[key])
        entries[key[:2]].append(bare(irab[key]))
    last = {s: a for s, a in sorted(words)}
    out, nowhere = {}, []
    for (s, a), said in sorted(entries.items()):
        own, why, back = words[s, a], {}, set()
        opening = said[0]
        goes_on = bool(DEPENDENT.search(opening))
        for i, entry in enumerate(said):
            for m in re.finditer('﴿([^﴾]*)﴾', entry):
                name = [w for w in m[1].split('...')[0].split() if letters(w)]
                before = entry[:m.start()].rstrip(' :')
                if before.endswith('جملة') and entry[m.end():].startswith(' في محل') \
                        and name and is_named(own[0], name[0]):
                    goes_on = True
                if not name or NOT_A_NAME.search(before):
                    continue
                another = len(name) == 1 and ANOTHER.search(before)
                spelled = ''.join(map(consonants, name))
                if holds_name(own, name, i if another else None) or not another and \
                        len(spelled) > 2 and spelled in ''.join(map(consonants, own)):
                    continue
                at = next((t for t in [*range(a - 1, 0, -1), *range(a + 1, last[s] + 1)]
                           if holds_name(words[s, t], name)), None)
                if at is None:
                    nowhere.append((s, a, i + 1, own[i], m[1], entry))
                    continue
                for t in range(min(a, at), max(a, at) + 1):
                    why.setdefault(t, f'word {i + 1} names {m[1]}')
                back.add(at)
            for m in COUNTED.finditer(entry):
                firsts = sum(m[1] in e for e in said[:i]) + (m[1] in entry[:m.start()])
                for t in range(max(1, a - (NTH[m[2]] - 1 - firsts)), a):
                    why.setdefault(t, f'word {i + 1} is {m[0]}')
                    back.add(t)
        if a > 1 and (s, a) != (1, 2) and not NEW_START.match(opening):
            why.setdefault(a - 1, 'the verse before')
            if goes_on:
                back.add(a - 1)
        for t in back:
            for u in out.get((s, t), ()):
                why.setdefault(u, f'as verse {t}')
        why.pop(a, None)
        out[s, a] = why
    return out, nowhere


def write(match, ours, irab, sarf, rests):
    OUT.mkdir(parents=True, exist_ok=True)
    for old in OUT.glob('*.json.gz'):
        old.unlink()
    raw = packed = 0
    for surah in range(1, 115):
        texts = ({}, {})
        verses, others = {}, {}
        for (s, a), words in ours.items():
            if s != surah:
                continue
            row = []
            for n in range(1, len(words) + 1):
                key = match[(s, a, n)]
                for table, seen in zip((irab, sarf), texts):
                    t = None if key is None else table[key]
                    row.append(-1 if not t or not t.strip()
                               else seen.setdefault(t, len(seen)))
            verses[str(a)] = row
            if rests[s, a]:
                others[str(a)] = sorted(rests[s, a])
        data = json.dumps({'irab': list(texts[0]), 'sarf': list(texts[1]), 'verses': verses,
                           'rests': others}, ensure_ascii=False, separators=(',', ':')).encode()
        blob = gzip.compress(data, 9, mtime=0)
        (OUT / f'{surah:03}.json.gz').write_bytes(blob)
        raw += len(data)
        packed += len(blob)
    return raw, packed


# ------------------------------------------------------------------- report

NO_DIFFERENCE = 'لا خلاف بين القراء في هذا الموضع'
# Words of the general rules (usul). The source does not say which rows are
# usul and which are farsh: this only sorts its wording, for a first look.
USUL = re.compile(
    'صلة|الغنة|النقل|السكت|الراء|الإمالة|إمالة|التقليل|البدل|الهمز|بالإدغام|الإدغام|'
    'بالإظهار|ياء الإضافة|الروم|الإشمام|اللام|المد|بالقصر|مد |قصر|هاء السكت|ياء الزوائد|'
    'هاء التأنيث|الياء الزائدة|إخفاء|الإخفاء|بالفتح بلا خلاف')


def qeraat_kind(content, note):
    parts = re.split(r'\n---.*?---\n', content)
    differs = [p for p in parts if p.strip() and p.strip() != NO_DIFFERENCE]
    if not differs:
        return 'no difference'
    said = [r.split('/', 1)[-1] for p in differs for r in p.split('@') if r.strip()]
    if note:
        return 'has a tawjih note'
    return ('every reading in usul wording' if all(USUL.search(r) for r in said)
            else 'other wording, no note')


def report(folder, ours, text, irab, sarf, qeraat, match, unused, quotes, sizes, rests, nowhere):
    folder.mkdir(parents=True, exist_ok=True)
    (folder / 'rests-on.tsv').write_text('surah\tayah\trests on\twhy\n' + ''.join(
        f'{s}\t{a}\t{t}\t{why}\n' for (s, a), o in rests.items() for t, why in sorted(o.items())),
        encoding='utf-8')
    (folder / 'names-found-nowhere.tsv').write_text(
        'surah\tayah\tword\ttext\tname\tirab\n'
        + ''.join('\t'.join(map(str, r)) + '\n' for r in nowhere), encoding='utf-8')
    none = [k for k, v in match.items() if v is None]
    renumbered = [(k, v) for k, v in match.items() if v and k != v]
    lines = [
        '# Word alignment: Tafsir Center quran.db against content.db', '',
        f'- our words: {len(match)}; source words: {len(text)}',
        f'- aligned: {len(match) - len(none)}; uncertain (shown without entry): {len(none)}',
        f'- source words not used: {len(unused)}',
        f'- aligned under another number: {len(renumbered)}, in verses '
        + ', '.join(f'{s}:{a}' for s, a in dict.fromkeys(k[:2] for k, _ in renumbered)),
        f'- sarf entries naming their word: {quotes[0]} checked, '
        f'{len(quotes[1])} spelled otherwise: {quotes[1]}',
        f'- size: {sizes[0]} bytes of JSON, {sizes[1]} compressed', '', '## Uncertain', '']
    for s, a, n in none:
        word = ours[(s, a)][n - 1]
        around = [text[k] for k in unused if k[:2] == (s, a)]
        why = ('other vowels or signs' if letters(word) in map(letters, around)
               else 'the source splits it')
        lines.append(f'- {s}:{a}, our word {n} «{word}»: {why}; source: ' + ' | '.join(around))
    lines += ['', '## 20 random words: stored text against the source', '']
    for k in random.Random(20261224).sample([k for k, v in match.items() if v], 20):
        s, a, n = k
        d = json.loads(gzip.decompress((OUT / f'{s:03}.json.gz').read_bytes()))
        i, m = d['verses'][str(a)][2 * n - 2:2 * n]
        same = (d['irab'][i] == irab[match[k]], d['sarf'][m] == sarf[match[k]])
        lines += [f'- {s}:{a}:{n} «{ours[(s, a)][n - 1]}»: irab '
                  f'{"identical" if same[0] else "DIFFERENT"}, sarf '
                  f'{"identical" if same[1] else "DIFFERENT"}',
                  f'  - {d["irab"][i]}', f'  - {d["sarf"][m]}']
    (folder / 'alignment.md').write_text('\n'.join(lines) + '\n', encoding='utf-8')

    kinds = collections.defaultdict(list)
    lost = collections.Counter()
    used = {v: k for k, v in match.items() if v}
    # A word with two rows has none for certain (one belongs elsewhere).
    count = collections.Counter(r[:3] for r in qeraat)
    twice = [k for k, n in count.items() if n > 1]
    rowless = sorted(set(text) - set(count))
    row_of = {}
    for *k, content, note in qeraat:
        key = tuple(k)
        kind = qeraat_kind(content, note)
        if key in used and count[key] == 1:
            row_of[key] = (content, note)
            kinds[kind].append(key)
        else:
            lost[kind] += 1
    q = ['# qeraat_info against our words', '',
         'Not used by the app. The row of a source word belongs to our word as in alignment.md.', '',
         f'- rows: {len(qeraat)}; mapped with certainty: {len(row_of)}; '
         f'not mapped: {len(qeraat) - len(row_of)} ({dict(lost)})',
         f'- source words with two rows: {twice}; with none: '
         f'{[(k, text[k]) for k in rowless]}',
         f'- our words with a certain row: {len(row_of)} of {len(match)}',
         f'- rows with a tawjih note: {sum(1 for r in qeraat if r[4])}', '',
         'The source has no field that says farsh or usul. The split below is ours, from its '
         'wording only (USUL in the tool); a specialist must decide before any use.', '']
    q += [f'- {k}: {len(v)}' for k, v in sorted(kinds.items(), key=lambda e: -len(e[1]))]
    for kind, keys in sorted(kinds.items()):
        q += ['', f'## Sample: {kind}', '']
        for key in random.Random(7).sample(keys, min(5, len(keys))):
            content, note = row_of[key]
            s, a, n = used[key]
            q += [f'### {s}:{a}:{n} «{ours[(s, a)][n - 1]}»', '', '```', content, '```', '']
            if note:
                q += ['Note:', '', '```', note, '```', '']
    (folder / 'qeraat_info.md').write_text('\n'.join(q) + '\n', encoding='utf-8')
    print('\n'.join(q[4:8] + [x for x in q if re.match(r'- (no|every|other|has)', x)]))


def main():
    p = argparse.ArgumentParser()
    p.add_argument('quran_db', type=Path)
    p.add_argument('--report', type=Path)
    args = p.parse_args()
    text, irab, sarf, qeraat = read_source(args.quran_db)
    ours = read_ours()
    match, unused = align_all(ours, text)
    quotes = check_quotes(match, ours, sarf)
    rests, nowhere = rests_on(text, irab)
    sizes = write(match, ours, irab, sarf, rests)
    none = [k for k, v in match.items() if v is None]
    print(f'{len(match)} words: {len(match) - len(none)} aligned, {len(none)} uncertain {none}; '
          f'source words not used: {unused}')
    print(f'{quotes[0]} sarf entries name their word, {len(quotes[1])} in another spelling')
    print(f'{sum(map(bool, rests.values()))} verses rest on others, '
          f'{sum(len(o) > 1 for o in rests.values())} on more than one; names found in no verse '
          f'of the surah: {len(nowhere)}')
    print(f'{sizes[0]} bytes, {sizes[1]} compressed')
    if args.report:
        report(args.report, ours, text, irab, sarf, qeraat, match, unused, quotes, sizes,
               rests, nowhere)


if __name__ == '__main__':
    main()
