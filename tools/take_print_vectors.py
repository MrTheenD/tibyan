"""Page drawings for a riwaya whose print is published as a PDF of outlines
(the Furati series: Hisham, Khalaf, al-Bazzi, Qunbul).

The PDF draws everything with filled outlines and no text. This tool takes
the text's outlines over as they are, every curve and number unchanged, and
writes each page in the structure that the other riwayat's pages have
(tools/trace_print_pages.py, page_svg):

1. sort: the frame, the margin and the surah banners are told from the text
   by their colours and places. Every shape inside the frame ends up in one
   of the classes that report() counts: none is dropped in silence.
2. markers: a verse marker is its two caps and its ring; the numeral is what
   lies in it. It is read by the shapes of the print's own page numbers and
   must be the number that counting gives. The markers with a red ring are
   verse ends the riwaya does not count; the small orange rosettes are ends it
   counts and the print's numbering does not.
3. place: one scale for every page. The app keeps 15 lines at one distance;
   the print spaces them closer or wider on pages with a surah's start. There
   each whole line is moved up or down to its place. Nothing in it moves.
4. check: the SVG is read back and every point compared with the PDF's.

No verse text comes out of this: the print has none.

Usage (pymupdf, numpy, opencv, skia-pathops):
  python3 tools/take_print_vectors.py hisham <pdf> <folder> 1,22,50,176,604
Output: <folder>/NNN.svg and NNN.json (lines, markers, banners, quarter
signs, margin notes, counts).
"""
import collections
import json
import statistics
import sys
from pathlib import Path

import cv2
import numpy as np
import pymupdf

BEFORE = 4                                   # PDF pages before page 1
FRAME = (18.5, 20.0, 411.0, 633.5)           # the text's frame on the PDF page
GRID = 44.44, 40.487                         # first line's middle, line pitch (pt)
FIRST, PITCH = 26.2, 35.75                   # the same in the app's page units
SCALE = PITCH / GRID[1]
LEFT = 212.7                                 # the frame's middle -> 172.5
INK = {(.14, .12, .12): 'text', (0, 0, 0): 'text', (1, 0, 0): 'red', (0, 0, 1): 'blue',
       (.59, 0, .71): 'purple', (0, .78, 0): 'green', (0, .46, 0): 'darkgreen',
       (.67, 0, 0): 'darkred'}
FILL = {'text': '#231f20', 'red': '#ff0000', 'blue': '#0000ff', 'purple': '#9600b5',
        'green': '#00c700', 'darkgreen': '#007500', 'darkred': '#ab0000'}
CAPS = {(.62, .5, .35), (.7, .61, .07), (1, .87, 0)}
RINGS = {(.48, .65, .48), (.48, .69, .52), (.94, .53, 0)}
TAKBIR = (.14, .12, .13)                     # al-Bazzi and Qunbul: a verse's number in a sign that says so
BANNERS = {(.98, .56, 0), (.37, .09, .64)}
ROSETTE, LABEL = (.9, .6, 0), (1, 1, .88)
OPENING = {1: (214.5, 311.5, 157), 2: (214.5, 311.5, 157)}   # the text's disc
TALL = {1: 10, 2: 10}                        # the numerals' size in its markers (9.7 elsewhere)
NAMES = {1: (177, 77, 250, 99), 2: (177, 77, 250, 99)}       # the surah's name above it


def subpaths(items):
    """The closed outlines of a drawing: [('M', p), ('L', p) or ('C', a, b, p) ...]."""
    out, cur, last = [], None, None
    for it in items:
        if it[0] in ('re', 'qu'):
            q = it[1].quad if it[0] == 're' else it[1]
            ps = [tuple(p) for p in (q.ul, q.ur, q.lr, q.ll)]
            if it[0] == 're' and it[2] < 0:      # a square opening goes the other way round
                ps.reverse()
            out.append([('M', ps[0])] + [('L', p) for p in ps[1:]])
            last = None
            continue
        p = [tuple(v) for v in it[1:]]
        if last is None or p[0] != last:
            cur = [('M', p[0])]
            out.append(cur)
        cur.append(('L', p[1]) if it[0] == 'l' else ('C', *p[1:4]))
        last = p[-1]
    return out


def box(c):
    xs, ys = zip(*(p for s in c for p in s[1:]))
    return min(xs), min(ys), max(xs), max(ys)


def mid(b):
    return (b[0] + b[2]) / 2, (b[1] + b[3]) / 2


def flat(c, steps=(.25, .5, .75, 1)):
    pts = []
    for s in c:
        if s[0] == 'C':
            p, (a, b, e) = pts[-1], s[1:]
            pts += [tuple((1 - t) ** 3 * p[i] + 3 * (1 - t) ** 2 * t * a[i] + 3 * (1 - t) * t * t * b[i]
                          + t ** 3 * e[i] for i in (0, 1)) for t in steps]
        else:
            pts.append(s[1])
    return np.array(pts)


