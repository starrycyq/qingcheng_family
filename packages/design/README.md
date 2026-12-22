# design 设计系统

品牌无关的统一设计系统：色彩、字体、间距、主题、组件。供任意 app 接入。

## 🎨 设计理念

基于 HSL 色彩理论的四色品牌系统：

- **火焰橙红** `QColors.flameOrange` - 能量、变革、热情
- **深墨绿** `QColors.deepForest` - 自然、稳定、可持续
- **新芽绿** `QColors.sproutGreen` - 新生、希望、成长
- **暖金棕** `QColors.warmBronze` - 土壤、根系、传统智慧

## 📦 安装

```yaml
dependencies:
  design:
    path: ../../packages/design
  provider: ^6.1.2   # ChangeNotifierProvider / context.watch 需要
```

```dart
import 'package:design/design.dart';
```

## 🚀 快速开始

```dart
import 'package:flutter/material.dart';
import 'package:design/design.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => QThemeProvider(initialTheme: 'flame'),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<QThemeProvider>();
    return MaterialApp(
      title: '我的应用',
      theme: provider.materialTheme,   // ← 必须传，否则组件静默回退默认主题
      home: const MyHomePage(),
    );
  }
}
```

## 📚 API 参考

### QColors（色彩 token）

品牌色：`flameOrange` · `deepForest` · `sproutGreen` · `warmBronze`
语义色：`success` · `warning` · `error` · `info`
中性色：`pureWhite` · `offWhite` · `lightGray` · `darkGray` · `pureBlack` 及暖调背景/前景系列。

### QTextStyles（文字样式，M3 命名）

标题：`displayLarge` · `displayMedium` · `displaySmall` · `headlineLarge` · `headlineMedium` · `headlineSmall` · `titleLarge` · `titleMedium` · `titleSmall`
正文：`bodyLarge` · `bodyMedium` · `bodySmall`
标签：`labelLarge` · `labelMedium` · `labelSmall`
按钮：`buttonLarge` · `buttonMedium` · `buttonSmall`
数字：`numeric` · `numericMedium` · `numericSmall`

### QSpacing（间距）

`xxs=4` · `xs=8` · `sm=12` · `md=16` · `lg=24` · `xl=32` · `xxl=48` · `xxxl=64` · `listItemHeight=56`

### QRadii / QShadows（圆角 / 阴影）

与 QSpacing 同在 `core/`，组件内部使用。自写带圆角/阴影的 widget 时引用。

### QAnimations（动画）

时长：`fast=150ms` · `normal=250ms` · `slow=350ms` · `bouncyDuration=400ms`
曲线：`standard` · `enter` · `exit` · `bouncyCurve` · `decelerate`
辅助：`QAnimations.fadeIn()` · `QAnimations.slideIn()`

## 🧩 组件速查

| 需求 | 组件 | 说明 |
|---|---|---|
| 页面顶栏 | `QAppBar` | 实现 PreferredSizeWidget，直接作 Scaffold.appBar |
| 主按钮 | `QGradientButton` / `MaterialButton` | 渐变按钮 / Material 按钮 |
| 图标按钮 | `QIconButton` / `MaterialIconButton` | |
| 文本按钮 | `QTextButton` / `MaterialTextButton` | |
| 卡片 | `QCard` / `QStatCard` / `QAppCard` | 基础卡片 / 统计卡片 / 应用卡片 |
| Material 卡片 | `MaterialCard` / `MaterialTitleCard` / `MaterialStatCard` / `MaterialListItem` | |
| 列表项（图标+标题+副标题+右箭头） | `QListTile` | `QListTile({required title, subtitle, leading, trailing, onTap, showDivider=true})`；`trailing==null && onTap!=null` 时自动显示右箭头 |
| 文本输入 | `QTextField` / `MaterialTextField` | |
| 搜索框 | `QSearchField` / `MaterialSearchField` | `QSearchField({controller, hint='搜索...', onChanged, onClear})`；注意 `QSearchField` 是 StatelessWidget，清空按钮不随输入自动刷新，需响应清空按钮时改用 `MaterialSearchField` |
| 数字输入 | `QNumberField` / `MaterialNumberField` | |
| 下拉选择 | `MaterialSelectField` | |
| 多行输入 | `MaterialTextArea` | |
| 空状态 | `QEmptyState` / `QEmptyStateWithIllustration` | |
| 底部导航 | `QBottomNav` + `QNavItem` | |
| 标签栏 | `QTabBar` + `QTab` | |
| AI 对话 | `QBrainChat` / `QBrainPage` / `QBrainFloating` | |
| 加载页 | `QAppLoadingScreen` / `QAppLoadingProgressScreen` | |
| 主框架 | `QBaseAppMainScreen` / `QingChengMainScreen` | 标准 app 壳 |

> 选型提示：`Q*` 系是品牌组件（带渐变/圆角/阴影），`Material*` 系是 Material 3 风格组件。功能重叠时优先 `Q*` 系以保持品牌一致。

## 🎛️ 主题系统

### QThemeProvider

```dart
final provider = QThemeProvider(initialTheme: 'flame');
provider.materialTheme      // Material ThemeData，传给 MaterialApp.theme
provider.currentTheme       // QThemeData
provider.setTheme('forest'); // 按 id 切换
provider.nextTheme();        // 下一套
provider.previousTheme();    // 上一套
// 静态取用：QThemeProvider.of(context)（无主题扩展时兜底 qingcheng）
```

### QThemeData 字段

`id` · `name` · `description` · `primaryColor` · `secondaryColor` · `accentColor` · `successColor` · `warningColor` · `errorColor` · `infoColor` · `backgroundColor` · `surfaceColor` · `cardColor` · `textPrimary` · `textSecondary` · `textHint` · `gradientColors` · `borderRadiusValue` · `shadows`

### 预设主题（共 13 套）

`flame` · `forest` · `sprout` · `bronze` · `qingcheng` · `cheng` · `shike` · `zen` · `modern` · `warm` · `fresh` · `tech` · `elegant`

## ⚠️ 主题接线（两步，缺一不可）

```dart
// 1. App 根部提供 Provider
ChangeNotifierProvider(create: (_) => QThemeProvider(initialTheme: 'flame'))

// 2. MaterialApp 消费 materialTheme
MaterialApp(theme: provider.materialTheme, home: ...)
```

漏了第 2 步，组件不会报错，只是静默回退到默认主题，极难排查。

## 🧪 测试

```bash
cd packages/design
flutter test
```

## 📄 许可证

MIT License

> AI生成
