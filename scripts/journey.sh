#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p .build
files=()
for src in Sources/Roadsprig/*.swift; do
    [[ "$src" == */App.swift ]] || files+=("$src")
done
swiftc -target "$(uname -m)-apple-macosx14.0" -parse-as-library -j 4 "${files[@]}" Tests/Journey.swift -o .build/journey
.build/journey "${1:-.build/walkthrough}"
