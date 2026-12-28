"""Tests for timing_files: the format, the checks, and that the files give
content.db exactly the rows it had.

Run: python3 -m unittest discover -s tools/tests
"""
import gzip
import hashlib
import json
import sqlite3
import sys
import tempfile
import unittest
from pathlib import Path

TOOLS = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(TOOLS))

import timing_files as tf  # noqa: E402

CASES = json.loads((Path(__file__).parent / 'timing_cases.json').read_text(encoding='utf-8'))


def key(i):
    return f'{i["level"]}:{i["code"]}:{"" if i["verse"] is None else i["verse"]}:{i["word"] or ""}'


def have_db():
    """content.db is in Git LFS; a checkout without LFS has a pointer."""
    return tf.DB.exists() and tf.DB.read_bytes()[:15] == b'SQLite format 3'


class ValidateTest(unittest.TestCase):
    def test_shared_cases(self):
        for case in CASES['cases']:
            with self.subTest(case['name']):
                got = sorted(key(i) for i in tf.validate(
                    case['doc'], CASES['slug'], CASES['surah'], case.get('counts', CASES['counts']), case['duration_ms']))
                self.assertEqual(got, case['expect'])

    def test_riwaya_words_are_counted_as_the_riwaya(self):
        counts = tf.counts_for('douri-husary-121', 1)
        self.assertEqual(counts, [4, 2, 3, 4, 3, 4, 5])
        verses = []
        start = 0
        for a, n in enumerate(counts, start=1):
            words = [[k, start + (k - 1) * 200, start + (k - 1) * 200 + 150] for k in range(1, n + 1)]
            verses.append([a, start, start + n * 200, words])
            start += n * 200
        doc = {'format': 1, 'reciter': 'douri-husary-121', 'surah': 1, 'verses': verses}
        got = [i for i in tf.validate(doc, 'douri-husary-121', 1, counts) if i['level'] == 'error']
        self.assertEqual(got, [])
        # A riwaya's words must be that riwaya's own count: a Hafs-flavoured
        # 7-word first verse is rejected for al-Duri (4 words).
        bad = json.loads(json.dumps(doc))
        bad['verses'][0][3].append([5, 800, 950])
        got = [i for i in tf.validate(bad, 'douri-husary-121', 1, counts) if i['level'] == 'error']
        self.assertEqual([i['code'] for i in got], ['words_partial'])


class FilesTest(unittest.TestCase):
    def test_every_published_file_is_canonical_and_valid(self):
        for slug in tf.published():
            durations = tf.durations(slug)
            files = sorted((tf.DATA / slug).glob('[0-9][0-9][0-9].json'))
            self.assertTrue(files, slug)
            for path in files:
                text = path.read_text(encoding='utf-8')
                doc = json.loads(text)
                self.assertEqual(text, tf.dumps(doc), path.name)
                known = tf.known_errors()
                errors = [i for i in tf.validate(doc, slug, doc['surah'], tf.counts_for(slug, doc['surah']),
                                                 durations.get(doc['surah']))
                          if i['level'] == 'error'
                          and (slug, doc['surah'], i['verse'], i['word'], i['code']) not in known]
                self.assertEqual(errors, [], f'{slug}/{path.name}: errors not in known_errors.json')

    def test_only_publishable_reciters_have_files(self):
        listed = {r['slug']: r for r in tf.reciters()}
        self.assertEqual(len(listed), len(tf.reciters()), 'slugs are unique')
        for d in tf.DATA.iterdir():
            if d.is_dir():
                r = listed.get(d.name)
                self.assertIsNotNone(r, d.name)
                self.assertEqual(r['licence'], 'publishable', d.name)
                self.assertTrue(r['publish'], d.name)
        for r in listed.values():
            if r['publish']:
                self.assertEqual(r['licence'], 'publishable', r['slug'])
                self.assertTrue((tf.DATA / r['slug'] / 'audio.json').exists(), r['slug'])

    def test_check_marks_old_errors_and_changes(self):
        with tempfile.TemporaryDirectory() as base:
            rel = 'data/timing/sudais/001.json'
            (Path(base) / rel).parent.mkdir(parents=True)
            doc = tf.load_json(tf.REPO / rel)
            changed = json.loads(json.dumps(doc))
            # verse 2's first word (verse 0, the opening, may come first)
            second = next(v for v in changed['verses'] if v[0] == 2)
            second[3][0][2] += 10
            (Path(base) / rel).write_text(tf.dumps(changed), encoding='utf-8')
            r = tf.check_file(rel, base)
            self.assertEqual(r['changed_verses'], [2])
            self.assertEqual(r['changed_words'], 1)

    def test_pack_is_deterministic_and_complete(self):
        with tempfile.TemporaryDirectory() as out:
            m1 = tf.pack(out, versions={s: 7 for s in tf.published()})
            m2 = tf.pack(out, versions={s: 7 for s in tf.published()})
            self.assertEqual(m1, m2)
            for e in m1['reciters']:
                data = (Path(out) / e['file']).read_bytes()
                self.assertEqual(hashlib.sha256(data).hexdigest(), e['sha256'])
                body = json.loads(gzip.decompress(data))
                self.assertEqual(body['version'], 7)
                self.assertEqual(len(body['surahs']), len(list((tf.DATA / e['slug']).glob('[0-9]*.json'))))