def flat_line(c):
    """Whether an outline is one of the lines the print draws under words: a
    level oblong, no curve in it. (A madd is as flat, and is a mark.)"""
    b = box(c)
    return (b[3] - b[1] < 1.8 and b[2] - b[0] > 6 and all(s[0] != 'C' for s in c)
            and all(min(abs(p[1] - b[1]), abs(p[1] - b[3])) < .02 for p in flat(c)))


def ring_of(c, width):
    """A stroked circle as the two outlines of its line."""
    (x, y), b = mid(box(c)), box(c)
    r = (b[2] - b[0]) / 2
    if r < width / 2:                       # a dot: a line of no length with round ends
        q, k = width / 2, width / 2 * .5523
        return [[('M', (x + q, y)), ('C', (x + q, y + k), (x + k, y + q), (x, y + q)),
                 ('C', (x - k, y + q), (x - q, y + k), (x - q, y)),
                 ('C', (x - q, y - k), (x - k, y - q), (x, y - q)),
                 ('C', (x + k, y - q), (x + q, y - k), (x + q, y))]]
    return [[(s[0], *((x + (p[0] - x) * k, y + (p[1] - y) * k) for p in s[1:])) for s in c]
            for k in ((r + width / 2) / r, (r - width / 2) / r)]


def frame_of(c, width):
    """A stroked box with round corners as the two outlines of its line."""
    b, at = box(c), [p for s in c for p in s[-1:]]
    ins = [min(abs(p[k] - e) for p in at for e in (b[k], b[k + 2]) if abs(p[k] - e) > .5) for k in (0, 1)]

    def off(p, d):
        out = []
        for k in (0, 1):
            lo, hi = b[k] + ins[k], b[k + 2] - ins[k]
            out.append(lo + (p[k] - lo) * (1 + d / ins[k]) if p[k] < lo else
                       hi + (p[k] - hi) * (1 + d / ins[k]) if p[k] > hi else p[k])
        return tuple(out)
    return [[(s[0], *(off(p, d) for p in s[1:])) for s in c] for d in (width / 2, -width / 2)]


def bar_of(c, width):
    """A stroked straight line as the outline of its line."""
    (x0, y0), (x1, y1) = c[0][1], c[-1][-1]
    k = width / 2 / ((x1 - x0) ** 2 + (y1 - y0) ** 2) ** .5
    u, v = (y1 - y0) * k, (x0 - x1) * k
    return [[('M', (x0 + u, y0 + v)), ('L', (x1 + u, y1 + v)), ('L', (x1 - u, y1 - v)), ('L', (x0 - u, y0 - v))]]


def bare(ink, subs):
    """Whether nothing is drawn where the outlines [subs] are: white there
    is painted on the page itself."""
    for c in subs:
        q, b = flat(c).astype(np.float32), box(c)
        pts = [*q, q.mean(0)]
        for _, _, cs, _ in ink:
            near = [flat(e).astype(np.float32) for e in cs for w in [box(e)]
                    if w[0] < b[2] and b[0] < w[2] and w[1] < b[3] and b[1] < w[3]]
            if any(sum(cv2.pointPolygonTest(e, tuple(map(float, p)), False) >= 0 for e in near) % 2 for p in pts) \
                    or any(cv2.pointPolygonTest(q, tuple(map(float, p)), False) > 0 for e in near for p in e):
                return False
    return True

# ---------------------------------------------------------------- numerals


class Numerals:
    """The ten digits as the print's own page numbers draw them."""

    def __init__(self, doc):
        seen = collections.defaultdict(list)
        for n in range(3, 604, 4):
            ps = [s for x in doc[n + BEFORE - 1].get_drawings()
                  if INK.get(colour(x)) == 'text' and x['rect'].y0 > 633.5
                  and 190 < mid(x['rect'])[0] < 237 and x['rect'].width < 20
                  for s in [subpaths(x['items'])]]
            ps.sort(key=lambda p: min(box(c)[0] for c in p))
            if len(ps) == len(str(n)):
                for ch, p in zip(str(n), ps):
                    seen[ch].append(self.picture(p, 13.5))
        self.known = {k: np.mean(v, 0) for k, v in seen.items()}
        assert len(self.known) == 10

    @staticmethod
    def picture(cs, height):
        ps = [flat(c) for c in cs]
        a = np.concatenate(ps)
        m = (a.min(0) + a.max(0)) / 2
        im = np.zeros((56, 56), np.uint8)
        cv2.fillPoly(im, [np.round(((p - m) * 40 / height + 28) * 16).astype(np.int32) for p in ps],
                     255, cv2.LINE_AA, 4)
        return cv2.GaussianBlur(im.astype(np.float32) / 255, (0, 0), 1.5).ravel()

    def read(self, cs, height):
        """The number the outlines [cs] draw, and how much nearer its worst
        digit is to that one than to the next."""
        groups = []
        for b, c in sorted(((box(c), c) for c in cs), key=lambda t: t[0]):
            if groups and b[0] < groups[-1][0] - .25 * (b[2] - b[0]):
                groups[-1][1].append(c)
                groups[-1][0] = max(groups[-1][0], b[2])
            else:
                groups.append([b[2], [c]])
        text, sure = '', 99.0
        for _, g in groups:
            v = self.picture(g, height)
            far = sorted((float(((v - t) ** 2).sum()), k) for k, t in self.known.items())
            text += far[0][1]
            sure = min(sure, far[1][0] / max(far[0][0], 1e-6))
        return text, round(sure, 1)


