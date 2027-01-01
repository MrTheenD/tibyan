"""Takes a span out of the middle of a surah file, without re-encoding.

Made for Yusuf by Ahmad Naina, who says «صدق الله العظيم» between verses 49
and 50 (docs/DATA_SOURCES.md). The copy is the one on Tibyan's mirror, and the
only one the app plays (splicedSurahs in lib/features/audio/recitation.dart).

Whole MP3 frames are dropped. A layer III frame may keep part of its sound in
the bytes of the frames before it (the bit reservoir), so the frame after the
join would decode to noise once those are gone. The one or two frames just
before it are therefore kept as they are, bytes and all, with their side
information blanked: they decode to silence (26 ms each) and still hand the
next frame its bytes. Every other frame of the copy is the source's own.

The result is decoded and compared with the source, sample by sample, on both
sides of the join before it is written.

Usage:
  python3 tools/cut_recitation_span.py IN.mp3 OUT.mp3 FROM_MS TO_MS

FROM_MS and TO_MS must lie in quiet; the cut falls on the frames there. Prints
the join and the exact length removed, for the timing (`cuts` in
tools/published_timing_choices.json). Needs ffmpeg and numpy.
"""
import hashlib
import subprocess
import sys
from pathlib import Path

import numpy as np

from trim_recitation_tail import SAMPLES, frames

HEAD, SIDE = 4, 32            # MPEG-1 layer III, stereo, no CRC


def reservoir(b, at):
    """Bytes of earlier frames the frame at [at] still needs."""
    return b[at + HEAD] << 1 | b[at + HEAD + 1] >> 7


def cut(b, start_ms, end_ms):
    """(the new file, join frame, blanked frames, frames removed, samples/s)."""
    fs, hz = frames(b)
    if any(b[i + 1] & 1 == 0 or b[i + 3] >> 6 == 3 for i, _ in fs):
        raise SystemExit('a mono file or one with CRCs: not handled')
    if any(x in b[fs[0][0]:fs[0][1]] for x in (b'Xing', b'Info', b'VBRI')):
        raise SystemExit('the first frame indexes the whole file')
    ms = SAMPLES * 1000 / hz
    a, z = round(start_ms / ms), round(end_ms / ms)
    need, keep = reservoir(b, fs[z][0]), 0
    while need > sum(e - i - HEAD - SIDE for i, e in fs[z - keep:z]):
        keep += 1
    if a >= z - keep:
        raise SystemExit('nothing to remove')
    blank = b''.join(b[i:i + HEAD] + bytes(SIDE) + b[i + HEAD + SIDE:e] for i, e in fs[z - keep:z])
    return b[:fs[a][0]] + blank + b[fs[z][0]:], a, keep, z - keep - a, hz


def pcm(b):
    out = subprocess.run(['ffmpeg', '-v', 'error', '-i', 'pipe:0', '-map', '0:a:0', '-f', 's16le', 'pipe:1'],
                         input=b, capture_output=True)
    if out.returncode or out.stderr:
        raise SystemExit(out.stderr.decode('utf-8', 'replace') or 'ffmpeg failed')
    return np.frombuffer(out.stdout, '<i2').reshape(-1, 2)


def main(argv=None):
    argv = argv or sys.argv[1:]
    if len(argv) != 4:
        raise SystemExit(__doc__)
    b = Path(argv[0]).read_bytes()
    out, a, keep, gone, hz = cut(b, float(argv[2]), float(argv[3]))
    x, y = pcm(b), pcm(out)
    # the decoder settles within three frames of the join, either way
    before, after = (a - 1) * SAMPLES, (a + keep + 3) * SAMPLES
    if len(x) - len(y) != gone * SAMPLES:
        raise SystemExit('the length does not fit the frames removed')
    if not np.array_equal(x[:before], y[:before]):
        raise SystemExit('the sound before the join changed')
    if not np.array_equal(x[after + gone * SAMPLES:], y[after:]):
        raise SystemExit('the sound after the join changed')
    step = np.abs(np.diff(y[before - SAMPLES:after + SAMPLES].astype(int), axis=0)).max()
    peak = np.abs(y[before - SAMPLES:after].astype(int)).max()
    Path(argv[1]).write_bytes(out)
    ms = SAMPLES * 1000 / hz
    print(f'join at {a * ms:.2f} ms; {gone} frames removed = {gone * ms:.2f} ms; {keep} blanked')
    print(f'across the join: peak {peak}, largest step between samples {step} (of 32768)')
    print(f'{argv[1]}: {len(out)} bytes, {len(y) / hz:.3f} s, sha256 {hashlib.sha256(out).hexdigest()}')


if __name__ == '__main__':
    main()