class FixTest(unittest.TestCase):
    """fix_doc: the known source errors fixed without listening."""

    @staticmethod
    def doc(verses):
        return {'format': 1, 'reciter': 't', 'surah': 1, 'verses': verses}

    def test_point_word_overlap_within_a_frame(self):
        doc = self.doc([[1, 1000, 3000, [[1, 1000, 1500], [2, 1600, 1601], [3, 1590, 2900]]]])
        fixed, fixes = tf.fix_doc(doc)
        self.assertEqual(fixed['verses'][0][3], [[1, 1000, 1500], [2, 1600, 1601], [3, 1601, 2900]])
        self.assertEqual(fixes, [(1, 3, 'word_overlap', 1590, 1601)])
        self.assertEqual(doc['verses'][0][3][2][1], 1590, 'the input is not changed')
        self.assertEqual(tf.validate(fixed, 't', 1, [3], None), [])

    def test_larger_overlaps_and_real_words_are_left(self):
        for words in ([[1, 1000, 1500], [2, 1600, 1601], [3, 1580, 2900]],   # 21 ms: listen
                      [[1, 1000, 1610], [2, 1600, 2900]]):                    # not a point word
            fixed, fixes = tf.fix_doc(self.doc([[1, 1000, 3000, words]]))
            self.assertEqual(fixes, [])
            self.assertEqual(fixed['verses'][0][3], words)

    def test_last_verse_past_the_audio_end(self):
        fixed, fixes = tf.fix_doc(self.doc([[1, 0, 1000, []], [2, 1000, 2800, []]]), duration_ms=2000)
        self.assertEqual(fixed['verses'][1], [2, 1000, 2000, []])
        self.assertEqual(fixes, [(2, None, 'verse_duration', 2800, 2000)])
        # A second or more past the end, or words past it: measured on another file.
        for verses, duration in (([[1, 0, 1000, []], [2, 1000, 3000, []]], 2000),
                                 ([[1, 0, 2800, [[1, 0, 1000], [2, 1000, 2700]]]], 2000)):
            self.assertEqual(tf.fix_doc(self.doc(verses), duration)[1], [])

    def test_fixes_in_the_files_touch_only_known_errors(self):
        # The fixes are not applied to the files yet: content.db must be
        # rebuilt with them in the same commit (docs/TIMING.md, fix-known).
        known = tf.known_errors()
        for slug, surah in sorted({(e[0], e[1]) for e in known}):
            doc = tf.load_json(tf.surah_path(slug, surah))
            duration = tf.durations(slug).get(surah)
            fixed, fixes = tf.fix_doc(doc, duration)
            for verse, word, code, _, _ in fixes:
                self.assertIn((slug, surah, verse, word, code), known, (slug, surah))
            self.assertEqual(tf.fix_doc(fixed, duration)[1], [], (slug, surah))


