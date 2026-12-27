import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import take_print_vectors as T  # noqa: E402


def oblong(x0, y0, x1, y1):
    return [('M', (x0, y0)), ('L', (x1, y0)), ('L', (x1, y1)), ('L', (x0, y1))]


class Vectors(unittest.TestCase):
    def test_a_madd_is_no_line(self):
        self.assertTrue(T.flat_line(oblong(0, 0, 30, 1)))
        self.assertFalse(T.flat_line([('M', (0, 1)), ('L', (4, 0)), ('L', (9, .8)), ('L', (5, 1.5))]))

    def test_a_line_belongs_to_the_row_over_it(self):
        letter = oblong(100, 90, 110, 110)
        page = dict(page=9, ink=[('text', False, [letter]), ('text', False, [oblong(100, 130, 110, 150)]),
                                 ('red', False, [oblong(90, 121, 120, 122)])])
        line, _ = T.lines_of(page, [100, 140])
        self.assertEqual(line, {(0, 0): 0, (1, 0): 1, (2, 0): 0})

    def test_white_over_a_letter_is_an_opening(self):
        body, patch = oblong(0, 0, 20, 20), oblong(5, 5, 9, 9)
        ink, holes = [('red', False, [body], 0), ('red', False, [patch], 1)], {}
        self.assertTrue(T.cut(ink, [list(patch)], holes))
        self.assertEqual(len(ink), 1)
        _, _, subs, _ = T.opened(ink[0], holes[0])
        self.assertNotEqual(T.turn(subs[0]), T.turn(subs[1]))
        self.assertFalse(T.cut(ink, [oblong(50, 50, 52, 52)], holes))
        self.assertTrue(T.bare(ink, [oblong(50, 50, 52, 52)]))
        self.assertFalse(T.bare(ink, [oblong(15, 15, 25, 25)]))

    def test_white_over_a_letter_drawn_twice_opens_both(self):
        ink, holes = [('red', False, [oblong(0, 0, 20, 20)], k) for k in (0, 1)], {}
        self.assertTrue(T.cut(ink, [oblong(5, 5, 9, 9)], holes))
        self.assertEqual(sorted(holes), [0, 1])

    def test_openings_over_one_another_stay_open(self):
        e = ('text', False, [oblong(0, 0, 20, 20)], 0)
        _, _, subs, _ = T.opened(e, [oblong(5, 5, 10, 10), oblong(8, 8, 14, 14)])
        inside = lambda x, y: sum((1 if T.turn(c) else -1) * (  # noqa: E731
            T.cv2.pointPolygonTest(T.flat(c).astype('float32'), (x, y), False) > 0) for c in subs)
        self.assertEqual([bool(inside(x, x)) for x in (2, 6, 9, 12, 18)], [True, False, False, False, True])

    def test_a_shade_off_keeps_its_own_colour(self):
        self.assertEqual(T.shade((1, 0, 0)), 'red')
        self.assertEqual(T.shade((1, .03, 0)), '#ff0800')
        self.assertEqual(T.shade((.14, .12, .13)), 'text')
        self.assertIsNone(T.shade((.98, .56, 0)))
        self.assertIsNone(T.shade((1, 1, 1)))

    def test_a_line_stops_at_the_marker_over_it(self):
        m = dict(y=0, caps=[(None, None, [oblong(10, -5, 20, 5)], 0)], rings=[])
        a, b = T.parted(oblong(0, 0, 30, 1), [m])
        self.assertAlmostEqual(T.box(a)[2], 10, delta=.1)
        self.assertAlmostEqual(T.box(b)[0], 20, delta=.1)


if __name__ == '__main__':
    unittest.main()
