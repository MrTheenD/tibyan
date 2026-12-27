"""Reads a riwaya's drawn pages back against its text, letter group by
letter group and mark by mark, and gives the box of every word.

Only for checking and measuring: nothing here writes or changes text. The
pages are the drawings of the pack (tools/.cache/riwayat/<name>-kfqc-svg.zip);
the text is the KFGQPC file of the riwaya. Every place where the two are not
read alike is listed for a person to look at.

1. Every small shape is given the kind of the nearest of the kinds in
   tools/print_marks.npz (fatha/kasra stroke, damma, shadda, sukun, dots,
   hamza, madda, each waqf sign ...), learned from the al-Susi pages and named
   by eye.
2. The other shapes on a line are runs of joined letters. A verse's runs are
   put side by side with the runs its text has, in order. A run is read by
   its nearest look-alikes among all runs of the mushaf.
3. The marks of a page are matched one to one with the marks its text has, by
   kind and place. Those wrongly given, seen in the print, are put right by
   tools/riwaya_word_fixes.json.
4. A word's box holds its runs and its marks.

Left over, for a person: runs that look like other letters or too rare to
have look-alikes, runs or marks only in the print or only in the text.

Usage (numpy, scipy, opencv, uharfbuzz):
  python3 tools/read_print_words.py sousi [--pages 3-604]
Output: tools/.cache/riwayat/<riwaya>-read.pkl (build_riwaya_packs.py takes
the word boxes from it for a traced print) and the counts.
"""
import collections
import json
import pickle
import re
import sys
import unicodedata
import xml.etree.ElementTree as ET
import zipfile
from pathlib import Path

import cv2
import numpy as np
from scipy.optimize import linear_sum_assignment

import build_line_cuts as L
import build_riwaya_word_boxes as W
import build_word_boxes as B
import riwayat as R

MARKS = Path(__file__).with_name('print_marks.npz')
FIXES = Path(__file__).with_name('riwaya_word_fixes.json')   # see reviewed()

# ---------------------------------------------------------------- the text

VOWELS = '\u064e\u064f\u0650'
WASL = {'\u06ec': -13, '\u06ea': 9, '\u06df': 2}   # the dot of a joining alef, by its place
# What each sign of the KFGQPC riwaya texts is on the page: (kind, height from
# the line's middle). Learned from the pages (each sign's count of each kind
# fitted over all words) and agreeing with the riwaya's font.
SIGNS = {
    '\u064e': [('stroke', -11)], '\u0650': [('stroke', 8)], '\u064f': [('damma', -11)],
    '\u0651': [('shadda', -10)], '\u0652': [('circle', -13)], '\u0653': [('madda', -13)],
    '\u0654': [('hamza', -12)], '\u0655': [('hamza', 7)], '\u0621': [('hamza', 0)],
    '\u064b': [('stroke', -11)] * 2, '\u064d': [('stroke', 8)] * 2,
    '\u064c': [('damma', -11), ('second damma', -11)],
    '\u0656': [('stroke', 8)] * 2, '\u0657': [('stroke', -11)] * 2, '\u065e': [('damma', -11)] * 2,
    '\u0670': [('small alef', -6)],
    '\u06d6': [('sala', -17)], '\u06d7': [('qala', -17)], '\u06da': [('jeem', -17)],
    '\u06d8': [('meem', -17)], '\u06db': [('three dots', -17)], '\u06dc': [('seen', -14)],
    '\u06e0': [('box', -13)], '\u06e1': [('sukun', -10)], '\u06e2': [('meem', -9)],
    '\u06e4': [('madda', -13)], '\u06e5': [('small waw', 2)], '\u06e6': [('small yeh', 0)],
    '\u06e7': [('small yeh', -6)], '\u06e8': [('small noon', -9)], '\u06e9': [('sajda', 0)],
    '\u06ed': [('ring', 11)],
    '\u0628': [('dot', 7)], '\u062a': [('two dots', -6)], '\u062b': [('two dots', -6), ('dot', -9)],
    '\u0629': [('two dots', -6)], '\u062c': [('dot', 6)], '\u062e': [('dot', -6)],
    '\u0630': [('dot', -6)], '\u0632': [('dot', -4)], '\u0634': [('two dots', -6), ('dot', -9)],
    '\u0636': [('dot', -6)], '\u0638': [('dot', -6)], '\u063a': [('dot', -7)],
    '\u0641': [('dot', -7)], '\u0642': [('two dots', -7)], '\u0646': [('dot', -5)],
}
FOLD = str.maketrans({
    'ب': 'ٮ', 'ت': 'ٮ', 'ث': 'ٮ', 'ن': 'ں', 'ي': 'ى', 'ئ': 'ى', 'ج': 'ح', 'خ': 'ح', 'ذ': 'د',
    'ز': 'ر', 'ش': 'س', 'ض': 'ص', 'ظ': 'ط', 'غ': 'ع', 'ف': 'ڡ', 'ق': 'ٯ', 'ة': 'ه', 'أ': 'ا',
    'إ': 'ا', 'آ': 'ا', 'ٱ': 'ا', 'ؤ': 'و'})
