"""Page drawings for a riwaya whose print is published only as pictures.

KFGQPC publishes al-Susi's Madina mushaf as a PDF whose pages are lossless
pictures (288 dpi, 25 or so flat colours, edges in quarter steps), with no
vectors in it. This tool turns each page into the SVG that the other
riwaya editions have (quran-ws/quran-svg), so build_riwaya_packs.py and
the app treat al-Susi's pages like theirs:

1. read: the text's ink is told from the frame, the surah banners and the
   verse markers by colour; every pixel's ink is known in quarters.
2. trace: the shortest outline that covers every pixel as much as the
   source does (to within its quarter steps) is found at 4 x 4 the
   resolution and fitted with curves by potrace 1.16. No letter shape is
   taken from anywhere but the page itself.
3. check: each page is drawn again from its SVG by MuPDF at twice the
   source's resolution and compared with the source, pixel by pixel and
   shape by shape: no shape lost, added or joined.
4. pack: verse numbers are counted from the printed markers and surah
   banners and checked against the printed digits; the outline of each
   verse is made from the markers and the gaps between the lines. The
   markers' ornament is the one quran-ws draws in the other riwayat.

Nothing is typed, completed or taken from another riwaya's page.

Usage (numpy, scipy, opencv, pymupdf, pillow; potrace on PATH or $POTRACE):
  python3 tools/trace_print_pages.py trace sousi 1 604
  python3 tools/trace_print_pages.py pack sousi
Work:   tools/.cache/riwayat/<riwaya>-trace/
Output: tools/.cache/riwayat/<riwaya>-kfqc-svg.zip and -json.zip
"""
import collections
import json
import os
import re
import shutil
import subprocess
import sys
import zipfile
from pathlib import Path

import cv2
import numpy as np
import pymupdf
from scipy import ndimage as ndi

import build_line_cuts as L
import build_riwaya_packs as packs
import build_word_boxes as B
import riwayat as R

# before: PDF pages before page 1;
# left: the picture column that is x = 0 of the page (odd, even);
# discs: centre of the text disc of pages 1 and 2;
# seen: verses whose printed number was read by eye (its digits touch);
# markers: a page and box of a marker clear of letters (usual and larger size).
PRINTS = {
    'sousi': dict(before=3, left=(166.0, 347.0),
                  discs={1: (556, 1160), 2: (976, 1160)}, seen={(2, 277)},
                  markers={False: (297, (920, 638, 971, 710)),
                           True: (62, (686, 315, 740, 390))}),
}
TOP = 270.0   # the picture row that is y = 0 of the page
PX = 3.0      # picture pixels per page unit
K = 4         # sub-pixels per pixel, each way
POTRACE = os.environ.get('POTRACE') or shutil.which('potrace')
S8 = np.ones((3, 3))
_docs = {}
P = {}        # the print being worked on


def page_picture(n):
    path = R.RCACHE / P['pdf']
    if path not in _docs:
        _docs[path] = pymupdf.open(path)
    doc = _docs[path]
    pm = pymupdf.Pixmap(doc, doc[n + P['before'] - 1].get_images(full=True)[0][0])
    return np.frombuffer(pm.samples, np.uint8).reshape(pm.height, pm.width, pm.n)[..., :3].copy()

# ------------------------------------------------------------------- read


WHITE = (231, 183, 132, 78)    # ink on the paper
PLATE = (191, 152, 110, 69)    # on the plate of a marker or a banner
DISC = (216, 171, 123, 72)     # on the patterned disc of pages 1 and 2
BANNER = (171, 136, 101, 67)   # on the banner of pages 1 and 2


def quarters(lum, steps):
    """How much of each pixel is ink: 0, 1/4, 1/2, 3/4 or 1."""
    return np.select([lum > s for s in steps], [0, .25, .5, .75], 1.).astype(np.float32)


def page_frame(a):
    """Inner box of the page's frame: the largest white area not outside it."""
    label, _ = ndi.label((a == 255).all(2))
    size = np.bincount(label.ravel())
    size[0] = size[label[0, 0]] = 0
    y, x = ndi.find_objects(label)[size.argmax() - 1]
    return x.start, y.start, x.stop, y.stop


