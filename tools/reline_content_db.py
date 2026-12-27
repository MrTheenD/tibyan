"""Measure the lines of the Hafs editions again in the bundled content
database (assets/content_db), and change nothing else in it.

`line_cut` (its 1441 rows) and `line_overflow` are written again by
build_line_cuts.svg_page_cuts_by_line, `line_overflow_1405` and
`shamarly_line_overflow` by image_lines: marks that stand wholly past a cut
were drawn with the neighbouring line. Every other table, index and row is
checked to be as it was. Needs numpy.

Usage: python3 tools/reline_content_db.py <folder of the page packs>
"""
import hashlib
import json
import lzma
import sqlite3
import sys
import tempfile
from pathlib import Path

from PIL import Image

import build_lean_content as lean
import build_line_cuts as C
import image_lines as I
import build_shamarly  # noqa: E402
import shamarly_image as S

EDITION = 'madina1441'
SHAMARLY_BOXES = ('shamarly_word_box', 'shamarly_verse_box')
REWRITTEN = ('line_overflow', 'line_overflow_1405', 'shamarly_line_overflow')


def rest(db):
    """A hash of each table but the lines measured here, and the schema."""
    out = {'schema': db.execute('SELECT type, name, sql FROM sqlite_master ORDER BY name').fetchall(),
           'user_version': db.execute('PRAGMA user_version').fetchone()}
    for (name,) in db.execute("SELECT name FROM sqlite_master WHERE type = 'table'").fetchall():
        if name in REWRITTEN:
            continue
        columns = '*'
        if name in SHAMARLY_BOXES:
            columns = ', '.join(c[1] for c in db.execute(f'PRAGMA table_info({name})') if c[1] != 'x0')
        where = f" WHERE edition <> '{EDITION}'" if name == 'line_cut' else ''
        h = hashlib.sha256()
        for row in db.execute(f'SELECT {columns} FROM "{name}"{where}'):
            h.update(repr(row).encode())
        out[name] = h.hexdigest()
    return out


def old_edition(db, pack):
    """The pages of the 1405 edition whose overflow changes."""
    changed = []
    for page in range(3, 605):
        cuts = [y for (y,) in db.execute(
            "SELECT y FROM line_cut WHERE edition = 'madina1405' AND page = ? ORDER BY gap", (page,))]
        with Image.open(next(pack.glob(f'*{page:03d}.png'))) as image:
            rows = [(page, line, *r) for line, r in C.old_overflow(I, S, page, image, cuts)]
        changed += rewrite(db, 'line_overflow_1405', page, rows)
    return changed


def shamarly(db, pack):
    """The same of the Shamarly edition."""
    S.PAGES = pack
    changed = []
    for page, top, pitch in db.execute(
            "SELECT page, grid_top, pitch FROM shamarly_page WHERE kind = 'text' ORDER BY page").fetchall():
        labels, boxes, _ = S.label(S.load(page)[0])
        frames = db.execute('SELECT x0, y0, x1, y1 FROM shamarly_header WHERE page = ?', (page,)).fetchall()
        x0, y0, x1, y1 = boxes.T
        # As build_shamarly.analyse: the margin's marks, and what is in a frame.
        skip = (x0 >= 876) | (x1 <= 6)
        for f in frames:
            skip |= (x0 >= f[0] - 3) & (x1 <= f[2] + 3) & (y0 >= f[1] - 3) & (y1 <= f[3] + 3)
        skip[0] = False
        lines = I.shamarly_lines(boxes, top, pitch, set(I.np.flatnonzero(skip).tolist()),
                                 C.line_fixes('shamarly', page))
        bands = db.execute('SELECT y0, y1 FROM shamarly_line WHERE page = ? ORDER BY line', (page,)).fetchall()
        edges = [0, *(b[0] for b in bands[1:]), S.H]
        rows = [(page, *r) for r in I.overflow(labels, boxes, lines, edges)]
        changed += rewrite(db, 'shamarly_line_overflow', page, rows)
    for page in build_shamarly.ORNATE:
        read = build_shamarly.analyse(page)
        bands = db.execute('SELECT y0 FROM shamarly_line WHERE page = ? ORDER BY line', (page,)).fetchall()
        assert [y for (y,) in bands[1:]] == read['cuts'], page
        changed += rewrite(db, 'shamarly_line_overflow', page, [(page, *r) for r in read['overflow']])
    return changed


