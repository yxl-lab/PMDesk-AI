#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p dist
tmp=$(mktemp -d "$PWD/dist/.stage-XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT
app="$tmp/Roadsprig.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
binary="$app/Contents/MacOS/Roadsprig"
plutil -lint Info.plist
cp Info.plist "$app/Contents/"
cp assets/AppIcon.icns "$app/Contents/Resources/"
if [[ "$*" == "--universal" ]]; then
    for arch in arm64 x86_64; do
        swiftc -parse-as-library -O -whole-module-optimization -target "$arch-apple-macosx14.0" \
            -module-name Roadsprig Sources/Roadsprig/*.swift -o "$tmp/$arch"
    done
    lipo -create "$tmp/arm64" "$tmp/x86_64" -output "$binary"
    lipo "$binary" -verify_arch arm64 x86_64
    flavor=universal
else
    swift build -c release
    cp "$(swift build -c release --show-bin-path)/Roadsprig" "$binary"
    flavor=$(uname -m)
fi
strip -x "$binary"
codesign --force --sign - --timestamp=none "$app"
codesign --verify --strict --verbose=2 "$app"
version=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' Info.plist)
file="Roadsprig-$version-$flavor.dmg"
mkdir "$tmp/image"
mv "$app" "$tmp/image/"
ln -s /Applications "$tmp/image/Applications"
hdiutil create -volname Roadsprig -format UDZO -srcfolder "$tmp/image" "$tmp/$file"
hdiutil verify "$tmp/$file" >/dev/null
if [ -e dist/Roadsprig.app ]; then
    test "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' dist/Roadsprig.app/Contents/Info.plist)" = "io.github.yxl-lab.Roadsprig"
    mv dist/Roadsprig.app "$tmp/previous.app"
fi
mv "$tmp/image/Roadsprig.app" dist/
mv "$tmp/$file" dist/
(cd dist && shasum -a 256 "$file" > "$file.sha256" && cat "$file.sha256")
