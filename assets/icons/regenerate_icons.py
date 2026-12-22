#!/usr/bin/env python3
"""
清诚AI 图标重新生成 + 去水印 (Windows 版)
- 用智谱 cogview-3-flash 重新生成全部图标
- 正方形居中裁剪去水印，绝不拉伸变形
"""

import requests
import os
import time
import sys
from PIL import Image
from io import BytesIO

API_KEY = "2c256df34bd449ed8de0b688b6db929c.oB2zC59U78pNCAdz"

BASE_DIR = r"e:\Projects\termux\qingcheng_family"
ICONS_DIR = os.path.join(BASE_DIR, "assets", "icons")
ORIGINAL_DIR = os.path.join(ICONS_DIR, "original")
os.makedirs(ORIGINAL_DIR, exist_ok=True)

# 所有需要生成的图标定义
APPS = {
    "icon_myphone": {
        "name": "MyPhone",
        "prompt": """Create a 1024x1024 app icon image.
The icon should be centered with white/blank space around all four edges (about 10% margin).

ICON DESIGN:
- A 3x3 grid of rounded squares (app shortcuts grid) on a white rounded-square background
- Grid represents quick access to apps, orange-red gradient squares (#E65C2D to #FF7F33)
- Modern, clean, minimalist 3D style with soft shadows

IMPORTANT:
- Icon perfectly centered in the image
- Pure white or very light gray blank space on ALL edges (top/bottom/left/right)
- No text, no letters, no watermark, no logo, no label
- Clean 3D icon design with soft shadows""",
        "output": "icon_myphone.png",
    },
    "icon_qingcheng_ai": {
        "name": "清诚AI",
        "prompt": """Create a 1024x1024 app icon image.
The icon should be centered with white/blank space around all four edges (about 10% margin).

ICON DESIGN:
- A stylized letter C combined with a spark/magic wand symbol
- Orange-red gradient (#E65C2D to #FF7F33) on white rounded-square background
- AI/tech feel, modern and smart looking
- Soft 3D effect with subtle shadow

IMPORTANT:
- Icon perfectly centered in the image
- Pure white or very light gray blank space on ALL edges (top/bottom/left/right)
- No text, no watermark, no label, no brand name
- Clean 3D icon design""",
        "output": "icon_qingcheng_ai.png",
    },
    "icon_qingcheng_calendar": {
        "name": "清诚日历",
        "prompt": """Create a 1024x1024 app icon image.
The icon should be centered with white/blank space around all four edges (about 10% margin).

ICON DESIGN:
- A calendar page on a white rounded-square background
- Calendar has an orange-red header bar (#E65C2D)
- Date grid visible, clean minimal design
- Small reminder bell or pin detail
- Soft 3D effect with subtle shadow

IMPORTANT:
- Icon perfectly centered in the image
- Pure white or very light gray blank space on ALL edges (top/bottom/left/right)
- No text, no numbers, no watermark, no label
- Clean 3D icon design""",
        "output": "icon_qingcheng_calendar.png",
    },
    "icon_qingcheng_health": {
        "name": "清诚健康",
        "prompt": """Create a 1024x1024 app icon image.
The icon should be centered with white/blank space around all four edges (about 10% margin).

ICON DESIGN:
- A heart shape on a white rounded-square background
- Heartbeat/EKG line going through the heart
- Green gradient color (#6B9A5E to #8BC34A)
- A small leaf symbol for wellness
- Soft 3D effect with subtle shadow

IMPORTANT:
- Icon perfectly centered in the image
- Pure white or very light gray blank space on ALL edges (top/bottom/left/right)
- No text, no watermark, no label
- Clean 3D icon design""",
        "output": "icon_qingcheng_health.png",
    },
    "icon_qingcheng_notes": {
        "name": "清诚笔记",
        "prompt": """Create a 1024x1024 app icon image.
The icon should be centered with white/blank space around all four edges (about 10% margin).

ICON DESIGN:
- A notebook/notepad with lines on a green rounded-square background
- A pencil or pen resting on the notebook
- A small lightbulb symbol for ideas
- Green gradient (#6B9A5E to #8BC34A)
- Soft 3D effect with subtle shadow

IMPORTANT:
- Icon perfectly centered in the image
- Pure white or very light gray blank space on ALL edges (top/bottom/left/right)
- No text, no watermark, no label, no writing on the notebook lines
- Clean 3D icon design""",
        "output": "icon_qingcheng_notes.png",
    },
    "icon_qingcheng_quick_search": {
        "name": "快速搜索",
        "prompt": """Create a 1024x1024 app icon image.
The icon should be centered with white/blank space around all four edges (about 10% margin).

ICON DESIGN:
- A magnifying glass combined with a lightning bolt
- Forest green color (#2A4D3E to #3D6B5A) on white rounded-square background
- Fast search concept, speed + search
- Soft 3D effect with subtle shadow

IMPORTANT:
- Icon perfectly centered in the image
- Pure white or very light gray blank space on ALL edges (top/bottom/left/right)
- No text, no watermark, no label
- Clean 3D icon design""",
        "output": "icon_qingcheng_quick_search.png",
    },
    "icon_qingcheng_translate": {
        "name": "清诚翻译",
        "prompt": """Create a 1024x1024 app icon image.
The icon should be centered with white/blank space around all four edges (about 10% margin).

ICON DESIGN:
- A globe/world sphere with two overlapping speech bubbles
- Blue gradient color (#3B82F6 to #60A5FA) on white rounded-square background
- Language exchange / translation concept
- Soft 3D effect with subtle shadow

IMPORTANT:
- Icon perfectly centered in the image
- Pure white or very light gray blank space on ALL edges (top/bottom/left/right)
- No text, no letters, no watermark, no label
- Clean 3D icon design""",
        "output": "icon_qingcheng_translate.png",
    },
    "icon_qingcheng_travel": {
        "name": "清诚旅行",
        "prompt": """Create a 1024x1024 app icon image.
The icon should be centered with white/blank space around all four edges (about 10% margin).

ICON DESIGN:
- A circular badge/icon with a cloud and sun/weather symbols inside
- Blue sky blue background (#38BDF8 to #0EA5E9)
- Travel and weather concept
- White circle border around the content
- Soft 3D effect with subtle shadow

IMPORTANT:
- Icon perfectly centered in the image
- Pure white or very light gray blank space on ALL edges (top/bottom/left/right)
- No text, no watermark, no label
- Clean 3D icon design""",
        "output": "icon_qingcheng_travel.png",
    },
    "icon_shisheng": {
        "name": "师生",
        "prompt": """Create a 1024x1024 app icon image.
The icon should be centered with white/blank space around all four edges (about 10% margin).

ICON DESIGN:
- An open book at the bottom
- Two simple human figure silhouettes above the book (teacher and student)
- A small heart between the figures
- Green color (#6B9A5E) elements on white rounded-square background
- Education, learning, warm feeling
- Soft 3D effect with subtle shadow

IMPORTANT:
- Icon perfectly centered in the image
- Pure white or very light gray blank space on ALL edges (top/bottom/left/right)
- No text, no watermark, no label
- Clean 3D icon design""",
        "output": "icon_shisheng.png",
    },
    "icon_snow_white_mirror": {
        "name": "白雪魔镜",
        "prompt": """Create a 1024x1024 app icon image.
The icon should be centered with white/blank space around all four edges (about 10% margin).

ICON DESIGN:
- An elegant oval mirror in the center
- Sparkle star effects around the mirror
- A small decorative crown or flower on top of the mirror frame
- Warm orange-gold tones on white rounded-square background
- Beauty, elegance, magic mirror theme
- Soft 3D effect with subtle shadow

IMPORTANT:
- Icon perfectly centered in the image
- Pure white or very light gray blank space on ALL edges (top/bottom/left/right)
- No text, no watermark, no label
- Clean 3D icon design""",
        "output": "icon_snow_white_mirror.png",
    },
    "icon_suiyinzi": {
        "name": "随影子",
        "prompt": """Create a 1024x1024 app icon image.
The icon should be centered with white/blank space around all four edges (about 10% margin).

ICON DESIGN:
- A stack of coins (3-4 coins stacked vertically)
- A small plant/sprout growing from the top coin
- Forest green color (#2A4D3E to #3D6B5A) on white rounded-square background
- Finance, saving, growth concept
- Soft 3D effect with subtle shadow

IMPORTANT:
- Icon perfectly centered in the image
- Pure white or very light gray blank space on ALL edges (top/bottom/left/right)
- No text, no watermark, no label
- Clean 3D icon design""",
        "output": "icon_suiyinzi.png",
    },
    "icon_super_executor_app": {
        "name": "超级执行器",
        "prompt": """Create a 1024x1024 app icon image.
The icon should be centered with white/blank space around all four edges (about 10% margin).

ICON DESIGN:
- A gear/cogwheel as the main shape
- A play button triangle or lightning bolt inside the gear
- Orange-red gradient (#E65C2D to #FF7F33) on white rounded-square background
- Automation, execution, power concept
- Soft 3D effect with subtle shadow

IMPORTANT:
- Icon perfectly centered in the image
- Pure white or very light gray blank space on ALL edges (top/bottom/left/right)
- No text, no watermark, no label
- Clean 3D icon design""",
        "output": "icon_super_executor_app.png",
    },
    "icon_work_timer": {
        "name": "工作计时器",
        "prompt": """Create a 1024x1024 app icon image.
The icon should be centered with white/blank space around all four edges (about 10% margin).

ICON DESIGN:
- A circular timer/clock face
- Clock hands showing approximately 25 minutes (pomodoro style)
- Tick marks around the clock edge
- Green color (#6B9A5E to #8BC34A) on white rounded-square background
- Time management, focus, productivity
- Soft 3D effect with subtle shadow

IMPORTANT:
- Icon perfectly centered in the image
- Pure white or very light gray blank space on ALL edges (top/bottom/left/right)
- No text, no numbers, no watermark, no label
- Clean 3D icon design""",
        "output": "icon_work_timer.png",
    },
    "icon_zipshare_pending": {
        "name": "ZipShare",
        "prompt": """Create a 1024x1024 app icon image.
The icon should be centered with white/blank space around all four edges (about 10% margin).

ICON DESIGN:
- A package/box or folder icon
- An upward arrow coming out (sharing/uploading)
- A small cloud nearby
- Forest green color (#2A4D3E to #3D6B5A) on white rounded-square background
- File sharing, transfer concept
- Soft 3D effect with subtle shadow

IMPORTANT:
- Icon perfectly centered in the image
- Pure white or very light gray blank space on ALL edges (top/bottom/left/right)
- No text, no watermark, no label
- Clean 3D icon design""",
        "output": "icon_zipshare_pending.png",
    },
}

