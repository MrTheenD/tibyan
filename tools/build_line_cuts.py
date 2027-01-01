"""Where to cut each page into its 15 lines, so the app can spread the
lines over the screen height without clipping any mark.

New edition (quran-ws SVG): for each gap between two lines, the row that
crosses the fewest contours. Contours that still cross it are recorded
with their exact outline and the line they belong to, so the app can give
each one to its own line (a straight cut would clip them).

Old edition (quran.com PNG): the row with the least ink in each gap.

The page artwork is never modified; this only records geometry.
Called by build_content_db.py.
"""
import io
import json
import sys
import zipfile
from pathlib import Path

from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
import build_word_boxes as B  # noqa: E402
import xml.etree.ElementTree as ET  # noqa: E402

ROOT = Path(__file__).resolve().parent
IMAGES = ROOT / '.cache' / 'images_1024.zip'
FIRST, PITCH, LINES = 26.2, 35.75, 15          # new edition line grid
FIXES = ROOT / 'riwaya_line_fixes.json'
OLD_TOP, OLD_PITCH = 8, 1594 / 15              # old edition line grid (px)


def _segments(d):
    """Subpaths of a path: [[start], segment...], each segment its points
    after the current one ([end] for a line, [control, end] for a quadratic,
    [control, control, end] for a cubic). S and T are written out with their
    implied first control point."""
    toks = B.TOKENS.findall(d)
    i, cmd = 0, None
    x = y = sx = sy = 0.0
    out, cur = [], []

    def num():
        nonlocal i
        i += 1
        return float(toks[i - 1])

    while i < len(toks):
        if toks[i].isalpha():
            cmd = toks[i]
            i += 1
            if cmd in 'Zz':
                x, y = sx, sy
                continue
        rel, c = cmd.islower(), cmd.upper()
        if c == 'M':
            dx, dy = num(), num()
            x, y = (x + dx, y + dy) if rel else (dx, dy)
            if cur:
                out.append(cur)
            cur, sx, sy = [[(x, y)]], x, y
            cmd = 'l' if rel else 'L'
            continue
        if c == 'L':
            dx, dy = num(), num()
            nx, ny = (x + dx, y + dy) if rel else (dx, dy)
            pts = [(nx, ny)]
        elif c == 'H':
            dx = num()
            pts = [(x + dx if rel else dx, y)]
        elif c == 'V':
            dy = num()
            pts = [(x, y + dy if rel else dy)]
        elif c in 'CQST':
            pts = []
            for _ in range(3 if c == 'C' else 1 if c == 'T' else 2):
                dx, dy = num(), num()
                pts.append((x + dx, y + dy) if rel else (dx, dy))
            if c in 'ST':
                # The first control point is the previous curve's last one
                # reflected about the current point (or the current point).
                prev = cur[-1] if cur else []
                kind = {'S': 4, 'T': 3}[c]
                if len(prev) == kind - 1 and len(cur) > 1:
                    px, py = prev[-2]
                    pts.insert(0, (2 * x - px, 2 * y - py))
                else:
                    pts.insert(0, (x, y))
        else:
            raise ValueError(f'unsupported path command {cmd}')
        cur.append(pts)
        x, y = pts[-1]
    if cur:
        out.append(cur)
    return out


def _outline(m, contour):
    """One contour as path data in page units, its curves kept as curves.

    The outline must hold all of the mark's ink: the app cuts it out of the
    neighbouring line's band. A polygon through the curves' control points
    does not (a curve can bulge past it, by up to 1.8 units on page 298),
    and the ink outside it was drawn again with the neighbouring line."""
    def p(pt):
        x, y = B.apply(m, pt)
        return f'{x:.2f} {y:.2f}'
    parts = ['M ' + p(contour[0][0])]
    for seg in contour[1:]:
        op = 'L' if len(seg) == 1 else 'Q' if len(seg) == 2 else 'C'
        parts.append(op + ' ' + ' '.join(p(q) for q in seg))
    return ' '.join(parts) + ' Z'


def _outlines(svg, group, skip_class=None):
    """The outline of each contour of the paths in the element with id
    [group], in document order: the order of [B.read_page] and
    [marker_items]."""
    out = []

    def walk(el, m, inside):
        m = B.compose(m, B.parse_transform(el.get('transform')))
        inside = inside or el.get('id') == group
        if (el.tag == B.SVG_NS + 'path' and inside
                and (skip_class is None or el.get('class') != skip_class)):
            out.extend(_outline(m, c) for c in _segments(el.get('d')))
        for child in el:
            walk(child, m, inside)
    walk(ET.fromstring(svg), (1, 0, 0, 1, 0, 0), False)
    return out


def marker_items(svg):
    """(bbox, points) of the verse-end marker contours, a group apart from
    the page text; cuts must not split them either."""
    out = []

    def walk(el, m, inside):
        m = B.compose(m, B.parse_transform(el.get('transform')))
        inside = inside or el.get('id') == 'ayah_markers'
        if el.tag == B.SVG_NS + 'path' and inside:
            for c in B.contours(el.get('d')):
                pts = [B.apply(m, p) for p in c]
                xs, ys = [p[0] for p in pts], [p[1] for p in pts]
                out.append(((min(xs), min(ys), max(xs), max(ys)), pts))
        for child in el:
            walk(child, m, inside)
    walk(ET.fromstring(svg), (1, 0, 0, 1, 0, 0), False)
    return out


