# BoastX - AI 商业大师预启动引擎

> 让每一个字，都有回响。

![Version](https://img.shields.io/badge/version-1.0.0-blue.svg)
![Flutter](https://img.shields.io/badge/Flutter-3.0+-02569B.svg?logo=flutter)
![License](https://img.shields.io/badge/license-MIT-green.svg)

## ✨ 简介

BoastX 是一个创新的 AI 文案生成工具，通过独特的**预启动引擎**机制，让 AI 进入最佳状态，然后为你创作出极具冲击力的商业文案。

### 核心理念

**预启动引擎** - 就像跑车启动前的预热，让 AI 进入"大师状态"后再开始创作。

### 核心特性

- 🎭 **6 种大师模式** - 商业、情感、焦虑、科技、故事、马斯克风格
- 🚀 **预启动引擎** - 通过内部对话让 AI 进入"大师状态"
- 💬 **三步创作流程** - 沟通师梳理 → 大师创作 → 精修师打磨
- 🌈 **10 套主题** - 丰富的主题切换，总有一款适合你
- 📱 **跨平台** - 支持 iOS、Android、Web 和桌面端

## 🎯 大师模式

| 模式 | 特点 | 适用场景 |
|------|------|----------|
| 💼 商业大师 | 专业、数据驱动、强调机会 | 产品发布、融资路演 |
| ❤️ 情感大师 | 共情、温暖、触动人心 | 品牌故事、用户关怀 |
| 😰 焦虑大师 | 制造紧迫感、FOMO 效应 | 限时活动、促销文案 |
| 🔬 科技大师 | 前沿、专业、技术感 | 科技产品、创新项目 |
| 📖 故事大师 | 叙事性强、引人入胜 | 品牌起源、发展历程 |
| 🌍 马斯克风 | 愿景宏大、改变世界 | 颠覆性创新、使命宣言 |

## 🛠️ 技术栈

- **Flutter 3.0+** - 跨平台 UI 框架
- **Dart** - 编程语言
- **Provider** - 状态管理
- **Dio** - HTTP 网络请求
- **SharedPreferences** - 本地数据持久化
- **清诚 UI** - 10 套精美主题

## 📦 安装

### 前置要求

- Flutter SDK 3.0 或更高版本
- Dart SDK 3.0 或更高版本

### 克隆项目

```bash
git clone https://github.com/yourusername/boastx.git
cd boastx
```

### 安装依赖

```bash
flutter pub get
```

### 运行项目

```bash
# Web
flutter run -d chrome

# iOS
flutter run -d ios

# Android
flutter run -d android
```

## ⚙️ 配置

### API Key 配置

1. 打开应用
2. 点击右上角的设置按钮
3. 输入你的 OpenAI API Key
4. 可选：自定义 Base URL（支持兼容 OpenAI 的其他服务）
5. 保存设置

### 演示模式

如果没有 API Key，应用会自动使用演示模式，生成预设的示例内容。

## 📖 使用指南

### 基本使用

1. **沟通师梳理需求** - 告诉沟通师你想创作的主题
2. **选择大师模式** - 从 6 种大师风格中选择一种
3. **开始创作** - 点击"开始创作"按钮，预启动引擎启动
4. **等待 AI 完成** - 实时观看 AI 的创作过程
5. **精修优化** - 让精修师进一步优化文案
6. **复制或重新生成** - 满意后复制使用，或重新生成

### 高级功能

- **实时预览** - 生成过程中可以看到内容逐字显示
- **一键复制** - 快速复制生成的内容
- **重新生成** - 使用相同主题再次生成
- **主题切换** - 10 套精美主题随意切换

## 📁 项目结构

```
boastx/
├── lib/
│   ├── main.dart                 # 应用入口
│   ├── core/                     # 核心系统
│   │   ├── colors/               # 色彩系统
│   │   └── typography/           # 排版系统
│   ├── config/                   # 配置文件
│   │   └── prompts.dart          # 提示词配置 (预启动引擎核心)
│   ├── models/                   # 数据模型
│   │   ├── generation_state.dart # 生成状态
│   │   ├── preboot_error.dart    # 错误处理
│   │   └── role.dart             # 角色定义
│   ├── providers/                # 状态管理
│   │   └── preboot_provider.dart # 创作流程管理
│   ├── screens/                  # 页面
│   │   ├── home_screen.dart      # 主页面
│   │   └── settings_screen.dart  # 设置页面
│   ├── services/                 # 服务层
│   │   └── llm_service.dart      # AI 服务
│   └── widgets/                  # 组件
│       ├── mode_selector.dart    # 模式选择器
│       └── output_display.dart   # 输出展示
├── flutter_fortend/              # 清诚 UI 主题库
│   └── lib/
│       ├── core/                 # 核心系统
│       ├── themes/               # 10 套主题
│       ├── manager/              # 主题管理器
│       └── widgets/              # 主题组件
├── pubspec.yaml                  # 依赖配置
└── README.md                     # 项目文档
```

## 🎨 设计系统

BoastX 采用快乐明亮的设计系统，确保视觉愉悦：

- **色彩** - 活力橙 + 阳光黄 + 活力粉的快乐配色
- **圆角** - 16pt 大圆角，亲和力强
- **阴影** - Material Design 3 阴影规范
- **间距** - 8pt 网格系统的间距规范

### 主题系统

BoastX 集成了清诚 UI 的 10 套主题：

**Series A: 原生系列**
- 清澄 - 水蓝色系，清澈透明
- 赤诚 - 橙红色系，热情活力
- 噬嗑 - 紫蓝色系，神秘科技

**Series B: 禅意系列**
- 禅意 - 深墨绿色系，沉静内敛
- 简约 - 清新绿色系，现代简洁
- 温暖 - 暖黄色系，温馨亲和

**Series C: 现代系列**
- 清新 - 自然绿色系，生机盎然
- 科技 - 科技蓝色系，未来创新
- 优雅 - 祖母绿 + 香槟金，高端奢华

**Series D: BoastX 专属**
- BoastX - 活力橙 + 阳光黄 + 活力粉，快乐创作

## 🔧 开发

### 代码规范

- 遵循 Dart 官方代码风格指南
- 使用 `flutter analyze` 检查代码质量
- 添加必要的注释和文档

### 测试

```bash
# 运行所有测试
flutter test

# 运行特定测试
flutter test test/widget_test.dart
```

### 构建

```bash
# Web
flutter build web

# iOS
flutter build ios

# Android
flutter build apk
flutter build appbundle
```

## 🐛 问题反馈

如果你遇到任何问题或有改进建议，请：

1. [提交 Issue](https://github.com/yourusername/boastx/issues)
2. 描述问题的详细信息
3. 提供复现步骤
4. 附上相关的日志或截图

## 📄 许可证

本项目采用 MIT 许可证 - 详见 [LICENSE](LICENSE) 文件

## 🙏 致谢

- Flutter 团队提供的优秀框架
- OpenAI 提供的强大 AI 能力
- 清诚 UI 提供的精美主题
- 所有贡献者的支持

## 📮 联系方式

- 作者：Your Name
- 邮箱：your.email@example.com
- GitHub：https://github.com/yourusername

---

**BoastX - AI 商业大师预启动引擎，让 AI 进入最佳状态，然后疯狂输出** 🚀
