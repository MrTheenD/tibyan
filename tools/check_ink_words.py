"""The spelling check of hidden words: each word's ink against its letters.

A mark given to the word beside its own leaves nothing on the page once all is
hidden, but is shown and hidden with the wrong word. tools/build_ink_fixes.py
gives every mark its word by matching shapes; this looks at the outcome in the
app another way, knowing nothing of that match. For each word it counts the
letters' and the marks' pieces, and holds them to what its spelling leads one
to expect (from the word's other places in the mushaf, or from its letters and
marks, as learned from all words), and to what its neighbour has. Reported:
  letter / mark   a piece too many, and the word beside has one too few
  over            a mark that stands over or under the word beside
  far             a mark away from all of its word's letters
  no ink          a word with nothing of its own
  line            the line over a sajda's words, given to a word not under it
(A verse whose words have no boxes is one unit in the app: only the last of
these looks at it.)

    python3 tools/check_ink_words.py <edition> <pack folder> <owners>

<owners> is what test/tools/ink_owners_test.dart writes (INK_OWNERS): the
app's own shares, in the end. The text is the pack's own for a riwaya. Words
looked at and found right are in tools/ink_words_judged/<edition>.txt, and are
passed over as long as their count of pieces is the one that was looked at.
Prints the others; ends with 1 when there are any.
--judged writes the list anew: only after looking at every one.
--proof=N first gives N marks to the word beside theirs, and says how many of
them it finds. Needs numpy and scipy.
"""
import collections
import random
import re
import sys
from pathlib import Path

import numpy as np
import scipy.sparse as sp
import scipy.sparse.linalg as sl

import build_ink_fixes as fixes

SMALL_WORDS = 'ءۥۦ'
SPECK = 1.3
# Pixels of a page image to a unit of the drawn editions.
SCANS = {'shamarly': 2.45, 'madina1405': 2.95}


def read(file):
    """(page, word) -> its pieces' boxes, by their place on the page."""
    words = collections.defaultdict(dict)
    for l in open(file):
        p, i, who, *box = l.split()
        if ':' in who:
            w, b = tuple(map(int, who.split(':'))), tuple(map(float, box))
            if w[2]:
                words[int(p), w][int(i)] = b
    return words


def sajda_lines(file, k):
    """[(page, word, piece, 'line')]: lines over words not their own."""
    pages = collections.defaultdict(list)
    for l in open(file):
        p, i, who, *box = l.split()
        if ':' in who:
            pages[int(p)].append(
                (int(i), tuple(map(int, who.split(':'))),
                 tuple(float(x) / k for x in box)))
    return [(p, w, i, 'line') for p, all in pages.items() for i, w, b in all
            if b[2] - b[0] > 20 and b[3] - b[1] < 2.4 and not any(
                v == w and b[1] - 2 < c[1] < b[1] + 30 and j != i
                and min(b[2], c[2]) - max(b[0], c[0]) > .25 * (c[2] - c[0])
                for j, v, c in all)]


def groups(text):
    """How many groups of joined letters."""
    n = on = 0
    for ch in text:
        if ch in fixes.LETTERS:
            on = 1
            if ch in fixes.JOINS_NOT or ch == 'ء':
                n, on = n + 1, 0
    return n + on


def is_letter(b, k):
    return max(b[2] - b[0], b[3] - b[1]) > 9.5 * k


def expected(counts, texts):
    """How far each count is from what its text leads one to expect."""
    names, rows, cols = {}, [], []
    for k, t in enumerate(texts):
        s = f'^{t}$'
        for f in ([s[i:i + n] for n in (1, 2, 3)
                   for i in range(len(s) - n + 1)] + ['#'] * groups(t)):
            rows.append(k)
            cols.append(names.setdefault(f, len(names)))
    m = sp.csr_matrix((np.ones(len(rows)), (rows, cols)),
                      (len(texts), len(names)))
    seen = collections.defaultdict(collections.Counter)
    for t, c in zip(texts, counts):
        seen[t][c] += 1
    y, fine = np.array(counts, float), np.ones(len(counts), bool)
    for _ in range(4):
        off = y - m @ sl.lsqr(m[fine], y[fine], damp=1.5, iter_lim=300)[0]
        fine = abs(off) < .6
    for k, t in enumerate(texts):
        (top, n), = seen[t].most_common(1)
        total = sum(seen[t].values())
        if total >= 4 and n >= .6 * total:
            off[k] = counts[k] - top
    return off


def within_reach(boxes, other, letter, k):
    """Whether one of the letters or marks could be the word's that stands
    at [other]."""
    return other is None or any(
        is_letter(b, k) == letter
        and max(b[0] - other[1], other[0] - b[2]) < 3 * k
        and abs(b[1] + b[3] - other[2] - other[3]) < 60 * k for b in boxes)


