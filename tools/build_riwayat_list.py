"""Build and sign the list of the riwayat the app offers after a release
(docs/RIWAYAT_LIST.md): riwayat-v1.json and riwayat-v1.json.sig, for
/mirror/packs/ on both of our hosts. Nothing is uploaded.

A riwaya goes in the list only when its pack passes every check of
[check_pack]: the checksums, the page count, the tables the app needs of it
(the quarters among them, which no built-in table has).

Usage:
  python3 tools/build_riwayat_list.py --key KEY.pem --out DIR \\
      (--first | --previous riwayat-v1.json) [--drop id ...] PACK.zip ...

  PACK.zip      pages-<id>-v<N>.zip. For an update also the older pack and
                pages-<id>-v<M>-to-v<N>.zip: the update is checked file by file.
  --key         the Ed25519 private key (PEM). Kept outside the repository.
  --previous    the list now on the server, its .sig beside it: its riwayat stay
                as they are, and the serial number goes up by one.
  --first       there is no list yet: serial 1.
  --drop        takes a riwaya off the list (it stays with who has it).
  --public-key  prints the key's public half, for riwayaListPublicKey, and ends.

The signature is made by OpenSSL 3 or later (`openssl` in the PATH).
"""
import argparse
import base64
import hashlib
import json
import lzma
import re
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path

REPO = Path(__file__).resolve().parents[1]
NAME = 'riwayat-v1.json'
KIND = 'tibyan-riwayat'
FORMAT = 1
# lib/features/mushaf/data/server_riwayat.dart: riwayaPackSchema.
SCHEMA = 1
HOST = 'https://altibyan.app/mirror/packs/'
# The riwayat the app declares for the server (MushafEdition.fromServer).
KNOWN = ('bazzi', 'qunbul', 'khalaf', 'hisham')
PAGES = 604
MAX_LIST = 64 * 1024
FIX = re.compile(r'\d+/[0-9a-z]+( [0-9a-z]+:-?[0-9a-z]+)+')
CUE = re.compile(r'\d+/[0-9a-z]+( [0-9a-z]+[:!][0-9a-z]+(,[0-9a-z]+)*)+')
PACK = re.compile(r'pages-([a-z]+)-v(\d{1,3})\.zip')
UPDATE = re.compile(r'pages-([a-z]+)-v(\d{1,3})-to-v(\d{1,3})\.zip')


class Refused(Exception):
    """Why a pack is not put in the list."""


def need(ok, why):
    if not ok:
        raise Refused(why)


def sha256(path):
    h = hashlib.sha256()
    with open(path, 'rb') as f:
        for chunk in iter(lambda: f.read(1 << 20), b''):
            h.update(chunk)
    return h.hexdigest()


def words_of(text):
    """A verse's words, as RiwayaData.riwayaWords splits them."""
    tokens = [t for t in re.split('[ \u00a0]', text) if t]
    if not tokens:
        return []
    last = re.sub('[\ufc00-\ufdff]+$', '', tokens.pop())
    if last and not re.fullmatch('[\u0660-\u0669]+', last):
        tokens.append(last)
    return [t for t in tokens if t != '\u06de']


def _manifest(z):
    need('manifest.json' in z.namelist(), 'no manifest.json')
    return json.loads(z.read('manifest.json'))


def _table(z, name):
    need(name in z.namelist(), f'no {name}')
    return json.loads(lzma.decompress(z.read(name)))


