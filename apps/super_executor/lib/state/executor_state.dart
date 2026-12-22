import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:storage/storage.dart';
import '../engine/executor_engine.dart';

// ============================================================
// 动作类型（对齐原版 Android 12 种）
// ============================================================
enum ActionType {
  tap('点击', Icons.touch_app, '点击指定坐标'),
  swipe('滑动', Icons.swipe, '从起点滑到终点'),
  input('输入', Icons.keyboard, '输入文字'),
  delay('延迟', Icons.timer, '等待指定时间'),
  back('返回', Icons.arrow_back, '按返回键'),
  home('主页', Icons.home, '按主页键'),
  openApp('打开应用', Icons.open_in_new, '启动指定应用'),
  showKeyboard('弹出键盘', Icons.keyboard_alt, '强制弹出键盘'),
  readScreen('读取屏幕', Icons.remove_red_eye, '读取并播报屏幕内容'),
  speak('语音播报', Icons.record_voice_over, 'TTS语音播报'),
  loopStart('循环开始', Icons.loop, '标记循环开始'),
  loopEnd('循环结束', Icons.loop_outlined, '标记循环结束');

  final String label;
  final IconData icon;
  final String description;
  const ActionType(this.label, this.icon, this.description);
}

// ============================================================
// 单个动作
// ============================================================
class ScriptAction {
  final String id;
  final ActionType type;
  final Map<String, dynamic> params;

  const ScriptAction({
    required this.id,
    required this.type,
    this.params = const {},
  });

  // 默认参数
  static Map<String, dynamic> defaultParams(ActionType type) {
    switch (type) {
      case ActionType.tap:
        return {'x': 540, 'y': 1200};
      case ActionType.swipe:
        return {'x1': 540, 'y1': 1500, 'x2': 540, 'y2': 500, 'duration': 300};
      case ActionType.input:
        return {'text': ''};
      case ActionType.delay:
        return {'seconds': 1.0};
      case ActionType.loopStart:
        return {'count': 3};
      case ActionType.speak:
        return {'text': '你好'};
      case ActionType.openApp:
        return {'packageName': '', 'appName': ''};
      default:
        return {};
    }
  }

  ScriptAction copyWith({ActionType? type, Map<String, dynamic>? params}) =>
      ScriptAction(
        id: id,
        type: type ?? this.type,
        params: params ?? this.params,
      );

  factory ScriptAction.fromJson(Map<String, dynamic> json) => ScriptAction(
    id: json['id'] as String,
    type: ActionType.values.byName(json['type'] as String),
    params: Map<String, dynamic>.from(json['params'] as Map? ?? {}),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'params': params,
  };

  /// 显示文本（用于列表展示）
  String get displayText {
    switch (type) {
      case ActionType.tap:
        final x = (params['x'] as num?)?.toInt() ?? 0;
        final y = (params['y'] as num?)?.toInt() ?? 0;
        return '点击 ($x, $y)';
      case ActionType.swipe:
        final x1 = (params['x1'] as num?)?.toInt() ?? 0;
        final y1 = (params['y1'] as num?)?.toInt() ?? 0;
        final x2 = (params['x2'] as num?)?.toInt() ?? 0;
        final y2 = (params['y2'] as num?)?.toInt() ?? 0;
        return '滑动 ($x1,$y1) → ($x2,$y2)';
      case ActionType.input:
        final text = params['text'] as String? ?? '';
        final display = text.length > 15 ? '${text.substring(0, 15)}...' : text;
        return '输入 "$display"';
      case ActionType.delay:
        final seconds = (params['seconds'] as num?)?.toDouble() ?? 1.0;
        return '等待 ${seconds}秒';
      case ActionType.back:
        return '返回键';
      case ActionType.home:
        return '主页键';
      case ActionType.openApp:
        return '打开 ${params['appName'] ?? params['packageName'] ?? '未知应用'}';
      case ActionType.showKeyboard:
        return '弹出键盘';
      case ActionType.readScreen:
        return '读取屏幕内容';
      case ActionType.speak:
        final text = params['text'] as String? ?? '';
        final display = text.length > 15 ? '${text.substring(0, 15)}...' : text;
        return '播报 "$display"';
      case ActionType.loopStart:
        final count = (params['count'] as num?)?.toInt() ?? 1;
        return '循环 $count 次 [';
      case ActionType.loopEnd:
        return '] 循环结束';
    }
  }
}

