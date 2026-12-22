/// 消息模型 - 统一定义
class Message {
  final String id;
  final String content;
  final bool isUser;
  final bool isSystem;      // 是否是系统提示
  final bool isAiyaMoment;  // 是否是AIYA时刻
  final DateTime timestamp;
  
  Message({
    String? id,
    required this.content,
    required this.isUser,
    this.isSystem = false,
    this.isAiyaMoment = false,
    DateTime? timestamp,
  })  : id = id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        timestamp = timestamp ?? DateTime.now();
        
  /// 转换为API消息格式
  Map<String, String> toApiFormat() {
    return {
      'role': isUser ? 'user' : 'assistant',
      'content': content,
    };
  }
  
  /// 复制并修改
  Message copyWith({
    String? content,
    bool? isUser,
    bool? isSystem,
    bool? isAiyaMoment,
  }) {
    return Message(
      id: id,
      content: content ?? this.content,
      isUser: isUser ?? this.isUser,
      isSystem: isSystem ?? this.isSystem,
      isAiyaMoment: isAiyaMoment ?? this.isAiyaMoment,
      timestamp: timestamp,
    );
  }
}
