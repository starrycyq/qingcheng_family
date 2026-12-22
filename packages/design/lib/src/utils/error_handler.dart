import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:design/design.dart';

/// 统一错误处理工具类
/// 提供标准化的错误处理、用户提示和日志记录
class ErrorHandler {
  ErrorHandler._();

  /// 显示错误信息给用户
  static void showError(
    BuildContext context, {
    required String title,
    required String message,
    VoidCallback? onRetry,
    VoidCallback? onDismiss,
  }) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.error_outline, color: QColors.error, size: 24),
            const SizedBox(width: QSpacing.sm),
            Text(
              title,
              style: QTextStyles.titleLarge.copyWith(color: QColors.error),
            ),
          ],
        ),
        content: Text(message, style: QTextStyles.bodyLarge),
        actions: [
          if (onRetry != null)
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                onRetry();
              },
              child: const Text('重试'),
            ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              onDismiss?.call();
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  /// 显示加载中状态
  static void showLoading(BuildContext context, {String message = '加载中...'}) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        child: Padding(
          padding: const EdgeInsets.all(QSpacing.lg),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(QColors.flameOrange),
              ),
              const SizedBox(width: QSpacing.md),
              Text(message, style: QTextStyles.bodyLarge),
            ],
          ),
        ),
      ),
    );
  }

  /// 隐藏加载状态
  static void hideLoading(BuildContext context) {
    Navigator.of(context).pop();
  }

  /// 显示成功信息
  static void showSuccess(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 2),
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: QColors.success),
            const SizedBox(width: QSpacing.sm),
            Text(
              message,
              style: QTextStyles.bodyLarge.copyWith(color: QColors.pureWhite),
            ),
          ],
        ),
        backgroundColor: QColors.deepForest,
        duration: duration,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// 显示警告信息
  static void showWarning(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.warning, color: QColors.warning),
            const SizedBox(width: QSpacing.sm),
            Text(
              message,
              style: QTextStyles.bodyLarge.copyWith(color: QColors.pureWhite),
            ),
          ],
        ),
        backgroundColor: QColors.warmBronze,
        duration: duration,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// 处理网络错误
  static void handleNetworkError(
    BuildContext context,
    dynamic error, {
    VoidCallback? onRetry,
  }) {
    final message = _getNetworkErrorMessage(error);

    showError(context, title: '网络错误', message: message, onRetry: onRetry);
  }

  /// 处理数据库错误
  static void handleDatabaseError(
    BuildContext context,
    dynamic error, {
    VoidCallback? onRetry,
  }) {
    final message = _getDatabaseErrorMessage(error);

    showError(context, title: '数据错误', message: message, onRetry: onRetry);
  }

  /// 处理AI服务错误
  static void handleAiServiceError(
    BuildContext context,
    dynamic error, {
    VoidCallback? onRetry,
  }) {
    final message = _getAiServiceErrorMessage(error);

    showError(context, title: 'AI服务错误', message: message, onRetry: onRetry);
  }

  /// 获取网络错误信息
  static String _getNetworkErrorMessage(dynamic error) {
    if (error is SocketException) {
      return '网络连接失败，请检查网络设置';
    } else if (error is TimeoutException) {
      return '请求超时，请稍后重试';
    } else if (error is HttpException) {
      return 'HTTP错误：${error.message}';
    } else {
      return '网络错误：${error.toString()}';
    }
  }

  /// 获取数据库错误信息
  static String _getDatabaseErrorMessage(dynamic error) {
    if (error is Exception) {
      return '数据错误：${error.toString()}';
    } else {
      return '未知数据错误';
    }
  }

  /// 获取AI服务错误信息
  static String _getAiServiceErrorMessage(dynamic error) {
    if (error is ApiException) {
      return 'AI服务调用失败：${error.message}';
    } else if (error is Exception) {
      return 'AI服务错误：${error.toString()}';
    } else {
      return 'AI服务暂时不可用';
    }
  }

  /// 记录错误日志
  static void logError(
    String message, {
    dynamic error,
    StackTrace? stackTrace,
  }) {
    // 这里可以集成日志系统
    print('ERROR: $message');
    if (error != null) {
      print('Error details: $error');
    }
    if (stackTrace != null) {
      print('Stack trace: $stackTrace');
    }
  }

  /// 记录性能日志
  static void logPerformance(String operation, Duration duration) {
    print('PERFORMANCE: $operation took ${duration.inMilliseconds}ms');
  }
}

/// 自定义异常类
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => 'ApiException: $message';
}
