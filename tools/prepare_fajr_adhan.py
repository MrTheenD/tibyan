#!/usr/bin/env python3
"""Prepares the Fajr adhan files of the adhan library from the owner's
recordings: `fajr_full.m4a` (whole, nothing cut), and `fajr_short.m4a` and
`fajr_short.caf`, the cut holding «الصلاة خير من النوم» (30 s at most: Apple
plays no longer notification sound).

    python3 tools/prepare_fajr_adhan.py <recordings dir> <output dir>

Reads `<slug>.mp3`, writes `<output dir>/<slug>/fajr_*` and
`<output dir>/SHA256SUMS.fajr`, the lines to add to the library's
SHA256SUMS. macOS only (ffmpeg and afconvert, with the settings of the
usual adhans). The sound is only made louder or quieter, by one gain for the
whole recording; its sample rate and channels stay.

The audio is never committed, and nothing is uploaded from here: the owner
hears every cut first.
"""
import hashlib
import re
import subprocess
import sys
import tempfile
from pathlib import Path

# The adhan scene closes, and stops the sound, after 5 minutes
# (`AdhanScreen.maxShown`): a longer recording would be cut. Raise that
# limit before this one.
MAX_FULL_S = 4 * 60 + 45
MAX_SHORT_S = 30.0

# Between two phrases of a cut, as in the usual cuts.
GAP_S = 0.8
# Kept before a phrase and after it (its echo), inside its own pause.
LEAD_S = 0.10
TAIL_S = 0.45
MAX_PEAK_DB = -1.0

# Per muezzin: the loudness of his usual adhan (LUFS), and where
# «الصلاة خير من النوم» is said in his Fajr recording (seconds). Phrases found
# from the pauses and confirmed with a speech model.
RECORDINGS = {
    'abdulbasit': (-12.2, [(142.95, 151.70), (152.90, 162.60)]),
    'tobar': (-13.9, [(150.25, 159.30), (160.25, 170.55)]),
    'fashni': (-13.2, [(133.95, 140.10), (141.40, 151.25)]),
    'ali_mulla': (-5.8, [(121.90, 135.25), (136.55, 149.65)]),
    # Both are 33 s together: the first alone.
    'gazy': (-11.6, [(185.80, 200.30)]),
}


def check_length(name, seconds):
    """Refuses a file the app would not play to its end."""
    limit = MAX_SHORT_S if 'short' in name else MAX_FULL_S
    if seconds > limit:
        raise SystemExit(f'{name}: {seconds:.1f} s, over the limit of {limit:g} s')


def cut_filter(phrases, gain):
    """The ffmpeg filter that joins [phrases], each faded in its own pause."""
    out, names = [], ''
    for i, (start, end) in enumerate(phrases):
        a, b = max(0, start - LEAD_S), end + TAIL_S
        pad = GAP_S - LEAD_S - TAIL_S if i < len(phrases) - 1 else 0
        out.append(
            f'[0:a]atrim={a:.3f}:{b:.3f},asetpts=PTS-STARTPTS,'
            f'afade=t=in:d=0.05,afade=t=out:st={b - a - 0.3:.3f}:d=0.3,'
            f'apad=pad_dur={pad:.3f}[p{i}]')
        names += f'[p{i}]'
    out.append(f'{names}concat=n={len(phrases)}:v=0:a=1,volume={gain:.2f}dB[out]')
    return ';'.join(out)


def gain_for(loudness, peak, target):
    """The gain (dB) to [target], held where the peak would pass the limit
    (0.5 dB kept for the encoder)."""
    return round(min(target - loudness, MAX_PEAK_DB - 0.5 - peak), 2)


def run(*args):
    return subprocess.run([str(a) for a in args], check=True, capture_output=True, text=True)


def seconds(path):
    return float(run('ffprobe', '-v', 'error', '-select_streams', 'a:0', '-show_entries',
                     'stream=duration', '-of', 'csv=p=0', path).stdout)


def measure(path):
    err = run('ffmpeg', '-nostats', '-i', path, '-af', 'ebur128=peak=true', '-f', 'null', '-').stderr
    tail = err[err.rindex('Summary:'):]
    return (float(re.search(r'I:\s+(-?[\d.]+) LUFS', tail).group(1)),
            float(re.search(r'Peak:\s+(-?[\d.]+) dBFS', tail).group(1)))


def encode(wav, m4a):
    info = run('ffprobe', '-v', 'error', '-show_entries', 'stream=sample_rate,channels',
               '-of', 'csv=p=0', wav).stdout.strip().split(',')
    # 160 kb/s as the usual adhans; what a 12 kHz mono one can hold.
    rate = 160000 if int(info[0]) >= 32000 else 32000
    run('afconvert', '-d', 'aac', '-f', 'm4af', '-s', '1', '-b', rate, '-q', '127', wav, m4a)


def prepare(slug, source, out):
    if any(out.glob('fajr_*')):
        raise SystemExit(f'{out}: already there. The owner approves the files by ear: '
                         'never written over')
    target, phrases = RECORDINGS[slug]
    loudness, peak = measure(source)
    gain = gain_for(loudness, peak, target)
    out.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        full, short = Path(tmp, 'full.wav'), Path(tmp, 'short.wav')
        run('ffmpeg', '-v', 'error', '-i', source, '-map', '0:a', '-af', f'volume={gain}dB',
            '-c:a', 'pcm_f32le', full)
        run('ffmpeg', '-v', 'error', '-i', source, '-filter_complex', cut_filter(phrases, gain),
            '-map', '[out]', '-c:a', 'pcm_f32le', short)
        check_length(f'{slug} full', seconds(full))
        check_length(f'{slug} short', seconds(short))
        encode(full, out / 'fajr_full.m4a')
        encode(short, out / 'fajr_short.m4a')
        run('afconvert', '-d', 'LEI16', '-f', 'caff', short, out / 'fajr_short.caf')
    print(f'{slug}: {loudness} LUFS, gain {gain:+} dB')
    for f in sorted(out.glob('fajr_*')):
        s, (i, p) = seconds(f), measure(f)
        check_length(f.name, s)
        if p > MAX_PEAK_DB:
            raise SystemExit(f'{slug}/{f.name}: true peak {p} dB')
        print(f'  {f.name}: {s:.2f} s, {i} LUFS, peak {p} dB, {f.stat().st_size} bytes')


def main():
    source, out = Path(sys.argv[1]), Path(sys.argv[2])
    for slug in RECORDINGS:
        prepare(slug, source / f'{slug}.mp3', out / slug)
    (out / 'SHA256SUMS.fajr').write_text(''.join(
        f'{hashlib.sha256(f.read_bytes()).hexdigest()}  {f.relative_to(out)}\n'
        for f in sorted(out.glob('*/fajr_*'))))


if __name__ == '__main__':
    main()