def shamarly_boxes(db, pack):
    """The boxes at the left edge of a Shamarly page that take in the sign
    printed in its margin, brought back to their word. Returns the pages."""
    S.PAGES = pack
    changed = set()
    for table in SHAMARLY_BOXES:
        key = 'word' if table == 'shamarly_word_box' else 'part'
        for page, surah, ayah, part, x0, y0, x1, y1 in db.execute(
                f'SELECT page, surah, ayah, {key}, x0, y0, x1, y1 FROM {table} '
                "WHERE x0 < 10 AND page IN (SELECT page FROM shamarly_page WHERE kind = 'text') "
                'ORDER BY page').fetchall():
            ink, colour = S.load(page)
            labels, boxes, _ = S.label(ink)
            here = labels[y0:y1, x0:x1]
            # The dark specks of the coloured sign, beside its tip.
            sign = I.np.flatnonzero(colour[y0:y1, :10].any(1)) + y0
            tips = [k for k in I.np.unique(here)
                    if k and len(sign) and boxes[k][2] < 18
                    and boxes[k][3] > sign[0] - 2 and boxes[k][1] < sign[-1] + 3]
            columns = I.np.flatnonzero(((here > 0) & ~I.np.isin(here, tips)).any(0))
            start = x0 + int(columns[0])
            if start == x0:
                continue
            db.execute(f'UPDATE {table} SET x0 = ? WHERE surah = ? AND ayah = ? AND {key} = ?',
                       (start, surah, ayah, part))
            changed.add(page)
    return sorted(changed)


def rewrite(db, table, page, rows):
    was = db.execute(f'SELECT * FROM {table} WHERE page = ?', (page,)).fetchall()
    if sorted(was) == sorted(rows):
        return []
    db.execute(f'DELETE FROM {table} WHERE page = ?', (page,))
    db.executemany(f'INSERT INTO {table} VALUES (?,?,?,?,?,?)', rows)
    return [page]


def main(packs):
    pack = packs / 'pages-hafs-1441-v1'
    manifest = json.loads((lean.PARTS / 'manifest.json').read_text())
    data = b''.join((lean.PARTS / p).read_bytes() for p in manifest['parts'])
    assert hashlib.sha256(data).hexdigest() == manifest['sha256']
    with tempfile.TemporaryDirectory() as folder:
        path = Path(folder) / 'content.db'
        path.write_bytes(data)
        db = sqlite3.connect(path)
        before = rest(db)
        old = {}
        for page, line, d in db.execute('SELECT page, line, path FROM line_overflow'):
            old.setdefault(page, set()).add((line, d))
        db.execute('DELETE FROM line_cut WHERE edition = ?', (EDITION,))
        db.execute('DELETE FROM line_overflow')
        changed = []
        for page in range(3, 605):
            svg = lzma.decompress((pack / f'{page:03d}.svg.xz').read_bytes()).decode()
            cuts, overflow = C.svg_page_cuts_by_line(svg, fixes=C.line_fixes(EDITION, page))
            db.executemany('INSERT INTO line_cut VALUES (?,?,?,?)',
                           [(EDITION, page, j, round(y, 2)) for j, y in enumerate(cuts)])
            db.executemany('INSERT INTO line_overflow VALUES (?,?,?)',
                           [(page, line, d) for line, d in overflow])
            if set(overflow) != old.get(page, set()):
                changed.append(page)
        images = {'1405': old_edition(db, packs / 'pages-hafs-1405-qurancom-1024'),
                  'Shamarly': shamarly(db, packs / 'pages-hafs-shamarly-v1'),
                  'Shamarly boxes': shamarly_boxes(db, packs / 'pages-hafs-shamarly-v1')}
        db.commit()
        assert rest(db) == before
        assert db.execute('PRAGMA integrity_check').fetchone()[0] == 'ok'
        db.close()
        # The whole database too (not in git), which tools and tests read.
        whole = lean.DB
        lean.DB = path
        lean.cut_parts()
        whole.write_bytes(path.read_bytes())
    for name, pages in {'1441': changed, **images}.items():
        print(f'{name}: {len(pages)} pages changed:', *pages)


if __name__ == '__main__':
    main(Path(sys.argv[1]))