def turn(c):
    """Which way round an outline goes."""
    p = flat(c)
    q = np.roll(p, -1, 0)
    return float((p[:, 0] * q[:, 1] - q[:, 0] * p[:, 1]).sum()) > 0


def back(c):
    """The same outline, the other way round."""
    ends = [s[-1] for s in c]
    out = [('M', ends[-1])]
    for k in range(len(c) - 1, 0, -1):
        s = c[k]
        out.append(('L', ends[k - 1]) if s[0] == 'L' else ('C', s[2], s[1], ends[k - 1]))
    return out


def cut(ink, subs, holes):
    """White painted over a letter is an opening in it: the page under it is
    not always white. The outlines [subs] go to [holes] of every letter under
    them (some letters are drawn twice); False, and nothing done, when one is
    not wholly in a letter."""
    found = []
    for c in subs:
        pts = flat(c).astype(np.float32)
        # Some are filled in the letter's colour first, by the same outline:
        # that patch is wholly under the white, and nothing of it is seen.
        whole = [e for e in ink if len(e[2]) == 1 and np.abs(np.subtract(box(e[2][0]), box(c))).max() < .1
                 and np.abs(flat(e[2][0])[:, None] - flat(c)[None]).max(2).min(1).max() < .3]
        rest = [e for e in ink if not any(e is w for w in whole)]
        if not any(all(cv2.pointPolygonTest(flat(q).astype(np.float32), tuple(map(float, v)), True) > -.3 for v in pts)
                   for e in rest for q in e[2]):
            return False
        b = box(c)                          # and what it only crosses, of letters over one another
        under = [e for e in rest if any(w[0] < b[2] and b[0] < w[2] and w[1] < b[3] and b[1] < w[3] for w in map(box, e[2]))
                 and any(cv2.pointPolygonTest(flat(q).astype(np.float32), tuple(map(float, v)), True) > .05
                         for q in e[2] for v in pts)]
        found.append((under, c, whole))
    for under, c, whole in found:
        for e in under:
            holes.setdefault(e[3], []).append(c)
        ink[:] = [q for q in ink if not any(q is w for w in whole)]
    return True


def opened(e, holes):
    """The letter [e] with its [holes]. Those that lie over one another are
    made one: twice open would be filled again."""
    tint, eo, subs, i = e
    big = max(subs, key=lambda c: (box(c)[2] - box(c)[0]) * (box(c)[3] - box(c)[1]))
    apart = all(a[2] < b[0] or b[2] < a[0] or a[3] < b[1] or b[3] < a[1]
                for k, a in enumerate(map(box, holes)) for b in map(box, holes[k + 1:]))
    held = all(any(all(cv2.pointPolygonTest(flat(q).astype(np.float32), tuple(map(float, v)), True) > -.3 for v in flat(c))
                   for q in subs) for c in holes)
    if apart and held and not eo:
        return tint, eo, subs + [c if turn(c) != turn(big) else back(c) for c in holes], i
    import pathops
    def shape(cs, rule):  # noqa: E306
        out = pathops.Path(fillType=rule)
        for c in cs:
            for s in c:
                {'M': out.moveTo, 'L': out.lineTo, 'C': out.cubicTo}[s[0]](*(v for q in s[1:] for v in q))
            out.close()
        return out
    whole = shape(subs, pathops.FillType.EVEN_ODD if eo else pathops.FillType.WINDING)
    for c in holes:
        whole = pathops.op(whole, shape([c], pathops.FillType.WINDING), pathops.PathOp.DIFFERENCE)
    whole.convertConicsToQuads()
    out = []
    for verb, ps in whole.segments:
        ps = [tuple(q) for q in ps]
        if verb == 'moveTo':
            out.append([('M', ps[0])])
        elif verb == 'lineTo':
            out[-1].append(('L', ps[0]))
        elif verb == 'curveTo':
            out[-1].append(('C', *ps))
        elif verb == 'qCurveTo':
            for k, a in enumerate(ps[:-1]):         # points on the curve between the others are left out
                p = out[-1][-1][-1]
                b = ps[-1] if k == len(ps) - 2 else tuple((a[m] + ps[k + 1][m]) / 2 for m in (0, 1))
                out[-1].append(('C', *(tuple(v[m] + (a[m] - v[m]) * 2 / 3 for m in (0, 1)) for v in (p, b)), b))
    return tint, whole.fillType == pathops.FillType.EVEN_ODD, out, i


