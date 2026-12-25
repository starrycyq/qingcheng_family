import 'package:dio/dio.dart';
import 'package:logging/logging.dart';

final _retryLogger = Logger('RetryInterceptor');

/// 共享的重试拦截器配置
///
/// OpenAI 兼容 Provider 与 DashScope Provider 的 Dio 均挂同一套
/// 指数退避重试，避免两份实现各自漂移。
class RetryInterceptor {
  RetryInterceptor._();

  static const maxRetries = 2;
  static const retryBaseDelayMs = 500;

  /// 给 Dio 实例挂上重试拦截器
  static void add(Dio dio, String providerName) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onError: (error, handler) async {
          final retryCount =
              error.requestOptions.extra['_retryCount'] as int? ?? 0;
          if (retryCount >= maxRetries || !shouldRetry(error)) {
            return handler.next(error);
          }
          final delay = retryBaseDelayMs * (1 << retryCount);
          _retryLogger.info(
            '$providerName 请求重试 ${retryCount + 1}/$maxRetries，等待 ${delay}ms',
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

  /// 是否值得重试：仅服务端 5xx 与网络/超时类错误
  static bool shouldRetry(DioException error) {
    if (error.type == DioExceptionType.cancel) return false;
    if (error.response?.statusCode != null) {
      return error.response!.statusCode! >= 500;
    }
    return error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout;
  }
}
