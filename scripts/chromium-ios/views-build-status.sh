#!/bin/bash
# One-line truth for the views build: status file, live process, step count, disk.
ROOT=${CHROMIUM_BUILD_ROOT:-$HOME/chromium-build}
D=$ROOT/logs/views-device
step=$(sed 's/\x1b\[[0-9;]*m//g' "$D/build.log" 2>/dev/null | grep -oE '^\[[0-9]+/[0-9]+\]' | tail -1)
proc=$(pgrep -f 'siso|ninja' >/dev/null && echo running || echo no-build-process)
free=$(df -k /System/Volumes/Data | awk 'NR==2{print int($4/1048576)}')
echo "status=$(cat "$D/build.status" 2>/dev/null) | process=$proc | step=${step:-none} | log_mtime=$(stat -f '%Sm' "$D/build.log" 2>/dev/null) | free=${free}GB"