def parted(c, markers):
    """A line under two words with a verse's end between them goes under the
    marker in the print. The app draws the markers first: the line is left out
    where the marker is, and is two."""
    b = box(c)
    if not flat_line(c):
        return [c]
    y, step = mid(b)[1], .05
    xs = np.arange(b[0], b[2] + step, step)
    under = np.zeros(len(xs), bool)
    for m in markers:
        if abs(y - m['y']) > 20:
            continue
        for _, _, subs, _ in m['caps'] + m['rings']:    # what is filled; between its rings the line shows
            shapes = [flat(c).astype(np.float32) for c in subs]
            under |= [sum(cv2.pointPolygonTest(v, (float(x), y), False) >= 0 for v in shapes) % 2 == 1 for x in xs]
    if not under.any():
        return [c]
    ends = [k for k in range(1, len(xs)) if under[k] != under[k - 1]]
    cuts = [b[0], *(float(xs[k]) for k in ends), b[2]]
    out = [(x0, b[1], x1, b[3]) for k, (x0, x1) in enumerate(zip(cuts, cuts[1:])) if bool(under[0]) == bool(k % 2)]
    return [[('M', (a[0], a[1])), ('L', (a[2], a[1])), ('L', (a[2], a[3])), ('L', (a[0], a[3]))]
                                   for a in out]


def colour(x):
    return tuple(round(v, 2) for v in x['fill'] or ())


def shade(f):
    """The name in FILL of a text's colour, or the colour itself ('#ff0508')
    where a page has the red or the blue a shade off; None for any other."""
    if f in INK or not f:
        return INK.get(f)
    near = min(INK, key=lambda k: max(abs(a - b) for a, b in zip(f, k)))
    off = max(abs(a - b) for a, b in zip(f, near))
    if INK[near] == 'text':
        return 'text' if off < .015 else None
    return '#' + ''.join(f'{round(v * 255):02x}' for v in f) if off < .13 else None

# ------------------------------------------------------------------- pages