def check_pack(path, riwaya):
    """Raises [Refused] unless the pack is whole and has all the app needs.
    Returns what a person should look at."""
    with zipfile.ZipFile(path) as z:
        names = z.namelist()
        need(len(names) == len(set(names)), 'a file is in the zip twice')
        manifest = _manifest(z)
        need(manifest.get('riwaya') == riwaya, f"the manifest is of {manifest.get('riwaya')}")
        need(manifest.get('id') == path.stem, f"the manifest names {manifest.get('id')}")
        listed = {f['file']: f['xz_sha256'] for f in manifest['files']}
        need(set(listed) == set(names) - {'manifest.json'},
             f"not in both the zip and the manifest: "
             f"{sorted(set(listed) ^ (set(names) - {'manifest.json'}))[:5]}")
        for name, digest in listed.items():
            need(re.fullmatch(r'[A-Za-z0-9_.-]+', name) and not name.startswith('.'),
                 f'a file name the app must not write: {name}')
            need(hashlib.sha256(z.read(name)).hexdigest() == digest,
                 f'checksum of {name}')
        pages = [f'{p:03d}.svg.xz' for p in range(1, PAGES + 1)]
        need({n for n in names if n.endswith('.svg.xz')} == set(pages),
             f'not the {PAGES} pages')
        for name in pages:
            need(b'<svg' in lzma.decompress(z.read(name))[:2000], f'{name} is not a page')

        d = _table(z, 'riwaya.json.xz')
        need(d.get('id') == riwaya, f"riwaya.json is of {d.get('id')}")
        need(d.get('pages') == PAGES, f"riwaya.json has {d.get('pages')} pages")
        need(d.get('font') in names, f"no font {d.get('font')}")
        # The catchwords and the verse text are written in it.
        need(z.read(d['font'])[:4] in (b'\0\1\0\0', b'OTTO', b'true'),
             f"{d['font']} is not a font")
        need(d.get('name_ar') and d.get('name_en'), 'no names')
        need(len(d['grid']) == 2 and len(d['opening']) == 2, 'grid or opening')
        verses = [(v[0], v[1]) for v in d['verses']]
        counts = [s[0] for s in d['surahs']]
        need(len(counts) == 114 and verses ==
             [(s, a) for s, n in enumerate(counts, 1) for a in range(1, n + 1)],
             'the verses are not all there, in order')
        page_of = [v[2] for v in d['verses']]
        need(page_of == sorted(page_of) and page_of[0] == 1 and page_of[-1] <= PAGES,
             'the verses are not in the order of the pages')
        need(all(v[6].strip() for v in d['verses']), 'a verse without text')
        for s, (_, start) in enumerate(d['surahs'], 1):
            need(start == page_of[verses.index((s, 1))], f'the page of surah {s}')
        need({p[0] for p in d['polygons']} == set(range(1, PAGES + 1)),
             'a page without verse outlines')
        need({(p[1], p[2]) for p in d['polygons']} == set(verses), 'a verse without an outline')
        need(all(len(d['cuts'].get(str(p), ())) == 14 for p in range(3, PAGES + 1)),
             'a page without its line cuts')

        quarters = [tuple(q) for q in d.get('quarters') or ()]
        need(len(quarters) == 240, f'{len(quarters)} quarters, not 240')
        need(quarters == sorted(set(quarters)) and quarters[0] == (1, 1)
             and set(quarters) <= set(verses), 'the quarters are not verses in order')

        w = _table(z, 'words.json.xz')
        need(w.get('format') == 1, 'words.json: format')
        boxed = {(v[0], v[1]): v for v in w['verses']}
        for (s, a), v in zip(verses, d['verses']):
            n = len(words_of(v[6]))
            box = boxed.get((s, a))
            need(box and box[3] == n == len(box[4]), f'the word boxes of {s}:{a}')

        tables = {}
        for name, form in (('ink_fixes', FIX), ('ink_cues', CUE)):
            tables[name] = {}
            if f'{name}.json.xz' in names:
                f = _table(z, f'{name}.json.xz')
                need(f.get('format') == 1 and isinstance(f.get('pages'), dict), f'{name}.json: format')
                tables[name] = f['pages']
                for key, value in f['pages'].items():
                    m = re.fullmatch(rf'{riwaya}/([1-9]\d*)', key)
                    need(m and int(m[1]) <= PAGES and form.fullmatch(value), f'{name} {key}')
        fixes, cues = tables['ink_fixes'], tables['ink_cues']
        note = manifest.get('note')
        need(note is None or (set(note) == {'ar', 'en'} and
                              all(isinstance(t, str) and 0 < len(t) <= 300
                                  for t in note.values())), 'note')
        sajdas = sum('\u06e9' in v[6] for v in d['verses'])
        return [f'{len(verses)} verses, {sajdas} with the sajda sign, '
                f'ink fixes on {len(fixes)} pages, first-letter cues on {len(cues)}'
                + ('' if fixes else ': run the hiding audit, a page without fixes may need them')]


def check_update(update, old, new):
    """The update makes [new] of [old], file by file."""
    with zipfile.ZipFile(update) as u, zipfile.ZipFile(old) as o, zipfile.ZipFile(new) as n:
        need(u.read('manifest.json') == n.read('manifest.json'),
             "the update's manifest is not the new pack's")
        listed = {f['file']: f['xz_sha256'] for f in _manifest(n)['files']}
        need(set(u.namelist()) - {'manifest.json'} <= set(listed), 'a file the new pack has not')
        for name, digest in listed.items():
            src = u if name in u.namelist() else o
            need(name in src.namelist() and
                 hashlib.sha256(src.read(name)).hexdigest() == digest,
                 f'the update does not give {name}')


def openssl(*args, data=None):
    r = subprocess.run(['openssl', *map(str, args)], input=data, capture_output=True)
    if r.returncode:
        sys.exit(f'openssl {args[0]}: {r.stderr.decode().strip()}')
    return r.stdout


def public_key(key):
    der = openssl('pkey', '-in', key, '-pubout', '-outform', 'DER')
    # SubjectPublicKeyInfo of Ed25519: 12 bytes, then the key.
    if len(der) != 44 or der[:12] != bytes.fromhex('302a300506032b6570032100'):
        sys.exit(f'{key} is not an Ed25519 key')
    return base64.b64encode(der[12:]).decode()


def verify(key, body, signature):
    with tempfile.TemporaryDirectory() as t:
        t = Path(t)
        (t / 'b').write_bytes(body)
        (t / 's').write_bytes(signature)
        return subprocess.run(
            ['openssl', 'pkeyutl', '-verify', '-rawin', '-inkey', str(key),
             '-in', str(t / 'b'), '-sigfile', str(t / 's')],
            capture_output=True).returncode == 0


