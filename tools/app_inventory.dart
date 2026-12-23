// App 清单扫描器
//
// 扫描 apps/*/lib/main.dart + pubspec.yaml，提取每个 app 的：
// - appId / applicationId
// - 注册的能力（method + description）
// - pubspec 依赖
// - UI 结构（screens 数量 + 导航）
// - 特殊功能标记
//
// 运行：dart run tools/app_inventory.dart
// 输出：docs/app_inventory.md
library;

import 'dart:io';

final _appDir = Directory('apps');

void main() {
  final apps = <_AppInfo>[];

  for (final appDir in _appDir.listSync().whereType<Directory>()) {
    final mainFile = File('${appDir.path}/lib/main.dart');
    final pubspecFile = File('${appDir.path}/pubspec.yaml');
    if (!mainFile.existsSync()) continue;

    final mainSrc = mainFile.readAsStringSync();
    final pubSrc = pubspecFile.existsSync() ? pubspecFile.readAsStringSync() : '';

    final info = _AppInfo(
      name: appDir.path.split(Platform.pathSeparator).last,
      appId: _extractAppId(mainSrc),
      applicationId: _extractApplicationId(appDir.path),
      caps: _extractCapabilities(mainSrc),
      deps: _extractDeps(pubSrc),
      screens: _extractScreens(mainSrc),
      special: _detectSpecial(mainSrc, pubSrc, appDir.path),
    );
    apps.add(info);
  }

  apps.sort((a, b) => a.name.compareTo(b.name));

  final buffer = StringBuffer();
  buffer.writeln('# App 清单');
  buffer.writeln();
  buffer.writeln('> 由 `dart run tools/app_inventory.dart` 自动生成，请勿手改。');
  buffer.writeln('> 覆盖 ${apps.length} 个 app，供 agent 造新 app 时选最接近的模板。');
  buffer.writeln();

  // 汇总表
  buffer.writeln('## 汇总');
  buffer.writeln();
  buffer.writeln('| app | applicationId | 能力数 | 关键依赖 | 特殊功能 |');
  buffer.writeln('|---|---|---|---|---|');
  for (final app in apps) {
    buffer.writeln(
      '| `${app.name}` | `${app.applicationId}` | ${app.caps.length} | '
      '${app.deps.take(4).map((d) => '`$d`').join(', ')} | ${app.special.isEmpty ? '—' : app.special.join(', ')} |',
    );
  }
  buffer.writeln();

  // 详情
  for (final app in apps) {
    buffer.writeln('## ${app.name}（${app.applicationId}）');
    buffer.writeln();
    buffer.writeln('- **appId**: `${app.appId ?? '—'}`');
    buffer.writeln('- **能力**: ${app.caps.isEmpty ? '无（单 app / 服务型）' : ''}');
    for (final c in app.caps) {
      buffer.writeln('  - `${c.method}` — ${c.description}');
    }
    buffer.writeln('- **依赖**: ${app.deps.isEmpty ? '无' : app.deps.map((d) => '`$d`').join(', ')}');
    buffer.writeln('- **页面**: ${app.screens.isEmpty ? '未知' : app.screens.join(', ')}');
    if (app.special.isNotEmpty) {
      buffer.writeln('- **特殊功能**: ${app.special.join(', ')}');
    }
    buffer.writeln();
  }

  final docsDir = Directory('docs');
  if (!docsDir.existsSync()) docsDir.createSync();
  final out = File('docs/app_inventory.md');
  out.writeAsStringSync(buffer.toString());
  print('已生成 ${out.path}');
  print('  app 数: ${apps.length}');
}

class _AppInfo {
  _AppInfo({
    required this.name,
    this.appId,
    this.applicationId,
    this.caps = const [],
    this.deps = const [],
    this.screens = const [],
    this.special = const [],
  });

  final String name;
  final String? appId;
  final String? applicationId;
  final List<_Cap> caps;
  final List<String> deps;
  final List<String> screens;
  final List<String> special;
}

class _Cap {
  _Cap({required this.method, required this.description});
  final String method;
  final String description;
}

