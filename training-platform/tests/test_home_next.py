"""The home page and the reader API behind it."""
from __future__ import annotations

import sys
import tempfile
import unittest
from pathlib import Path

from fastapi.testclient import TestClient

from app import quran_site
from app.config import settings
from app.main import app

REPO = Path(__file__).resolve().parents[2]
CONTENT = REPO / "assets" / "db" / "content.db"
ROOT = "https://altibyan.app"


def _clear():
    for f in (quran_site.surahs, quran_site.reciters, quran_site.credits, quran_site.surah,
              quran_site.tafsir, quran_site.timing, quran_site.words, quran_site.basmala):
        f.cache_clear()


@unittest.skipUnless(CONTENT.is_file(), "the app content database is not in this checkout")
class ReaderTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        sys.path.insert(0, str(REPO / "training-platform" / "tools"))
        import build_site_quran

        cls.tmp = tempfile.TemporaryDirectory()
        cls.old = settings.quran_db_path
        settings.quran_db_path = str(build_site_quran.build(CONTENT, Path(cls.tmp.name) / "q.db"))
        _clear()
        cls.c = TestClient(app, base_url=ROOT)

    @classmethod
    def tearDownClass(cls):
        settings.quran_db_path = cls.old
        _clear()
        cls.tmp.cleanup()

    def test_page_has_a_working_reader_and_is_not_indexed(self):
        for path in ("/", "/en/"):
            html = self.c.get(path).text
            self.assertIn('data-reader', html, path)
            self.assertNotIn('name="robots" content="noindex"', html, path)
            self.assertEqual(html.count('class="x-ayah"'), 7, path)  # Al-Fatiha, rendered on the server
            self.assertIn('data-reciter="1"', html, path)
            self.assertIn("play.google.com/store/apps/details?id=app.tibyan.tibyan", html, path)
            self.assertIn("apps.apple.com/app/id6818990351?platform=mac", html, path)  # the Mac App Store is live (2 Dec 2026)
            self.assertIn('href="https://apps.apple.com/app/id6818990351"', html, path)  # iPhone: live since 7 Dec 2026

    def test_preview_address_redirects_home(self):
        r = TestClient(app, base_url=ROOT).get("/next", follow_redirects=False)
        self.assertEqual((r.status_code, r.headers["location"]), (301, "https://altibyan.app/"))

    def test_surah_is_verbatim_from_the_app_database(self):
        import sqlite3

        d = self.c.get("/api/quran/surah/112").json()
        src = sqlite3.connect(CONTENT)
        want = [r[0] for r in src.execute("SELECT display_text FROM ayah WHERE surah = 112 ORDER BY number")]
        first = src.execute("SELECT display_text FROM ayah WHERE surah = 1 AND number = 1").fetchone()[0]
        self.assertEqual([a["t"] for a in d["ayahs"]], want)
        self.assertTrue(first.startswith(d["basmala"]))
        self.assertEqual(len(first) - len(d["basmala"]), 2)  # only the space and the verse mark are left out
        self.assertIsNone(self.c.get("/api/quran/surah/1").json()["basmala"])
        self.assertIsNone(self.c.get("/api/quran/surah/9").json()["basmala"])
        self.assertEqual(self.c.get("/api/quran/surah/115").status_code, 404)

    def test_word_timings_are_copied_verbatim(self):
        import sqlite3

        src = sqlite3.connect(CONTENT)
        want = [list(r) for r in src.execute(
            "SELECT ayah, word, start_ms, end_ms FROM word_timing WHERE reciter = 15 AND surah = 1 "
            "ORDER BY ayah, word")]
        self.assertTrue(want)
        r = self.c.get("/api/quran/timing/15/1")
        self.assertEqual(r.json()["words"], want)
        self.assertIn("max-age", r.headers["cache-control"])
        # words never run backwards and sit inside their verse
        verses = {a[0]: a for a in r.json()["ayahs"]}
        for a, _, t0, t1 in want:
            self.assertLess(t0, t1)
            self.assertTrue(verses[a][1] <= t0 and t1 <= verses[a][2] + 1, (a, t0, t1))

    def test_tafsir_timing_and_search(self):
        import sqlite3

        src = sqlite3.connect(CONTENT)
        want = src.execute("SELECT text FROM commentary WHERE source_id = 7 AND surah = 2 AND ayah = 255").fetchone()[0]
        self.assertEqual(self.c.get("/api/quran/tafsir/2/255").json()["text"], want)
        self.assertEqual(self.c.get("/api/quran/tafsir/2/999").status_code, 404)
        t = self.c.get("/api/quran/timing/1/112").json()
        self.assertTrue(t["url"].endswith("/112.mp3"))
        self.assertEqual([a[0] for a in t["ayahs"]][-4:], [1, 2, 3, 4])
        self.assertEqual(self.c.get("/api/quran/timing/999/1").status_code, 404)
        self.assertIn("words", t)
        hits = self.c.get("/api/quran/search", params={"q": "الصَّابِرِينَ"}).json()
        self.assertEqual(hits["q"], "الصابرين")
        self.assertTrue(hits["results"] and all("name_ar" in r for r in hits["results"]))
        self.assertEqual(self.c.get("/api/quran/search", params={"q": "ا"}).json()["results"], [])

    def test_missing_database_hides_the_reader(self):
        keep, settings.quran_db_path = settings.quran_db_path, "/nonexistent/q.db"
        _clear()
        try:
            html = self.c.get("/").text
            self.assertNotIn("data-reader", html)
            self.assertIn('id="get"', html)
            self.assertEqual(self.c.get("/api/quran/surah/1").status_code, 503)
        finally:
            settings.quran_db_path = keep
            _clear()


