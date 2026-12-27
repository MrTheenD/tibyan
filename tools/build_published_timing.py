"""Verse timing as mp3quran publishes it, checked against the sound verse by
verse, with word timing measured inside it: data/timing/<slug>/NNN.json for
reciters 18 (Ahmad Naina) and 19 (Mahmoud Abdulhakam).

Needs, in tools/.cache: mp3quran_ayat_timing.json (fetch_ayat_timing.py), the
surah files as the app plays them (audio/<id>/NNN.mp3).

The words are aligned over the whole surah (build_aligned_timing.py), and each
verse again alone in its published window; the reading whose letters score
better is kept. The first finds a wrong published start, the second a verse the
surah alignment put on a phrase read twice.

A published start is kept when it cuts neither the verse before it nor its own
first word: it lies in the quiet between the two, EDGE ms either side, or, when
the reciter joins them, within JOIN ms of the point where they meet. Any other
start is replaced by the measured one and listed in the report. A verse ends
where the next one starts; the last one at its published end, or where its
sound ends when that is later. Words are the aligned ones, kept inside their
verse. Only times are written; the Quran text is read, never changed.

published_timing_choices.json holds what a second, unrelated model settled
where these rules, the published times and a second measurement disagreed
(docs/verification/2026-12-24_naina_abdulhakam.md): verse starts, the words of
a verse from the other measurement, verses whose words are given although the
first model scores them low, and verses whose words are withheld. `cuts`
([ms, length] by surah) is a span the played copy leaves out of the source
(cut_recitation_span.py): everything here is measured on the source, and the
times after the span are moved back by its length as the last step. `replaced`
is a span the played copy has from another recording
(replace_recitation_span.py), in the same way.

The model runs in full precision (32 bits) and its output is aligned as it
comes, before any rounding: with 16 bits, in the model or in the stored output,
2 to 6 words in a hundred move, some by seconds where a phrase is read twice.

Usage:
  python3 tools/build_published_timing.py place ID MINUTES
      the model and the alignment, surah by surah (placed_<id>/NNN.json), for
      about that long; run again until it says every surah is there
  python3 tools/build_published_timing.py write ID REPORT.json [surah ...]
"""
import json
import os
import sqlite3
import sys
import time
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

import build_aligned_timing as al
import build_content_db as c
import timing_files as tf

CHOICES = Path(__file__).with_name('published_timing_choices.json')
EDGE = 80
JOIN = 150


def mean_score(words):
    return float(np.mean([w[2] for w in words]))


def alone(e, words, lo, hi):
    """Word spans of one verse in frames lo..hi, every star at the same cost
    (the window is the verse's own: its end is no cheaper to skip)."""
    lo, hi = max(0, lo), min(len(e), hi)
    x, star = e[lo:hi], e.shape[1]
    best = x.max(axis=1, keepdims=True) - al.STAR_IN
    targets, owner = al.tokens_for([words], al.vocab(), star)
    targets[0], targets[-1] = star + 2, star + 3
    spans = al.force(np.concatenate([x] + [best] * 4, axis=1), targets)
    return None if spans is None else al.place(spans, owner, [words], lo)[0]


