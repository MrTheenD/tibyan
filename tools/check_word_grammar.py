#!/usr/bin/env python3
"""Checks assets/word_grammar/ against its source, every row of it, and lists
what a person should look at. Changes nothing.

  1. Every word of the source is accounted for: its two texts are in the app
     character for character at the right surah, verse and word, or the word
     is listed as uncertain and has none. The place is found here without the
     alignment of build_word_grammar.py: by the word's number, and in the few
     verses the source counts otherwise by the word itself.
  2. The entries describe the words they are stored at: what an i'rab says of
     its own word (the prefix or the ﴿word﴾ it names, a joined pronoun, the
     visible sign of its case, a verb) is held against the word (evidence()).
     A verse whose entries were moved by one word would break this; so each
     verse is also tried moved by one, both ways.
  3. Entries that look wrong in the source. They are shown as they are.
  4. With --riwayat, the folder test/mushaf/riwaya_every_word_test.dart wrote:
     no word of a riwaya that the app gives the Hafs grammar differs from the
     Hafs word in more than the script (script_only()); and what the app takes
     for a mere pronunciation in a verse whose i'rab it shows is held against
     the source's own table of the readings, qeraat_info (check_readings()).
     That table is not shown in the app. Nor does an i'rab show whose verse
     goes on from a verse read otherwise, or names a word of one
     (check_rests()).

Usage: python3 -I tools/check_word_grammar.py QURAN_DB OUT_DIR [--riwayat DIR]
"""
import argparse
import collections
import gzip
import json
import re
import sqlite3
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import build_word_grammar as g  # noqa: E402

SHORT = 'ًٌٍَُِ'
SUKUN = 'ْۡ'
SPECIAL = {
    'basmala': lambda v, w: v == (1, 1),
    'disconnected letters': lambda v, w: len(w) > 1 and '\u0653' in w and not set(w) & set(SHORT),
    'ya with its noun': lambda v, w: w.startswith('يَٰٓ') or w.startswith('يَٰ'),
}


def bare(text):
    return re.sub('[\u064b-\u0652\u0670]', '', text)


def ending(word):
    """The vowel or tanwin a word ends in, '' for a sukun."""
    w = re.sub('([\u064e\u064f\u0650])([\u06d6-\u06db]?)[\u06e2\u06ed]',
               lambda m: g.TANWIN[m[1]], word)
    w = ''.join(g.SHAPES.get(c, c) if c in '\u0657\u065e\u0656' else c for c in w)
    marks = [c for c in w if c in SHORT + SUKUN or 'ء' <= c <= 'ي']
    while marks and (marks[-1] in 'اىويـ' or marks[-1] in SUKUN and marks[-2:-1] == ['ا']):
        marks.pop()
    return marks[-1] if marks and marks[-1] in SHORT else ''


CASE = {'الضمة': 'ٌُ', 'الفتحة': 'ًَ', 'الكسرة': 'ٍِ', 'السكون': ''}
PREFIX = {'الواو': 'و', 'الفاء': 'ف', 'الباء': 'ب', 'اللام': 'ل', 'الهمزة': 'ءأإ', 'همزة': 'ءأإ',
          'الكاف': 'ك', 'السين': 'س', 'التاء': 'ت'}
PRONOUN = {'هاء الغائب': 'ه', 'هاء الغائبة': 'ه', 'كاف المخاطب': 'ك', 'واو الجماعة': 'و',
           'نون النسوة': 'ن', 'ألف الاثنين': 'ا'}


