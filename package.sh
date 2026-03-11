#!/bin/bash
set -e

APP_NAME="StockBar"
VERSION="1.0.0"
BUILD_DIR="build"
APP_DIR="$BUILD_DIR/$APP_NAME.app"

# 创建 .app 结构
mkdir -p "$APP_DIR/Contents/MacOS"
mkdir -p "$APP_DIR/Contents/Resources"

# 编译
swiftc -o "$APP_DIR/Contents/MacOS/$APP_NAME" StockBar.swift -framework Cocoa

# 创建 Info.plist
cat > "$APP_DIR/Contents/Info.plist" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>$APP_NAME</string>
    <key>CFBundleIconFile</key>
    <string>icon</string>
    <key>CFBundleIdentifier</key>
    <string>com.stockbar.app</string>
    <key>CFBundleName</key>
    <string>$APP_NAME</string>
    <key>CFBundleVersion</key>
    <string>$VERSION</string>
    <key>LSUIElement</key>
    <true/>
</dict>
</plist>
EOF

# 复制图标
cp icons/icon.icns "$APP_DIR/Contents/Resources/"
cp -r icons "$APP_DIR/Contents/Resources/"

# 创建 DMG
hdiutil create -volname "$APP_NAME" -srcfolder "$APP_DIR" -ov -format UDZO "$BUILD_DIR/$APP_NAME-$VERSION.dmg"

echo "✅ 打包完成: $BUILD_DIR/$APP_NAME-$VERSION.dmg"
