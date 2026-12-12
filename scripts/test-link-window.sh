#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT
sources=()
for source in Sources/Roadsprig/*.swift; do
    [[ "$source" == */App.swift ]] || sources+=("$source")
done
swiftc -parse-as-library -swift-version 5 -target "$(uname -m)-apple-macosx14.0" -j 4 \
    "${sources[@]}" Tests/Links/Window.swift -o "$scratch/test-link-window"
"$scratch/test-link-window" "$scratch"
