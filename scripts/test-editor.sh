#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

if [[ $# -gt 1 || (${1:-} != "" && $1 != "--ui") ]]; then
    echo "Usage: $0 [--ui]" >&2
    exit 2
fi

scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT
swiftc -swift-version 5 -target "$(uname -m)-apple-macosx14.0" \
    Sources/PMDeskAI/{Brand,Model,Library,CSV,Store,Sample,Templates,Identity,AI*,Editor*}.swift \
    Tests/Editor/*.swift -o "$scratch/checks"
"$scratch/checks" "$scratch" "$@"
