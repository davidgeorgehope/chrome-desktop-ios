#!/bin/bash
# Persistent, resume-safe build of Chrome Desktop (views) for the iPhone device.
# Run by LaunchAgent com.davidhope.chrome-views-build (see install-views-build-agent.sh).
# out/ is disposable (disk cleanups delete it), so everything the build needs is
# recreated here: args.gn comes from args-views-device.gn beside this script,
# never from a previous out dir. Re-running is a no-op when the build is current.
set -u
export TMPDIR=/tmp TMP=/tmp
ROOT=${CHROMIUM_BUILD_ROOT:-$HOME/chromium-build}
export PATH=$ROOT/depot_tools:/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin
HERE=$(cd "$(dirname "$0")" && pwd)
ARGS=${VIEWS_ARGS_GN:-$HERE/args-views-device.gn}
D=$ROOT/logs/views-device
S=$D/build.status
OUT=out/Release-iphoneos-views
TARGET=chrome/browser/ui/views/ios:chrome_views_ios
MIN_FREE_GB=${MIN_FREE_GB:-20}
mkdir -p "$D"
[ -f "$ARGS" ] || { echo "EXIT 2 missing $ARGS $(date '+%F %T %Z')" > "$S"; exit 0; }
cd "$ROOT/chromium/src" || { echo "EXIT 2 no src $(date '+%F %T %Z')" > "$S"; exit 0; }

free_gb() { df -k /System/Volumes/Data | awk 'NR==2{print int($4/1048576)}'; }
while [ "$(free_gb)" -lt "$MIN_FREE_GB" ]; do
  echo "LOW_DISK waiting free=$(free_gb)GB need=${MIN_FREE_GB}GB $(date '+%F %T %Z')" > "$S"; sleep 120
done

mkdir -p "$OUT"
if ! cmp -s "$ARGS" "$OUT/args.gn" || [ ! -f "$OUT/build.ninja" ]; then
  cp "$ARGS" "$OUT/args.gn"
  echo "GN_GEN $(date '+%F %T %Z')" > "$S"
  if ! gn gen "$OUT" --root-target=//$TARGET >> "$D/build.log" 2>&1; then
    echo "EXIT 3 gn gen failed $(date '+%F %T %Z')" > "$S"; exit 0
  fi
fi

for attempt in 1 2 3 4 5; do
  echo "RUNNING attempt=$attempt $(date '+%F %T %Z')" > "$S"
  nice -n 15 autoninja -k 0 -j "${JOBS:-6}" -C "$OUT" $TARGET >> "$D/build.log" 2>&1
  rc=$?
  [ $rc = 0 ] && break
  echo "attempt $attempt rc=$rc $(date '+%F %T %Z')" >> "$D/build.log"
  sleep 30
done
echo "EXIT $rc $(date '+%F %T %Z')" > "$S"
exit 0