def evidence(word, irab, sarf):
    """[(what, fits)] of what the entry says that can be read off [word]."""
    said, out = bare(irab), []
    drawn = re.sub('[^ء-غف-يٱ]', '', word).replace('ٱ', 'ا')
    m = re.match(r'\((\S+?)(?: \S+)?\)', said)
    if m and m[1] in PREFIX:
        out.append(('prefix', drawn[:1] in PREFIX[m[1]] or m[1] == 'السين' and 'س' in drawn[:3]))
    m = re.match(r'(?:\([^)]*\)[^﴿(]{0,60}،? و)?﴿([^﴾]*)﴾', said)
    if m:
        out.append(('named word', bool(g.quoted_word_fits('{' + m[1] + '}', word))))
    for name, letter in PRONOUN.items():
        if f'({name})' in said:
            out.append(('joined pronoun', letter in drawn[1:]))
    joined = 'ضمير متصل' in said or any(f'({n})' in said for n in PRONOUN) or '(ياء' in said
    m = re.search(r'علامة (?:رفعه|نصبه|جره|جزمه) (الضمة|الفتحة|الكسرة|السكون) الظاهر', said)
    if m and not joined and '﴿إذ﴾' not in said:
        end = ending(word)
        out.append(('case sign', end in CASE[m[1]] if end else m[1] == 'السكون'))
    for tense in ('فعل ماض', 'فعل مضارع', 'فعل أمر'):
        if tense in bare(sarf):
            out.append(('verb', tense in said))
    return out


