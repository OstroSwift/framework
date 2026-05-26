#!/usr/bin/env bash
# Scripts/build.sh — Lint, build, and test the app in debug mode.
set -euo pipefail
cd "$(dirname "$0")/.."

echo "=== SwiftLint ==="
if command -v swiftlint &>/dev/null; then
    swiftlint --strict
else
    echo "swiftlint not found — skipping (install via: brew install swiftlint)"
fi

echo ""
echo "=== Build ==="
swift build

echo ""
echo "=== Tests ==="
swift test

echo ""
echo "Done. Run with: swift run"
