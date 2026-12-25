import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:storage/storage.dart';
import 'package:ipc/ipc.dart';
import 'package:logging/logging.dart';
import '../services/search_service.dart';

final _logger = Logger('SearchState');

/// 搜索结果条目
class SearchResult {
  const SearchResult({
    required this.title,
    required this.snippet,
    required this.url,
    this.source = 'unknown',
  });

  final String title;
  final String snippet;
  final String url;
  final String source;

  @override
  String toString() => 'SearchResult($title, $url)';
}

/// 搜索历史条目（带时间戳，支持日期分组）
class HistoryItem {
  const HistoryItem({required this.query, required this.timestamp});

  /// 搜索词
  final String query;

  /// 毫秒级时间戳
  final int timestamp;

  DateTime get dateTime =>
      DateTime.fromMillisecondsSinceEpoch(timestamp, isUtc: false);

  Map<String, dynamic> toJson() => {'q': query, 't': timestamp};

  factory HistoryItem.fromJson(Map<String, dynamic> json) => HistoryItem(
        query: json['q'] as String? ?? '',
        timestamp: (json['t'] as num?)?.toInt() ??
            DateTime.now().millisecondsSinceEpoch,
      );

  @override
  String toString() => 'HistoryItem($query, $timestamp)';
}

/// 历史日期分组标签
enum HistoryGroup { today, yesterday, thisWeek, earlier }

extension HistoryGroupLabel on HistoryGroup {
  String get label {
    switch (this) {
      case HistoryGroup.today:
        return '今天';
      case HistoryGroup.yesterday:
        return '昨天';
      case HistoryGroup.thisWeek:
        return '本周';
      case HistoryGroup.earlier:
        return '更早';
    }
  }
}

/// 判断一条历史记录所属的日期分组
HistoryGroup _groupOf(DateTime time, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));
  final weekAgo = today.subtract(const Duration(days: 7));
  final t = DateTime(time.year, time.month, time.day);

  if (t == today || time.isAfter(today)) {
    return HistoryGroup.today;
  } else if (t == yesterday || (time.isAfter(yesterday) && time.isBefore(today))) {
    return HistoryGroup.yesterday;
  } else if (time.isAfter(weekAgo)) {
    return HistoryGroup.thisWeek;
  } else {
    return HistoryGroup.earlier;
  }
}

/// 发现卡片项（默认 + 用户自定义）
class DiscoverItem {
  const DiscoverItem({
    required this.title,
    required this.desc,
    required this.query,
    required this.iconCode,
    this.isCustom = false,
  });

  final String title;
  final String desc;
  final String query;
  final int iconCode;
  final bool isCustom;

  IconData get icon => IconData(iconCode, fontFamily: 'MaterialIcons');

  Map<String, dynamic> toJson() => {
        't': title,
        'd': desc,
        'q': query,
        'i': iconCode,
      };

  factory DiscoverItem.fromJson(Map<String, dynamic> json) => DiscoverItem(
        title: json['t'] as String? ?? '',
        desc: json['d'] as String? ?? '',
        query: json['q'] as String? ?? '',
        iconCode: (json['i'] as num?)?.toInt() ?? 0xe318, // default: search
        isCustom: true,
      );
}

/// 快搜全局状态 - 有大脑/无脑双路径
class SearchState extends ChangeNotifier {
  static SearchState? _instance;
  static SearchState get instance => _instance ??
      (throw StateError('SearchState 未初始化，请先调用 init()'));

  SearchState() {
    _instance = this;
  }

  final SearchService _searchService = SearchService();
  IpcClient? _ipcClient;

  // ========== 大脑可用性（启动时检测一次）==========

  /// 大脑是否可用
  bool _brainAvailable = false;
  bool get brainAvailable => _brainAvailable;

  // ========== 搜索结果 ==========

  List<SearchResult> _results = [];
  List<SearchResult> get results => List.unmodifiable(_results);

  /// AI总结 / 本地提炼
  String _summary = '';
  String get summary => _summary;

  /// 是否正在搜索（获取网络结果）
  bool _isSearching = false;
  bool get isSearching => _isSearching;

  /// 是否正在生成总结/提炼
  bool _isSummarizing = false;
  bool get isSummarizing => _isSummarizing;

  /// 总结来源：'ai' 或 'local'
  String _summarySource = '';
  String get summarySource => _summarySource;

  /// 搜索历史（带时间戳）
  List<HistoryItem> _history = [];
  List<HistoryItem> get history => List.unmodifiable(_history);

