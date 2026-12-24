#!/bin/sh
# Builds build/Vein.app. Pass --dev for a quicker, unoptimized build.
set -eu
cd "$(dirname "$0")/.."
export PATH="$HOME/.blood/bin:$PATH"
# Blood 0.0.20 links against the Command Line Tools SDK. A newer Xcode SDK fails to link.
export DEVELOPER_DIR=/Library/Developer/CommandLineTools

app=build/Vein.app
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
blood build "$@" vein.main -o "$app/Contents/MacOS/vein"
cp assets/vein.icns "$app/Contents/Resources/vein.icns"
cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>Vein</string>
  <key>CFBundleDisplayName</key><string>Vein</string>
  <key>CFBundleIdentifier</key><string>local.vein</string>
  <key>CFBundleExecutable</key><string>vein</string>
  <key>CFBundleIconFile</key><string>vein</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>0.3.1</string>
  <key>CFBundleVersion</key><string>4</string>
  <key>LSMinimumSystemVersion</key><string>15.0</string>
  <key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
codesign --force --sign - "$app"
echo "Built $app"
