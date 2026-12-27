"""Waveform peaks for the home player.

The timing editor publishes, per recitation, one byte per 10 ms (the
loudest sample, 0..255) of each surah file at
https://tibyan.ahmedhelal.dev/timing/peaks/<slug>/NNN.bin
(tools/build_timing_peaks.py). That host serves them to the editor only,
so the site relays them. Only reciters whose site audio is the same file
the peaks were measured on are listed.
"""
from __future__ import annotations

import os
import threading
import urllib.error
import urllib.request
from collections import OrderedDict

BASE = os.environ.get("PEAKS_BASE", "https://tibyan.ahmedhelal.dev/timing/peaks")
# site reciter id -> timing slug (data/timing/reciters.json, same folder_url)
SLUGS = {1: "minshawi", 2: "husary", 3: "abdulbasit", 4: "banna", 5: "mustafa-ismail",
         10: "dosari", 11: "sudais", 12: "afasy", 13: "ghamdi", 14: "tablawi",
         18: "naina", 19: "abdulhakam"}
_cache: OrderedDict[tuple[int, int], bytes | None] = OrderedDict()
_lock = threading.Lock()
_MAX = 64


def get(reciter: int, surah: int) -> bytes | None:
    slug = SLUGS.get(reciter)
    if slug is None:
        return None
    key = (reciter, surah)
    with _lock:
        if key in _cache:
            _cache.move_to_end(key)
            return _cache[key]
    try:
        req = urllib.request.Request(f"{BASE}/{slug}/{surah:03d}.bin", headers={"User-Agent": "TibyanSite/1.0"})
        with urllib.request.urlopen(req, timeout=8) as r:
            data = r.read(4_000_000)
    except urllib.error.HTTPError as e:
        if e.code != 404:
            return None            # don't remember a passing failure
        data = None
    except (urllib.error.URLError, TimeoutError, OSError):
        return None
    with _lock:
        _cache[key] = data
        while len(_cache) > _MAX:
            _cache.popitem(last=False)
    return data