# qingcheng_notes 的独立图标
NOTES_ICON = {
    "notes_icon": {
        "name": "清诚笔记(独立)",
        "prompt": """Create a 1024x1024 app icon image.
The icon should be centered with white/blank space around all four edges (about 10% margin).

ICON DESIGN:
- A notebook/notepad with horizontal lines
- A pencil resting diagonally on the notebook
- A small lightbulb symbol in the corner
- Green gradient (#6B9A5E to #8BC34A) on white rounded-square background
- Notes, ideas, creativity concept
- Soft 3D effect with subtle shadow

IMPORTANT:
- Icon perfectly centered in the image
- Pure white or very light gray blank space on ALL edges (top/bottom/left/right)
- No text, no watermark, no label, no writing on notebook
- Clean 3D icon design""",
        "output": "icon.png",
        "output_dir": os.path.join(BASE_DIR, "apps", "qingcheng_notes", "assets", "icons"),
    },
}


def generate_one(app_id, app_info, max_retries=3):
    """调用智谱 API 生成单张图片（带重试）"""
    # 检查是否已存在原图
    original_path = os.path.join(ORIGINAL_DIR, f"{app_id}_original.png")
    if os.path.exists(original_path):
        print(f"  原图已存在，跳过生成: {os.path.basename(original_path)}")
        img = Image.open(original_path).convert("RGB")
        return img, original_path

    url = "https://open.bigmodel.cn/api/paas/v4/images/generations"
    headers = {
        "Authorization": f"Bearer {API_KEY}",
        "Content-Type": "application/json",
    }
    data = {
        "model": "cogview-3-flash",
        "prompt": app_info["prompt"].strip(),
        "size": "1024x1024",
    }

    for attempt in range(max_retries):
        print(f"  调用 API 生成 {app_info['name']}... (尝试 {attempt+1}/{max_retries})")
        try:
            resp = requests.post(url, headers=headers, json=data, timeout=180)
            resp.raise_for_status()
            result = resp.json()

            if "data" in result and len(result["data"]) > 0:
                img_url = result["data"][0]["url"]
                time.sleep(2)  # 下载前等待
                img_resp = requests.get(img_url, timeout=60)
                img_resp.raise_for_status()

                img = Image.open(BytesIO(img_resp.content)).convert("RGB")

                # 保存原图
                img.save(original_path, quality=98)
                print(f"  原图已保存: {os.path.basename(original_path)} ({img.size[0]}x{img.size[1]})")

                return img, original_path
            else:
                print(f"  API 返回异常: {result}")
                if attempt < max_retries - 1:
                    time.sleep(5)

        except requests.exceptions.RequestException as e:
            print(f"  请求失败: {e}")
            if attempt < max_retries - 1:
                time.sleep(10)  # 重试前等待更久
            else:
                print(f"  最终失败: {e}")
                return None, None
        except Exception as e:
            print(f"  生成失败: {e}")
            if attempt < max_retries - 1:
                time.sleep(5)
            else:
                return None, None

    return None, None


