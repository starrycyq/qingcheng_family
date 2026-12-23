# 文件传输助手 App 搭建实验报告

> 目标：用清诚家族 Flutter monorepo 现有框架，快速搭建一个"文件传输助手" app。
> 任务：手机启动 → 显示 HTTP 服务地址 → 电脑浏览器打开 → 双向文件传输（电脑↔手机），支持批量、大文件续传。
> 结论先行：**框架能让 agent 在一个下午内把功能完整、核心可运行的 app 搭出来并打出 release APK。** 主要摩擦集中在"加 app 的 checklist 不够覆盖非能力型/服务型 app"和"签名路径这种隐藏坑"。

---

## A. 读文档阶段

### 有用的文档

- **`docs/adding_app.md`（最有价值）**
  - 明确给出"加 app 的 checklist"：命名约定三处一致（短名 / applicationId / familyApps）、main.dart 标准骨架、能力实现、两个隐藏必改点（sharedUserId + familyApps）。
  - 直接告诉我"复制 zipshare 做模板、改 appId、改 pubspec、改 Manifest、改 storage 家族列表"这条最短路径。
  - 第 8 节验证清单（capability_export / analyze / Manifest / familyApps）让我知道"什么叫完成"。
- **`ARCHITECTURE.md`（有用但偏重能力/IPC）**
  - 让我理解了 monorepo 分层（apps → ipc/capability → storage → design），以及能力系统三层（进程内/跨进程/发现）。
  - 但它的"添加新 App 步骤"一节很短（6 行），没有 zipshare 模板细节，实用价值低于 adding_app.md。
- **`apps/zipshare/lib/main.dart`（模板金矿）**
  - 这是最该读的：一个最小可用 app 的完整骨架（main.dart + state + screens + pubspec + android 四件套）。我直接照它抄结构。
- **`packages/design/lib/design.dart` + `widgets/*`（设计系统）**
  - `QBaseAppMainScreen`（IndexedStack + QBottomNav）让我三行代码搭出底部导航壳。
  - `QAppHeader` / `QTextField` / `QSpacing` / `QTextStyles` / `QThemeProvider` 让我 UI 写起来和现有 app 视觉一致，几乎不用自己造组件。

### 没用 / 信息缺失的文档

- **`ARCHITECTURE.md` 没有"非能力型 app 怎么搭"**：它默认每个 app 都要注册能力 + IPC。但我的文件传输助手是单 app、不需要跨进程，文档没告诉我"可以只注册 storage、不注册 capability/IPC 也能跑"。我只能读 zipshare 源码确认"IPC 注册失败不影响运行"（zipshare main.dart 里 `try/catch` 包着 discovery.register）。
- **没有 HTTP server / 网络相关的任何文档**：框架里 15 个 app 没有一个做"手机开 HTTP 服务给电脑访问"，我必须自己从 Dart `HttpServer` 裸写，文档零帮助。
- **`docs/brain_config.md` / `docs/capabilities.md`**：与本任务无关（brain 是 AI 配置、capabilities 是能力清单），没读。
- **设计系统没有"组件 API 速查表"**：我要逐个 read `q_app_header.dart`、`q_inputs.dart` 才知道 `QAppHeader.gradient(...)`、`QTextField(label:...)` 的参数。文档只列了组件名，没给签名。

---

## B. 搭 app 阶段

### 照 checklist 做的步骤

1. **复制 android 模板**：`Copy-Item apps/zipshare/android apps/filetransfer/android`，改 `build.gradle.kts`（namespace + applicationId → `com.qingcheng.filetransfer`）、`MainActivity.kt`（package）、`AndroidManifest.xml`（label）。清单 4.1 的 sharedUserId 模板自带，没漏。
2. **pubspec.yaml**：照 zipshare 抄，去掉 archive（不需要压缩），保留 design/capability/storage/ipc + path_provider/file_picker/share_plus/url_launcher。
3. **main.dart**：照清单第 2 节骨架，但我**故意不注册 capability/IPC**（单 app 不需要），只保留 `QingChengStorage.init` + `setCurrentAppId`。清单没明确说"可不注册"，是我从 zipshare 源码推断的。
4. **familyApps**：在 `packages/storage/lib/src/qingcheng_storage.dart` 加 `'com.qingcheng.filetransfer'`（清单 4.2 明确要求）。
5. **核心功能**：自己写 `FileServer`（dart:io HttpServer，GET 网页/列表/下载带 Range，POST 分块上传续传）+ 电脑端单页网页（HTML+JS，拖拽上传、批量下载）+ 三个手机页面（地址/接收/发送）。

