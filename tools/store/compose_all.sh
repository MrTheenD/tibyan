#!/usr/bin/env bash
# Composes every store's screenshot set from the raw captures of
# integration_test/store_shots_test.dart (see tools/store/README.md).
#
#   tools/store/compose_all.sh <shots-dir>
#
# <shots-dir> holds the raw folders (raw-iphone, raw-android, raw-tab7,
# raw-tab10, raw-ipad-land, raw-desktop, raw-mac, raw-duo) and receives one folder per
# set under sets/.
set -euo pipefail
S=$(cd "${1:?usage: compose_all.sh <shots-dir>}" && pwd)
cd "$(dirname "$0")/../.."
T=docs/brand/store/templates
O=$S/sets
c() { python3 tools/store/compose_store_shots.py "$@" > /dev/null; }

for L in ar en; do
  c $T/iphone_6.3/1206x2622 "$S/raw-iphone" "$O/iphone-6.3/$L" --lang $L \
    --also "1320x2868=$O/iphone-6.7/$L,1284x2778=$O/iphone-6.5/$L,1179x2556=$O/iphone-6.1/$L" &
  python3 tools/store/compose_duo.py "$S/raw-duo" "$S/raw-iphone" "$O/iphone-duo/$L" --lang $L > /dev/null &
  c $T/ipad_13/2752x2064 "$S/raw-ipad-land" "$O/ipad-13/$L" --lang $L --landscape &
  wait
  c $T/mac/2880x1800 "$S/raw-mac" "$O/mac/$L" --lang $L --landscape &
  # Windows and Linux: the same desktop captures in a plain window.
  c $T/mac/2880x1800 "$S/raw-desktop" "$O/desktop-window/$L" --lang $L --landscape --window --png &
  wait
  # Google Play and AppGallery take eight per type.
  c $T/android_phone/1080x1920 "$S/raw-android" "$O/play-phone/$L" --lang $L --eight &
  c $T/android_tablet_7/1200x1920 "$S/raw-tab7" "$O/play-tab7/$L" --lang $L --eight &
  c $T/android_tablet_10/1600x2560 "$S/raw-tab10" "$O/play-tab10/$L" --lang $L --eight &
  wait
done
for d in "$O"/*/*; do echo "$d: $(ls "$d" | wc -l | tr -d ' ')"; done
