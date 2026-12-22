import 'dart:convert';
import 'dart:io';

import 'package:ai_sdk/ai_sdk.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Brain 配置文件读取
///
/// 配置从固定用户文件 `ai_config.json`（位于 app documents 目录）读取，
/// 由 agent 在构建 app 时生成并随 app 一起交付，用户无需在手机上手填 API Key。
/// 日后改配置只需改这份文档，接口/模型/Key 都可自由调整。
class BrainConfigFile {
  BrainConfigFile._();

  static const _fileName = 'ai_config.json';

  /// 配置文件完整路径（app documents 目录下）
  static Future<String> _path() async {
    final dir = await getApplicationDocumentsDirectory();
    return p.join(dir.path, _fileName);
  }

  /// 读取配置；文件不存在或解析失败返回 null（不抛异常，由调用方决定如何提示）。
  static Future<AiConfig?> load() async {
    try {
      final file = File(await _path());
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
    final file = File(await _path());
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
    final file = File(await _path());
    return file.existsSync();
  }

  static AiProviderType _parseProvider(String? name) {
    return AiProviderType.values.firstWhere(
      (e) => e.name == name,
      orElse: () => AiProviderType.deepseek,
    );
  }
}