// ============================================================
// 脚本状态
// ============================================================
enum ScriptStatus { idle, running, paused, error, completed }

// ============================================================
// 脚本分类（对齐原版）
// ============================================================
enum ScriptCategory {
  visual('视障辅助', Icons.visibility_off),
  hearing('听障辅助', Icons.hearing_disabled),
  mobility('行动辅助', Icons.accessible),
  elderly('老人模式', Icons.elderly),
  daily('日常实用', Icons.phone_android),
  education('入门教学', Icons.school),
  custom('自定义', Icons.auto_fix_high);

  final String label;
  final IconData icon;
  const ScriptCategory(this.label, this.icon);
}

// ============================================================
// 脚本模型（对齐原版 Android）
// ============================================================
class Script {
  final String id;
  final String name;
  final String description;
  final ScriptCategory category;
  final List<ScriptAction> actions;
  final int loopCount;
  final bool screenOn;
  final String voiceTrigger;
  final ScriptStatus status;
  final DateTime? lastRun;
  final int runCount;
  final String? scheduled;
  final bool isTemplate;

  const Script({
    required this.id,
    required this.name,
    this.description = '',
    this.category = ScriptCategory.custom,
    this.actions = const [],
    this.loopCount = 1,
    this.screenOn = true,
    this.voiceTrigger = '',
    this.status = ScriptStatus.idle,
    this.lastRun,
    this.runCount = 0,
    this.scheduled,
    this.isTemplate = false,
  });

  int get actionCount => actions
      .where(
        (a) => a.type != ActionType.loopStart && a.type != ActionType.loopEnd,
      )
      .length;

  int get totalActionCount => actionCount * loopCount;

  Script copyWith({
    String? name,
    String? description,
    ScriptCategory? category,
    List<ScriptAction>? actions,
    int? loopCount,
    bool? screenOn,
    String? voiceTrigger,
    ScriptStatus? status,
    DateTime? lastRun,
    int? runCount,
    String? scheduled,
  }) => Script(
    id: id,
    name: name ?? this.name,
    description: description ?? this.description,
    category: category ?? this.category,
    actions: actions ?? this.actions,
    loopCount: loopCount ?? this.loopCount,
    screenOn: screenOn ?? this.screenOn,
    voiceTrigger: voiceTrigger ?? this.voiceTrigger,
    status: status ?? this.status,
    lastRun: lastRun ?? this.lastRun,
    runCount: runCount ?? this.runCount,
    scheduled: scheduled ?? this.scheduled,
    isTemplate: isTemplate,
  );

  factory Script.fromJson(Map<String, dynamic> json) => Script(
    id: json['id'] as String,
    name: json['name'] as String,
    description: json['description'] as String? ?? '',
    category: ScriptCategory.values.byName(json['category'] as String),
    actions:
        (json['actions'] as List<dynamic>?)
            ?.map((e) => ScriptAction.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [],
    loopCount: json['loopCount'] as int? ?? 1,
    screenOn: json['screenOn'] as bool? ?? true,
    voiceTrigger: json['voiceTrigger'] as String? ?? '',
    status: ScriptStatus.values.byName(json['status'] as String),
    lastRun: json['lastRun'] != null
        ? DateTime.parse(json['lastRun'] as String)
        : null,
    runCount: json['runCount'] as int? ?? 0,
    scheduled: json['scheduled'] as String?,
    isTemplate: json['isTemplate'] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'category': category.name,
    'actions': actions.map((a) => a.toJson()).toList(),
    'loopCount': loopCount,
    'screenOn': screenOn,
    'voiceTrigger': voiceTrigger,
    'status': status.name,
    'lastRun': lastRun?.toIso8601String(),
    'runCount': runCount,
    'scheduled': scheduled,
    'isTemplate': isTemplate,
  };
}

// ============================================================
// 执行日志
// ============================================================
class ExecutionLog {
  final String id;
  final String scriptName;
  final DateTime timestamp;
  final String level; // info, success, error, warning
  final String message;

