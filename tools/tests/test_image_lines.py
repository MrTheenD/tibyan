import sys
import unittest
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import image_lines as I  # noqa: E402


def page(shapes, size=(200, 700)):
    """Labels and boxes of filled rectangles (x0, y0, x1, y1)."""
    labels = np.zeros(size, dtype=int)
    for k, (x0, y0, x1, y1) in enumerate(shapes, 1):
        labels[y0:y1, x0:x1] = k
    return labels, [(0, 0, 0, 0), *shapes]


class ImageLines(unittest.TestCase):
    def test_ink_past_its_band_is_given_to_its_line(self):
        # A dot of line 1 above the cut at 100, and a tail of line 0 below it.
        labels, boxes = page([(10, 90, 16, 96), (50, 60, 60, 120)])
        self.assertEqual(I.overflow(labels, boxes, [0, 1, 0], [0, 100, 200]),
                         [(1, 10, 90, 16, 96), (0, 50, 100, 60, 120)])

    def test_rectangles_never_hold_the_ink_of_another_line(self):
        # An L of line 0 round a dot of line 1.
        labels, boxes = page([(10, 100, 40, 130), (22, 104, 28, 110)])
        labels[100:116, 14:40][labels[100:116, 14:40] == 1] = 0
        lines = [0, 0, 1]
        rects = [r[1:] for r in I.overflow(labels, boxes, lines, [0, 100, 200])]
        drawn = np.zeros(labels.shape, dtype=bool)
        for x0, y0, x1, y1 in rects:
            drawn[y0:y1, x0:x1] = True
        self.assertTrue(drawn[labels == 1].all())
        self.assertFalse(drawn[labels == 2].any())

    def test_a_mark_touching_a_surah_frame_is_taken_off_it(self):
        labels, boxes = page([(20, 50, 680, 130)])
        labels[40:50, 300:306] = 1
        boxes[1] = (20, 40, 680, 130)
        labels, boxes = I.free_of_frame(labels, boxes)
        self.assertEqual(boxes[1:], [(20, 50, 680, 130), (300, 40, 306, 50)])
        self.assertTrue((labels[40:50, 300:306] == 2).all())


if __name__ == '__main__':
    unittest.main()