def app_entries():
    """{(surah, ayah, word): (irab, sarf)} as the app reads them."""
    out = {}
    for surah in range(1, 115):
        d = json.loads(gzip.decompress((g.OUT / f'{surah:03}.json.gz').read_bytes()))
        for a, row in d['verses'].items():
            for n in range(len(row) // 2):
                i, s = row[2 * n:2 * n + 2]
                out[surah, int(a), n + 1] = (d['irab'][i] if i >= 0 else None,
                                             d['sarf'][s] if s >= 0 else None)
    return out


def places(ours, text):
    """{source key: our key}, without g.align()."""
    theirs = collections.defaultdict(dict)
    for (s, a, w), t in text.items():
        theirs[s, a][w] = t
    out = {}
    for v, words in ours.items():
        source = theirs[v]
        if sorted(source) == list(range(1, len(words) + 1)):
            out |= {(*v, w): (*v, w) for w in source}
            continue
        # Another count: only words found once on both sides.
        a, b = [g.sounds(w) for w in words], {w: g.sounds(t) for w, t in source.items()}
        for w, t in b.items():
            if a.count(t) == 1 and list(b.values()).count(t) == 1:
                out[(*v, w)] = (*v, a.index(t) + 1)
    return out


SUSPICIOUS = {
    'empty': lambda t: not t.strip(),
    'odd characters': lambda t: re.search(
        '[^\u0621-\u0652\u0670\u0671 .،؛:؟!()\\[\\]{}﴿﴾«»/\\-\u2026\u06e1\\n]', t),
    'unbalanced brackets': lambda t: any(t.count(a) != t.count(b)
                                         for a, b in ('()', '[]', '{}', '﴿﴾', '«»')),
    'no full stop at the end': lambda t: not t.rstrip().endswith('.'),
    'repeated word': lambda t: re.search(r'(?<!\S)(\S{4,}) \1(?!\S)', t),
    'double space or space at an end': lambda t: '  ' in t or t != t.strip(),
    'double punctuation': lambda t: re.search(r'(?<!\.)\.\.(?!\.)|،،|::|،\.|\.،', t),
    'no space after a full stop or colon': lambda t: re.search(r'[.:](?=[ء-ي])', t),
    'nothing between brackets': lambda t: re.search(r'\(\s*\)|\{\s*\}|﴿\s*﴾', t),
    'vowel without a letter': lambda t: re.search('(^|[\\s({﴿])[\u064b-\u0652]', t),
    'slash': lambda t: '/' in t,
    'word broken by a space': lambda t: re.search(r'(?<!\S)الْ? (?=[ء-ي])', t),
    'no vowels': lambda t: not re.search('[\u064b-\u0652]', t),
}


def drawn(word):
    """The letters of [word], each with its signs. A hamza written right after
    its seat is canonically one letter with it; written after the signs of the
    letter before, it has no seat, as over a tatweel."""
    out = []
    for before, c in zip(' ' + word, word):
        if 'ء' <= c <= 'غ' or 'ف' <= c <= 'ي' or c in 'ٱےـ':
            out.append((c, []))
        elif c == '\u0654' and before in WITH_HAMZA:
            out[-1] = (WITH_HAMZA[before], [])
        elif c == '\u0654' and out and out[-1][0] != 'ـ':
            out.append(('ـ', [c]))
        elif out:
            out[-1][1].append(c)
    return out


WITH_HAMZA = {'ا': 'أ', 'و': 'ؤ', 'ي': 'ئ', 'ے': 'ئ'}


BARE_LAM = 'the doubled lam written bare'
# As in أَنَا۠: the Hafs print has a sign on it, the others do not.
PAUSED = 'an alif said in pause only, without its sign'
PAUSE = set('\u06d6\u06d7\u06d8\u06d9\u06da\u06db\u06dd\u06de\u06e9')
SAME_SIGN = {'\u0657': '\u064b', '\u065e': '\u064c', '\u0656': '\u064d', '\u06ed': '\u06e2'}


def script_only(own, hafs):
    """The kinds of difference between a riwaya's word and the Hafs word when
    all are of the script; None when any is not."""
    a, b, kinds = drawn(own), drawn(hafs), set()
    if len(a) != len(b):
        return None
    for i, ((c, x), (d, y)) in enumerate(zip(a, b)):
        x, y = set(x), set(y)
        if (x | y) & PAUSE and x & PAUSE != y & PAUSE:
            kinds.add('pause signs')
        x, y = x - PAUSE, y - PAUSE
        if x & set(SUKUN) != y & set(SUKUN):
            kinds.add('shape or absence of the sukun')
        x, y = x - set(SUKUN), y - set(SUKUN)
        m = {SAME_SIGN.get(k, k) for k in x}, {SAME_SIGN.get(k, k) for k in y}
        if x != y and m[0] == m[1]:
            kinds.add('shape of the tanwin or the small mim')
        x, y = m
        if d == 'ٱ' and c in 'اٱ' and not y:
            if x or c == 'ا':
                kinds.add('the hamzat wasl')
            if len(x & set('\u064e\u064f\u0650')) > 1 or \
                    x - set('\u064e\u064f\u0650\u06ec\u06ea\u06df'):
                return None
            continue
        if c != d:
            if (c, d) == ('ے', 'ي'):
                kinds.add('the returning ya')
            elif (c, d) == ('ي', 'ى') and '\u0670' in x and x <= set('\u0670\u0653'):
                kinds.add('the alif drawn as a ya')
            else:
                return None
        # The madd sign, but on an alif after a hamza, where it may be a word
        # with two; and the shadda that joins a word to the one before.
        for sign, kind, there in (
                ('\u0653', 'the madd sign', not (c == 'ا' and i and b[i - 1][0] in 'ءأ')),
                ('\u0651', "the first letter's shadda", i == 0)):
            if there and sign in x ^ y:
                kinds.add(kind)
                x, y = x - {sign}, y - {sign}
        if c == 'ـ' and x ^ y == set('\u0654\u0655'):
            kinds.add('a hamza above or below')
            continue
        if x == y:
            continue
        if c == 'ل' and y - {'\u0653'} == {'\u0651', '\u064e'} and not x and i:
            kinds.add(BARE_LAM)
        elif x ^ y == set('\u064e\u06e2') and (
                c in 'اى' and x >= set('\u064e\u06e2') and i and set(b[i - 1][1]) >= set('\u064e\u06e2')
                or i + 1 < len(b) and b[i + 1][0] in 'اى' and set(a[i + 1][1]) >= set('\u064e\u06e2')):
            kinds.add('the tanwin on its alif')
        elif x ^ y == {'\u064b'} and (
                c in 'اى' and '\u064b' in x and '\u064b' in {SAME_SIGN.get(k, k) for k in b[i - 1][1]}
                or i + 1 < len(b) and b[i + 1][0] in 'اى'
                and '\u064b' in {SAME_SIGN.get(k, k) for k in a[i + 1][1]}):
            kinds.add('the tanwin on its alif')
        else:
            return None
    return kinds


def pronounced(own, hafs):
    """The kinds of difference between a riwaya's word and the Hafs word, as
    the app names them; None when there is any other."""
    def letters(word):
        out = [('ي' if c == 'ے' else c, set(x) - PAUSE - set(SUKUN) - {'\u0653'})
               for c, x in drawn(word)]
        for i, (c, x) in enumerate(out):
            if c == 'ـ' and '\u0655' in x:
                x -= {'\u0655'}
                x |= {'\u0654'}
            if c == 'ي' and x == {'\u0670'}:
                out[i] = 'ى', x
            for tanwin in map(set, ('\u064b', '\u0657', '\u064e\u06e2')):
                if i and c in 'اى' and x >= tanwin and not out[i - 1][1] & set('\u064e\u064f\u0650'):
                    x -= tanwin
                    out[i - 1][1].update(tanwin)
        out[0][1].discard('\u0651')
        return out

    a, b, kinds = letters(own), letters(hafs), set()
    if a[0] == ('ا', {'\u0670'}) and b[:2] == [('ء', {'\u064e'}), ('ا', set())]:
        kinds.add('a hamza at the start')
        a = b[:2] + a[1:]
    if len(a) != len(b):
        return None
    for i, ((c, x), (d, y)) in enumerate(zip(a, b)):
        last = i == len(a) - 1
        if d == 'ٱ' and c in 'اٱ':
            continue
        if c != d:
            kinds.add('a hamza at the start' if i == 0 else 'a hamza inside')
            if c not in 'اوي' or d not in 'أإؤئ':
                return None
            continue
        if {SAME_SIGN.get(k, k) for k in x} == {SAME_SIGN.get(k, k) for k in y}:
            continue
        less, more = y - x, x - y
        if less == {'\u064e'} and len(more) == 1 and more <= set('\u06ea\u065c\u06ed'):
            kinds.add('a tilted fatha')
        elif c == 'م' and last and not less and more == {'\u064f', '\u06e5'}:
            kinds.add('the plural mim')
        elif c == 'م' and last and (less, more) == ({'\u064f'}, {'\u0650'}) and a[i - 1][0] == 'ه':
            kinds.add('the mim before a hamzat wasl')
        elif c == 'ت' and i and not less and more == {'\u0651'} and a[i - 1][0] in 'ذث':
            kinds.add('joined into the ta')
        elif c == 'ا' and last and not more and less == {'\u06e0'}:
            kinds.add(PAUSED)
        elif c == 'ي' and last and not less and more == {'\u064e'} and '\u0650' in a[i - 1][1]:
            kinds.add("the speaker's ya")
        elif not less and len(more) == 1 and more <= set('\u064e\u064f\u0650'):
            kinds.add('the vowel of a dropped hamza')
        elif c == 'ه' and not more and i == 1 and len(a) == 3:
            kinds.add('ha with a sukun')
        elif not (c == 'ل' and less - {'\u0670'} == {'\u0651', '\u064e'} and not x):
            return None
    return kinds


# In qeraat_info: the reader of each riwaya with his master, and the words that
# tell each kind there; the meeting of two words is told at the first of them.
RAWI = {'warsh': ('ورش', 'نافع'), 'qalun': ('قالون', 'نافع'), 'douri': ('الدوري', 'أبو عمرو'),
        'shubah': ('شعبة', 'عاصم'), 'hafs': ('حفص', 'عاصم')}
TOLD = {
    'a hamza at the start': 'نقل|تسهيل|إبدال|إسقاط',
    'a hamza inside': 'نقل|تسهيل|إبدال|أبدل|مبدلة|بلا همز',
    'a tilted fatha': 'إمال|أمال|تقليل|قلل',
    'the plural mim': 'ميم الجمع',
    "the speaker's ya": 'ياء الإضافة|نقل',
    'the vowel of a dropped hamza': 'نقل',
    'ha with a sukun': 'بإسكان الهاء',
    'the mim before a hamzat wasl': 'كسر',
    'joined into the ta': 'إدغام|أدغم',
    PAUSED: '',
}
# Words of that table for more than a way of pronouncing: where only one of two
# wordings has one, the pair is listed first.
WAYS = re.compile('(?<!ال)فتح(?! هاء التأنيث)|ضم|كسر|إسكان|سكون|تخفيف|تشديد|الياء|التاء|النون|الرفع|النصب|الخفض|ألف|حذف|'
                  'همزة وصل(?!ا)|قطع|الغيب|الخطاب|الإفراد|الجمع|التنوين|الاستفهام|الإخبار')
NAMES = 'أبو|أبي|ابن|الكسائي|خلف|خلاد|عاصم|حمزة|نافع|يعقوب|الدوري|السوسي|البزي|قنبل|' \
        'هشام|حفص|شعبة|قالون|ورش|رويس|روح'


def read_readings(db):
    """{(surah, ayah, word): [[(names, what they read)]]}, a list for the word
    and one for each way of joining it to the next."""
    out = collections.defaultdict(list)
    for s, a, w, text in sqlite3.connect(f'file:{db}?mode=ro', uri=True).execute(
            'SELECT surahNo, ayahNo, wordNo, content FROM qeraat_info'):
        for part in re.split('---.*?---', text):
            entries = []
            for e in part.split('@')[1:]:
                names, _, reading = e.replace(':', '/', 1).partition('/') if '/' not in e \
                    else e.partition('/')
                names = re.sub(r'\([^)]*\)', '', bare(names)).replace('أبوعمرو', 'أبو عمرو')
                entries.append((re.split(rf'\s+و(?={NAMES})', names.strip()),
                                ' '.join(bare(reading).split()).strip(' ."')))
            out[s, a, w].append(entries)
    return out


def reading_of(entries, riwaya):
    """What [riwaya] reads in one list of read_readings()."""
    rawi, qari = RAWI[riwaya]
    his = [t for names, t in entries for n in names
           if n == qari or n.split(' عن ')[0] == rawi and 'الكسائي' not in n]
    return ' + '.join(his or [t for names, t in entries if names[0].startswith(('باقي', 'كل '))])


def check_readings(name, rows, readings, place, save):
    """Every word beside a shown i'rab, or with a shown sarf, against the
    source's own table of the readings."""
    source = {mine: theirs for theirs, mine in place.items()}
    keys = [tuple(map(int, r[:3])) for r in rows]
    counts, untold, unknown = collections.Counter(), [], []
    wordings, examples = collections.Counter(), collections.defaultdict(list)
    for n, (key, r) in enumerate(zip(keys, rows)):
        here = readings.get(source.get(key), [])
        if r[5] == '1' or r[6] == '1':
            for i, entries in enumerate(here):
                pair = reading_of(entries, name), reading_of(entries, 'hafs')
                if pair[0] != pair[1]:
                    wordings['the word' if i == 0 else 'joined', *pair] += 1
                    seen = examples['the word' if i == 0 else 'joined', *pair]
                    if len(seen) < 5:
                        seen.append(':'.join(r[:3]) + f' {r[7]} {r[8]}')
        if r[6] != '1' or r[5] == '1':
            continue
        kinds = pronounced(r[8], r[7])
        if kinds is None:
            unknown.append(r)
        for kind in kinds or ():
            at = keys[n - 1] if kind == 'a hamza at the start' and n else key
            told = ' | '.join(reading_of(e, name) for e in readings.get(source.get(at), []))
            ok = bool(re.search(TOLD[kind], told))
            counts[kind, ok] += 1
            if not ok:
                untold.append((*r[:3], kind, r[7], r[8], rows[n - 1][7], told))
    def apart(k):
        mine, his = (set(WAYS.findall(t)) for t in k[1:])
        return ' '.join(sorted(mine - his)) + ' / ' + ' '.join(sorted(his - mine))
    listed = sorted(wordings.items(), key=lambda kn: (apart(kn[0]) == ' / ', -kn[1]))
    save(f'riwaya-{name}-readings-table.tsv',
         ('times', 'where', 'told apart by', name, 'hafs', 'examples'),
         [(n, k[0], apart(k), *k[1:], ' ; '.join(examples[k])) for k, n in listed])
    save(f'riwaya-{name}-not-told.tsv',
         ('surah', 'ayah', 'word', 'kind', 'hafs', name, 'word before', 'the table'), untold)
    kinds = sorted({k for k, _ in counts})
    return [
        '  - each kind, and how often the source\'s table of the readings tells it there: '
        + ('; '.join(f'{k} {counts[k, True]}' + (f' of {counts[k, True] + counts[k, False]}'
                                                  if TOLD[k] else ' (nothing to tell)')
                     for k in kinds) or 'none'),
        f'  - of another kind: {len(unknown)} {[tuple(r[:3]) for r in unknown[:20]]}',
        f'  - other wordings than for Hafs in that table, at the words whose sarf or i\'rab '
        f'shows: {sum(wordings.values())} in {len(wordings)} forms (riwaya-{name}-readings-table.tsv); '
        f'{sum(apart(k) != " / " for k in wordings)} of them name a vowel, a letter or the like that '
        'the other does not',
    ], len(unknown)


def named_elsewhere(entries, words, v):
    """[(word, name, verse)]: what the i'rab of verse [v] names between ﴿ ﴾
    in saying what a word of it is to another, found by its consonants not in
    that verse but in the nearest one before it, or else after it."""
    s, a = v
    def spelled(ws):  # الليل and اللاتي have one lam in the mushaf.
        return ''.join(map(g.consonants, ws)).replace('لل', 'ل')

    text = {u: spelled(w) for u, w in words.items() if u[0] == s}
    order = sorted((u for u in text if u != v), key=lambda u: (u[1] > a, abs(u[1] - a)))
    out = []
    for i, entry in enumerate(entries[v], 1):
        for name in re.findall(r'(?:على|من|لـ|المبتدإ|خبر|بـ|جملة|للفعل|مفعولي|إلى) ?﴿([^﴾]*)﴾', bare(entry)):
            n = spelled(name.split('...')[0].split())
            if len(n) > 2 and n not in text[v]:
                out += [(i, name, u) for u in order if n in text[u]][:1]
    return out


def check_rests(name, rows, entries, words, save):
    """No i'rab shows whose verse goes on from, or names a word of, a verse
    that is not read as in Hafs. Read from the source again, and more simply
    than rests_on() of build_word_grammar.py does."""
    alone, shown, wrong, named = {}, set(), [], 0
    for r in rows:
        v = int(r[0]), int(r[1])
        alone[v] = r[9] == '1'
        if r[6] == '1':
            shown.add(v)
    for v in sorted(shown):
        s, a = v
        if not alone[v]:
            wrong.append((*v, 'itself', *v))
        if a > 1 and v != (1, 2) and 'حرف استئناف' not in bare(entries[v][0])[:40] \
                and not alone[s, a - 1]:
            wrong.append((*v, 'goes on', s, a - 1))
        for i, n, u in named_elsewhere(entries, words, v):
            named += 1
            if not alone[u]:
                wrong.append((*v, f'word {i} names {n}', *u))
    save(f'riwaya-{name}-rests-wrong.tsv', ('surah', 'ayah', 'why', 'surah', 'on ayah'), wrong)
    return [f'  - verses read alone as in Hafs: {sum(alone.values())}; whose i\'rab shows: '
            f'{len(shown)}; names of words of another verse in these: {named}; shown though the '
            f'verse it rests on is read otherwise: {len(wrong)} {wrong[:20]}'], len(wrong)


def check_riwayat(folder, save, readings, place, entries, words):
    lines, bad = ['', '## The riwayat, every word', ''], 0
    for name in ('warsh', 'qalun', 'douri', 'shubah'):
        rows = [r.split('\t') for r in
                (folder / f'riwaya-{name}.tsv').read_text(encoding='utf-8').splitlines()[1:]]
        same = [r for r in rows if r[5] == '1']
        kinds, wrong, lam = collections.Counter(), [], collections.Counter()
        for r in same:
            k = script_only(r[8], r[7])
            if k is None:
                wrong.append(r)
            else:
                kinds.update(k or {'none: the same characters'})
                if BARE_LAM in k:
                    lam[g.letters(r[7])] += 1
        bad += len(wrong)
        pairs = collections.Counter((r[7], r[8]) for r in same if r[7] != r[8])
        save(f'riwaya-{name}-shown-forms.tsv', ('times', 'hafs', name),
             [(n, *p) for p, n in pairs.most_common()])
        others = collections.Counter((r[7], r[8]) for r in rows if r[6] == '1' and r[5] == '0')
        save(f'riwaya-{name}-other-words-beside-irab.tsv', ('times', 'hafs', name),
             [(n, *p) for p, n in others.most_common()])
        lines += [
            f'- {name}: of {len(rows)} Hafs words, the study opens for '
            f'{sum(r[4] == "1" for r in rows)}, the sarf shows for {len(same)}, the i\'rab for '
            f'{sum(r[6] == "1" for r in same)}',
            f'  - shown on a word that differs in more than the script: {len(wrong)} '
            f'{[tuple(r[:3]) for r in wrong[:20]]}',
            '  - what differs in the shown words: '
            + '; '.join(f'{k} {n}' for k, n in kinds.most_common()),
            '  - the words whose doubled lam is written bare: '
            + ('، '.join(f'{w} {n}' for w, n in lam.most_common()) or 'none'),
            f'  - words read another way (pronunciation only) in verses whose i\'rab shows: '
            f'{sum(others.values())} in {len(others)} forms']
        for more, wrong_ones in (check_readings(name, rows, readings, place, save),
                                 check_rests(name, rows, entries, words, save)):
            lines += more
            bad += wrong_ones
    return lines, bad


def main():
    p = argparse.ArgumentParser()
    p.add_argument('quran_db', type=Path)
    p.add_argument('out', type=Path)
    p.add_argument('--riwayat', type=Path)
    args = p.parse_args()
    args.out.mkdir(parents=True, exist_ok=True)
    text, irab, sarf, _ = g.read_source(args.quran_db)
    ours, app = g.read_ours(), app_entries()
    word_at = {(*v, n): w for v, words in ours.items() for n, w in enumerate(words, 1)}
    if app.keys() != word_at.keys():
        raise SystemExit("the app's files have other words")

    def save(name, head, rows):
        (args.out / name).write_text(
            '\n'.join('\t'.join(str(c).replace('\n', '\\n') for c in r) for r in [head, *rows])
            + '\n', encoding='utf-8')

    place = places(ours, text)
    identical, wrong, uncertain, forms = 0, [], [], collections.Counter()
    for key in sorted(text):
        mine = place.get(key)
        if mine and app[mine] == (irab[key], sarf[key]) \
                and g.sounds(word_at[mine]) == g.sounds(text[key]):
            identical += 1
            forms[word_at[mine], text[key]] += 1
        elif mine is None or app[mine] == (None, None):
            uncertain.append(key)
        else:
            wrong.append((*key, text[key], mine, word_at[mine]))
    none = [k for k, e in app.items() if e == (None, None)]
    half = [k for k, e in app.items() if (e[0] is None) != (e[1] is None)]
    save('uncertain-words.tsv', ('side', 'surah', 'ayah', 'word', 'text', 'reason'), [
        *(('app', *k, word_at[k], 'same letters, other signs than the source'
           if any(g.letters(word_at[k]) == g.letters(text[u]) and u[:2] == k[:2] for u in uncertain)
           else 'the source has it as two words') for k in none),
        *(('source', *k, text[k], 'stored nowhere') for k in uncertain)])
    save('word-forms.tsv', ('times', 'app text', 'source text', 'written the same'),
         [(n, a, b, a == b) for (a, b), n in forms.most_common()])

    # What the entries say of their word.
    counts, misfits, covered, blind = collections.Counter(), [], 0, []
    for v, words in ours.items():
        entries = [app[(*v, n)] for n in range(1, len(words) + 1)]

        def misfit(shift):
            bad = 0
            for n, w in enumerate(words):
                if 0 <= n + shift < len(words) and entries[n + shift][0]:
                    bad += any(not ok for _, ok in evidence(w, *entries[n + shift])) \
                        or g.quoted_word_fits(entries[n + shift][1], w) is False
            return bad

        for n, (w, e) in enumerate(zip(words, entries), 1):
            if not e[0]:
                continue
            found = evidence(w, *e)
            covered += bool(found)
            for what, ok in found:
                counts[what] += 1
                if not ok:
                    misfits.append((what, *v, n, w, *e))
        if len(words) > 1 and not (misfit(1) and misfit(-1)):
            blind.append((*v, len(words), ' '.join(words)))
    save('evidence-misfits.tsv', ('what', 'surah', 'ayah', 'word', 'text', 'irab', 'sarf'), misfits)
    save('shift-not-seen.tsv', ('surah', 'ayah', 'words', 'text'), blind)

    odd = [(name, kind, *k, text[k], table[k])
           for name, table in (('irab', irab), ('sarf', sarf))
           for k in sorted(table) for kind, test in SUSPICIOUS.items() if test(table[k])]
    save('suspicious-entries.tsv', ('table', 'what', 'surah', 'ayah', 'word', 'text', 'entry'), odd)

    spots = [(name, *k, w, *(e or '' for e in app[k]))
             for k, w in word_at.items() for name, test in SPECIAL.items() if test(k[:2], w)]
    for (s, a, n), w in word_at.items():
        if g.letters(w).endswith('بعد') and g.letters(word_at.get((s, a, n + 1), '')) == 'ما':
            spots += [('after + ma', s, a, m, word_at[s, a, m], *(e or '' for e in app[s, a, m]))
                      for m in (n, n + 1, n + 2) if (s, a, m) in word_at]
        if w.startswith('يَٰٓ') and g.letters(w).startswith('يايها'):
            m = n + 1
            spots.append(('the word after ya ayyuha', s, a, m, word_at[s, a, m],
                          *(e or '' for e in app[s, a, m])))
    save('special-spots.tsv', ('spot', 'surah', 'ayah', 'word', 'text', 'irab', 'sarf'), spots)

    kinds = collections.Counter((t, k) for t, k, *_ in odd)
    lines = [
        '# Every row of the source against the app', '',
        f'- source words: {len(text)}; both texts in the app, character for character, at the '
        f'same place, on the same word: {identical}',
        f'- stored nowhere: {len(uncertain)}; stored but different or misplaced: {len(wrong)} {wrong}',
        f'- app words: {len(app)}; without an entry: {len(none)} {none}; with only one text: {len(half)}',
        f'- different pairs of spellings accepted as the same word: '
        f'{sum(1 for a, b in forms if a != b)} (word-forms.tsv)', '',
        '## What the entries say of their own word', '',
        f'- words whose i\'rab says something that can be read off the word: {covered}',
        *(f'- {k}: {n} checked, {sum(m[0] == k for m in misfits)} do not fit' for k, n in counts.items()),
        f'- verses of two words or more: {sum(len(w) > 1 for w in ours.values())}; moved by one '
        f'word, either way, and not noticed: {len(blind)} (shift-not-seen.tsv)', '',
        '## Entries that look wrong in the source (shown as they are)', '',
        *(f'- {t}, {k}: {n}' for (t, k), n in sorted(kinds.items())), '',
        '## Special spots', '',
        *(f'- {k}: {n} words' for k, n in collections.Counter(s[0] for s in spots).items())]
    bad = 0
    if args.riwayat:
        words, entries = collections.defaultdict(list), collections.defaultdict(list)
        for key in sorted(text):
            words[key[:2]].append(text[key])
            entries[key[:2]].append(irab[key])
        more, bad = check_riwayat(args.riwayat, save, read_readings(args.quran_db), place,
                                  entries, words)
        lines += more
    (args.out / 'all-rows.md').write_text('\n'.join(lines) + '\n', encoding='utf-8')
    print('\n'.join(lines))
    if wrong or half or bad:
        raise SystemExit(1)


if __name__ == '__main__':
    main()