### 卡住 / 需要读源码猜的地方

- **"单 app 能不能不注册能力？"** 文档没直说。我读了 zipshare main.dart 发现 `discovery.register` 外面包了 `try/catch` 且注释"注册失败不影响应用独立运行"，才放心省略 IPC。这是 checklist 没说清的点。
- **设计系统组件签名**：`QAppHeader.gradient` vs `QAppHeader.compact`、`QTextField` 的 `label/hint/onChanged` 参数，全靠 read 源码。文档只给名字不给签名。
- **`QBaseAppMainScreen` 怎么用**：文档没给示例，我读 `base_app_main_screen.dart` 才发现 `screens` + `navItems`（`QNavItem(label, icon, activeIcon)`）两个必填参数。
- **文件存储路径**：需求要求存到 `Android/media/com.qingcheng.filetransfer/`。文档没讲怎么拿 external storage 根路径，我读 zipshare state（它用 `getApplicationDocumentsDirectory`）后，自己用 `getExternalStorageDirectories()` + 截断 `/Android/data/` 拼出根路径，再拼 media 目录。这是纯靠猜 + 试的。
- **上传续传的服务端设计**：文档零参考。我自己设计了 `/api/upload/start`（返回已接收字节数）→ `/api/upload/chunk`（追加写 .part 文件）→ `/api/upload/complete`（rename 落盘）的三段式，网页端按 4MB 分块 POST、断点续传重试 5 次。

### checklist 够不够用

- **够用的部分**：命名约定、Manifest sharedUserId、familyApps、pubspec 依赖、main.dart 骨架——这些 checklist 写得非常具体，照抄即可。
- **不够用的部分**：
  - checklist 假设"每个 app 都有能力 + IPC"，没说"纯单 app / 服务型 app 可以省略"。
  - checklist 没提"android 签名路径"这个坑（见 C 节）。
  - checklist 没提"图标怎么复制"（我只 cp 了 zipshare 的 icon.png，没跑 generate_icon.py）。
  - checklist 没提"非能力型 app 要不要进 capability_export"（实际上 filetransfer 没注册能力，导出仍显示 15 个 app，没报错，说明不注册也行）。

---

## C. 构建阶段

### 第一次构建：失败

```
Execution failed for task ':app:packageRelease'.
> SigningConfig "release" is missing required property "storeFile".
BUILD FAILED in 15m 24s
```

**根因**：`build.gradle.kts` 里 `rootProject.file("../../key.properties")` 路径算错。
- `rootProject` = `apps/filetransfer/android/`
- `../../key.properties` → `apps/key.properties`（不存在）
- 正确路径应是仓库根的 `key.properties`，即 `../../../key.properties`

因为 zipshare 的 `build.gradle.kts` 同样写 `../../key.properties`，但 zipshare 能构建——说明 zipshare 的构建时 `key.properties` 恰好在 `apps/` 下能找到（或 zipshare 从来没成功 release 构建过）。这是**从模板复制 gradle 文件时继承的隐藏 bug**，checklist 完全没提。

**修复**：改成 `rootProject.file("../../../key.properties")`。

### 第二次构建：成功

```
√ Built build\app\outputs\flutter-apk\app-release.apk (48.6MB)
```

**耗时**：第一次 15m24s（首次要下载 Gradle 8.14 + Android 依赖 + 编译），第二次 38.6s（依赖已缓存）。

**其他观察**：
- 构建全程 `flutter`/`dart` 版本与 `versions.yaml` 锁定一致（Flutter 3.44.8 / Dart 3.12.2），没版本漂移问题。
- `dart analyze lib` 从 14 个 error 修到 0（主要是我 Dart API 用错：`NetworkInterface.listInterfaces` 实为 `NetworkInterface.list()`、`ContentType.png` 实为 `ContentType('image','png')`、`context` 作用域、`Directory?` 空安全）。这些都是 Dart 常识，不是框架问题。
- `dart run tools/capability_export.dart` 通过：15 app，0 幽灵能力，0 实现未声明。

---

## D. 整体体验

### 框架能让 agent 快速造 app 吗？——能，但有条件

