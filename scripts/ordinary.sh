#!/bin/bash
# Scores Murmur on real people's everyday speech, with names listed that nobody says. Usage: scripts/ordinary.sh [OLD.json]
set -euo pipefail
cd "$(dirname "$0")/.."
folder="${FOLDER:-build/real-voices}"
export WORDS="${WORDS:-Claude,Codex,Tailscale,RustDesk,Paystack,Green Motion,Siobhan,Nguyen,Priya,Kowalski,Supabase,Vercel,Figma,Notion,Kubernetes,Postgres,Grafana,Terraform,Argos,Ocado,Monzo,Klarna,Revolut,Aisha,Yusuf,Caoimhe,Oluwaseun,Zainab,Rhys,Hermione,Leicester,Loughborough,Wojciech}"
swift build -c release --product murmur-bench > build/bench-build.log 2>&1 || { grep error: build/bench-build.log; exit 1; }
bench="$(swift build -c release --show-bin-path)/murmur-bench"
"$bench" hear "$folder/clips" "$folder/heard.json"
"$bench" write "$folder/heard.json" "$folder/written.json"
python3 eval/ordinary.py score "$folder" "$folder/written.json" "$WORDS" "$@"
