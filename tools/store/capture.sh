#!/usr/bin/env bash
# Captures the store screens (integration_test/store_shots_test.dart).
#
#   tools/store/capture.sh <device id> <out dir> [more --dart-define flags]
#
# The tafsir audio's credit line («no ads and no profit») must not be in a
# store image, so its flag is off for the run and put back afterwards.
set -euo pipefail
D=${1:?device id}
O=${2:?output folder}
shift 2
cd "$(dirname "$0")/../.."
F=assets/config/feature_flags.json
cp "$F" "$F.keep"
trap 'mv "$F.keep" "$F"' EXIT
perl -pi -e 's/("tafsir_audio": )true/$1false/' "$F"
mkdir -p "$O"
flutter test integration_test/store_shots_test.dart -d "$D" \
  --dart-define=TIBYAN_STUDY_PREVIEW=true --dart-define=SHOTS_LANG=ar,en "$@" 2>&1 \
  | tee "$O/run.log" | python3 tools/store/join_shots.py "$O"