def place(e, units, opening, published):
    """(word spans per unit, [(ayah, surah score, own score, ms moved)] of the
    verses taken from their own window and moved over half a second, [ayah] that
    overlap the verse before)."""
    out = al.align_surah(e, units, al.vocab())
    given = {a: (st, en) for a, st, en in published if a}
    first, n, moved = (1 if opening else 0), len(given), []
    for a in range(1, n + 1):
        i = a - 1 + first
        stop = given[a + 1][0] if a < n else given[a][1] + 400
        own = alone(e, units[i], given[a][0] // 20 - 5, stop // 20 + 5)
        if own is None or (out[i] is not None and mean_score(own) <= mean_score(out[i]) + .02):
            continue
        ms = 20 * max(abs(x[0] - y[0]) for x, y in zip(own, out[i])) if out[i] else None
        if ms is None or ms > 500:
            moved.append((a, round(mean_score(out[i]), 2) if out[i] else None, round(mean_score(own), 2), ms))
        out[i] = own
    clash = [a for a in range(2, n + 1) if out[a - 1 + first][0][0] < out[a - 2 + first][-1][1] - 5]
    return out, moved, clash


def quiet_between(sm, a_ms, z_ms):
    """(start_ms, end_ms) of the quiet between two verses whose last and first
    letters are heard at a_ms and z_ms, or None when they are joined: the
    longest run 12 dB under the speech around, 100 ms or longer."""
    lo, hi = max(0, a_ms // 10 - 25), min(len(sm), z_ms // 10 + 25)
    if hi - lo < 10:
        return None
    level = np.percentile(sm[max(0, lo - 300):hi + 300], 80) - 12
    runs = al.quiet_runs(sm[lo:hi], level, 10)
    if not runs:
        return None
    # one pause may hold a breath: from its first quiet run to its last
    return (lo + runs[0][0]) * 10, (lo + runs[-1][1]) * 10


def cuts(slug):
    """{surah: [where, length]} in ms, taken out of the source file."""
    return {int(s): v for s, v in json.loads(CHOICES.read_text(encoding='utf-8')).get(slug, {}).get('cuts', {}).items()}


def without(rows, at, length):
    """The rows of a file played without [length] ms from [at] on. No word may
    lie in what is taken out."""
    def back(ms):
        return ms if ms <= at else max(at, ms - length)
    for _, _, _, words in rows:
        assert all(en <= at or st >= at + length for _, st, en in words), 'a word in the span taken out'
    return [[a, back(st), back(en), [[w, back(x), back(y)] for w, x, y in words]] for a, st, en, words in rows]


def replaced(rows, new):
    """The rows of a file in which a span is another recording's
    (replace_recitation_span.py): from [at] on, [later] ms later; the words of
    the verses in it are given as measured on the played copy."""
    def on(ms):
        return ms if ms < new['at'] else ms + new['later']
    return [[a, on(st), on(en), new['words'].get(str(a)) or [[w, on(x), on(y)] for w, x, y in words]]
            for a, st, en, words in rows]


def surah(job):
    reciter, slug, s, published, text, basmala, duration = job
    cut = cuts(slug).get(s)
    duration += cut[1] if cut else 0
    new = json.loads(CHOICES.read_text(encoding='utf-8')).get(slug, {}).get('replaced', {}).get(str(s))
    duration -= new['later'] if new else 0
    path = al.CACHE / 'audio' / str(reciter) / f'{s:03d}.mp3'
    opening = s not in (1, 9)
    units = ([basmala] if opening else []) + [text[a] for a in sorted(text)]
    placed, moved, clash = json.loads((al.CACHE / f'placed_{reciter}' / f'{s:03d}.json').read_text())
    rows, spans, flagged, heard = al.timings(path, units, placed, opening)
    _, sm, pauses = al.listen(path)
    choices = json.loads(CHOICES.read_text(encoding='utf-8')).get(slug, {}) if CHOICES.exists() else {}
    chosen = {k: {int(at.split(':')[1]): v for at, v in choices.get(k, {}).items()
                  if at.startswith(f'{s}:')} for k in ('starts', 'words', 'release', 'withhold')}
    measured = {a: (st, en) for a, st, en in rows}
    speech = {a: (st, en) for a, st, en in heard}
    words = {}
    for a, w, st, en in spans:
        words.setdefault(a, []).append([w, st, en])
    given = {a: (st, en) for a, st, en in published if a}
    starts, changed = {}, []
    for a in sorted(given):
        p = given[a][0]
        before = speech[a - 1][1] if a > 1 else max(0, speech[a][0] - 1500)
        gap = quiet_between(sm, before, speech[a][0])
        if gap:
            good = gap[0] - EDGE <= p <= gap[1] + EDGE
        else:
            good = abs(p - measured[a][0]) <= JOIN
        starts[a] = p if good else measured[a][0]
        if not good:
            changed.append([s, a, p, measured[a][0], gap])
        if a in chosen['starts']:
            changed = [c for c in changed if c[1] != a]
            starts[a] = chosen['starts'][a]
            if starts[a] != p:
                changed.append([s, a, p, starts[a], 'chosen'])
    last = max(given)
    end = min(duration, max(given[last][1], measured[last][1]))
    for a in chosen['release']:
        spans = al.word_spans(placed[a - (0 if opening else 1)], starts[a], starts.get(a + 1, end), pauses)
        if spans:
            words[a] = [[w + 1, st, en] for w, (st, en) in enumerate(spans)]
    words.update({a: [list(w) for w in ws] for a, ws in chosen['words'].items()})
    dropped = [[s, a, why] for a, why in flagged if a not in words]
    for a, why in chosen['withhold'].items():
        dropped = [d for d in dropped if d[1] != a] + [[s, a, why]]
        words[a] = []
    rows = []
    if starts[1] > 0:
        rows.append([0, 0, starts[1], []])
    for a in sorted(given):
        z = starts.get(a + 1, end)
        kept = [[w, max(st, starts[a]), min(en, z)] for w, st, en in words.get(a, [])]
        if any(en - st < al.FRAME_MS for _, st, en in kept):
            dropped.append([s, a, 'a word falls outside the verse', kept])
            kept = []
        rows.append([a, starts[a], z, kept])
    if cut:
        rows, duration = without(rows, *cut), duration - cut[1]
    if new:
        rows, duration = replaced(rows, new), duration + new['later']
    doc = {'format': tf.FORMAT, 'reciter': slug, 'surah': s, 'verses': rows}
    issues = [i for i in tf.validate(doc, slug, s, tf.counts_for(slug, s), duration)
              if i['code'] != 'words_missing']
    return doc, changed, dropped, issues, [[s, *m] for m in moved], [[s, a] for a in clash]


def full_model():
    """The CTC model in full precision, and its device: on MLX where it is
    installed (wav2vec2_mlx.py), else torch."""
    try:
        import wav2vec2_mlx
        return wav2vec2_mlx.Wav2Vec2(al.MODEL), 'cpu'
    except ImportError:
        pass
    import torch
    from transformers import Wav2Vec2ForCTC
    device = 'mps' if torch.backends.mps.is_available() else 'cpu'
    model = Wav2Vec2ForCTC.from_pretrained(al.MODEL, torch_dtype=torch.float32).eval().to(device)
    assert {p.dtype for p in model.parameters()} == {torch.float32}
    return model, device


def place_all(reciter, minutes):
    began, model = time.time(), None
    _, published, text = inputs(reciter)
    out = al.CACHE / f'placed_{reciter}'
    out.mkdir(exist_ok=True)
    left = [s for s in range(1, 115) if not (out / f'{s:03d}.json').exists()]
    for s in list(left):
        audio = al.CACHE / 'audio' / str(reciter) / f'{s:03d}.mp3'
        need = os.path.getsize(audio) / 16000 / 35          # seconds, at 35 times real time
        if model and time.time() - began + need > minutes * 60:
            continue
        if model is None:
            model, device = full_model()
        e = al.emissions(model, device, al.audio(audio), half=False)
        units = ([text[1][1]] if s not in (1, 9) else []) + [text[s][a] for a in sorted(text[s])]
        placed = place(e, units, s not in (1, 9), published[str(s)])
        (out / f'{s:03d}.json').write_text(json.dumps(placed))
        keep = al.CACHE / 'emissions' / str(reciter)
        keep.mkdir(parents=True, exist_ok=True)
        np.save(keep / f'{s:03d}.npy', e.astype(np.float16))    # for looking, not for timing
        left.remove(s)
        print(f'{reciter} {s}: {len(e) / 50:.0f} s of sound, {time.time() - began:.0f} s in', flush=True)
        if time.time() - began > minutes * 60:
            break
    print(f'{reciter}: {len(left)} surahs left')


def inputs(reciter):
    """(slug, published rows by surah, text) of a reciter."""
    read = next(r[-1] for r in c.RECITERS if r[0] == reciter)
    slug = next(r['slug'] for r in tf.reciters() if r['id'] == reciter)
    published = json.loads((al.CACHE / 'mp3quran_ayat_timing.json').read_text())[str(read)]
    db = sqlite3.connect(f'file:{al.DB}?mode=ro', uri=True)
    text = al.load_text(db)
    db.close()
    return slug, published, text


def main():
    if len(sys.argv) < 4:
        raise SystemExit(__doc__)
    if sys.argv[1] == 'place':
        return place_all(int(sys.argv[2]), float(sys.argv[3]))
    reciter, report, *only = sys.argv[2:]
    reciter = int(reciter)
    slug, published, text = inputs(reciter)
    durations = tf.durations(slug)
    jobs = [(reciter, slug, s, published[str(s)], text[s], text[1][1], durations[s])
            for s in ([int(x) for x in only] or range(1, 115))]
    out = {'changed': [], 'without_words': [], 'issues': [], 'own_window': [], 'overlap': []}
    verses = 0
    with ProcessPoolExecutor(4) as pool:
        for doc, changed, dropped, issues, moved, clash in pool.map(surah, jobs):
            s = doc['surah']
            tf.surah_path(slug, s).write_text(tf.dumps(doc), encoding='utf-8')
            verses += sum(1 for v in doc['verses'] if v[0])
            out['changed'] += changed
            out['own_window'] += moved
            out['overlap'] += clash
            out['without_words'] += dropped
            out['issues'] += [[s, i] for i in issues]
    Path(report).write_text(json.dumps(out, ensure_ascii=False, indent=0))
    print(f'{slug}: {verses} verses; {len(out["changed"])} starts replaced, '
          f'{len(out["without_words"])} verses without words, {len(out["issues"])} issues; '
          f'{len(out["own_window"])} verses placed again in their window, {len(out["overlap"])} overlap')


if __name__ == '__main__':
    main()
