"""Puts a span of another recording of the same recitation in a surah file,
without re-encoding the rest.

Made for ash-Shu'ara by Mahmoud Abdulhakam: the published file leaves out
«إِذًا» in verse 42; another copy has the verse whole (and leaves out part of
45 and 46, which the published file has). See docs/DATA_SOURCES.md.

The span is decoded, brought to the level of the file, faded in and out at its
ends and encoded with no bit reservoir; every frame before and after it is the
source's own. As in cut_recitation_span.py, the frames whose bytes the first
frame after the join still needs are kept with their side information blanked.
The result is decoded and compared with the source on both sides.

Usage:
  python3 tools/replace_recitation_span.py IN.mp3 OTHER.mp3 OUT.mp3 \\
      FROM_MS TO_MS OTHER_FROM_MS OTHER_TO_MS GAIN_DB

FROM_MS and TO_MS (in IN) and the two in OTHER must lie in quiet. Prints where
the span lies and by how much what follows it moved, for the timing. Needs
ffmpeg (with libmp3lame) and numpy.
"""
import hashlib
import subprocess
import sys
from pathlib import Path

import numpy as np

from cut_recitation_span import HEAD, SIDE, pcm, reservoir
from trim_recitation_tail import SAMPLES, frames

PAD = 2  # frames of silence either side of the span, for the encoder to settle


def span(path, start_ms, end_ms, gain, hz):
    out = subprocess.run(['ffmpeg', '-v', 'error', '-i', path, '-map', '0:a:0', '-ac', '2', '-ar', str(hz),
                          '-f', 'f32le', 'pipe:1'], capture_output=True, check=True).stdout
    x = np.frombuffer(out, '<f4').reshape(-1, 2)
    x = x[round(start_ms * hz / 1000):round(end_ms * hz / 1000)] * 10 ** (gain / 20)
    rise, fall = round(.04 * hz), round(.12 * hz)
    x[:rise] *= np.linspace(0, 1, rise)[:, None]
    x[-fall:] *= np.linspace(1, 0, fall)[:, None]
    quiet = np.zeros((PAD * SAMPLES, 2), '<f4')
    x = np.concatenate([quiet, x, quiet]).astype('<f4')
    if abs(x).max() >= 1:
        raise SystemExit('the span would clip')
    return x


def encode(x, hz, kbps):
    b = subprocess.run(['ffmpeg', '-v', 'error', '-f', 'f32le', '-ar', str(hz), '-ac', '2', '-i', 'pipe:0',
                        '-c:a', 'libmp3lame', '-b:a', f'{kbps}k', '-reservoir', '0', '-write_xing', '0',
                        '-id3v2_version', '0', '-f', 'mp3', 'pipe:1'],
                       input=x.tobytes(), capture_output=True, check=True).stdout
    fs, rate = frames(b)
    if rate != hz or any(reservoir(b, i) for i, _ in fs):
        raise SystemExit('the span was not encoded as asked')
    return b''.join(b[i:e] for i, e in fs), len(fs)


def main(argv=None):
    argv = argv or sys.argv[1:]
    if len(argv) != 8:
        raise SystemExit(__doc__)
    b = Path(argv[0]).read_bytes()
    start_ms, end_ms, other_from, other_to, gain = map(float, argv[3:])
    fs, hz = frames(b)
    if any(b[i + 1] & 1 == 0 or b[i + 3] >> 6 == 3 for i, _ in fs):
        raise SystemExit('a mono file or one with CRCs: not handled')
    if any(x in b[fs[0][0]:fs[0][1]] for x in (b'Xing', b'Info', b'VBRI')):
        raise SystemExit('the first frame indexes the whole file')
    ms = SAMPLES * 1000 / hz
    a, z = round(start_ms / ms), round(end_ms / ms)
    size = fs[a][1] - fs[a][0]
    piece = span(argv[1], other_from, other_to, gain, hz)
    mid, count = encode(piece, hz, round(size * 8 / ms))
    need, keep = reservoir(b, fs[z][0]), 0
    while need > sum(e - i - HEAD - SIDE for i, e in fs[z - keep:z]):
        keep += 1
    blank = b''.join(b[i:i + HEAD] + bytes(SIDE) + b[i + HEAD + SIDE:e] for i, e in fs[z - keep:z])
    out = b[:fs[a][0]] + mid + blank + b[fs[z][0]:]

    x, y = pcm(b), pcm(out)
    moved = a + count + keep - z  # frames
    if len(y) - len(x) != moved * SAMPLES:
        raise SystemExit('the length does not fit the frames')
    before, after = (a - 1) * SAMPLES, (z + 3) * SAMPLES
    if not np.array_equal(x[:before], y[:before]):
        raise SystemExit('the sound before the span changed')
    if not np.array_equal(x[after:], y[after + moved * SAMPLES:]):
        raise SystemExit('the sound after the span changed')
    # Where the span truly lies, by its own sound.
    got = y[before:after + moved * SAMPLES].astype(float).mean(1)
    want = piece.mean(1) * 32768
    n = 2 ** int(np.ceil(np.log2(len(got) + len(want))))
    c = np.fft.irfft(np.fft.rfft(got, n) * np.conj(np.fft.rfft(want, n)), n)
    lag = int(c.argmax())
    lies = (before + lag + PAD * SAMPLES) * 1000 / hz
    part = got[lag:lag + len(want)]
    like = float(part @ want[:len(part)] / (np.linalg.norm(part) * np.linalg.norm(want[:len(part)])))
    if like < .99:
        raise SystemExit(f'the span is not the one asked for ({like:.3f})')
    step = max(np.abs(np.diff(y[s - SAMPLES * 2:s + SAMPLES * 3].astype(int), axis=0)).max()
               for s in (a * SAMPLES, (z + moved) * SAMPLES))
    Path(argv[2]).write_bytes(out)
    print(f'other {other_from:.0f} ms lies at {lies:.2f} ms (likeness {like:.4f}); '
          f'what followed {end_ms:.0f} ms moved by {moved * ms:+.2f} ms; {keep} blanked')
    print(f'largest step between samples at the joins {step} (of 32768)')
    print(f'{argv[2]}: {len(out)} bytes, {len(y) / hz:.3f} s, sha256 {hashlib.sha256(out).hexdigest()}')


if __name__ == '__main__':
    main()
