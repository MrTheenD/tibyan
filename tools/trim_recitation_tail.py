"""Cuts a long digital silence off the end of a surah file, without
re-encoding: the copy is the source file's own bytes up to a whole MP3
frame, so it is a prefix of the source and every sample before the cut is
the source's.

Made for al-Ma'idah by Mahmoud Abdulhakam (mp3quran's file runs on for 54
minutes of silence after the recitation: docs/DATA_SOURCES.md). The copy is
the one on Tibyan's mirror; the app never plays the source's silence
(cutSurahs in lib/features/audio/recitation.dart).

Usage:
  python3 tools/trim_recitation_tail.py IN.mp3 OUT.mp3 [--tail MS]

The cut falls where the final silence (-60 dB) starts, plus --tail ms of it
(default 0). It refuses a file that has no final silence of a minute, or
whose first frame is an encoder's index of the whole file (Xing, Info,
VBRI), which a cut would make wrong. Prints the size, length and SHA-256.
Needs ffmpeg.
"""
import argparse
import hashlib
import re
import subprocess
import sys
from pathlib import Path

BITRATES = [0, 32, 40, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320]  # kb/s, MPEG-1 layer III
RATES = [44100, 48000, 32000]
SAMPLES = 1152
LONG_MS = 60_000


def id3_size(b):
    if b[:3] != b'ID3':
        return 0
    return 10 + sum((b[6 + i] & 127) << (21 - 7 * i) for i in range(4))


def frame(b, i):
    """(bytes, samples per second) of the MPEG-1 layer III frame at i, or None."""
    if i + 4 > len(b) or b[i] != 0xFF or b[i + 1] & 0xFE != 0xFA:
        return None
    rate, freq = b[i + 2] >> 4, b[i + 2] >> 2 & 3
    if not 0 < rate < 15 or freq == 3:
        return None
    return 144000 * BITRATES[rate] // RATES[freq] + (b[i + 2] >> 1 & 1), RATES[freq]


def frames(b):
    """[(start byte, end byte)] of the file's frames in order, and its sample rate."""
    i, out, hz = id3_size(b), [], None
    while (f := frame(b, i)) and i + f[0] <= len(b):
        assert hz in (None, f[1]), 'the sample rate changes'
        hz = f[1]
        out.append((i, i + f[0]))
        i += f[0]
    rest = b[i:]
    if rest and not rest.startswith(b'TAG'):
        raise SystemExit(f'not whole frames to the end: {len(rest)} bytes left at {i}')
    return out, hz


def final_silence_ms(path):
    err = subprocess.run(
        ['ffmpeg', '-hide_banner', '-nostats', '-i', str(path), '-map', '0:a:0',
         '-af', 'silencedetect=noise=-60dB:d=1', '-f', 'null', '-'],
        capture_output=True, encoding='utf-8', errors='replace').stderr
    starts = [float(x) for x in re.findall(r'silence_start: ([\d.]+)', err)]
    ends = [float(x) for x in re.findall(r'silence_end: ([\d.]+)', err)]
    return (starts[-1] * 1000, ends[-1] * 1000 if len(ends) == len(starts) else None) if starts else None


def main(argv=None):
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument('source', type=Path)
    p.add_argument('out', type=Path)
    p.add_argument('--tail', type=int, default=0)
    a = p.parse_args(argv)
    b = a.source.read_bytes()
    fs, hz = frames(b)
    if any(x in b[fs[0][0]:fs[0][1]] for x in (b'Xing', b'Info', b'VBRI')):
        raise SystemExit('the first frame indexes the whole file')
    frame_ms = SAMPLES * 1000 / hz
    total = len(fs) * frame_ms
    quiet = final_silence_ms(a.source)
    if quiet is None or total - quiet[0] < LONG_MS or (quiet[1] or total) < total - 200:
        raise SystemExit('no final silence of a minute or more')
    keep = min(len(fs), int(-(-(quiet[0] + a.tail) // frame_ms)))
    out = b[:fs[keep - 1][1]]
    assert b.startswith(out)
    a.out.write_bytes(out)
    print(f'{a.source.name}: {len(b)} bytes, {len(fs)} frames, {total / 1000:.3f} s; '
          f'silent from {quiet[0] / 1000:.3f} s')
    print(f'{a.out.name}: {len(out)} bytes, {keep} frames, {keep * frame_ms / 1000:.3f} s, '
          f'sha256 {hashlib.sha256(out).hexdigest()}')
    return 0


if __name__ == '__main__':
    sys.exit(main())
