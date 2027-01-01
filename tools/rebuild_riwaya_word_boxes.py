"""The word boxes of a published riwaya pack, built again from the pack
itself: its own pages, text and font (the artwork's sources are not needed).

Two faults of build_word_boxes.py put boxes over two rows, or on the wrong
one. A mark that no letter piece holds went to the nearest word of the whole
page, so also to one of the row above or below. And ۞, which stands above
the baseline and so has no piece, took the piece of the word after it. Here
every contour keeps to its row (build_line_cuts, with its reviewed fixes),
and ۞ is known by its shape and is in no box.

Usage: python3 tools/rebuild_riwaya_word_boxes.py <pack.zip> <out folder>
           [--pages 3-60]
Writes words-<riwaya>.json (the pack's words.json) and changes-<riwaya>.json
({verse: [[word, old box, new box]]}). Pages 1 and 2, whose rows are not the
others', keep their boxes. Needs uharfbuzz.
"""
import json
import lzma
import math
import multiprocessing
import re
import statistics
import sys
import zipfile
from collections import Counter
from pathlib import Path

import numpy

import build_line_cuts as C
import build_riwaya_word_boxes as R
import build_word_boxes as B


# What one contour more or less than the word's text asks for costs in align.
COUNT_WEIGHT = 2.0
# Letters are taller than this; dots by the line are not letters (nor, by
# their width too, the small alefs and the digits of a verse's number).
SMALLEST = 4.2
# Marks with their middle lower than this, from the line the letters stand on,
# are marks below it: on the pages, and in the font's own units.
PAGE_LOW, FONT_LOW = 0, 50
# What it costs a word to begin or end with an alef its text has not there, or
# to lack one.
ALEF_WEIGHT = 3.0


# Words cut by eye: each has just the pieces its letters make, from where the
# word before it ends (or so many, where the page joins some).
REVIEWED = {'douri': [('4:12', 56), ('4:36', 18), ('79:12', 3), ('79:12', 4)]}


# Words that took a neighbour's mark, seen by eye: they have all their own.
SOUND = {
    'shubah': [('6:61', 10)],
    'warsh': [('10:56', 1)],
    'qalun': [('2:35', 16), ('2:113', 11), ('2:176', 40), ('7:133', 16), ('10:56', 1),
              ('26:113', 4), ('69:7', 4)],
    'douri': [('39:66', 11), ('64:9', 5), ('67:17', 6)],
}


def outline(points):
    """The points of a contour, with more along its long sides."""
    p = numpy.asarray(points)
    q = numpy.roll(p, -1, 0)
    return numpy.concatenate([p + (q - p) * t for t in (0, .25, .5, .75)])


def nearest(mark, letters):
    """The index of the letter [(box, outline)] a mark (box) belongs to: the
    nearest by its own outline, sideways counting more. None when it stands
    clear of them all: the digits of a verse's number."""
    x = (mark[0] + mark[2]) / 2
    best, at = (B.MARK_H_WEIGHT * 6) ** 2, None
    for i, (box, ps) in enumerate(letters):
        gap = max(box[0] - x, x - box[2], 0)
        if (B.MARK_H_WEIGHT * gap) ** 2 >= best:
            continue
        dx = numpy.abs(ps[:, 0] - x)
        dy = numpy.maximum(numpy.maximum(ps[:, 1] - mark[3], mark[1] - ps[:, 1]), 0)
        d = ((B.MARK_H_WEIGHT * numpy.maximum(dx - .3, 0)) ** 2 + dy ** 2).min()
        if d < best:
            best, at = d, i
    return at


