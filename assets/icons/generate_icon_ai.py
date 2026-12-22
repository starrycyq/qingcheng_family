#!/usr/bin/env python3
"""
清诚AI 品牌图标生成器
优化提示词：图标居中+四周留白+与应用功能相关
"""

import requests
import json
import os
import sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter
from io import BytesIO

# 智谱 API 密钥
API_KEY = "147430470af543e9abdf110993b281bb.dO9li4h8wU6O5wSs"

# 清诚AI 品牌配色
COLORS = {
    "orange": "#E65C2D",
    "green": "#6B9A5E",
    "forest": "#2A4D3E",
    "blue": "#3B82F6",
    "purple": "#8B5CF6",
}

# App 图标定义 - 重新构思
APPS = {
    # === 现有 7 个 App ===
    "myphone": {
        "name": "MyPhone",
        "desc": "快捷启动器 - 快速跳转常用应用",
        "color": "orange",
        "prompt": """Create a 1024x1024 app icon image.
The icon should be centered with white space around all four edges (about 10% margin).

ICON DESIGN:
- A 3x3 grid of rounded squares (app shortcuts grid)
- Grid represents quick access to apps
- White grid lines on orange-red gradient background (#E65C2D to #FF7F33)
- Modern, clean, minimalist style

IMPORTANT:
- Icon centered in the image
- White space on all edges for easy cropping
- No text, no watermark
- Flat design with clean edges""",
    },
    "shisheng": {
        "name": "师生",
        "desc": "教育平台 - 师生互动学习",
        "color": "green",
        "prompt": """Create a 1024x1024 app icon image.
The icon should be centered with white space around all four edges (about 10% margin).

ICON DESIGN:
- An open book in the center
- Above the book, two simple human figures (teacher and student) connected by a small heart
- White figures on green gradient background (#6B9A5E to #8BC34A)
- Modern, warm, education-focused style

IMPORTANT:
- Icon centered in the image
- White space on all edges for easy cropping
- No text, no watermark
- Flat design with clean edges""",
    },
    "snow_white_mirror": {
        "name": "白雪魔镜",
        "desc": "AI美颜相机 - 智能美颜",
        "color": "orange",
        "prompt": """Create a 1024x1024 app icon image.
The icon should be centered with white space around all four edges (about 10% margin).

ICON DESIGN:
- An elegant oval mirror in the center
- Sparkle stars around the mirror (beauty/magic effect)
- A small flower or crown symbol on top of the mirror
- White mirror on orange-red gradient background (#E65C2D to #FF7F33)
- Feminine, elegant, beauty-focused style

IMPORTANT:
- Icon centered in the image
- White space on all edges for easy cropping
- No text, no watermark
- Flat design with clean edges""",
    },
    "suiyinzi": {
        "name": "随影子",
        "desc": "记账理财 - 记录每一笔收支",
        "color": "forest",
        "prompt": """Create a 1024x1024 app icon image.
The icon should be centered with white space around all four edges (about 10% margin).

ICON DESIGN:
- A coin stack in the center (3-4 coins)
- A small growing plant/sprout on top of the coins
- White elements on forest green gradient background (#2A4D3E to #3D6B5A)
- Symbolizes saving and growth
- Modern, trustworthy, finance style

IMPORTANT:
- Icon centered in the image
- White space on all edges for easy cropping
- No text, no watermark
- Flat design with clean edges""",
    },
    "super_executor_app": {
        "name": "超级执行器",
        "desc": "自动化工具 - 自动执行脚本",
        "color": "orange",
        "prompt": """Create a 1024x1024 app icon image.
The icon should be centered with white space around all four edges (about 10% margin).

ICON DESIGN:
- A gear/cogwheel in the center
- A lightning bolt inside the gear
- A play button triangle overlay
- White elements on orange-red gradient background (#E65C2D to #FF7F33)
- Powerful, efficient, automation style

IMPORTANT:
- Icon centered in the image
- White space on all edges for easy cropping
- No text, no watermark
- Flat design with clean edges""",
    },
    "work_timer": {
        "name": "工作计时器",
        "desc": "时间管理 - 专注工作计时",
        "color": "green",
        "prompt": """Create a 1024x1024 app icon image.
The icon should be centered with white space around all four edges (about 10% margin).

ICON DESIGN:
- A circular timer/clock in the center
- Timer shows about 25 minutes (pomodoro style)
- A small checkmark or coffee cup symbol
- White elements on green gradient background (#6B9A5E to #8BC34A)
- Focused, productive, time-management style

IMPORTANT:
- Icon centered in the image
- White space on all edges for easy cropping
- No text, no watermark
- Flat design with clean edges""",
    },
    "zipshare": {
        "name": "ZipShare",
        "desc": "文件分享 - 快速分享压缩包",
        "color": "forest",
        "prompt": """Create a 1024x1024 app icon image.
The icon should be centered with white space around all four edges (about 10% margin).

ICON DESIGN:
- A zip/package icon in the center
- An upward arrow coming out of the package (sharing)
- A small cloud symbol nearby
- White elements on forest green gradient background (#2A4D3E to #3D6B5A)
- Modern, sharing, file-transfer style

IMPORTANT:
- Icon centered in the image
- White space on all edges for easy cropping
- No text, no watermark
- Flat design with clean edges""",
    },
    
    # === 新概念图标 ===
    "qingcheng_notes": {
        "name": "清诚笔记",
        "desc": "笔记应用 - 记录灵感",
        "color": "green",
        "prompt": """Create a 1024x1024 app icon image.
The icon should be centered with white space around all four edges (about 10% margin).

ICON DESIGN:
- A notebook with lines in the center
- A pen/pencil on the notebook
- A small lightbulb symbol (ideas)
- White elements on green gradient background (#6B9A5E to #8BC34A)
- Clean, organized, note-taking style

IMPORTANT:
- Icon centered in the image
- White space on all edges for easy cropping
- No text, no watermark
- Flat design with clean edges""",
    },
    "qingcheng_calendar": {
        "name": "清诚日历",
        "desc": "日程管理 - 规划每一天",
        "color": "orange",
        "prompt": """Create a 1024x1024 app icon image.
The icon should be centered with white space around all four edges (about 10% margin).

ICON DESIGN:
- A calendar page in the center
- Today's date circled
- A small bell reminder symbol
- White elements on orange-red gradient background (#E65C2D to #FF7F33)
- Organized, planned, schedule style

IMPORTANT:
- Icon centered in the image
- White space on all edges for easy cropping
- No text, no watermark
- Flat design with clean edges""",
    },
    "qingcheng_health": {
        "name": "清诚健康",
        "desc": "健康追踪 - 记录健康数据",
        "color": "green",
        "prompt": """Create a 1024x1024 app icon image.
The icon should be centered with white space around all four edges (about 10% margin).

ICON DESIGN:
- A heart shape in the center
- A heartbeat/EKG line through the heart
- A small leaf symbol (health)
- White elements on green gradient background (#6B9A5E to #8BC34A)
- Healthy, caring, wellness style

IMPORTANT:
- Icon centered in the image
- White space on all edges for easy cropping
- No text, no watermark
- Flat design with clean edges""",
    },
    "qingcheng_translate": {
        "name": "清诚翻译",
        "desc": "翻译工具 - 多语言翻译",
        "color": "blue",
        "prompt": """Create a 1024x1024 app icon image.
The icon should be centered with white space around all four edges (about 10% margin).

ICON DESIGN:
- A globe/world in the center
- Two speech bubbles overlapping (language exchange)
- A small arrow for translation
- White elements on blue gradient background (#3B82F6 to #60A5FA)
- International, communication, translation style

IMPORTANT:
- Icon centered in the image
- White space on all edges for easy cropping
- No text, no watermark
- Flat design with clean edges""",
    },
    "qingcheng_camera": {
        "name": "清诚相机",
        "desc": "AI相机 - 智能拍摄",
        "color": "purple",
        "prompt": """Create a 1024x1024 app icon image.
The icon should be centered with white space around all four edges (about 10% margin).

ICON DESIGN:
- A camera icon in the center
- Sparkle stars around the camera
- An AI chip/symbol inside the lens
- White elements on purple gradient background (#8B5CF6 to #A78BFA)
- Creative, smart, photography style

IMPORTANT:
- Icon centered in the image
- White space on all edges for easy cropping
- No text, no watermark
- Flat design with clean edges""",
    },
}

