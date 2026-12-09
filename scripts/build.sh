#!/bin/bash
set -euo pipefail

# 用法 / Usage:
#   ./scripts/build.sh                            # 原生架构，版本 1.0.0，打包 .app + .dmg
#   VERSION=1.2.0 ./scripts/build.sh              # 指定版本号
#   VERSION=1.2.0 UNIVERSAL=1 ./scripts/build.sh  # 通用二进制（arm64 + x86_64）

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

APP_NAME="StockBar"
VERSION="${VERSION:-1.0.0}"
BUILD_DIR="build"
APP_DIR="$BUILD_DIR/$APP_NAME.app"

# 清理旧产物
rm -rf "$APP_DIR"
rm -f "$BUILD_DIR/$APP_NAME-$VERSION.dmg"

# 创建 .app 结构
mkdir -p "$APP_DIR/Contents/MacOS"
mkdir -p "$APP_DIR/Contents/Resources/assets"

# 编译（UNIVERSAL=1 时分别编译两种架构再合并为 fat binary）
if [ "${UNIVERSAL:-0}" = "1" ]; then
  swiftc -O -target arm64-apple-macos11.0 src/StockBar.swift -o "$BUILD_DIR/$APP_NAME-arm64" -framework Cocoa
  swiftc -O -target x86_64-apple-macos10.13 src/StockBar.swift -o "$BUILD_DIR/$APP_NAME-x86_64" -framework Cocoa
  lipo -create "$BUILD_DIR/$APP_NAME-arm64" "$BUILD_DIR/$APP_NAME-x86_64" -output "$APP_DIR/Contents/MacOS/$APP_NAME"
  rm -f "$BUILD_DIR/$APP_NAME-arm64" "$BUILD_DIR/$APP_NAME-x86_64"
else
  swiftc -O src/StockBar.swift -o "$APP_DIR/Contents/MacOS/$APP_NAME" -framework Cocoa
fi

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
    <key>CFBundleShortVersionString</key>
    <string>$VERSION</string>
    <key>LSMinimumSystemVersion</key>
    <string>11.0</string>
    <key>LSUIElement</key>
    <true/>
</dict>
</plist>
EOF

# 复制资源
cp assets/icon/icon.icns "$APP_DIR/Contents/Resources/"
cp assets/up.png assets/down.png "$APP_DIR/Contents/Resources/assets/"

# 临时签名：lipo 合并后签名会失效，必须重新 ad-hoc 签名，否则 Apple Silicon 无法启动
codesign --force --deep --sign - "$APP_DIR"

# 创建 DMG
hdiutil create -volname "$APP_NAME" -srcfolder "$APP_DIR" -ov -format UDZO "$BUILD_DIR/$APP_NAME-$VERSION.dmg"

echo "✅ 打包完成: $BUILD_DIR/$APP_NAME-$VERSION.dmg"
