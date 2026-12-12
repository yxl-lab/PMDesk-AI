#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT

swiftc -parse-as-library -swift-version 5 -target "$(uname -m)-apple-macosx14.0" \
    Sources/PMDeskAI/{Brand,Model,Library,Sample,Templates,CSV,Store,Identity,EditorInspector,Planning}.swift \
    Tests/Planning/*.swift -o "$scratch/checks"
"$scratch/checks" "$scratch"