# Android 图标尺寸
SIZES = {
    'mdpi': 48,
    'hdpi': 72,
    'xhdpi': 96,
    'xxhdpi': 144,
    'xxxhdpi': 192,
}

def get_project_path(app_id):
    """获取项目路径"""
    base = "/data/data/com.termux/files/home/APK/android_native"
    return f"{base}/{app_id}/app/src/main/res"

def generate_with_ai(app_id, save_original=True):
    """用智谱 AI 生成图标"""
    
    if app_id not in APPS:
        print(f"未知 App: {app_id}")
        return None
    
    app = APPS[app_id]
    
    url = "https://open.bigmodel.cn/api/paas/v4/images/generations"
    
    headers = {
        "Authorization": f"Bearer {API_KEY}",
        "Content-Type": "application/json"
    }
    
    data = {
        "model": "cogview-3-flash",
        "prompt": app["prompt"].strip(),
        "size": "1024x1024"
    }
    
    print(f"正在生成 {app['name']}...")
    print(f"  {app['desc']}")
    
    try:
        response = requests.post(url, headers=headers, json=data, timeout=60)
        response.raise_for_status()
        
        result = response.json()
        
        if "data" in result and len(result["data"]) > 0:
            image_url = result["data"][0]["url"]
            print(f"  生成成功")
            
            img_response = requests.get(image_url, timeout=30)
            img_response.raise_for_status()
            
            img = Image.open(BytesIO(img_response.content))
            
            # 保存原图
            original_dir = "/data/data/com.termux/files/home/APK/icon/original"
            os.makedirs(original_dir, exist_ok=True)
            original_path = f"{original_dir}/icon_{app_id}.png"
            img.save(original_path, quality=95)
            
            return original_path
        else:
            print(f"  生成失败: {result}")
            return None
            
    except Exception as e:
        print(f"  API 调用失败: {e}")
        return None

