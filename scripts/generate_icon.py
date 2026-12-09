#!/usr/bin/env python3
from pathlib import Path

from PIL import Image, ImageDraw

ICON_DIR = Path(__file__).resolve().parent.parent / "assets" / "icon"


def generate_stock_icon(size=512):
    """生成股票曲线图 icon"""
    img = Image.new('RGBA', (size, size), (255, 255, 255, 0))
    draw = ImageDraw.Draw(img)
    
    # 背景圆形
    margin = size // 10
    draw.ellipse([margin, margin, size-margin, size-margin], fill='#2C3E50')
    
    # 股票曲线坐标点
    points = [
        (0.2, 0.7), (0.3, 0.6), (0.4, 0.65), 
        (0.5, 0.4), (0.6, 0.45), (0.7, 0.3), (0.8, 0.35)
    ]
    
    # 转换为实际坐标
    coords = [(int(x * size), int(y * size)) for x, y in points]
    
    # 绘制曲线
    draw.line(coords, fill='#E74C3C', width=size//25, joint='curve')
    
    # 绘制数据点
    for x, y in coords[::2]:
        r = size // 40
        draw.ellipse([x-r, y-r, x+r, y+r], fill='#ECF0F1')
    
    return img

if __name__ == '__main__':
    ICON_DIR.mkdir(parents=True, exist_ok=True)
    
    icon = generate_stock_icon()
    icon.save(ICON_DIR / 'icon.png')
    print(f"✅ {ICON_DIR / 'icon.png'} 已生成")
    
    # 生成多尺寸用于 macOS
    for s in [16, 32, 64, 128, 256, 512]:
        resized = icon.resize((s, s), Image.Resampling.LANCZOS)
        resized.save(ICON_DIR / f'icon_{s}x{s}.png')
    print("✅ 多尺寸 icon 已生成")
