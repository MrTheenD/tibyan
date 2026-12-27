"""The limits of tools/prepare_fajr_adhan.py: what it refuses, and that the
app's scene stays open longer than the longest file it lets through.

Run: python3 -m unittest tools/tests/test_prepare_fajr_adhan.py
"""
import re
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / 'tools'))

import prepare_fajr_adhan as fajr  # noqa: E402


class Limits(unittest.TestCase):
    def test_a_full_adhan_longer_than_4_45_is_refused(self):
        fajr.check_length('gazy full', 254.2)
        fajr.check_length('fajr_full.m4a', 285)
        for name in ('gazy full', 'fajr_full.m4a'):
            with self.assertRaises(SystemExit):
                fajr.check_length(name, 285.1)

    def test_the_scene_stays_longer_than_the_longest_file_allowed(self):
        dart = (ROOT / 'lib/features/prayer/presentation/adhan_screen.dart').read_text('utf-8')
        minutes = int(re.search(r'maxShown = Duration\(minutes: (\d+)\)', dart).group(1))
        self.assertGreaterEqual(minutes * 60 - fajr.MAX_FULL_S, 15)

    def test_a_notification_cut_over_30_s_is_refused(self):
        fajr.check_length('fajr_short.caf', 30)
        with self.assertRaises(SystemExit):
            fajr.check_length('fajr_short.caf', 30.1)

    def test_every_cut_of_the_table_fits_in_30_s(self):
        for slug, (_, phrases) in fajr.RECORDINGS.items():
            spoken = sum(b - a for a, b in phrases)
            total = (spoken + fajr.GAP_S * (len(phrases) - 1)
                     + fajr.LEAD_S + fajr.TAIL_S)
            self.assertLessEqual(total, fajr.MAX_SHORT_S, slug)
            for (_, end), (start, _) in zip(phrases, phrases[1:]):
                self.assertLess(end, start, slug)

    def test_the_table_is_the_muezzins_the_app_marks(self):
        dart = (ROOT / 'lib/features/prayer/data/adhan_catalog.dart').read_text('utf-8')
        marked = re.findall(r"Muezzin\(\s*'(\w+)',[^()]*hasFajr: true", dart)
        self.assertEqual(sorted(marked), sorted(fajr.RECORDINGS))

    def test_the_gain_reaches_the_usual_adhan_unless_the_peak_forbids(self):
        self.assertEqual(fajr.gain_for(-20, -10, -12), 8)
        self.assertEqual(fajr.gain_for(-20, -4, -12), 2.5)
        self.assertEqual(fajr.gain_for(-5, 0, -12), -7)

    def test_files_already_made_are_never_written_over(self):
        with tempfile.TemporaryDirectory() as tmp:
            done = Path(tmp, 'fajr_short.m4a')
            done.write_bytes(b'approved')
            with self.assertRaises(SystemExit) as refused:
                fajr.prepare('gazy', Path(tmp, 'gazy.mp3'), Path(tmp))
            self.assertIn('already there', str(refused.exception))
            self.assertEqual(done.read_bytes(), b'approved')


if __name__ == '__main__':
    unittest.main()
