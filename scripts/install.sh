#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

swift build -c release --product Murmur
bin="$(swift build -c release --show-bin-path)"

identity="$(security find-identity -v -p codesigning | sed -n 's/.*"\(Apple Development: .*\)"/\1/p' | sed -n 1p)"
[ -n "$identity" ] || { echo "No Apple Development certificate found"; exit 1; }
team="$(security find-certificate -c "$identity" -p | openssl x509 -noout -subject -nameopt multiline | sed -n 's/ *organizationalUnitName *= //p')"
[ -n "$team" ] || { echo "Could not read the team from the certificate"; exit 1; }

app="build/Murmur.app"
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp "$bin/Murmur" "$app/Contents/MacOS/Murmur"
cp Resources/Info.plist "$app/Contents/Info.plist"
cp Resources/Murmur.icns "$app/Contents/Resources/Murmur.icns"

# The rule names the team, not one certificate, so permissions survive rebuilds and renewals.
rule="=designated => identifier \"com.abid.murmur\" and anchor apple generic and certificate leaf[subject.OU] = \"$team\""
codesign --force --timestamp=none --sign "$identity" --requirements "$rule" "$app"
codesign --verify --strict "$app"

osascript -e 'tell application id "com.abid.murmur" to quit' >/dev/null 2>&1 || true
sleep 1
ditto "$app" /Applications/Murmur.app
open /Applications/Murmur.app
echo "Installed Murmur"