  /// 按日期分组的历史记录（用于历史页）
  Map<HistoryGroup, List<HistoryItem>> get groupedHistory {
    final now = DateTime.now();
    final map = <HistoryGroup, List<HistoryItem>>{};
    for (final item in _history) {
      final g = _groupOf(item.dateTime, now);
      map.putIfAbsent(g, () => []).add(item);
    }
    // 保持枚举顺序：今天 → 昨天 → 本周 → 更早
    return Map.fromEntries(
      HistoryGroup.values.where((g) => map.containsKey(g)).map((g) => MapEntry(g, map[g]!)),
    );
  }

  /// 当前查询
  String _currentQuery = '';
  String get currentQuery => _currentQuery;

  /// 错误信息
  String? _error;
  String? get error => _error;

  // ========== 自定义发现项 ==========

  /// 默认发现项
  static const _defaultDiscoverItems = [
    DiscoverItem(
      iconCode: 0xf05b, // wb_sunny_outlined
      title: '今日天气速览',
      desc: '北京多云转晴，气温 26-33 度，紫外线较强注意防晒。',
      query: '今日天气',
    ),
    DiscoverItem(
      iconCode: 0xe1b2, // article_outlined
      title: '头条要闻摘要',
      desc: 'AI 精选 3 条科技要闻，30 秒了解今日行业动态。',
      query: '今日新闻',
    ),
    DiscoverItem(
      iconCode: 0xe8b7, // show_chart_rounded
      title: 'A股盘面速读',
      desc: '三大指数集体收涨，成交额 8200 亿，北向资金净流入。',
      query: '股票行情',
    ),
  ];

  List<DiscoverItem> _customDiscoverItems = [];

  /// 全部发现项（默认 + 自定义）
  List<DiscoverItem> get allDiscoverItems => [
        ..._defaultDiscoverItems,
        ..._customDiscoverItems,
      ];

  /// 仅自定义发现项
  List<DiscoverItem> get customDiscoverItems =>
      List.unmodifiable(_customDiscoverItems);

  /// 初始化 - 检测大脑可用性 + 加载历史
  Future<void> init() async {
    _ipcClient = IpcClient(appId: 'quick_search', packageName: 'com.qingcheng.quicksearch');

    // 检测大脑是否可用（快速检测，不阻塞）
    await _detectBrain();

    // 加载历史（兼容旧格式 List<String> → List<HistoryItem>）
    final data = QingChengStorage.instance.getFamilyData<String>('search_history');
    if (data != null) {
      try {
        final decoded = jsonDecode(data);
        if (decoded is List) {
          final now = DateTime.now().millisecondsSinceEpoch;
          _history = decoded.asMap().entries.map((e) {
            // 新格式：{q, t}
            if (e.value is Map) {
              return HistoryItem.fromJson(e.value as Map<String, dynamic>);
            }
            // 旧格式：纯字符串，按位置递减补默认时间戳
            return HistoryItem(
              query: e.value.toString(),
              timestamp: now - e.key * 60000,
            );
          }).toList();
        }
      } catch (e) {
        _logger.warning('历史记录解析失败，重置: $e');
        _history = [];
      }
    }

    // 加载自定义发现项
    final discoverData = QingChengStorage.instance.getFamilyData<String>('discover_items');
    if (discoverData != null) {
      try {
        final decoded = jsonDecode(discoverData);
        if (decoded is List) {
          _customDiscoverItems = decoded
              .whereType<Map<String, dynamic>>()
              .map(DiscoverItem.fromJson)
              .toList();
        }
      } catch (e) {
        _logger.warning('发现项解析失败，重置: $e');
        _customDiscoverItems = [];
      }
    }

    notifyListeners();
  }

  /// 检测大脑是否可用
  Future<void> _detectBrain() async {
    try {
      final response = await _ipcClient!.call(
        'brain',
        'ping',
        timeout: const Duration(seconds: 2), // 快速超时
      );
      _brainAvailable = response.success;
      _logger.info('大脑检测结果: ${_brainAvailable ? "可用" : "不可用"}');
    } catch (e) {
      _brainAvailable = false;
      _logger.info('大脑检测异常，视为不可用: $e');
    }
  }

  void _save() {
    QingChengStorage.instance.setFamilyData<String>(
      'search_history',
      jsonEncode(_history.map((e) => e.toJson()).toList()),
    );
  }