def within(a, b):
    """Whether a contour (points) is a hole of the letter [b] (points)."""
    held = sum(B.inside(q, b) for q in a[::max(1, len(a) // 8)])
    return held > len(a[::max(1, len(a) // 8)]) / 2


def star_of(boxes, verse_of, verse):
    """The indexes of the contours of the ۞ of [verse]: petals round a middle
    one, all within 5 units of it, eight in all. No marks stand so."""
    small = [(i, (b[0] + b[2]) / 2, (b[1] + b[3]) / 2) for i, b in enumerate(boxes)
             if b[2] - b[0] < 3.6 and b[3] - b[1] < 3.6]
    best = []
    for i, x, y in small:
        if verse_of[i] != verse:
            continue
        held = [q for q in small if (q[1] - x) ** 2 + (q[2] - y) ** 2 < 25]
        # In the middle: petals on every side of it.
        if len(held) >= 7 and min(
                sum(q[1] < x - 1 for q in held), sum(q[1] > x + 1 for q in held),
                sum(q[2] < y - 1 for q in held), sum(q[2] > y + 1 for q in held)) >= 2:
            best = max(best, held, key=len)
    return [q[0] for q in best]


def segments(job):
    """[(verse, page, row, pieces)] of a page, right to left, without
    the ۞ of its [starred] verses, and {verse: petals of its ۞}."""
    riwaya, page, svg, grid, starred = job
    items, verses = B.read_page(svg)
    rows = C._item_lines(items, *grid, fixes=C.line_fixes(riwaya, page))
    verse_of = []
    for box, _ in items:
        c = ((box[0] + box[2]) / 2, (box[1] + box[3]) / 2)
        verse_of.append(next(((s, a) for s, a, parts in verses
                              if any(B.inside(c, p) for p in parts)), None))
    # Some printed stars are not in the text, so every verse is looked at.
    stars = {v: star_of([b for b, _ in items], verse_of, v) for v in set(verse_of) - {None}}
    stars = {v: held for v, held in stars.items() if held or v in starred}
    petals = {i for held in stars.values() for i in held}
    per_row = {}
    for i, ((box, pts), row, verse) in enumerate(zip(items, rows, verse_of)):
        # The line over the words of a prostration is no word's.
        if box[2] - box[0] > 25 and box[3] - box[1] < 2.5:
            continue
        if verse and i not in petals and box[2] > box[0] and box[3] > box[1]:
            per_row.setdefault(row, []).append((box, pts, verse))
    out = []
    for row, lst in sorted(per_row.items()):
        big = [(b, p) for b, p, _ in lst if b[3] - b[1] > 8]
        if not big:
            continue
        mid = statistics.median((b[1] + b[3]) / 2 for b, _ in big)
        best, base, y = -1, mid, mid - 16
        while y <= mid + 16:
            ink = sum(b - a for bb, p in big if bb[1] <= y <= bb[3]
                      for a, b in B.crossings(p, y))
            if ink > best:
                best, base = ink, y
            y += 0.25
        letters, marks = [], []
        for box, pts, verse in lst:
            xs = []
            small = box[3] - box[1] < SMALLEST or (
                box[2] - box[0] < 3.5 and box[3] - box[1] < 8.5)
            if not small and box[1] <= base + 1 and box[3] >= base - 1:
                xs = [x for dy in (-1.0, 0.0, 1.0)
                      for ab in B.crossings(pts, base + dy) for x in ab]
            if (not xs and box[2] - box[0] < 6 and box[3] - box[1] >= 8
                    and base - 8 <= box[3] < base):
                # An alef that ends above the line the others stand on.
                xs = [box[0], box[2]]
            if not xs and box[3] - box[1] >= 9 and base - 8 <= box[3] < base:
                # Letters set a little above the others' line.
                xs = [box[0], box[2]]
            if not xs and box[2] - box[0] < 7.5 and box[3] - box[1] >= 14 and box[3] < base:
                # One that leans, with its kasra under it: no mark is so tall.
                lean = (box[2] - box[0]) / 4
                xs = [box[0] + lean, box[2] - lean]
            if xs:
                letters.append([min(xs), max(xs), [box], pts, verse])
            else:
                # 0 for one above the line, 1 for one below.
                marks.append((*box, int((box[1] + box[3]) / 2 > base + PAGE_LOW)))
        # A hole is of the letter it is in.
        letters.sort(key=lambda c: (c[2][0][0] - c[2][0][2]) * (c[2][0][3] - c[2][0][1]))
        pieces = []
        for c in letters:
            whole = next((p for p in pieces if within(c[3], p[3])), None)
            if whole:
                whole[2] += c[2]
            else:
                pieces.append(c)
        if not pieces:
            continue
        # A mark is of the nearest letter, whatever its verse: an outline
        # also holds the high marks of the row under it.
        shapes = [(p[2][0], outline(p[3])) for p in pieces]
        for box in marks:
            at = nearest(box, shapes)
            if at is not None:
                pieces[at][2].append(box)
        pieces.sort(key=lambda p: -(p[0] + p[1]))
        # An outline can reach over the verse's number to one letter of the
        # next verse, or of the one before: the number leaves a wide gap, and
        # the letter stands by the verse it is of.
        for i in range(1, len(pieces)):
            if pieces[i - 1][0] - pieces[i][1] <= 14 or pieces[i - 1][4] != pieces[i][4]:
                continue
            after = pieces[i + 1][4] if i + 1 < len(pieces) else None
            before = pieces[i - 2][4] if i > 1 else None
            if after and after > pieces[i][4] and pieces[i][0] - pieces[i + 1][1] < 10:
                pieces[i][4] = after
            elif (before and before < pieces[i - 1][4]
                  and pieces[i - 2][0] - pieces[i - 1][1] < 10):
                pieces[i - 1][4] = before
        by_verse = {}
        for x0, x1, boxes, _, verse in pieces:
            by_verse.setdefault(verse, []).append(
                (x0, x1, boxes, is_alef(x0, x1, boxes[0]) and boxes[0][3] < base + 3))
        out += [(verse, page, row, ps) for verse, ps in by_verse.items()]
    return out, {v: len(held) for v, held in stars.items()}


def union(boxes):
    return [round(f(b[i] for b in boxes) * 10) for i, f in enumerate((min, min, max, max))]


ALEFS = 'اٱأإآ'


def alef_ends(word):
    """Whether a word begins, and ends, with an alef that stands alone."""
    ls = [ch for ch in word if ch in B.LETTERS]
    return (bool(ls) and ls[0] in ALEFS,
            bool(ls) and ls[-1] in ALEFS and word.rstrip()[-1] not in 'ۥۦ' and (
                len(ls) == 1 or ls[-2] in B.RIGHT_JOINING or ls[-2] in B.NON_JOINING))


def is_alef(x0, x1, box):
    return x1 - x0 < 5.5 and box[2] - box[0] < 7.5 and box[3] - box[1] >= 10


def align(pieces, counts, widths, asked=None, ends=None):
    """build_word_boxes.align, also by the contours each word has: [pieces]
    are (x0, x1, contours, alef) of each row, [asked] the contours of each word."""
    flat = [(si, *p) for si, row in enumerate(pieces) for p in row]
    n, count = len(flat), len(counts)
    total = [0]
    for p in flat:
        total.append(total[-1] + p[3])
    best = [[math.inf] * (n + 1) for _ in range(count + 1)]
    back = [[0] * (n + 1) for _ in range(count + 1)]
    best[0][0] = 0.0
    for i in range(1, count + 1):
        k = counts[i - 1]
        for t in range(i, n - count + i + 1):
            for f in range(t - 1, max(i - 2, t - k - 6), -1):
                if flat[f][0] != flat[t - 1][0]:
                    break
                cost = best[i - 1][f]
                if cost == math.inf:
                    continue
                m = t - f
                cost += B.EXTRA * (m - k) if m >= k else B.MISSING * (k - m)
                if f and flat[f - 1][0] == flat[f][0]:
                    # A tail that runs under the next word is no reason not to cut.
                    cost -= B.GAP_WEIGHT * max(-2, flat[f - 1][1] - flat[f][2])
                if widths:
                    wide = max(p[2] for p in flat[f:t]) - min(p[1] for p in flat[f:t])
                    cost += B.WIDTH_WEIGHT * abs(math.log(max(wide, .5) / widths[i - 1]))
                if asked:
                    cost += COUNT_WEIGHT * min(6, abs(total[t] - total[f] - asked[i - 1]))
                if ends:
                    cost += ALEF_WEIGHT * ((flat[f][4] != ends[i - 1][0])
                                           + (flat[t - 1][4] != ends[i - 1][1]))
                if cost < best[i][t]:
                    best[i][t], back[i][t] = cost, f
    if best[count][n] == math.inf:
        return None
    groups, t = [], n
    for i in range(count, 0, -1):
        groups.append((back[i][t], t))
        t = back[i][t]
    return groups[::-1]


def words_of(job):
    """[[page, contours]] of a verse's words, or None."""
    segs, tokens, widths, asked, kinds, moved, sound, reach = job
    rows = [ps for _, _, ps in segs]
    sizes = [[(x0, x1, len(boxes), alef) for x0, x1, boxes, alef in row] for row in rows]
    counts = [B.predicted_pieces(t) for t in tokens]
    ends = [alef_ends(t) for t in tokens]
    groups = align(sizes, counts, None, asked, ends)
    if groups is None:
        return None
    flat = [(segs[si][0], p) for si, row in enumerate(rows) for p in row]
    scale = statistics.median(
        (max(p[1] for _, p in flat[f:t]) - min(p[0] for _, p in flat[f:t])) / w
        for (f, t), w in zip(groups, widths))
    groups = align(sizes, counts, [scale * w for w in widths], asked, ends)
    row_of = [i for i, row in enumerate(rows) for _ in row]
    ends = [alef_ends(t) for t in tokens]

    def word(f, t):
        return [flat[f][0], [box for _, p in flat[f:t] for box in p[2]],
                [p[2][0] for _, p in flat[f:t]], row_of[f]]

    def judged(i, cut):
        """The cost of words i and i + 1 cut at [cut], their marks traded."""
        spans = ((groups[i][0], cut), (cut, groups[i + 1][1]))
        pair = [word(*q) for q in spans]
        trade(pair, kinds[i:i + 2], reach)
        cost = -B.GAP_WEIGHT * max(-2, flat[cut - 1][1][0] - flat[cut][1][1])
        for j, ((f, t), w) in enumerate(zip(spans, pair), i):
            ps = [p for _, p in flat[f:t]]
            m = t - f - counts[j]
            wide = max(p[1] for p in ps) - min(p[0] for p in ps)
            cost += (COUNT_WEIGHT * min(6, abs(len(w[1]) - asked[j]))
                     + (B.EXTRA * m if m >= 0 else -B.MISSING * m)
                     + ALEF_WEIGHT * ((ps[0][3] != ends[j][0])
                                      + (ps[-1][3] != ends[j][1]))
                     + B.WIDTH_WEIGHT * abs(math.log(max(wide, .5) / (scale * widths[j]))))
        return cost
    # Each cut again, a letter to either side, now that marks can be traded.
    for _ in range(2):
        for i in range(len(groups) - 1):
            (f, cut), (_, t) = groups[i], groups[i + 1]
            if row_of[f] != row_of[t - 1]:
                continue
            tries = [q for q in (cut, cut - 1, cut + 1) if f < q < t]
            costs = [judged(i, q) for q in tries]
            if min(costs) < costs[0] - 2:
                cut = tries[costs.index(min(costs))]
                groups[i], groups[i + 1] = (f, cut), (cut, t)
    # The small waw or yaa a word ends with stands apart, by the next word.
    for i in range(len(groups) - 1):
        (f, cut), (_, t) = groups[i], groups[i + 1]
        if (tokens[i].rstrip('ٖۗۘۙۚۛٓۖ')[-1:] in ('ۥ', 'ۦ', 'ے') and cut - f < counts[i]
                and cut + 1 < t and row_of[f] == row_of[cut]
                and t - cut > counts[i + 1]):
            box = flat[cut][1][2][0]
            if box[3] - box[1] < 9 and box[2] - box[0] < 9:
                groups[i], groups[i + 1] = (f, cut + 1), (cut + 1, t)
    for i, *n in moved:
        cut = groups[i - 1][0] + (n[0] if n else counts[i - 1])
        groups[i - 1], groups[i] = (groups[i - 1][0], cut), (cut, groups[i][1])
    words = [word(*g) for g in groups]
    trade(words, kinds, reach, sound)
    small_letters(tokens, words)
    # Two neighbours, one with too much and one with too little: to look at.
    over = [(len(w[1]) - n, len(w[2]) - k, w[3]) for w, n, k in zip(words, asked, counts)]
    doubt = [i for i, (a, b) in enumerate(zip(over, over[1:]), 1) if a[2] == b[2]
             and (a[0] * b[0] <= -.8 or a[1] * b[1] < 0) and (a[1] or b[1])]
    return [[page, boxes, i in doubt] for i, (page, boxes, _, _) in enumerate(words, 1)]


def held(boxes):
    """How many marks of each kind are among the contours of a word."""
    out = [0] * 2
    for q in boxes:
        if len(q) > 4:
            out[q[4]] += 1
    return out


def trade(words, kinds, reach=9, sound=()):
    """Marks between two words that the nearest letter gave to the wrong one:
    where a word has more of a kind than its text asks for and the next one
    fewer, the marks nearest to that one's letters go over, when they are not
    [reach] nearer to their own. The words [sound] (from 1) take none."""
    def gap(box, letters):
        return min(max(q[0] - box[2], box[0] - q[2], 0) * 2
                   + max(q[1] - box[3], box[1] - q[3], 0) for q in letters)
    for i in range(len(words) - 1):
        for a, b in ((i, i + 1), (i + 1, i)):
            if words[a][3] != words[b][3] or b + 1 in sound:
                continue
            has, lacks = held(words[a][1]), held(words[b][1])
            for k in range(2):
                n = min(round(has[k] - kinds[a][k]), round(kinds[b][k] - lacks[k]))
                if n < 1:
                    continue
                near = sorted((gap(q, words[b][2]), j) for j, q in enumerate(words[a][1])
                              if len(q) > 4 and q[4] == k)
                go = [j for d, j in near[:n]
                      if d < 5 and d <= gap(words[a][1][j], words[a][2]) + reach]
                words[b][1].extend(words[a][1][j] for j in go)
                words[a][1][:] = [q for j, q in enumerate(words[a][1]) if j not in go]


def small_letters(tokens, words):
    """The small waw or yaa that ends a word stands apart on the line, and the
    letters of the next word can be nearer to it: it goes back."""
    for token, a, b in zip(tokens, words, words[1:]):
        if a[3] != b[3] or token.rstrip('ٖۗۘۙۚۛٓۖ')[-1:] not in ('ۥ', 'ۦ'):
            continue
        last, first = min(a[2]), max(b[2], key=lambda q: q[2])
        wide, high = last[2] - last[0], last[3] - last[1]
        if wide < 9 and high < 8 and (high < (5.9 if wide < 5.6 else 5.4)
                                      or len(a[2]) >= B.predicted_pieces(token)):
            continue  # It is there, as a letter, and not a haa it should follow.

        def ends(q):
            wide, high = q[2] - q[0], q[3] - q[1]
            return (len(q) > 4 and 2.8 < wide < 9 and 3.4 < high < 8 and high > .62 * wide
                    and (q[0] + q[2]) / 2 < last[0] + 1.5
                    and last[1] < (q[1] + q[3]) / 2 < last[3] + 6)
        if any(ends(q) for q in a[1]):
            continue
        for q in [q for q in b[1] if ends(q) and (q[0] + q[2]) / 2 > first[2] - 1.5][:1]:
            a[1].append(q)
            b[1].remove(q)


def font_contours(font_bytes, words):
    """{word: contours it is drawn with}: those of its glyphs in the font,
    less one for every two letters that join; and {word: marks of each kind}."""
    import uharfbuzz as hb
    font = hb.Font(hb.Face(font_bytes))
    shapes = []
    draw = hb.DrawFuncs()
    draw.set_move_to_func(lambda x, y, _: shapes.append([(x, y)]))
    draw.set_line_to_func(lambda x, y, _: shapes[-1].append((x, y)))
    draw.set_quadratic_to_func(lambda a, b, x, y, _: shapes[-1].append((x, y)))
    draw.set_cubic_to_func(lambda a, b, c, d, x, y, _: shapes[-1].append((x, y)))
    draw.set_close_path_func(lambda _: None)
    glyphs, out, marks = {}, {}, {}
    for word in words:
        buf = hb.Buffer()
        buf.add_str(word)
        buf.guess_segment_properties()
        hb.shape(font, buf)
        total, of = 0, [0] * 2
        for info, at in zip(buf.glyph_infos, buf.glyph_positions):
            if info.codepoint not in glyphs:
                shapes.clear()
                font.draw_glyph(info.codepoint, draw, None)
                glyphs[info.codepoint] = [
                    (min(y), max(y)) for x, y in (zip(*c) for c in shapes)]
            total += len(glyphs[info.codepoint])
            for low, high in glyphs[info.codepoint]:
                low, high = low + at.y_offset, high + at.y_offset
                if high - low < 345 or low > 80 or high < -80:
                    of[(low + high) / 2 < -FONT_LOW] += 1
        letters = sum(ch in B.LETTERS for ch in word)
        pieces = B.predicted_pieces(word) - sum(ch in 'ۥۦ' for ch in word)
        out[word], marks[word] = total - (letters - pieces), of
    return out, marks


def contours_asked(found, tokens, font):
    """[font]'s counts, put right where the pages draw a sign otherwise (a
    small amount for each character, from the words [found])."""
    per = {}
    for v, ws in found.items():
        for t, w in zip(tokens[v], ws or []):
            per.setdefault(t, []).append(len(w[1]))
    names = {c: i for i, c in enumerate(sorted({c for t in per for c in t}))}
    a, y, weight = numpy.zeros((len(per), len(names))), numpy.zeros(len(per)), numpy.zeros(len(per))
    for i, (t, ns) in enumerate(per.items()):
        for c, n in Counter(t).items():
            a[i, names[c]] = n
        y[i], weight[i] = statistics.median(ns) - font[t], min(len(ns), 9) ** .5
    calm = 5 * numpy.eye(len(names))
    for _ in range(4):
        x = numpy.linalg.lstsq(numpy.vstack([a * weight[:, None], calm]),
                               numpy.concatenate([y * weight, numpy.zeros(len(names))]),
                               rcond=None)[0]
        weight = numpy.where(numpy.abs(a @ x - y) > 1.5, weight * .3, weight)
    out = dict(font)
    for t, v in zip(per, a @ x):
        usual, asked = statistics.median(per[t]), font[t] + float(v)
        # A word met often is known by itself, if it is not cut wrong each time.
        out[t] = usual if len(per[t]) >= 5 and abs(usual - asked) < 1.5 else asked
    return out


def marks_asked(found, tokens, font):
    """The marks (above, below) each word is drawn with on the pages: what it
    mostly has when it is met often, else [font]'s, put right for the signs
    that the pages draw otherwise throughout."""
    per = {}
    for v, ws in found.items():
        for t, w in zip(tokens[v], ws or []):
            per.setdefault(t, Counter())[tuple(held(w[1]))] += 1
    usual = {t: c.most_common(1)[0] for t, c in per.items()}
    names = {c: i for i, c in enumerate(sorted({c for t in per for c in signs(t)}))}
    a, weight = numpy.zeros((len(per), len(names))), numpy.zeros(len(per))
    y = numpy.array([[q - f for q, f in zip(usual[t][0], font[t])] for t in per], float)
    for i, t in enumerate(per):
        for c, n in Counter(signs(t)).items():
            a[i, names[c]] = n
        weight[i] = min(usual[t][1], 9) ** .5
    calm = numpy.eye(len(names))
    out = []
    for k in range(2):
        w = weight.copy()
        for _ in range(5):
            x = numpy.linalg.lstsq(numpy.vstack([a * w[:, None], calm]),
                                   numpy.concatenate([y[:, k] * w, numpy.zeros(len(names))]),
                                   rcond=None)[0]
            w = weight / (1 + 4 * numpy.abs(a @ x - y[:, k]))
        out.append({t: usual[t][0][k] if usual[t][1] >= 3 and usual[t][1] > .6 * sum(per[t].values())
                    else font[t][k] + round(float(v)) for t, v in zip(per, a @ x)})
    return out


def signs(word):
    """The characters of a word, a letter with the signs right after it too."""
    return list(word) + [word[i:i + 3] for i in range(len(word) - 2)
                         if word[i] in ALEFS and word[i + 2] not in B.LETTERS]


def main(argv):
    pages = range(3, 605)
    if '--pages' in argv:
        i = argv.index('--pages')
        a, _, b = argv[i + 1].partition('-')
        pages = range(max(3, int(a)), int(b or a) + 1)
        del argv[i:i + 2]
    pack, out = zipfile.ZipFile(argv[0]), Path(argv[1])
    out.mkdir(parents=True, exist_ok=True)
    data = json.loads(lzma.decompress(pack.read('riwaya.json.xz')))
    old = json.loads(lzma.decompress(pack.read('words.json.xz')))
    riwaya = data['id']
    tokens = {(v[0], v[1]): R.verse_tokens(v[6]) for v in data['verses']}
    starred = {v for v, t in tokens.items() if B.HIZB in t}
    jobs = ((riwaya, p, lzma.decompress(pack.read(f'{p:03d}.svg.xz')).decode(),
             data['grid'], starred) for p in pages)
    by_verse, petals = {}, dict.fromkeys(starred, 0)
    with multiprocessing.Pool() as pool:
        for found in pool.imap(segments, jobs, chunksize=4):
            found, stars = found
            for v, n in stars.items():
                petals[v] = petals.get(v, 0) + n
            for verse, page, row, cs in found:
                by_verse.setdefault(verse, []).append((page, row, cs))
    widths = R.font_widths(pack.read(data['font']), {
        t for v in by_verse for t in tokens[v] if t != B.HIZB})
    words = {v: [t for t in tokens[v] if t != B.HIZB] for v in by_verse}
    # A verse the pack has no boxes for gets its own.
    known = {(v[0], v[1]) for v in old['verses']}
    unknown = sorted(v for v in by_verse if v in words and v not in known)
    old['verses'] = sorted(old['verses'] + [
        [*v, 0, len(words[v]), [[by_verse[v][0][0], 0, 0, 0, 0]] * len(words[v])]
        for v in unknown], key=lambda v: (v[0], v[1]))
    moved = []
    sized = {(s, a): n for s, a, _, n, _ in old['verses']}
    # A small sign under the last row of its verse (the meem of an iqlab) can
    # be judged a letter of the row below: it goes back to its word.
    for v, segs in by_verse.items():
        for seg in [x for x in segs if len(segs) > 1 and all(
                q[2] - q[0] < 6 and q[3] - q[1] < 10 for p in x[2] for q in p[2])]:
            i = segs.index(seg)
            near = [q for q in segs[max(0, i - 1):i + 2] if q is not seg and q[0] == seg[0]]
            if not near:
                continue
            for p in seg[2]:
                for box in p[2]:
                    min((q for x in near for q in x[2]), key=lambda q: math.hypot(
                        max(q[2][0][0] - box[2], box[0] - q[2][0][2], 0) * 3,
                        max(q[2][0][1] - box[3], box[1] - q[2][0][3], 0)))[2].append(box)
            segs.remove(seg)
            moved.append(f'{v[0]}:{v[1]}')
    verses = [v for v in by_verse if len(words[v]) == sized.get(v)]


    def run(asked, kinds, reach=2.5):
        with multiprocessing.Pool() as pool:
            return dict(zip(verses, pool.map(words_of, [
                (by_verse[v], words[v], [widths[t] for t in words[v]],
                 [asked[t] for t in words[v]], [[k[t] for k in kinds] for t in words[v]],
                 [q[1:] for q in REVIEWED.get(riwaya, ()) if q[0] == '%d:%d' % v],
                 [i for q, i in SOUND.get(riwaya, ()) if q == '%d:%d' % v], reach) for v in verses],
                chunksize=20)))
    font, marks = font_contours(pack.read(data['font']), widths)

    kinds = [{t: ks[k] for t, ks in marks.items()} for k in range(2)]
    # Learnt first from the marks as they lie, none traded.
    found = run(font, kinds, -math.inf)
    for reach in (2.5, 2.5, 9):
        kinds = marks_asked(found, words, marks)
        asked = contours_asked(found, words, font)
        found = run(asked, kinds, reach)
    fit = [tuple(held(w[1])) == tuple(k[t] for k in kinds)
           for v, ws in found.items() for t, w in zip(words[v], ws or [])]
    met = Counter(t for v in found for t in words[v])
    rare = [q for q, t in zip(fit, (t for v, ws in found.items()
                                    for t, _ in zip(words[v], ws or []))) if met[t] < 3]
    print(riwaya, 'marks as asked', sum(fit), 'of', len(fit), 'words met once or twice', sum(rare), 'of', len(rare))
    odd = sorted(([round(len(w[1]) - asked[t], 1), f'{s}:{a}:{i}', t]
                  for (s, a), ws in found.items() if ws
                  for i, (w, t) in enumerate(zip(ws, words[s, a]), 1)
                  if abs(len(w[1]) - asked[t]) > 1.5), key=lambda q: -abs(q[0]))
    doubt = [f'{s}:{a}:{i}' for (s, a), ws in found.items()
             for i, w in enumerate(ws or [], 1) if w[2]]
    changes, failed = {}, []
    for s, a, exact, n, boxes in old['verses']:
        if (s, a) not in by_verse or any(b[0] not in pages for b in boxes):
            continue
        ws = found.get((s, a))
        if ws is None:
            failed.append(f'{s}:{a}')
            continue
        new = [[page, *union(boxes_of)] for page, boxes_of, _ in ws]
        diff = [[i, x, y] for i, (x, y) in enumerate(zip(boxes, new), 1) if x != y]
        if diff:
            changes[f'{s}:{a}'] = diff
            boxes[:] = new
    print(riwaya, 'stars not in the text', [f'{s}:{a}' for s, a in sorted(petals) if (s, a) not in starred])
    print(riwaya, 'stars not of 8 petals',
          {f'{s}:{a}': n for (s, a), n in sorted(petals.items()) if n != 8 and (s, a) in by_verse},
          'changed', sum(map(len, changes.values())),
          'verses', len(changes), 'not aligned', failed, 'without boxes in the pack', unknown, 'small signs moved', moved)
    flat = [(s, a, i, b) for s, a, _, _, bs in old['verses'] for i, b in enumerate(bs, 1)
            if b[0] in pages]
    tall = [(s, a, i, b[0], b[4] - b[2]) for s, a, i, b in flat if b[4] - b[2] > 430]
    print(riwaya, 'words', len(flat), 'over 430:', len(tall), tall[:40],
          'contours not as the text asks:', len(odd), odd[:12],
          'neighbours to look at:', len(doubt))
    for name, value in (('words', old), ('changes', changes), ('tall', tall), ('odd', odd), ('doubt', doubt)):
        (out / f'{name}-{riwaya}.json').write_text(
            json.dumps(value, ensure_ascii=False, separators=(',', ':')), encoding='utf-8')


if __name__ == '__main__':
    main(sys.argv[1:])
