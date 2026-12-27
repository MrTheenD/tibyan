#!/usr/bin/env python3
"""Writes lib/features/mushaf/data/ink_cues.dart: the marks that go with the
first joined piece of a verse's first word (what its cue shows), for the words
where the rule of ink_cue.dart gives others.

The word's text says which marks that piece has, and in what order all the
word's marks come; the reading of the page (from the app itself) says what ink
is there. The two are matched mark by mark, by shape, order and place.

    INK_CUES=read.jsonl HIDE_AUDIT=edition HIDE_PACK=pack \\
        flutter test test/tools/ink_owners_test.dart
    python3 tools/build_ink_cues.py edition pack read.jsonl

Run it for an edition whenever its word boxes, artwork, or owners
(build_ink_fixes.py) change: a page made for other owners is not used.
--list=<file> writes, a line each, the words worth a look: those with a mark
too many or too few, and those another weighing gives other marks.
For a riwaya that comes from the server, --to-pack <edition> then takes its
entries out of ink_cues.dart and into tools/server_riwayat/
<edition>_ink_cues.json, from where build_riwaya_packs.py puts them in its pack.
Needs numpy and scipy.
"""
import collections
import itertools
import json
import pathlib
import re
import sys
import unicodedata

import numpy as np
from scipy.optimize import linear_sum_assignment

import build_ink_fixes as fixes

OUT = pathlib.Path(__file__).parent.parent / \
    'lib/features/mushaf/data/ink_cues.dart'

# Marks by their sign; two signs, two marks. a fatha, d damma, k kasra,
# S shadda, s sukun, g dagger alif, m madda, h hamza (H below), o a dot over
# an alif (O under it), n and N a small meem, y a small letter.
MARKS = {'\u064e': 'a', '\u064f': 'd', '\u0650': 'k', '\u0651': 'S',
         '\u0652': 's', '\u06e1': 's', '\u0670': 'g', '\u0653': 'm',
         '\u064b': 'aa', '\u064c': 'dd', '\u064d': 'kk', '\u065e': 'aa',
         '\u0657': 'dd', '\u0656': 'kk', '\u0654': 'h', '\u0655': 'H',
         '\u06ec': 'o', '\u06ea': 'O', '\u065c': 'O', '\u06e2': 'n',
         '\u06ed': 'N', '\u06e4': 'm', '\u06e0': 's', '\u06e7': 'y',
         '\u06df': 's', '\u06e8': 'y'}
# And what is printed of a letter apart from its body: one dot, two (:) or
# three over it; one (1) or two (2) under it; a hamza, a wasla (w), a small
# waw (W) or yeh (Y); a hamza by itself (e).
PARTS = {'\u0628': '1', '\u062c': '1', '\u062e': '.', '\u0630': '.',
         '\u0632': '.', '\u0636': '.', '\u0638': '.', '\u063a': '.',
         '\u0641': '.', '\u0646': '.', '\u062a': ':', '\u064a': '2',
         '\u0642': ':', '\u0629': ':', '\u062b': '3', '\u0634': '3',
         '\u0623': 'h', '\u0625': 'H', '\u0624': 'h', '\u0626': 'h',
         '\u0671': 'w', '\u06e5': 'W', '\u06e6': 'Y', '\u0621': 'e'}
SMALL = '\u06e5\u06e6'
PAUSES = '\u06d6\u06d7\u06d8\u06d9\u06da\u06db\u06dc'
# Joined to no letter after them, and small enough to be taken for a mark.
APART = set('\u0627\u0623\u0625\u0622\u0671\u062f\u0630\u0631\u0632\u0648'
            '\u0624\u0621\u0649\u0629\u06d2')
SHORT = set('\u0630\u062f\u0631\u0632\u0648\u0627')
UNDER = set('kHON12')
# What a mark or a letter too many costs, against a pair of the wrong shape.
LOST, LOOSE = 1.8, 3.0

Mark = collections.namedtuple('Mark', 'kind run')


