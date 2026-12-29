import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'probe_brain_page.dart';
import 'probe_log.dart';

// 共享包
import 'package:ipc/ipc.dart';
import 'package:reminder/reminder.dart';
import 'package:keepalive/keepalive.dart';
import 'package:permission/permission.dart';
import 'package:reminder_engine/reminder_engine.dart';
import 'package:storage/storage.dart';
import 'package:ai_sdk/ai_sdk.dart';

void main() {
  runApp(const ProbeApp());
}

class ProbeApp extends StatelessWidget {
  const ProbeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '清诚探针',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1565C0)),
        useMaterial3: true,
      ),
      home: const ProbeHomePage(),
    );
  }
}

/// ==================== 探针主页面 ====================

class ProbeHomePage extends StatefulWidget {
  const ProbeHomePage({super.key});

  @override
  State<ProbeHomePage> createState() => _ProbeHomePageState();
}

class _ProbeHomePageState extends State<ProbeHomePage> {
  final _log = ProbeLog.instance;

  late final IpcServer _server;
  late final IpcClient _client;
  late final IpcDiscovery _discovery;

  bool _startupDone = false;
  String _startupResult = '启动中...';

  // AI 直连配置
  final _apiKeyCtrl = TextEditingController();
  final _modelCtrl = TextEditingController(text: 'Xing4.1-Preview');
  final _baseUrlCtrl = TextEditingController(
      text: 'https://api-maas.teleai.com.cn/v1/chat/completions');
  final _questionCtrl = TextEditingController(text: 'hi');
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _startup();
  }

  @override
  void dispose() {
    _apiKeyCtrl.dispose();
    _modelCtrl.dispose();
    _baseUrlCtrl.dispose();
    _questionCtrl.dispose();
    super.dispose();
  }

  /// ==================== 启动序列 ====================
  /// 逐项初始化所有共享包，每步带日志和耗时
  Future<void> _startup() async {
    final sw = Stopwatch()..start();
    _log.log('BOOT', '清诚探针启动，开始逐项初始化共享包');
    await _log.enableFileLog();

    // 1. storage 共享包
    try {
      await _log.timed('STORAGE', 'QingChengStorage.init',
          () => QingChengStorage.instance.init(),
          resultSummary: 'Hive 打开成功');
    } catch (e) {
      _log.log('STORAGE', '初始化异常（探针继续运行）: $e');
    }

    // 2. ipc 共享包 - 服务端
    _server = IpcServer(appId: 'probe', packageName: 'com.qingcheng.probe');
    _server.register(ProbePingHandler());
    try {
      await _log.timed('IPC', 'IpcServer.start（轮询启动）', () => _server.start(),
          resultSummary: '已注册方法: ${_server.registeredMethods.join(",")}');
    } catch (e) {
      _log.log('IPC', 'IpcServer 启动异常: $e');
    }

    // 3. ipc 共享包 - 客户端
    _client = IpcClient(appId: 'probe', packageName: 'com.qingcheng.probe');
    _log.log('IPC', 'IpcClient 创建完成');

    // 4. ipc 共享包 - 应用发现（注册自己）
    _discovery =
        IpcDiscovery(appId: 'probe', packageName: 'com.qingcheng.probe');
    try {
      await _log.timed('IPC', 'IpcDiscovery.register（注册探针自己）', () =>
          _discovery.register(const FamilyAppInfo(
            appId: 'probe',
            packageName: 'com.qingcheng.probe',
            version: '1.0.0',
            displayName: '清诚探针',
            capabilities: [
              AppCapability(method: 'ping', description: '探针连通性测试'),
            ],
          )));
    } catch (e) {
      _log.log('IPC', '注册异常（探针继续运行）: $e');
    }

    // 5. keepalive 共享包
    try {
      final keepOk = await _log.timed('KEEPALIVE',
          'KeepaliveService.start（前台服务）', () => KeepaliveService.start(
              notificationTitle: '清诚探针', notificationText: '共享包测试运行中'));
      _log.log('KEEPALIVE', '前台服务启动结果=$keepOk');
    } catch (e) {
      _log.log('KEEPALIVE', '前台服务异常: $e');
    }

    // 6. reminder_engine 共享包
    try {
      await _log.timed('REMINDER', 'ReminderCapabilities.init（通知插件）',
          () => ReminderCapabilities.instance.init(),
          resultSummary: '通知初始化完成');
    } catch (e) {
      _log.log('REMINDER', '通知初始化异常: $e');
    }

    // 7. 读取上次保存的 AI 配置
    try {
      final prefs = await SharedPreferences.getInstance();
      _apiKeyCtrl.text = prefs.getString('probe_api_key') ?? '';
      _modelCtrl.text = prefs.getString('probe_model') ?? _modelCtrl.text;
      _baseUrlCtrl.text = prefs.getString('probe_base_url') ?? _baseUrlCtrl.text;
      _log.log('AI',
          '已加载上次配置: model=${_modelCtrl.text} key='
          '${_apiKeyCtrl.text.isEmpty ? "未设置" : "已设置(${_apiKeyCtrl.text.length}字符)"}');
    } catch (e) {
      _log.log('AI', '读取配置异常: $e');
    }

    sw.stop();
    setState(() {
      _startupDone = true;
      _startupResult = '启动完成（${sw.elapsedMilliseconds}ms），见下方日志';
    });
    _log.log('BOOT', '✅ 启动序列完成，总耗时 ${sw.elapsedMilliseconds}ms');
  }

  // ---------- 测试按钮动作 ----------

  Future<void> _run(String tag, String name, Future<void> Function() action,
      {bool setStateBusy = true}) async {
    if (_busy && setStateBusy) return;
    if (setStateBusy) setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      _log.log(tag, '$name 执行异常: $e');
    } finally {
      if (setStateBusy) setState(() => _busy = false);
    }
  }

  /// 测试1：发现家族应用
  Future<void> _testDiscovery() => _run('IPC', '应用发现', () async {
        final apps = await _log.timed('IPC', 'IpcDiscovery.discoverAll',
            () => _discovery.discoverAll());
        if (apps.isEmpty) {
          _log.log('IPC', '未发现任何家族应用（其他 app 未启动过）');
        }
        for (final app in apps) {
          _log.log('IPC',
              '发现: ${app.displayLabel} (${app.appId}) v${app.version} '
              '包名=${app.packageName} 能力数=${app.capabilities.length} '
              '能力=${app.capabilities.map((c) => c.method).join(",")}');
        }
      });

  /// 测试2：IPC 调用自己（验证队列机制）
  Future<void> _testPingSelf() => _run('IPC', 'ping 自己', () async {
        final resp = await _log.timed('IPC', 'probe→probe ping',
            () => _client.call('probe', 'ping'));
        _log.log('IPC',
            'ping 结果: success=${resp.success} ${resp.success ? resp.data : resp.error}');
      });

  /// 测试3：IPC 调用 brain（端到端 AI）
  Future<void> _testAskBrain() => _run('IPC', '调 brain.ask', () async {
        final q = _questionCtrl.text.trim();
        final resp = await _log.timed(
          'IPC',
          'probe→brain ask',
          () => _client.call('brain', 'ask', params: {
            'question': q,
            'app_id': 'com.qingcheng.probe',
            'context': {'source': 'probe'},
          }),
        );
        _log.log('IPC', 'IPC 调用返回: success=${resp.success}');
        if (resp.success && resp.data is Map) {
          final answer = (resp.data as Map)['answer'] as String? ?? '(空回答)';
          _log.log('IPC',
              'brain 回答: ${answer.length > 200 ? "${answer.substring(0, 200)}..." : answer}');
        } else {
          _log.log('IPC', 'brain 失败: ${resp.error}');
        }
      });

  /// 测试4：AI SDK 直连（绕过 brain，验证 ai_sdk + 网络）
  Future<void> _testAiDirect() => _run('AI', 'AI 直连', () async {
        if (_apiKeyCtrl.text.trim().isEmpty) {
          _log.log('AI', '❌ 请先在配置区填入 API Key');
          return;
        }
        // 保存配置
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('probe_api_key', _apiKeyCtrl.text.trim());
        await prefs.setString('probe_model', _modelCtrl.text.trim());
        await prefs.setString('probe_base_url', _baseUrlCtrl.text.trim());

        final config = AiConfig(
          provider: AiProviderType.openai,
          apiKey: _apiKeyCtrl.text.trim(),
          model: _modelCtrl.text.trim(),
          baseUrl: _baseUrlCtrl.text.trim(),
          temperature: 0.7,
          maxTokens: 4096,
        );
        final ai = QingChengAI();
        final result = await _log.timed(
          'AI',
          '直连 ${config.model}',
          () => ai.chat(config, [
            AiMessage(
              role: AiRole.user,
              content: _questionCtrl.text.trim(),
              timestamp: DateTime.now(),
            ),
          ]),
        );
        _log.log('AI',
            '直连完成: tokens=${result.completionTokens ?? "?"} 耗时=${result.elapsed?.inMilliseconds ?? "?"}ms');
        _log.log('AI',
            '直连回答: ${result.content.length > 200 ? "${result.content.substring(0, 200)}..." : result.content}');
      });

  /// 测试5：权限全套
  Future<void> _testPermissions() => _run('PERM', '权限请求', () async {
        final sp = SystemPermissions.instance;
        _log.log('PERM', '▶ 请求通知权限');
        _log.log('PERM', '通知=${await sp.requestNotification()}');
        _log.log('PERM', '▶ 请求精确闹钟权限');
        _log.log('PERM', '精确闹钟=${await sp.requestExactAlarm()}');
        _log.log('PERM', '▶ 请求 WiFi 状态（normal 自动授予）');
        _log.log('PERM', 'wifi=${await sp.requestWifiState()}');
        _log.log('PERM', '▶ 请求写系统设置（WRITE_SETTINGS）');
        _log.log('PERM', 'writeSettings=${await sp.requestWriteSettings()}');
        _log.log('PERM', '▶ 请求勿扰访问（NOTIFICATION_POLICY）');
        _log.log('PERM', '勿扰=${await sp.requestDoNotDisturb()}');
      });

  /// 测试6：久坐提醒（震动+通知）
  Future<void> _testSitReminder() => _run('REMINDER', '久坐提醒', () async {
        await _log.timed('REMINDER', 'sitReminder（震动+通知）',
            () => ReminderCapabilities.instance
                .sitReminder(message: '探针测试：久坐提醒触发'));
      });

  /// 测试7：护眼提醒 3 秒（断WiFi+调暗屏幕，3秒后恢复）
  Future<void> _testEyeBreak() => _run('REMINDER', '护眼提醒3秒', () async {
        final cap = ReminderCapabilities.instance;
        final wifiOk = await _log.timed(
            'REMINDER', 'disconnectWifi（断开WiFi）', () => cap.disconnectWifi());
        _log.log('REMINDER', '断WiFi结果=$wifiOk');
        final dimOk = await _log.timed(
            'REMINDER', 'dimScreen（调暗屏幕）', () => cap.dimScreen());
        _log.log('REMINDER', '调暗结果=$dimOk');
        _log.log('REMINDER', '等待 3 秒后恢复...');
        await Future<void>.delayed(const Duration(seconds: 3));
        final restoreOk = await _log.timed(
            'REMINDER', 'restoreScreen（恢复亮度）', () => cap.restoreScreen());
        _log.log('REMINDER', '恢复亮度结果=$restoreOk');
        final reconnOk = await _log.timed(
            'REMINDER', 'reconnectWifi（恢复WiFi）', () => cap.reconnectWifi());
        _log.log('REMINDER', '恢复WiFi结果=$reconnOk');
      });

  /// 测试8：勿扰模式开关
  Future<void> _testDnd(bool enable) => _run(
        'REMINDER',
        enable ? '开启勿扰' : '关闭勿扰',
        () async {
          final cap = ReminderCapabilities.instance;
          final ok = enable
              ? await _log.timed('REMINDER', 'enableDoNotDisturb',
                  () => cap.enableDoNotDisturb())
              : await _log.timed('REMINDER', 'disableDoNotDisturb',
                  () => cap.disableDoNotDisturb());
          _log.log('REMINDER', '勿扰操作结果=$ok（若失败通常是未授予勿扰权限）');
        },
      );

  /// 测试9：storage 写读
  Future<void> _testStorage() => _run('STORAGE', 'storage 写读', () async {
        final value = 'probe_${DateTime.now().millisecondsSinceEpoch}';
        await _log.timed('STORAGE', 'setFamilyData',
            () => QingChengStorage.instance.setFamilyData('probe_test', value));
        final read = _log.timedSync<String?>('STORAGE', 'getFamilyData',
            () => QingChengStorage.instance.getFamilyData<String>('probe_test'));
        _log.log('STORAGE',
            '写入="$value" 读回="$read" ${read == value ? "✅ 一致" : "❌ 不一致"}');
      });

  // ---------- 系统能力通道 ----------

  static const _sysChannel = MethodChannel('com.qingcheng.probe/system');

  /// 测试10：屏幕调暗实测（通过共享 permission 包开 WRITE_SETTINGS → 读亮度 → 调暗 → 恢复）
  Future<void> _testDimScreen() => _run('SYS', '屏幕调暗实测', () async {
        final sp = SystemPermissions.instance;
        _log.log('SYS', '通过 permission 包请求 WRITE_SETTINGS（打开系统专门页面）');
        final granted = await sp.requestWriteSettings();
        _log.log('SYS', 'WRITE_SETTINGS 授权结果=$granted');
        final before = await _log.timed('SYS', 'getBrightness（读当前亮度）',
            () => _sysChannel.invokeMethod<int>('getBrightness'));
        _log.log('SYS', '调暗前亮度=$before');
        await _log.timed('SYS', 'setBrightness=10（直接写系统亮度）',
            () => _sysChannel.invokeMethod('setBrightness', {'value': 10}));
        await Future<void>.delayed(const Duration(seconds: 1));
        final dimmed = await _sysChannel.invokeMethod<int>('getBrightness');
        _log.log('SYS', '调暗后亮度=$dimmed ${dimmed != null && dimmed < (before ?? 255) ? "✅ 真的变暗了" : "❌ 没变暗"}');
        await _log.timed('SYS', 'restoreBrightness（恢复亮度+模式）',
            () => _sysChannel.invokeMethod('restoreBrightness'));
        await Future<void>.delayed(const Duration(seconds: 1));
        final restored = await _sysChannel.invokeMethod<int>('getBrightness');
        _log.log('SYS', '恢复后亮度=$restored ${restored == before ? "✅ 恢复成功" : "❌ 没恢复"}');
      });

  /// 测试11：定时提醒（5 秒后触发通知，验证调度链路）
  Future<void> _testScheduledReminder() => _run('REMINDER', '定时提醒', () async {
        final svc = LocalNotifications.instance;
        final ok = await svc.initialize();
        _log.log('REMINDER', '通知插件初始化=$ok');
        final granted = await svc.requestPermissions();
        _log.log('REMINDER', '通知权限=$granted');
        final fired = await _log.timed('REMINDER', 'scheduleNotification（5秒后触发）',
            () => svc.scheduleNotification(
              id: 9001,
              title: '探针定时提醒',
              body: '这是定时提醒触发测试',
              scheduledTime: DateTime.now().add(const Duration(seconds: 5)),
            ));
        _log.log('REMINDER', '调度结果=$fired（等待触发，请在 5 秒后看通知栏）');
        await Future<void>.delayed(const Duration(seconds: 8));
        final pending = await svc.getPendingNotifications();
        _log.log('REMINDER', '未消费的通知数=${pending.length} ${pending.isEmpty ? "✅ 已触发消费" : "⚠️ 还在队列"}');
      });

  /// 测试12：系统铃声库查询（通知/闹钟/ringtones 三类）
  Future<void> _testRingtones() => _run('SYS', '系统铃声库', () async {
        for (final type in [1, 2, 3]) { // 1=通知 2=铃声 3=闹钟
          final typeName = const ['通知', '铃声', '闹钟'][type - 1];
          final list = await _log.timed('SYS', 'RingtoneManager 查询$typeName',
              () => _sysChannel.invokeMethod<List>('queryRingtones', {'type': type}));
          final names = (list ?? [])
              .map((e) => (e as Map)['name'] as String? ?? '?')
              .take(5)
              .join(', ');
          _log.log('SYS', '$typeName 可用铃声 ${list?.length ?? 0} 个：${names.isEmpty ? "(空)" : names}');
        }
      });

  /// 测试13：权限全集（15 个 app 的权限去重，逐个请求）
  Future<void> _testAllPermissions() => _run('PERM', '权限全集', () async {
        final permMap = <String, Permission>{
          // 只测运行时权限（普通权限如 CHANGE_WIFI_STATE 安装即授予，不进授权流程）
          'POST_NOTIFICATIONS': Permission.notification,
          'RECORD_AUDIO': Permission.microphone,
          'ACCESS_NOTIFICATION_POLICY': Permission.accessNotificationPolicy,
          'CAMERA': Permission.camera,
          'READ_MEDIA_IMAGES': Permission.photos,
          'READ_EXTERNAL_STORAGE': Permission.storage,
          'ACCESS_FINE_LOCATION': Permission.location,
          'ACCESS_COARSE_LOCATION': Permission.location,
          'BLUETOOTH_SCAN': Permission.bluetoothScan,
          'BLUETOOTH_CONNECT': Permission.bluetoothConnect,
        };
        final granted = <String>[];
        final denied = <String>[];
        for (final entry in permMap.entries) {
          final ok = await _log.timed('PERM', 'request(${entry.key})',
              () async {
            final status = await entry.value.request();
            return status.isGranted;
          });
          (ok ? granted : denied).add(entry.key);
        }
        _log.log('PERM', '✅ 授予 ${granted.length}/${permMap.length}：${granted.join(",")}');
        _log.log('PERM', '❌ 被拒/未授予 ${denied.length}：${denied.join(",")}');
      });

  /// 测试16：前台服务定时提醒（keepalive 服务进程内 Handler 计时，华为冻结不了前台服务）
  Future<void> _testForegroundSchedule() => _run('REMINDER', '前台定时提醒', () async {
        _log.log('REMINDER', '启动前台服务 + 5 秒 Handler 计时（服务进程不被冻结）');
        final ok = await _log.timed('REMINDER', 'scheduleInForeground（5秒后服务进程发通知）',
            () => _sysChannel.invokeMethod('scheduleInForeground', {
              'delayMs': 5000,
              'title': '探针前台定时提醒',
              'body': '这是前台服务驱动的定时通知',
            }));
        _log.log('REMINDER', '调度结果=$ok（请 5 秒后看通知栏，此时可以切走其他 app）');
        await Future<void>.delayed(const Duration(seconds: 8));
      });

  /// 测试17：电池优化白名单（标准 Android：代码直接打开白名单页面）
  Future<void> _testBatteryOptimization() => _run('SYS', '电池优化白名单', () async {
        _log.log('SYS', '打开标准 Android 电池优化白名单页面（华为可能不走这个）');
        try {
          await _sysChannel.invokeMethod('openBatteryOptimization');
          _log.log('SYS', '页面已打开，请在弹出的页面点"允许"');
        } catch (e) {
          _log.log('SYS', '打开失败: $e（华为私有省电可能不支持）');
        }
      });

  /// ==================== UI ====================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('清诚探针 · 共享包测试台'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: '清空日志',
            onPressed: () => setState(() => _log.clear()),
          ),
        ],
      ),
      body: Column(
        children: [
          // 状态条
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            color: _startupDone ? Colors.green.shade50 : Colors.orange.shade50,
            child: Text(
              _startupResult,
              style: TextStyle(
                fontSize: 13,
                color: _startupDone
                    ? Colors.green.shade800
                    : Colors.orange.shade800,
              ),
            ),
          ),
          // AI 配置区
          _buildConfigSection(),
          // 测试按钮网格
          Expanded(
            flex: 3,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(10),
              child: _buildTestButtons(),
            ),
          ),
          // 日志面板
          Expanded(
            flex: 4,
            child: _buildLogPanel(),
          ),
        ],
      ),
    );
  }

  Widget _buildConfigSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('AI 配置（直连测试用；IPC 调 brain 用 brain 里的配置）',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade700)),
          Row(children: [
            Expanded(
                child: TextField(
                    controller: _apiKeyCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(
                        isDense: true,
                        labelText: 'API Key',
                        hintText: 'sk-...'))),
            const SizedBox(width: 6),
            Expanded(
                child: TextField(
                    controller: _modelCtrl,
                    decoration:
                        const InputDecoration(isDense: true, labelText: '模型'))),
          ]),
          const SizedBox(height: 4),
          TextField(
              controller: _baseUrlCtrl,
              decoration: const InputDecoration(
                  isDense: true,
                  labelText: 'baseUrl (chat/completions 完整地址)')),
          TextField(
              controller: _questionCtrl,
              decoration: const InputDecoration(
                  isDense: true, labelText: '测试问题')),
        ],
      ),
    );
  }

  Widget _buildTestButtons() {
    Widget btn(String label, IconData icon, Color color, VoidCallback onTap) {
      return Padding(
        padding: const EdgeInsets.all(4),
        child: FilledButton.tonalIcon(
          onPressed: _busy ? null : onTap,
          icon: Icon(icon, size: 18),
          label: Text(label, style: const TextStyle(fontSize: 12.5)),
          style: FilledButton.styleFrom(
            backgroundColor: color.withValues(alpha: 0.15),
            foregroundColor: color,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
          childAspectRatio: 3.2,
          children: [
            btn('① 发现家族应用', Icons.search, Colors.blue, _testDiscovery),
            btn('② IPC ping 自己', Icons.network_ping, Colors.indigo,
                _testPingSelf),
            btn('③ IPC 调 brain.ask', Icons.psychology, Colors.purple,
                _testAskBrain),
            btn('④ AI SDK 直连', Icons.cloud, Colors.teal, _testAiDirect),
            btn('⑤ 权限全套请求', Icons.security, Colors.orange,
                _testPermissions),
            btn('⑥ 久坐提醒(震动+通知)', Icons.vibration, Colors.red,
                _testSitReminder),
            btn('⑦ 护眼提醒 3秒', Icons.remove_red_eye, Colors.green,
                _testEyeBreak),
            btn('⑧ 开启勿扰模式', Icons.do_not_disturb_on, Colors.brown,
                () => _testDnd(true)),
            btn('⑨ 关闭勿扰模式', Icons.do_not_disturb_off, Colors.brown,
                () => _testDnd(false)),
            btn('⑩ storage 写读验证', Icons.storage, Colors.deepPurple,
                _testStorage),
            btn('⑪ 屏幕调暗实测', Icons.brightness_3, Colors.amber,
                _testDimScreen),
            btn('⑫ 定时提醒(5秒)', Icons.alarm, Colors.lightBlue,
                _testScheduledReminder),
            btn('⑬ 系统铃声库', Icons.music_note, Colors.pink,
                _testRingtones),
            btn('⑭ 权限全集(20项)', Icons.shield, Colors.teal,
                _testAllPermissions),
            btn('⑯ 前台定时提醒', Icons.timer, Colors.deepOrange,
                _testForegroundSchedule),
            btn('⑰ 电池优化白名单', Icons.battery_charging_full, Colors.green,
                _testBatteryOptimization),
          ],
        ),
        const SizedBox(height: 6),
        FilledButton.icon(
          onPressed: _busy
              ? null
              : () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const ProbeBrainPage())),
          icon: const Icon(Icons.smart_toy, size: 18),
          label: const Text('⑮ brain_core 完整装配页（AI 页面端到端）'),
        ),
      ],
    );
  }

  Widget _buildLogPanel() {
    return AnimatedBuilder(
      animation: _log,
      builder: (context, _) {
        final lines = _log.lines;
        return Container(
          width: double.infinity,
          color: Colors.grey.shade900,
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                color: Colors.grey.shade800,
                child: Text(
                    '日志面板（${lines.length} 行） · 同步输出到 logcat [PROBE] 和 probe_log.txt',
                    style:
                        const TextStyle(fontSize: 11, color: Colors.white70)),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(6),
                  itemCount: lines.length,
                  reverse: true,
                  itemBuilder: (context, i) {
                    final line = lines[lines.length - 1 - i];
                    final isError = line.contains('❌');
                    final isOk = line.contains('✅');
                    final isStep = line.contains('▶');
                    return Text(
                      line,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 10.5,
                        height: 1.4,
                        color: isError
                            ? Colors.red.shade300
                            : isOk
                                ? Colors.green.shade300
                                : isStep
                                    ? Colors.amber.shade200
                                    : Colors.grey.shade300,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// ==================== IPC ping 处理器 ====================

class ProbePingHandler implements IpcHandler {
  @override
  String get method => 'ping';

  @override
  Future<IpcResponse> handle(IpcRequest request) async {
    return IpcResponse.ok(request.id, {
      'pong': true,
      'time': DateTime.now().toIso8601String(),
      'echo': request.params,
    });
  }
}
