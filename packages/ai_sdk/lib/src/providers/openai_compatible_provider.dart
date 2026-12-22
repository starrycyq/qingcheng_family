import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:logging/logging.dart';
import 'ai_provider.dart';

final _logger = Logger('OpenAICompatibleProvider');

/// OpenAI 兼容格式的通用 Provider
///
/// 适用于 DeepSeek、OpenAI、智谱清言、月之暗面、百川智能、讯飞星火、腾讯混元等
/// 所有遵循 OpenAI Chat Completions API 格式的厂商
class OpenAICompatibleProvider implements AiProvider {
  OpenAICompatibleProvider(this.type, this.name) {
    _dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 120),
      ),
    );
    _addRetryInterceptor(_dio);
  }

  @override
  final AiProviderType type;

  @override
  final String name;

  late final Dio _dio;
  CancelToken? _cancelToken;

  static const _maxRetries = 2;
  static const _retryBaseDelayMs = 500;

  void _addRetryInterceptor(Dio dio) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onError: (error, handler) async {
          final retryCount =
              error.requestOptions.extra['_retryCount'] as int? ?? 0;
          if (retryCount >= _maxRetries || !_shouldRetry(error)) {
            return handler.next(error);
          }
          final delay = _retryBaseDelayMs * (1 << retryCount);
          _logger.info(
            '${name} 请求重试 ${retryCount + 1}/$_maxRetries，等待 ${delay}ms',
          );
          await Future<void>.delayed(Duration(milliseconds: delay));
          error.requestOptions.extra['_retryCount'] = retryCount + 1;
          try {
            final response = await dio.fetch<dynamic>(error.requestOptions);
            return handler.resolve(response);
          } catch (e) {
            return handler.next(error);
          }
        },
      ),
    );
  }

  bool _shouldRetry(DioException error) {
    if (error.type == DioExceptionType.cancel) return false;
    // 只重试服务端错误和网络错误
    if (error.response?.statusCode != null) {
      return error.response!.statusCode! >= 500;
    }
    return error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout;
  }

  String _resolveUrl(AiConfig config) =>
      config.baseUrl.isNotEmpty ? config.baseUrl : _defaultBaseUrl(type);

  static String _defaultBaseUrl(AiProviderType type) => switch (type) {
    AiProviderType.deepseek => 'https://api.deepseek.com/v1/chat/completions',
    AiProviderType.openai => 'https://api.openai.com/v1/chat/completions',
    AiProviderType.zhipu =>
      'https://open.bigmodel.cn/api/paas/v4/chat/completions',
    AiProviderType.moonshot => 'https://api.moonshot.cn/v1/chat/completions',
    AiProviderType.baichuan =>
      'https://api.baichuan-ai.com/v1/chat/completions',
    AiProviderType.xunfei =>
      'https://spark-api-open.xf-yun.com/v1/chat/completions',
    AiProviderType.hunyuan =>
      'https://api.hunyuan.cloud.tencent.com/v1/chat/completions',
    _ => throw ArgumentError('Unknown provider: $type'),
  };

  @override
  Future<AiResult> chat(AiConfig config, List<AiMessage> messages) async {
    _cancelToken = CancelToken();
    final stopwatch = Stopwatch()..start();

    final response = await _dio.post<Map<String, dynamic>>(
      _resolveUrl(config),
      options: Options(
        headers: {
          'Authorization': 'Bearer ${config.apiKey}',
          'Content-Type': 'application/json',
        },
      ),
      data: {
        'model': config.model,
        'messages': _buildMessages(config, messages),
        'temperature': config.temperature,
        'max_tokens': config.maxTokens,
        'stream': false,
      },
      cancelToken: _cancelToken,
    );

    stopwatch.stop();
    final data = response.data as Map<String, dynamic>;
    final content =
        (data['choices'] as List<dynamic>?)?.firstOrNull?['message']?['content']
            as String? ??
        '';
    final usage = data['usage'] as Map<String, dynamic>?;

    return AiResult(
      content: content,
      provider: type,
      model: config.model,
      promptTokens: usage?['prompt_tokens'] as int?,
      completionTokens: usage?['completion_tokens'] as int?,
      elapsed: stopwatch.elapsed,
    );
  }

  @override
  Stream<AiResult> chatStream(
    AiConfig config,
    List<AiMessage> messages,
  ) async* {
    _cancelToken = CancelToken();

    final response = await _dio.post<ResponseBody>(
      _resolveUrl(config),
      options: Options(
        headers: {
          'Authorization': 'Bearer ${config.apiKey}',
          'Content-Type': 'application/json',
        },
        responseType: ResponseType.stream,
      ),
      data: {
        'model': config.model,
        'messages': _buildMessages(config, messages),
        'temperature': config.temperature,
        'max_tokens': config.maxTokens,
        'stream': true,
      },
      cancelToken: _cancelToken,
    );

    final stream = response.data!.stream as Stream<List<int>>;
    var buffer = '';

    await for (final chunk in stream) {
      buffer += utf8.decode(chunk, allowMalformed: true);
      final lines = buffer.split('\n');
      buffer = lines.removeLast();

      for (final line in lines) {
        final trimmed = line.trim();
        if (trimmed.isEmpty || !trimmed.startsWith('data:')) continue;
        final jsonStr = trimmed.substring(5).trim();
        if (jsonStr.isEmpty || jsonStr == '[DONE]') continue;
        try {
          final json = jsonDecode(jsonStr) as Map<String, dynamic>;
          final delta =
              (json['choices'] as List<dynamic>?)
                      ?.firstOrNull?['delta']?['content']
                  as String? ??
              '';
          if (delta.isNotEmpty) {
            yield AiResult(content: delta, provider: type, model: config.model);
          }
        } catch (e) {
          _logger.warning('SSE解析异常: $e, data: $jsonStr');
        }
      }
    }
  }

  @override
  void cancel() {
    _cancelToken?.cancel();
  }

  List<Map<String, String>> _buildMessages(
    AiConfig config,
    List<AiMessage> messages,
  ) {
    final list = <Map<String, String>>[];
    if (config.systemPrompt != null) {
      list.add({'role': 'system', 'content': config.systemPrompt!});
    }
    list.addAll(messages.map((m) => m.toApiFormat()));
    return list;
  }
}