def marks_of(word, maghribi):
    """The marks printed with [word], in order, each with the joined piece it
    is on (the first is 0), and how many such pieces there are."""
    word = re.sub('[\u06de\u200f\u0640]', '', word)
    letters = [i for i, c in enumerate(word)
               if unicodedata.category(c) == 'Lo' and c not in SMALL]
    out, run, apart, first = [], 0, False, True
    for i, c in enumerate(word):
        if unicodedata.category(c) == 'Lo' and c not in SMALL:
            if not first and (apart or c == '\u0621'):
                run += 1
            first, apart = False, c in APART
            if c in SHORT:
                out.append(Mark('L?', run))
        if c in PARTS:
            kind, last = PARTS[c], letters and i >= letters[-1]
            if maghribi and c == '\u0641':
                kind = '1'
            elif maghribi and c == '\u0642':
                kind = '.'
            if last and (c == '\u064a' or maghribi and c in
                         '\u0641\u0642\u0646'):
                kind = '2?' if c == '\u064a' else kind + '?'
            out.append(Mark(kind, run))
            # Dots that do not touch are more pieces than one.
            out += [Mark('.?', run)] * {':': 1, '2': 1, '3': 2}.get(kind, 0)
        elif c in MARKS:
            out += [Mark(k, run) for k in MARKS[c]]
        elif c in PAUSES:
            out.append(Mark('p', run))
    return out, run + 1


