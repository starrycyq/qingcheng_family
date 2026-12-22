# 加一个新 App 的 Checklist

> 面向 agent 与协作者：照这份清单做，新 app 才能编译通过、并正确接入跨进程通信。
> 基于 15 个现有 app 的真实结构提炼。appId 约定、能力注册、两个隐藏必改点都已写死。

## 0. 命名约定（先定这三处，必须一致）

| 位置 | 用什么 | 例子 |
|---|---|---|
| `IpcServer(appId:)` | 短名，无前缀 | `'water'` |
| `IpcDiscovery(appId:)` | 同一个短名 | `'water'` |
| `CapabilityIdentifier(app:)` | 同一个短名 | `'water'` |
| Android `applicationId` | `com.qingcheng.<短名>` | `com.qingcheng.water` |

**三者（短名）必须完全相同**，否则能力注册与发现对不上。applicationId 是另一套（Android 层），与短名解耦。

## 1. 新建 app 目录

```
apps/<name>/
├── pubspec.yaml          # name: <name>，依赖 design/capability/storage/ipc
├── lib/main.dart         # 入口
├── lib/state/            # ChangeNotifier 状态
└── lib/screens/          # 页面
```

`pubspec.yaml` 依赖（照抄现有 app）：

```yaml
dependencies:
  design:
    path: ../../packages/design
  capability:
    path: ../../packages/capability
  storage:
    path: ../../packages/storage
  ipc:
    path: ../../packages/ipc
```

## 2. main.dart 标准骨架（照抄改 appId）

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:capability/capability.dart';
import 'package:storage/storage.dart';
import 'package:ipc/ipc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await QingChengStorage.instance.init();
  QingChengStorage.instance.setCurrentAppId('com.qingcheng.<name>');

  // ① 注册能力（进程内）
  CapabilityRegistry.instance.register(YourCapability());

  // ② 声明能力（对外清单）—— 必须与 ① 的实现一一对应
  try {
    final discovery = IpcDiscovery(appId: '<name>');
    await discovery.register(FamilyAppInfo(
      appId: '<name>',
      packageName: 'com.qingcheng.<name>',
      version: '1.0.0',
      displayName: '显示名',
      capabilities: [
        const AppCapability(method: '<action>', description: '说明'),
      ],
    ));
  } catch (e) { debugPrint('注册失败: $e'); }

  // ③ 启动 IPC + 桥接（把进程内能力暴露为跨进程能力）
  final ipcServer = IpcServer(appId: '<name>');
  ipcServer.registerCapabilityHandlers(CapabilityRegistry.instance);
  await ipcServer.start();

  runApp(ChangeNotifierProvider(
    create: (_) => QThemeProvider(initialTheme: 'flame'),
    child: const YourApp(),
  ));
}
```

## 3. 能力实现（CapabilityHandler）

```dart
class YourCapability extends CapabilityHandler {
  @override
  String get app => '<name>';

  @override
  CapabilityIdentifier get identifier =>
      CapabilityIdentifier(app: '<name>', action: '<action>', description: '说明');

  @override
  String get description => '说明';

  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    // 业务逻辑写这里
    return CapabilityResult.success({'ok': true});
  }
}
```

**声明（②）与实现（③）必须一一对应**：声明了没实现 = 幽灵能力（调用返回"未注册的能力方法"）；实现了没声明 = 发现清单里看不到。跑 `dart run tools/capability_export.dart` 校验。

## 4. 两个隐藏必改点（不改则跨进程/数据共享静默失败）

### 4.1 AndroidManifest 必须带 sharedUserId

`android/app/src/main/AndroidManifest.xml` 的 `<manifest>` 标签：

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    android:sharedUserId="com.qingcheng.shared">
```

没有它，SharedPreferences 不共享，IPC 的请求/响应队列读不到，跨进程调用全部失败。

### 4.2 storage 家族列表必须加新 appId

`packages/storage/lib/src/qingcheng_storage.dart` 的 `_isFamilyMember()` 里硬编码了家族 applicationId 列表，**必须加入新 app 的 applicationId**，否则 `DataScope.shared` 权限检查会拒绝跨 app 数据共享：

```dart
const familyApps = [
  // ...
  'com.qingcheng.<name>',   // ← 加这一行，值必须与 Android applicationId 完全一致
];
```

**值陷阱**：列表里存的是**无下划线**的 applicationId（如 `com.qingcheng.quicksearch`），而 `setCurrentAppId` 传的也必须是同一个无下划线值。带下划线的名字（`com.qingcheng.quick_search`）会与列表失配，导致 shared 权限检查静默失败。三处（applicationId / setCurrentAppId / familyApps）必须完全一致。

## 4.5 需要提醒/通知/后台任务时（可选）

如果要像 health 那样做提醒类功能（喝水提醒、吃药提醒等），还需：

1. pubspec 加 `reminder` 包：`reminder: path: ../../packages/reminder`
2. main.dart 初始化权限与调度器（照 `apps/health/lib/main.dart:22-29`）：
   ```dart
   await ReminderPermissions.instance.requestAllPermissions();
   final notifications = LocalNotifications();
   await notifications.init();
   final scheduler = BackgroundScheduler();
   await scheduler.init();
   ```
3. AndroidManifest 注册 receiver/service（照 health 的 Manifest）

提醒类 app 的完整范例见 `apps/health/lib/main.dart`。

## 5. 主题

`QThemeProvider(initialTheme: '<themeId>')`，可用主题见 `packages/design/lib/src/theme/q_themes.dart`（共 13 套）：`flame / forest / sprout / bronze / qingcheng / cheng / shike / zen / modern / warm / fresh / tech / elegant`。

主题接线（缺一不可，否则组件静默回退到默认主题）：

```dart
ChangeNotifierProvider(create: (_) => QThemeProvider(initialTheme: 'flame'))
// ...
MaterialApp(theme: provider.materialTheme, home: ...)
```

## 6. melos.yaml（可选）

`melos.yaml` 的 `packages: apps/**` 已自动发现新 app，`melos bootstrap` 无需改 melos.yaml。只有想用 `melos run flutter_run_<name>` 脚本时才加：

```yaml
flutter_run_<name>:
  description: 运行 <name>
  run: |
    cd apps/<name>
    flutter run
```

## 7. 图标

`assets/icons/generate_icon.py` 生成启动图标（用法见脚本头部注释），输出到 `apps/<name>/assets/icons/`。

## 7.5 brain 配置文件（仅 brain app）

brain（AI 大脑）的 AI 配置从固定用户文件 `ai_config.json` 读取，**不在 UI 手填**。agent 构建 brain app 时生成这份配置，随 app 一起交付到用户手机，用户开箱即用。格式与生成规范见 `docs/brain_config.md`。

- 配置文件位置：app documents 目录下的 `ai_config.json`
- 配置文件**不进 git**（含 apiKey，用户私有）
- brain 启动优先读文件，文件不存在回退数据库旧配置，再无则设置页提示"配置未设置"

## 8. 验证清单（均在仓库根目录执行）

- [ ] `dart run tools/capability_export.dart` —— 0 幽灵能力、0 实现未声明
- [ ] `cd apps/<name> && dart analyze lib/main.dart` —— 无 error
- [ ] AndroidManifest 有 sharedUserId
- [ ] storage familyApps 列表有新 applicationId，且与 setCurrentAppId 传值一致
- [ ] appId 三处一致
- [ ] （提醒类）reminder 包 + 权限/调度器初始化

> AI生成