@unittest.skipUnless(CONTENT.is_file(), "the app content database is not in this checkout")
class WordPackTests(unittest.TestCase):
    """Reciters whose word timings live in the app's packs, not content.db."""

    def test_packs_used_only_for_the_same_audio(self):
        import gzip
        import json
        import sqlite3

        sys.path.insert(0, str(REPO / "training-platform" / "tools"))
        import build_site_quran

        folder = sqlite3.connect(CONTENT).execute("SELECT folder_url FROM reciter WHERE id = 1").fetchone()[0]
        with tempfile.TemporaryDirectory() as tmp:
            packs = Path(tmp) / "packs"
            packs.mkdir()
            good = {"reciter_id": 1, "folder_url": folder,
                    "surahs": {"1": [[0, 0, 900, []], [1, 900, 5000, [[1, 1000, 1500], [2, 1600, 2400]]]]}}
            other = {"reciter_id": 2, "folder_url": "https://elsewhere.example/",
                     "surahs": {"1": [[1, 0, 4000, [[1, 0, 500]]]]}}
            for name, doc in (("words-1-a.json.gz", good), ("words-2-b.json.gz", other)):
                (packs / name).write_bytes(gzip.compress(json.dumps(doc).encode()))
            old = settings.quran_db_path
            settings.quran_db_path = str(build_site_quran.build(CONTENT, Path(tmp) / "q.db", packs))
            _clear()
            try:
                c = TestClient(app, base_url=ROOT)
                self.assertEqual(c.get("/api/quran/timing/1/1").json()["words"], [[1, 1, 1000, 1500], [1, 2, 1600, 2400]])
                self.assertEqual(c.get("/api/quran/timing/2/1").json()["words"], [])  # other audio: verses only
                self.assertEqual(c.get("/api/quran/timing/1/2").json()["words"], [])
            finally:
                settings.quran_db_path = old
                _clear()


def test_a_surah_cut_on_the_mirror_plays_from_there():
    r = {"id": 19, "folder_url": "https://cdn.mp3quran.net/audio/mahmoud-abdulhakam/r1/"}
    assert quran_site.audio_url(r, 5) == (
        "https://altibyan.app/mirror/sources/recitations/audio/mahmoud-abdulhakam/r1/005.mp3")
    assert quran_site.audio_url(r, 6) == r["folder_url"] + "006.mp3"
    naina = {"id": 18, "folder_url": "https://cdn.mp3quran.net/audio/ahmad-naina/r1/"}
    assert quran_site.audio_url(naina, 12) == (
        "https://altibyan.app/mirror/sources/recitations/audio/ahmad-naina/r1/012.mp3")
