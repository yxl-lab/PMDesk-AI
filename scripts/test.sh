#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
swift build
./scripts/test-core.sh
./scripts/test-links.sh
./scripts/test-csv.sh
./scripts/test-breakdown.sh
./scripts/test-ai.sh
./scripts/test-editor.sh
if [[ "${1:-}" == "--ui" ]]; then
    ./scripts/test-editor.sh --ui
    ./scripts/test-planning.sh
    ./scripts/test-link-window.sh
    ./scripts/render.sh
    ./scripts/journey.sh
fi
