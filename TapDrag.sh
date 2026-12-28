#!/bin/bash
# Run in the folder that contains TapDrag.swift
set -e
cd "$(dirname "$0")"

SRC="TapDrag 2.swift"
[ -f "$SRC" ] || SRC=TapDrag.swift
echo "Building from $SRC"
rm -rf dist "TapDrag.dmg"
APP="dist/TapDrag.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp TapDrag.icns "$APP/Contents/Resources/"
swiftc -O "$SRC" -o "$APP/Contents/MacOS/TapDrag"

cat > "$APP/Contents/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>TapDrag</string>
  <key>CFBundleIdentifier</key><string>local.tapdrag</string>
  <key>CFBundleExecutable</key><string>TapDrag</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>CFBundleIconFile</key><string>TapDrag</string>
  <key>LSUIElement</key><true/>
</dict>
</plist>
EOF

codesign --force --sign - "$APP"
ln -s /Applications dist/Applications
hdiutil create -volname "TapDrag" -srcfolder dist -ov -format UDZO "TapDrag.dmg"
echo "Done: TapDrag.dmg"
