import '../providers/ai_provider.dart';

/// 会话管理
class ChatSession {
  final String id;
  final String title;
  final List<AiMessage> messages;
  final AiConfig config;
  final DateTime createdAt;
  DateTime updatedAt;

  ChatSession({
    required this.id,
    required this.title,
    required this.messages,
    required this.config,
    required this.createdAt,
    required this.updatedAt,
  });

  void addMessage(AiMessage message) {
    messages.add(message);
    updatedAt = DateTime.now();
  }

  void updateLastMessage(String content) {
    if (messages.isNotEmpty) {
      messages.last = messages.last.copyWith(content: content);
      updatedAt = DateTime.now();
    }
  }
}

/// 多会话管理器
class ChatManager {
  final Map<String, ChatSession> _sessions = {};
  String? _activeSessionId;

  /// 创建新会话
  ChatSession createSession({
    required String id,
    required AiConfig config,
    String title = '新对话',
    String? systemPrompt,
  }) {
    final messages = <AiMessage>[];
    if (systemPrompt != null) {
      messages.add(AiMessage(
        role: AiRole.system,
        content: systemPrompt,
        timestamp: DateTime.now(),
      ));
    }

    final session = ChatSession(
      id: id,
      title: title,
      messages: messages,
      config: systemPrompt != null
          ? AiConfig(
              provider: config.provider,
              apiKey: config.apiKey,
              model: config.model,
              baseUrl: config.baseUrl,
              temperature: config.temperature,
              maxTokens: config.maxTokens,
              systemPrompt: systemPrompt,
            )
          : config,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    _sessions[id] = session;
    _activeSessionId = id;
    return session;
  }

  /// 获取当前活跃会话
  ChatSession? get activeSession =>
      _activeSessionId != null ? _sessions[_activeSessionId] : null;

  /// 设置活跃会话
  void setActiveSession(String id) {
    if (_sessions.containsKey(id)) {
      _activeSessionId = id;
    }
  }

  /// 获取所有会话
  List<ChatSession> get sessions => _sessions.values.toList()
    ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  /// 获取指定会话
  ChatSession? getSession(String id) => _sessions[id];

  /// 删除会话
  void deleteSession(String id) {
    _sessions.remove(id);
    if (_activeSessionId == id) {
      _activeSessionId = _sessions.isNotEmpty ? _sessions.keys.first : null;
    }
  }

  /// 清空所有会话
  void clearAll() {
    _sessions.clear();
    _activeSessionId = null;
  }
}
