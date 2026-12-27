#!/bin/bash
# Builds "build/Window Corners.app" (ad-hoc signed). Pass --install to copy it to ~/Applications.
set -euo pipefail
cd "$(dirname "$0")"

# Build for this Mac's CPU. Ask the hardware first: under Rosetta, uname reports x86_64 on Apple silicon.
if [ "$(sysctl -n hw.optional.arm64 2>/dev/null || true)" = "1" ]; then
  ARCH="arm64"
else
  ARCH="$(uname -m)"
fi
case "$ARCH" in
  arm64|x86_64) ;;
  *) echo "Unsupported architecture: $ARCH" >&2; exit 1 ;;
esac

APP="build/Window Corners.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

swiftc -O -parse-as-library -target "$ARCH-apple-macos26.0" Sources/*.swift -o "$APP/Contents/MacOS/WindowCorners"
cp Info.plist "$APP/Contents/Info.plist"

if [ ! -f build/AppIcon.icns ]; then
  swift Scripts/make-icon.swift build/AppIcon.iconset
  iconutil -c icns build/AppIcon.iconset -o build/AppIcon.icns
fi
cp build/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"

codesign --force --sign - "$APP"
echo "Built $APP ($ARCH)"

if [ "${1:-}" = "--install" ]; then
  mkdir -p ~/Applications
  rm -rf ~/Applications/"Window Corners.app"
  cp -R "$APP" ~/Applications/
  echo "Installed to ~/Applications/Window Corners.app"
fi
