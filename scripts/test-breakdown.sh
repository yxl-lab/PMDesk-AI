#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT
swiftc -swift-version 5 -target "$(uname -m)-apple-macosx14.0" \
    Sources/PMDeskAI/{Brand,Model,Library,CSV,Store,Sample,Templates,Identity,TaskBreakdown}.swift \
    Tests/Breakdown/*.swift -o "$scratch/breakdown"
"$scratch/breakdown" "$scratch"
