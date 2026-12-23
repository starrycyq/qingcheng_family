import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

import '../server/file_server.dart';
import '../web/web_page.dart';

/// 文件传输助手状态
class FileTransferState extends ChangeNotifier {
  final FileServer _server = FileServer(webPageProvider: webTransferPage);

  Directory? _sendDir;
  Directory? _receivedDir;
  String _serverAddress = '';
  bool _running = false;

  List<Map<String, dynamic>> _receivedFiles = [];
  List<Map<String, dynamic>> _sendFiles = [];

  Directory get sendDir => _sendDir ?? Directory('');
  Directory get receivedDir => _receivedDir ?? Directory('');
  String get serverAddress => _serverAddress;
  bool get isRunning => _running;
  List<Map<String, dynamic>> get receivedFiles => List.unmodifiable(_receivedFiles);
  List<Map<String, dynamic>> get sendFiles => List.unmodifiable(_sendFiles);

  Timer? _pollTimer;

  Future<void> init() async {
    await _initDirs();
    _server.sendDir = _sendDir!;
    _server.receivedDir = _receivedDir!;
    await _server.start();
    _serverAddress = _server.address;
    _running = _server.isRunning;
    await refresh();
    notifyListeners();
    // 轮询：每 2 秒刷新一次，检测电脑端上传的新文件
    _pollTimer = Timer.periodic(const Duration(seconds: 2), (_) => refresh());
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _initDirs() async {
    String? storageRoot;
    try {
      final dirs = await getExternalStorageDirectories();
      if (dirs != null && dirs.isNotEmpty) {
        final path = dirs.first.path;
        final idx = path.indexOf('/Android/data/');
        storageRoot = idx >= 0 ? path.substring(0, idx) : path;
      }
    } catch (e) {
      debugPrint('[filetransfer] getExternalStorageDirectories 失败: $e');
    }

    String base;
    if (storageRoot != null && storageRoot.isNotEmpty) {
      base = '$storageRoot/Android/media/com.qingcheng.filetransfer';
    } else {
      final doc = await getApplicationDocumentsDirectory();
      base = p.join(doc.path, 'filetransfer');
    }

    _sendDir = Directory('$base/send');
    _receivedDir = Directory('$base/received');
    _sendDir!.createSync(recursive: true);
    _receivedDir!.createSync(recursive: true);
  }

  Future<void> refresh() async {
    _receivedFiles = _listFiles(_receivedDir!);
    _sendFiles = _listFiles(_sendDir!);
    notifyListeners();
  }

  List<Map<String, dynamic>> _listFiles(Directory dir) {
    final out = <Map<String, dynamic>>[];
    if (!dir.existsSync()) return out;
    final entities = dir.listSync().whereType<File>();
    for (final f in entities) {
      final stat = f.statSync();
      out.add({
        'name': p.basename(f.path),
        'path': f.path,
        'size': stat.size,
        'mtime': stat.modified.millisecondsSinceEpoch,
      });
    }
    out.sort((a, b) => (b['mtime'] as int).compareTo(a['mtime'] as int));
    return out;
  }

  /// 手机选文件放入发送区（复制到 send 目录）
  Future<void> pickAndSendFiles() async {
    final result = await FilePicker.platform.pickFiles(allowMultiple: true);
    if (result == null || result.files.isEmpty) return;
    for (final file in result.files) {
      if (file.path == null) continue;
      final src = File(file.path!);
      final destName = _uniqueName(sendDir, file.name);
      final dest = File(p.join(sendDir.path, destName));
      try {
        await src.copy(dest.path);
      } catch (e) {
        debugPrint('[filetransfer] 复制文件失败 ${file.name}: $e');
      }
    }
    await refresh();
  }

  String _uniqueName(Directory dir, String name) {
    var candidate = name;
    var i = 1;
    while (File(p.join(dir.path, candidate)).existsSync()) {
      final ext = p.extension(name);
      final base = name.substring(0, name.length - ext.length);
      candidate = '$base ($i)$ext';
      i++;
    }
    return candidate;
  }

  Future<void> removeSendFile(String name) async {
    final f = File(p.join(sendDir.path, name));
    try {
      await f.delete();
    } catch (_) {}
    await refresh();
  }

  Future<void> clearSend() async {
    for (final f in sendDir.listSync().whereType<File>()) {
      try {
        await f.delete();
      } catch (_) {}
    }
    await refresh();
  }

  Future<void> deleteReceived(String name) async {
    final f = File(p.join(receivedDir.path, name));
    try {
      await f.delete();
    } catch (_) {}
    await refresh();
  }

  Future<void> shareReceived(String name) async {
    final f = File(p.join(receivedDir.path, name));
    if (!f.existsSync()) return;
    await Share.shareXFiles([XFile(f.path)]);
  }

  /// 在系统文件管理器中打开目录（Android intent）
  Future<void> openInFilesApp() async {
    await _openPathInFilesApp(sendDir.path);
  }

  Future<void> openReceivedInFilesApp() async {
    await _openPathInFilesApp(receivedDir.path);
  }

  /// 用 Android intent 打开文件管理器到指定目录
  Future<void> _openPathInFilesApp(String path) async {
    const platform = MethodChannel('com.qingcheng.filetransfer/files');
    try {
      await platform.invokeMethod('openPath', {'path': path});
    } on PlatformException catch (e) {
      debugPrint('[filetransfer] 打开目录失败: ${e.message}');
      // 回退：分享路径
      await Share.share(path, subject: '目录路径');
    }
  }

  /// 用系统查看器打开文件（预览）
  Future<void> openFile(String dir, String name) async {
    final filePath = p.join(dir, name);
    const platform = MethodChannel('com.qingcheng.filetransfer/files');
    try {
      await platform.invokeMethod('openFile', {'path': filePath});
    } on PlatformException catch (e) {
      debugPrint('[filetransfer] 打开文件失败: ${e.message}');
      await Share.shareXFiles([XFile(filePath)]);
    }
  }
}
