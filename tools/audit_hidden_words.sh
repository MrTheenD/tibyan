#!/bin/bash
# The audit of hidden pages: EVERY page of a mushaf, drawn by the app's own
# widgets with its words hidden in each way the app hides them. Nothing of
# the text may be left; the verse-end markers must be.
#
# Whose each mark is on a page with some words shown is the app's own share
# of the ink here; tools/build_ink_fixes.py checks that against the text, and
# puts it right: run it first for a new edition.
#
# A new edition (a new riwaya) must pass this before it is released, and
# every edition again after a change to how pages or hidden words are drawn.
#
#   tools/audit_hidden_words.sh <edition> <its pack: folder or zip>
#
#   tools/audit_hidden_words.sh warsh ~/packs/pages-warsh-v3.zip
#   tools/audit_hidden_words.sh susi ~/packs/pages-susi-v1.zip
#
# <edition> is the app's name for it (madina1441 madina1405 shamarly warsh
# qalun douri shubah) or, for a riwaya the app does not have yet, any name:
# its pack is drawn as the other riwayas' are, with no change to the code.
# The number of pages is read from the pack.
#
# Modes (HIDE_MODES): memorize (every word) and memorization mode's other
# styles, whose hidden words must be gone and shown ones whole: alternate,
# firstLetter (of a verse's first word, only the share where it begins),
# firstWord, progressive1 to progressive4 (its repetitions); recite; test (a
# hifz test's start); tasmee (the 1441 edition only: the app has it on no
# other).
# HIDE_PAGES=3-60 for some pages; HIDE_SIZE, HIDE_THEME, HIDE_FILL ...: see
# test/tools/hidden_words_audit_test.dart.
#
# Prints, per mode, the pages checked, and lists those with ink left, those
# with a verse marker missing, those where ink that must stay is gone (a
# marker, a surah header, a basmala, a word still shown), those where ink
# outside a header or a basmala is taken for one, and those where a verse's
# first letter is not in its cue or its whole first word is, and those that
# were not drawn at all. Not a single pixel is let pass. The figures of each page are in
# $HIDE_OUT/<edition>.jsonl (default build/hidden_audit), with a crop of the
# worst page of each shard. Ends with 1 when a page fails or was not drawn.
# One flutter process at a time, at low priority, 100 pages each: about
# 25 minutes an edition.
set -u
edition=${1:?edition} pack=${2:?folder or zip of its pack}
pack=$(cd "$(dirname "$pack")" && pwd)/$(basename "$pack")
cd "$(dirname "$0")/.."
export HIDE_OUT=${HIDE_OUT:-build/hidden_audit}
export HIDE_MODES=${HIDE_MODES:-memorize,alternate,firstLetter,firstWord,progressive1,progressive2,progressive3,progressive4,recite,test,tasmee}
mkdir -p "$HIDE_OUT"
if [ -f "$pack" ]; then
  # In the system's temporary folder, which it cleans itself.
  unpacked=$(mktemp -d)
  unzip -qj "$pack" -d "$unpacked" || exit 1
  pack=$unpacked
fi
count=$(ls "$pack" | sed -nE 's/^p?0*([0-9]+)\.(svg|svg\.xz|png)$/\1/p' | sort -n | tail -1)
: "${count:?no pages in $pack}"
range=${HIDE_PAGES:-1-$count}
first=${range%-*} last=${range#*-}
: >"$HIDE_OUT/$edition.jsonl"
: >"$HIDE_OUT/$edition.log"
for ((a = first; a <= last; a += 100)); do
  b=$((a + 99)); [ $b -gt "$last" ] && b=$last
  HIDE_AUDIT=$edition HIDE_PACK=$pack HIDE_PAGES=$a-$b \
    nice -n 15 flutter test --no-pub -j 1 \
    test/tools/hidden_words_audit_test.dart >>"$HIDE_OUT/$edition.log" 2>&1 ||
    echo "$edition $a-$b failed: see $HIDE_OUT/$edition.log"
done
python3 - "$HIDE_OUT/$edition.jsonl" "$edition" "$first" "$last" <<'PY'
import collections, json, os, sys
path, edition, first, last = sys.argv[1], sys.argv[2], *map(int, sys.argv[3:])
modes, empty = collections.defaultdict(dict), []
for line in open(path):
    r = json.loads(line)
    if r['mode'] == 'no text':
        empty.append(r['page'])
    else:
        modes[r['mode']][r['page']] = r
want = [p for p in range(first, last + 1) if p not in empty]
print(f'{edition}: pages {first}-{last}' +
      (f', no text on {empty}' if empty else ''))
bad = False
for mode in os.environ['HIDE_MODES'].split(','):
    if mode == 'none' or (mode == 'tasmee' and edition != 'madina1441'):
        continue
    rs = modes[mode]
    missed = [p for p in want if p not in rs]
    left = [f"{p}({rs[p]['pixels']})" for p in want if p in rs and rs[p]['pixels']]
    gone = [p for p in want if p in rs and 'markers' in rs[p]]
    lost = [f"{p}({rs[p]['lost']})" for p in want if p in rs and 'lost' in rs[p]]
    kept = [p for p in want if p in rs and 'kept' in rs[p]]
    cue = [f"{p}({rs[p]['nocue']})" for p in want if p in rs and 'nocue' in rs[p]]
    full = [f"{p}({rs[p]['wholecue']})" for p in want if p in rs and 'wholecue' in rs[p]]
    sliver = [f"{p}({rs[p]['sliver']})" for p in want if p in rs and 'sliver' in rs[p]]
    boxless = [rs[p]['nowords'] for p in want if p in rs and 'nowords' in rs[p]]
    blank = [p for p in want if p in rs and 'undrawn' in rs[p]]
    bad = bad or bool(missed or left or gone or lost or kept or cue or full or sliver or blank)
    print(f'  {mode:12} checked {len(rs)}/{len(want)}; '
          f'ink left {len(left)}; markers missing {len(gone)}; '
          f'kept ink lost {len(lost)}')
    if lost: print('    ink that must stay gone on (pixels):', *lost)
    if blank: print('    words not drawn before hiding on:', *blank)
    if cue: print('    first letter not in its cue on:', *cue)
    if boxless: print(f'    not a failure: verses without word boxes, hidden whole (no cue): '
                      f'{sum(boxless)} on {len(boxless)} pages')
    if full: print('    the whole first word in its cue on:', *full)
    if sliver: print('    a part of the next letter, or of a mark, in the cue on:', *sliver)
    if kept: print('    text taken for a header on:', *kept)
    if left: print('    ink left on (pixels):', ' '.join(left))
    if gone: print('    markers missing on:', *gone)
    if missed: print('    NOT CHECKED:', *missed)
sys.exit(bad)
PY
