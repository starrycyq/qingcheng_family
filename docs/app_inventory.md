# App 清单

> 由 `dart run tools/app_inventory.dart` 自动生成，请勿手改。
> 覆盖 16 个 app，供 agent 造新 app 时选最接近的模板。

## 汇总

| app | applicationId | 能力数 | 关键依赖 | 特殊功能 |
|---|---|---|---|---|
| `ai` | `com.qingcheng.brain` | 6 | `design`, `ai_sdk`, `capability`, `storage` | AI配置, HTTP, 数据库 |
| `aiya` | `com.qingcheng.aiya` | 2 | `design`, `ai_sdk`, `storage`, `capability` | 能力型 |
| `business` | `com.preboot.preboot` | 2 | `design`, `ai_sdk`, `storage`, `capability` | 能力型 |
| `calendar` | `com.qingcheng.calendar` | 2 | `design`, `capability`, `storage`, `ipc` | 能力型 |
| `filetransfer` | `com.qingcheng.filetransfer` | 0 | `design`, `capability`, `storage`, `ipc` | HTTP |
| `health` | `com.qingcheng.health` | 3 | `design`, `capability`, `storage`, `ipc` | 提醒, 通知 |
| `myphone` | `com.qingcheng.myphone` | 2 | `design`, `capability`, `storage`, `ipc` | 能力型 |
| `notes` | `com.qingcheng.notes` | 2 | `design`, `capability`, `storage`, `engine_bridge` | 能力型 |
| `quick_search` | `com.qingcheng.quicksearch` | 1 | `design`, `capability`, `storage`, `ipc` | 能力型 |
| `shisheng` | `com.qingcheng.shisheng` | 2 | `design`, `capability`, `storage`, `ipc` | 能力型 |
| `snow_white` | `com.qingcheng.snowwhite` | 2 | `design`, `capability`, `storage`, `ipc` | 相机, 能力型 |
| `suiyinzi` | `com.qingcheng.suiyinzi` | 2 | `design`, `capability`, `storage`, `ipc` | 数据库, 能力型 |
| `super_executor` | `com.qingcheng.superexecutor` | 2 | `design`, `capability`, `storage`, `ipc` | 能力型 |
| `translate` | `com.qingcheng.translate` | 1 | `design`, `capability`, `storage`, `ipc` | 能力型 |
| `work_timer` | `com.qingcheng.worktimer` | 2 | `design`, `capability`, `storage`, `ipc` | 能力型 |
| `zipshare` | `com.qingcheng.zipshare` | 3 | `design`, `capability`, `storage`, `ipc` | 压缩, 能力型 |

## ai（com.qingcheng.brain）

- **appId**: `brain`
- **能力**: 
  - `ask` — 向AI提问
  - `think` — AI深度思考
  - `summarize` — AI总结内容
  - `translate` — AI翻译
  - `analyze` — AI分析数据
  - `list_capabilities` — 列出所有能力
- **依赖**: `design`, `ai_sdk`, `capability`, `storage`, `engine_bridge`, `ipc`, `provider`, `uuid`, `sqflite`, `path_provider`, `url_launcher`
- **页面**: CapabilitiesScreen, ChatScreen, ConfigManagerScreen, MainScreen, SettingsScreen
- **特殊功能**: AI配置, HTTP, 数据库

## aiya（com.qingcheng.aiya）

- **appId**: `aiya`
- **能力**: 
  - `roast` — AI吐槽
  - `knowledge` — AI科普
- **依赖**: `design`, `ai_sdk`, `storage`, `capability`, `ipc`, `provider`
- **页面**: 未知
- **特殊功能**: 能力型

## business（com.preboot.preboot）

- **appId**: `business`
- **能力**: 
  - `generate` — 生成商业文案
  - `template` — 查询模板
- **依赖**: `design`, `ai_sdk`, `storage`, `capability`, `ipc`, `provider`, `uuid`
- **页面**: HomeScreen
- **特殊功能**: 能力型

## calendar（com.qingcheng.calendar）

- **appId**: `calendar`
- **能力**: 
  - `list` — 查询日程
  - `schedule` — 添加日程
- **依赖**: `design`, `capability`, `storage`, `ipc`, `provider`
- **页面**: CalendarViewScreen
- **特殊功能**: 能力型

## filetransfer（com.qingcheng.filetransfer）

- **appId**: `—`
- **能力**: 无（单 app / 服务型）
- **依赖**: `design`, `capability`, `storage`, `ipc`, `provider`, `path_provider`, `file_picker`, `share_plus`, `url_launcher`
- **页面**: AddressScreen, FilesScreen, SendScreen
- **特殊功能**: HTTP

## health（com.qingcheng.health）

