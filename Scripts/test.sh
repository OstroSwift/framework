#!/usr/bin/env bash
# Scripts/test.sh — Run the full test suite.
set -euo pipefail
cd "$(dirname "$0")/.."
echo "Running tests..."
swift test
