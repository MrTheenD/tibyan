"""The corrected 1441 word boxes are in the bundled database, on the word's
own page and row, and no word's box spans two rows."""
import sqlite3
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / 'tools'))
import correct_word_boxes as C  # noqa: E402

DB = ROOT / 'assets/db/content.db'


@unittest.skipUnless(DB.exists() and DB.stat().st_size > 1e6, 'needs content.db')
class WordBoxFixes(unittest.TestCase):
    def setUp(self):
        self.db = sqlite3.connect(f'file:{DB}?mode=ro', uri=True)

    def tearDown(self):
        self.db.close()

    def test_in_the_database(self):
        have = {(s, a, w): r for s, a, w, *r in self.db.execute(
            'SELECT surah, ayah, word, page, x0, y0, x1, y1 FROM word_box')}
        self.assertEqual(len(have), 77430)
        for word, box in C.fixes().items():
            self.assertEqual(tuple(have[word]), box, word)

    def test_one_row_high(self):
        # A line's pitch is 357.5 of these units; the tallest word with its
        # marks is less than a pitch and a half.
        for word, (_, x0, y0, x1, y1) in C.fixes().items():
            self.assertLess(y1 - y0, 500, word)

    def test_3_153(self):
        # Its first words were each boxed with the next one's letters.
        x = [C.fixes()[3, 153, w][1::2] for w in (1, 2, 3, 4)]
        for right, left in zip(x, x[1:]):
            self.assertGreater(right[0], left[1] - 60)


if __name__ == '__main__':
    unittest.main()
