import 'system_entries.dart';

/// 匹配类型
enum MatchType { exact, keyword, pinyin, fuzzy, description }

/// 匹配结果
class MatchResult {
  const MatchResult({
    required this.entry,
    required this.score,
    required this.matchType,
  });

  final SystemEntry entry;
  final double score; // 0-1
  final MatchType matchType;
}

/// 规则引擎 - 超级规则匹配系统
///
/// 核心思想：把玩机知识代码化
/// - 关键词匹配
/// - 拼音匹配（不用切输入法）
/// - 模糊匹配（容错，基于Levenshtein距离）
/// - 语音识别结果处理
class RuleEngine {
  RuleEngine._();

  /// 智能匹配入口
  ///
  /// [input] 用户输入（文字或语音识别结果）
  /// 返回匹配结果列表，按分数排序
  static List<MatchResult> match(String input) {
    final normalizedInput = _normalize(input);
    if (normalizedInput.isEmpty) return [];

    final results = <MatchResult>[];

    for (final entry in HiddenEntriesLibrary.entries) {
      final result = _matchEntry(entry, normalizedInput);
      if (result != null) results.add(result);
    }

    results.sort((a, b) => b.score.compareTo(a.score));
    return results;
  }

  /// 匹配单个入口
  static MatchResult? _matchEntry(SystemEntry entry, String input) {
    final normalizedName = _normalize(entry.name);

    // 1. 精确匹配（最高优先级）
    if (normalizedName == input) {
      return MatchResult(entry: entry, score: 1.0, matchType: MatchType.exact);
    }

    // 2. 名称包含匹配
    if (normalizedName.contains(input)) {
      final score = input.length / normalizedName.length;
      return MatchResult(
        entry: entry,
        score: 0.95 * score,
        matchType: MatchType.keyword,
      );
    }

    // 3. 关键词匹配
    for (final keyword in entry.keywords) {
      final normalizedKeyword = _normalize(keyword);
      if (normalizedKeyword == input) {
        return MatchResult(
          entry: entry,
          score: 0.9,
          matchType: MatchType.keyword,
        );
      }
      if (normalizedKeyword.contains(input) ||
          input.contains(normalizedKeyword)) {
        return MatchResult(
          entry: entry,
          score: 0.8,
          matchType: MatchType.keyword,
        );
      }
    }

    // 4. 拼音匹配
    for (final pinyin in entry.pinyinKeywords) {
      if (pinyin.contains(input) || input.contains(pinyin)) {
        return MatchResult(
          entry: entry,
          score: 0.75,
          matchType: MatchType.pinyin,
        );
      }
    }

    // 5. 描述匹配
    final normalizedDesc = _normalize(entry.description);
    if (normalizedDesc.contains(input)) {
      return MatchResult(
        entry: entry,
        score: 0.6,
        matchType: MatchType.description,
      );
    }

    // 6. 模糊匹配（Levenshtein距离）
    final fuzzyScore = _fuzzyMatch(input, normalizedName);
    if (fuzzyScore > 0.5) {
      return MatchResult(
        entry: entry,
        score: fuzzyScore * 0.5,
        matchType: MatchType.fuzzy,
      );
    }

    return null;
  }

  /// 标准化输入
  static String _normalize(String input) =>
      input.toLowerCase().replaceAll(RegExp(r'[\s\p{Punct}]'), '').trim();

  /// Levenshtein距离计算
  static int _levenshteinDistance(String s1, String s2) {
    final m = s1.length;
    final n = s2.length;
    final dp = List.generate(m + 1, (_) => List.filled(n + 1, 0));

    for (var i = 0; i <= m; i++) {
      dp[i][0] = i;
    }
    for (var j = 0; j <= n; j++) {
      dp[0][j] = j;
    }

    for (var i = 1; i <= m; i++) {
      for (var j = 1; j <= n; j++) {
        final cost = s1[i - 1] == s2[j - 1] ? 0 : 1;
        dp[i][j] = [
          dp[i - 1][j] + 1, // 删除
          dp[i][j - 1] + 1, // 插入
          dp[i - 1][j - 1] + cost, // 替换
        ].reduce((a, b) => a < b ? a : b);
      }
    }
    return dp[m][n];
  }

  /// 模糊匹配分数
  static double _fuzzyMatch(String s1, String s2) {
    if (s1.isEmpty || s2.isEmpty) return 0;
    final distance = _levenshteinDistance(s1, s2);
    final maxLength = s1.length > s2.length ? s1.length : s2.length;
    return 1 - (distance / maxLength);
  }

  /// 处理语音识别结果
  ///
  /// 语音识别可能带有额外词汇，需要提取关键信息
  /// 例如："帮我打开开发者选项" -> "开发者选项"
  static String processVoiceInput(String voiceText) {
    const stopWords = ['帮我', '打开', '进入', '我想', '我要', '请', '那个', '一下', '那个什么'];
    var result = voiceText.toLowerCase();
    for (final word in stopWords) {
      result = result.replaceAll(word, '');
    }
    return result.trim();
  }

  /// 快速搜索（用于实时搜索）
  static List<SystemEntry> quickSearch(String query, {int limit = 50}) {
    return match(query).take(limit).map((r) => r.entry).toList();
  }

  /// 获取最佳匹配
  static SystemEntry? getBestMatch(String input) {
    final results = match(input);
    return results.isNotEmpty ? results.first.entry : null;
  }

  /// 是否高置信度匹配
  static bool isHighConfidence(MatchResult result) =>
      result.score >= 0.8 && result.matchType != MatchType.fuzzy;
}
