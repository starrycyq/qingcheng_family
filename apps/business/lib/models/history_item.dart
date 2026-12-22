/// 历史记录数据模型
class HistoryItem {
  final String id;
  final String topic; // 用户输入的主题
  final String modeId; // 使用的大师模式 ID
  final String modeName; // 大师模式名称
  final String output; // 生成的内容
  final DateTime createdAt; // 创建时间
  final int wordCount; // 字数

  const HistoryItem({
    required this.id,
    required this.topic,
    required this.modeId,
    required this.modeName,
    required this.output,
    required this.createdAt,
    required this.wordCount,
  });

  /// 从 JSON 创建
  factory HistoryItem.fromJson(Map<String, dynamic> json) {
    return HistoryItem(
      id: json['id'] as String,
      topic: json['topic'] as String,
      modeId: json['modeId'] as String,
      modeName: json['modeName'] as String,
      output: json['output'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      wordCount: json['wordCount'] as int,
    );
  }

  /// 转为 JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'topic': topic,
      'modeId': modeId,
      'modeName': modeName,
      'output': output,
      'createdAt': createdAt.toIso8601String(),
      'wordCount': wordCount,
    };
  }

  /// 创建副本
  HistoryItem copyWith({
    String? id,
    String? topic,
    String? modeId,
    String? modeName,
    String? output,
    DateTime? createdAt,
    int? wordCount,
  }) {
    return HistoryItem(
      id: id ?? this.id,
      topic: topic ?? this.topic,
      modeId: modeId ?? this.modeId,
      modeName: modeName ?? this.modeName,
      output: output ?? this.output,
      createdAt: createdAt ?? this.createdAt,
      wordCount: wordCount ?? this.wordCount,
    );
  }

  /// 获取格式化日期
  String get formattedDate {
    final now = DateTime.now();
    final diff = now.difference(createdAt);

    if (diff.inMinutes < 1) {
      return '刚刚';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes}分钟前';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}小时前';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}天前';
    } else {
      return '${createdAt.month}-${createdAt.day}';
    }
  }

  /// 获取简短预览
  String get preview {
    if (output.length < 50) return output;
    return '${output.substring(0, 50)}...';
  }
}

/// 历史记录的键
const String historyStorageKey = 'boastx_history_items';
