#!/bin/bash
# The audit of the writing lines and of printing: EVERY page of a mushaf.
#
# On screen (the app's own widgets) and printed (the PDF turned back into a
# picture by poppler): one level line for each row of text, none on a surah's
# header or a basmala, from the row's first ink to its last, broken only at
# the verse-end markers and never touching one; nothing of the text left; the
# faint text the same as the text, pixel by pixel, at its one strength; the
# markers, headers and basmala as they were. And the page printed as it is,
# against the edition's own artwork drawn by Flutter.
#
# A new edition (a new riwaya) must pass this before it is released, and
# every edition again after a change to how pages are drawn or printed.
#
#   tools/audit_print.sh <edition> <its pack: folder or zip>
#
# PRINT_PAGES=3-60 for some pages. The figures of each page are in
# $PRINT_OUT/<edition>.jsonl (default build/print_audit). Ends with 1 when a
# page fails, was not drawn or was not checked, or a run of the test ends badly.
# Needs poppler (pdftoppm) and Ghostscript (gs). One flutter process at a time,
# at low priority, 100 pages each. PRINT_RUN is a command to run each of them
# through, for machines that share their work by a queue.
#
# The sheets as they are printed, and the pages of every surah, juz, hizb and
# quarter, are checked by tools/audit_print_sheets.sh.
set -u
edition=${1:?edition} pack=${2:?folder or zip of its pack}
pack=$(cd "$(dirname "$pack")" && pwd)/$(basename "$pack")
cd "$(dirname "$0")/.."
for need in pdftoppm gs python3; do
  command -v $need >/dev/null || { echo "$need is not installed"; exit 1; }
done
export PRINT_OUT=${PRINT_OUT:-build/print_audit}
mkdir -p "$PRINT_OUT"
if [ -f "$pack" ]; then
  # In the system's temporary folder, which it cleans itself.
  unpacked=$(mktemp -d)
  unzip -qj "$pack" -d "$unpacked" || exit 1
  pack=$unpacked
fi
count=$(ls "$pack" | sed -nE 's/^p?0*([0-9]+)\.(svg|svg\.xz|png)$/\1/p' | sort -n | tail -1)
: "${count:?no pages in $pack}"
range=${PRINT_PAGES:-1-$count}
first=${range%-*} last=${range#*-}
: >"$PRINT_OUT/$edition.jsonl"
: >"$PRINT_OUT/$edition.log"
broken=0
for ((a = first; a <= last; a += 100)); do
  b=$((a + 99)); [ $b -gt "$last" ] && b=$last
  PRINT_AUDIT=$edition HIDE_PACK=$pack PRINT_PAGES=$a-$b \
    ${PRINT_RUN:-nice -n 15} flutter test --no-pub -j 1 \
    test/tools/print_audit_test.dart >>"$PRINT_OUT/$edition.log" 2>&1 || {
    broken=1
    echo "$edition $a-$b failed: see $PRINT_OUT/$edition.log"
    grep -aE "never drawn|pictures, exit|Error:|Exception:|Expected:|Actual:" \
      "$PRINT_OUT/$edition.log" | tail -12
  }
done
python3 - "$PRINT_OUT/$edition.jsonl" "$edition" "$first" "$last" <<'PY'
import collections, json, sys
path, edition, first, last = sys.argv[1], sys.argv[2], *map(int, sys.argv[3:])
pages = {}
for line in open(path):
    r = json.loads(line)
    if not r.get('lines only'): pages[r['page']] = r
want = range(first, last + 1)
missed = [p for p in want if p not in pages]
empty = [p for p in want if p in pages and pages[p].get('no text')]
# The Shamarly's cover alone has no text.
odd = [p for p in empty if (edition, p) != ('shamarly', 1)]
bad = {k: [p for p in want if p in pages and pages[p][k]] for k in ('screen', 'print')}
print(f'{edition}: checked {len(want) - len(missed)}/{len(want)}; '
      f'on screen {len(bad["screen"])} fail; printed {len(bad["print"])} fail'
      + (f'; no text on {empty}' if empty else ''))
for k, ps in bad.items():
    for p in ps:
        print(f'    {k} {p}: ' + '; '.join(pages[p][k][:4]))
if missed: print('    NOT CHECKED:', *missed)
if odd: print('    NO TEXT FOUND:', *odd)
# A basmala is the same drawing on every page: as many pieces are kept of it.
# Its line is the last without text before a surah's first.
n = collections.Counter()
rows = collections.defaultdict(list)
for p in want:
    kept = pages.get(p, {}).get('kept', [])
    js = {j for j, _ in kept}
    for j, k in kept:
        if j >= 0 and j + 1 not in js:
            n[k] += 1
            rows[k].append(p)
print('    pieces kept on the last line before a text:',
      ', '.join(f'{k}: {c}' + (f' (pages {" ".join(map(str, rows[k][:6]))})' if c < 4 else '')
                for k, c in n.most_common()))
sys.exit(bool(missed or odd or bad['screen'] or bad['print']))
PY
[ $? -eq 0 ] && [ $broken -eq 0 ]
