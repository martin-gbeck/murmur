#!/bin/bash
# Build and package Murmur.app.
#
#   ./packaging/build.sh                 → dist/Murmur.app, ad-hoc signed
#   SIGN_IDENTITY="Developer ID Application: …" ./packaging/build.sh
#                                        → Developer ID signed (hardened runtime)
#   ARCHS="arm64 x86_64" not supported in v1; arm64 only.
set -euo pipefail
cd "$(dirname "$0")/.."

echo "==> swift build -c release"
swift build -c release --arch arm64
# Where the binary lands depends on the Swift version, so ask instead of guessing.
BIN="$(swift build -c release --arch arm64 --show-bin-path)/Murmur"

APP=dist/Murmur.app
rm -rf dist
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

echo "==> assembling bundle"
cp "$BIN" "$APP/Contents/MacOS/Murmur"
cp Resources/Info.plist "$APP/Contents/Info.plist"
# Files from a ZIP download are quarantined, and cp carries the flag along.
xattr -dr com.apple.quarantine "$APP"

echo "==> codesign"
if [[ -n "${SIGN_IDENTITY:-}" ]]; then
    # The entitlements file asks for the microphone, which the hardened runtime
    # otherwise blocks. Notarization needs the runtime and the timestamp.
    codesign --force --options runtime --timestamp \
        --entitlements packaging/Murmur.entitlements \
        --sign "$SIGN_IDENTITY" "$APP"
else
    codesign --force --deep --sign - "$APP"
fi

codesign --verify --verbose=2 "$APP"
echo "==> done: $APP"
