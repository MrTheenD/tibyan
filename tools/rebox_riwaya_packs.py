"""Build version 4 of the riwaya packs from version 3: new word boxes.

Only `words.json` changes, for the one tools/rebuild_riwaya_word_boxes.py
measured from the pack's own pages. Every other file is carried over byte for
byte (asserted), so are the verses, words and order in words.json: only the
boxes and base lines differ (and two verses of al-Duri, 67:24 and 67:28, have
boxes for the first time).

Usage: python3 tools/rebox_riwaya_packs.py <folder of v2 and v3 zips>
           <folder of words-<riwaya>.json> <out folder> [warsh,qalun,...]
Output, per riwaya:
  pages-<riwaya>-v4.zip        the whole pack
  pages-<riwaya>-v2-to-v4.zip  what the app adds to an installed v2 pack:
                               riwaya.json.xz (of v3), words.json.xz and
                               manifest.json. No released app read v3.
"""
import hashlib
import json
import lzma
import sys
import zipfile
from pathlib import Path

from reline_riwaya_packs import dumps, sha, write_zip

FIRST, OLD, NEW = 2, 3, 4


def same_words(old, new):
    """Whether two words.json hold the same verses and words, in order; the
    new one may have verses the old one left out, too."""
    def bare(d, skip=()):
        return [(v[:4], len(v), [w[0] for w in v[4]]) for v in d['verses']
                if v[:2] not in skip]
    more = [v for v in old['left_out'] if v not in new['left_out']]
    keys = [v[:2] for v in new['verses']]
    return (keys == sorted(keys) and all(v in keys for v in more)
            and {**new, 'verses': 0, 'left_out': 0} == {**old, 'verses': 0, 'left_out': 0}
            and bare(old) == bare(new, more))


def listed(z):
    """The manifest's sums, each checked against the file."""
    sums = {f['file']: f['xz_sha256'] for f in json.loads(z.read('manifest.json'))['files']}
    assert set(z.namelist()) == set(sums) | {'manifest.json'}
    for name, digest in sums.items():
        assert sha(z.read(name)) == digest, name
    return sums


def build(source, boxes, out, riwaya):
    raw = (boxes / f'words-{riwaya}.json').read_bytes()
    new = json.loads(raw)
    assert dumps(new) == raw
    with zipfile.ZipFile(source / f'pages-{riwaya}-v{FIRST}.zip') as z:
        first = listed(z)
    with zipfile.ZipFile(source / f'pages-{riwaya}-v{OLD}.zip') as z:
        sums = listed(z)
        assert set(first) == set(sums)
        assert [n for n in sums if first[n] != sums[n]] == ['riwaya.json.xz']
        assert same_words(json.loads(lzma.decompress(z.read('words.json.xz'))), new)
        packed = lzma.compress(raw, preset=9 | lzma.PRESET_EXTREME)
        manifest = json.loads(z.read('manifest.json'))
        assert manifest['id'] == f'pages-{riwaya}-v{OLD}'
        manifest['id'] = f'pages-{riwaya}-v{NEW}'
        for f in manifest['files']:
            if f['file'] == 'words.json.xz':
                f.update(json_sha256=sha(raw), xz_sha256=sha(packed), xz_bytes=len(packed))
        changed = {'words.json.xz': packed,
                   'manifest.json': json.dumps(manifest, ensure_ascii=False, indent=1).encode()}
        whole = out / f'pages-{riwaya}-v{NEW}.zip'
        update = out / f'pages-{riwaya}-v{FIRST}-to-v{NEW}.zip'
        write_zip(whole, ((n, changed.get(n) or z.read(n)) for n in z.namelist()))
        write_zip(update, [('riwaya.json.xz', z.read('riwaya.json.xz')), *changed.items()])
        # Read again from the disk.
        with zipfile.ZipFile(whole) as w, zipfile.ZipFile(update) as u:
            assert w.testzip() is None and u.testzip() is None
            now = listed(w)
            assert [n for n in now if now[n] != sums[n]] == ['words.json.xz']
            assert w.namelist() == z.namelist()
            assert all(u.read(n) == w.read(n) for n in u.namelist())
            assert {n for n in now if now[n] != first[n]} | {'manifest.json'} == set(u.namelist())
    for f in (whole, update):
        print(f.name, f.stat().st_size, hashlib.sha256(f.read_bytes()).hexdigest(), flush=True)


def main(argv):
    source, boxes, out = map(Path, argv[:3])
    out.mkdir(parents=True, exist_ok=True)
    for riwaya in argv[3].split(',') if len(argv) > 3 else ['warsh', 'qalun', 'douri', 'shubah']:
        build(source, boxes, out, riwaya)
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