  const ExecutionLog({
    required this.id,
    required this.scriptName,
    required this.timestamp,
    required this.level,
    required this.message,
  });
}

// ============================================================
// 模板库（对齐原版 Android 9 个模板）
// ============================================================
class TemplateLibrary {
  static List<Script> get allTemplates => [
    // ===== 视障辅助 (5) =====
    Script(
      id: 'tpl_visual_call',
      name: '一键拨号',
      description: '快速拨打家人电话，语音播报确认',
      category: ScriptCategory.visual,
      isTemplate: true,
      actions: [
        ScriptAction(id: '1', type: ActionType.openApp, params: {'packageName': '', 'appName': '电话'}),
        ScriptAction(id: '2', type: ActionType.delay, params: {'seconds': 1.0}),
        ScriptAction(id: '3', type: ActionType.tap, params: {'x': 540, 'y': 800}),
        ScriptAction(id: '4', type: ActionType.speak, params: {'text': '正在拨打联系人'}),
      ],
    ),
    Script(
      id: 'tpl_visual_emergency',
      name: '紧急求助',
      description: '一键发送位置并拨打紧急联系人',
      category: ScriptCategory.visual,
      isTemplate: true,
      actions: [
        ScriptAction(id: '1', type: ActionType.openApp, params: {'packageName': '', 'appName': '短信'}),
        ScriptAction(id: '2', type: ActionType.delay, params: {'seconds': 1.0}),
        ScriptAction(id: '3', type: ActionType.speak, params: {'text': '正在发送求助信息'}),
      ],
    ),
    Script(
      id: 'tpl_visual_read',
      name: '读屏助手',
      description: '点击屏幕任意位置，语音播报该区域内容',
      category: ScriptCategory.visual,
      isTemplate: true,
      actions: [
        ScriptAction(id: '1', type: ActionType.readScreen),
        ScriptAction(id: '2', type: ActionType.delay, params: {'seconds': 2.0}),
      ],
    ),
    Script(
      id: 'tpl_visual_clock',
      name: '语音报时',
      description: '语音播报当前时间，方便视障用户了解时间',
      category: ScriptCategory.visual,
      isTemplate: true,
      actions: [
        ScriptAction(id: '1', type: ActionType.speak, params: {'text': '现在请查看时间'}),
        ScriptAction(id: '2', type: ActionType.delay, params: {'seconds': 1.0}),
        ScriptAction(id: '3', type: ActionType.readScreen),
      ],
    ),
    Script(
      id: 'tpl_visual_answer',
      name: '来电自动接听',
      description: '检测到来电后自动滑动接听，语音播报确认',
      category: ScriptCategory.visual,
      isTemplate: true,
      actions: [
        ScriptAction(id: '1', type: ActionType.readScreen),
        ScriptAction(id: '2', type: ActionType.delay, params: {'seconds': 1.0}),
        ScriptAction(id: '3', type: ActionType.swipe, params: {'x1': 540, 'y1': 1500, 'x2': 540, 'y2': 800, 'duration': 300}),
        ScriptAction(id: '4', type: ActionType.speak, params: {'text': '已接听来电'}),
      ],
    ),
    // ===== 听障辅助 (3) =====
    Script(
      id: 'tpl_hearing_wake',
      name: '定时亮屏',
      description: '定时唤醒屏幕，方便查看通知消息',
      category: ScriptCategory.hearing,
      isTemplate: true,
      loopCount: 5,
      actions: [
        ScriptAction(id: '1', type: ActionType.home),
        ScriptAction(id: '2', type: ActionType.delay, params: {'seconds': 3.0}),
        ScriptAction(id: '3', type: ActionType.back),
      ],
    ),
    Script(
      id: 'tpl_hearing_msg',
      name: '消息速读',
      description: '打开短信应用，读取未读消息内容',
      category: ScriptCategory.hearing,
      isTemplate: true,
      actions: [
        ScriptAction(id: '1', type: ActionType.openApp, params: {'packageName': '', 'appName': '短信'}),
        ScriptAction(id: '2', type: ActionType.delay, params: {'seconds': 2.0}),
        ScriptAction(id: '3', type: ActionType.readScreen),
      ],
    ),
    Script(
      id: 'tpl_hearing_type',
      name: '打字交流板',
      description: '打开备忘录，输入预设文字方便面对面交流',
      category: ScriptCategory.hearing,
      isTemplate: true,
      actions: [
        ScriptAction(id: '1', type: ActionType.openApp, params: {'packageName': '', 'appName': '备忘录'}),
        ScriptAction(id: '2', type: ActionType.delay, params: {'seconds': 1.5}),
        ScriptAction(id: '3', type: ActionType.showKeyboard),
        ScriptAction(id: '4', type: ActionType.input, params: {'text': '你好，我听不见，请看屏幕与我交流'}),
      ],
    ),
    // ===== 行动辅助 (3) =====
    Script(
      id: 'tpl_mobility_read',
      name: '自动翻页阅读',
      description: '自动定时上滑，解放双手阅读电子书',
      category: ScriptCategory.mobility,
      isTemplate: true,
      loopCount: 20,
      actions: [
        ScriptAction(id: '1', type: ActionType.delay, params: {'seconds': 8.0}),
        ScriptAction(id: '2', type: ActionType.swipe, params: {'x1': 540, 'y1': 1500, 'x2': 540, 'y2': 500, 'duration': 400}),
      ],
    ),
    Script(
      id: 'tpl_mobility_home',
      name: '一键返回桌面',
      description: '快速返回手机桌面，语音确认',
      category: ScriptCategory.mobility,
      isTemplate: true,
      actions: [
        ScriptAction(id: '1', type: ActionType.home),
        ScriptAction(id: '2', type: ActionType.delay, params: {'seconds': 0.5}),
        ScriptAction(id: '3', type: ActionType.speak, params: {'text': '已返回桌面'}),
      ],
    ),
    Script(
      id: 'tpl_mobility_like',
      name: '自动点赞',
      description: '自动点击屏幕并滑动，适合社交媒体浏览点赞',
      category: ScriptCategory.mobility,
      isTemplate: true,
      loopCount: 30,
      actions: [
        ScriptAction(id: '1', type: ActionType.tap, params: {'x': 540, 'y': 1200}),
        ScriptAction(id: '2', type: ActionType.delay, params: {'seconds': 1.5}),
        ScriptAction(id: '3', type: ActionType.swipe, params: {'x1': 540, 'y1': 1500, 'x2': 540, 'y2': 500, 'duration': 300}),
      ],
    ),
    // ===== 老人模式 (4) =====
    Script(
      id: 'tpl_elderly_medicine',
      name: '吃药提醒',
      description: '定时语音提醒吃药，需手动确认',
      category: ScriptCategory.elderly,
      isTemplate: true,
      actions: [
        ScriptAction(id: '1', type: ActionType.speak, params: {'text': '该吃降压药了，请记得按时服药'}),
        ScriptAction(id: '2', type: ActionType.delay, params: {'seconds': 3.0}),
      ],
    ),
    Script(
      id: 'tpl_elderly_family',
      name: '一键联系子女',
      description: '超大按钮，一键拨打子女电话',
      category: ScriptCategory.elderly,
      isTemplate: true,
      actions: [
        ScriptAction(id: '1', type: ActionType.openApp, params: {'packageName': '', 'appName': '电话'}),
        ScriptAction(id: '2', type: ActionType.delay, params: {'seconds': 0.5}),
        ScriptAction(id: '3', type: ActionType.tap, params: {'x': 540, 'y': 600}),
      ],
    ),
    Script(
      id: 'tpl_elderly_weather',
      name: '天气播报',
      description: '打开天气应用，语音播报今日天气情况',
      category: ScriptCategory.elderly,
      isTemplate: true,
      actions: [
        ScriptAction(id: '1', type: ActionType.openApp, params: {'packageName': '', 'appName': '天气'}),
        ScriptAction(id: '2', type: ActionType.delay, params: {'seconds': 2.0}),
        ScriptAction(id: '3', type: ActionType.readScreen),
      ],
    ),
    Script(
      id: 'tpl_elderly_bp',
      name: '血压记录提醒',
      description: '提醒测量血压并打开备忘录记录',
      category: ScriptCategory.elderly,
      isTemplate: true,
      actions: [
        ScriptAction(id: '1', type: ActionType.speak, params: {'text': '请测量血压并记录数据'}),
        ScriptAction(id: '2', type: ActionType.delay, params: {'seconds': 5.0}),
        ScriptAction(id: '3', type: ActionType.openApp, params: {'packageName': '', 'appName': '备忘录'}),
      ],
    ),
    // ===== 日常实用 (5) =====
    Script(
      id: 'tpl_daily_video',
      name: '刷短视频',
      description: '自动滑动浏览短视频',
      category: ScriptCategory.daily,
      isTemplate: true,
      loopCount: 10,
      actions: [
        ScriptAction(id: '1', type: ActionType.delay, params: {'seconds': 5.0}),
        ScriptAction(id: '2', type: ActionType.swipe, params: {'x1': 540, 'y1': 1500, 'x2': 540, 'y2': 500, 'duration': 300}),
      ],
    ),
    Script(
      id: 'tpl_daily_flashlight',
      name: '手电筒开关',
      description: '下拉状态栏点击手电筒快捷开关',
      category: ScriptCategory.daily,
      isTemplate: true,
      actions: [
        ScriptAction(id: '1', type: ActionType.swipe, params: {'x1': 540, 'y1': 2000, 'x2': 540, 'y2': 100, 'duration': 200}),
        ScriptAction(id: '2', type: ActionType.tap, params: {'x': 900, 'y': 400}),
      ],
    ),
    Script(
      id: 'tpl_daily_energy',
      name: '自动收能量',
      description: '打开支付宝定时点击收取蚂蚁森林能量',
      category: ScriptCategory.daily,
      isTemplate: true,
      loopCount: 10,
      actions: [
        ScriptAction(id: '1', type: ActionType.openApp, params: {'packageName': '', 'appName': '支付宝'}),
        ScriptAction(id: '2', type: ActionType.delay, params: {'seconds': 3.0}),
        ScriptAction(id: '3', type: ActionType.tap, params: {'x': 540, 'y': 1000}),
        ScriptAction(id: '4', type: ActionType.delay, params: {'seconds': 1.5}),
      ],
    ),
    Script(
      id: 'tpl_daily_clockin',
      name: '定时打卡',
      description: '打开考勤应用自动点击打卡按钮',
      category: ScriptCategory.daily,
      isTemplate: true,
      actions: [
        ScriptAction(id: '1', type: ActionType.openApp, params: {'packageName': '', 'appName': '考勤'}),
        ScriptAction(id: '2', type: ActionType.delay, params: {'seconds': 2.0}),
        ScriptAction(id: '3', type: ActionType.tap, params: {'x': 540, 'y': 1200}),
        ScriptAction(id: '4', type: ActionType.speak, params: {'text': '打卡完成'}),
      ],
    ),
    Script(
      id: 'tpl_daily_screenshot',
      name: '快速截图',
      description: '模拟按键组合快速截图并语音确认',
      category: ScriptCategory.daily,
      isTemplate: true,
      actions: [
        ScriptAction(id: '1', type: ActionType.home),
        ScriptAction(id: '2', type: ActionType.delay, params: {'seconds': 0.3}),
        ScriptAction(id: '3', type: ActionType.back),
        ScriptAction(id: '4', type: ActionType.speak, params: {'text': '已截图'}),
      ],
    ),
    // ===== 入门教学 (4) =====
    Script(
      id: 'tpl_edu_first',
      name: '第一个点击脚本',
      description: '学习如何创建自动点击脚本',
      category: ScriptCategory.education,
      isTemplate: true,
      actions: [
        ScriptAction(id: '1', type: ActionType.tap, params: {'x': 540, 'y': 1200}),
        ScriptAction(id: '2', type: ActionType.delay, params: {'seconds': 1.0}),
        ScriptAction(id: '3', type: ActionType.speak, params: {'text': '点击完成'}),
      ],
    ),
    Script(
      id: 'tpl_edu_loop',
      name: '学习循环执行',
      description: '学习如何让脚本重复执行',
      category: ScriptCategory.education,
      isTemplate: true,
      loopCount: 5,
      actions: [
        ScriptAction(id: '1', type: ActionType.tap, params: {'x': 540, 'y': 1200}),
        ScriptAction(id: '2', type: ActionType.delay, params: {'seconds': 2.0}),
      ],
    ),
    Script(
      id: 'tpl_edu_swipe',
      name: '学习滑动操作',
      description: '学习如何创建滑动动作并配合语音反馈',
      category: ScriptCategory.education,
      isTemplate: true,
      actions: [
        ScriptAction(id: '1', type: ActionType.swipe, params: {'x1': 540, 'y1': 1500, 'x2': 540, 'y2': 500, 'duration': 500}),
        ScriptAction(id: '2', type: ActionType.delay, params: {'seconds': 1.0}),
        ScriptAction(id: '3', type: ActionType.speak, params: {'text': '滑动操作演示完成'}),
      ],
    ),
    Script(
      id: 'tpl_edu_speak',
      name: '学习语音播报',
      description: '学习如何使用语音播报功能进行提醒',
      category: ScriptCategory.education,
      isTemplate: true,
      actions: [
        ScriptAction(id: '1', type: ActionType.speak, params: {'text': '你好，这是语音播报测试'}),
        ScriptAction(id: '2', type: ActionType.delay, params: {'seconds': 2.0}),
        ScriptAction(id: '3', type: ActionType.speak, params: {'text': '语音播报可以用于提醒和通知'}),
      ],
    ),
  ];