def read_page(doc, n, numerals):
    """Every drawing of the page, in its class."""
    ink, caps, rings, reds, banners, rosettes, labels, margin = [], [], [], [], [], [], [], []
    counts, unknown, holes = collections.Counter(), [], {}
    signs = []
    for i, x in enumerate(doc[n + BEFORE - 1].get_drawings()):
        b, f = tuple(x['rect']), colour(x)
        (cx, cy), w, h = mid(b), b[2] - b[0], b[3] - b[1]
        inside = FRAME[0] < cx < FRAME[2] and FRAME[1] < cy < FRAME[3] and w < 385 and h < 100
        if inside and x['type'] == 'f' and f == TAKBIR and 26 < w < 27.5 and 34 < h < 35.2:
            signs.append(dict(box=b, ink=[(f, False, subpaths(x['items']), i)], holes={}))
            continue
        s = next((s for s in signs if s['ink'][0][3] < i <= s['ink'][0][3] + 5), None)
        if s and s['box'][0] - 1 < cx < s['box'][2] + 1 and s['box'][1] - 6 < cy < s['box'][3] + 6 and (
                f in (TAKBIR, (1, 1, 1)) or INK.get(f) == 'purple'):
            if f != (1, 1, 1):
                s['ink'].append((f, False, subpaths(x['items']), i))
            else:
                assert cut(s['ink'], subpaths(x['items']), s['holes']), (n, 'the word of a takbir on nothing', b)
            continue
        # The lines under several words can be one drawing, over many rows and
        # with one of the margin among them: each is taken by itself.
        if not inside and x['type'] == 'f' and shade(f) and n not in OPENING:
            subs = [c for c in subpaths(x['items']) for q in [box(c)]
                    if FRAME[0] < q[0] and q[2] < FRAME[2] and FRAME[1] < q[1] and q[3] < FRAME[3]
                    and flat_line(c)]
            if subs:
                ink.append((shade(f), False, subs, i))
                counts['lines of a drawing that goes outside the frame'] += len(subs)
                continue
        if f == LABEL and 80 < h < 98 or f == LABEL and 38 < h < 42:
            labels.append(b)
        if not inside:
            if cx > 428 and w < 80:
                margin.append(b)
            counts['outside the frame'] += 1
            continue
        if n in OPENING:
            x0, y0, r = OPENING[n]
            q = NAMES[n]
            if not ((cx - x0) ** 2 + (cy - y0) ** 2 < (r - 3) ** 2 and w < 250
                    or q[0] - 2 < cx < q[2] + 2 and q[1] - 2 < cy < q[3] + 2 and shade(f) == 'text'):
                counts['ornament of the opening page'] += 1
                continue
        subs = subpaths(x['items'])
        if x['type'] == 'fs' and f == ROSETTE or f == ROSETTE and w < 12:
            rosettes.append((b, subs, x['even_odd']))
        elif f in BANNERS and w > 300:
            banners.append(b)
        elif w > 10 and any(max(abs(a - b) for a, b in zip(f, q)) < .015 for q in CAPS if f):
            caps.append((b, f, subs, i))
        elif f in RINGS and 24 < w < 40:
            rings.append((b, f, subs, i))
        elif n in OPENING and x['type'] == 'f' and f == (0, 0, 1) and 28 < w < 40 and 20 < h < 30 and len(subs) == 2:
            rings.append((b, f, subs, i))
        elif f == (1, 0, 0) and 24 < w < 40 and 22 < h < 40 and len(subs) <= 2:
            reds.append((b, f, subs, i))
        elif x['type'] == 's' and 24 < w < 40 and 24 < h < 40:
            reds.append((b, (1, 0, 0), ring_of(subs[0], x['width']), i))
        elif x['type'] == 'f' and shade(f):
            ink.append((shade(f), x['even_odd'], subs, i))
        elif x['type'] == 's' and tuple(round(v, 2) for v in x['color']) in INK and w < 12:
            ink.append((INK[tuple(round(v, 2) for v in x['color'])], True, ring_of(subs[0], x['width']), i))
        elif x['type'] == 's' and len(subs) == 1 and tuple(round(v, 2) for v in x['color']) in INK and (
                w > 150 and h < 45 and len(subs[0]) == 9 or len(subs[0]) == 2 and w < 35 and h < 35):
            # The box round a basmala, and the line that parts its corner.
            line = (frame_of if len(subs[0]) == 9 else bar_of)(subs[0], x['width'])
            ink.append((INK[tuple(round(v, 2) for v in x['color'])], True, line, i))
            counts['lines of the box round a basmala'] += 1
        elif x['type'] == 'f' and f == (1, 1, 1) and cut(ink, subs, holes):
            counts['white on a letter, now a hole in it'] += len(subs)
        elif x['type'] == 'f' and f == (1, 1, 1) and bare(ink, subs):
            counts['white on the page'] += 1
        elif x['type'] == 'fs' and max(w, h) < .2 and shade(f):
            counts['a speck of no size'] += 1
        else:
            unknown.append((i, x['type'], f, [round(v, 1) for v in b]))
    ink = [opened(e, holes[e[3]]) if e[3] in holes else e for e in ink]
    # Markers: two caps one over the other, what rings them, the numeral in them.
    markers = []
    for b, f, subs, i in sorted(caps, key=lambda c: c[0][1]):
        x, y = mid(b)
        twice = next((m for m in markers for q, *_ in m['caps'] if np.abs(np.subtract(q, b)).max() < .1), None)
        if twice:                           # drawn again over itself
            twice['rings'].append((b, f, subs, i))
            continue
        m = next((m for m in markers if len(m['caps']) == 1 and abs(mid(m['caps'][0][0])[0] - x) < 5
                  and 12 < y - mid(m['caps'][0][0])[1] < 30), None)
        if m:
            m['caps'].append((b, f, subs, i))
            m['x'], m['y'] = (x + mid(m['caps'][0][0])[0]) / 2, (y + mid(m['caps'][0][0])[1]) / 2
        else:
            markers.append(dict(caps=[(b, f, subs, i)], rings=[], digits=[], uncounted=False))
    loose = [m for m in markers if len(m['caps']) != 2]
    assert not loose, (n, 'half a marker', loose[0]['caps'][0][0])
    for s in signs:                         # its ring's middle is the line's
        q = box(s['ink'][0][2][0])
        assert 23 < q[2] - q[0] < 25 and len(s['ink']) == 4 and s['holes'], (n, 'a takbir sign of another make', q)
        parts = [opened(e, s['holes'][e[3]]) if e[3] in s['holes'] else e for e in s['ink']]
        markers.append(dict(caps=[], rings=[(box([a for c in e[2] for a in c]), e[0], e[2], e[3]) for e in parts],
                            digits=[], uncounted=False, takbir=True, x=mid(q)[0], y=mid(q)[1]))
    for kind, group in (('ring', rings), ('red', reds)):
        for b, f, subs, i in group:
            x, y = mid(b)
            m = min(markers, key=lambda m: abs(m['x'] - x) + abs(m['y'] - y), default=None)
            if m is None or abs(m['x'] - x) + abs(m['y'] - y) > 6:
                assert kind == 'red', (n, 'a ring round nothing', b)
                ink.append(('red', False, subs, i))   # a letter of that size
                continue
            m['rings'].append((b, f, subs, i))
            m['uncounted'] |= kind == 'red'
    kept = []
    for tint, eo, subs, i in ink:
        b = box([s for c in subs for s in c])
        m = next((m for m in markers for q, *_ in m['caps']
                  if q[0] - 2.5 < b[0] and b[2] < q[2] + 2.5 and q[1] - 2.5 < b[1] and b[3] < q[3] + 2.5
                  and b[2] - b[0] > (1 if tint == 'text' else 99)), None)
        if m:                               # the line round a cap and what is drawn in it
            m['rings'].append((b, {'text': (.137, .122, .125)}.get(tint) or (1, 0, 0), subs, i))
            continue
        rest = []
        for c in subs:
            x, y = mid(box(c))
            m = next((m for m in markers if abs(m['x'] - x) < 11.5 and abs(m['y'] - y) < 7), None)
            if m and tint == 'text':
                m['digits'].append((eo, c))
            else:
                rest.append(c)
        if rest:
            kept.append((tint, eo, rest))
    for m in markers:
        m['number'], m['sure'] = numerals.read([c for _, c in m['digits']], TALL.get(n, 9.7)) \
            if m['digits'] else ('', 0)
    kept = [(tint, eo, [q for c in subs for q in parted(c, markers)]) for tint, eo, subs in kept]
    # Banners: their numerals give the surah and its verses; the app draws its own.
    heads, text = [], []
    for tint, eo, subs in kept:
        b = box([s for c in subs for s in c])
        k = next((k for k, q in enumerate(banners) if q[1] - 1 < mid(b)[1] < q[3] + 1), None)
        (text if k is None else heads).append((k, tint, eo, subs) if k is not None else (tint, eo, subs))
    named = []
    for k, q in enumerate(banners):
        cs = [c for j, _, _, subs in heads if j == k for c in subs if box(c)[3] - box(c)[1] < 20]
        named.append(dict(box=q, surah=numerals.read([c for c in cs if box(c)[0] > 325], 14.3)[0],
                          verses=numerals.read([c for c in cs if box(c)[2] < 100], 14.3)[0]))
    counts.update({'text drawings': len(text), 'text shapes': sum(len(s) for _, _, s in text),
                   'markers': len(markers), 'banners': len(banners), 'rosettes': len(rosettes)})
    return dict(page=n, ink=text, markers=markers, banners=named, rosettes=rosettes, labels=labels,
                margin=margin, counts=counts, unknown=unknown)


