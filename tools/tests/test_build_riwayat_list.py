"""The list of riwayat (tools/build_riwayat_list.py): what goes in, and what
is refused. Made-up packs, throwaway keys."""
import base64
import contextlib
import hashlib
import io
import json
import lzma
import subprocess
import sys
import tempfile
import unittest
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import build_riwayat_list as L  # noqa: E402

VERSES = [(s, a) for s in range(1, 115) for a in range(1, 4)]


def tables(riwaya='bazzi'):
    """A made-up riwaya: 114 surahs of three verses of two words."""
    page = {v: 1 + i * 603 // (len(VERSES) - 1) for i, v in enumerate(VERSES)}
    outlines = [[page[v], *v, 'M0 0h1v1z', 1, 1] for v in VERSES]
    with_outline = {o[0] for o in outlines}
    outlines += [[p, *VERSES[0], 'M0 0h1v1z', None, None]
                 for p in range(1, 605) if p not in with_outline]
    return {
        'riwaya.json': dict(
            id=riwaya, name_ar='x', name_en='x', pages=604, grid=[26, 35],
            opening=[[[0, 0, 1, 1]] * 2] * 2, font='f.ttf',
            surahs=[[3, page[(s, 1)]] for s in range(1, 115)],
            verses=[[*v, page[v], 1, *[v[1]] * 2, 'w1 w2'] for v in VERSES],
            polygons=outlines, cuts={str(p): [0] * 14 for p in range(3, 605)}, overflow={},
            quarters=[list(v) for v in VERSES[:240]]),
        'words.json': dict(format=1, verses=[
            [*v, 1, 2, [[page[v], 0, 0, 1, 1]] * 2] for v in VERSES]),
        'ink_fixes.json': dict(format=1, pages={f'{riwaya}/3': '12/ab 1:2 a:-1'}),
        'ink_cues.json': dict(format=1, pages={f'{riwaya}/3': '12/ab 1:2,3 a!4'}),
    }


def pack(folder, t=None, riwaya='bazzi', version=1, tamper=None, note=None):
    t = t or tables(riwaya)
    files = {f'{p:03d}.svg.xz': lzma.compress(f'<svg>{p}</svg>'.encode(), preset=0)
             for p in range(1, 605)}
    files |= {f'{n}.xz': lzma.compress(json.dumps(d).encode(), preset=0) for n, d in t.items()}
    files['f.ttf'] = b'\0\1\0\0font'
    manifest = dict(id=f'pages-{riwaya}-v{version}', riwaya=riwaya, pages=604, files=[
        dict(file=n, xz_sha256=hashlib.sha256(b).hexdigest()) for n, b in files.items()])
    if note:
        manifest['note'] = note
    if tamper:
        tamper(files, manifest)
    path = Path(folder) / f'pages-{riwaya}-v{version}.zip'
    with zipfile.ZipFile(path, 'w') as z:
        for n, b in files.items():
            z.writestr(n, b)
        z.writestr('manifest.json', json.dumps(manifest))
    return path


class RiwayatList(unittest.TestCase):
    def setUp(self):
        t = tempfile.TemporaryDirectory()
        self.addCleanup(t.cleanup)
        self.dir = Path(t.name)
        self.key = self.new_key('key.pem')
        out = contextlib.redirect_stdout(io.StringIO())
        out.__enter__()
        self.addCleanup(out.__exit__, None, None, None)

    def new_key(self, name):
        path = self.dir / name
        subprocess.run(['openssl', 'genpkey', '-algorithm', 'ed25519', '-out', path],
                       check=True, capture_output=True)
        return path

    def build(self, *packs, **more):
        return L.build(list(packs), self.key, self.dir / 'out', **more)

    def refused(self, why, t=None, **more):
        with self.assertRaises(L.Refused) as e:
            self.build(pack(self.dir, t, **more))
        self.assertIn(why, str(e.exception))
        self.assertFalse((self.dir / 'out').exists())

    def test_a_good_pack(self):
        note = dict(ar='x', en='y')
        p = pack(self.dir, note=note)
        d = self.build(p)
        self.assertEqual(d['serial'], 1)
        self.assertEqual(d['riwayat'], [dict(
            id='bazzi', version=1, schema=1, bytes=p.stat().st_size,
            sha256=hashlib.sha256(p.read_bytes()).hexdigest(), note=note,
            url='https://altibyan.app/mirror/packs/pages-bazzi-v1.zip')])
        out = self.dir / 'out' / 'riwayat-v1.json'
        sig = base64.b64decode(Path(f'{out}.sig').read_text())
        self.assertTrue(L.verify(self.key, out.read_bytes(), sig))
        self.assertFalse(L.verify(self.key, out.read_bytes() + b' ', sig))
        self.assertEqual(len(base64.b64decode(L.public_key(self.key))), 32)

    def test_damaged_packs(self):
        def swap(name, data):
            return lambda files, m: files.__setitem__(name, data)
        self.refused('checksum of 007.svg.xz', tamper=swap('007.svg.xz', b'?'))
        self.refused('checksum of riwaya.json.xz', tamper=swap('riwaya.json.xz', b'?'))
        self.refused('not in both', tamper=swap('more.txt', b'?'))
        self.refused('not in both', tamper=lambda files, m: files.pop('604.svg.xz'))
        self.refused('the manifest names', tamper=lambda f, m: m.__setitem__('id', 'pages-bazzi-v9'))

    def test_missing_tables(self):
        def without(name, key=None, change=None):
            t = tables()
            if key is None:
                del t[name]
            elif change is None:
                del t[name][key]
            else:
                t[name][key] = change(t[name][key])
            return t
        r = 'riwaya.json'
        self.refused('is not a font', without(r, 'font', lambda f: '001.svg.xz'))
        self.refused('no words.json', without('words.json'))
        self.refused('0 quarters', without(r, 'quarters'))
        self.refused('239 quarters', without(r, 'quarters', lambda q: q[:-1]))
        self.refused('not verses in order', without(r, 'quarters', lambda q: q[:-1] + [[2, 9]]))
        self.refused('not verses in order', without(r, 'quarters', lambda q: [q[1], q[0]] + q[2:]))
        self.refused('not all there', without(r, 'verses', lambda v: v[:5] + v[6:]))
        self.refused('without text', without(r, 'verses', lambda v: v[:-1] + [v[-1][:6] + [' ']]))
        self.refused('without its line cuts', without(r, 'cuts', lambda c: {**c, '9': [0]}))
        self.refused('no font', without(r, 'font', lambda f: 'other.ttf'))
        self.refused('the word boxes of 114:3', without('words.json', 'verses', lambda v: v[:-1]))
        self.refused('ink_fixes bazzi/9', without(
            'ink_fixes.json', 'pages', lambda p: {**p, 'bazzi/9': 'x'}))
        self.refused('ink_cues bazzi/9', without(
            'ink_cues.json', 'pages', lambda p: {**p, 'bazzi/9': '12/ab 1:-2'}))
        self.refused('ink_fixes warsh/3', without(
            'ink_fixes.json', 'pages', lambda p: {'warsh/3': p['bazzi/3']}))
        self.refused('riwaya.json is of qunbul', tables('qunbul'))

    def test_only_the_riwayat_of_the_server(self):
        self.refused('built in', riwaya='sousi')
        self.refused('no such riwaya', riwaya='ruways')

    def test_the_next_list(self):
        first = self.dir / 'first'
        L.build([pack(self.dir)], self.key, first)
        previous = first / 'riwayat-v1.json'
        d = self.build(pack(self.dir, riwaya='qunbul'), previous=previous)
        self.assertEqual(d['serial'], 2)
        self.assertEqual([r['id'] for r in d['riwayat']], ['bazzi', 'qunbul'])
        self.assertEqual([r['id'] for r in self.build(previous=previous, drop=['bazzi'])['riwayat']], [])
        # The same version with other bytes.
        with self.assertRaisesRegex(L.Refused, 'already published'):
            self.build(pack(self.dir, note=dict(ar='x', en='y')), previous=previous)
        # A list signed with another key.
        with self.assertRaisesRegex(L.Refused, 'not signed with this key'):
            L.build([], self.new_key('other.pem'), self.dir / 'out', previous)

    def test_an_update(self):
        first = self.dir / 'first'
        old = pack(self.dir)
        L.build([old], self.key, first)
        previous = first / 'riwayat-v1.json'
        t = tables()
        t['ink_fixes.json']['pages']['bazzi/4'] = '12/ab 1:2'
        new = pack(self.dir, t, version=2)
        with self.assertRaisesRegex(L.Refused, 'no update from version 1'):
            self.build(new, previous=previous)
        path = self.dir / 'pages-bazzi-v1-to-v2.zip'

        def update(*names):
            with zipfile.ZipFile(new) as n, zipfile.ZipFile(path, 'w') as u:
                for name in names:
                    u.writestr(name, n.read(name))
        update('manifest.json')
        with self.assertRaisesRegex(L.Refused, 'does not give ink_fixes.json.xz'):
            self.build(old, new, path, previous=previous)
        update('manifest.json', 'ink_fixes.json.xz')
        with self.assertRaisesRegex(L.Refused, 'needed to check the update'):
            self.build(new, path, previous=previous)
        r = self.build(old, new, path, previous=previous)['riwayat'][0]
        self.assertEqual((r['version'], r['update']['from']), (2, 1))

    def test_a_key_inside_the_repository(self):
        with self.assertRaisesRegex(SystemExit, 'inside the repository'):
            L.main(['--key', str(L.REPO / 'key.pem'), '--public-key'])


if __name__ == '__main__':
    unittest.main()
