#!/bin/bash
# Copies the speech models into a release of this repository, checked file by file against the originals. Safe to run again.
set -euo pipefail
cd "$(dirname "$0")/.."
tag=models-1
mac_source=https://huggingface.co/FluidInference/cohere-transcribe-2.0-nano-coreml/resolve/e7abe35295a4d6e7cea3d8c81655f7223f10b31f/q8
windows_source=https://huggingface.co/handy-computer/cohere-transcribe-2.0-nano-gguf/resolve/e964315c3683c5c767418452ccce0819f455ac11/cohere-transcribe-2.0-nano-Q6_K.gguf
windows_sha256=367ab6e7dabc0e9c439281fa65565fc47a81080bb8c7cbaafd754d6e8fd2ffaf
mac_pack=cohere-transcribe-2.0-nano-mac.zip
windows_file=cohere-transcribe-2.0-nano-Q6_K.gguf

if gh release view "$tag" --json assets --jq '.assets[].name' 2>/dev/null | grep -qx "$mac_pack"; then
    echo "The $tag release is already there."
    exit 0
fi

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/mac"
while read -r path size kind hash; do
    [[ -z "$path" || "$path" == \#* ]] && continue
    mkdir -p "$work/mac/$(dirname "$path")"
    curl -fsSL --retry 3 -o "$work/mac/$path" "$mac_source/$path"
    [[ $(stat -c %s "$work/mac/$path") == "$size" ]] || { echo "Wrong size: $path"; exit 1; }
    if [[ $kind == sha256 ]]; then
        got=$(sha256sum "$work/mac/$path" | cut -d' ' -f1)
    else
        got=$(git hash-object "$work/mac/$path")
    fi
    [[ "$got" == "$hash" ]] || { echo "Not the published file: $path"; exit 1; }
done < scripts/models.txt
(cd "$work/mac" && zip -X -r -q "$work/$mac_pack" .)

curl -fsSL --retry 3 -o "$work/$windows_file" "$windows_source"
echo "$windows_sha256  $work/$windows_file" | sha256sum -c --quiet

curl -fsSL --retry 3 -o "$work/LICENSE.txt" https://www.apache.org/licenses/LICENSE-2.0.txt
cat > "$work/notes.md" <<EOF
Unchanged copies of Cohere Transcribe 2.0 Nano, so Murmur downloads its speech model from here and nowhere else. Apache License 2.0 (LICENSE.txt).

| File | For | From | SHA-256 |
|---|---|---|---|
| $mac_pack | Mac | FluidInference/cohere-transcribe-2.0-nano-coreml at e7abe35, folder q8, the parts Murmur uses | $(sha256sum "$work/$mac_pack" | cut -d' ' -f1) |
| $windows_file | Windows | handy-computer/cohere-transcribe-2.0-nano-gguf at e964315 | $windows_sha256 |

Original model: CohereLabs/cohere-transcribe-2.0-nano. Each file was checked against the original's published hash before upload.
EOF
cat "$work/notes.md"
gh release create "$tag" --title "Speech models" --notes-file "$work/notes.md" --latest=false \
    "$work/$mac_pack" "$work/$windows_file" "$work/LICENSE.txt"