  static List<Script> getByCategory(ScriptCategory category) =>
      allTemplates.where((t) => t.category == category).toList();
}

// ============================================================
// 超级执行器状态管理
// ============================================================
class ExecutorState extends ChangeNotifier {
  final ExecutorEngine _engine = ExecutorEngine();

  List<Script> _scripts = [];
  List<Script> get scripts => List.unmodifiable(_scripts);

  final List<ExecutionLog> _logs = [];
  List<ExecutionLog> get logs => List.unmodifiable(_logs);

  String _searchQuery = '';
  String _logSearchQuery = '';
  ScriptCategory? _categoryFilter;

  String get searchQuery => _searchQuery;
  String get logSearchQuery => _logSearchQuery;
  ScriptCategory? get categoryFilter => _categoryFilter;

  // 执行进度回调
  void Function(int current, int total, String message)? onActionProgress;
  void Function(bool success, String message)? onExecutionComplete;

  List<Script> get filteredScripts {
    var result = _scripts.where((s) => !s.isTemplate).toList();
    if (_categoryFilter != null) {
      result = result.where((s) => s.category == _categoryFilter).toList();
    }
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      result = result
          .where(
            (s) =>
                s.name.toLowerCase().contains(q) ||
                s.description.toLowerCase().contains(q),
          )
          .toList();
    }
    return result;
  }

