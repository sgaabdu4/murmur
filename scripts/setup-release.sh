#!/bin/bash
# Run once by the owner. Saves what a release needs in GitHub's secrets, and the public update key in Info.plist.
set -euo pipefail
cd "$(dirname "$0")/.."

repo="sgaabdu4/murmur"
tools=".build/artifacts/sparkle/Sparkle/bin"
gh auth status >/dev/null
[ -x "$tools/generate_keys" ] || swift package resolve

ask_file() {
  local path
  read -r -e -p "$1 (drag the file here): " path
  path="${path//\\ / }"; path="${path%"${path##*[![:space:]]}"}"; path="${path#\'}"; path="${path%\'}"
  [ -f "$path" ] || { echo "There is no file at $path" >&2; exit 1; }
  printf '%s' "$path"
}

certificate="$(ask_file "Developer ID certificate, .p12")"
read -r -s -p "Password you gave the .p12: " password; echo
notary="$(ask_file "App Store Connect key, .p8")"
read -r -p "Key ID: " key_id
read -r -p "Issuer ID: " issuer

echo "Checking the Apple key"
xcrun notarytool history --key "$notary" --key-id "$key_id" --issuer "$issuer" >/dev/null

"$tools/generate_keys" --account murmur >/dev/null
public="$("$tools/generate_keys" --account murmur -p)"
folder="$(mktemp -d)"
trap 'rm -rf "$folder"' EXIT
"$tools/generate_keys" --account murmur -x "$folder/sparkle" >/dev/null

base64 -i "$certificate" | gh secret set CERTIFICATE -R "$repo"
printf '%s' "$password" | gh secret set CERTIFICATE_PASSWORD -R "$repo"
gh secret set NOTARY_KEY -R "$repo" < "$notary"
printf '%s' "$key_id" | gh secret set NOTARY_KEY_ID -R "$repo"
printf '%s' "$issuer" | gh secret set NOTARY_ISSUER -R "$repo"
gh secret set SPARKLE_KEY -R "$repo" < "$folder/sparkle"

plutil -replace SUPublicEDKey -string "$public" Resources/Info.plist
echo "Done. The secrets are on GitHub and the public update key is in Resources/Info.plist."
