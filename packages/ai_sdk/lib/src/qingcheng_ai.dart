import 'package:uuid/uuid.dart';
import 'providers/ai_provider.dart';
import 'providers/dashscope_provider.dart';
import 'providers/deepseek_provider.dart';
import 'providers/openai_provider.dart';
import 'providers/openai_compatible_provider.dart';
import 'chat/chat_manager.dart';
import 'execution/execution_loop.dart';
import 'package:storage/storage.dart';

/// 清诚AI SDK 主入口
///
/// 统一管理多AI提供商、多会话、执行闭环
class QingChengAI {
  final Map<AiProviderType, AiProvider> _providers = {};
  final ChatManager _chatManager = ChatManager();

  QingChengAI() {
    _providers[AiProviderType.dashscope] = DashScopeProvider();
    _providers[AiProviderType.deepseek] = DeepSeekProvider();
    _providers[AiProviderType.openai] = OpenAiProvider();
    _providers[AiProviderType.zhipu] = OpenAICompatibleProvider(
      AiProviderType.zhipu,
      '智谱清言',
    );
    _providers[AiProviderType.moonshot] = OpenAICompatibleProvider(
      AiProviderType.moonshot,
      '月之暗面',
    );
    _providers[AiProviderType.baichuan] = OpenAICompatibleProvider(
      AiProviderType.baichuan,
      '百川智能',
    );
    _providers[AiProviderType.xunfei] = OpenAICompatibleProvider(
      AiProviderType.xunfei,
      '讯飞星火',
    );
    _providers[AiProviderType.hunyuan] = OpenAICompatibleProvider(
      AiProviderType.hunyuan, '腾讯混元',
    );
  }

  /// 获取提供商
  AiProvider getProvider(AiProviderType type) {
    final provider = _providers[type];
    if (provider == null) throw ArgumentError('不支持的AI提供商: $type');
    return provider;
  }

  /// 注册自定义提供商
  void registerProvider(AiProviderType type, AiProvider provider) {
    _providers[type] = provider;
  }

  /// 获取会话管理器
  ChatManager get chatManager => _chatManager;

  // ==================== 便捷方法 ====================

  /// 同步对话
  Future<AiResult> chat(AiConfig config, List<AiMessage> messages) {
    return getProvider(config.provider).chat(config, messages);
  }

  /// 流式对话
  Stream<AiResult> chatStream(AiConfig config, List<AiMessage> messages) {
    return getProvider(config.provider).chatStream(config, messages);
  }

  /// 创建执行闭环
  ExecutionLoop createExecutionLoop({
    required AiConfig config,
    required Future<String?> Function(ParsedCapability capability)
    onCapabilityCall,
    int maxRounds = 5,
  }) {
    return ExecutionLoop(
      provider: getProvider(config.provider),
      config: config,
      onCapabilityCall: onCapabilityCall,
      maxRounds: maxRounds,
    );
  }

  /// 从存储层加载API Key
  Future<String?> loadApiKey(AiProviderType provider) async {
    return FamilyStorage.getSharedApiKey(provider.name);
  }

  /// 保存API Key到存储层
  Future<void> saveApiKey(AiProviderType provider, String key) async {
    await FamilyStorage.setSharedApiKey(provider.name, key);
  }

  /// 生成唯一会话ID
  String generateSessionId() {
    return const Uuid().v4();
  }
}
