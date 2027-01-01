"""Rows and lines of made-up pages (tools/build_line_cuts.py)."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import build_line_cuts as C  # noqa: E402

FIRST, PITCH = 20.0, 35.0


def page(counts, off=lambda k: 0.0):
    """Items of a page whose row k has counts[k] letters and as many marks
    above and below them, and the line of each."""
    items, lines = [], []
    for k, n in enumerate(counts):
        y = FIRST + k * PITCH + off(k)
        for i in range(n):
            x = 10.0 + i * 8
            for y0, y1 in ((y - 6, y + 6), (y - 15, y - 12), (y + 10, y + 13)):
                items.append(((x, y0, x + 6, y1), [(x, y0), (x + 6, y0), (x + 6, y1), (x, y1)]))
                lines.append(k)
    return items, lines


class LineCuts(unittest.TestCase):
    def check(self, *args):
        items, lines = page(*args)
        self.assertEqual(C._item_lines(items, FIRST, PITCH), lines)

    def test_full_page(self):
        self.check([30] * 15)

    def test_rows_of_few_letters(self):
        # A short last line, a surah header and a basmala.
        self.check([30] * 5 + [4, 3, 9] + [30] * 6 + [1])

    def test_empty_rows(self):
        self.check([30] * 8 + [0, 0, 5] + [0] * 4)

    def test_page_off_the_grid(self):
        self.check([30] * 15, lambda k: 9.0)
        self.check([30, 5] * 7 + [3], lambda k: -9.0)

    def test_rows_drifting_from_the_grid(self):
        self.check([12] * 15, lambda k: k - 7.0)

    def test_a_hole_goes_with_its_letter_and_a_listed_mark_with_its_line(self):
        items, lines = page([30] * 15)
        # A tall mark listed for the row above, its hole past the middle.
        def box(x0, y0, x1, y1):
            return (x0, y0, x1, y1), [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]
        y = FIRST + 3.6 * PITCH
        items += [box(300, y - 3, 306, y + 3), box(302, y + 1, 304, y + 2)]
        n = len(lines)
        self.assertEqual(C._item_lines(items, FIRST, PITCH)[n:], [4, 4])
        self.assertEqual(C._item_lines(items, FIRST, PITCH, {n: 3})[n:], [3, 3])
        self.assertEqual(C.line_fixes('hafs', 3), {})


if __name__ == '__main__':
    unittest.main()
