import 'package:storage/storage.dart';
import 'ai/ai_service.dart';

/// 服务定位器 - 简洁的依赖注入
class ServiceLocator {
  static final ServiceLocator _instance = ServiceLocator._internal();
  factory ServiceLocator() => _instance;
  ServiceLocator._internal();

  final AIService aiService = AIService();

  /// 初始化 AI 服务配置
  Future<void> init() async {
    final storage = QingChengStorage.instance;
    final providerId = storage.getConfig('provider_id');
    final apiKey = storage.getConfig('api_key');

    if (providerId != null && apiKey != null) {
      aiService.setProvider(providerId, apiKey);
    }
  }
}