/// 从 main.dart 提取 IpcDiscovery(appId: 'xxx')
String? _extractAppId(String src) {
  final m = RegExp(r"IpcDiscovery\(appId:\s*'(\w+)'").firstMatch(src);
  return m?.group(1);
}

/// 提取 applicationId（从 build.gradle.kts）
String? _extractApplicationId(String appDirPath) {
  final gradle = File('$appDirPath/android/app/build.gradle.kts');
  if (gradle.existsSync()) {
    final m = RegExp(r'applicationId\s*=\s*"([^"]+)"').firstMatch(gradle.readAsStringSync());
    if (m != null) return m.group(1);
  }
  return null;
}

/// 提取能力声明（AppCapability(method, description)）
List<_Cap> _extractCapabilities(String src) {
  final re = RegExp(r"AppCapability\(\s*method:\s*'(\w+)'\s*,\s*description:\s*'([^']*)'");
  return re.allMatches(src).map((m) => _Cap(method: m.group(1)!, description: m.group(2)!)).toList();
}

/// 提取 pubspec 依赖（path 依赖 + 关键 pub.dev 包）
List<String> _extractDeps(String pubSrc) {
  final deps = <String>[];
  // path 依赖
  final pathRe = RegExp(r'^\s*(\w+):\s*\n\s*path:\s', multiLine: true);
  for (final m in pathRe.allMatches(pubSrc)) {
    deps.add(m.group(1)!);
  }
  // 关键 pub.dev 包
  final keyPkgs = ['provider', 'sqflite', 'path_provider', 'file_picker', 'share_plus',
    'url_launcher', 'uuid', 'flutter_local_notifications', 'camera', 'image_picker',
    'archive', 'webview_flutter', 'http', 'dio', 'workmanager', 'permission_handler'];
  final lineRe = RegExp(r'^\s*(\w+):\s*[\d^]', multiLine: true);
  for (final m in lineRe.allMatches(pubSrc)) {
    final pkg = m.group(1)!;
    if (keyPkgs.contains(pkg) && !deps.contains(pkg)) deps.add(pkg);
  }
  return deps;
}

/// 提取页面名称（QBaseAppMainScreen screens 列表）
List<String> _extractScreens(String src) {
  final screenRe = RegExp(r'([A-Z]\w+)Screen\(\)');
  return screenRe.allMatches(src).map((m) => m.group(1)! + 'Screen').toSet().toList()..sort();
}

/// 检测特殊功能（扫描全部 lib/*.dart + pubspec）
List<String> _detectSpecial(String mainSrc, String pubSrc, String appDirPath) {
  final special = <String>{};
  // 合并 main.dart + 所有 lib 下的 dart 文件
  final allSrc = StringBuffer(mainSrc);
  final libDir = Directory('$appDirPath/lib');
  if (libDir.existsSync()) {
    for (final f in libDir.listSync(recursive: true).whereType<File>()) {
      if (f.path.endsWith('.dart') && !f.path.endsWith('main.dart')) {
        allSrc.write(f.readAsStringSync());
      }
    }
  }
  final src = allSrc.toString();
  if (src.contains('HttpServer') || src.contains('HttpClient')) special.add('HTTP');
  if (pubSrc.contains('camera:') || src.contains('Camera')) special.add('相机');
  if (pubSrc.contains('image_picker:')) special.add('图片选择');
  if (pubSrc.contains('archive:')) special.add('压缩');
  if (pubSrc.contains('flutter_local_notifications') || src.contains('LocalNotifications')) special.add('通知');
  if (pubSrc.contains('workmanager') || src.contains('Workmanager')) special.add('后台任务');
  if (pubSrc.contains('webview_flutter')) special.add('WebView');
  if (src.contains('BrainConfigFile') || src.contains('BrainHttpServer')) special.add('AI配置');
  if (pubSrc.contains('sqflite')) special.add('数据库');
  if (src.contains('CapabilityRegistry.instance.register')) special.add('能力型');
  if (src.contains('ReminderPermissions') || src.contains('BackgroundScheduler')) special.add('提醒');
  return special.toList()..sort();
}
