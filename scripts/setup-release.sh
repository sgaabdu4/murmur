#!/bin/bash
# Run once by the owner. Saves what a release needs in GitHub's release environment, which waits for the owner's approval, and the public update key in Info.plist.
set -euo pipefail
cd "$(dirname "$0")/.."

repo="sgaabdu4/murmur"
tools=".build/artifacts/sparkle/Sparkle/bin"
gh auth status >/dev/null
[ -x "$tools/generate_keys" ] || swift package resolve

newest() { ls -t "$HOME"/Downloads/$1 2>/dev/null | sed -n 1p || true; }

certificate="$(newest '*.p12')"
notary="$(newest 'AuthKey_*.p8')"
[ -n "$certificate" ] || { echo "There is no .p12 file in Downloads. Export the Developer ID certificate from Keychain Access first."; exit 1; }
[ -n "$notary" ] || { echo "There is no AuthKey .p8 file in Downloads."; exit 1; }
key_id="$(basename "$notary" .p8)"; key_id="${key_id#AuthKey_}"; key_id="${key_id%% *}"
echo "Certificate: $certificate"
echo "Apple key:   $notary"
read -r -p "Are these right? Type y: " answer
[ "$answer" = "y" ] || exit 1

read -r -s -p "Password you gave the .p12: " password; echo
subject="$(/usr/bin/openssl pkcs12 -in "$certificate" -nokeys -clcerts -passin stdin 2>/dev/null <<<"$password" | /usr/bin/openssl x509 -noout -subject 2>/dev/null || true)"
[[ "$subject" == *"Developer ID Application"* ]] || { echo "That password did not open it, or it is not a Developer ID Application certificate."; exit 1; }
/usr/bin/openssl pkcs12 -in "$certificate" -nocerts -nodes -passin stdin 2>/dev/null <<<"$password" | grep "PRIVATE KEY" >/dev/null || { echo "The .p12 has no private key in it. Export it from My Certificates."; exit 1; }
echo "The Issuer ID is on https://appstoreconnect.apple.com/access/integrations/api, above the list of keys."
echo "It looks like 12345678-abcd-1234-abcd-1234567890ab."
while true; do
  read -r -p "Issuer ID: " issuer
  issuer="${issuer//[[:space:]]/}"
  if [[ ! "$issuer" =~ ^[0-9a-fA-F]{8}(-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}$ ]]; then echo "That is not an Issuer ID. Try again."; continue; fi
  echo "Checking the Apple key"
  xcrun notarytool history --key "$notary" --key-id "$key_id" --issuer "$issuer" >/dev/null && break
  echo "Apple did not accept that. Check the Issuer ID and try again, or press Control C to stop."
done

"$tools/generate_keys" --account murmur >/dev/null
public="$("$tools/generate_keys" --account murmur -p)"
folder="$(mktemp -d)"
trap 'rm -rf "$folder"' EXIT
"$tools/generate_keys" --account murmur -x "$folder/sparkle" >/dev/null

base64 -i "$certificate" | gh secret set CERTIFICATE -R "$repo" --env release
printf '%s' "$password" | gh secret set CERTIFICATE_PASSWORD -R "$repo" --env release
gh secret set NOTARY_KEY -R "$repo" --env release < "$notary"
printf '%s' "$key_id" | gh secret set NOTARY_KEY_ID -R "$repo" --env release
printf '%s' "$issuer" | gh secret set NOTARY_ISSUER -R "$repo" --env release
gh secret set SPARKLE_KEY -R "$repo" --env release < "$folder/sparkle"

for old in CERTIFICATE CERTIFICATE_PASSWORD NOTARY_KEY NOTARY_KEY_ID NOTARY_ISSUER SPARKLE_KEY; do gh secret delete "$old" -R "$repo" 2>/dev/null || true; done

plutil -replace SUPublicEDKey -string "$public" Resources/Info.plist
echo "Done. The secrets are on GitHub and the public update key is in Resources/Info.plist."
