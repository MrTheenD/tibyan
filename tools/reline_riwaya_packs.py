"""Build version 3 of the riwaya packs from version 2.

Only the line data changes: `cuts` and `overflow` of riwaya.json are
measured again (tools/build_line_cuts.py), because v2 gave the letters of
rows with few letters to the rows beside them. Every other file, and every
other part of riwaya.json, is carried over byte for byte (asserted).

Usage: python3 tools/reline_riwaya_packs.py <folder of v2 zips> <out folder>
           [warsh,qalun,...]
The v2 zip of a riwaya is pages-<riwaya>-v2.zip or <riwaya>.zip.
Output, per riwaya:
  pages-<riwaya>-v3.zip        the whole pack
  pages-<riwaya>-v2-to-v3.zip  riwaya.json.xz and manifest.json alone: what
                               the app adds to an installed v2 pack
"""
import hashlib
import json
import lzma
import sys
import zipfile
from pathlib import Path

import build_line_cuts as C

OLD, NEW = 2, 3
# A fixed date, so the same data always gives the same zip.
DATE = (2026, 12, 24, 0, 0, 0)


def dumps(data):
    return json.dumps(data, ensure_ascii=False, separators=(',', ':')).encode()


def sha(data):
    return hashlib.sha256(data).hexdigest()


def write_zip(path, files):
    with zipfile.ZipFile(path, 'w', zipfile.ZIP_STORED) as z:
        for name, data in files:
            z.writestr(zipfile.ZipInfo(name, DATE), data)


def lines_of(z, riwaya, grid):
    """(cuts, overflow) of riwaya.json, from the pack's own pages."""
    cuts, overflow = {}, {}
    for page in range(3, 605):
        svg = lzma.decompress(z.read(f'{page:03d}.svg.xz')).decode()
        c, o = C.svg_page_cuts_by_line(svg, *grid, fixes=C.line_fixes(riwaya, page))
        cuts[str(page)] = [round(v, 2) for v in c]
        if o:
            overflow[str(page)] = [[line, d] for line, d in o]
    return cuts, overflow


def build(source, out, riwaya):
    path = next(p for p in (source / f'pages-{riwaya}-v{OLD}.zip', source / f'{riwaya}.zip')
                if p.exists())
    with zipfile.ZipFile(path) as z:
        names = z.namelist()
        manifest = json.loads(z.read('manifest.json'))
        raw = lzma.decompress(z.read('riwaya.json.xz'))
        data = json.loads(raw)
        assert manifest['id'] == f'pages-{riwaya}-v{OLD}' and dumps(data) == raw
        cuts, overflow = lines_of(z, riwaya, data['grid'])
        new = {**data, 'cuts': cuts, 'overflow': overflow}
        assert list(new) == list(data)
        new_raw = dumps(new)
        packed = lzma.compress(new_raw, preset=9 | lzma.PRESET_EXTREME)
        manifest['id'] = f'pages-{riwaya}-v{NEW}'
        for f in manifest['files']:
            if f['file'] == 'riwaya.json.xz':
                f.update(json_sha256=sha(new_raw), xz_sha256=sha(packed), xz_bytes=len(packed))
            else:
                assert sha(z.read(f['file'])) == f['xz_sha256'], f['file']
        changed = {'riwaya.json.xz': packed,
                   'manifest.json': json.dumps(manifest, ensure_ascii=False, indent=1).encode()}
        whole = out / f'pages-{riwaya}-v{NEW}.zip'
        update = out / f'pages-{riwaya}-v{OLD}-to-v{NEW}.zip'
        write_zip(whole, ((n, changed.get(n) or z.read(n)) for n in names))
        write_zip(update, changed.items())
    for f in (whole, update):
        print(f.name, f.stat().st_size, hashlib.sha256(f.read_bytes()).hexdigest(), flush=True)


def main(argv):
    source, out = Path(argv[0]), Path(argv[1])
    out.mkdir(parents=True, exist_ok=True)
    for riwaya in argv[2].split(',') if len(argv) > 2 else ['warsh', 'qalun', 'douri', 'shubah']:
        build(source, out, riwaya)
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
