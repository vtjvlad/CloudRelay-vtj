#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
[[ $(uname -s) == Darwin ]] || { echo 'Requires macOS'; exit 1; }
swift build -c release
BIN=$(swift build -c release --show-bin-path)/RcloneMac
APP="$PWD/dist/CloudRelay.app"
mkdir -p "$APP/Contents/MacOS"
cp "$BIN" "$APP/Contents/MacOS/RcloneMac"
cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict><key>CFBundleExecutable</key><string>RcloneMac</string><key>CFBundleIdentifier</key><string>local.cloudrelay.dashboard</string><key>CFBundleName</key><string>CloudRelay</string><key>CFBundleIconFile</key><string>AppIcon</string><key>CFBundlePackageType</key><string>APPL</string><key>CFBundleShortVersionString</key><string>0.4.0</string><key>LSMinimumSystemVersion</key><string>13.0</string><key>NSHighResolutionCapable</key><true/></dict></plist>
PLIST
mkdir -p "$APP/Contents/Resources" "$PWD/dist/AppIcon.iconset"
for n in 16 32 128 256 512; do
  sips -z "$n" "$n" Assets/AppIcon.png --out "$PWD/dist/AppIcon.iconset/icon_${n}x${n}.png" >/dev/null
  d=$((n*2)); sips -z "$d" "$d" Assets/AppIcon.png --out "$PWD/dist/AppIcon.iconset/icon_${n}x${n}@2x.png" >/dev/null
done
iconutil -c icns "$PWD/dist/AppIcon.iconset" -o "$APP/Contents/Resources/AppIcon.icns"
codesign --force --sign - "$APP"
echo "$APP"
