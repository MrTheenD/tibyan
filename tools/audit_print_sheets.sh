#!/bin/bash
# The audit of what tools/audit_print.sh does not look at: the A4 sheets as
# the app makes them, each held against its page on screen at the same scale;
# and the pages printed for every surah, juz, hizb and quarter of the edition,
# which must be those that hold it, in order and once each.
#
#   tools/audit_print_sheets.sh <edition> <its pack: folder or zip>
#
# PRINT_PAGES=1,2,50 for the pages of the sheets (sixteen across the mushaf
# when not given; every scope is checked always). The files and the logs are
# left in $PRINT_OUT (default build/print_audit). Ends with 1 on any failure.
# Needs poppler (pdftoppm) and Ghostscript (gs), about 2 GB of memory.
set -u
edition=${1:?edition} pack=${2:?folder or zip of its pack}
pack=$(cd "$(dirname "$pack")" && pwd)/$(basename "$pack")
cd "$(dirname "$0")/.."
for need in pdftoppm gs; do
  command -v $need >/dev/null || { echo "$need is not installed"; exit 1; }
done
mkdir -p "${PRINT_OUT:=build/print_audit}"
export PRINT_OUT
if [ -f "$pack" ]; then
  unpacked=$(mktemp -d)
  unzip -qj "$pack" -d "$unpacked" || exit 1
  pack=$unpacked
fi
export HIDE_PACK=$pack
pages=1,2,3,50,77,187,255,293,312,361,440,502,528,560,583,604
[ "$edition" = shamarly ] &&
  pages=1,2,3,50,77,187,255,293,312,361,387,440,470,495,507,522
bad=0
run() { # <what> <marks expected in its log>
  local log=$PRINT_OUT/${edition}_$1.log
  ${PRINT_RUN:-nice -n 15} flutter test --no-pub -j 1 \
    "test/tools/print_$1_audit_test.dart" >"$log" 2>&1
  local code=$?
  grep -aE "^(SHEET|SCOPES) |never drawn|pictures, exit|Error:|Exception:|Expected:|Actual:" "$log"
  if [ $code -ne 0 ] || ! grep -aqE "^(SHEET|SCOPES) " "$log"; then
    bad=1
    echo "$edition $1 failed: see $log"
  fi
}
PRINT_SHEETS=$edition PRINT_PAGES=${PRINT_PAGES:-$pages} run sheets
PRINT_SCOPES=$edition run scopes
exit $bad
