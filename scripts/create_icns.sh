#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

ICON_DIR="assets/icon"
ICONSET="$ICON_DIR/icon.iconset"

# 创建 iconset 文件夹
mkdir -p "$ICONSET"

# 复制不同尺寸的图标
cp "$ICON_DIR/icon_16x16.png" "$ICONSET/icon_16x16.png"
cp "$ICON_DIR/icon_32x32.png" "$ICONSET/icon_16x16@2x.png"
cp "$ICON_DIR/icon_32x32.png" "$ICONSET/icon_32x32.png"
cp "$ICON_DIR/icon_64x64.png" "$ICONSET/icon_32x32@2x.png"
cp "$ICON_DIR/icon_128x128.png" "$ICONSET/icon_128x128.png"
cp "$ICON_DIR/icon_256x256.png" "$ICONSET/icon_128x128@2x.png"
cp "$ICON_DIR/icon_256x256.png" "$ICONSET/icon_256x256.png"
cp "$ICON_DIR/icon_512x512.png" "$ICONSET/icon_256x256@2x.png"
cp "$ICON_DIR/icon_512x512.png" "$ICONSET/icon_512x512.png"
cp "$ICON_DIR/icon_512x512.png" "$ICONSET/icon_512x512@2x.png"

# 转换为 icns
iconutil -c icns "$ICONSET" -o "$ICON_DIR/icon.icns"

# 清理
rm -rf "$ICONSET"

echo "✅ $ICON_DIR/icon.icns 已生成"