- **appId**: `health`
- **能力**: 
  - `record_water` — 记录饮水
  - `record_weight` — 记录体重
  - `analyze` — 健康数据分析
- **依赖**: `design`, `capability`, `storage`, `ipc`, `reminder`, `provider`, `permission_handler`, `uuid`
- **页面**: PermissionsScreen, PlanScreen, ProfileScreen, TodayScreen
- **特殊功能**: 提醒, 通知

## myphone（com.qingcheng.myphone）

- **appId**: `myphone`
- **能力**: 
  - `shortcut` — 快捷入口
  - `system` — 系统信息
- **依赖**: `design`, `capability`, `storage`, `ipc`, `native`, `provider`, `url_launcher`
- **页面**: AppsScreen, DiscoverScreen, ShortcutsScreen, SplashScreen, SystemScreen
- **特殊功能**: 能力型

## notes（com.qingcheng.notes）

- **appId**: `notes`
- **能力**: 
  - `write` — 创建笔记
  - `search` — 搜索笔记
- **依赖**: `design`, `capability`, `storage`, `engine_bridge`, `ipc`, `provider`, `uuid`
- **页面**: HomeScreen, NotesListScreen, NotesMainScreen, SettingsScreen
- **特殊功能**: 能力型

## quick_search（com.qingcheng.quicksearch）

- **appId**: `quick_search`
- **能力**: 
  - `search` — 搜索互联网
- **依赖**: `design`, `capability`, `storage`, `ipc`, `provider`, `dio`, `url_launcher`
- **页面**: AiChatScreen, HistoryScreen, SearchScreen
- **特殊功能**: 能力型

## shisheng（com.qingcheng.shisheng）

- **appId**: `shisheng`
- **能力**: 
  - `query` — 查询课时
  - `record` — 记录课时
- **依赖**: `design`, `capability`, `storage`, `ipc`, `provider`, `uuid`
- **页面**: ShishengMainScreen, StudentHomeScreen, StudentProfileScreen, StudentSessionsScreen, StudentTeacherScreen, TeacherHomeScreen, TeacherProfileScreen, TeacherSessionsScreen, TeacherStudentsScreen
- **特殊功能**: 能力型

## snow_white（com.qingcheng.snowwhite）

- **appId**: `snow_white`
- **能力**: 
  - `capture` — 拍照
  - `filter` — 美颜滤镜
- **依赖**: `design`, `capability`, `storage`, `ipc`, `provider`, `camera`, `path_provider`
- **页面**: GalleryScreen, MainScreen, MirrorScreen, SettingsScreen
- **特殊功能**: 相机, 能力型

## suiyinzi（com.qingcheng.suiyinzi）

- **appId**: `suiyinzi`
- **能力**: 
  - `record_expense` — 记录消费
  - `analyze` — 消费分析
- **依赖**: `design`, `capability`, `storage`, `ipc`, `provider`, `sqflite`, `uuid`
- **页面**: CalculatorScreen, LedgerScreen, SettingsScreen, StatsScreen
- **特殊功能**: 数据库, 能力型

## super_executor（com.qingcheng.superexecutor）

- **appId**: `super_executor`
- **能力**: 
  - `execute` — 执行脚本
  - `stop` — 停止脚本
- **依赖**: `design`, `capability`, `storage`, `ipc`, `provider`, `uuid`
- **页面**: LogsScreen, MainScreen, ScriptsScreen, SettingsScreen
- **特殊功能**: 能力型

## translate（com.qingcheng.translate）

- **appId**: `translate`
- **能力**: 
  - `history` — 历史记录
- **依赖**: `design`, `capability`, `storage`, `ipc`, `provider`, `uuid`, `http`, `file_picker`
- **页面**: ChineseScreen, ClassicalScreen, ColorScreen, EncodeScreen, HistoryScreen, MarkdownScreen, PinyinScreen, TermScreen, UnitScreen
- **特殊功能**: 能力型

## work_timer（com.qingcheng.worktimer）

- **appId**: `work_timer`
- **能力**: 
  - `punch` — 打卡
  - `stats` — 工时统计
- **依赖**: `design`, `capability`, `storage`, `ipc`, `provider`, `path_provider`
- **页面**: PunchScreen, RecordsScreen, SalaryScreen
- **特殊功能**: 能力型

## zipshare（com.qingcheng.zipshare）

- **appId**: `zipshare`
- **能力**: 
  - `compress` — 压缩文件
  - `share` — 分享文件
  - `extract` — 解压文件到固定目录
- **依赖**: `design`, `capability`, `storage`, `ipc`, `provider`, `path_provider`, `file_picker`, `archive`, `share_plus`, `url_launcher`
- **页面**: ArchiveScreen, FilesScreen
- **特殊功能**: 压缩, 能力型