def svg_page_cuts(svg, first=FIRST, pitch=PITCH):
    """(cuts[14], overflow[(line, path_d)]) of one SVG page whose 15 lines
    are centred at first + j * pitch."""
    items, _ = B.read_page(svg)
    items = items + marker_items(svg)
    outlines = (_outlines(svg, 'content', skip_class='ayahPolygon')
                + _outlines(svg, 'ayah_markers'))
    assert len(outlines) == len(items), (len(outlines), len(items))
    cuts, overflow = [], []
    for j in range(LINES - 1):
        lo, hi = first + j * pitch + 6, first + (j + 1) * pitch - 6
        best, y = None, lo
        while y <= hi:
            n = sum(1 for b, _ in items if b[1] < y < b[3])
            if best is None or n < best[0]:
                best = (n, y)
            y += 0.25
        cut = best[1]
        cuts.append(cut)
        for (b, _), outline in zip(items, outlines):
            if b[1] < cut < b[3]:
                cy = (b[1] + b[3]) / 2
                line = min(range(LINES), key=lambda k: abs(first + k * pitch - cy))
                overflow.append((line, outline))
    return cuts, overflow


def _rows(bodies, first, pitch):
    """The height of each of the page's 15 rows, from its [bodies] (boxes of
    glyph bodies).

    Every page has the same 15 rows; only how far each is off the grid
    differs. So no row is looked for: each starts on the grid and moves to
    the middle of the bodies nearest it, until none changes row. A row of
    few bodies (a short last line, a surah's header, long joined words)
    counts like any other, and one with none stays between its
    neighbours."""
    ys = sorted((b[1] + b[3]) / 2 for b in bodies)
    rows = [first + k * pitch for k in range(LINES)]
    for _ in range(20):
        groups = [[] for _ in range(LINES)]
        for y in ys:
            groups[min(range(LINES), key=lambda k: abs(rows[k] - y))].append(y)
        # A body or two alone may be a stray (a tall mark, a rosette).
        off = {k: g[len(g) // 2] - first - k * pitch
               for k, g in enumerate(groups) if len(g) >= 3}
        off = {k: v for k, v in off.items() if abs(v) < pitch * 0.45}
        moved = []
        for k in range(LINES):
            above = [i for i in off if i <= k]
            below = [i for i in off if i >= k]
            if above and below:
                i, j = max(above), min(below)
                t = (k - i) / (j - i) if j > i else 0
                d = off[i] + (off[j] - off[i]) * t
            else:
                d = off[max(above)] if above else off[min(below)] if below else 0
            moved.append(first + k * pitch + d)
        if moved == rows:
            break
        rows = moved
    return rows


def line_fixes(riwaya, page):
    """{item: line} of the marks [_item_lines] cannot place on a page of
    [riwaya] (tools/riwaya_line_fixes.json)."""
    global _fixes
    if _fixes is None:
        _fixes = json.loads(FIXES.read_text()) if FIXES.exists() else {}
    return {int(i): line for i, line in _fixes.get(riwaya, {}).get(str(page), {}).items()}


_fixes = None


def _inside(x, y, points):
    """Whether (x, y) lies in the closed outline [points]."""
    inside = False
    x0, y0 = points[-1]
    for x1, y1 in points:
        if (y1 > y) != (y0 > y) and x < (x0 - x1) * (y - y1) / (y0 - y1) + x1:
            inside = not inside
        x0, y0 = x1, y1
    return inside


def _holders(items):
    """For each item, the item it lies in (the hole of a damma or a waw in
    its letter, the digits in a verse marker), or None."""
    order = sorted(range(len(items)), key=lambda i: items[i][0][0])
    out = [None] * len(items)
    wide = []
    for i in order:
        x0, y0, x1, y1 = items[i][0]
        wide = [j for j in wide if items[j][0][2] > x0]
        around = [j for j in wide
                  if items[j][0][1] <= y0 and y1 <= items[j][0][3] and x1 <= items[j][0][2]
                  and items[i][1] and items[j][1] and _inside(*items[i][1][0], items[j][1])]
        if around:
            out[i] = min(around, key=lambda j: items[j][0][2] - items[j][0][0])
        wide.append(i)
    return out


def _border(height, width):
    """How far down from a row to the next one ink of a [height] stops
    belonging to it. Half way, but a pause sign (and the dots in it) stands
    higher over its word than any vowel, and a letter's dots hang lower."""
    if height < 2:
        return 0.37
    if height < 3.3:
        return 0.53
    if 6 < height < 9:
        return 0.4
    return 0.5


def _item_lines(items, first, pitch, fixes=None, border=_border):
    """The line (0..14) each item belongs to, from how far it is between two
    rows ([_rows], [_border]): what hangs from a row ends about where what
    stands over the next one begins. This tells every letter, and all marks
    but some hundred of a riwaya's 604 pages, where marks of two rows meet;
    [fixes] ({item: line}, [line_fixes]) names those. A hole goes with what
    it is in."""
    rows = _rows([b for b, _ in items if b[3] - b[1] > 4], first, pitch)
    lines = []
    for b, _ in items:
        y = (b[1] + b[3]) / 2
        k = max(0, min(LINES - 2, sum(1 for r in rows if r <= y) - 1))
        upper = y < rows[k] + (rows[k + 1] - rows[k]) * border(b[3] - b[1], b[2] - b[0])
        lines.append(k if upper else k + 1)
    for i, line in (fixes or {}).items():
        lines[i] = line
    holders = _holders(items)
    for i, j in enumerate(holders):
        while j is not None:
            lines[i] = lines[j]
            j = holders[j]
    return lines


def svg_page_cuts_by_line(svg, first=FIRST, pitch=PITCH, fixes=None):
    """(cuts[14], overflow[(line, path_d)]) like [svg_page_cuts], but every
    contour is first given its own line ([_item_lines]), and the overflow
    holds every contour on the wrong side of a cut as well as those that
    cross one. [svg_page_cuts] only recorded crossing contours, so a mark
    lying wholly past its cut (common in the riwaya artwork, where cuts sit
    close to the next line) was drawn with the neighbouring line.

    Each cut is the row, between the two grid lines, that leaves the fewest
    contours crossing it or on its wrong side (ties: nearest the middle)."""
    items, _ = B.read_page(svg)
    items = items + marker_items(svg)
    outlines = (_outlines(svg, 'content', skip_class='ayahPolygon')
                + _outlines(svg, 'ayah_markers'))
    assert len(outlines) == len(items), (len(outlines), len(items))
    lines = _item_lines(items, first, pitch, fixes)

    def misplaced(b, line, j, y):
        """True when the item must be in the overflow for cut j at y."""
        if b[1] < y < b[3]:
            return True
        above = b[3] <= y
        return above != (line <= j)

    cuts, overflow, taken = [], [], set()
    for j in range(LINES - 1):
        lo, hi = first + j * pitch + 4, first + (j + 1) * pitch - 4
        mid = (lo + hi) / 2
        near = [(i, b, lines[i]) for i, (b, _) in enumerate(items)
                if b[3] > lo - pitch and b[1] < hi + pitch]
        best, y = None, lo
        while y <= hi:
            n = sum(1 for _, b, line in near if misplaced(b, line, j, y))
            key = (n, abs(y - mid))
            if best is None or key < best[0]:
                best = (key, y)
            y += 0.25
        cut = best[1]
        cuts.append(cut)
        for i, b, line in near:
            if i not in taken and misplaced(b, line, j, cut):
                taken.add(i)
    for i in sorted(taken):
        overflow.append((lines[i], outlines[i]))
    return cuts, overflow


def new_edition():
    """Yields (page, cuts[14], overflow[(line, path_d)])."""
    with zipfile.ZipFile(B.SVG_ZIP) as z:
        for page in range(3, 605):
            svg = z.read(f'svg/{page:03d}.svg').decode()
            cuts, overflow = svg_page_cuts_by_line(svg, fixes=line_fixes('madina1441', page))
            yield page, cuts, overflow


def old_edition():
    """Yields (page, cuts[14], overflow[(line, (x0, y0, x1, y1))]) in image
    pixels. Every piece of ink outside its own line's band
    (image_lines.old_lines) is given to that line."""
    import image_lines as I
    import shamarly_image as S
    with zipfile.ZipFile(IMAGES) as z:
        for page in range(3, 605):
            image = Image.open(io.BytesIO(z.read(f'width_1024/page{page:03d}.png')))
            alpha = image.convert('RGBA').getchannel('A')
            w, h = alpha.size
            px = alpha.load()
            cuts = []
            for j in range(LINES - 1):
                mid = OLD_TOP + (j + 1) * OLD_PITCH
                rows = range(int(mid - 30), int(mid + 30))
                ink = {y: sum(1 for x in range(0, w, 2) if px[x, y] > 60) for y in rows}
                low = min(ink.values())
                best = [y for y in rows if ink[y] == low]
                cuts.append(best[len(best) // 2])
            yield page, cuts, old_overflow(I, S, page, image, cuts)


def old_overflow(I, S, page, image, cuts):
    """The overflow of a 1405 page (see [old_edition])."""
    ink = I.np.asarray(image.convert('RGBA').getchannel('A')) > 60
    labels, boxes, _ = S.label(ink)
    labels, boxes = I.free_of_frame(labels, boxes)
    lines = I.old_lines(boxes, OLD_TOP, OLD_PITCH, line_fixes('madina1405', page))
    edges = [0, *(int(y) for y in cuts), ink.shape[0]]
    return [(line, tuple(r)) for line, *r in I.overflow(labels, boxes, lines, edges)]