def check(words, text, k):
    """[(page, word, piece, what)]."""
    keys = sorted(words)
    spelt = [text[w[:2]][w[2] - 1] for _, w in keys]
    letters = [[b for b in words[key].values() if is_letter(b, k)]
               for key in keys]
    off = [expected([len(l) for l in letters], spelt),
           expected([len(words[key]) - len(l)
                     for key, l in zip(keys, letters)], spelt)]
    span = []
    for key in keys:
        v = [b for b in words[key].values()
             if is_letter(b, k) or b[3] - b[1] > 6 * k]
        span.append((min(b[0] for b in v), max(b[2] for b in v),
                     min(b[1] for b in v), max(b[3] for b in v)) if v else None)
    found = []
    for n, key in enumerate(keys):
        a, bare = span[n], re.sub(
            f"[^{''.join(fixes.LETTERS)}{SMALL_WORDS}]", '', spelt[n])
        marks = [(i, b) for i, b in words[key].items() if not is_letter(b, k)]
        for d in (-1, 1):
            if not 0 <= n + d < len(keys) or keys[n + d][0] != key[0]:
                continue
            for o, what in zip(off, ('letter', 'mark')):
                if (o[n] > .35 and o[n + d] < -.35 and o[n] - o[n + d] > 1.1
                        and within_reach(words[key].values(), span[n + d],
                                         what == 'letter', k)):
                    found.append((*key, min(words[key]), what))
            c = span[n + d]
            if not a or not c or abs(a[2] + a[3] - c[2] - c[3]) >= 40 * k:
                continue
            for i, b in marks:
                x = (b[0] + b[2]) / 2
                if bare and (x < a[0] and bare[-1] in SMALL_WORDS
                             or x > a[1] and bare[0] == 'ء'):
                    continue
                mine = max(0, a[0] - x, x - a[1])
                if mine > 2.5 * k and max(0, c[0] - x, x - c[1]) < mine - 2 * k:
                    found.append((*key, i, 'over'))
        if a:
            found += [(*key, i, 'far') for i, b in marks
                      if max(a[0] - b[2], b[0] - a[1], a[2] - b[3] - 6 * k,
                             b[1] - a[3] - 4 * k) > 7 * k]
    return found


def misplace(words, n, k):
    """Gives [n] pieces to the word beside theirs; which."""
    draw, keys, out, pairs = random.Random(3), sorted(words), set(), []
    while len(pairs) < n:
        at = draw.randrange(1, len(keys))
        a, b = keys[at - 1:at + 1]
        if draw.random() < .5:
            a, b = b, a
        if a[0] != b[0] or a in out or b in out or len(words[a]) < 2:
            continue
        i = draw.choice(list(words[a]))
        x = words[a][i]
        if min(max(0, c[0] - x[2], x[0] - c[2]) + max(0, c[1] - x[3], x[1] - c[3])
               for c in words[b].values()) < 9 * k:
            words[b][i] = words[a].pop(i)
            out |= {a, b}
            pairs.append((a, b))
    return pairs


def main():
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    if len(args) != 3:
        sys.exit(__doc__)
    edition, owners = args[0], args[2]
    text = fixes.verse_words(Path(args[1]).resolve())
    words = read(owners)
    # A scan's owners are in its pixels.
    k = SCANS.get(edition, 1.)
    # A scan's specks tell nothing.
    words = {key: kept for key, v in words.items()
             if (kept := {i: b for i, b in v.items()
                          if max(b[2] - b[0], b[3] - b[1]) > SPECK * k})}
    for (p, w) in list(words):
        if w[2] > len(text.get(w[:2], ())):
            sys.exit(f'no text for {w} on page {p}')
    missing = [(p, (s, a, n), -1, 'no ink')
               for (s, a), p in {w[:2]: p for p, w in sorted(words)}.items()
               for n in range(1, len(text[s, a]) + 1)
               if not any((q, (s, a, n)) in words
                          for q in (p - 1, p, p + 1))]
    proof = next((int(a[8:]) for a in sys.argv if a.startswith('--proof=')), 0)
    if proof:
        before = {f[:2] for f in check(words, text, k)}
        moved = misplace(words, proof, k)
        seen = {f[:2] for f in check(words, text, k)}
        print(f'{edition}: of {proof} marks and letters given to the word '
              f'beside theirs it finds '
              f'{sum(a in seen or b in seen for a, b in moved)} '
              f'({sum(a in before or b in before for a, b in moved)} '
              'were flagged before)')
        return
    found = check(words, text, k) + missing + sajda_lines(owners, k)
    file = Path(__file__).parent / 'ink_words_judged' / f'{edition}.txt'
    known = set(file.read_text().split('\n')) if file.exists() else set()

    def line(f):
        p, w, i, what = f
        return (f"{p} {':'.join(map(str, w))} {what} "
                f"{len(words.get((p, w), ()))}")

    lines = sorted({line(f) for f in found},
                   key=lambda l: (int(l.split()[0]), l))
    if '--judged' in sys.argv:
        file.parent.mkdir(exist_ok=True)
        file.write_text(''.join(f'{l}\n' for l in lines))
        print(f'{edition}: {len(lines)} noted as right')
        return
    new = [l for l in lines if l not in known]
    pages = {p for p, _ in words}
    print(f'{edition}: {len(words)} words on {len(pages)} pages; letters or '
          f'marks that seem of another word: {len(new)} '
          f'({len(lines) - len(new)} looked at before and right)')
    for l in new:
        print(' ', l)
    sys.exit(bool(new))


if __name__ == '__main__':
    main()
