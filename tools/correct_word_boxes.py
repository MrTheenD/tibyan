"""Words of the new Hafs edition (1441) whose box build_word_boxes.py gave
to a neighbour's letters, or drew short of their own, or across another row:
their boxes by the ink that is theirs.

`word_box_fixes.json` holds them, {"surah:ayah:word": [page, x0, y0, x1, y1]}
in the table's own units. A fix is there only where the ink was found to
spell the word: each of its joined runs of letters has the size it has in
that word elsewhere, none is missing and none is left over; or, for 146 of
them with letters of a rarer size, where each was looked at on the page.
build_content_db.py applies them; run here, they are put in the bundled
database (assets/content_db), and every other row and table is checked to be
as it was.

Usage: python3 tools/correct_word_boxes.py [copy.db]
       with a path, the database is written there and nothing else changes.
"""
import hashlib
import json
import sqlite3
import sys
import tempfile
from pathlib import Path

FIXES = Path(__file__).resolve().parent / 'word_box_fixes.json'
MADE = ('x0', 'y0', 'x1', 'y1')


def fixes():
    return {tuple(map(int, k.split(':'))): tuple(v)
            for k, v in json.loads(FIXES.read_text()).items()}


def apply(db):
    """Sets the boxes. Returns how many changed."""
    n = 0
    for (surah, ayah, word), (page, *box) in fixes().items():
        found = db.execute('SELECT page, x0, y0, x1, y1 FROM word_box WHERE surah = ? AND ayah = ? AND word = ?',
                           (surah, ayah, word)).fetchone()
        assert found and found[0] == page, (surah, ayah, word)
        assert box[0] < box[2] and box[1] < box[3], (surah, ayah, word)
        if list(found[1:]) != box:
            db.execute('UPDATE word_box SET x0 = ?, y0 = ?, x1 = ?, y1 = ? WHERE surah = ? AND ayah = ? AND word = ?',
                       (*box, surah, ayah, word))
            n += 1
    return n


def rest(db):
    """A hash of each table, of word_box without the corrected boxes, and the schema."""
    fixed = set(fixes())
    out = {'schema': db.execute('SELECT type, name, sql FROM sqlite_master ORDER BY name').fetchall(),
           'user_version': db.execute('PRAGMA user_version').fetchone()}
    for (name,) in db.execute("SELECT name FROM sqlite_master WHERE type = 'table'").fetchall():
        h = hashlib.sha256()
        columns = [c[1] for c in db.execute(f'PRAGMA table_info("{name}")')]
        for row in db.execute(f'SELECT * FROM "{name}"'):
            if name == 'word_box':
                r = dict(zip(columns, row))
                if (r['surah'], r['ayah'], r['word']) in fixed:
                    row = tuple(v for c, v in r.items() if c not in MADE)
            h.update(repr(row).encode())
        out[name] = h.hexdigest()
    return out


def main(copy=None):
    import build_lean_content as lean
    manifest = json.loads((lean.PARTS / 'manifest.json').read_text())
    data = b''.join((lean.PARTS / p).read_bytes() for p in manifest['parts'])
    assert hashlib.sha256(data).hexdigest() == manifest['sha256']
    with tempfile.TemporaryDirectory() as folder:
        path = Path(folder) / 'content.db'
        path.write_bytes(data)
        db = sqlite3.connect(path)
        before = rest(db)
        changed = apply(db)
        db.commit()
        assert rest(db) == before
        assert db.execute('PRAGMA integrity_check').fetchone()[0] == 'ok'
        db.close()
        data = path.read_bytes()
        if copy:
            Path(copy).write_bytes(data)
        else:
            whole = lean.DB
            lean.DB = path
            lean.cut_parts()
            whole.write_bytes(data)
    print(f'{changed} boxes changed, {len(before) - 2} tables otherwise as they were; '
          f'sha256 {hashlib.sha256(data).hexdigest()}')


if __name__ == '__main__':
    main(*sys.argv[1:])
