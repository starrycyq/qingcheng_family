# 清诚家族生态 - Flutter统一代码库

清诚家族是一系列基于Flutter开发的本地应用集合，采用统一的架构设计和共享能力系统，为用户提供全方位的智能生活助手服务。

## 🎯 项目特色

- **统一架构**：基于Monorepo + Melos的模块化管理
- **能力共享**：创新的应用间能力调用机制
- **设计系统**：统一的品牌视觉和用户体验
- **本地优先**：所有应用均为本地运行，保护用户隐私

## 📱 应用列表

| 应用名称 | 功能描述 | 状态 |
|---------|---------|------|
| ai | AI大脑 - 多模型对话 + 能力编排（配置由 agent 交付的 ai_config.json 提供） | ✅ 可用 |
| aiya | AI科普 - 用轻松的方式做AI科普 | ✅ 可用 |
| business | AI商业预启动引擎 | ✅ 可用 |
| health | 健康管理助手 | ✅ 可用 |
| suiyinzi | 个人财务管理 | ✅ 可用 |
| work_timer | 工作计时和薪资计算 | ✅ 可用 |
| notes | 智能笔记应用 | ✅ 可用 |
| calendar | 日程管理 | ✅ 可用 |
| shisheng | 师生管理工具 | ✅ 可用 |
| quick_search | 快速搜索工具 | ✅ 可用 |
| translate | 翻译工具 | ✅ 可用 |
| snow_white | 相机和图像处理 | ✅ 可用 |
| super_executor | 脚本执行器 | ✅ 可用 |
| zipshare | 文件压缩分享 | ✅ 可用 |
| myphone | 手机快捷设置 | ✅ 可用 |

## 🏗️ 项目结构

```
qingcheng_family/
├── apps/                 # 应用层 - 15个独立应用
│   ├── ai/     # AI大脑应用
│   ├── aiya/   # AI科普应用
│   ├── business/ # AI商业预启动
│   └── ...
├── packages/             # 共享包层
│   ├── design/ # 设计系统
│   ├── ai_sdk/ # AI SDK
│   ├── capability/ # 能力系统
│   └── storage/ # 存储层
├── melos.yaml           # Monorepo配置
└── analysis_options.yaml # 代码分析配置
```

## 🚀 快速开始

### 环境要求（版本已锁定，见 `versions.yaml`）

| 工具 | 版本 | 说明 |
|---|---|---|
| Flutter SDK | **3.44.8** | `flutter --version` 应输出此版本 |
| Dart SDK | **3.12.2** | 随 Flutter 附带 |
| melos | **6.3.3** | monorepo 管理工具 |
| JDK | 17 | Android 构建用 |

> 版本精确锁定在 `versions.yaml`，任何环境按此版本构建结果一致。装 Flutter 时选 stable 通道 3.44.8，不要用 beta/dev。

### 安装依赖

```bash
# 1. 安装 melos（锁定版本 6.3.3）
dart pub global activate melos 6.3.3

# 2. 拉取所有 app + 包的依赖（melos bootstrap）
melos get
```

### 运行应用

```bash
# 进入具体 app 运行（melos.yaml 未定义 flutter_run_* 脚本，直接 flutter run）
cd apps/ai && flutter run

# 运行所有测试
melos run test

# 代码格式化
melos run format

# 静态分析
melos run analyze
```

### 验证工具链

```bash
flutter --version   # 应为 3.44.8
dart --version      # 应为 3.12.2
melos --version     # 应为 6.3.3
```

## 🔧 开发指南

### 添加新应用

1. 在 `apps/` 目录下创建新应用
2. 在 `melos.yaml` 中配置运行脚本
3. 使用共享包进行开发

### 使用共享能力系统

```dart
// 注册能力
CapabilityRegistry.instance.register(MyCapability());

// 调用能力
final result = await CapabilityRegistry.instance
    .invoke('myapp:action', params: {'key': 'value'});
```

### 使用设计系统

```dart
// 使用品牌颜色
QColors.flameOrange
QColors.deepForest

// 使用主题
QThemeProvider.of(context).materialTheme
```

## 📚 核心包文档

- [design](packages/design/) - 设计系统和UI组件
- [ai_sdk](packages/ai_sdk/) - AI能力SDK
- [capability](packages/capability/) - 能力调用系统
- [storage](packages/storage/) - 数据存储层

## 🤝 贡献指南

请参考 [CONTRIBUTING.md](CONTRIBUTING.md) 了解如何为项目做出贡献。

## 📄 许可证

本项目采用 MIT 许可证 - 详见 [LICENSE](LICENSE) 文件。

## 🙏 致谢

感谢所有为清诚家族项目做出贡献的开发者！

> AI生成
