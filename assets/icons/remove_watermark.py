#!/usr/bin/env python3
"""
批量去除 AI 生成图标水印 v3 - 裁剪方案
原理：图标居中 + 四周留白 → 直接裁掉水印区域 → 缩放回原尺寸
"""

import os
import numpy as np
from PIL import Image


def crop_watermark(img_path):
    """裁剪去除水印"""
    img = Image.open(img_path).convert('RGB')
    w, h = img.size
    filename = os.path.basename(img_path)

    print(f"  {filename} ({w}x{h})", end="")

    # 根据图片大小决定裁剪策略
    if w <= 100:
        # 小图标（如 96x96 的 quick_search），水印几乎占满右下角
        # 直接裁掉底部和右侧较多
        crop_bottom = int(h * 0.12)
        crop_right = int(w * 0.15)
    else:
        # 大图标（1024x1024），"AI 生成" 徽章在右下角
        # 加大裁剪量确保彻底去除水印及阴影
        crop_bottom = int(h * 0.10)   # 底部裁 10%
        crop_right = int(w * 0.05)    # 右侧裁 5%

    # 裁剪：去掉水印区域
    cropped = img.crop((0, 0, w - crop_right, h - crop_bottom))

    new_w, new_h = cropped.size

    # 缩放回原尺寸（因为图标居中，缩放后视觉一致）
    final = cropped.resize((w, h), Image.Resampling.LANCZOS)
    final.save(img_path, quality=95)

    print(f" → 裁剪({crop_right}r,{crop_bottom}b) → {new_w}x{new_h} → 缩放回 {w}x{h}")
    return True


def crop_text_watermark(img_path, crop_ratio=0.095):
    """针对 qingcheng_ai 这种底部文字水印，裁掉底部"""
    img = Image.open(img_path).convert('RGB')
    w, h = img.size
    filename = os.path.basename(img_path)

    print(f"  {filename} ({w}x{h}) [底部文字]", end="")

    crop_pixels = int(h * crop_ratio)
    cropped = img.crop((0, 0, w, h - crop_pixels))
    new_w, new_h = cropped.size

    # 缩放回原尺寸
    final = cropped.resize((w, h), Image.Resampling.LANCZOS)
    final.save(img_path, quality=95)

    print(f" → 底部裁{crop_pixels}px → {new_w}x{new_h} → 缩放回 {w}x{h}")
    return True


def process_image(img_path):
    filename = os.path.basename(img_path).lower()

    print(f"\n处理: {img_path}")

    if 'qingcheng_ai' in filename:
        return crop_text_watermark(img_path)
    else:
        return crop_watermark(img_path)


def batch_process(directory):
    if not os.path.isdir(directory):
        print(f"目录不存在: {directory}")
        return

    png_files = [f for f in os.listdir(directory) if f.lower().endswith('.png')]
    if not png_files:
        print(f"目录中没有 PNG 文件: {directory}")
        return

    print(f"\n{'='*50}")
    print(f"目录: {directory}")
    print(f"共 {len(png_files)} 张")
    print(f"{'='*50}")

    ok = 0
    for f in sorted(png_files):
        try:
            if process_image(os.path.join(directory, f)):
                ok += 1
        except Exception as e:
            print(f"  失败: {e}")

    print(f"\n完成: {ok}/{len(png_files)}")


def main():
    base = r"e:\Projects\termux\qingcheng_family"

    for d in [
        os.path.join(base, "assets", "icons"),
        os.path.join(base, "apps", "qingcheng_notes", "assets", "icons"),
    ]:
        batch_process(d)

    print(f"\n{'='*50}")
    print("全部搞定!")


if __name__ == "__main__":
    main()