  /// 执行搜索 - 核心流程
  ///
  /// 有大脑:  流式获取结果 → 同时调AI总结 → 展示AI摘要
  /// 无大脑:  流式获取结果 → 本地去重提炼 → 展示本地摘要
  Future<void> search(String query) async {
    if (query.trim().isEmpty || _isSearching) return;

    _currentQuery = query.trim();
    _isSearching = true;
    _isSummarizing = false;
    _results = [];
    _summary = '';
    _summarySource = '';
    _error = null;
    notifyListeners();

    // 添加到历史（去重 + 时间戳）
    _history.removeWhere((h) => h.query == _currentQuery);
    _history.insert(0, HistoryItem(
      query: _currentQuery,
      timestamp: DateTime.now().millisecondsSinceEpoch,
    ));
    if (_history.length > 50) _history.removeLast();

    try {
      // ====== 阶段1：流式获取搜索结果 ======
      await for (final result in _searchService.searchStream(_currentQuery)) {
        _results.add(result);
        notifyListeners();
      }

      // 搜索完成
      _isSearching = false;
      notifyListeners();

      if (_results.isEmpty) {
        _error = '未找到相关结果';
        _save();
        notifyListeners();
        return;
      }

      // ====== 阶段2：根据是否有大脑走不同路径 ======
      _isSummarizing = true;
      notifyListeners();

      try {
        if (_brainAvailable && _ipcClient != null) {
          // === 有大脑路径：AI总结 ===
          _summary = await _summarizeWithAI();
          _summarySource = 'ai';
        } else {
          // === 无大脑路径：本地去重提炼 ===
          _summary = _searchService.refineAndSummarize(_results, _currentQuery);
          _summarySource = 'local';
        }
      } catch (e) {
        _logger.warning('总结/提炼失败，降级到基础展示: $e');
        // 失败时用最基础的本地格式
        _summary = _searchService.generateLocalSummary(_results, _currentQuery);
        _summarySource = 'local';
      }

      _isSummarizing = false;
      _save();
      notifyListeners();

    } on SearchException catch (e) {
      _error = e.message;
      _isSearching = false;
      _isSummarizing = false;
      _save();
      notifyListeners();
    } catch (e) {
      _logger.severe('搜索出错', e);
      _error = '搜索出错: $e';
      _isSearching = false;
      _isSummarizing = false;
      _save();
      notifyListeners();
    }
  }

  /// AI总结 - 调用大脑
  Future<String> _summarizeWithAI() async {
    final response = await _ipcClient!.call(
      'brain',
      'ask',
      params: {
        'question': '请根据以下搜索结果，用简洁的中文总结关于"$_currentQuery"的关键信息。要求：\n'
            '1. 提取3-5个核心要点\n'
            '2. 每个要点一句话\n'
            '3. 总字数不超过200字\n\n'
            '${_results.map((r) => '- 【${r.title}】${r.snippet}').join('\n')}',
        'app_id': 'com.qingcheng.quick_search',
      },
      timeout: const Duration(seconds: 20),
    );

    if (response.success && response.data is Map) {
      final answer = response.data['answer'] as String?;
      if (answer != null && answer.isNotEmpty) {
        return answer;
      }
    }

    // AI返回空，降级到本地
    throw StateError('AI返回空结果');
  }

  /// 清空结果 - 完全重置所有状态
  void clearResults() {
    _results = [];
    _summary = '';
    _summarySource = '';
    _currentQuery = '';
    _error = null;
    _isSearching = false;
    _isSummarizing = false;
    notifyListeners();
  }

  /// 清空历史
  void clearHistory() {
    _history = [];
    _save();
    notifyListeners();
  }

  /// 删除单条历史记录
  void removeHistoryItem(int index) {
    if (index >= 0 && index < _history.length) {
      _history.removeAt(index);
      _save();
      notifyListeners();
    }
  }

  // ========== 自定义发现项管理 ==========

  /// 添加自定义发现项
  void addDiscoverItem(DiscoverItem item) {
    _customDiscoverItems.add(item);
    _saveDiscoverItems();
    notifyListeners();
  }

  /// 删除自定义发现项（按索引）
  void removeDiscoverItem(int index) {
    if (index >= 0 && index < _customDiscoverItems.length) {
      _customDiscoverItems.removeAt(index);
      _saveDiscoverItems();
      notifyListeners();
    }
  }

  void _saveDiscoverItems() {
    QingChengStorage.instance.setFamilyData<String>(
      'discover_items',
      jsonEncode(_customDiscoverItems.map((e) => e.toJson()).toList()),
    );
  }

  /// AI对话 - 向大脑发送问题（带上下文）
  ///
  /// 用于AI对话页面的追问功能，携带对话上下文让大脑理解连续提问
  Future<String> askAI({required String question, required String context}) async {
    if (!_brainAvailable || _ipcClient == null) {
      throw StateError('大脑不可用');
    }

    final response = await _ipcClient!.call(
      'brain',
      'ask',
      params: {
        'question': '$context\n\n用户最新问题：$question',
        'app_id': 'com.qingcheng.quick_search',
      },
      timeout: const Duration(seconds: 30),
    );

    if (response.success && response.data is Map) {
      final answer = response.data['answer'] as String?;
      if (answer != null && answer.isNotEmpty) {
        return answer;
      }
    }

    throw StateError('AI返回空结果');
  }
}