class Word:
    def __init__(self, data, height, text, maghribi=False):
        self.verse, self.given = tuple(data['verse']), data['cue']
        self.height = height
        self.pieces = {p['i']: p for p in data['pieces']}
        for p in self.pieces.values():
            p['points'] = np.array(p['points']).reshape(-1, 2)
        self.stars = [i for i, p in self.pieces.items() if p['star']]
        self.letters = [i for i in data['letters'] if i not in self.stars]
        self.alone = len(data['letters']) == 1
        self.settle(text, maghribi)
        self.others = [i for i in self.letters if i != self.first]
        self.marks = [i for i in self.pieces
                      if i not in self.letters and i not in self.stars]
        self.middle = np.median([sum(self.pieces[i]['box'][1::2]) / 2
                                 for i in self.letters])
        self.near = {}
        for i in self.marks:
            mine = self.gap(i, self.first)
            rest = min((self.gap(i, j) for j in self.others), default=1e9)
            self.near[i] = mine / height, min(rest / height, 2)
        right = sorted(self.marks, key=lambda i: -self.x(i))
        self.rank = {i: n / max(1, len(right) - 1)
                     for n, i in enumerate(right)}

    def settle(self, text, maghribi):
        """The first letter's piece; and when there are more letters than
        the text has joined pieces, those that are none: an alif too short,
        a long straight vowel, a speck, a mark over the letters."""
        runs = marks_of(text, maghribi)[1]
        alif = text.lstrip('\u06de\u200f')[0] in 'اأإآٱ'

        def odd(i):
            b = self.pieces[i]['box']
            w, h = (b[2] - b[0]) / self.height, (b[3] - b[1]) / self.height
            low = max(self.pieces[j]['box'][3] for j in self.letters)
            up = (low - b[3]) / self.height  # how far off the lowest
            if w < h / 2 and alif and i == max(self.letters, key=self.x):
                return 0
            if w < h / 2 and h < .29:
                return 3 + up
            if self.stroke(i):
                return 2 + up
            if max(w, h) < .19:
                return 1 + up
            return up if up > .3 and max(w, h) < .55 else 0

        # The alif of an opening page is small; it stands first all the same.
        if alif:
            right = max(map(self.x, self.letters))
            for i, p in self.pieces.items():
                b = p['box']
                if (i not in self.letters and b[0] > right
                        and b[3] - b[1] > .17 * self.height
                        and b[2] - b[0] < (b[3] - b[1]) / 2):
                    self.letters.append(i)
        while len(self.letters) > max(1, runs):
            i = max(self.letters, key=odd)
            if not odd(i):
                break
            self.letters.remove(i)
        # A short letter, as low as the others and left of the first, that was
        # taken for a mark.
        short = len({m.run for m in marks_of(text, maghribi)[0]
                     if m.kind == 'L?' and m.run})
        low = max(self.pieces[j]['box'][3] for j in self.letters)
        mids = [sum(self.pieces[j]['box'][1::2]) / 2 for j in self.letters]
        right = max(map(self.x, self.letters))

        def size(i):
            b = self.pieces[i]['box']
            if (i in self.letters or i in self.stars or self.stroke(i)
                    or b[2] - b[0] < .1 * self.height or b[3] - b[1]
                    < .13 * self.height or self.x(i) >= right
                    or b[3] > low + .03 * self.height
                    or b[3] < np.median(mids)
                    or (b[1] + b[3]) / 2 < min(mids)):
                return 0
            return max(b[2] - b[0], b[3] - b[1])

        for _ in range(min(short, runs - len(self.letters))):
            i = max(self.pieces, key=size)
            if size(i) < .16 * self.height:
                break
            self.letters.append(i)
        middle = max(self.letters, key=self.x)
        # A vowel over the letters: a long stroke, or a big damma.
        def mark(i):
            b = self.pieces[i]['box']
            return self.stroke(i) or max(
                b[2] - b[0], b[3] - b[1]) < .35 * self.height

        while len(self.letters) > 1 and mark(middle) and any(
                self.pieces[j]['box'][1] > self.pieces[middle]['box'][3]
                - .1 * self.height and self.pieces[j]['box'][2]
                > self.x(middle) for j in self.letters if j != middle):
            self.letters.remove(middle)
            middle = max(self.letters, key=self.x)
        self.first = middle
        # The petals of a drawn star are pieces of their own.
        if '\u06de' in text:
            side = self.pieces[middle]['box'][2]
            self.stars += [i for i, p in self.pieces.items() if i not in
                           self.stars and i != middle and p['box'][0] > side]
            self.letters = [i for i in self.letters if i not in self.stars]
        self.one = runs == 1 or len(self.letters) == 1

    def stroke(self, i):
        b, q = self.pieces[i]['box'], self.pieces[i]['points']
        w, h = b[2] - b[0], b[3] - b[1]
        if w <= h or w > .75 * self.height:
            return False
        q = q - q.mean(0)
        xx, yy = (q ** 2).sum(0)
        xy = q.prod(1).sum()
        half = np.hypot((xx - yy) / 2, xy)
        return xy < 0 and (xx + yy) / 2 - half < .05 * ((xx + yy) / 2 + half)

    def x(self, i):
        b = self.pieces[i]['box']
        return (b[0] + b[2]) / 2

    def gap(self, mark, letter):
        a, p = self.pieces[mark]['box'], self.pieces[letter]['points']
        dx = np.maximum(0, np.maximum(a[0] - p[:, 0], p[:, 0] - a[2])) * 2
        dy = np.maximum(0, np.maximum(a[1] - p[:, 1], p[:, 1] - a[3]))
        return float(np.min(np.hypot(dx, dy)
                            + .15 * np.abs(p[:, 0] - self.x(mark))))

    def beyond(self, i):
        """Whether a mark lies wholly past the first piece, over or under
        another letter that is nearer to it (a dagger alif may)."""
        if self.one or i in self.stars or i not in self.near:
            return False
        b, x = self.pieces[i]['box'], self.x(i)
        return (b[2] < self.pieces[self.first]['box'][0]
                and self.near[i][1] < self.near[i][0]
                and b[3] - b[1] < 2 * (b[2] - b[0])
                and any(self.pieces[j]['box'][0] < x < self.pieces[j]['box'][2]
                        for j in self.others))

    def look(self, i):
        """How wide, how high, and how far under the letters' middle."""
        b = self.pieces[i]['box']
        return np.array([b[2] - b[0], b[3] - b[1],
                         (b[1] + b[3]) / 2 - self.middle]) / self.height


