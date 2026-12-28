#!/bin/bash
# Scores the text rules on saved speech model output. Usage: scripts/eval.sh [dev|held]
set -euo pipefail
cd "$(dirname "$0")/.."
swift build -c release --product murmur-bench > build/bench-build.log 2>&1 || { grep error: build/bench-build.log; exit 1; }
"$(swift build -c release --show-bin-path)/murmur-bench" score eval/cases.tsv "${HEARD:-build/heard.json}" "${1:-}"
