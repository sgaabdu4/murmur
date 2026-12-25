#!/bin/bash
# Makes build/release/Murmur-VERSION.dmg, signed with Developer ID.
# With NOTARY_KEY, NOTARY_KEY_ID and NOTARY_ISSUER set, Apple checks it too.
# With SPARKLE_KEY set, it also writes the update feed.
# Give it an app that is already built, and it only signs, so the keys are never near a build.
set -euo pipefail
cd "$(dirname "$0")/.."

version="${1:?Usage: scripts/release.sh 1.0.0 [Murmur.app]}"
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "The version must look like 1.0.0"; exit 1; }
repo="https://github.com/sgaabdu4/murmur"
app="build/Murmur.app"
out="build/release"
dmg="$out/Murmur-$version.dmg"

identity="$(security find-identity -v -p codesigning | sed -n 's/.*"\(Developer ID Application: .*\)"/\1/p' | sed -n 1p)"
[ -n "$identity" ] || { echo "No Developer ID Application certificate found"; exit 1; }

if [ -z "${2:-}" ]; then scripts/bundle.sh; elif [ "$2" != "$app" ]; then echo "The app must be at $app"; exit 1; fi
[ -d "$app" ] || { echo "$app is missing"; exit 1; }
plist="$app/Contents/Info.plist"
plutil -replace CFBundleShortVersionString -string "$version" "$plist"
plutil -replace CFBundleVersion -string "$version" "$plist"
plutil -replace SUFeedURL -string "$repo/releases/latest/download/appcast.xml" "$plist"
plutil -extract SUPublicEDKey raw "$plist" >/dev/null 2>&1 || echo "Warning: Info.plist has no SUPublicEDKey, so updates will not work"

sign() { codesign --force --options runtime --timestamp --sign "$identity" "$@"; }
sparkle="$app/Contents/Frameworks/Sparkle.framework"
sign "$sparkle/Versions/B/Autoupdate"
sign "$sparkle/Versions/B/Updater.app"
sign "$sparkle"
sign --entitlements Resources/Murmur.entitlements "$app"
codesign --verify --deep --strict "$app"

rm -rf "$out"
mkdir -p "$out/dmg"
ditto "$app" "$out/dmg/Murmur.app"
ln -s /Applications "$out/dmg/Applications"
hdiutil create -quiet -volname Murmur -srcfolder "$out/dmg" -format ULFO "$dmg"
rm -rf "$out/dmg"
sign "$dmg"

if [ -n "${NOTARY_KEY:-}" ]; then
  answer="$(xcrun notarytool submit "$dmg" --key "$NOTARY_KEY" --key-id "$NOTARY_KEY_ID" --issuer "$NOTARY_ISSUER" --wait --output-format json)"
  echo "$answer"
  [ "$(plutil -extract status raw - <<<"$answer")" = "Accepted" ] || { echo "Apple did not accept the app"; exit 1; }
  xcrun stapler staple "$dmg"
  spctl --assess --type open --context context:primary-signature "$dmg"
else
  echo "Skipped Apple's check, because NOTARY_KEY is not set"
fi

if [ -n "${SPARKLE_KEY:-}" ]; then
  tools=".build/artifacts/sparkle/Sparkle/bin"
  "$tools/generate_appcast" --ed-key-file - --download-url-prefix "$repo/releases/download/v$version/" --link "$repo" "$out" <<<"$SPARKLE_KEY"
  grep -q 'edSignature' "$out/appcast.xml" || { echo "The update feed is not signed"; exit 1; }
else
  echo "Skipped the update feed, because SPARKLE_KEY is not set"
fi
echo "Made $dmg"
