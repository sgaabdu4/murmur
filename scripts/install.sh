#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

identity="$(security find-identity -v -p codesigning | sed -n 's/.*"\(Apple Development: .*\)"/\1/p' | sed -n 1p)"
[ -n "$identity" ] || { echo "No Apple Development certificate found"; exit 1; }
team="$(security find-certificate -c "$identity" -p | openssl x509 -noout -subject -nameopt multiline | sed -n 's/ *organizationalUnitName *= //p')"
[ -n "$team" ] || { echo "Could not read the team from the certificate"; exit 1; }

scripts/bundle.sh
app="build/Murmur.app"

# The rule names the team, not one certificate, so permissions survive rebuilds and renewals.
rule="=designated => identifier \"com.abid.murmur\" and anchor apple generic and certificate leaf[subject.OU] = \"$team\""
sparkle="$app/Contents/Frameworks/Sparkle.framework"
for part in "$sparkle/Versions/B/Autoupdate" "$sparkle/Versions/B/Updater.app" "$sparkle"; do
  codesign --force --timestamp=none --sign "$identity" "$part"
done
codesign --force --timestamp=none --sign "$identity" --requirements "$rule" "$app"
codesign --verify --strict "$app"

osascript -e 'tell application id "com.abid.murmur" to quit' >/dev/null 2>&1 || true
sleep 1
ditto "$app" /Applications/Murmur.app
open /Applications/Murmur.app
echo "Installed Murmur"