def remove_watermark_smart(img_path):
    """智能去水印：检测并填充"""
    img = Image.open(img_path).convert('RGB')
    w, h = img.size
    pixels = img.load()
    
    # 从底部取样（留白区域，取边缘颜色）
    # 因为有留白，水印在底部边缘
    crop_pixels = 60
    
    # 取样水印上方的颜色
    sample_y = h - crop_pixels - 10
    bg_colors = [pixels[x, sample_y] for x in range(0, w, 20)]
    r = sum(c[0] for c in bg_colors) // len(bg_colors)
    g = sum(c[1] for c in bg_colors) // len(bg_colors)
    b = sum(c[2] for c in bg_colors) // len(bg_colors)
    
    # 填充底部
    for y in range(h - crop_pixels, h):
        for x in range(w):
            pixels[x, y] = (r, g, b)
    
    return img

def crop_to_icon(img_path, output_path):
    """裁切为图标：利用留白区域"""
    img = Image.open(img_path).convert('RGB')
    w, h = img.size
    
    # 去水印
    img = remove_watermark_smart(img_path)
    
    # 裁切掉边缘留白（10%）和水印区域
    margin = int(w * 0.08)  # 8% 边距
    crop_bottom = int(h * 0.06)  # 底部多裁一点去水印
    
    box = (margin, margin, w - margin, h - crop_bottom)
    img_cropped = img.crop(box)
    
    # 调整为正方形
    img_final = img_cropped.resize((w - margin * 2, w - margin * 2), Image.Resampling.LANCZOS)
    
    img_final.save(output_path, quality=95)
    return img_final

def resize_for_android(img_path, app_id):
    """生成各尺寸 Android 图标"""
    
    img = Image.open(img_path)
    base_path = get_project_path(app_id)
    
    for density, size in SIZES.items():
        output_dir = f"{base_path}/mipmap-{density}"
        os.makedirs(output_dir, exist_ok=True)
        
        resized = img.resize((size, size), Image.Resampling.LANCZOS)
        resized.save(f"{output_dir}/ic_launcher.png", "PNG", quality=95)
        resized.save(f"{output_dir}/ic_launcher_round.png", "PNG", quality=95)
        
        print(f"  mipmap-{density} ({size}x{size})")

def generate_all():
    """生成所有图标"""
    
    print("=" * 50)
    print("清诚AI 品牌图标生成器")
    print("=" * 50)
    
    icon_dir = "/data/data/com.termux/files/home/APK/icon"
    download_dir = "/sdcard/Download/清诚AI图标"
    os.makedirs(download_dir, exist_ok=True)
    
    for i, app_id in enumerate(APPS):
        print(f"\n[{APPS[app_id]['name']}]")
        
        # 生成并保存原图
        original_path = generate_with_ai(app_id)
        
        if original_path:
            # 裁切去水印
            output_path = f"{icon_dir}/icon_{app_id}.png"
            crop_to_icon(original_path, output_path)
            
            # 生成 mipmap
            resize_for_android(output_path, app_id)
            
            # 复制到 Download
            download_path = f"{download_dir}/{i+1:02d}_{APPS[app_id]['name']}.png"
            Image.open(output_path).save(download_path, quality=95)
    
    print("\n" + "=" * 50)
    print("图标生成完成！")
    print(f"原图: {icon_dir}/original/")
    print(f"成品: {download_dir}/")
    print("=" * 50)

def generate_one(app_id):
    """生成单个图标"""
    
    if app_id not in APPS:
        print(f"未知的 App: {app_id}")
        print(f"可用: {', '.join(APPS.keys())}")
        return
    
    app = APPS[app_id]
    print(f"\n生成 {app['name']}...")
    
    original_path = generate_with_ai(app_id)
    if original_path:
        icon_dir = "/data/data/com.termux/files/home/APK/icon"
        output_path = f"{icon_dir}/icon_{app_id}.png"
        crop_to_icon(original_path, output_path)
        resize_for_android(output_path, app_id)
        print(f"\n{app['name']} 图标生成完成！")

def main():
    if len(sys.argv) > 1:
        generate_one(sys.argv[1])
    else:
        generate_all()

if __name__ == "__main__":
    main()