def rows_of(page):
    """The middle of each of the page's lines (pt), top to bottom: the
    markers' and banners' own places, and the lines of most ink."""
    n, high, z = page['page'], int(633 * 4), 4
    im = np.zeros((high, 420 * z), np.uint8)
    for _, _, subs in page['ink']:
        if all(box(c)[2] - box(c)[0] > 150 for c in subs):
            continue                    # the box round a basmala: its sides are no rows
        ps = [np.round(flat(c) * z).astype(np.int32) for c in subs]
        cv2.fillPoly(im, ps, 1)
    ink = np.convolve(im.sum(1).astype(float), np.ones(9) / 9, 'same')
    fixed = [m['y'] for m in page['markers']] + [mid(b['box'])[1] for b in page['banners']]
    rows = []
    for y in sorted(fixed):
        if not rows or y - rows[-1][-1] > 15:
            rows.append([y])
        else:
            rows[-1].append(y)
    rows = [statistics.median(r) for r in rows]
    free = ink.copy()
    base = {}
    for r in rows:                      # how far under its middle a line has most ink
        a = int((r - 8) * z)
        base[r] = (a + int(free[a:int((r + 14) * z)].argmax())) / z - r
    below = statistics.median(v for r, v in base.items()
                              if all(abs(r - mid(b['box'])[1]) > 5 for b in page['banners']))
    top, bottom = (28, 628) if n not in OPENING else (185, 440)
    for r in rows:
        free[max(0, int((r + below - 24) * z)):int((r + below + 24) * z)] = 0
    while True:
        y = int(free[top * z:bottom * z].argmax()) + top * z
        if free[y] < 25 * z or len(rows) > 15:
            break
        rows.append(y / z - below)
        free[max(0, y - 24 * z):y + 24 * z] = 0
    return sorted(rows), below