def sign(key, body):
    with tempfile.TemporaryDirectory() as t:
        p = Path(t) / 'b'
        p.write_bytes(body)
        s = openssl('pkeyutl', '-sign', '-rawin', '-inkey', key, '-in', p)
    if len(s) != 64 or not verify(key, body, s):
        sys.exit('the signature does not check')
    return s


def entries(paths):
    """The list's entry of each riwaya in [paths], each checked."""
    packs, updates = {}, {}
    for p in paths:
        if m := PACK.fullmatch(p.name):
            packs.setdefault(m[1], {})[int(m[2])] = p
        elif m := UPDATE.fullmatch(p.name):
            updates[(m[1], int(m[3]))] = (int(m[2]), p)
        else:
            raise Refused(f'{p.name}: not the name of a pack')
    need(not {u[0] for u in updates} - set(packs), 'an update without its pack')
    out = {}
    for riwaya, versions in sorted(packs.items()):
        try:
            need(riwaya in KNOWN, 'this app has no such riwaya (or has it built in)')
            version = max(versions)
            pack = versions[version]
            for line in check_pack(pack, riwaya):
                print(f'{pack.name}: {line}')
            e = dict(id=riwaya, version=version, schema=SCHEMA, url=HOST + pack.name,
                     sha256=sha256(pack), bytes=pack.stat().st_size)
            with zipfile.ZipFile(pack) as z:
                if note := _manifest(z).get('note'):
                    e['note'] = note
            if u := updates.pop((riwaya, version), None):
                old, path = u
                need(old in versions, f'pages-{riwaya}-v{old}.zip is needed to check the update')
                check_update(path, versions[old], pack)
                e['update'] = {'from': old, 'url': HOST + path.name,
                               'sha256': sha256(path), 'bytes': path.stat().st_size}
            out[riwaya] = e
        except (Refused, KeyError, IndexError, TypeError, ValueError, AttributeError,
                lzma.LZMAError, zipfile.BadZipFile) as why:
            raise Refused(f'{riwaya}: {why!r}' if not isinstance(why, Refused)
                          else f'{riwaya}: {why}') from None
    need(not updates, 'an update of a version that is not the newest')
    return out


def build(paths, key, out, previous=None, drop=()):
    old = {'serial': 0, 'riwayat': []}
    if previous:
        body = previous.read_bytes()
        sig = base64.b64decode(Path(f'{previous}.sig').read_text())
        need(verify(key, body, sig), f'{previous}: not signed with this key')
        old = json.loads(body)
    riwayat = {r['id']: r for r in old['riwayat']}
    new = entries(paths)
    for i, e in new.items():
        was = riwayat.get(i)
        if was and e['version'] <= was['version']:
            need(e['version'] == was['version'] and e['sha256'] == was['sha256'],
                 f"{i}: version {was['version']} is already published; a changed pack is a new version")
            e = {**was, **e}
        elif was:
            need(e.get('update', {}).get('from') == was['version'],
                 f"{i}: no update from version {was['version']}: who has it would stay with it")
        riwayat[i] = e
    for i in drop:
        need(riwayat.pop(i, None), f'{i}: not in the list')
    body = (json.dumps(dict(kind=KIND, format=FORMAT, serial=old['serial'] + 1,
                            riwayat=[riwayat[i] for i in sorted(riwayat)]),
                       ensure_ascii=False, indent=1) + '\n').encode()
    need(len(body) <= MAX_LIST, 'the list is too large for the app')
    signature = base64.b64encode(sign(key, body)) + b'\n'
    out.mkdir(parents=True, exist_ok=True)
    (out / NAME).write_bytes(body)
    (out / f'{NAME}.sig').write_bytes(signature)
    return json.loads(body)


def main(argv):
    a = argparse.ArgumentParser(description=__doc__,
                                formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('packs', nargs='*', type=Path)
    a.add_argument('--key', type=Path, required=True)
    a.add_argument('--out', type=Path)
    a.add_argument('--previous', type=Path)
    a.add_argument('--first', action='store_true')
    a.add_argument('--drop', action='append', default=[])
    a.add_argument('--public-key', action='store_true')
    o = a.parse_args(argv)
    if REPO in o.key.resolve().parents:
        sys.exit('The private key is inside the repository: move it out.')
    if o.public_key:
        print(public_key(o.key))
        return 0
    if not o.out or o.first == bool(o.previous) or not (o.packs or o.drop):
        a.error('--out, one of --first and --previous, and a pack or --drop are needed')
    try:
        d = build(o.packs, o.key, o.out, o.previous, o.drop)
    except Refused as why:
        sys.exit(f'Refused, nothing written. {why}')
    print(f"{o.out / NAME}: serial {d['serial']}, "
          + (', '.join(f"{r['id']} v{r['version']}" for r in d['riwayat']) or 'no riwayat'))
    print(f'Signed with the key whose public half is {public_key(o.key)}')
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
