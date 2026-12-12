#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
scratch="$(mktemp -d)"
server=""
cleanup() {
    if [[ -n "$server" ]]; then
        kill "$server" 2>/dev/null || true
        wait "$server" 2>/dev/null || true
    fi
    rm -rf "$scratch"
}
trap cleanup EXIT
swiftc -swift-version 5 -target "$(uname -m)-apple-macosx14.0" \
    Sources/PMDeskAI/{Brand,AI*}.swift Tests/AI/Checks.swift -o "$scratch/checks"
python3 Tests/AI/mock.py "$scratch/port" &
server=$!
for _ in {1..100}; do
    [[ -s "$scratch/port" ]] && break
    kill -0 "$server"
    sleep 0.05
done
"$scratch/checks" "$(cat "$scratch/port")"
