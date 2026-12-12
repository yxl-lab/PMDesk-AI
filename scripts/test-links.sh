#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT
swiftc -parse-as-library -swift-version 5 -target "$(uname -m)-apple-macosx14.0" \
    Sources/Roadsprig/{Model,Sample,LinkPath}.swift Tests/Links/Checks.swift -o "$scratch/links"
"$scratch/links"
