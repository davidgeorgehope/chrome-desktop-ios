#!/bin/bash
# Install/refresh the persistent views build on the Mac mini and (re)start it.
# Copies the runner + args next to depot_tools, writes the LaunchAgent, bootstraps it.
set -eu
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=${CHROMIUM_BUILD_ROOT:-$HOME/chromium-build}
L=com.davidhope.chrome-views-build
PL=$HOME/Library/LaunchAgents/$L.plist
mkdir -p "$ROOT/logs/views-device"
for f in run-views-build.sh views-build-status.sh args-views-device.gn; do cp "$HERE/$f" "$ROOT/$f"; done
chmod +x "$ROOT/run-views-build.sh" "$ROOT/views-build-status.sh"
cat > "$PL" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>Label</key><string>$L</string>
<key>RunAtLoad</key><true/>
<key>KeepAlive</key><dict><key>SuccessfulExit</key><false/></dict>
<key>ProcessType</key><string>Background</string>
<key>AbandonProcessGroup</key><true/>
<key>ProgramArguments</key><array><string>/bin/bash</string><string>$ROOT/run-views-build.sh</string></array>
<key>StandardOutPath</key><string>$ROOT/logs/views-device/launchd.log</string>
<key>StandardErrorPath</key><string>$ROOT/logs/views-device/launchd.log</string>
</dict></plist>
PLIST
launchctl bootout gui/$(id -u)/$L 2>/dev/null || true
launchctl bootstrap gui/$(id -u) "$PL"
launchctl kickstart gui/$(id -u)/$L
echo "started $L"
