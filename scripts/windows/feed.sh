#!/bin/bash
# Signs the Windows installer with the same update key as the Mac app, and writes its update feed. Runs on a Mac after scripts/release.sh.
set -euo pipefail
cd "$(dirname "$0")/../.."

version="${1:?Usage: scripts/windows/feed.sh 1.0.0 Murmur-Setup.exe}"
setup="${2:?Usage: scripts/windows/feed.sh 1.0.0 Murmur-Setup.exe}"
[ -n "${SPARKLE_KEY:-}" ] || { echo "SPARKLE_KEY is missing"; exit 1; }
repo="https://github.com/sgaabdu4/murmur"
out="build/release"

signed="$(.build/artifacts/sparkle/Sparkle/bin/sign_update --ed-key-file - "$setup" <<<"$SPARKLE_KEY")"
[[ "$signed" == *edSignature=* && "$signed" == *length=* ]] || { echo "The installer could not be signed"; exit 1; }
mkdir -p "$out"
cp "$setup" "$out/Murmur-Setup.exe"
cat > "$out/appcast-windows.xml" <<XML
<?xml version="1.0" encoding="utf-8"?>
<rss version="2.0" xmlns:sparkle="http://www.andymatuschak.org/xml-namespaces/sparkle">
  <channel>
    <title>Murmur for Windows</title>
    <item>
      <title>$version</title>
      <link>$repo</link>
      <pubDate>$(LC_ALL=C date -u '+%a, %d %b %Y %H:%M:%S +0000')</pubDate>
      <enclosure url="$repo/releases/download/v$version/Murmur-Setup.exe" sparkle:version="$version" sparkle:os="windows-x64" sparkle:installerArguments="/SILENT /SP- /NOICONS" $signed type="application/octet-stream"/>
    </item>
  </channel>
</rss>
XML
xmllint --noout "$out/appcast-windows.xml"
echo "Made $out/appcast-windows.xml"
