#!/usr/bin/env python3
"""
师生 APP 图标生成器
生成简洁、专业的教育主题图标
"""

from PIL import Image, ImageDraw, ImageFont
import math
import os

def create_gradient(size, color1, color2, direction='vertical'):
    """创建渐变背景"""
    img = Image.new('RGBA', size)
    pixels = img.load()
    
    width, height = size
    
    for y in range(height):
        for x in range(width):
            if direction == 'vertical':
                ratio = y / height
            elif direction == 'horizontal':
                ratio = x / width
            else:  # diagonal
                ratio = (x + y) / (width + height)
            
            r = int(color1[0] + (color2[0] - color1[0]) * ratio)
            g = int(color1[1] + (color2[1] - color1[1]) * ratio)
            b = int(color1[2] + (color2[2] - color1[2]) * ratio)
            
            pixels[x, y] = (r, g, b, 255)
    
    return img

def draw_rounded_rect(draw, coords, radius, fill):
    """绘制圆角矩形"""
    x1, y1, x2, y2 = coords
    
    # 四个角
    draw.ellipse([x1, y1, x1 + radius*2, y1 + radius*2], fill=fill)
    draw.ellipse([x2 - radius*2, y1, x2, y1 + radius*2], fill=fill)
    draw.ellipse([x1, y2 - radius*2, x1 + radius*2, y2], fill=fill)
    draw.ellipse([x2 - radius*2, y2 - radius*2, x2, y2], fill=fill)
    
    # 矩形
    draw.rectangle([x1 + radius, y1, x2 - radius, y2], fill=fill)
    draw.rectangle([x1, y1 + radius, x2, y2 - radius], fill=fill)

def create_shisheng_icon(size, output_path):
    """创建师生图标"""
    
    # 创建渐变背景 - 深蓝到浅蓝（教育、信任的感觉）
    img = create_gradient(size, (41, 98, 255), (0, 176, 255), 'diagonal')
    draw = ImageDraw.Draw(img)
    
    width, height = size
    center_x, center_y = width // 2, height // 2
    
    # 绘制书本图标
    book_width = width * 0.5
    book_height = height * 0.35
    book_x = (width - book_width) / 2
    book_y = center_y - book_height * 0.3
    
    # 书本主体（白色，带圆角）
    book_color = (255, 255, 255, 240)
    
    # 左页
    left_page = [
        (book_x, book_y + book_height * 0.1),
        (center_x - 5, book_y),
        (center_x - 5, book_y + book_height),
        (book_x, book_y + book_height * 0.9)
    ]
    draw.polygon(left_page, fill=(255, 255, 255, 230))
    
    # 右页
    right_page = [
        (center_x + 5, book_y),
        (book_x + book_width, book_y + book_height * 0.1),
        (book_x + book_width, book_y + book_height * 0.9),
        (center_x + 5, book_y + book_height)
    ]
    draw.polygon(right_page, fill=(255, 255, 255, 240))
    
    # 书脊
    draw.rectangle([center_x - 5, book_y, center_x + 5, book_y + book_height], fill=(200, 200, 200, 255))
    
    # 书页上的线条
    line_color = (180, 180, 180, 150)
    for i in range(4):
        y = book_y + book_height * (0.25 + i * 0.15)
        # 左页线条
        draw.line([(book_x + 15, y), (center_x - 15, y)], fill=line_color, width=3)
        # 右页线条
        draw.line([(center_x + 15, y), (book_x + book_width - 15, y)], fill=line_color, width=3)
    
    # 绘制人物图标（老师和学生）
    # 老师（上方）
    teacher_y = height * 0.18
    teacher_radius = width * 0.08
    draw.ellipse([
        center_x - width * 0.15 - teacher_radius,
        teacher_y - teacher_radius,
        center_x - width * 0.15 + teacher_radius,
        teacher_y + teacher_radius
    ], fill=(255, 193, 7))  # 金色
    
    # 学生（上方偏右）
    student_radius = width * 0.07
    draw.ellipse([
        center_x + width * 0.15 - student_radius,
        teacher_y - student_radius,
        center_x + width * 0.15 + student_radius,
        teacher_y + student_radius
    ], fill=(76, 175, 80))  # 绿色
    
    # 连接线（表示师生关系）
    draw.line([
        center_x - width * 0.15, teacher_y + teacher_radius,
        center_x + width * 0.15, teacher_y + student_radius
    ], fill=(255, 255, 255, 180), width=4)
    
    # 底部文字
    try:
        # 尝试使用系统字体
        font = ImageFont.truetype("/system/fonts/NotoSansCJK-Regular.otf", int(width * 0.12))
    except:
        try:
            font = ImageFont.truetype("/system/fonts/DroidSans.ttf", int(width * 0.12))
        except:
            font = ImageFont.load_default()
    
    # 保存
    img = img.convert('RGB')
    img.save(output_path, 'PNG')
    print(f"已生成: {output_path}")

def create_simple_icon(size, output_path):
    """创建简洁版图标 - 师生二字"""
    
    # 渐变背景
    img = create_gradient(size, (25, 118, 210), (66, 165, 245), 'diagonal')
    draw = ImageDraw.Draw(img)
    
    width, height = size
    
    # 绘制圆形背景（白色，半透明）
    circle_radius = width * 0.35
    circle_center = width // 2
    
    # 绘制圆形
    draw.ellipse([
        circle_center - circle_radius,
        circle_center - circle_radius,
        circle_center + circle_radius,
        circle_center + circle_radius
    ], fill=(255, 255, 255, 240))
    
    # 绘制"师生"文字
    try:
        font_size = int(width * 0.28)
        font = ImageFont.truetype("/system/fonts/NotoSansCJK-Bold.otf", font_size)
    except:
        try:
            font = ImageFont.truetype("/system/fonts/NotoSansCJK-Regular.otf", int(width * 0.25))
        except:
            try:
                font = ImageFont.truetype("/system/fonts/DroidSans.ttf", int(width * 0.3))
            except:
                font = ImageFont.load_default()
    
    text = "师生"
    
    # 获取文字尺寸
    bbox = draw.textbbox((0, 0), text, font=font)
    text_width = bbox[2] - bbox[0]
    text_height = bbox[3] - bbox[1]
    
    text_x = (width - text_width) // 2
    text_y = (height - text_height) // 2 - int(height * 0.02)
    
    # 绘制文字（深蓝色）
    draw.text((text_x, text_y), text, fill=(25, 118, 210), font=font)
    
    # 保存
    img = img.convert('RGB')
    img.save(output_path, 'PNG')
    print(f"已生成: {output_path}")

def main():
    # 图标尺寸
    sizes = {
        'mdpi': 48,
        'hdpi': 72,
        'xhdpi': 96,
        'xxhdpi': 144,
        'xxxhdpi': 192
    }
    
    base_path = "/data/data/com.termux/files/home/APK/android_native/shisheng/app/src/main/res"
    
    for density, size in sizes.items():
        output_dir = f"{base_path}/mipmap-{density}"
        os.makedirs(output_dir, exist_ok=True)
        
        # 生成简洁版图标
        create_simple_icon((size, size), f"{output_dir}/ic_launcher.png")
        create_simple_icon((size, size), f"{output_dir}/ic_launcher_round.png")
    
    print("\n所有图标已生成完成！")

if __name__ == "__main__":
    main()
