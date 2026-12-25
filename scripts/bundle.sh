#!/bin/bash
# Builds build/Murmur.app, not signed yet.
set -euo pipefail
cd "$(dirname "$0")/.."

swift build -c release --product Murmur
bin="$(swift build -c release --show-bin-path)"

app="build/Murmur.app"
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" "$app/Contents/Frameworks"
cp "$bin/Murmur" "$app/Contents/MacOS/Murmur"
cp Resources/Info.plist "$app/Contents/Info.plist"
cp Resources/Murmur.icns "$app/Contents/Resources/Murmur.icns"
ditto "$bin/Sparkle.framework" "$app/Contents/Frameworks/Sparkle.framework"
# Murmur is not sandboxed, so Sparkle does not need its helper services.
rm -rf "$app/Contents/Frameworks/Sparkle.framework/XPCServices" "$app/Contents/Frameworks/Sparkle.framework/Versions/B/XPCServices"
