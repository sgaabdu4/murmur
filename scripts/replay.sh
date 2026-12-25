#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
murmur="$HOME/Library/Application Support/Murmur"
swift build -c release --product murmur-bench >&2
"$(swift build -c release --show-bin-path)/murmur-bench" replay "$murmur/last-day" "$murmur/words.json"
