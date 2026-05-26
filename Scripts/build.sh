#!/usr/bin/env bash
# Scripts/build.sh — Lint, build, test, and run/install OstroSwift.
#
# Usage:
#   ./Scripts/build.sh          # dev  — debug build, run directly in this terminal
#   ./Scripts/build.sh prod     # prod — release build, install to /Applications
#
set -euo pipefail
cd "$(dirname "$0")/.."

MODE="${1:-dev}"
APP_NAME="OstroSwift"
INSTALL_DIR="/Applications"

# ── SwiftLint ────────────────────────────────────────────────────────────────
echo "=== SwiftLint ==="
if command -v swiftlint &>/dev/null; then
    swiftlint --strict
else
    echo "swiftlint not found — skipping (install via: brew install swiftlint)"
fi
echo ""

# ── Build & Test ─────────────────────────────────────────────────────────────
if [[ "$MODE" == "prod" ]]; then
    echo "=== Build (release) ==="
    swift build -c release

    echo ""
    echo "=== Tests ==="
    swift test

    # Locate the built executable
    EXEC_PATH="$(swift build -c release --show-bin-path)/$APP_NAME"

    echo ""
    echo "=== Install → $INSTALL_DIR/$APP_NAME ==="
    cp "$EXEC_PATH" "$INSTALL_DIR/$APP_NAME"
    echo "Installed. Launch from Spotlight or: open -a $APP_NAME"

else
    echo "=== Build (debug) ==="
    swift build

    echo ""
    echo "=== Tests ==="
    swift test

    # Run in the foreground — closing this terminal kills the app.
    EXEC_PATH="$(swift build --show-bin-path)/$APP_NAME"
    echo ""
    echo "=== Launching $APP_NAME in dev mode (Ctrl-C or close terminal to quit) ==="
    exec "$EXEC_PATH"
fi