class Shapes:
    """What each kind of mark looks like in the edition."""

    def __init__(self):
        self.of = {}

    def cost(self, kind, look):
        if '+' in kind:  # two that touch
            a, b = (self.of.get(k) for k in kind.split('+'))
            if a is None or b is None:
                return 1.6
            m = np.array([max(a[0][0], b[0][0]) + .02,
                          (a[0][1] + b[0][1]) * .85, (a[0][2] + b[0][2]) / 2])
            z = (look - m) / np.array([.06, .05, .13])
            return min(2.2, float(np.sqrt((z ** 2).mean()))) + .3
        if kind[0] in self.of:
            m, spread = self.of[kind[0]]
            z = (look - m) / spread
            return min(2.2, float(np.sqrt((z ** 2).mean())))
        return 1 + 1.5 * ((kind[0] in UNDER) != (look[2] > .12))

    def learn(self, matches):
        seen = collections.defaultdict(list)
        for word, m in matches:
            if m.loose or m.lost:
                continue
            for i, mark in m.pairs:
                if '+' not in mark.kind:
                    seen[mark.kind[0]].append(word.look(i))
        self.of = {}
        for kind, looks in seen.items():
            if len(looks) > 4:
                m = np.median(looks, 0)
                self.of[kind] = m, np.maximum(
                    [.05, .035, .09],
                    2 * np.median(np.abs(np.array(looks) - m), 0))


Match = collections.namedtuple('Match', 'cost pairs loose lost cue')


def pair(word, marks, runs, shapes, weight):
    """The cheapest pairing of the word's ink with [marks]."""
    n, m = len(word.marks), len(marks)
    sure = [j for j, k in enumerate(marks) if k.kind not in ('.?', 'L?')]
    place = [sum(k < j for k in sure) / max(1, len(sure) - 1)
             for j in range(m)]
    cost = np.zeros((n + m, n + m))
    for a, i in enumerate(word.marks):
        look, (mine, rest) = word.look(i), word.near[i]
        for j, k in enumerate(marks):
            c = shapes.cost(k.kind, look) + 2.4 * abs(word.rank[i] - place[j])
            if k.kind in ('.?', 'L?'):
                c += .8
            if word.others or runs > 1:
                off = mine - rest if k.run == 0 else rest - mine
                c += max(-.5, min(2, weight * off))
            cost[a, j] = c
        cost[a, m:] = LOOSE
    for j, k in enumerate(marks):
        cost[n:, j] = (.6 if k.kind == '2?' else 0 if k.kind[-1] == '?'
                       else LOST)
    pairs, loose, lost, own = [], [], [], []
    rows, cols = linear_sum_assignment(cost)
    for a, j in zip(rows, cols):
        if a >= n:
            if j < m and marks[j].kind[-1] != '?':
                lost.append(marks[j].kind)
            continue
        i = word.marks[a]
        if j < m:
            pairs.append((i, marks[j]))
            mine = marks[j].run == 0
        else:
            loose.append(i)
            mine = word.near[i][0] <= word.near[i][1]
        if mine or runs == 1 or not word.others:
            own.append(i)
    return Match(float(cost[rows, cols].sum()), pairs, loose, lost,
                 frozenset(own + word.stars))


def match(word, text, shapes, weight=4., maghribi=False):
    marks, runs = marks_of(text, maghribi)
    best = pair(word, marks, runs, shapes, weight)
    if not best.lost:
        return best

    def attempt(some, extra):
        nonlocal best
        m = pair(word, some, runs, shapes, weight)
        if m.cost + extra < best.cost - 1e-6:
            best = m._replace(cost=m.cost + extra)

    # A hamza or a wasla can be one with its alif in a scan.
    on = [j for j, k in enumerate(marks) if k.kind in ('h', 'H', 'w')]
    for n in (1, 2):
        for gone in itertools.combinations(on, n):
            attempt([k for j, k in enumerate(marks) if j not in gone], .4 * n)
    # The vowel of such a hamza too.
    on = [j for j, (a, b) in enumerate(zip(marks, marks[1:]))
          if a.run == b.run and a.kind in ('h', 'H') and b.kind in tuple('adks')]
    for j in on:
        attempt([k for i, k in enumerate(marks) if i not in (j, j + 1)], .8)
    # And a mark with the next one.
    on = [j for j, (a, b) in enumerate(zip(marks, marks[1:]))
          if a.run == b.run and a.kind in tuple('hHS.:a3k1w2gm')
          and b.kind in tuple('adkgsmS')]
    for n in (1, 2, 3):
        for both in itertools.combinations(on, n):
            if any(b - a < 2 for a, b in zip(both, both[1:])):
                continue
            some = [Mark(k.kind + '+' + marks[j + 1].kind, k.run)
                    if j in both else k
                    for j, k in enumerate(marks) if j - 1 not in both]
            attempt(some, .5 * n)
    return best


