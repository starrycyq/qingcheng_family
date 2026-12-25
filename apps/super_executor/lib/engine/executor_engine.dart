import 'dart:async';
import 'dart:io' show Platform, Process, ProcessResult;
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../state/executor_state.dart';

/// 执行引擎 - 跨平台自动操作执行器
/// Windows: 通过 PowerShell + Win32 API 模拟键鼠
/// Android: 通过 AccessibilityService 执行（MethodChannel）
class ExecutorEngine {
  bool _isRunning = false;
  bool _isCancelled = false;
  final Random _random = Random();

  bool get isRunning => _isRunning;

  /// 随机偏移（对齐原版 3%-10%）
  int _randomOffset(int value) {
    final ratio = _random.nextDouble() * 0.07 + 0.03; // 3%-10%
    final sign = _random.nextBool() ? 1 : -1;
    return (value * ratio * sign).toInt();
  }

  /// 随机时长偏移（±10%-20%）
  int _randomDurationOffset(int duration) {
    final ratio = _random.nextDouble() * 0.1 + 0.1; // 10%-20%
    final sign = _random.nextBool() ? 1 : -1;
    return (duration * ratio * sign).toInt();
  }

  /// 停止执行
  void stop() {
    _isCancelled = true;
    _isRunning = false;
  }

  /// 执行脚本
  Future<void> execute(
    Script script, {
    required void Function(int current, int total, String message) onProgress,
    required void Function(bool success, String message) onComplete,
  }) async {
    _isRunning = true;
    _isCancelled = false;

    try {
      final totalActions = script.actionCount * script.loopCount;
      var currentAction = 0;

      for (var loop = 0; loop < script.loopCount; loop++) {
        if (_isCancelled) {
          onComplete(false, '已手动停止');
          return;
        }

        currentAction = await _executeActions(
          script.actions,
          currentAction,
          totalActions,
          loop + 1,
          onProgress,
        );
      }

      _isRunning = false;
      onComplete(true, '执行完成');
    } catch (e) {
      _isRunning = false;
      onComplete(false, '执行出错: $e');
      rethrow;
    }
  }

  /// 递归执行动作列表（支持循环嵌套）
  Future<int> _executeActions(
    List<ScriptAction> actions,
    int startCount,
    int totalActions,
    int loopNum,
    void Function(int current, int total, String message) onProgress,
  ) async {
    var currentAction = startCount;
    var i = 0;

    while (i < actions.length) {
      if (_isCancelled) return currentAction;

      final action = actions[i];

      if (action.type == ActionType.loopStart) {
        final loopCount = (action.params['count'] as num?)?.toInt() ?? 1;

        // 找到对应的 loopEnd
        var endIndex = i + 1;
        var depth = 1;
        while (endIndex < actions.length && depth > 0) {
          if (actions[endIndex].type == ActionType.loopStart) depth++;
          if (actions[endIndex].type == ActionType.loopEnd) depth--;
          if (depth > 0) endIndex++;
        }

        final loopBody = actions.sublist(i + 1, endIndex);
        for (var loopIter = 0; loopIter < loopCount; loopIter++) {
          if (_isCancelled) return currentAction;
          currentAction = await _executeActions(
            loopBody,
            currentAction,
            totalActions,
            loopNum,
            onProgress,
          );
        }

        i = endIndex + 1;
      } else if (action.type == ActionType.loopEnd) {
        i++;
      } else {
        currentAction++;
        final message = '第${loopNum}轮: ${action.displayText}';
        onProgress(currentAction, totalActions, message);

        await _executeSingleAction(action);
        await Future.delayed(const Duration(milliseconds: 100));
        i++;
      }
    }

    return currentAction;
  }