def lines_of(page, rows):
    """The line of each shape, whole shapes with their holes: the letters by
    the nearest line, a mark by the letters nearest it."""
    shapes = []
    for k, (tint, eo, subs) in enumerate(page['ink']):
        bs = [box(c) for c in subs]
        # (Of two with one and the same box, the first holds the other.)
        outer = [min((j for j, q in enumerate(bs) if j != i and q[0] <= b[0] and q[1] <= b[1]
                      and q[2] >= b[2] and q[3] >= b[3] and (q != b or j < i)
                      and cv2.pointPolygonTest(flat(subs[j]).astype(np.float32), subs[i][0][1], False) >= 0),
                     key=lambda j: bs[j][2] - bs[j][0], default=i) for i, b in enumerate(bs)]
        for i, b in enumerate(bs):
            shapes.append([k, i, b, outer[i]])
    # Letters first. Then the marks, the surest first: each goes with the line
    # that the shape nearest it is on (a pause sign stands on the vowel over
    # its letter, and lies nearer to the line above it than its own letter).
    line, doubt, free = {}, [], []
    lined, tint_of = page.setdefault('lined', []), [t for t, _, _ in page['ink']]
    lined.clear()
    on = collections.defaultdict(list)
    for k, i, b, o in shapes:
        if o != i:
            continue
        y = mid(b)[1]
        if flat_line(page['ink'][k][2][i]):                    # a line under words is theirs, not the next row's
            line[k, i] = max((j for j in range(len(rows)) if rows[j] < y - 2), default=0)
            lined.append([line[k, i], round(y - rows[line[k, i]], 1), tint_of[k]])
            continue
        near = sorted(range(len(rows)), key=lambda j: abs(rows[j] - y))[:2]
        gap = [abs(rows[j] - y) for j in near]
        if len(near) == 1 or gap[1] - gap[0] > 14 or b[3] - b[1] > 12 and gap[1] - gap[0] > 4:
            line[k, i] = near[0]
            on[near[0]].append(b)
        else:
            free.append((k, i, b, near))

    def far(b, q):
        return max(q[0] - b[2], b[0] - q[2], 0) * 1.5 + max(q[1] - b[3], b[1] - q[3], 0)
    reach = [[min((far(b, q) for q in on[j]), default=99) for j in near] for _, _, b, near in free]
    left = set(range(len(free)))
    while left:
        g = min(left, key=lambda g: min(reach[g]))
        k, i, b, near = free[g]
        w = reach[g].index(min(reach[g]))
        line[k, i] = near[w]
        left.discard(g)
        if abs(reach[g][0] - reach[g][1]) < 1.5:
            doubt.append([round(v, 1) for v in b])
        for h in left:
            if near[w] in free[h][3]:
                e = free[h][3].index(near[w])
                reach[h][e] = min(reach[h][e], far(free[h][2], b))
    up = {(k, i): o for k, i, _, o in shapes}
    for k, i, b, o in shapes:
        at = i
        while (k, at) not in line:
            at = up[k, at]
        line[k, i] = line[k, at]
    return line, doubt


def path(cs):
    return ' '.join(' '.join(s[0] + ' ' + ' '.join(f'{p[0]:.3f} {p[1]:.3f}' for p in s[1:]) for s in c) + ' Z'
                    for c in cs)


def write(page, still=False):
    """The page's SVG, and what is known of it. [still]: every line where the
    print has it, for check()."""
    n = page['page']
    rows, below = rows_of(page)
    line, doubt = lines_of(page, rows)
    opening = n in OPENING
    if not opening:
        assert len(rows) == 15, (n, 'lines', [round(r, 1) for r in rows])

    def move(j):                        # the line's own place on the app's page
        y = 15.0 if opening else -8.0 if still else FIRST + j * PITCH - rows[j] * SCALE
        return f'matrix({SCALE:.6f} 0 0 {SCALE:.6f} {172.5 - LEFT * SCALE:.4f} {y:.4f})'
    out = ['<?xml version="1.0" encoding="UTF-8"?>\n<svg xmlns="http://www.w3.org/2000/svg" version="1.1" '
           'viewBox="0 0 345 550" xml:space="preserve"><g id="ayah_markers" class="ayah_markers">']
    near = lambda y: min(range(len(rows)), key=lambda j: abs(rows[j] - y))  # noqa: E731
    page['markers'].sort(key=lambda m: (near(m['y']), -m['x']))

    def el(cs, fill, eo):
        return f'<path d="{path(cs)}" fill="{fill}"' + (' fill-rule="evenodd"' if eo else '') + ' />'

    def rgb(f):
        return '#' + ''.join(f'{round(v * 255):02x}' for v in f)
    for m in page['markers']:
        j = near(m['y'])
        out.append(f'<g class="ayah-mark" transform="{move(j)}"><g class="ayah-mark-ornament">'
                   + ''.join(el(s, rgb(f), len(s) == 2 and not m.get('takbir'))
                             for _, f, s, _ in sorted(m['rings'] + m['caps'], key=lambda q: q[3])) + '</g><g>'
                   + ''.join(el([c for e, c in m['digits'] if e == eo], '#231f20', eo)
                             for eo in (False, True) if any(e == eo for e, _ in m['digits'])) + '</g></g>')
    for b, s, eo in page['rosettes']:       # a verse end, though without a number
        x, y = mid(b)
        j = near(y + 12) if not opening else 0
        out.append(f'<g class="other-count" transform="{move(j)}">' + el(s, '#e69900" stroke="#ff0000" stroke-width="0.15" stroke-miterlimit="10', eo) + '</g>')
    out.append('</g><g id="content">')
    for j in range(len(rows)):
        parts = []
        for k, (tint, eo, subs) in enumerate(page['ink']):
            cs = [c for i, c in enumerate(subs) if line[k, i] == j]
            if cs:
                parts.append(el(cs, FILL.get(tint, tint), eo))
        out.append(f'<g transform="{move(j)}">' + ''.join(parts) + '</g>')
    out.append('</g></svg>')
    info = dict(page=n, rows=[round(r, 2) for r in rows],
                moved=[round((FIRST + j * PITCH) - (FIRST + (r - GRID[0]) * SCALE), 2) for j, r in enumerate(rows)]
                if not opening else [],
                markers=[dict(number=m['number'], sure=m['sure'], line=near(m['y']), uncounted=m['uncounted'],
                              **({'takbir': True} if m.get('takbir') else {}),
                              x=round(172.5 + (m['x'] - LEFT) * SCALE, 2),
                              y=round(m['y'] * SCALE + 15 if opening else FIRST + near(m['y']) * PITCH, 2))
                         for m in page['markers']],
                banners=[dict(line=near(mid(b['box'])[1]), surah=b['surah'], verses=b['verses'])
                         for b in page['banners']],
                rosettes=[near(mid(b)[1] + 12) for b, *_ in page['rosettes']],
                labels=[[near(mid(b)[1]), 'sajda' if b[3] - b[1] < 50 else 'quarter'] for b in page['labels']],
                margin=len(page['margin']), tints=dict(collections.Counter(t for t, _, _ in page['ink'])),
                lined=page['lined'], counts=dict(page['counts']), unknown=page['unknown'], doubtful_lines=doubt)
    return ''.join(out), info