APART = 'ۥۦ'        # small letters, read as marks


def text_marks(word):
    """[(kind, height, share of the word before it, sign)] of a word."""
    if word == B.HIZB:
        return [('star', 0, .5, word)]
    t = unicodedata.normalize('NFD', word)
    letters = [i for i, c in enumerate(t) if c in B.LETTERS and c != 'ـ']
    out, k = [], 0
    for i, c in enumerate(t):
        k += i in letters
        at = (max(k, 1) - .5) / max(len(letters), 1)
        after = re.match('[\u064b-\u065f\u0670\u06d6-\u06ed]*', t[i + 1:]).group()
        if c in VOWELS and i and t[i - 1] == 'ا' and not {'\u0654', '\u0655'} & set(after):
            continue                                    # drawn on the alef: see text_runs
        if c in WASL:
            out.append(('round dot', WASL[c], at, c))
        elif c == 'ي':
            last = i == letters[-1] or t[letters[letters.index(i) + 1]] == 'ء'
            if not last and not {'\u0654', '\u0655'} & set(after):
                out.append(('two dots', 7, at, c))
        elif c == 'ك':
            if i == letters[-1]:
                out.append(('kaf', -3, at, c))
        elif c == '\u0654' and t[i - 1] == '\u0650':
            out.append(('hamza', 8, at, c))             # ئِ: under its seat, with the kasra
        else:
            out += [(kind, dy, at, c) for kind, dy in SIGNS.get(c, [])]
    return out


def text_runs(word):
    """The runs of joined letters of a word, without dots; the vowel of a
    joining alef is kept, since the print draws it on the alef."""
    out, cur = [], ''
    t = unicodedata.normalize('NFC', word)
    for i, c in enumerate(t):
        if c == 'ء':
            out.append(cur)
            cur = ''
        elif c in B.LETTERS and c != 'ـ' and c not in APART:
            cur += c
            if c == 'ا' and t[i + 1:i + 2] and t[i + 1] in VOWELS:
                cur += t[i + 1]
            if c in B.RIGHT_JOINING:
                out.append(cur)
                cur = ''
    out.append(cur)
    runs = []
    for r in filter(None, out):
        s = r.translate(FOLD)
        end = len(s.rstrip(VOWELS)) - 1
        runs.append(''.join('ٮ' if c in 'ںى' and i < end else 'ڡ' if c == 'ٯ' and i < end else c
                            for i, c in enumerate(s)))
    return runs

# --------------------------------------------------------------- the pages


def area(p):
    q = np.array(p)
    return abs(np.dot(q[:, 0], np.roll(q[:, 1], 1)) - np.dot(q[:, 1], np.roll(q[:, 0], 1))) / 2