  List<ExecutionLog> get filteredLogs {
    var result = _logs;
    if (_logSearchQuery.isNotEmpty) {
      final q = _logSearchQuery.toLowerCase();
      result = result
          .where(
            (l) =>
                l.scriptName.toLowerCase().contains(q) ||
                l.message.toLowerCase().contains(q),
          )
          .toList();
    }
    return result;
  }

  int get runningCount =>
      _scripts.where((s) => s.status == ScriptStatus.running).length;
  int get totalRuns => _scripts.fold<int>(0, (sum, s) => sum + s.runCount);
  int get successLogs => _logs.where((l) => l.level == 'success').length;
  int get errorLogs => _logs.where((l) => l.level == 'error').length;

  // ============================================================
  // 初始化 & 持久化
  // ============================================================
  Future<void> init() async {
    await _load();
    startScheduleChecker();
  }

  Future<void> _load() async {
    final data = QingChengStorage.instance.getFamilyData<String>(
      'executor_scripts',
    );
    if (data != null) {
      final list = jsonDecode(data) as List;
      _scripts = list
          .map((e) => Script.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    notifyListeners();
  }

  Future<void> _save() async {
    await QingChengStorage.instance.setFamilyData(
      'executor_scripts',
      jsonEncode(_scripts.map((e) => e.toJson()).toList()),
    );
  }

  void _addLog(String scriptName, String level, String message) {
    _logs.insert(
      0,
      ExecutionLog(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        scriptName: scriptName,
        timestamp: DateTime.now(),
        level: level,
        message: message,
      ),
    );
  }

  // ============================================================
  // 搜索 & 过滤
  // ============================================================
  void setSearchQuery(String q) {
    _searchQuery = q;
    notifyListeners();
  }

  void setLogSearchQuery(String q) {
    _logSearchQuery = q;
    notifyListeners();
  }

  void setCategoryFilter(ScriptCategory? c) {
    _categoryFilter = c == _categoryFilter ? null : c;
    notifyListeners();
  }

  // ============================================================
  // 脚本 CRUD
  // ============================================================
  void addScript(Script script) {
    _scripts.add(script);
    _save();
    notifyListeners();
  }

  void updateScript(
    String id, {
    String? name,
    String? description,
    ScriptCategory? category,
    List<ScriptAction>? actions,
    int? loopCount,
    bool? screenOn,
    String? voiceTrigger,
    String? scheduled,
  }) {
    final idx = _scripts.indexWhere((s) => s.id == id);
    if (idx < 0) return;
    _scripts[idx] = _scripts[idx].copyWith(
      name: name,
      description: description,
      category: category,
      actions: actions,
      loopCount: loopCount,
      screenOn: screenOn,
      voiceTrigger: voiceTrigger,
      scheduled: scheduled,
    );
    _save();
    notifyListeners();
  }

  void deleteScript(String id) {
    _scripts.removeWhere((s) => s.id == id);
    _save();
    notifyListeners();
  }

  // ============================================================
  // 脚本执行
  // ============================================================
  Future<void> runScript(String id) async {
    final idx = _scripts.indexWhere((s) => s.id == id);
    if (idx < 0) return;

    final script = _scripts[idx];
    if (script.status == ScriptStatus.running) {
      _addLog(script.name, 'warning', '脚本已在执行中');
      notifyListeners();
      return;
    }

    _scripts[idx] = script.copyWith(
      status: ScriptStatus.running,
      lastRun: DateTime.now(),
    );
    _addLog(script.name, 'info', '开始执行脚本 (${script.totalActionCount} 个动作)');
    _save();
    notifyListeners();

    try {
      await _engine.execute(
        script,
        onProgress: (current, total, message) {
          onActionProgress?.call(current, total, message);
          _addLog(script.name, 'info', message);
          notifyListeners();
        },
        onComplete: (success, message) {
          final newIdx = _scripts.indexWhere((s) => s.id == id);
          if (newIdx < 0) return;
          _scripts[newIdx] = _scripts[newIdx].copyWith(
            status: success ? ScriptStatus.completed : ScriptStatus.error,
            runCount: _scripts[newIdx].runCount + 1,
          );
          _addLog(script.name, success ? 'success' : 'error', message);
          onExecutionComplete?.call(success, message);
          _save();
          notifyListeners();
        },
      );
    } catch (e) {
      final newIdx = _scripts.indexWhere((s) => s.id == id);
      if (newIdx >= 0) {
        _scripts[newIdx] = _scripts[newIdx].copyWith(
          status: ScriptStatus.error,
        );
      }
      _addLog(script.name, 'error', '执行出错: $e');
      _save();
      notifyListeners();
    }
  }

  void pauseScript(String id) {
    final idx = _scripts.indexWhere((s) => s.id == id);
    if (idx < 0) return;
    _scripts[idx] = _scripts[idx].copyWith(status: ScriptStatus.paused);
    _addLog(_scripts[idx].name, 'warning', '脚本已暂停');
    _save();
    notifyListeners();
  }

  void stopScript(String id) {
    final idx = _scripts.indexWhere((s) => s.id == id);
    if (idx < 0) return;
    _engine.stop();
    _scripts[idx] = _scripts[idx].copyWith(status: ScriptStatus.idle);
    _addLog(_scripts[idx].name, 'warning', '脚本已停止');
    _save();
    notifyListeners();
  }

  void clearLogs() {
    _logs.clear();
    notifyListeners();
  }

  // ============================================================
  // 批量操作
  // ============================================================
  void batchRun(List<String> ids) {
    for (final id in ids) {
      runScript(id);
    }
  }

  void batchStop(List<String> ids) {
    for (final id in ids) {
      stopScript(id);
    }
  }

  void batchDelete(List<String> ids) {
    _scripts.removeWhere((s) => ids.contains(s.id));
    _save();
    notifyListeners();
  }

  // ============================================================
  // 定时执行（对齐原版 Android ScheduleManager）
  // ============================================================
  Timer? _scheduleTimer;
  final Set<String> _lastScheduledRun = {}; // 防止同一分钟内重复执行

  void startScheduleChecker() {
    _scheduleTimer?.cancel();
    _scheduleTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _checkScheduled(),
    );
  }

  void stopScheduleChecker() {
    _scheduleTimer?.cancel();
    _scheduleTimer = null;
  }

  void _checkScheduled() {
    final now = DateTime.now();
    final currentTime =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final currentDate = '${now.year}-${now.month}-${now.day}';
    final runKey = '$currentDate-$currentTime';

    if (_lastScheduledRun.contains(runKey)) return;
    _lastScheduledRun.add(runKey);

    // 只保留最近 60 条记录
    if (_lastScheduledRun.length > 60) {
      _lastScheduledRun.remove(_lastScheduledRun.first);
    }

    for (final script in _scripts) {
      if (script.scheduled == currentTime &&
          script.status != ScriptStatus.running) {
        _addLog(script.name, 'info', '定时触发: 开始执行');
        runScript(script.id);
      }
    }
  }

  @override
  void dispose() {
    stopScheduleChecker();
    super.dispose();
  }
}
