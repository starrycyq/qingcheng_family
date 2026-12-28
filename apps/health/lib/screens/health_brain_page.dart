import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:design/design.dart';
import 'package:capability/capability.dart';
import 'package:ipc/ipc.dart';
import '../state/health_state.dart';

/// 健康AI大脑面板 - 通过 IPC 调用清诚AI大脑
///
/// 单会话记忆分层：
/// - 短期：最近 ~20 条消息直接传给 AI
/// - 中期：超过 20 条时旧消息压缩为摘要，替换旧消息
/// - 长期：从 HealthState 提取用户画像，注入 context
class HealthBrainPage extends StatefulWidget {
  const HealthBrainPage({super.key});

  @override
  State<HealthBrainPage> createState() => _HealthBrainPageState();
}

class _HealthBrainPageState extends State<HealthBrainPage> {
  static const _storageKey = 'health_brain_messages';
  static const _maxRecentMessages = 20;

  final List<QBrainChatMessage> _messages = [];
  bool _isThinking = false;
  bool _isListening = false;
  late final IpcClient _ipcClient;
  final SpeechToText _speech = SpeechToText();

  @override
  void initState() {
    super.initState();
    _ipcClient = IpcClient(appId: 'health', packageName: 'com.qingcheng.health');
    _loadHistory();
  }