def remove_watermark_square_crop(img, output_path):
    """
    正方形居中裁剪去水印 — 核心改进！
    策略：从图片中心裁出一个正方形，避开边缘的水印区域
    然后等比缩放回目标尺寸 — 绝不拉伸变形
    """
    w, h = img.size
    print(f"  原图尺寸: {w}x{h}")

    # 计算正方形裁剪区域（居中）
    # 边缘留出足够空间去掉水印（约 8-10%）
    side = min(w, h)
    crop_margin = int(side * 0.08)  # 居中裁剪时各边留 8%

    actual_side = side - crop_margin * 2
    left = (w - actual_side) // 2
    top = (h - actual_side) // 2
    right = left + actual_side
    bottom = top + actual_side

    print(f"  正方形裁剪: ({left},{top}) -> ({right},{bottom}) = {actual_side}x{actual_side}")

    cropped = img.crop((left, top, right, bottom))

    # 缩放回原始尺寸（正方形→正方形，等比缩放，不变形）
    final = cropped.resize((w, h), Image.Resampling.LANCZOS)
    final.save(output_path, quality=95)
    print(f"  已保存: {output_path} ({w}x{h})")
    return True


def process_app(app_id, app_info):
    """处理单个应用：生成 → 去水印 → 保存"""
    print(f"\n{'='*50}")
    print(f"[{app_info['name']}] {app_id}")
    print(f"{'='*50}")

    # 1. AI 生成
    img, orig_path = generate_one(app_id, app_info)
    if img is None:
        print(f"  跳过: 生成失败")
        return False

    time.sleep(3)  # API 限流保护

    # 2. 确定输出路径
    output_dir = app_info.get("output_dir", ICONS_DIR)
    os.makedirs(output_dir, exist_ok=True)
    output_path = os.path.join(output_dir, app_info["output"])

    # 3. 正方形裁剪去水印
    success = remove_watermark_square_crop(img, output_path)

    if success:
        print(f"  完成!")
    return success


def main():
    print("=" * 50)
    print("清诚AI 图标重新生成器 v2 (Windows)")
    print(f"输出目录: {ICONS_DIR}")
    print(f"原图备份: {ORIGINAL_DIR}")
    print("=" * 50)

    total = len(APPS) + len(NOTES_ICON)
    ok = 0
    fail = 0

    # 处理主目录图标
    for i, (app_id, app_info) in enumerate(APPS.items(), 1):
        print(f"\n进度: [{i}/{total}]")
        if process_app(app_id, app_info):
            ok += 1
        else:
            fail += 1

    # 处理 qingcheng_notes 独立图标
    for i, (app_id, app_info) in enumerate(NOTES_ICON.items(), len(APPS) + 1):
        print(f"\n进度: [{i}/{total}]")
        if process_app(app_id, app_info):
            ok += 1
        else:
            fail += 1

    print(f"\n{'='*50}")
    print(f"全部完成! 成功: {ok}, 失败: {fail}/{total}")
    print(f"{'='*50}")


if __name__ == "__main__":
    main()
