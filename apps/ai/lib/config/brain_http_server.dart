import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:ai_sdk/ai_sdk.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Brain HTTP 配置服务
///
/// brain 启动时开一个 HTTP server（端口 8765），监听局域网。
/// - GET /config → 返回当前配置（JSON）
/// - POST /config → 接收新配置，更新 brain_state，实时生效
///
/// agent 在电脑上 POST 配置到 http://<手机IP>:8765/config，用户零操作。
/// brain 必须 running（前台或前台服务），同局域网。
class BrainHttpServer {
  BrainHttpServer._();

  static const _port = 8765;
  static HttpServer? _server;
  static String? _localIp;
  static int _requestCount = 0;

  /// 已收到请求计数（UI 显示用）
  static int get requestCount => _requestCount;

  /// 启动 HTTP server，返回本机局域网 IP（用于显示地址）
  static Future<String> start() async {
    if (_server != null) return _localIp ?? '127.0.0.1';

    _server = await HttpServer.bind(InternetAddress.anyIPv4, _port);

    // 先注册 handler，再检测 IP（检测可能卡住，不能阻塞 listen）
    _server!.listen((request) async {
      await _handleRequest(request);
    });

    _localIp = await _detectLocalIp();
    debugPrint('[BrainHttpServer] 启动于 http://$_localIp:$_port');
    return _localIp!;
  }

  /// 停止 HTTP server
  static Future<void> stop() async {
    await _server?.close();
    _server = null;
  }

  /// 获取本机局域网 IP
  static Future<String> _detectLocalIp() async {
    try {
      final interfaces = await NetworkInterface.list(type: InternetAddressType.IPv4);
      for (final iface in interfaces) {
        for (final addr in iface.addresses) {
          if (!addr.isLoopback && addr.type == InternetAddressType.IPv4) {
            return addr.address;
          }
        }
      }
    } catch (_) {}
    return '127.0.0.1';
  }

  /// 获取当前地址（用于 UI 显示）
  static String get address => 'http://${_localIp ?? '127.0.0.1'}:$_port';

  /// 处理 HTTP 请求
  static Future<void> _log(String msg) async {
    try {
      final dir = await getExternalStorageDirectory();
      if (dir != null) {
        final file = File('${dir.path}/brain_http.log');
        final line = '${DateTime.now().toIso8601String()} $msg\n';
        await file.writeAsString(line, mode: FileMode.append);
      }
    } catch (_) {}
  }

  static Future<void> _handleRequest(HttpRequest request) async {
    _requestCount++;
    final logMsg = '请求 #$_requestCount: ${request.method} ${request.uri.path}';
    debugPrint('[BrainHttpServer] $logMsg');
    await _log(logMsg);
    try {
      final path = request.uri.path;

      if (path == '/config' && request.method == 'GET') {
        await _handleGetConfig(request);
      } else if (path == '/config' && request.method == 'POST') {
        await _handlePostConfig(request);
      } else if (path == '/' || path == '/health') {
        _respond(request, 200, {'status': 'ok', 'service': 'brain-config'});
      } else {
        _respond(request, 404, {'error': 'not found', 'endpoints': ['GET /config', 'POST /config']});
      }
    } catch (e, st) {
      debugPrint('[BrainHttpServer] handler 异常: $e\n$st');
      try {
        _respond(request, 500, {'error': 'internal: $e'});
      } catch (_) {
        debugPrint('[BrainHttpServer] response 发送失败');
      }
    }
  }

  /// GET /config → 返回当前配置
  ///
  /// 局域网监听接口，apiKey 必须脱敏返回，防止同网设备窃取密钥。
  /// POST /config 的响应保留明文（agent 本机可信，且需要确认写入结果）。
  static Future<void> _handleGetConfig(HttpRequest request) async {
    // 从 brain_state 拿当前配置
    final config = _currentConfig;
    if (config == null) {
      _respond(request, 404, {'error': 'no config'});
      return;
    }
    _respond(request, 200, _configToJson(config, maskApiKey: true));
  }

