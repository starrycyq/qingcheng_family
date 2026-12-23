import 'dart:convert';
import 'dart:io';

import 'package:ai_sdk/ai_sdk.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Brain 配置文件读取
///
/// 配置从固定用户文件 `ai_config.json`（位于 app external storage 目录）读取，
/// 由 agent 在构建 app 时生成并随 app 一起交付，用户无需在手机上手填 API Key。
/// 用户用文件管理器把文件放到固定路径即可（不改名），日后改配置只需覆盖这份文件。
class BrainConfigFile {
  BrainConfigFile._();

  static const _fileName = 'ai_config.json';

  /// 配置文件完整路径（app external storage 目录，文件管理器可访问）
  static Future<String?> _path() async {
    final dir = await getExternalStorageDirectory();
    if (dir == null) return null;
    return p.join(dir.path, _fileName);
  }

  /// 读取配置；文件不存在或解析失败返回 null（不抛异常，由调用方决定如何提示）。
  static Future<AiConfig?> load() async {
    try {
      final path = await _path();
      if (path == null) return null;
      final file = File(path);
      if (!file.existsSync()) return null;
      final raw = file.readAsStringSync();
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return AiConfig(
        provider: _parseProvider(json['provider'] as String?),
        apiKey: json['apiKey'] as String? ?? '',
        model: json['model'] as String? ?? '',
        baseUrl: json['baseUrl'] as String? ?? '',
        temperature: (json['temperature'] as num?)?.toDouble() ?? 0.7,
        maxTokens: json['maxTokens'] as int? ?? 4096,
        systemPrompt: json['systemPrompt'] as String?,
      );
    } catch (e) {
      debugPrint('[BrainConfigFile] 读取配置失败: $e');
      return null;
    }
  }

  /// 写入配置（agent 生成配置文档时用）
  static Future<void> save(AiConfig config) async {
    final path = await _path();
    if (path == null) return;
    final file = File(path);
    final json = {
      'provider': config.provider.name,
      'apiKey': config.apiKey,
      'model': config.model,
      'baseUrl': config.baseUrl,
      'temperature': config.temperature,
      'maxTokens': config.maxTokens,
      if (config.systemPrompt != null) 'systemPrompt': config.systemPrompt,
    };
    await file.writeAsString(jsonEncode(json), flush: true);
  }

  /// 检查配置文件是否存在（用于 UI 提示"配置未设置"）
  static Future<bool> exists() async {
    final path = await _path();
    if (path == null) return false;
    return File(path).existsSync();
  }

  static AiProviderType _parseProvider(String? name) {
    return AiProviderType.values.firstWhere(
      (e) => e.name == name,
      orElse: () => AiProviderType.deepseek,
    );
  }
}