@unittest.skipUnless(have_db(), 'content.db not fetched (git lfs pull)')
class ContentDbTest(unittest.TestCase):
    """The files are the source of truth: build_content_db.py puts their
    rows in, and they must be the rows the database already has."""

    def setUp(self):
        self.db = sqlite3.connect(f'file:{tf.DB}?mode=ro', uri=True)

    def tearDown(self):
        self.db.close()

    def shipped_words(self, reciter_id):
        packs = list((TOOLS.parent / 'data' / 'word_timing_packs').glob(
            f'words-{reciter_id}-*.json.gz'))
        self.assertLessEqual(len(packs), 1, reciter_id)
        embedded = self.db.execute(
            'SELECT * FROM word_timing WHERE reciter = ? ORDER BY surah, ayah, word',
            (reciter_id,)).fetchall()
        if not packs:
            return embedded
        self.assertEqual(embedded, [], reciter_id)
        with gzip.open(packs[0], 'rt', encoding='utf-8') as stream:
            pack = json.load(stream)
        self.assertEqual(pack['reciter_id'], reciter_id)
        return sorted(
            (reciter_id, int(surah), ayah, word, start, end)
            for surah, verses in pack['surahs'].items()
            for ayah, _, _, words in verses
            for word, start, end in words
        )

    def test_rows_are_identical(self):
        for slug, r in tf.published().items():
            ayahs, words = tf.reciter_rows(slug, r['id'])
            db_ayahs = self.db.execute('SELECT * FROM ayah_timing WHERE reciter = ? ORDER BY surah, ayah',
                                       (r['id'],)).fetchall()
            self.assertEqual(sorted(ayahs), db_ayahs, slug)
            self.assertEqual(sorted(words), self.shipped_words(r['id']), slug)

    def test_apply_keeps_the_rows(self):
        mem = sqlite3.connect(':memory:')
        self.db.backup(mem)
        done = tf.apply(mem)
        self.assertIn('sudais', done)
        for slug in done:
            reciter_id = tf.published()[slug]['id']
            applied = mem.execute(
                'SELECT * FROM word_timing WHERE reciter = ? ORDER BY surah, ayah, word',
                (reciter_id,)).fetchall()
            self.assertEqual(self.shipped_words(reciter_id), applied, slug)
        version = mem.execute("SELECT value FROM meta WHERE key = 'timing_version:sudais'").fetchone()
        self.assertIsNotNone(version)
        mem.close()

    def test_verse_words_match_word_boxes(self):
        counts = tf.verse_words()
        for s, a, n in self.db.execute('SELECT surah, ayah, COUNT(*) FROM word_box GROUP BY surah, ayah'):
            self.assertEqual(counts[s][a - 1], n, (s, a))
        self.assertEqual(sum(len(c) for c in counts.values()), 6236)

    def test_editor_words_are_the_app_words(self):
        counts = tf.verse_words()
        for s, a, text in self.db.execute('SELECT surah, number, display_text FROM ayah'):
            words, number = tf._display_words(text)
            self.assertEqual(len(words), counts[s][a - 1], (s, a))
            # Nothing added or dropped but the separators and the hizb sign.
            rebuilt = ' '.join(words)
            self.assertEqual(rebuilt.replace(' ', ''),
                             text[:len(text) - len(number) - 1].replace(' ', '').replace(' ', '')
                             .replace(tf.HIZB, ''), (s, a))


if __name__ == '__main__':
    unittest.main()


class GuideTest(unittest.TestCase):
    def test_guide_page_has_the_document_text_and_pictures(self):
        md = tf.GUIDE.read_text(encoding='utf-8')
        page = tf.guide_html(md)
        for line in md.splitlines():
            if line.startswith('### '):
                self.assertIn(tf._inline(line[4:]), page)
        self.assertEqual(page.count('id="step-'), 13)
        for src in __import__('re').findall(r'src="([^"]+)"', page):
            self.assertTrue((tf.EDITOR / src).exists(), src)


class PlayedCopyTest(unittest.TestCase):
    """What differs between a recitation's source and what is played or said."""

    def test_times_after_the_cut_move_back_by_its_length(self):
        try:
            import build_published_timing as p
        except ImportError as e:
            self.skipTest(str(e))
        at, length = p.cuts('naina')[12]
        rows = [[49, 1000, at + length + 300, [[1, 1100, at - 1000]]],
                [50, at + length + 300, at + length + 9000, [[1, at + length + 400, at + length + 900]]]]
        self.assertEqual(p.without(rows, at, length), [
            [49, 1000, at + 300, [[1, 1100, at - 1000]]],
            [50, at + 300, at + 9000, [[1, at + 400, at + 900]]]])
        with self.assertRaises(AssertionError):
            p.without([[1, 0, at + 9000, [[1, at - 10, at + 200]]]], at, length)

    def test_times_after_a_replaced_span_move_on_and_its_verse_has_its_own(self):
        try:
            import build_published_timing as p
        except ImportError as e:
            self.skipTest(str(e))
        new = {'at': 5000, 'later': 300, 'words': {'2': [[1, 4100, 5200]]}}
        self.assertEqual(p.replaced([[1, 0, 4000, [[1, 10, 3900]]], [2, 4000, 5100, [[1, 4100, 4900]]],
                                     [3, 5100, 9000, [[1, 5200, 8000]]]], new), [
            [1, 0, 4000, [[1, 10, 3900]]], [2, 4000, 5400, [[1, 4100, 5200]]],
            [3, 5400, 9300, [[1, 5500, 8300]]]])
