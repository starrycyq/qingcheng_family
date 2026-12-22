# 清诚AI（Qing Cheng AI）品牌设计规范

> 火生土，土生木 - 转化、循环、新生

---

## 品牌理念

**清诚AI** - 清澈、诚信、智能。融合东方智慧与 AI 技术：

- **火焰** 🔥 - 转化之力、热情、重生
- **绿环** 🌿 - 自然循环、生态闭环
- **小树** 🌱 - 希望、可持续、新生

**五行相生**：火生土，土生木 → 在文明中回归自然，在发展中守护生机

---

## 核心配色

### 主色系

| 名称 | 色值 | RGB | 用途 |
|------|------|-----|------|
| 橙红-深 | `#E65C2D` | (230, 92, 45) | 强调色、按钮、激活状态 |
| 橙红-浅 | `#FF7F33` | (255, 127, 51) | 渐变终点、悬停效果 |
| 嫩绿 | `#6B9A5E` | (107, 154, 94) | 成功、正向、新生 |
| 深森林绿 | `#2A4D3E` | (42, 77, 62) | 主背景、导航栏、文字 |
| 深棕黑 | `#2E2E2E` | (46, 46, 46) | 正文文字、边框 |

### 辅助色

| 名称 | 色值 | 用途 |
|------|------|------|
| 白色 | `#FFFFFF` | 背景、卡片 |
| 浅灰 | `#F5F5F5` | 分隔、禁用背景 |
| 中灰 | `#94A3B8` | 次要文字、图标 |
| 成功 | `#10B981` | 成功提示 |
| 警告 | `#F59E0B` | 警告提示 |
| 错误 | `#EF4444` | 错误提示 |

### 渐变

```css
/* 主渐变 - 橙红 */
--gradient-primary: linear-gradient(135deg, #E65C2D 0%, #FF7F33 100%);

/* 自然渐变 - 绿色 */
--gradient-nature: linear-gradient(135deg, #2A4D3E 0%, #6B9A5E 100%);

/* 温暖渐变 - 橙绿 */
--gradient-warm: linear-gradient(135deg, #E65C2D 0%, #6B9A5E 100%);
```

---

## 图标设计规范

### 尺寸规格

| 用途 | 尺寸 | 目录 |
|------|------|------|
| Launcher (mdpi) | 48×48 | mipmap-mdpi |
| Launcher (hdpi) | 72×72 | mipmap-hdpi |
| Launcher (xhdpi) | 96×96 | mipmap-xhdpi |
| Launcher (xxhdpi) | 144×144 | mipmap-xxhdpi |
| Launcher (xxxhdpi) | 192×192 | mipmap-xxxhdpi |

### 设计原则

1. **简洁** - 扁平化，无阴影，无描边
2. **统一** - 统一圆角、统一线条粗细
3. **品牌** - 融入火焰、绿环、小树意象
4. **辨识** - 高对比度，小尺寸清晰

### 7 个 App 图标概念

| App | 图标概念 | 主色调 | 意象组合 |
|-----|----------|--------|----------|
| myphone | 火焰 + 信号格 | 橙红渐变 | 能量 + 连接 |
| shisheng | 小树 + 书本 | 嫩绿 | 新生 + 教育 |
| snow_white_mirror | 火焰 + 镜面 | 橙红 + 深绿 | 转化 + 映照 |
| suiyinzi | 小树 + 铜钱 | 深森林绿 | 成长 + 财富 |
| super_executor | 火焰 + 齿轮 | 橙红 | 能量 + 执行 |
| work_timer | 小树 + 时钟 | 嫩绿 | 成长 + 时间 |
| zipshare | 绿环 + 箭头 | 深森林绿 | 循环 + 分享 |

---

## 组件规范

### 圆角

```css
--radius-sm: 4dp;   /* 小按钮、标签 */
--radius-md: 8dp;   /* 卡片、输入框 */
--radius-lg: 16dp;  /* 大卡片、对话框 */
--radius-xl: 24dp;  /* 底部弹窗 */
--radius-full: 50%; /* 圆形按钮、头像 */
```

### 间距

```css
--spacing-xs: 4dp;
--spacing-sm: 8dp;
--spacing-md: 16dp;
--spacing-lg: 24dp;
--spacing-xl: 32dp;
--spacing-2xl: 48dp;
```

### 字体

| 用途 | 大小 | 字重 |
|------|------|------|
| 大标题 | 32sp | Bold |
| 标题 | 24sp | Bold |
| 副标题 | 18sp | Medium |
| 正文 | 16sp | Regular |
| 辅助 | 14sp | Regular |
| 小字 | 12sp | Regular |

---

## 主题模式

### 浅色模式

```css
--bg-primary: #FFFFFF;
--bg-secondary: #F5F5F5;
--text-primary: #2E2E2E;
--text-secondary: #64748B;
```

### 深色模式

```css
--bg-primary: #1A1A1A;
--bg-secondary: #2E2E2E;
--text-primary: #FFFFFF;
--text-secondary: #94A3B8;
```

---

## 使用指南

### Kotlin Compose 用法

```kotlin
// 颜色
val QingChengOrange = Color(0xFFE65C2D)
val QingChengOrangeLight = Color(0xFFFF7F33)
val QingChengGreen = Color(0xFF6B9A5E)
val QingChengForest = Color(0xFF2A4D3E)

// 渐变
val PrimaryGradient = Brush.linearGradient(
    colors = listOf(QingChengOrange, QingChengOrangeLight),
    start = Offset(0f, 0f),
    end = Offset(1f, 1f)
)

// 圆角
val MediumRadius = 8.dp
val LargeRadius = 16.dp
```

---

## 更新记录

- **2026-04-09**: 创建清诚AI品牌设计规范
