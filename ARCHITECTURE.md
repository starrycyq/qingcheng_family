# 清诚家族架构范式

## 概述

清诚家族是一个 **Flutter Monorepo** 应用生态，使用 **Melos** 管理 15 个独立应用 + 8 个共享包。核心架构创新在于：**应用间能力编排** + **统一设计系统** + **跨进程通信**，让多个独立 App 形成一个协作的"家族"。

---

## 架构分层

```
┌─────────────────────────────────────────────────────────┐
│                    应用层 (apps/)                        │
│  ai  health  aiya  ...  │
│       ↓ register          ↓ register                    │
│  CapabilityHandler     CapabilityHandler                 │
│       ↓                   ↓                             │
│  IpcServer.start()     IpcServer.start()                 │
└───────────────────┬─────────────────────────────────────┘
                    │ 进程间通信
┌───────────────────▼─────────────────────────────────────┐
│                 通信层                                    │
│  ipc: IpcClient / IpcServer / IpcDiscovery    │
│  基于 SharedUserId 共享 SharedPreferences                │
│                                                         │
│  capability: CapabilityRegistry / Identifier  │
│  进程内能力注册与调度                                    │
└───────────────────┬─────────────────────────────────────┘
                    │
┌───────────────────▼─────────────────────────────────────┐
│                 服务层                                    │
│  ai_sdk: 多模型 AI 提供者（OpenAI/DashScope/DeepSeek）│
│  storage: 三层存储（prefs + Hive + 文件）      │
│  engine_bridge: FlutterEngine 宿主桥接        │
└───────────────────┬─────────────────────────────────────┘
                    │
┌───────────────────▼─────────────────────────────────────┐
│                 基础设施层                                │
│  design: 品牌设计系统                          │
│  (QColors / QTypography / QSpacing / 主题 / 组件库)     │
└─────────────────────────────────────────────────────────┘
```

---

## 核心概念一：能力系统 (Capability System)

能力系统定义了**可调用的功能单元**，是跨应用协作的基础。

### 能力标识符

```dart
// 格式: [app:action]
const id = CapabilityIdentifier(
  app: 'health',
  action: 'record_water',
  description: '记录饮水',
);
```

- 使用 `[app:action]` 格式，支持正则解析
- `parseAll()` 可以从 AI 输出文本中批量提取标识符
- 天然支持"去中心化"：每个 app 定义自己的标识符，无需中心注册表

### 三层能力架构

| 层级 | 组件 | 作用域 | 场景 |
|------|------|--------|------|
| **进程内** | `CapabilityRegistry` + `CapabilityHandler` | 同进程 | AI 编排时调用本进程注册的能力 |
| **跨进程** | `IpcServer` + `IpcHandler` | 不同 App | 其他 App 通过 IPC 调用能力 |
| **发现** | `IpcDiscovery` | 全家族 | 查询哪些 App 已安装、提供哪些能力 |

### 使用示例

```dart
// 1. 定义能力处理器
class HealthWaterCapability extends CapabilityHandler {
  @override
  String get app => 'health';
  @override
  CapabilityIdentifier get identifier => const CapabilityIdentifier(
    app: 'health', action: 'record_water', description: '记录饮水',
  );
  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    final ml = params['ml'] ?? 250;
    return CapabilityResult.success({'recorded': ml});
  }
}

// 2. 注册到进程内注册表（同进程 AI 编排用）
CapabilityRegistry.instance.register(HealthWaterCapability());

// 3. 注册到 IPC 服务（跨进程调用用）
final server = IpcServer(appId: 'health');
server.register(HealthWaterIpcHandler());
await server.start();
```

---

## 核心概念二：跨进程通信 (IPC)

### 原理

每个家族应用声明一个 `IpcContentProvider`（authority = `{packageName}.ipc`，内部 SQLite 存储），
通过 `ContentResolver` 跨进程读写 IPC 数据。

> 早期方案曾基于 SharedUserId 共享 SharedPreferences，因谷歌对该用法有下架风险已废弃；
> 现方案为每应用独立 ContentProvider，安全性更高。

Provider 通过自定义 signature 级权限 `com.qingcheng.permission.IPC` 保护，
仅同一签名（家族）的应用可读写，第三方应用无法访问 IPC 队列。

存储 key 格式：
- `ipc_req_{targetApp}` — 目标应用请求队列（JSON 数组）
- `ipc_resp_{requestId}` — 单次请求响应（路由回**调用方**的 Provider）
- `ipc_evt_{type}` — 事件消息队列（emit 时广播写入所有家族应用）
- `ipc_reg_{appId}` — 应用注册信息

### 通信流程

