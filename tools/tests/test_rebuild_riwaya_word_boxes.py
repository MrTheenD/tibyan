"""The rules rebuild_riwaya_word_boxes.py cuts words by."""
import math
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import rebuild_riwaya_word_boxes as W


class RebuildWordBoxes(unittest.TestCase):
    def test_the_petals_of_a_star_and_no_other_mark(self):
        def dot(x, y):
            return (x - .9, y - .9, x + .9, y + .9)
        petals = [dot(50 + 3 * math.cos(i * math.tau / 7), 20 + 3 * math.sin(i * math.tau / 7))
                  for i in range(7)] + [dot(50, 20)]
        boxes = [dot(40, 20), *petals, (44, 10, 60, 30)]
        self.assertEqual(sorted(W.star_of(boxes, [(2, 1)] * 10, (2, 1))), list(range(1, 9)))
        self.assertEqual(W.star_of(boxes[:5], [(2, 1)] * 5, (2, 1)), [])

    def test_alone_standing_alefs_at_the_ends_of_a_word(self):
        self.assertEqual(W.alef_ends('ٱلۡأَرۡضِ'), (True, False))
        self.assertEqual(W.alef_ends('قَالُواْ'), (False, True))
        self.assertEqual(W.alef_ends('بِهَا'), (False, False))

    def test_the_number_of_contours_tells_which_word_a_letter_is_of(self):
        # Even gaps and no widths: only the counts can tell.
        row = [(30, 40, 2, False), (20, 29, 5, False), (10, 19, 3, False)]
        self.assertEqual(W.align([row], [2, 1], None, [7, 3]), [(0, 2), (2, 3)])
        self.assertEqual(W.align([row], [1, 2], None, [2, 8]), [(0, 1), (1, 3)])

    def test_a_mark_goes_over_to_the_word_that_lacks_it(self):
        right, left, mark = (20, 10, 30, 20), (8, 10, 18, 20), (18, 6, 20, 8, 0)

        def after(kinds):
            words = [[5, [right, mark], [right], 0], [5, [left], [left], 0]]
            W.trade(words, kinds)
            return [len(w[1]) for w in words]
        self.assertEqual(after([[0, 0], [1, 0]]), [1, 2])
        self.assertEqual(after([[1, 0], [0, 0]]), [2, 1])
        # What is missing is a mark below, and this one is above.
        self.assertEqual(after([[0, 0], [0, 1]]), [2, 1])

    def test_a_word_met_often_has_the_marks_it_mostly_has(self):
        def word(above, below):
            return [5, [(0, 0, 1, 1, 0)] * above + [(0, 0, 1, 1, 1)] * below, False]
        found = {(2, i): [word(*w)] for i, w in enumerate([(2, 1)] * 4 + [(3, 1)])}
        above, below = W.marks_asked(found, {v: ['بِهِ'] for v in found}, {'بِهِ': [3, 1]})
        self.assertEqual((above['بِهِ'], below['بِهِ']), (2, 1))

    def test_the_small_yaa_goes_back_to_the_word_it_ends(self):
        heh, yaa, kaf = (30, 10, 42, 20), (22, 11, 28, 16, 0), (8, 5, 21, 20)

        def after(token):
            words = [[5, [heh], [heh], 0], [5, [kaf, yaa], [kaf], 0]]
            W.small_letters([token, 'كَمَا'], words)
            return [len(w[1]) for w in words]
        self.assertEqual(after('بِهِۦ'), [2, 1])
        self.assertEqual(after('بِهِ'), [1, 2])


if __name__ == '__main__':
    unittest.main()