  /// POST /config → 接收新配置
  static Future<void> _handlePostConfig(HttpRequest request) async {
    try {
      final body = await utf8.decoder.bind(request).join();
      final json = jsonDecode(body) as Map<String, dynamic>;
      final config = _jsonToConfig(json);
      if (config == null) {
        _respond(request, 400, {'error': 'invalid config', 'spec': _configSpec()});
        return;
      }
      // 更新 brain_state
      _onConfigPosted?.call(config);
      _respond(request, 200, {'status': 'ok', 'config': _configToJson(config)});
    } catch (e) {
      _respond(request, 400, {'error': 'parse error: $e', 'spec': _configSpec()});
    }
  }

  // ---- 配置 <-> JSON 转换 ----

  static AiConfig? _currentConfig;

  /// brain_state 设置当前配置（HTTP server 读它）
  static void setCurrentConfig(AiConfig? config) {
    _currentConfig = config;
  }

  /// brain_state 注册 POST /config 回调（收到新配置时调用）
  static void Function(AiConfig config)? _onConfigPosted;
  static void onConfigPosted(void Function(AiConfig config) callback) {
    _onConfigPosted = callback;
  }

  static Map<String, dynamic> _configToJson(AiConfig config,
      {bool maskApiKey = true}) {
    final apiKey = config.apiKey;
    return {
      'provider': config.provider.name,
      // 对外接口一律脱敏：key 长度 + 前缀，便于确认已配置而不泄露全文
      'apiKey': maskApiKey && apiKey.isNotEmpty
          ? '${apiKey.substring(0, apiKey.length > 8 ? 8 : apiKey.length)}...（${apiKey.length} 字符）'
          : apiKey,
      'model': config.model,
      'baseUrl': config.baseUrl,
      'temperature': config.temperature,
      'maxTokens': config.maxTokens,
      if (config.systemPrompt != null) 'systemPrompt': config.systemPrompt,
    };
  }

  static AiConfig? _jsonToConfig(Map<String, dynamic> json) {
    final providerStr = json['provider'] as String?;
    final provider = AiProviderType.values.firstWhere(
      (e) => e.name == providerStr,
      orElse: () => AiProviderType.openai,
    );
    return AiConfig(
      provider: provider,
      apiKey: json['apiKey'] as String? ?? '',
      model: json['model'] as String? ?? '',
      baseUrl: json['baseUrl'] as String? ?? '',
      temperature: (json['temperature'] as num?)?.toDouble() ?? 0.7,
      maxTokens: json['maxTokens'] as int? ?? 4096,
      systemPrompt: json['systemPrompt'] as String?,
    );
  }

  /// 配置规范（agent POST 时的 JSON schema）
  static Map<String, dynamic> _configSpec() {
    return {
      'fields': {
        'provider': 'AiProviderType.name（openai/dashscope/deepseek/zhipu/moonshot/baichuan/xunfei/hunyuan）',
        'apiKey': 'string，API token',
        'model': 'string，模型名（如 Qwen/Qwen2.5-7B-Instruct）',
        'baseUrl': 'string，完整 chat completions 端点',
        'temperature': 'number，默认 0.7',
        'maxTokens': 'int，默认 4096',
        'systemPrompt': 'string?，系统提示词',
      },
      'example': {
        'provider': 'openai',
        'apiKey': 'ms-xxxxx',
        'model': 'Qwen/Qwen2.5-7B-Instruct',
        'baseUrl': 'https://api-inference.modelscope.cn/v1/chat/completions',
        'temperature': 0.7,
        'maxTokens': 4096,
      },
    };
  }

  static void _respond(HttpRequest request, int status, Map<String, dynamic> body) {
    request.response
      ..statusCode = status
      ..headers.contentType = ContentType.json
      ..write(jsonEncode(body));
    request.response.close();
  }
}