def read_page(n):
    """The ink of one page: dict(text, digits, name) as coverage pictures,
    with its markers [dict(cx, cy, digits=[box])], banners [box] and notes
    on anything out of the ordinary."""
    a = page_picture(n)
    lum = a.astype(int).min(2)
    if n in P['discs']:
        return read_opening(n, a, lum)
    colour = a.astype(int).max(2) - lum          # ink greys differ by 3 at most
    x0, y0, x1, y1 = page_frame(a)
    inside = np.zeros(lum.shape, bool)
    inside[y0:y1, x0:x1] = True
    label, _ = ndi.label(ndi.binary_dilation((colour > 5) & inside, iterations=2), S8)
    boxes = [(o[1].start, o[0].start, o[1].stop, o[0].stop) for o in ndi.find_objects(label)]
    page = dict(text=np.where(inside, quarters(lum, WHITE), 0), markers=[], notes=[],
                banners=[b for b in boxes if b[2] - b[0] > 900])
    page['digits'] = np.zeros_like(page['text'])
    page['name'] = np.zeros_like(page['text'])
    for bx0, by0, bx1, by1 in page['banners']:
        clear_banner(page, (bx0, by0, bx1, by1))
        read_name(page, a, lum, (bx0, by0, bx1, by1), (211, 214, 220), PLATE)
    for b in boxes:
        if any(c[0] <= b[0] and c[1] <= b[1] and c[2] >= b[2] and c[3] >= b[3]
               for c in page['banners']):
            continue
        if 46 <= b[2] - b[0] <= 56 and 64 <= b[3] - b[1] <= 77:
            read_marker(page, lum, b)
        else:
            page['notes'].append(['odd ornament', b])
    return page


def clear_banner(page, box):
    """Takes a banner out of the text: all the ink joined to it, and none of
    the marks and letter tails that only come near its edge."""
    x0, y0, x1, y1 = box
    text = page['text'][y0 - 40:y1 + 40, x0 - 40:x1 + 40]
    label, k = ndi.label(text > 0, S8)
    own = np.zeros(k + 1, bool)
    own[label[40:40 + y1 - y0, 40:40 + x1 - x0]] = True
    own[0] = False
    gone = own[label]
    text[gone] = 0
    gone[34:-34, 34:-34] = False
    if gone.any():
        page['notes'].append(['letter against banner', box, int(gone.sum())])


def read_opening(n, a, lum):
    cx, cy = P['discs'][n]
    yy, xx = np.mgrid[:lum.shape[0], :lum.shape[1]]
    r = np.hypot(yy - cy, xx - cx)
    disc = r < 347
    page = dict(text=np.where(disc, quarters(lum, DISC), 0), markers=[], notes=[],
                banners=[(cx - 250, 600, cx + 250, 710)])
    page['digits'] = np.zeros_like(page['text'])
    page['name'] = np.zeros_like(page['text'])
    plain = np.where((lum >= 221) | ~disc, 255, lum)
    pink = (a == (255, 203, 186)).all(2) & disc   # the tips of the markers
    label, k = ndi.label(ndi.binary_dilation(pink, np.ones((61, 15))))
    for i in range(1, k + 1):
        y, x = np.where(pink & (label == i))
        x0 = int(round((x.min() + x.max() + 1) / 2 - 25.5))
        y0 = int(round((y.min() + y.max() + 1) / 2 - 35.5))
        read_marker(page, plain, (x0, y0, x0 + 51, y0 + 71))
    if (page['text'][(r > 345) & disc] > 0).any():
        page['notes'].append(['ink at the edge of the disc'])
    read_name(page, a, lum, page['banners'][0], (189, 194, 203), BANNER)
    return page


def read_name(page, a, lum, box, fill, steps):
    """The surah's name: the ink lying wholly on the banner's plate."""
    x0, y0, x1, y1 = box
    label, _ = ndi.label((a[y0:y1, x0:x1] == fill).all(2))
    size = np.bincount(label.ravel())
    size[0] = 0
    plate = ndi.binary_erosion(ndi.binary_fill_holes(label == size.argmax()), iterations=2)
    ink = quarters(lum[y0:y1, x0:x1], steps)
    label, _ = ndi.label(ink > 0, S8)
    name = page['name'][y0:y1, x0:x1]
    for i, o in enumerate(ndi.find_objects(label), 1):
        z = label[o] == i
        if plate[o][z].all():
            name[o][z] = ink[o][z]


