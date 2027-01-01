"""Pixel check of the riwaya line bands against rsvg-convert.

The reader draws a riwaya page in 15 bands ([pageLineClips] in
mushaf_page.dart): each band is the page clipped to its line's region (cuts
and overflow from riwaya.json), and in the spread-out layout each band is
moved on its own. Every contour must be drawn whole, once, with its line.

  prepare: writes, for the pages asked, NNN.svg and geometry.json (cuts and
           overflow measured as build_riwaya_packs.py does, or read from a
           built pack with --pack) for test/tools/render_riwaya_bands_test.dart
  compare: renders the references with rsvg-convert and compares
           - spread 0: the whole page as rsvg draws it
           - spread S: each line's contours (their exact outlines, in black)
             moved down by line * S, as rsvg draws them; a contour's line is
             always the one build_line_cuts._item_lines gives it (the letter
             a mark sits on), so packs measured the old way (--old) show
             their misplaced marks here
           and writes side-by-side crops of the worst areas.

Usage:
  python3 tools/compare_riwaya_bands.py prepare <riwaya> <pages> <dir> [--old] [--pack zip]
  RENDER_RIWAYA_BANDS=1 BANDS_IN=<dir> BANDS_OUT=<dir>/app BANDS_SPREAD=0,12 \
      flutter test test/tools/render_riwaya_bands_test.dart
  python3 tools/compare_riwaya_bands.py compare <riwaya> <dir> [--old]
"""
import io
import json
import lzma
import re
import subprocess
import sys
import zipfile
from pathlib import Path

from PIL import Image, ImageChops, ImageFilter

import build_line_cuts as L
import build_riwaya_packs as P
import build_word_boxes as B
import riwayat as R

SCALE = 3


def _page_svgs(riwaya):
    z = zipfile.ZipFile(R.RCACHE / f'{R.RIWAYAT[riwaya][0]}-kfqc-svg.zip')
    names = R.qws_svg_names(riwaya)
    return z, names, P.measure_grid(z, names)


def _view_box(svg):
    vb = re.search(r'viewBox="([^"]+)"', svg).group(1).split()
    return [float(v) for v in vb]


def _lines_of(svg, grid, old, fixes=None):
    """(outline, line) of every contour, as the pack gives them a line."""
    items, _ = B.read_page(svg)
    items = items + L.marker_items(svg)
    outlines = (L._outlines(svg, 'content', skip_class='ayahPolygon')
                + L._outlines(svg, 'ayah_markers'))
    if old:
        # What the old packs did: the band a contour lies in, or for a
        # crossing contour the nearest grid line.
        cuts, _ = L.svg_page_cuts(svg, *grid)
        lines = []
        for b, _ in items:
            if any(b[1] < c < b[3] for c in cuts):
                cy = (b[1] + b[3]) / 2
                lines.append(min(range(15), key=lambda k: abs(grid[0] + k * grid[1] - cy)))
            else:
                lines.append(sum(1 for c in cuts if b[1] >= c))
    else:
        lines = L._item_lines(items, *grid, fixes)
    return list(zip(outlines, lines))


def prepare(riwaya, pages, out, old=False, pack=None):
    z, names, grid = _page_svgs(riwaya)
    out.mkdir(parents=True, exist_ok=True)
    packed = None
    if pack:
        with zipfile.ZipFile(pack) as pz:
            packed = json.loads(lzma.decompress(pz.read('riwaya.json.xz')))
        grid = tuple(packed['grid'])
    geometry = {}
    for page in pages:
        svg = z.read(names[page - 1]).decode()
        if packed:
            cuts = packed['cuts'][str(page)]
            overflow = packed['overflow'].get(str(page), [])
        else:
            cuts, overflow = L.svg_page_cuts(svg, *grid) if old else L.svg_page_cuts_by_line(
                svg, *grid, fixes=L.line_fixes(riwaya, page))
        (out / f'{page:03d}.svg').write_text(svg)
        geometry[f'{page:03d}'] = dict(viewBox=_view_box(svg), grid=list(grid),
                                       cuts=list(cuts), overflow=[list(o) for o in overflow])
    (out / 'geometry.json').write_text(json.dumps(geometry))
    (out / 'meta.json').write_text(json.dumps(dict(riwaya=riwaya, old=old, grid=grid)))