def holes(cs):
    """True for each contour that is a hole in another: most of its points
    lie inside (not all: a thin ring's do not, the points being those of the
    curves' controls)."""
    def within(p, q):
        some = p[::max(1, len(p) // 9)]
        return sum(B.inside(x, q) for x in some) * 2 > len(some)
    return [sum(1 for c, q in cs if c is not b and c[0] <= b[0] and c[1] <= b[1] and c[2] >= b[2]
                and c[3] >= b[3] and c != b and within(p, q)) % 2 == 1 for b, p in cs]


def draw(shape, inner, size, scale, centre):
    im = np.zeros(size, np.uint8)
    mid = [size[1] / 2, size[0] / 2]
    for pts, ink in [(shape, 255)] + [(q, 0) for q in inner]:
        q = (np.array(pts) - centre) * scale + mid
        cv2.fillPoly(im, [np.round(q * 16).astype(np.int32)], ink, cv2.LINE_AA, 4)
    return im


def curves(svg):
    """{box as build_word_boxes has it: (its true box, points along its
    curves)}; that module keeps only the ends and controls of the curves."""
    out = {}

    def walk(el, m, inside):
        m = B.compose(m, B.parse_transform(el.get('transform')))
        inside = inside or el.get('id') == 'content'
        if inside and el.tag == B.SVG_NS + 'path' and el.get('class') != 'ayahPolygon':
            d = el.get('d')
            for rough, segs in zip(B.contours(d), L._segments(d), strict=True):
                q = [B.apply(m, p) for p in rough]
                key = (min(x for x, _ in q), min(y for _, y in q), max(x for x, _ in q), max(y for _, y in q))
                pts = [segs[0][0]]
                for g in segs[1:]:
                    if len(g) == 3:
                        a, (b, c, e) = pts[-1], g
                        for t in (.2, .4, .6, .8):
                            u = 1 - t
                            pts.append(tuple(u ** 3 * a[i] + 3 * u * u * t * b[i] + 3 * u * t * t * c[i]
                                             + t ** 3 * e[i] for i in (0, 1)))
                    pts.append(g[-1])
                q = [B.apply(m, p) for p in pts]
                out[key] = ((min(x for x, _ in q), min(y for _, y in q),
                             max(x for x, _ in q), max(y for _, y in q)), q)
        for child in el:
            walk(child, m, inside)
    walk(ET.fromstring(svg), (1, 0, 0, 1, 0, 0), False)
    return out


OPENING = 1.2     # pages 1 and 2 are set in smaller letters than the others


def shapes(riwaya, pages):
    """Every ink shape of the pages: dict(page, line, verse, box, dy, small,
    pic). Lines are those of build_word_boxes.page_segments."""
    out = []
    with zipfile.ZipFile(R.RCACHE / f'{R.RIWAYAT[riwaya][0]}-kfqc-svg.zip') as z:
        for page in pages:
            svg = z.read(f'svg/{page:03d}.svg').decode()
            segs, true = B.page_segments(svg), curves(svg)
            if page < 3:              # read at the size of the other pages
                f = OPENING
                segs = [(v, li, [(*q[:2], [tuple(f * t for t in o) for o in q[2]]) for q in ps], cs)
                        for v, li, ps, cs in segs]
                true = {k: (tuple(f * t for t in b), [(f * x, f * y) for x, y in q])
                        for k, (b, q) in true.items()}
            middle = {}
            for _, li, pieces, _ in segs:
                middle.setdefault(li, []).extend((q[1] + q[3]) / 2 for p in pieces for q in p[2])
            middle = {li: float(np.median(v)) for li, v in middle.items() if v}
            # A hole may be filed under another line or verse than its shape.
            segs = [(v, li, ps, [true[b] for b, _ in cs]) for v, li, ps, cs in segs]
            all_ = [c for *_, cs in segs for c in cs]
            inner = [c for c, h in zip(all_, holes(all_)) if h]
            hole = {id(c[0]) for c in inner}
            for verse, li, _, cs in segs:
                for b, p in cs:
                    if id(b) in hole:
                        continue
                    w, ht = b[2] - b[0], b[3] - b[1]
                    mine = [q for c, q in inner if c[0] >= b[0] and c[1] >= b[1] and c[2] <= b[2] and c[3] <= b[3]]
                    centre = [(b[0] + b[2]) / 2, (b[1] + b[3]) / 2]
                    small = ht <= 12.5 and w <= (18 if ht < 7.5 else 12.5)
                    out.append(dict(
                        page=page, line=li, verse=verse, box=b, small=small,
                        dy=centre[1] - middle.get(li, centre[1]), mid=middle.get(li, centre[1]),
                        pic=draw(p, mine, (36, 36), 3, centre) if small else None,
                        run=draw(p, mine, (40, 64), [60 / max(w, 8), 36 / max(ht, 8)], centre)))
    return out


def small_features(rows):
    f = np.array([cv2.resize(cv2.GaussianBlur(s['pic'], (0, 0), 1.2), (18, 18),
                             interpolation=cv2.INTER_AREA).ravel() for s in rows], np.float32) / 255
    wh = np.array([[(s['box'][2] - s['box'][0]) / 4, (s['box'][3] - s['box'][1]) / 4,
                    np.clip(s['dy'] / 6, -1.5, 1.5)] for s in rows], np.float32)
    return np.c_[f, wh]


def nearest(x, c):
    lab, dist, cc = [], [], (c ** 2).sum(1)
    for i in range(0, len(x), 20000):
        d = (x[i:i + 20000] ** 2).sum(1)[:, None] + cc[None] - 2 * x[i:i + 20000] @ c.T
        lab.append(d.argmin(1))
        dist.append(np.sqrt(np.maximum(d.min(1), 0)))
    return np.concatenate(lab), np.concatenate(dist)


def apart(a, b):
    return max(a[0] - b[2], b[0] - a[2], 0) + max(a[1] - b[3], b[1] - a[3], 0)


def is_part(box, sign):
    """The dot of a ج lies in its bowl, the two of a قلى on its head; both
    are smaller than a letter's (3.4 at most against 4 for two dots, and 1.8
    against 2 for one)."""
    size, off = max(box[2] - box[0], box[3] - box[1]), apart(box, sign['box'])
    return size < 1.8 and off < .5 if sign['kind'] == 'jeem' else size < 3.4 and off < 2.6


def name_marks(rows):
    """Gives each small shape its kind ('' for a small letter)."""
    d = np.load(MARKS)
    kinds = [str(k) for k in d['kinds']]
    small = [s for s in rows if s['small']]
    lab, dist = nearest(small_features(small), d['centres'].astype(np.float32))
    for s in rows:
        s['kind'] = ''
    for s, j, far in zip(small, lab, dist):
        s['kind'], s['far'] = kinds[j], float(far)
        if s['box'][2] - s['box'][0] > 12.5 and s['kind'] != 'stroke':
            s['kind'] = ''             # a flat letter
        if s['kind'] == 'sala' and abs(s['dy']) < 7:
            s['kind'] = ''             # a lone ب, not the sign over a word
        s['pic'] = None
    # A dot among eight petals is the middle of a ۞.
    by_page = collections.defaultdict(list)
    for s in small:
        s['c'] = ((s['box'][0] + s['box'][2]) / 2, (s['box'][1] + s['box'][3]) / 2)
        by_page[s['page']].append(s)
    for ss in by_page.values():
        round_ = [s for s in ss if s['kind'] in ('petal', 'dot', 'star')]
        stars = [s for s in round_ if s['kind'] != 'petal' and sum(
            0 < (s['c'][0] - o['c'][0]) ** 2 + (s['c'][1] - o['c'][1]) ** 2 < 64 for o in round_) >= 6]
        for s in round_:
            near = [t for t in stars if abs(s['c'][0] - t['c'][0]) < 8 and abs(s['c'][1] - t['c'][1]) < 8]
            s['kind'] = 'star' if s in stars else 'petal' if near else 'dot'
        # The dots of the waqf signs ج and قلى belong to the sign.
        signs = [s for s in ss if s['kind'] in ('jeem', 'qala')]
        for s in ss:
            if s['kind'] in ('dot', 'two dots'):
                if any(is_part(s['box'], t) for t in signs):
                    s['kind'] = 'part of a sign'

# ----------------------------------------------------- letters, in order


def look_alikes(runs, k=7):
    f = np.array([cv2.resize(cv2.GaussianBlur(s['run'], (0, 0), 1.5), (32, 20),
                             interpolation=cv2.INTER_AREA).ravel() for s in runs], np.float32) / 255
    f -= f.mean(0)
    take = np.random.default_rng(0).permutation(len(f))[:8000]
    v = np.linalg.svd(f[take], full_matrices=False)[2]
    wh = np.array([[s['box'][2] - s['box'][0], s['box'][3] - s['box'][1]] for s in runs], np.float32)
    x = np.c_[f @ v[:70].T, 1.5 * np.log((wh[:, 0] + 1) / (wh[:, 1] + 1)), .15 * wh[:, 1]].astype(np.float32)
    sq, n = (x ** 2).sum(1), len(x)
    near, dist = np.zeros((n, k), int), np.zeros((n, k), np.float32)
    for i in range(0, n, 500):
        d = sq[i:i + 500, None] + sq[None] - 2 * x[i:i + 500] @ x.T
        d[np.arange(len(d)), np.arange(i, i + len(d))] = 1e9
        j = np.argpartition(d, k, 1)[:, :k]
        e = np.take_along_axis(d, j, 1)
        o = e.argsort(1)
        near[i:i + 500], dist[i:i + 500] = np.take_along_axis(j, o, 1), np.take_along_axis(e, o, 1)
    return near, dist


def side_by_side(seen, want):
    """Aligns read runs [{letters: share}] with the text's runs."""
    n, m = len(seen), len(want)
    cost = [[1.6 * (1 - o.get(e, 0)) for e in want] for o in seen]
    d = np.zeros((n + 1, m + 1))
    d[:, 0], d[0] = np.arange(n + 1), np.arange(m + 1)
    for i in range(1, n + 1):
        for j in range(1, m + 1):
            d[i, j] = min(d[i - 1, j - 1] + cost[i - 1][j - 1], d[i - 1, j] + 1, d[i, j - 1] + 1)
    out, i, j = [], n, m
    while i or j:
        if i and j and d[i, j] == d[i - 1, j - 1] + cost[i - 1][j - 1]:
            i, j = i - 1, j - 1
            out.append((i, j))
        elif i and d[i, j] == d[i - 1, j] + 1:
            i -= 1
            out.append((i, None))
        else:
            j -= 1
            out.append((None, j))
    return out[::-1]


def read_letters(rows, text):
    """[(verse, shape or None, word number or None, letters)] in order, each
    shape with its reading {letters: share} in 'read'."""
    runs = [s for s in rows if not s['kind'] and s['box'][1] < s['mid'] + 5 and s['box'][3] > s['mid'] - 5]
    by = collections.defaultdict(list)
    for i, s in enumerate(runs):
        by[s['verse']].append(i)
    for v in by.values():
        v.sort(key=lambda i: (runs[i]['page'], runs[i]['line'], -runs[i]['box'][0] - runs[i]['box'][2]))
    want = {v: [(w, r) for w, t in enumerate(text[v]) if t != B.HIZB for r in text_runs(t)] for v in by}
    near, dist = look_alikes(runs)
    # First guess: the verses whose runs count up with the text's.
    named = [None] * len(runs)
    for v, ids in by.items():
        if len(ids) == len(want[v]):
            for i, (_, r) in zip(ids, want[v]):
                named[i] = r
    for _ in range(8):
        reads = []
        for i in range(len(runs)):
            c = collections.Counter()
            for j, far in zip(near[i], dist[i]):
                if named[j]:
                    c[named[j]] += 1 / (far + .3)
            total = sum(c.values()) or 1
            reads.append({k: x / total for k, x in c.items()})
        new, steps = [None] * len(runs), []
        for v, ids in by.items():
            for a, b in side_by_side([reads[i] for i in ids], [r for _, r in want[v]]):
                if a is not None and b is not None:
                    new[ids[a]] = want[v][b][1]
                steps.append((v, None if a is None else runs[ids[a]],
                              *(want[v][b] if b is not None else (None, None))))
        changed = sum(a != b for a, b in zip(named, new))
        named = new
        print('letters read again, names changed:', changed, flush=True)
        if not changed:
            break
    for s, r in zip(runs, reads):
        s['read'] = r
    return steps

# ------------------------------------------------------------------ marks

FAR = 9.0


def match_marks(rows, text, cores):
    """Matches the marks of every page with the text's, by kind. cores:
    {(verse, word): [page, box, middle of its line]}. Returns (pairs, only in
    the text, only in the print, read as another kind)."""
    want, have = collections.defaultdict(list), collections.defaultdict(list)
    for (v, w), (page, b, mid) in cores.items():
        for kind, dy, at, sign in text_marks(text[v][w]):
            want[(page, kind)].append(((v, w), b[0], b[2], b[2] - (b[2] - b[0]) * at, mid + dy, sign))
    for s in rows:
        if s['kind'] not in ('', 'petal', 'part of a sign'):
            have[(s['page'], s['kind'])].append(s)
    pairs, text_only, print_only = [], [], []
    for key in sorted(set(want) | set(have)):
        e, g = want[key], have[key]
        if not e or not g:
            text_only += [(key, x) for x in e]
            print_only += g
            continue
        a = np.array([x[1:5] for x in e])
        c = np.array([s['c'] for s in g])
        beside = np.maximum(np.maximum(a[:, None, 0] - c[None, :, 0], c[None, :, 0] - a[:, None, 1]), 0)
        above = np.maximum(np.abs(a[:, None, 3] - c[None, :, 1]) - 4, 0)
        cost = beside + above + .05 * np.abs(a[:, None, 2] - c[None, :, 0])
        n, m = cost.shape
        whole = np.zeros((n + m, n + m))
        whole[:n, :m], whole[:n, m:], whole[n:, :m] = cost, FAR, FAR
        for i, j in zip(*linear_sum_assignment(whole)):
            if i < n and j < m:
                pairs.append((e[i], g[j]))
            elif i < n:
                text_only.append((key, e[i]))
            elif j < m:
                print_only.append(g[j])
    # Two marks that touch, or a small variant of one, are read as another
    # kind: what is left on both sides in one place goes together, listed.
    unlike = []
    for key, e in list(text_only):
        near = [(abs(s['c'][0] - e[3]) + abs(s['c'][1] - e[4]), k) for k, s in enumerate(print_only)
                if s['page'] == key[0] and e[1] - 4 < s['c'][0] < e[2] + 4 and abs(s['c'][1] - e[4]) < 7]
        if near:
            s = print_only.pop(min(near)[1])
            text_only.remove((key, e))
            unlike.append((key, e, s))
    return pairs, text_only, print_only, unlike


def join(a, b):
    return b if a is None else (min(a[0], b[0]), min(a[1], b[1]), max(a[2], b[2]), max(a[3], b[3]))


def touching(steps):
    """Two words whose letters touch are one shape, read as the letters of
    one of them. Gives such a shape 'parts' {word: box}: its box shared by the
    usual widths of the two letter runs. Returns the runs left without any
    shape."""
    width = collections.defaultdict(list)
    for _, s, _, r in steps:
        if s is not None and r is not None:
            width[r].append(s['box'][2] - s['box'][0])
    usual = {r: float(np.median(x)) for r, x in width.items()}
    left = []
    for i, (v, s, w, r) in enumerate(steps):
        if s is not None:
            continue
        beside = []
        for j in (i - 1, i + 1):
            if 0 <= j < len(steps) and steps[j][0] == v and steps[j][1] is not None and steps[j][3] is not None:
                _, t, w2, r2 = steps[j]
                over = t['box'][2] - t['box'][0] - usual[r2]
                beside.append((abs(over - usual.get(r, 8.0)), j, t, w2, r2, over))
        if not beside or min(beside)[5] < .35 * usual.get(r, 8.0):
            left.append((v, w, r))
            continue
        _, j, t, w2, r2, _ = min(beside)
        if w2 == w:
            continue
        x0, y0, x1, y1 = t['box']
        a, b = (w, r), (w2, r2)
        if j < i:
            a, b = b, a                       # a is read first: on the right
        cut = x1 - (x1 - x0) * usual.get(a[1], 8.0) / (usual.get(a[1], 8.0) + usual.get(b[1], 8.0))
        t['parts'] = {a[0]: (cut, y0, x1, y1), b[0]: (x0, y0, cut, y1)}
    return left


def reviewed(riwaya, rows, text, cores, pages):
    """tools/riwaya_word_fixes.json: marks looked at one by one in the print,
    [middle x, middle y, verse, place of the word in the verse's text]. A verse
    of null is a line drawn over the words of a sajdah, which is no word's. A
    mark the verse outlines leave out is added from the page."""
    done = 0
    for page, marks in json.loads(FIXES.read_text()).get(riwaya, {}).items():
        page = int(page)
        if page not in pages:
            continue
        here, more = [s for s in rows if s['page'] == page], None
        for x, y, verse, w in marks:
            at = lambda b: abs((b[0] + b[2]) / 2 - x) < .2 and abs((b[1] + b[3]) / 2 - y) < .2  # noqa: E731
            hit = [s for s in here if at(s['box'])]
            if not hit:
                if more is None:
                    with zipfile.ZipFile(R.RCACHE / f'{R.RIWAYAT[riwaya][0]}-kfqc-svg.zip') as z:
                        more = [b for b, _ in curves(z.read(f'svg/{page:03d}.svg').decode()).values()]
                hit = [dict(page=page, box=b, kind='outside the verse', small=True) for b in more if at(b)]
                rows.extend(hit)
            if len(hit) != 1:
                sys.exit(f'{riwaya} page {page}: {len(hit)} marks at {x}, {y}')
            s = hit[0]
            s.pop('word', None)
            if verse is not None:
                k = (tuple(map(int, verse.split(':'))), w)
                if k not in cores or cores[k][0] != page or text[k[0]][w] == B.HIZB:
                    sys.exit(f'{riwaya} page {page}: no word {w} of {verse}')
                s['word'] = k
                s.setdefault('verse', k[0])
                s.setdefault('mid', cores[k][2])
            done += 1
    return done


def read(riwaya, pages=range(1, 605)):
    text = {k: W.verse_tokens(t) for k, t in R.kfgqpc_text(riwaya).items()}
    rows = shapes(riwaya, pages)
    name_marks(rows)
    steps = read_letters(rows, text)
    cores, alone = {}, touching(steps)
    for v, s, w, _ in steps:
        if s is not None and w is not None:
            s['word'] = (v, w)
            for w, box in s.get('parts', {w: s['box']}).items():
                page, b, mid = cores.get((v, w), (s['page'], None, s['mid']))
                if (page, mid) == (s['page'], s['mid']):
                    cores[(v, w)] = (page, join(b, box), mid)
    for s in rows:                    # the ۞ of a verse
        if s['kind'] == 'star':
            for w, t in enumerate(text[s['verse']]):
                if t == B.HIZB and (s['verse'], w) not in cores:
                    cores[(s['verse'], w)] = (s['page'], s['box'], s['mid'])
                    break
    pairs, text_only, print_only, unlike = match_marks(rows, text, cores)
    for e, s in pairs + [(e, s) for _, e, s in unlike]:
        s['word'] = e[0]
    for s in rows:                    # what is left goes to the nearest word of its verse
        if 'word' not in s:
            near = [(max(b[0] - s['box'][2], s['box'][0] - b[2], 0) * 6
                     + max(b[1] - s['box'][3], s['box'][1] - b[3], 0), k)
                    for k, (page, b, _) in cores.items() if k[0] == s['verse'] and page == s['page']]
            if near:
                s['word'] = min(near)[1]
    for s in rows:
        if s['page'] < 3:
            s['box'] = tuple(t / OPENING for t in s['box'])
            s['mid'] /= OPENING
            if 'parts' in s:
                s['parts'] = {w: tuple(t / OPENING for t in b) for w, b in s['parts'].items()}
    cores = {k: (p, tuple(t / OPENING for t in b), m / OPENING) if p < 3 else (p, b, m)
             for k, (p, b, m) in cores.items()}
    print('marks looked at one by one:', reviewed(riwaya, rows, text, cores, pages))
    signs = collections.defaultdict(list)
    for s in rows:
        if s['kind'] in ('jeem', 'qala'):
            signs[s['page']].append(s)
    for s in rows:                    # the dots of a waqf sign go with it
        if s['kind'] == 'part of a sign':
            s['word'] = min(signs[s['page']], key=lambda t: apart(s['box'], t['box']))['word']
    return dict(text=text, rows=rows, steps=steps, cores=cores, pairs=pairs,
                text_only=text_only, print_only=print_only, unlike=unlike, alone=alone)


def word_boxes(d):
    """The word boxes as build_riwaya_word_boxes.build() gives them. A verse
    is exact when its runs stand one to one with its text's."""
    box = {}
    for s in d['rows']:
        if 'word' in s:
            for w, b in s.get('parts', {s['word'][1]: s['box']}).items():
                w = (s['word'][0], w)
                box[w] = join(box.get(w), b)
    odd = {v for v, s, w, r in d['steps'] if s is None or r is None}
    out = {}
    for v in sorted({x[0] for x in d['steps']}):
        words = [(w, t) for w, t in enumerate(d['text'][v]) if t != B.HIZB]
        out[v] = (v not in odd, [t for _, t in words],
                  [(n, d['cores'][(v, w)][0], *box[(v, w)]) for n, (w, _) in enumerate(words, 1)])
    return out


def main(argv):
    riwaya, pages = argv[0], range(1, 605)
    if '--pages' in argv:
        pages = W.parse_pages(argv[argv.index('--pages') + 1])
    d = read(riwaya, pages)
    for s in d['rows']:
        s.pop('pic', None), s.pop('run', None)
    count = collections.Counter(r for *_, r in d['steps'])
    alone = [x for x in d['steps'] if x[1] is None]
    extra = [x for x in d['steps'] if x[3] is None]
    other = [x for x in d['steps'] if x[1] is not None and x[3] is not None and x[1]['read'].get(x[3], 0) < .5]
    words = sum(1 for v in {x[0] for x in d['steps']} for t in d['text'][v] if t != B.HIZB)
    print(f"{riwaya}: {words} words; letter runs {len(d['steps'])}: only in the text {len(alone)}, "
          f"only in the print {len(extra)}, not read as the text's {len(other)} "
          f"({sum(count[x[3]] < 4 for x in other)} of them seen under 4 times)")
    print(f"marks: matched {len(d['pairs'])}, only in the text {len(d['text_only'])}, "
          f"only in the print {len(d['print_only'])}, read as another kind {len(d['unlike'])}")
    print('  read as another kind', collections.Counter(
        (k[1], s['kind']) for k, _, s in d['unlike']).most_common())
    print('  only in the text', collections.Counter(k[1] for k, _ in d['text_only']).most_common())
    print('  only in the print', collections.Counter(s['kind'] for s in d['print_only']).most_common())
    print('letter runs of the text without a shape', d['alone'])
    print('words without a run of their own', words - sum(
        1 for v, w in d['cores'] if d['text'][v][w] != B.HIZB))
    d['boxes'] = word_boxes(d)
    with open(R.RCACHE / f'{riwaya}-read.pkl', 'wb') as f:
        pickle.dump(d, f)
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
