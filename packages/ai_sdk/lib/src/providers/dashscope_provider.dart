import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:logging/logging.dart';
import 'ai_provider.dart';
import '../streaming/sse_client.dart';

final _logger = Logger('DashScopeProvider');

/// 通义千问 (DashScope) 提供商
class DashScopeProvider implements AiProvider {
  DashScopeProvider() {
    _dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 120),
      ),
    );
    _addRetryInterceptor(_dio);
  }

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
            'DashScope 请求重试 ${retryCount + 1}/$_maxRetries，等待 ${delay}ms',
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
    if (error.response?.statusCode != null) {
      return error.response!.statusCode! >= 500;
    }
    return error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout;
  }

  static const _baseUrl =
      'https://dashscope.aliyuncs.com/api/v1/services/aigc/text-generation/generation';

  @override
  AiProviderType get type => AiProviderType.dashscope;

  @override
  String get name => '通义千问';

  @override
  Future<AiResult> chat(AiConfig config, List<AiMessage> messages) async {
    _cancelToken = CancelToken();
    final stopwatch = Stopwatch()..start();

    final response = await _dio.post<Map<String, dynamic>>(
      _baseUrl,
      options: Options(
        headers: {
          'Authorization': 'Bearer ${config.apiKey}',
          'Content-Type': 'application/json',
        },
      ),
      data: {
        'model': config.model,
        'input': {'messages': _buildMessages(config, messages)},
        'parameters': {
          'temperature': config.temperature,
          'max_tokens': config.maxTokens,
          'result_format': 'message',
          'incremental_output': false,
        },
      },
      cancelToken: _cancelToken,
    );

    stopwatch.stop();
    final data = response.data as Map<String, dynamic>;
    final output = data['output'] as Map<String, dynamic>?;
    final content =
        (output?['choices'] as List<dynamic>?)
                ?.firstOrNull?['message']?['content']
            as String? ??
        '';
    final usage = data['usage'] as Map<String, dynamic>?;

    return AiResult(
      content: content,
      provider: type,
      model: config.model,
      promptTokens: usage?['input_tokens'] as int?,
      completionTokens: usage?['output_tokens'] as int?,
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
      _baseUrl,
      options: Options(
        headers: {
          'Authorization': 'Bearer ${config.apiKey}',
          'Content-Type': 'application/json',
          'X-DashScope-SSE': 'enable',
        },
        responseType: ResponseType.stream,
      ),
      data: {
        'model': config.model,
        'input': {'messages': _buildMessages(config, messages)},
        'parameters': {
          'temperature': config.temperature,
          'max_tokens': config.maxTokens,
          'result_format': 'message',
          'incremental_output': true,
        },
      },
      cancelToken: _cancelToken,
    );

    final stream = response.data!.stream as Stream<List<int>>;
    var buffer = '';

    await for (final chunk in stream) {
      buffer += utf8.decode(chunk, allowMalformed: true);
      final lines = buffer.split('\n');
      buffer = lines.removeLast();

      for (final entry in SseClient.parseSseLines(lines.join('\n'))) {
        if (entry.key != 'data') continue;
        final jsonStr = entry.value;
        if (jsonStr.isEmpty || jsonStr == '[DONE]') continue;
        try {
          final json = jsonDecode(jsonStr) as Map<String, dynamic>;
          final output = json['output'] as Map<String, dynamic>?;
          final content =
              (output?['choices'] as List<dynamic>?)
                      ?.firstOrNull?['message']?['content']
                  as String? ??
              '';
          if (content.isNotEmpty) {
            yield AiResult(
              content: content,
              provider: type,
              model: config.model,
            );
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