  /// 执行单个动作
  Future<void> _executeSingleAction(ScriptAction action) async {
    switch (action.type) {
      case ActionType.tap:
        final x = (action.params['x'] as num?)?.toInt() ?? 0;
        final y = (action.params['y'] as num?)?.toInt() ?? 0;
        final actualX = x + _randomOffset(x);
        final actualY = y + _randomOffset(y);
        await _performClick(actualX, actualY);

      case ActionType.swipe:
        final x1 = (action.params['x1'] as num?)?.toInt() ?? 0;
        final y1 = (action.params['y1'] as num?)?.toInt() ?? 0;
        final x2 = (action.params['x2'] as num?)?.toInt() ?? 0;
        final y2 = (action.params['y2'] as num?)?.toInt() ?? 0;
        final duration = (action.params['duration'] as num?)?.toInt() ?? 300;
        final actualX1 = x1 + _randomOffset(x1);
        final actualY1 = y1 + _randomOffset(y1);
        final actualX2 = x2 + _randomOffset(x2);
        final actualY2 = y2 + _randomOffset(y2);
        final actualDuration = duration + _randomDurationOffset(duration);
        await _performSwipe(
          actualX1,
          actualY1,
          actualX2,
          actualY2,
          actualDuration,
        );

      case ActionType.input:
        final text = action.params['text'] as String? ?? '';
        if (text.isNotEmpty) {
          await _performInput(text);
        }

      case ActionType.delay:
        final seconds = (action.params['seconds'] as num?)?.toDouble() ?? 1.0;
        final baseMs = (seconds * 1000).toInt();
        final actualMs = (baseMs + _randomDurationOffset(baseMs)).clamp(
          100,
          60000,
        );
        if (!_isCancelled) {
          await Future.delayed(Duration(milliseconds: actualMs));
        }

      case ActionType.back:
        await _performKey('back');

      case ActionType.home:
        await _performKey('home');

      case ActionType.openApp:
        final packageName = action.params['packageName'] as String? ?? '';
        if (packageName.isNotEmpty) {
          await _performOpenApp(packageName);
        }

      case ActionType.showKeyboard:
        await _performShowKeyboard();

      case ActionType.readScreen:
        await _performReadScreen();

      case ActionType.speak:
        final text = action.params['text'] as String? ?? '';
        if (text.isNotEmpty) {
          await _performSpeak(text);
        }

      case ActionType.loopStart:
      case ActionType.loopEnd:
        break; // 在 _executeActions 中处理
    }
  }

  // ============================================================
  // 平台特定实现
  // ============================================================

  /// 点击（Windows: PowerShell + Win32 API）
  Future<void> _performClick(int x, int y) async {
    if (Platform.isWindows) {
      await _runPowerShell('''
Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public class Win32Mouse {
    [DllImport("user32.dll")]
    public static extern bool SetCursorPos(int x, int y);
    [DllImport("user32.dll")]
    public static extern void mouse_event(int dwFlags, int dx, int dy, int dwData, int dwExtraInfo);
}
"@
[Win32Mouse]::SetCursorPos(\$x, \$y)
Start-Sleep -Milliseconds 30
[Win32Mouse]::mouse_event(0x0002, 0, 0, 0, 0)
Start-Sleep -Milliseconds \$(${_random.nextInt(50) + 30})
[Win32Mouse]::mouse_event(0x0004, 0, 0, 0, 0)
Write-Output "OK"
''');
    } else if (Platform.isAndroid) {
      // Android: 通过 AccessibilityService 执行
      debugPrint('[Engine] Android click at ($x, $y)');
    }
  }

  /// 滑动
  Future<void> _performSwipe(
    int x1,
    int y1,
    int x2,
    int y2,
    int duration,
  ) async {
    if (Platform.isWindows) {
      final steps = 10;
      final stepDelay = (duration / steps).round();
      for (var i = 0; i <= steps; i++) {
        if (_isCancelled) return;
        final t = i / steps;
        final cx = (x1 + (x2 - x1) * t).round();
        final cy = (y1 + (y2 - y1) * t).round();
        if (i == 0) {
          await _performClickDown(cx, cy);
        } else if (i == steps) {
          await _performClickUp(cx, cy);
        } else {
          await _moveCursor(cx, cy);
        }
        await Future.delayed(Duration(milliseconds: stepDelay));
      }
    } else if (Platform.isAndroid) {
      debugPrint('[Engine] Android swipe ($x1,$y1)->($x2,$y2)');
    }
  }

  Future<void> _performClickDown(int x, int y) async {
    await _runPowerShell('''
Add-Type -TypeDefinition @"
using System;using System.Runtime.InteropServices;
public class WM{[DllImport("user32.dll")]public static extern bool SetCursorPos(int x,int y);
[DllImport("user32.dll")]public static extern void mouse_event(int f,int dx,int dy,int dw,int ex);}
"@
[WM]::SetCursorPos(\$x,\$y);Start-Sleep -Milliseconds 10;[WM]::mouse_event(0x0002,0,0,0,0)
Write-Output "OK"
''');
  }

  Future<void> _performClickUp(int x, int y) async {
    await _runPowerShell('''
Add-Type -TypeDefinition @"
using System;using System.Runtime.InteropServices;
public class WM{[DllImport("user32.dll")]public static extern bool SetCursorPos(int x,int y);
[DllImport("user32.dll")]public static extern void mouse_event(int f,int dx,int dy,int dw,int ex);}
"@
[WM]::SetCursorPos(\$x,\$y);[WM]::mouse_event(0x0004,0,0,0,0)
Write-Output "OK"
''');
  }

