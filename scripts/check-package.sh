#!/usr/bin/env bash
# Test an isolated copy of the exact artifact, including both architectures and its first-launch path.
set -euo pipefail
cd "$(dirname "$0")/../dist"
version=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' ../Info.plist)
file="PMDesk-AI-$version-universal.dmg"
shasum -a 256 -c "$file.sha256"
hdiutil verify "$file" >/dev/null
scratch=$(mktemp -d)
volume="$scratch/volume"
process=""
mounted=""
cleanup() {
    if [[ -n "$process" ]]; then
        kill "$process" 2>/dev/null || true
        wait "$process" 2>/dev/null || true
    fi
    if [[ -n "$mounted" ]]; then
        hdiutil detach "$volume" >/dev/null || return
    fi
    rm -rf "$scratch"
}
trap cleanup EXIT
mkdir "$volume" "$scratch/home"
hdiutil attach -readonly -nobrowse -mountpoint "$volume" "$file" >/dev/null
mounted=yes
test "$(readlink "$volume/Applications")" = /Applications
app="$scratch/PMDesk AI.app"
ditto "$volume/PMDesk AI.app" "$app"
hdiutil detach "$volume" >/dev/null
mounted=""
diff -qr "$app" "PMDesk AI.app"
codesign --verify --deep --strict --verbose=2 "$app"
program="$app/Contents/MacOS/PMDeskAI"
lipo "$program" -verify_arch arm64 x86_64
lipo -archs "$program"
test "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$app/Contents/Info.plist")" = "io.github.yxl-lab.Roadsprig"
for resource in AppIcon.icns Artwork/Strand.jpg Artwork/PMDeskIcon.png en.lproj/InfoPlist.strings zh-Hans.lproj/InfoPlist.strings; do
    test -s "$app/Contents/Resources/$resource"
done
test "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$app/Contents/Info.plist")" = "$version"
test "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$app/Contents/Info.plist")" = PMDeskAI
test "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleName' "$app/Contents/Info.plist")" = "PMDesk AI"
for lang in en zh-Hans; do
    strings="$app/Contents/Resources/$lang.lproj/InfoPlist.strings"
    plutil -lint "$strings"
    title="PMDesk AI ｜ Workspace for Product Managers"
    if [[ "$lang" == zh-Hans ]]; then title="PMDesk AI ｜ 产品经理工作台"; fi
    test "$(plutil -extract CFBundleName raw -o - "$strings")" = "PMDesk AI"
    test "$(plutil -extract CFBundleDisplayName raw -o - "$strings")" = "$title"
done
if [[ "${1:-}" == "--launch" ]]; then
    for run in 1 2; do
        HOME="$scratch/home" CFFIXED_USER_HOME="$scratch/home" "$program" >"$scratch/output" 2>&1 &
        process=$!
        sleep 3
        cat "$scratch/output"
        kill -0 "$process"
        db="$scratch/home/Library/Application Support/Roadsprig/Library.sqlite"
        test -f "$db"
        test "$(sqlite3 "$db" 'PRAGMA integrity_check;')" = ok
        kill "$process"
        wait "$process" 2>/dev/null || true
        process=""
        echo "Launch $run passed"
    done
fi
