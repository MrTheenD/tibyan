"""Adds Hafs reciters to the bundled content database as it is, without
building it again: their row, the source of their recitation, the verse
timing and the word pack from data/timing/<slug>/, and where each verse's
speech starts and ends. Nothing else in the database or among the word packs
changes, and the Quran text is not touched. Run it again after a merge that
took another content.db.

A reciter comes from build_content_db.RECITERS; his timing files must pass
timing_files.validate without an error. A verse without words takes its speech
from the audio (tools/.cache/audio/<id>/), or keeps the row it has.

Usage: python3 tools/add_reciters.py ID [ID ...]      # then commit assets/ and data/
"""
import hashlib
import sqlite3
import sys
from datetime import date

import build_ayah_speech
import build_content_db as c
import build_lean_content as lean
import timing_files as tf


def timing(slug, reciter):
    """(ayah_timing rows, word_timing rows) of all 114 files, checked."""
    durations = tf.durations(slug)
    for s in range(1, 115):
        doc = tf.load_json(tf.surah_path(slug, s))
        errors = [i for i in tf.validate(doc, slug, s, tf.counts_for(slug, s), durations[s])
                  if i['level'] == 'error']
        if errors:
            raise SystemExit(f'{slug} {s}: {errors[:3]}')
    return tf.reciter_rows(slug, reciter)


def speech(db, reciter, ayahs, words):
    """The ayah_speech rows: from the words, else from the sound."""
    old = {(s, a): (st, en) for s, a, st, en in db.execute(
        'SELECT surah, ayah, start_ms, end_ms FROM ayah_speech WHERE reciter = ?', (reciter,))}
    spans, windows = {}, {}
    for _, s, a, _, st, en in words:
        spans.setdefault(s, {})
        first, last = spans[s].get(a, (st, en))
        spans[s][a] = (min(first, st), max(last, en))
    for _, s, a, st, en in ayahs:
        windows.setdefault(s, []).append((a, st, en))
    rows = []
    for s, w in windows.items():
        got = build_ayah_speech.surah_rows((reciter, s, w, spans.get(s, {})))
        have = {r[2] for r in got}
        for a, st, en in w:
            if a and a not in have and (s, a) in old and st <= old[s, a][0] and old[s, a][1] <= en:
                got.append((reciter, s, a, *old[s, a]))
        rows += sorted(got)
    verses = sum(1 for r in ayahs if r[2])
    print(f'reciter {reciter}: {verses} verses, {len(words)} words, {len(rows)} speech spans')
    return rows


def packs():
    """{reciter: (file, sha256, bytes)} of the word packs there are."""
    out = {}
    for line in (lean.PACKS / 'sha256sums.txt').read_text().splitlines():
        sha, name = line.split()
        out[int(name.split('-')[1])] = (name, sha, (lean.PACKS / name).stat().st_size)
    return out


def add(db, reciter):
    """The reciter's rows; returns his word pack."""
    row = next(r for r in c.RECITERS if r[0] == reciter)
    slug = next(r['slug'] for r in tf.reciters() if r['id'] == reciter and r.get('publish'))
    ayahs, words = timing(slug, reciter)
    spoken = speech(db, reciter, ayahs, words)
    for table in ('ayah_timing', 'word_timing', 'ayah_speech'):
        db.execute(f'DELETE FROM {table} WHERE reciter = ?', (reciter,))
    db.execute('DELETE FROM reciter WHERE id = ?', (reciter,))
    source = c.reciter_source(reciter, row[4])
    if source == 24:
        db.execute('DELETE FROM source WHERE id = 24')
        db.execute('INSERT INTO source VALUES (?,?,?,?,?,?,?,?,?,?,?)',
                   c.abdulhakam_source(date.today().isoformat()))
    db.execute('INSERT INTO reciter (id, name_ar, name_en, style, folder_url, source_id) '
               'VALUES (?,?,?,?,?,?)', (*row[:5], source))
    db.executemany('INSERT INTO ayah_timing VALUES (?,?,?,?,?)', ayahs)
    db.executemany('INSERT INTO word_timing VALUES (?,?,?,?,?,?)', words)
    db.executemany('INSERT INTO ayah_speech VALUES (?,?,?,?,?)', spoken)
    db.execute('INSERT OR REPLACE INTO meta (key, value) VALUES (?, ?)',
               (f'timing_version:{slug}', str(max(1, tf.git_version(slug)))))
    data = lean.pack_bytes(db, reciter, slug)
    sha = hashlib.sha256(data).hexdigest()
    name = f'words-{reciter}-{sha[:12]}.json.gz'
    for old in lean.PACKS.glob(f'words-{reciter}-*.json.gz'):
        old.unlink()
    (lean.PACKS / name).write_bytes(data)
    db.execute('DELETE FROM word_timing WHERE reciter = ?', (reciter,))
    return name, sha, len(data)


def main():
    ids = [int(a) for a in sys.argv[1:]]
    if not ids:
        raise SystemExit(__doc__)
    db = sqlite3.connect(lean.DB)
    have = {r: p for r, p in packs().items() if r not in ids}
    for reciter in ids:
        have[reciter] = add(db, reciter)
    db.commit()
    db.execute('VACUUM')
    db.close()
    lean.write_specs(dict(sorted(have.items())))
    lean.cut_parts()


if __name__ == '__main__':
    main()