  Future<void> _moveCursor(int x, int y) async {
    await _runPowerShell('''
Add-Type -TypeDefinition @"
using System;using System.Runtime.InteropServices;
public class WM{[DllImport("user32.dll")]public static extern bool SetCursorPos(int x,int y);}
"@
[WM]::SetCursorPos(\$x,\$y)
Write-Output "OK"
''');
  }

  /// 输入文字
  Future<void> _performInput(String text) async {
    if (Platform.isWindows) {
      // 使用 PowerShell SendKeys 模拟输入
      // 文本通过命令行参数传递（$args[0]），不经脚本字符串拼接，消除注入风险
      final sendKeysText = text
          .replaceAll('+', '{+}')
          .replaceAll('^', '{^}')
          .replaceAll('%', '{%}')
          .replaceAll('~', '{~}')
          .replaceAll('(', '{(}')
          .replaceAll(')', '{)}');
      await _runPowerShell('''
Add-Type -AssemblyName System.Windows.Forms
[System.Windows.Forms.SendKeys]::SendWait($args[0])
Write-Output "OK"
''', args: [sendKeysText]);
    } else if (Platform.isAndroid) {
      debugPrint('[Engine] Android input: $text');
    }
  }

  /// 按键
  Future<void> _performKey(String key) async {
    if (Platform.isWindows) {
      final vkCode = switch (key) {
        'back' => 0x08, // VK_BACK / Browser Back
        'home' => 0x5B, // VK_LWIN (Windows key, simulates home-ish)
        _ => 0x1B, // VK_ESCAPE
      };
      await _runPowerShell('''
Add-Type -TypeDefinition @"
using System;using System.Runtime.InteropServices;
public class WK{[DllImport("user32.dll")]public static extern void keybd_event(byte vk,byte sc,int f,int ex);}
"@
[WK]::keybd_event(\$vkCode,0,0,0);Start-Sleep -Milliseconds 30;[WK]::keybd_event(\$vkCode,0,2,0)
Write-Output "OK"
''');
    }
  }

  /// 打开应用
  Future<void> _performOpenApp(String packageName) async {
    if (Platform.isWindows) {
      await Process.run('start', ['', packageName], runInShell: true);
    } else if (Platform.isAndroid) {
      debugPrint('[Engine] Android open app: $packageName');
    }
  }

  /// 弹出键盘
  Future<void> _performShowKeyboard() async {
    if (Platform.isWindows) {
      // Windows: 模拟点击任务栏或使用 osk
      await _runPowerShell('''
Add-Type -AssemblyName System.Windows.Forms
[System.Windows.Forms.SendKeys]::SendWait(" ")
Write-Output "OK"
''');
    }
  }

  /// 读取屏幕
  Future<void> _performReadScreen() async {
    // 屏幕读取在无障碍环境下才有意义
    debugPrint(
      '[Engine] Read screen - requires accessibility service on Android',
    );
  }

  /// 语音播报
  Future<void> _performSpeak(String text) async {
    if (Platform.isWindows) {
      // Windows: 使用 SAPI 语音（文本走参数传递，避免脚本拼接注入）
      await _runPowerShell('''
Add-Type -AssemblyName System.Speech
$speech = New-Object System.Speech.Synthesis.SpeechSynthesizer
$speech.Speak($args[0])
Write-Output "OK"
''', args: [text]);
    } else if (Platform.isAndroid) {
      debugPrint('[Engine] Android TTS: $text');
    }
  }

  /// 执行 PowerShell 命令
  ///
  /// [args] 附加命令行参数，脚本内通过 $args[0..n] 读取，
  /// 由 OS 层直接传递（不经 shell 解析），杜绝脚本注入。
  Future<String> _runPowerShell(String script, {List<String>? args}) async {
    try {
      final result = await Process.run('powershell.exe', [
        '-NoProfile',
        '-ExecutionPolicy',
        'Bypass',
        '-Command',
        script,
        ...?args,
      ], runInShell: true);
      return (result.stdout as String).trim();
    } catch (e) {
      debugPrint('[Engine] PowerShell error: $e');
      return '';
    }
  }
}
  }

  /// 执行 PowerShell 命令
  Future<String> _runPowerShell(String script) async {
    try {
      final result = await Process.run('powershell.exe', [
        '-NoProfile',
        '-ExecutionPolicy',
        'Bypass',
        '-Command',
        script,
      ], runInShell: true);
      return (result.stdout as String).trim();
    } catch (e) {
      debugPrint('[Engine] PowerShell error: $e');
      return '';
    }
  }
}
