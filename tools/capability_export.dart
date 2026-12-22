// 能力清单静态导出器
//
// 扫描 apps/*/lib/main.dart，交叉比对"能力声明"（FamilyAppInfo.capabilities）
// 与"能力实现"（CapabilityHandler 的 identifier），产出静态能力清单。
//
// 不依赖任何 Flutter 包，纯文本处理。运行：
//   dart run tools/capability_export.dart
// 输出：docs/capabilities.md
library;

import 'dart:io';

final _appDir = Directory('apps');

/// 一个 app 的能力声明与实现
class _AppCaps {
  _AppCaps(this.appId, this.packageName);

  final String appId;
  final String packageName;
  final Map<String, String> declared = {}; // method -> description
  final Map<String, String> implemented = {}; // method -> action（来自 identifier）
}

void main() {
  final apps = <_AppCaps>[];

  for (final appDir in _appDir.listSync().whereType<Directory>()) {
    final mainFile = File('${appDir.path}/lib/main.dart');
    if (!mainFile.existsSync()) continue;

    final src = mainFile.readAsStringSync();
    final appId = _extractAppId(src);
    final packageName = _extractPackageName(src);
    if (appId == null) continue;

    final caps = _AppCaps(appId, packageName ?? appId);
    _extractDeclared(src, caps);
    _extractImplemented(src, caps);
    apps.add(caps);
  }

  apps.sort((a, b) => a.appId.compareTo(b.appId));

  final buffer = StringBuffer();
  buffer.writeln('# 能力清单（静态导出）');
  buffer.writeln();
  buffer.writeln('> 由 `dart run tools/capability_export.dart` 自动生成，请勿手改。');
  buffer.writeln('> 覆盖 ${apps.length} 个 app，共 '
      '${apps.fold<int>(0, (s, a) => s + a.declared.length)} 条声明能力。');
  buffer.writeln();

  final ghost = <String>[];
  final mismatch = <String>[];

  for (final app in apps) {
    buffer.writeln('## ${app.appId}（${app.packageName}）');
    buffer.writeln();
    buffer.writeln('| method | description | 实现状态 |');
    buffer.writeln('|---|---|---|');
    // 合并声明与实现
    final methods = {...app.declared.keys, ...app.implemented.keys}.toList()..sort();
    for (final m in methods) {
      final declared = app.declared[m];
      final implemented = app.implemented[m];
      String status;
      if (declared != null && implemented != null) {
        status = '✅ 已实现';
      } else if (declared != null && implemented == null) {
        status = '⚠️ 幽灵能力（声明未实现）';
        ghost.add('${app.appId}.$m');
      } else {
        status = '⚠️ 实现了但未声明';
        mismatch.add('${app.appId}.$m');
      }
      buffer.writeln(
          '| `${m}` | ${declared ?? implemented ?? ''} | $status |');
    }
    buffer.writeln();
  }

  // 汇总问题
  buffer.writeln('---');
  buffer.writeln();
  buffer.writeln('## 待修复问题');
  buffer.writeln();
  if (ghost.isEmpty && mismatch.isEmpty) {
    buffer.writeln('无。声明与实现一致。');
  } else {
    if (ghost.isNotEmpty) {
      buffer.writeln('### 幽灵能力（声明了但无实现，调用会返回"未注册的能力方法"）');
      for (final g in ghost) {
        buffer.writeln('- `$g`');
      }
      buffer.writeln();
    }
    if (mismatch.isNotEmpty) {
      buffer.writeln('### 实现未声明（注册了但没写进 FamilyAppInfo，发现清单里看不到）');
      for (final m in mismatch) {
        buffer.writeln('- `$m`');
      }
      buffer.writeln();
    }
  }

  final docsDir = Directory('docs');
  if (!docsDir.existsSync()) docsDir.createSync();
  final out = File('docs/capabilities.md');
  out.writeAsStringSync(buffer.toString());
  print('已生成 ${out.path}');
  print('  app 数: ${apps.length}');
  print('  幽灵能力: ${ghost.length} ${ghost}');
  print('  实现未声明: ${mismatch.length} ${mismatch}');
}

/// 从 main.dart 提取 IpcDiscovery(appId: 'xxx') 的 appId
String? _extractAppId(String src) {
  final m = RegExp(r"IpcDiscovery\(appId:\s*'(\w+)'").firstMatch(src);
  return m?.group(1);
}

/// 从 main.dart 提取 packageName
String? _extractPackageName(String src) {
  final m = RegExp(r"packageName:\s*'([^']+)'").firstMatch(src);
  return m?.group(1);
}

/// 提取 FamilyAppInfo.capabilities 里的 AppCapability(method, description)
void _extractDeclared(String src, _AppCaps caps) {
  final re = RegExp(r"AppCapability\(\s*method:\s*'(\w+)'\s*,\s*description:\s*'([^']*)'");
  for (final m in re.allMatches(src)) {
    caps.declared[m.group(1)!] = m.group(2)!;
  }
}

/// 提取 CapabilityHandler 的 identifier(app, action)
void _extractImplemented(String src, _AppCaps caps) {
  // CapabilityIdentifier(app: 'xxx', action: 'yyy', ...)
  final re = RegExp(
      r"CapabilityIdentifier\(\s*app:\s*'(\w+)'\s*,\s*action:\s*'(\w+)'");
  for (final m in re.allMatches(src)) {
    caps.implemented[m.group(2)!] = m.group(2)!;
  }
}