def base36(n):
    out = ''
    while True:
        n, d = divmod(n, 36)
        out = '0123456789abcdefghijklmnopqrstuvwxyz'[d] + out
        if not n:
            return out


def to_pack(edition):
    row = rf"  '({edition}/\d+)':\n      '([^']*)',\n"
    source = OUT.read_text()
    pages = dict(re.findall(row, source))
    if not pages:
        sys.exit(f'no cues of {edition} in {OUT.name}')
    out = pathlib.Path(__file__).parent / 'server_riwayat' / \
        f'{edition}_ink_cues.json'
    out.parent.mkdir(exist_ok=True)
    out.write_text(json.dumps({'format': 1, 'pages': pages}, indent=0) + '\n')
    OUT.write_text(re.sub(row, '', source))
    print(len(pages), 'pages ->', out)


def main():
    if '--to-pack' in sys.argv:
        return to_pack(sys.argv[sys.argv.index('--to-pack') + 1])
    options = [a for a in sys.argv[1:] if a.startswith('--')]
    edition, pack, read = [a for a in sys.argv[1:] if a not in options]
    listed = next((a[7:] for a in options if a.startswith('--list=')), None)
    texts = fixes.verse_words(pathlib.Path(pack))
    maghribi = edition in ('warsh', 'qalun')
    pages = [json.loads(x) for x in open(read)]
    words = [(p, unit, Word(w, p['height'], texts[tuple(w['verse'])][0],
                            maghribi))
             for p in pages for unit, w in p['words'].items()]

    def text(w):
        return texts[w.verse][0]

    shapes = Shapes()
    for _ in range(4):
        shapes.learn([(w, match(w, text(w), shapes, maghribi=maghribi))
                      for _, _, w in words[::2]])
    rows, look = collections.defaultdict(list), []
    changed = 0
    for p, unit, w in words:
        found = [match(w, text(w), shapes, k, maghribi) for k in (4., 3., 5.5)]
        # What is in doubt is left out: better a mark too few than another
        # letter's.
        m = found[0]._replace(
            cue=frozenset(i for i in frozenset.intersection(
                *(f.cue for f in found)) if not w.beyond(i)))
        if (m.cue != set(w.given[1:]) or w.first != w.given[0]
                or w.one != w.alone):
            changed += 1
            rows[p['page'], p['owners']].append(
                base36(int(unit)) + ':!'[w.one]
                + ','.join(base36(i) for i in [w.first, *sorted(m.cue)]))
        doubt = ([f'+{len(m.loose)}'] if m.loose else []) + m.lost
        if any(f.cue != m.cue for f in found):
            doubt.append('unsure')
        # (A star's petals are pieces too many.)
        if doubt and not (len(m.loose) > 5 and doubt == [f'+{len(m.loose)}']):
            look.append(f"{p['page']} {w.verse[0]}:{w.verse[1]} "
                        f"{unit} {' '.join(doubt)}")
    if listed:
        pathlib.Path(listed).write_text(''.join(x + '\n' for x in look))
    source = OUT.read_text()
    head, body = source.split('<String, String>{\n')
    kept = [x for x in re.findall(r"  '[^']+':\n      '[^']+',\n", body)
            if not x.startswith(f"  '{edition}/")]
    kept += [f"  '{edition}/{page}':\n      '{' '.join([owners, *some])}',\n"
             for (page, owners), some in sorted(rows.items())]
    order = {x: k for k, x in enumerate(
        sorted(kept, key=lambda x: (x.split('/')[0],
                                    int(re.search(r'/(\d+)', x)[1]))))}
    OUT.write_text(head + '<String, String>{\n'
                   + ''.join(sorted(kept, key=order.get)) + '};\n')
    print(f'{edition}: {len(words)} first words; {changed} with other marks '
          f'than the rule gives, on {len(rows)} pages; {len(look)} to look at')


if __name__ == '__main__':
    main()