def _rsvg(svg):
    png = subprocess.run(['rsvg-convert', '-z', str(SCALE), '-b', 'white'],
                         input=svg.encode(), capture_output=True, check=True).stdout
    return Image.open(io.BytesIO(png)).convert('L')


def _reference(svg, grid, spread, old, fixes=None):
    vb = _view_box(svg)
    if spread == 0:
        # rsvg's own drawing, all ink black (the app draws it black too).
        black = re.sub(r'fill="[^"]*"', '', svg)
        black = black.replace('<svg ', '<svg fill="#000" ', 1)
        black = re.sub(r'<path class="ayahPolygon"[^>]*/>', '', black)
        return _rsvg(black)
    by_line = {}
    for d, line in _lines_of(svg, grid, False, fixes):
        by_line.setdefault(line, []).append(d)
    h = vb[3] + 14 * spread
    body = ''.join(f'<path transform="translate(0 {j * spread})" d="{" ".join(ds)}"/>'
                   for j, ds in sorted(by_line.items()))
    return _rsvg(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{vb[0]} {vb[1]} {vb[2]} {h}" '
                 f'width="{vb[2]}" height="{h}" fill="#000">{body}</svg>')


def _diff(app, ref):
    """Pixels where one has ink (< 128) the other lacks even a pixel away:
    antialiasing between two renderers is not a difference."""
    w, h = min(app.width, ref.width), min(app.height, ref.height)
    app, ref = app.crop((0, 0, w, h)), ref.crop((0, 0, w, h))
    a = app.point(lambda v: 255 if v < 128 else 0)
    r = ref.point(lambda v: 255 if v < 128 else 0)
    grow = ImageFilter.MaxFilter(5)
    missing = ImageChops.subtract(r, a.filter(grow))
    extra = ImageChops.subtract(a, r.filter(grow))
    return ImageChops.lighter(missing, extra), app, ref


def compare(riwaya, out, old=False):
    meta = json.loads((out / 'meta.json').read_text())
    grid = tuple(meta['grid'])
    geometry = json.loads((out / 'geometry.json').read_text())
    worst = []
    report = []
    for png in sorted((out / 'app').glob('*_s*.png')):
        page, spread = re.match(r'(\d+)_s(\d+)', png.stem).groups()
        svg = (out / f'{page}.svg').read_text()
        ref = _reference(svg, grid, int(spread), old, L.line_fixes(riwaya, int(page)))
        d, app, ref = _diff(Image.open(png).convert('L'), ref)
        bad = sum(1 for v in d.get_flattened_data() if v)
        report.append((int(page), int(spread), bad))
        if bad:
            box = d.getbbox()
            worst.append((bad, page, spread, box, app, ref, d))
    for page, spread, bad in report:
        print(f'{riwaya} page {page} spread {spread}: {bad} differing pixels')
    total = sum(b for *_, b in report)
    print(f'{riwaya}: {len(report)} renders, {sum(1 for *_, b in report if b)} differ, '
          f'{total} differing pixels')
    for bad, page, spread, box, app, ref, d in sorted(worst, reverse=True)[:3]:
        x0, y0, x1, y1 = box
        cx, cy = (x0 + x1) // 2, (y0 + y1) // 2
        crop = (max(0, cx - 300), max(0, cy - 150), cx + 300, cy + 150)
        a, r = app.crop(crop), ref.crop(crop)
        side = Image.new('L', (a.width * 2 + 10, a.height), 128)
        side.paste(a, (0, 0))
        side.paste(r, (a.width + 10, 0))
        side.save(out / f'diff_{page}_s{spread}.png')
    return total


if __name__ == '__main__':
    cmd, riwaya = sys.argv[1], sys.argv[2]
    old = '--old' in sys.argv
    if cmd == 'prepare':
        pages = [int(p) for p in sys.argv[3].split(',')]
        pack = sys.argv[sys.argv.index('--pack') + 1] if '--pack' in sys.argv else None
        prepare(riwaya, pages, Path(sys.argv[4]), old, pack)
    else:
        sys.exit(1 if compare(riwaya, Path(sys.argv[3]), old) else 0)
