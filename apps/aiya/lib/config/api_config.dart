/// AI接口配置
/// 支持：阿里(通义千问)、字节(豆包)、DeepSeek、智谱、Kimi
class ApiConfig {
  
  /// AI提供商枚举
  static const Map<String, AIProvider> providers = {
    'alibaba': AIProvider(
      id: 'alibaba',
      name: '阿里云 · 通义千问',
      apiBaseUrl: 'https://dashscope.aliyuncs.com/api/v1',
      models: ['qwen-turbo', 'qwen-plus', 'qwen-max'],
      defaultModel: 'qwen-turbo',
      keyPlaceholder: 'sk-xxxxxxxxxxxxxxxx',
      keyHelpUrl: 'https://dashscope.console.aliyun.com/',
    ),
    'bytedance': AIProvider(
      id: 'bytedance',
      name: '字节跳动 · 豆包',
      apiBaseUrl: 'https://ark.cn-beijing.volces.com/api/v3',
      models: ['doubao-pro-4k', 'doubao-pro-32k', 'doubao-pro-128k'],
      defaultModel: 'doubao-pro-4k',
      keyPlaceholder: '请输入API Key',
      keyHelpUrl: 'https://console.volcengine.com/ark',
    ),
    'deepseek': AIProvider(
      id: 'deepseek',
      name: 'DeepSeek',
      apiBaseUrl: 'https://api.deepseek.com',
      models: ['deepseek-chat', 'deepseek-coder'],
      defaultModel: 'deepseek-chat',
      keyPlaceholder: 'sk-xxxxxxxxxxxxxxxx',
      keyHelpUrl: 'https://platform.deepseek.com/',
    ),
    'zhipu': AIProvider(
      id: 'zhipu',
      name: '智谱AI · ChatGLM',
      apiBaseUrl: 'https://open.bigmodel.cn/api/paas/v4',
      models: ['glm-4', 'glm-4-flash', 'glm-3-turbo'],
      defaultModel: 'glm-4-flash',
      keyPlaceholder: 'xxxxxxxxxxxxxxxxxxxxxxxx',
      keyHelpUrl: 'https://open.bigmodel.cn/',
    ),
    'kimi': AIProvider(
      id: 'kimi',
      name: '月之暗面 · Kimi',
      apiBaseUrl: 'https://api.moonshot.cn/v1',
      models: ['moonshot-v1-8k', 'moonshot-v1-32k', 'moonshot-v1-128k'],
      defaultModel: 'moonshot-v1-8k',
      keyPlaceholder: 'sk-xxxxxxxxxxxxxxxx',
      keyHelpUrl: 'https://platform.moonshot.cn/',
    ),
  };
  
  /// 获取默认提供商列表（不含腾讯，哈哈）
  static List<AIProvider> getProviderList() {
    return providers.values.toList();
  }
  
  /// 根据ID获取提供商
  static AIProvider? getProvider(String id) {
    return providers[id];
  }
}

/// AI提供商模型
class AIProvider {
  final String id;
  final String name;
  final String apiBaseUrl;
  final List<String> models;
  final String defaultModel;
  final String keyPlaceholder;
  final String keyHelpUrl;
  
  const AIProvider({
    required this.id,
    required this.name,
    required this.apiBaseUrl,
    required this.models,
    required this.defaultModel,
    required this.keyPlaceholder,
    required this.keyHelpUrl,
  });
}