```
App A (client)                    App B (server)
    │                                  │
    │  IpcClient.call('health', 'record_water', {ml: 250})
    │                                  │
    ├── pushRequest → A的Provider ────┤
    │                                  ├── pollRequests() 轮询发现
    │                                  ├── IpcHandler.handle()
    │                                  ├── setResponse → A的Provider（按 callerApp 路由）
    │                                  │
    │  ← consumeResponse(id) ─────────┤
    │                                  │
    ▼  return IpcResponse              ▼
```

### 可靠性保障

- 请求/响应均有**过期时间**（请求 5 分钟，响应 10 分钟），定期清理
- 消费操作使用**写回空列表**替代删除 key，最小化并发窗口
- 响应按 `callerApp` 路由回调用方 Provider，事件广播写入所有家族应用
- `callChain` 支持链式调用，前一步结果可注入下一步
- 超时自动抛出 `IpcTimeoutException`

---

## 核心概念三：设计系统 (Design System)

基于 HSL 色彩理论，统一 15 个应用的品牌视觉。

### 品牌色

| 名称 | HSL | 语义 |
|------|-----|------|
| 火焰橙红 `flameOrange` | 14deg, 85%, 50% | 能量、变革、热情 |
| 深墨绿 `deepForest` | 165deg, 50%, 20% | 自然、稳定、可持续 |
| 新芽绿 `sproutGreen` | 120deg, 45%, 55% | 新生、希望、成长 |
| 暖金棕 `warmBronze` | 45deg, 85%, 40% | 土壤、根系、传统 |

### 组件体系

| 类别 | 组件 | 数量 |
|------|------|------|
| 按钮 | `QPrimaryButton`, `QSecondaryButton`, `QTertiaryButton`, `QIconButton`, `QGradientButton` | 5 |
| 卡片 | `QCard`, `QElevatedCard`, `QOutlinedCard` | 3 |
| 输入 | `QTextField`, `QSearchField`, `QDropdown` | 3 |
| 导航 | `QNavigationBar`, `QNavigationRail`, `QAppBar`, `QBottomNav`, `QNavItem` | 5 |
| 布局 | `QingchengMainScreen`, `QAppCard`, `QAppHeader` | 3 |
| AI | `QBrainFloating`, `QBrainPage`, `QBrainChat`, `QBrainLoading` | 4 |

### 主题系统

```dart
// 切换主题
QThemeProvider.of(context).toggleTheme();

// 预设主题（共 13 套）：flame, forest, sprout, bronze, qingcheng, cheng, shike, zen, modern, warm, fresh, tech, elegant
final provider = QThemeProvider(initialTheme: 'flame');
```

---

## 标准 App 结构

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. 初始化存储
  await QingChengStorage.instance.init();
  QingChengStorage.instance.setCurrentAppId('com.qingcheng.myapp');

  // 2. 注册进程内能力
  CapabilityRegistry.instance.register(MyCapability());

  // 3. 可选：注册 IPC 服务（需要被其他 App 调用时）
  final server = IpcServer(appId: 'myapp');
  server.register(MyIpcHandler());
  await server.start();

  // 4. 初始化状态
  final state = MyState();
  await state.init();

  // 5. 启动
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => QThemeProvider(initialTheme: 'flame')),
        ChangeNotifierProvider.value(value: state),
      ],
      child: const MyApp(),
    ),
  );
}
```

---

## 添加新 App 步骤

1. **创建目录**：`apps/my_new_app/`，参考现有 app 结构
2. **复制模板**：从最近的 app 复制 `pubspec.yaml`，修改包名和描述
3. **实现 main.dart**：按标准模板编写入口
4. **定义能力**：在 main.dart 底部实现 `CapabilityHandler` 子类
5. **可选 IPC**：实现 `IpcHandler` 子类并注册到 `IpcServer`
6. **更新 melos.yaml**：如果是项目级脚本需要，添加运行配置
7. **添加图标**：使用 `assets/icons/generate_icon.py` 生成

---

## 工程规范

- **状态管理**：Provider + ChangeNotifier
- **存储**：SharedPreferences (配置) / Hive (加密) / sqflite (结构化)
- **网络**：Dio
- **版本锁定**：`versions.yaml` 精确锁定所有依赖版本
- **代码规范**：Dart 官方风格 + `analysis_options.yaml`

---

## 设计决策记录

| 决策 | 选择 | 原因 |
|------|------|------|
| 进程间共享 | 每应用独立 ContentProvider + signature 权限 | SharedUserId 有谷歌下架风险；ContentProvider + 签名权限更安全 |
| IPC 媒介 | ContentProvider (SQLite) | 不依赖 sharedUserId，跨应用安全可控 |
| 能力标识符 | `[app:action]` 字符串 | 可解析、可嵌入 AI prompt |
| 去中心化注册 | 每 App 独立声明 | 避免中心文件冲突，App 完全解耦 |
| Monorepo | Melos | 共享包引用方便，统一版本管理 |

> AI生成
