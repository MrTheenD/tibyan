"""Tests for build_word_grammar: the word alignment, and that the bundled
files have a place for each of our words.

Run: python3 -m unittest discover -s tools/tests
"""
import gzip
import json
import sys
import unittest
from pathlib import Path

TOOLS = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(TOOLS))

import build_word_grammar as g  # noqa: E402


class Align(unittest.TestCase):
    # Made-up letters, not verse text.
    def test_same_words(self):
        self.assertEqual(g.align(['سَسۡ', 'ٱصٌ۩'], ['سَسْ', 'ٱصٌ']), [0, 1])

    def test_one_sound_written_two_ways_is_the_same(self):
        for ours, source in (('سٞ', 'سٌ'), ('سُۢ', 'سٌ'), ('سِۭۚ', 'سٍ'), ('سَا\u0653', 'سَا'),
                             ('سُهُۥ', 'سُهُ'), ('سأٓص', 'سءَاص'), ('سِـُٔ', 'سِءُ'),
                             ('سىٰ', 'سيٰ')):
            self.assertEqual(g.sounds(ours), g.sounds(source), ours)

    def test_other_vowels_are_never_matched(self):
        self.assertEqual(g.align(['سَ', 'رُ', 'نِ'], ['سَ', 'رَ', 'نِ']), [0, None, 2])
        for ours, source in (('سٰص', 'سص'), ('سّص', 'سص'), ('ٱس', 'اس'), ('سٞ', 'سٍ')):
            self.assertNotEqual(g.sounds(ours), g.sounds(source), ours)

    def test_a_word_the_source_splits_has_none_and_the_rest_keep_theirs(self):
        self.assertEqual(g.align(['ك', 'مال', 'ر', 'ن'], ['ك', 'ما', 'ل', 'ر', 'ن']),
                         [0, None, 3, 4])

    def test_words_the_source_joins_have_none(self):
        self.assertEqual(g.align(['ك', 'ما', 'ل', 'ر'], ['ك', 'مال', 'ر']),
                         [0, None, None, 2])

    def test_other_letters_are_never_matched(self):
        self.assertEqual(g.align(['ك', 'س', 'ر'], ['ك', 'ص', 'ر']), [0, None, None])
        self.assertEqual(g.align(['ك', 'ر'], ['ر']), [None, None])

    def test_the_word_an_entry_names(self):
        self.assertTrue(g.quoted_word_fits('{سَس}: x', 'وَسَس'))
        self.assertFalse(g.quoted_word_fits('{صَس}: x', 'وَسَس'))
        self.assertIsNone(g.quoted_word_fits('(x): y', 'وَسَس'))


class RestsOn(unittest.TestCase):
    def rests(self, *verses):
        """What rests_on() says of a surah of [verses], each [(word, i'rab)]."""
        text, irab = {}, {}
        for a, verse in enumerate(verses, 1):
            for w, (t, i) in enumerate(verse, 1):
                text[2, a, w], irab[2, a, w] = t, i
        out, nowhere = g.rests_on(text, irab)
        return {a: sorted(o) for (_, a), o in out.items() if o}, len(nowhere)

    def test_the_verse_before_unless_it_starts_anew(self):
        self.assertEqual(self.rests([('سَبَب', 'مبتدأ.')], [('ضَرَب', 'فعل ماض.')],
                                    [('جَلَس', '(الواو) حرف استئناف، وفعل ماض.')],
                                    [('كَتَب', 'فعل ماض.')]), ({2: [1], 4: [3]}, 0))

    def test_a_verse_that_goes_on_rests_on_what_the_one_before_rests_on(self):
        self.assertEqual(self.rests([('سَبَب', 'مبتدأ.')], [('ضَرَب', 'فعل ماض.')],
                                    [('جَلَس', 'نعت مجرور.')]), ({2: [1], 3: [1, 2]}, 0))

    def test_a_word_named_from_another_verse(self):
        new = 'حرف استئناف.'
        self.assertEqual(self.rests([('سَبَبٌ', new)], [('ضَرَبَ', new)],
                                    [('جَلَسَ', new), ('كِتَابٌ', 'معطوف على ﴿سبب﴾.')]),
                         ({3: [1, 2]}, 0))
        # Its own word, a part of it, a meaning, and a name that is nowhere.
        self.assertEqual(self.rests([('سَبَبٌ', new)], [
            ('جَلَسَ', new), ('كِتَابٌ', '﴿سبب﴾ خبر ﴿جلس﴾ بمعنى ﴿سبب﴾، نعت لـ﴿قمر﴾.')]), ({}, 1))
        # The same word again is the other one.
        self.assertEqual(self.rests([('سَبَبٌ', new)],
                                    [('جَلَسَ', new), ('سَبَبٌ', 'بدل من ﴿سبب﴾.')]), ({2: [1]}, 0))

    def test_a_third_counts_the_ones_before(self):
        new = 'حرف استئناف.'
        self.assertEqual(self.rests([('سَبَبٌ', new)], [('ضَرَبَ', new)], [('قَمَرٌ', new)],
                                    [('كِتَابٌ', 'خبر ثالث.')]), ({4: [2, 3]}, 0))


@unittest.skipUnless(g.CONTENT.exists() and g.CONTENT.read_bytes()[:15] == b'SQLite format 3',
                     'content.db is a Git LFS pointer here')
class Bundled(unittest.TestCase):
    def test_every_word_has_its_place_and_only_three_have_no_entry(self):
        ours, none = g.read_ours(), []
        for surah in range(1, 115):
            d = json.loads(gzip.decompress((g.OUT / f'{surah:03}.json.gz').read_bytes()))
            for a, row in d['verses'].items():
                words = ours.pop((surah, int(a)))
                self.assertEqual(len(row), 2 * len(words), f'{surah}:{a}')
                for n in range(len(words)):
                    i, s = row[2 * n:2 * n + 2]
                    if i < 0 or s < 0:
                        none.append((surah, int(a), n + 1))
                    else:
                        d['irab'][i], d['sarf'][s]
        self.assertEqual(ours, {})
        self.assertEqual(none, [(2, 72, 4), (27, 20, 4), (36, 22, 1)])

    def test_verses_that_rest_on_far_ones(self):
        def rests(surah, ayah):
            d = json.loads(gzip.decompress((g.OUT / f'{surah:03}.json.gz').read_bytes()))
            return d['rests'].get(str(ayah), [])
        for surah, ayah, on in ((90, 15, 14), (70, 17, 16), (53, 38, 36), (56, 34, 28),
                                (23, 61, 57), (27, 87, 83), (44, 56, 51), (54, 6, 7),
                                (88, 13, 10), (92, 7, 5), (114, 3, 1)):
            self.assertIn(on, rests(surah, ayah), f'{surah}:{ayah}')
        self.assertEqual(rests(1, 2), [])


if __name__ == '__main__':
    unittest.main()
