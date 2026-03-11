#!/bin/bash

# 创建 iconset 文件夹
mkdir -p icons/icon.iconset

# 复制不同尺寸的图标
cp icons/icon_16x16.png icons/icon.iconset/icon_16x16.png
cp icons/icon_32x32.png icons/icon.iconset/icon_16x16@2x.png
cp icons/icon_32x32.png icons/icon.iconset/icon_32x32.png
cp icons/icon_64x64.png icons/icon.iconset/icon_32x32@2x.png
cp icons/icon_128x128.png icons/icon.iconset/icon_128x128.png
cp icons/icon_256x256.png icons/icon.iconset/icon_128x128@2x.png
cp icons/icon_256x256.png icons/icon.iconset/icon_256x256.png
cp icons/icon_512x512.png icons/icon.iconset/icon_256x256@2x.png
cp icons/icon_512x512.png icons/icon.iconset/icon_512x512.png
cp icons/icon_512x512.png icons/icon.iconset/icon_512x512@2x.png

# 转换为 icns
iconutil -c icns icons/icon.iconset -o icons/icon.icns

# 清理
rm -rf icons/icon.iconset

echo "✅ icons/icon.icns 已生成"