**快的部分（框架真正帮上忙的）**：
1. **设计系统现成**：`QBaseAppMainScreen` + `QAppHeader` + `QSpacing` + `QTextStyles` 让我三屏 UI 一下午写完，视觉和家族一致，不用自己调颜色/间距/圆角。这是最大红利。
2. **android 模板可复制**：zipshare 的 android 四件套（Manifest/gradle/MainActivity/gradle.properties）复制改 3 处就能用，省去 `flutter create` 的初始化。
3. **storage 包现成**：`QingChengStorage.init` + `setCurrentAppId` 两行接入，不用自己管 SharedPreferences/Hive。
4. **melos 自动发现**：新 app 不用改 melos.yaml，`pub get` 直接通。

**摩擦最大的部分**：
1. **checklist 假设"能力型 app"**：服务型/单 app 没有清晰指引，我得读源码猜"能不能省 IPC"。
2. **android 签名路径 bug**：从模板复制 gradle 文件会继承 `../../key.properties` 的错误相对路径，第一次 release 构建必炸，checklist 不提。
3. **设计系统无 API 速查**：组件名在文档里列了，签名要逐个 read 源码。
4. **非标准功能零参考**：HTTP server、external storage 路径、跨端网页，框架里没先例，全靠自己写。
5. **构建输出缓冲**：`flutter build apk` 的 stdout 在 PowerShell 里被缓冲，我只能靠轮询 java 进程 CPU/内存判断"还在编译还是卡死"，体验差。

### 框架缺什么

- 没有"服务型/单 app"的 adding_app 子清单。
- android 签名配置的路径约定没写进 checklist（埋雷）。
- 设计系统缺组件 API 速查表。
- 没有"非能力型 app 不进 capability_export"的说明（让人不确定要不要注册空能力）。
- 构建日志不可实时观察（环境问题，但框架可考虑文档提示 `--verbose`）。

---

## E. 具体建议

### 框架改进

1. **`docs/adding_app.md` 增补"非能力型 app"小节**：明确"单 app / 服务型 app 可省略 CapabilityRegistry + IpcServer + IpcDiscovery，只保留 storage 初始化"，并给一个最小 main.dart 示例。
2. **把签名路径坑写进 checklist 第 4 节**：明确"`build.gradle.kts` 的 key.properties 相对路径必须指向仓库根（`../../../key.properties`），复制模板时要核对"，并给一个跨 app 通用的修正版片段。
3. **`packages/design` 加一份 `docs/components.md` 或在 design.dart 加 godoc**：列出每个组件的构造签名（`QAppHeader.gradient(icon,title,subtitle,iconGradient,backgroundGradient)`、`QTextField(label,hint,onChanged,...)`），agent 不用逐个 read 源码。
4. **`capability_export` 对无能力 app 给提示**：现在 filetransfer 没注册能力，导出显示 15 app 没报错也没提示"filetransfer 未注册能力"。可加一行 warning，帮助 agent 确认"我是故意不注册还是漏了"。
5. **提供一个 `apps/_template` 干净模板**（而非从 zipshare 复制）：zipshare 带 archive/file_picker 桌面注册等无关依赖，复制过来要手动删，容易漏。干净模板能减少"复制后忘删依赖"的摩擦。

### 文档补充

1. **`docs/adding_app.md` 加"常见构建错误"表**：签名 storeFile 缺失、依赖版本漂移、Gradle 下载慢等，附修复命令。
2. **`ARCHITECTURE.md` 加一节"非能力型 app 架构"**：说明单 app 只用 storage + design、不碰 ipc/capability 也是合法结构。
3. **`docs/adding_app.md` 第 7 节图标**：写清"复制现有 app 的 assets/icons/icon.png 可直接构建，generate_icon.py 用于自定义图标"，避免 agent 纠结要不要跑脚本。
4. **加一份 `docs/storage_paths.md`**：讲清 external storage / media 目录 / `Android/media/<pkg>` 的获取方式（`getExternalStorageDirectories` + 截断），agent 不用猜。

### 本次交付物

- `apps/filetransfer/`：完整 app（main.dart + state + 3 screens + HTTP server + 电脑端网页 + android 配置）。
- `apps/filetransfer/build/app/outputs/flutter-apk/app-release.apk`：48.6MB release APK，构建通过。
- `packages/storage/lib/src/qingcheng_storage.dart`：familyApps 加入 `com.qingcheng.filetransfer`。
- 能力导出 0 幽灵能力 / 0 实现未声明。

> AI生成
