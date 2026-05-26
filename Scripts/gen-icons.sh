#!/usr/bin/env bash
# Scripts/gen-icons.sh — Generate app icon set from a single 1024x1024 source PNG.
# Usage: ./Scripts/gen-icons.sh path/to/icon-1024.png
set -euo pipefail

SRC="${1:-}"
if [[ -z "$SRC" ]]; then
  echo "Usage: $0 <path-to-1024x1024-source.png>"
  exit 1
fi

OUT="Assets/AppIcon.appiconset"
mkdir -p "$OUT"

declare -a SIZES=(16 32 64 128 256 512 1024)
for SIZE in "${SIZES[@]}"; do
  sips -z "$SIZE" "$SIZE" "$SRC" --out "$OUT/icon-${SIZE}.png" > /dev/null
done

echo "Icons written to $OUT/"
echo "Add them to your Xcode / SPM asset catalog."