_shapes = {}


def silhouette(lum, box, pad):
    """All that a marker's outline encloses, in [box] grown by [pad]."""
    x0, y0, x1, y1 = box
    paper, k = ndi.label(lum[y0 - pad:y1 + pad, x0 - pad:x1 + pad] >= 250)
    outside = np.zeros(k + 1, bool)
    for edge in (paper[0], paper[-1], paper[:, 0], paper[:, -1]):
        outside[edge] = True
    outside[0] = False
    label, _ = ndi.label(~outside[paper], S8)
    return label == label[label.shape[0] // 2, label.shape[1] // 2]


def marker_shape(big):
    """The marker's silhouette, from one that stands clear of any letter.
    The print has two sizes (the larger on pages 53 to 91)."""
    if big not in _shapes:
        n, box = P['markers'][big]
        _shapes[big] = silhouette(page_picture(n).astype(int).min(2), box, 3)
    return _shapes[big]


def read_marker(page, lum, box):
    """Takes a verse marker out of the text and reads the ink of its number."""
    shape = marker_shape(box[2] - box[0] >= 54 or box[3] - box[1] >= 74)
    h, w = shape.shape
    x0, y0 = box[0] - 9, box[1] - 9
    crop = lum[y0:y0 + h + 12, x0:x0 + w + 12]
    own = np.zeros(crop.shape, bool)
    s = silhouette(lum, box, 3)[:h + 6, :w + 6]
    own[6:6 + s.shape[0], 6:6 + s.shape[1]] = s
    best = None
    for dy in range(13):
        for dx in range(13):
            here = own[dy:dy + h, dx:dx + w]
            miss = (shape & ~here).sum() * 3 + (here & ~shape).sum()
            if best is None or miss < best[0]:
                best = (int(miss), dy, dx)
    miss, dy, dx = best
    mask = np.zeros(crop.shape, bool)
    mask[dy:dy + h, dx:dx + w] = shape
    mask = ndi.binary_dilation(mask, S8)
    text = page['text'][y0:y0 + crop.shape[0], x0:x0 + crop.shape[1]]
    text[mask] = 0
    near = float(text[ndi.binary_dilation(mask, S8) & ~mask].sum())
    if miss > 200 or near:
        page['notes'].append(['letter against marker', box, miss, near])
    ys, xs = np.where(shape)
    cy = y0 + dy + (ys.min() + ys.max() + 1) / 2
    cx = x0 + dx + (xs.min() + xs.max() + 1) / 2
    ty, tx = int(cy) - 24, int(cx) - 24
    ink = quarters(lum[ty:ty + 48, tx:tx + 48], PLATE)
    label, _ = ndi.label(ink > 0, S8)
    digits = []
    for i, (y, x) in enumerate(ndi.find_objects(label), 1):
        z = label == i
        if (abs((y.start + y.stop) / 2 - 24) <= 9 and x.start > 2 and x.stop < 46 and y.start > 4
                and y.stop < 44 and ink[z].sum() > 4 and y.stop - y.start < 30 and x.stop - x.start < 20):
            page['digits'][ty:ty + 48, tx:tx + 48][z] = ink[z]
            digits.append((x.start + tx, y.start + ty, x.stop + tx, y.stop + ty))
    if not 1 <= len(digits) <= 3:
        page['notes'].append(['number not read', box, len(digits)])
    page['markers'].append(dict(cx=float(cx), cy=float(cy), digits=sorted(digits)))

# ------------------------------------------------------------------ trace


def blur(u, s):
    return cv2.GaussianBlur(u, (0, 0), s, borderType=cv2.BORDER_REPLICATE)


def distance(bits):
    b = bits.astype(np.uint8)
    return np.clip(cv2.distanceTransform(b, cv2.DIST_L2, 5)
                   - cv2.distanceTransform(1 - b, cv2.DIST_L2, 5), -6, 6).astype(np.float32)


def shortest_outline(cover, steps=48, smooth=1.8, slack=.14):
    """The shape, K x K per pixel, with the shortest outline that still
    covers every pixel as much as [cover] says, to within [slack] (the
    source knows it to a quarter). Returned with 2 pixels around it."""
    p = np.pad(cover, 2).astype(np.float32)
    h, w = p.shape
    u = blur(cv2.resize(p, (w * K, h * K), interpolation=cv2.INTER_CUBIC), K * .35)
    f = distance(u > .5) + (u - .5)
    for i in range(steps):
        f = blur(f, smooth)
        off = p - cv2.resize(np.clip(f + .5, 0, 1), (w, h), interpolation=cv2.INTER_AREA)
        off = np.sign(off) * np.maximum(abs(off) - slack, 0)
        f += 5 * blur(np.repeat(np.repeat(off, K, 0), K, 1), 1.6)
        if i % 8 == 7 and i < steps - 1:
            f = distance(f > 0) + np.clip(f, -.5, .5)
    return f > 0


def shape_bits(cover):
    """[shortest_outline]; where that broke a stroke the source shows
    whole, that stroke again with less smoothing until it is whole. Also
    the strokes that stay apart (shapes that only meet at a corner)."""
    bits = shortest_outline(cover)
    p = np.pad(cover, 2)
    h, w = p.shape
    source, _ = ndi.label(p >= .5, S8)

    def pieces(b, z):
        label, _ = ndi.label(b, S8)
        v = label.reshape(z.shape[0], K, z.shape[1], K).transpose(0, 2, 1, 3)[z]
        return len(np.unique(v[v > 0]))

    cells = ndi.label(bits, S8)[0].reshape(h, K, w, K).transpose(0, 2, 1, 3).reshape(h, w, K * K)
    apart = []
    for i, o in enumerate(ndi.find_objects(source), 1):
        v = cells[o][source[o] == i]
        if len(np.unique(v[v > 0])) < 2:
            continue
        y0, y1 = max(o[0].start - 3, 0), min(o[0].stop + 3, h)
        x0, x1 = max(o[1].start - 3, 0), min(o[1].stop + 3, w)
        z = source[y0:y1, x0:x1] == i
        near = ndi.binary_dilation(z, S8) & ~((source[y0:y1, x0:x1] > 0) & ~z)
        c = np.where(near, p[y0:y1, x0:x1], 0).astype(np.float32)
        for how in ((40, 1.4, .08), (30, 1., .04), .48, .42, .35, .3):
            if isinstance(how, tuple):
                b = shortest_outline(c, *how)[2 * K:-2 * K, 2 * K:-2 * K]
            else:
                b = blur(cv2.resize(c, (c.shape[1] * K, c.shape[0] * K),
                                    interpolation=cv2.INTER_CUBIC), 1.2) > how
            if pieces(b, z) == 1:
                break
        else:
            apart.append((x0 - 2, y0 - 2))
            continue
        m = np.repeat(np.repeat(near, K, 0), K, 1)
        bits[y0 * K:y1 * K, x0 * K:x1 * K][m] = b[m]
    return bits, apart


def left(n):
    """The picture column that is x = 0 of page [n]."""
    return P['discs'][n][0] - 172.5 * PX if n in P['discs'] else P['left'][1 - n % 2]


def matrix(m):
    return 'matrix(%s)' % ' '.join(('%.6f' % v).rstrip('0').rstrip('.') for v in m)


def outline(cover, x0, y0, n):
    """dict(d, m): path data of a coverage crop at (x0, y0) and the
    transform that takes it to page units; and the shapes left apart."""
    bits, apart = shape_bits(cover)
    pbm = b'P4\n%d %d\n' % bits.shape[::-1] + np.packbits(bits, axis=1).tobytes()
    svg = subprocess.run([POTRACE, '-b', 'svg', '-a', '1.1', '-O', '0.4', '-t', '0', '-u', '4',
                          '-o', '-', '-'], input=pbm, stdout=subprocess.PIPE, check=True).stdout.decode()
    ty, sx = re.search(r'translate\(0(?:\.0+)?,([\d.]+)\) scale\(([\d.]+),-\2\)', svg).groups()
    d = ' '.join(re.sub(r'\s+', ' ', x) for x in re.findall(r'<path d="([^"]*)"', svg))
    a = float(sx) / (PX * K)
    m = matrix((a, 0, 0, -a, (x0 - 2 - left(n)) / PX, (float(ty) / K - 2 + y0 - TOP) / PX))
    return dict(d=d, m=m), [(int(x + x0), int(y + y0)) for x, y in apart]


def trace_page(n):
    page = read_page(n)
    cover = page['text'] + page['name']
    ys, xs = np.where(cover > 0)
    x0, x1, y0, y1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
    content, apart = outline(cover[y0:y1, x0:x1], int(x0), int(y0), n)
    out = dict(page=n, content=content, markers=[], notes=page['notes'], apart=apart,
               banners=[[(b[0] - left(n)) / PX, (b[1] - TOP) / PX,
                         (b[2] - left(n)) / PX, (b[3] - TOP) / PX] for b in page['banners']])
    for m in page['markers']:
        xs0, ys0, xs1, ys1 = zip(*m['digits'])
        x0, y0, x1, y1 = min(xs0) - 1, min(ys0) - 1, max(xs1) + 1, max(ys1) + 1
        digits, _ = outline(page['digits'][y0:y1, x0:x1], x0, y0, n)
        crops = [(page['digits'][b[1]:b[3], b[0]:b[2]] * 4).astype(int).tolist() for b in m['digits']]
        out['markers'].append(dict(cx=(m['cx'] - left(n)) / PX, cy=(m['cy'] - TOP) / PX,
                                   digits=digits, crops=crops))
    out['check'], out['shapes'] = compare(n, out, cover + page['digits'])
    return out


def compare(n, out, source):
    """Draws the traced page with MuPDF at twice the source's resolution
    and compares it with the source, pixel by pixel and shape by shape."""
    h, w = source.shape
    paths = [out['content']] + [m['digits'] for m in out['markers']]
    svg = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" '
           f'viewBox="{-left(n) / PX} {-TOP / PX} {w / PX} {h / PX}">'
           + ''.join(f'<g transform="{p["m"]}"><path fill="#000000" d="{p["d"]}"/></g>' for p in paths)
           + '</svg>')
    pg = pymupdf.open(stream=svg.encode(), filetype='svg')[0]
    z = 2 * w / pg.rect.width
    pm = pg.get_pixmap(matrix=pymupdf.Matrix(z, z), alpha=False)
    drawn = 1 - np.frombuffer(pm.samples, np.uint8).reshape(
        pm.height, pm.width, -1)[:2 * h, :2 * w, 0] / 255.0
    off = np.abs(drawn.reshape(h, 2, w, 2).mean((1, 3)) - source)
    ls, ns = ndi.label(source >= .5, S8)
    ld, nd = ndi.label(drawn >= .5, S8)
    cells = ld.reshape(h, 2, w, 2).transpose(0, 2, 1, 3)
    pairs = {(int(s), int(d)) for s, row in zip(ls[ls > 0], cells[ls > 0].reshape(-1, 4))
             for d in row if d}
    of_source = collections.Counter(s for s, _ in pairs)
    of_drawn = collections.Counter(d for _, d in pairs)
    where_s, where_d = ndi.find_objects(ls), ndi.find_objects(ld)

    def box(o, q):
        return [int(v / q) for v in (o[1].start, o[0].start, o[1].stop, o[0].stop)]

    shapes = dict(
        lost=[box(where_s[i - 1], 1) for i in range(1, ns + 1) if i not in of_source],
        added=[box(where_d[i - 1], 2) for i in range(1, nd + 1) if i not in of_drawn],
        joined=[box(where_d[i - 1], 2) for i, k in of_drawn.items() if k > 1],
        split=[box(where_s[i - 1], 1) for i, k in of_source.items() if k > 1])
    check = dict(shapes=ns, max_off=round(float(off.max()), 3), over_half=int((off > .5).sum()),
                 ink=int((source > 0).sum()), **{k: len(v) for k, v in shapes.items()})
    return check, shapes


