import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

/// 探针日志系统
///
/// 三路输出，一行日志同时：
/// 1. debugPrint → logcat（adb logcat -s flutter 可过滤）
/// 2. 内存 ring buffer → UI 日志面板实时滚动
/// 3. 本地文件 probe_log.txt（外部存储目录，可 pull 下来分析）
class ProbeLog extends ChangeNotifier {
  ProbeLog._() {
    _loop = Timer.periodic(const Duration(milliseconds: 100), (t) {
      if (_dirty) {
        _dirty = false;
        notifyListeners();
      }
    });
  }

  static final ProbeLog instance = ProbeLog._();

  Timer? _loop;

  final List<String> _lines = [];
  final int _maxLines = 2000;

  /// 自增步骤号，串联一次测试的日志
  int _step = 0;

  bool _dirty = false;

  IOSink? _fileSink;
  int _fileCount = 0;

  List<String> get lines => List.unmodifiable(_lines);

  String _ts() {
    final now = DateTime.now();
    final ms = now.millisecond.toString().padLeft(3, '0');
    return '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}:'
        '${now.second.toString().padLeft(2, '0')}.$ms';
  }

  /// 核心日志方法
  void log(String tag, String msg) {
    _step++;
    final line = '[${_ts()}] #$_step [$tag] $msg';
    debugPrint('[PROBE] $line');

    _lines.add(line);
    if (_lines.length > _maxLines) {
      _lines.removeRange(0, _lines.length - _maxLines);
    }
    _dirty = true;

    _fileSink?.writeln(line);
    _fileCount++;
    if (_fileCount % 50 == 0) {
      _fileSink?.flush();
    }
  }

  /// 带耗时打点：包装一段异步操作，前后各打一条日志
  Future<T> timed<T>(String tag, String desc, Future<T> Function() action,
      {String? resultSummary}) async {
    final sw = Stopwatch()..start();
    log(tag, '▶ $desc 开始');
    try {
      final result = await action();
      sw.stop();
      final extra = resultSummary != null ? ' | $resultSummary' : '';
      log(tag, '✅ $desc 完成 耗时=${sw.elapsedMilliseconds}ms$extra');
      return result;
    } catch (e, st) {
      sw.stop();
      log(tag, '❌ $desc 失败 耗时=${sw.elapsedMilliseconds}ms 异常=$e');
      log(tag, '   堆栈: ${st.toString().split('\n').take(3).join(' | ')}');
      rethrow;
    }
  }

  /// 同步版带耗时打点
  T timedSync<T>(String tag, String desc, T Function() action) {
    final sw = Stopwatch()..start();
    log(tag, '▶ $desc 开始');
    try {
      final result = action();
      sw.stop();
      log(tag, '✅ $desc 完成 耗时=${sw.elapsedMilliseconds}ms');
      return result;
    } catch (e, st) {
      sw.stop();
      log(tag, '❌ $desc 失败 耗时=${sw.elapsedMilliseconds}ms 异常=$e');
      log(tag, '   堆栈: ${st.toString().split('\n').take(3).join(' | ')}');
      rethrow;
    }
  }

  /// 开启文件日志（外部存储目录 probe_log.txt）
  Future<void> enableFileLog() async {
    try {
      final dir = await getExternalStorageDirectory();
      if (dir == null) {
        log('LOG', '外部存储目录不可用，文件日志未开启');
        return;
      }
      final file = File('${dir.path}/probe_log.txt');
      _fileSink = file.openWrite(mode: FileMode.append);
      _fileSink?.writeln('');
      _fileSink?.writeln('===== 探针日志 ${DateTime.now().toIso8601String()} =====');
      log('LOG', '文件日志已开启: ${file.path}');
    } catch (e) {
      log('LOG', '文件日志开启失败: $e');
    }
  }

  void clear() {
    _lines.clear();
    _step = 0;
    _dirty = true;
  }

  @override
  void dispose() {
    _loop?.cancel();
    _fileSink?.flush();
    _fileSink?.close();
    super.dispose();
  }
}