def check(doc, page):
    """The page drawn again from its outlines, against the PDF's own picture of
    it: every pixel inside the frame, at the size of a phone's screen. The
    banners are left out, and of the opening pages all but the disc."""
    n, z = page['page'], 3.0
    a, b, c, d = FRAME

    def picture(p, m):
        q = p.get_pixmap(matrix=m, clip=None, alpha=False)
        return np.frombuffer(q.samples, np.uint8).reshape(q.height, q.width, -1)[..., :3].astype(np.int16)
    was = picture(doc[n + BEFORE - 1], pymupdf.Matrix(z, z))
    # The still page back on the PDF's own points.
    e, f = 172.5 - LEFT * SCALE, 15.0 if n in OPENING else -8.0
    pg = pymupdf.open().new_page(width=doc[n + BEFORE - 1].rect.width, height=doc[n + BEFORE - 1].rect.height)
    svg = pymupdf.open(stream=write(page, still=True)[0].encode(), filetype='svg')
    whole = pymupdf.open('pdf', svg.convert_to_pdf())
    s = 1 / SCALE
    pg.show_pdf_page(pymupdf.Rect(-e * s, -f * s, (345 - e) * s, (550 - f) * s), whole, 0)
    now = picture(pg, pymupdf.Matrix(z, z))
    off = np.abs(was - now).max(2)
    keep = np.zeros(off.shape, bool)
    keep[int((b + 1.7) * z):int((d - 2.2) * z), int((a + 1.8) * z):int((c - 3.7) * z)] = True   # its line left out
    if n in OPENING:
        yy, xx = np.mgrid[:off.shape[0], :off.shape[1]] / z
        x, y, r = OPENING[n]
        keep &= (xx - x) ** 2 + (yy - y) ** 2 < (r - 5) ** 2
    for q in page['banners']:
        keep[int((q['box'][1] - 1) * z):int((q['box'][3] + 1) * z)] = False
    off[~keep] = 0
    big = (off > 128).astype(np.uint8)
    count, _, stats, _ = cv2.connectedComponentsWithStats(big, connectivity=8)
    spots = [[round(v / z, 1) for v in st[:4]] + [int(st[4])] for st in stats[1:] if st[4] > 3]
    return dict(pixels=int(keep.sum()), ink=int((keep & (was.min(2) < 128)).sum()), largest=int(off.max()),
                over_half=int(big.sum()), spots=spots[:20])


def main(argv):
    riwaya, pdf, folder, pages = argv
    doc, folder = pymupdf.open(pdf), Path(folder)
    folder.mkdir(parents=True, exist_ok=True)
    numerals = Numerals(doc)
    failed = []
    for n in map(int, pages.split(',')):
        try:
            page = read_page(doc, n, numerals)
            svg, info = write(page)
            info['check'] = check(doc, page)
        except Exception as e:              # the other pages are still made
            print(json.dumps(dict(page=n, error=repr(e))), flush=True)
            failed.append(n)
            continue
        (folder / f'{n:03d}.svg').write_text(svg)
        (folder / f'{n:03d}.json').write_text(json.dumps(info))
        print(json.dumps(info, ensure_ascii=False))
    return 1 if failed else 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
