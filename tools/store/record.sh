#!/usr/bin/env bash
# Films the scenes of integration_test/store_video_test.dart.
#
#   tools/store/record.sh <device> <out dir> <ar|en> <width> [--dart-define flags]
#
# Leaves <out>/<lang>/<scene>.mp4, <width> pixels wide. The tafsir audio's
# credit line is off during the run, as in capture.sh.
set -euo pipefail
D=${1:?device}
O=${2:?output folder}
L=${3:?language}
W=${4:?width}
shift 4
PORT=${PORT:-8765}
cd "$(dirname "$0")/../.."
F=assets/config/feature_flags.json
cp "$F" "$F.keep"
mkdir -p "$O/$L"
python3 tools/store/frame_server.py "$PORT" "$O/$L" > "$O/$L.frames" 2>&1 &
SERVER=$!
trap 'mv "$F.keep" "$F"; kill $SERVER 2>/dev/null || true' EXIT
perl -pi -e 's/("tafsir_audio": )true/$1false/' "$F"
flutter test integration_test/store_video_test.dart -d "$D" \
  --dart-define=TIBYAN_STUDY_PREVIEW=true --dart-define=SHOTS_LANG="$L" \
  --dart-define=SHOTS_WIDTH="$W" --dart-define=SHOTS_PORT="$PORT" "$@" > "$O/$L.log" 2>&1 || true
grep -E "SCENEFAIL|Exception|All tests" "$O/$L.log" || true
cat "$O/$L.frames"