def work_dir(riwaya):
    d = R.RCACHE / f'{riwaya}-trace'
    d.mkdir(parents=True, exist_ok=True)
    return d


def trace(riwaya, first, last):
    for n in range(first, last + 1):
        path = work_dir(riwaya) / f'{n:03d}.json'
        if path.exists():
            continue
        out = trace_page(n)
        path.with_suffix('.tmp').write_text(json.dumps(out))
        path.with_suffix('.tmp').rename(path)
        print(n, out['check'], out['notes'], flush=True)


# ------------------------------------------------------------------- pack


# The verse marker's ornament as quran-ws draws it in the other riwayat
# (centred on its place), read from their pages: never drawn anew.
def ornament():
    with zipfile.ZipFile(R.RCACHE / 'douri-kfqc-svg.zip') as z:
        svg = z.read('svg/297.svg').decode()
    m = re.search(r'<g class="ayah-mark-ornament" transform="translate\([^)]*\) '
                  r'scale\(0\.009 -0\.009\) (matrix\([^)]*\))">(<path .*?/>)</g>', svg, re.S)
    return m.group(1), m.group(2)


def page_svg(page, orn, verses=()):
    """One page in the structure of the quran-ws pages. [verses] are
    (surah, ayah, outline, marker x, marker y), in the order of the markers
    for those that end here."""
    out = ["<?xml version='1.0' encoding='UTF-8'?>\n<svg xmlns=\"http://www.w3.org/2000/svg\" "
           'version="1.1" viewBox="0 0 345 550" xml:space="preserve">']
    for s, a, d, *_ in verses:
        if d[0] != 'M':               # pages 1 and 2: bare points in the json
            d = 'M ' + ' L '.join(q.replace(',', ' ') for q in d.split()) + ' Z'
        out.append(f'<path class="ayahPolygon" fill-opacity="0" number="{s:03d}{a:03d}" '
                   f'ayah="{a}" surah="{s}" d="{d}" />')
    out.append('<g id="ayah_markers" class="ayah_markers">')
    for m in page['markers']:
        # 0.012 = the 0.009 of the quran-ws pages x their page scale of 4/3.
        out.append(f'<g class="ayah-mark"><g class="ayah-mark-ornament" transform="translate('
                   f'{m["cx"]:.3f} {m["cy"]:.3f}) scale(0.012 0.012) {orn[0]}">{orn[1]}</g>'
                   f'<g transform="{m["digits"]["m"]}"><path d="{m["digits"]["d"]}" fill="#231f20" /></g></g>')
    out.append(f'</g><g id="content"><g transform="{page["content"]["m"]}">'
               f'<path d="{page["content"]["d"]}" fill="#231f20" /></g></g></svg>')
    return ''.join(out)


