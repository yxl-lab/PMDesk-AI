#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p .build
files=()
for src in Sources/Roadsprig/*.swift; do
    [[ "$src" == */App.swift ]] || files+=("$src")
done
swiftc -target "$(uname -m)-apple-macosx14.0" -parse-as-library -j 4 "${files[@]}" Tests/Render.swift -o .build/render
.build/render "${1:-.build/screens}"