  /// 从 SharedPreferences 加载历史消息
  Future<void> _loadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = prefs.getString(_storageKey);
      if (json != null) {
        final list = jsonDecode(json) as List<dynamic>;
        _messages.addAll(
          list.map((e) => QBrainChatMessage(
            content: e['content'] as String,
            isUser: e['isUser'] as bool,
          )),
        );
      }
    } catch (e) {
      debugPrint('[HealthBrainPage] 加载历史失败: $e');
    }
    // 异步加载完成后必须触发重建，否则 widget 先以空列表渲染，加载完也不刷新
    if (mounted) {
      setState(() {});
    }
  }

  /// 保存历史消息到 SharedPreferences
  Future<void> _saveHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = jsonEncode(_messages.map((m) => {
        'content': m.content,
        'isUser': m.isUser,
      }).toList());
      await prefs.setString(_storageKey, json);
    } catch (e) {
      debugPrint('[HealthBrainPage] 保存历史失败: $e');
    }
  }

  /// 中期记忆压缩：超过阈值时把旧消息压缩为摘要
  void _compressIfNeeded() {
    if (_messages.length <= _maxRecentMessages) return;

    // 取前 1/3 的旧消息压缩为摘要，保留后 2/3 作为短期记忆
    final compressCount = _maxRecentMessages ~/ 3;
    final oldMessages = _messages.take(compressCount).toList();
    final recentMessages = _messages.skip(compressCount).toList();

    final buffer = StringBuffer('【之前的对话摘要】\n');
    for (final m in oldMessages) {
      buffer.write('${m.isUser ? "用户" : "AI"}：${m.content}\n');
    }
    buffer.write('\n（以上为压缩的历史记录，以下为最近对话）\n');

    _messages
      ..clear()
      ..add(QBrainChatMessage(content: buffer.toString(), isUser: false))
      ..addAll(recentMessages);
  }

  List<QBrainCapability> get _capabilities {
    final handlers = CapabilityRegistry.instance.getByApp('health');
    final caps = <QBrainCapability>[];

    const iconMap = <String, IconData>{
      'record_water': Icons.water_drop,
      'record_weight': Icons.monitor_weight,
      'analyze': Icons.analytics,
    };

    for (final handler in handlers) {
      caps.add(QBrainCapability(
        name: handler.description,
        description: handler.identifier.description,
        icon: iconMap[handler.identifier.action],
      ));
    }

    caps.addAll([
      const QBrainCapability(
        name: '今日概览',
        description: '查看今日健康数据汇总',
        icon: Icons.today,
      ),
      const QBrainCapability(
        name: '饮水建议',
        description: '根据目标给出饮水计划',
        icon: Icons.tips_and_updates,
      ),
      const QBrainCapability(
        name: '吃药提醒',
        description: '管理药品提醒',
        icon: Icons.medication,
      ),
      const QBrainCapability(
        name: '经期预测',
        description: '预测下次经期',
        icon: Icons.favorite,
      ),
    ]);

    return caps;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<HealthState>();
    final theme = QThemeProvider.of(context);

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: QBrainPage(
        appTitle: '清诚健康',
        onClose: () => Navigator.of(context).pop(),
        capabilities: _capabilities,
        chatMessages: _messages,
        onSendMessage: (msg) => _handleMessage(msg, state),
        onCapabilityTap: (cap) => _handleMessage(cap.name, state),
        suggestedActions: const [
          '帮我记录250ml饮水',
          '今天喝水情况如何',
          '帮我记录体重65kg',
          '吃药提醒有哪些',
          '经期什么时候来',
        ],
        chatPlaceholder: '问健康助手...',
        isThinking: _isThinking,
        onVoiceInput: _startVoiceInput,
      ),
    );
  }

  Future<String> _handleMessage(String msg, HealthState state) async {
    final userMsg = QBrainChatMessage(content: msg, isUser: true);
    setState(() {
      _messages.add(userMsg);
      _isThinking = true;
    });

    String response;
    try {
      final healthContext = _buildHealthContext(state);
      debugPrint('[HealthBrainPage] 调用 brain ask: $msg');
      final ipcResponse = await _ipcClient.call(
        'brain',
        'ask',
        params: {
          'question': msg,
          'app_id': 'com.qingcheng.health',
          'context': healthContext,
        },
        timeout: const Duration(seconds: 30),
      );
      debugPrint('[HealthBrainPage] IPC 返回: success=${ipcResponse.success} data=${ipcResponse.data} error=${ipcResponse.error}');

      if (ipcResponse.success && ipcResponse.data is Map) {
        response = ipcResponse.data['answer'] as String? ?? 'AI大脑返回了空结果';
        response = await _executeLocalCapabilities(response, state);
      } else {
        response = ipcResponse.error ?? 'AI大脑调用失败，请确保已配置API Key。';
      }
    } catch (e) {
      response = await _localFallback(msg, state);
    }

    setState(() {
      _isThinking = false;
      _messages.add(QBrainChatMessage(content: response, isUser: false));
      // 中期记忆压缩
      _compressIfNeeded();
      // 持久化
      _saveHistory();
    });

    return response;
  }

  /// 语音输入
  Future<void> _startVoiceInput() async {
    if (_isListening) {
      await _speech.stop();
      setState(() => _isListening = false);
      return;
    }
    try {
      final hasPermission = await _speech.initialize();
      if (!hasPermission) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('需要麦克风权限才能语音输入')),
          );
        }
        return;
      }
      setState(() => _isListening = true);
      final result = await _speech.listen(
          localeId: 'zh_CN',
          listenMode: ListenMode.dictation);
      final words = _speech.lastRecognizedWords;
      if (result && words.isNotEmpty) {
        final state = context.read<HealthState>();
        await _handleMessage(words, state);
      }
    } catch (e) {
      debugPrint('[HealthBrainPage] 语音输入失败: $e');
    } finally {
      if (mounted) setState(() => _isListening = false);
    }
  }

  /// 解析 AI 回复中的 [health:xxx] 能力标记，本进程执行
  ///
  /// 执行后剥离标签和结果日志，不显示给用户
  Future<String> _executeLocalCapabilities(String response, HealthState state) async {
    final ids = CapabilityIdentifier.parseAll(response);
    if (ids.isEmpty) return response;

    final registry = CapabilityRegistry.instance;

    for (final id in ids) {
      if (id.app != 'health') continue;
      try {
        // 从标签中提取参数（如 [health:record_water:250] → ml=250）
        final params = <String, dynamic>{};
        final tagMatch = RegExp(r'\[health:(\w+)(?::(\w+))?\]').firstMatch(response);
        if (tagMatch != null && tagMatch.group(1) == id.action) {
          final param = tagMatch.group(2);
          if (param != null) {
            if (id.action == 'record_water') {
              params['ml'] = int.tryParse(param) ?? 250;
            } else if (id.action == 'record_weight') {
              params['kg'] = double.tryParse(param) ?? 0;
            }
          }
        }
        await registry.invokeCapability(
          CapabilityIdentifier(app: 'health', action: id.action, description: ''),
          params,
        );
      } catch (e) {
        debugPrint('[HealthBrainPage] 能力执行失败 ${id.action}: $e');
      }
    }

    // 剥离 [health:xxx] 和 [health:xxx:param] 标签
    return response
        .replaceAll(RegExp(r'\[health:\w+(?::\w+)?\]'), '')
        .replaceAll(RegExp(r'\[\w+\] 结果:.*'), '')
        .trim();
  }

  /// 长期记忆：从 HealthState 提取用户画像，注入 context
  Map<String, dynamic> _buildHealthContext(HealthState state) {
    final now = DateTime.now();
    final context = <String, dynamic>{
      'current_date': '${now.year}年${now.month}月${now.day}日',
      'current_time': '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
      'weekday': '星期${['一','二','三','四','五','六','日'][now.weekday - 1]}',
      'today_water_ml': state.todayWater,
      'water_goal_ml': state.waterGoal,
      'water_progress': '${(state.waterProgress * 100).toInt()}%',
      'water_records_today': state.waterRecords.length,
    };

    if (state.currentWeight != null) {
      context['current_weight_kg'] = state.currentWeight;
    }

    context['medicine_reminders_count'] = state.medicineReminders.length;
    context['sit_reminder_enabled'] = state.sitReminder.enabled;
    context['sleep_reminder_enabled'] = state.sleepReminder.enabled;
    context['eye_reminder_enabled'] = state.eyeReminder.enabled;

    if (state.periodReminder.lastDate.isNotEmpty) {
      context['next_period'] = state.periodReminder.predictNextPeriod();
    }

    return context;
  }

  /// 本地降级处理 - 当IPC调用失败时
  Future<String> _localFallback(String msg, HealthState state) async {
    await Future.delayed(const Duration(milliseconds: 300));

    if (msg.contains('记录饮水') ||
        (msg.contains('喝水') && RegExp(r'\d+').hasMatch(msg))) {
      return _handleRecordWater(msg, state);
    }
    if (msg.contains('记录体重') ||
        (msg.contains('体重') && RegExp(r'\d+').hasMatch(msg))) {
      return _handleRecordWeight(msg, state);
    }
    if (msg.contains('概览') ||
        (msg.contains('今天') && RegExp(r'喝|水|饮水').hasMatch(msg))) {
      return _handleTodaySummary(state);
    }

    return 'AI大脑暂不可用，请打开清诚AI应用并配置API Key。配置后即可使用智能分析功能。';
  }

  String _handleRecordWater(String msg, HealthState state) {
    final match = RegExp(r'(\d+)\s*ml').firstMatch(msg);
    if (match != null) {
      final ml = int.tryParse(match.group(1)!) ?? 250;
      state.addWater(ml);
      final progress = (state.todayWater / state.waterGoal * 100).toInt();
      return '已记录$ml ml饮水！今日累计${state.todayWater}ml，完成$progress%。'
          '${progress >= 100 ? "太棒了，今日饮水目标已达成！" : "继续加油！"}';
    }
    state.addWater(250);
    final progress = (state.todayWater / state.waterGoal * 100).toInt();
    return '已记录250ml饮水！今日累计${state.todayWater}ml，完成$progress%。';
  }

  String _handleRecordWeight(String msg, HealthState state) {
    final match = RegExp(r'(\d+\.?\d*)\s*kg').firstMatch(msg);
    if (match != null) {
      final kg = double.tryParse(match.group(1)!) ?? 0;
      if (kg > 0) {
        state.recordWeight(kg);
        return '已记录体重$kg kg。保持记录可以观察体重趋势变化。';
      }
    }
    return '请告诉我你的体重，比如"记录体重65kg"';
  }

  String _handleTodaySummary(HealthState state) {
    final progress = (state.waterProgress * 100).toInt();
    final isGoalReached = state.waterProgress >= 1.0;

    final lines = <String>['今日健康概览：'];
    lines.add('');
    lines.add('饮水：${state.todayWater}ml / ${state.waterGoal}ml ($progress%)');
    lines.add(isGoalReached ? '  目标已达成！' : '  还需${state.waterGoal - state.todayWater}ml达成目标');
    lines.add('  今日饮水${state.waterRecords.length}次');

    if (state.currentWeight != null) {
      lines.add('');
      lines.add('体重：${state.currentWeight}kg');
    }

    lines.add('');
    lines.add('吃药：${state.medicineReminders.length}个提醒');
    lines.add('久坐：${state.sitReminder.enabled ? "每${state.sitReminder.intervalMinutes}分钟" : "已关闭"}');
    lines.add('睡眠：${state.sleepReminder.enabled ? state.sleepReminder.prepareTime : "已关闭"}');
    lines.add('护眼：${state.eyeReminder.enabled ? "每${state.eyeReminder.intervalMinutes}分钟" : "已关闭"}');

    if (state.periodReminder.lastDate.isNotEmpty) {
      lines.add('经期：下次${state.periodReminder.predictNextPeriod()}');
    }

    return lines.join('\n');
  }
}