def text_rows(svg):
    """Centres of the rows of text on a page off the 15-line grid (1, 2)."""
    items, _ = B.read_page(svg)
    ys = sorted((b[1] + b[3]) / 2 for b, _ in items if b[3] - b[1] > 7)
    rows = [[ys[0]]]
    for y in ys[1:]:
        rows[-1].append(y) if y - rows[-1][-1] < 6 else rows.append([y])
    return [r[len(r) // 2] for r in rows if len(r) > 2]


def row_cuts(svg, centres):
    """Between each two rows, the height that crosses the fewest shapes."""
    items, _ = B.read_page(svg)
    cuts = []
    for a, b in zip(centres, centres[1:]):
        mid = (a + b) / 2
        ys = [mid + k * .25 for k in range(-24, 25)]
        cuts.append(min(ys, key=lambda y: (sum(1 for q, _ in items if q[1] < y < q[3]), abs(y - mid))))
    return cuts


def ring(parts):
    """One outline round boxes (x0, y0, x1, y1) in rows one under another."""
    x0, y0, x1, y1 = parts[0]
    below = ring(parts[1:]) if len(parts) > 1 else []
    return [(x1, y0), (x1, y1), *below, (x0, y1), (x0, y0)]


def pack(riwaya, last=604):
    """Verse numbers and outlines from the markers and banners, and the
    two zips. Returns the verses by page for the checks."""
    pages = [json.loads((work_dir(riwaya) / f'{n:03d}.json').read_text()) for n in range(1, last + 1)]
    orn = ornament()
    bare = {p['page']: page_svg(p, orn) for p in pages}

    class Pages:                      # what measure_grid reads a zip as
        read = staticmethod(lambda name: bare[name].encode())
    first, pitch = packs.measure_grid(Pages, list(bare))
    surah = ayah = 0
    counts, starts, by_page, numbers = {}, {}, {}, []
    basmala_next = False              # a banner closed the page before
    for p in pages:
        n, svg = p['page'], bare[p['page']]
        opening = n in P['discs']
        if opening:
            centres = text_rows(svg)[1:]          # after the surah's name
            cuts = row_cuts(svg, centres)
            head = {0}                            # the basmala
            new = {0: True}
        else:
            centres = [first + j * pitch for j in range(15)]
            cuts = row_cuts(svg, centres)
            head, new = {0} if basmala_next else set(), {}
            basmala_next = False

            def line_of(y):
                return min(range(15), key=lambda j: abs(centres[j] - y))
            for b in p['banners']:
                j = line_of((b[1] + b[3]) / 2)
                head.add(j)
                new[j] = True
        top, bottom = (centres[0] - 20, centres[-1] + 20) if opening else (0.0, 547.5)
        edges = [top, *cuts, bottom]

        def row(y):
            return min(range(len(centres)), key=lambda j: abs(centres[j] - y))
        rows = {}
        for m in p['markers']:
            rows.setdefault(row(m['cy']), []).append(m)
        width = 345.0
        if opening:
            items, _ = B.read_page(svg)
            extent = {}
            for q, _ in items + L.marker_items(svg):
                j = row((q[1] + q[3]) / 2)
                if edges[0] < (q[1] + q[3]) / 2 < edges[-1]:
                    a, b = extent.get(j, (999, 0))
                    extent[j] = (min(a, q[0] - 1), max(b, q[2] + 1))
        ink, _ = B.read_page(svg)
        verses, parts, at = [], [], {}
        for j in range(len(centres)):
            if j in new:
                assert not parts, (n, 'a verse is open at a surah banner')
                surah, ayah = surah + 1, 0
                starts[surah] = n
                if not opening and surah != 9:
                    head.add(j + 1)               # the basmala's line
                    basmala_next = j == 14
            if j in head:
                continue
            a, b = extent[j] if opening else (0.0, width)
            for m in sorted(rows.pop(j, []), key=lambda m: -m['cx']):
                # Between the marker (8.4 each side) and the next verse's
                # first letter, however close they stand.
                edge = m['cx'] - 8.4
                near = max((q[2] for q, _ in ink if edges[j] < (q[1] + q[3]) / 2 < edges[j + 1]
                            and (q[0] + q[2]) / 2 < m['cx']), default=0)
                cut = max((near + edge) / 2, edge - 2)
                parts.append((max(cut, a), edges[j], b, edges[j + 1]))
                ayah += 1
                counts[surah] = ayah
                numbers.append((n, surah, ayah, m))
                verses.append((surah, ayah, parts, m['cx'], m['cy']))
                at[(surah, ayah)] = True
                parts, b = [], cut
            if any(edges[j] < (q[1] + q[3]) / 2 < edges[j + 1] and (q[0] + q[2]) / 2 < b
                   and q[3] - q[1] > 4 for q, _ in ink):   # letters after the last marker
                parts.append((a, edges[j], b, edges[j + 1]))
        assert not rows, (n, 'markers on a surah line', rows)
        if parts:
            verses.append((surah, ayah + 1, parts, None, None))
        by_page[n] = [(s, a, outline_text(q, opening), x, y) for s, a, q, x, y in verses]
    return pages, orn, by_page, counts, starts, numbers


def outline_text(parts, opening):
    if opening:                       # as quran-ws writes pages 1 and 2
        return ' '.join(f'{x:.1f},{y:.1f}' for x, y in ring(parts))
    return ' '.join(f'M {x1:.2f} {y0:.2f} L {x0:.2f} {y0:.2f} L {x0:.2f} {y1:.2f} L {x1:.2f} {y1:.2f} Z'
                    for x0, y0, x1, y1 in parts)


def check_numbers(numbers):
    """Every printed number against its place in the count: each digit must
    look like others that are counted as the same digit. Returns the markers
    whose digit has another digit's look, or whose digits touch: these are
    looked at by eye (PRINTS, seen)."""
    size = (24, 16)

    def cell(c):
        a = np.array(c, np.float32) / 4
        ys, xs = np.where(a > .4)
        a = a[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
        z = np.zeros(size, np.float32)
        h, w = min(a.shape[0], size[0]), min(a.shape[1], size[1])
        y, x = (size[0] - h) // 2, (size[1] - w) // 2
        z[y:y + h, x:x + w] = a[:h, :w]
        return ndi.gaussian_filter(z, .8).ravel()
    bad, cells, names, where = [], [], [], []
    for n, s, a, m in numbers:
        if len(str(a)) != len(m['crops']):
            bad.append((n, s, a, f'{len(m["crops"])} digits printed'))
            continue
        for d, c in zip(str(a), m['crops']):
            cells.append(cell(c))
            names.append(d)
            where.append((n, s, a))
    cells, names = np.array(cells), np.array(names)
    sq = (cells ** 2).sum(1)
    for i in range(0, len(cells), 1000):
        far = sq[i:i + 1000, None] + sq[None] - 2 * cells[i:i + 1000] @ cells.T
        far[np.arange(len(far)), np.arange(i, i + len(far))] = np.inf
        for k, near in enumerate(np.argpartition(far, 5, 1)[:, :5], i):
            look = collections.Counter(names[near]).most_common(1)[0][0]
            if look != names[k]:
                bad.append((*where[k], f'{names[k]} looks like {look}'))
    return bad


def write(riwaya):
    pages, orn, by_page, counts, starts, numbers = pack(riwaya)
    name = R.RIWAYAT[riwaya][0]
    wrong = check_numbers(numbers)
    print(f'{riwaya}: {len(pages)} pages, {len(numbers)} markers, {sum(counts.values())} verses in '
          f'{len(counts)} surahs; numbers that do not read as counted: {wrong}')
    assert len(counts) == 114 and all(w[1:3] in P['seen'] for w in wrong)
    stamp = dict(date_time=(1980, 1, 1, 0, 0, 0))
    with zipfile.ZipFile(R.RCACHE / f'{name}-kfqc-svg.zip', 'w', zipfile.ZIP_DEFLATED) as z:
        for p in pages:
            z.writestr(zipfile.ZipInfo(f'svg/{p["page"]:03d}.svg', **stamp),
                       page_svg(p, orn, by_page[p['page']]), zipfile.ZIP_DEFLATED)
    with zipfile.ZipFile(R.RCACHE / f'{name}-kfqc-json.zip', 'w', zipfile.ZIP_DEFLATED) as z:
        for n, verses in by_page.items():
            rows = [dict(surahNumber=s, ayahNumber=a, x=x and round(x, 2), y=y and round(y, 2), polygon=d)
                    for s, a, d, x, y in verses]
            z.writestr(zipfile.ZipInfo(f'{n:03d}.json', **stamp), json.dumps(rows), zipfile.ZIP_DEFLATED)
        z.writestr(zipfile.ZipInfo('surah.json', **stamp), json.dumps(
            [dict(number=s, ayahCount=counts[s], pageNumber=starts[s]) for s in counts]), zipfile.ZIP_DEFLATED)
    report(pages)


def report(pages):
    total = collections.Counter()
    for p in pages:
        total.update({k: v for k, v in p['check'].items() if k != 'max_off'})
    print('all pages against the source:', dict(total),
          'largest pixel difference', max(p['check']['max_off'] for p in pages))
    for p in pages:
        c = p['check']
        if c['lost'] or c['added'] or c['joined'] or c['max_off'] > .65 or p['notes']:
            print(p['page'], c, {k: v for k, v in p['shapes'].items() if v}, p['notes'])


def main(argv):
    command, riwaya = argv[:2]
    P.update(PRINTS[riwaya], pdf=R.PRINT_PDF[riwaya])
    if command == 'trace':
        trace(riwaya, int(argv[2]), int(argv[3]))
    elif command == 'pack':
        write(riwaya)
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
