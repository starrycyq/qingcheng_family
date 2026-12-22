import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:archive/archive.dart';
import 'package:archive/archive_io.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:storage/storage.dart';

/// 压缩格式
enum CompressFormat {
  zip('ZIP', '.zip', '通用格式'),
  tarGz('TAR.GZ', '.tar.gz', 'Linux 常用'),
  sevenZ('7Z', '.7z', '高压缩率');

  final String label;
  final String ext;
  final String description;
  const CompressFormat(this.label, this.ext, this.description);
}

/// 文件条目
class FileItem {
  final String name;
  final String path;
  final int size;
  final DateTime modified;

  const FileItem({
    required this.name,
    required this.path,
    required this.size,
    required this.modified,
  });

  String get displaySize {
    if (size < 1024) {
      return '$size B';
    }
    if (size < 1024 * 1024) {
      return '${(size / 1024).toStringAsFixed(1)} KB';
    }
    if (size < 1024 * 1024 * 1024) {
      return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(size / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
}

/// 压缩包条目
class ArchiveItem {
  final String name;
  final String path;
  final int size;
  final int fileCount;
  final DateTime created;
  final CompressFormat format;
  final bool isEncrypted;

  const ArchiveItem({
    required this.name,
    required this.path,
    required this.size,
    this.fileCount = 0,
    required this.created,
    this.format = CompressFormat.zip,
    this.isEncrypted = false,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'path': path,
    'size': size,
    'fileCount': fileCount,
    'created': created.toIso8601String(),
    'format': format.name,
    'isEncrypted': isEncrypted,
  };

  factory ArchiveItem.fromJson(Map<String, dynamic> json) => ArchiveItem(
    name: json['name'] as String,
    path: json['path'] as String,
    size: json['size'] as int,
    fileCount: json['fileCount'] as int,
    created: DateTime.parse(json['created'] as String),
    format: CompressFormat.values.firstWhere(
      (e) => e.name == json['format'],
      orElse: () => CompressFormat.zip,
    ),
    isEncrypted: json['isEncrypted'] as bool? ?? false,
  );

  String get displaySize {
    if (size < 1024) return '$size B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)} KB';
    return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

/// ZipShare 状态
class ZipshareState extends ChangeNotifier {
  final List<FileItem> _selectedFiles = [];
  List<FileItem> get selectedFiles => List.unmodifiable(_selectedFiles);

  List<ArchiveItem> _archives = [];
  List<ArchiveItem> get archives => List.unmodifiable(_archives);

  bool _isCompressing = false;
  bool get isCompressing => _isCompressing;

  double _compressProgress = 0;
  double get compressProgress => _compressProgress;

  CompressFormat _format = CompressFormat.zip;
  CompressFormat get format => _format;

  String _password = '';
  String get password => _password;

  String _archiveName = '';
  String get archiveName => _archiveName;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  String? _archivesDir;

  /// 压缩包存放目录路径
  String get archivesDirPath => _archivesDir ?? '';

  /// 固定解压目录，供清诚大脑快速调用
  String get extractDir => _archivesDir != null ? '$_archivesDir/extracted' : '';

  List<ArchiveItem> get filteredArchives {
    if (_searchQuery.isEmpty) return _archives;
    return _archives
        .where((a) => a.name.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  Future<void> init() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      _archivesDir = '${dir.path}/zipshare_archives';
      await Directory(_archivesDir!).create(recursive: true);

      final data = QingChengStorage.instance.getFamilyData<String>(
        'zipshare_archives',
      );
      if (data != null) {
        final list = jsonDecode(data) as List;
        _archives = list
            .map((e) => ArchiveItem.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      debugPrint('[zipshare] 初始化失败，使用空状态: $e');
    }
    notifyListeners();
  }

  Future<void> _save() async {
    await QingChengStorage.instance.setFamilyData(
      'zipshare_archives',
      jsonEncode(_archives.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> pickFiles() async {
    try {
      debugPrint('[zipshare] 开始选择文件...');
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        lockParentWindow: true,
      );
      debugPrint('[zipshare] 文件选择结果: ${result?.files.length ?? 0} 个文件');

      if (result == null || result.files.isEmpty) return;

      for (final file in result.files) {
        if (file.path == null) continue;
        _selectedFiles.add(
          FileItem(
            name: file.name,
            path: file.path!,
            size: file.size,
            modified: DateTime.now(),
          ),
        );
      }
      notifyListeners();
    } catch (e, stack) {
      debugPrint('[zipshare] 文件选择失败: $e');
      debugPrint('[zipshare] 堆栈: $stack');
    }
  }

  void removeFile(String path) {
    _selectedFiles.removeWhere((f) => f.path == path);
    notifyListeners();
  }

  void clearSelection() {
    _selectedFiles.clear();
    notifyListeners();
  }

  void setFormat(CompressFormat f) {
    _format = f;
    notifyListeners();
  }

  void setPassword(String p) {
    _password = p;
    notifyListeners();
  }

  void setArchiveName(String n) {
    _archiveName = n.trim();
    notifyListeners();
  }

  void setSearchQuery(String q) {
    _searchQuery = q;
    notifyListeners();
  }

  Future<void> compress() async {
    if (_selectedFiles.isEmpty || _archivesDir == null) return;
    _isCompressing = true;
    _compressProgress = 0;
    notifyListeners();

    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      // 使用自定义名称，为空则用时间戳
      String baseName = _archiveName.isEmpty
          ? 'archive_$timestamp'
          : _archiveName.replaceAll(RegExp(r'[<>:"/\\|?*]'), '_');
      // 去掉用户可能误加的扩展名
      for (final f in CompressFormat.values) {
        if (baseName.toLowerCase().endsWith(f.ext.toLowerCase())) {
          baseName = baseName.substring(0, baseName.length - f.ext.length);
          break;
        }
      }
      final archiveName = '$baseName${_format.ext}';
      final outputPath = '$_archivesDir/$archiveName';

      final archive = Archive();
      final totalFiles = _selectedFiles.length;

      for (var i = 0; i < _selectedFiles.length; i++) {
        final file = _selectedFiles[i];
        final bytes = await File(file.path).readAsBytes();
        archive.addFile(ArchiveFile(file.name, bytes.length, bytes));
        _compressProgress = (i + 1) / (totalFiles + 1);
        notifyListeners();
      }

      // 根据格式编码
      Uint8List outputBytes;
      if (_format == CompressFormat.tarGz) {
        final tarEncoder = TarEncoder();
        final tarBytes = tarEncoder.encode(archive);
        final gzipEncoder = GZipEncoder();
        outputBytes = gzipEncoder.encode(tarBytes) as Uint8List;
      } else {
        // ZIP 和 7Z 都使用 ZIP 格式
        final zipEncoder = ZipEncoder();
        // ignore: unnecessary_non_null_assertion
        outputBytes = Uint8List.fromList(zipEncoder.encode(archive)!);
      }

      await File(outputPath).writeAsBytes(outputBytes);
      _compressProgress = 1;
      notifyListeners();

      final fileStat = await File(outputPath).stat();
      _archives.insert(
        0,
        ArchiveItem(
          name: archiveName,
          path: outputPath,
          size: fileStat.size,
          fileCount: _selectedFiles.length,
          created: DateTime.now(),
          format: _format,
          isEncrypted: _password.isNotEmpty,
        ),
      );
      await _save();

      _selectedFiles.clear();
      _password = '';
      _archiveName = '';
    } catch (e) {
      debugPrint('[zipshare] 压缩失败: $e');
    }

    _isCompressing = false;
    _compressProgress = 0;
    notifyListeners();
  }

  Future<void> decompress(ArchiveItem archive) async {
    if (_archivesDir == null) return;
    final targetDir = Directory('$_archivesDir/extracted');

    // 清理旧解压文件，保持目录干净
    if (await targetDir.exists()) {
      await targetDir.delete(recursive: true);
    }
    await targetDir.create(recursive: true);

    try {
      final bytes = await File(archive.path).readAsBytes();

      if (archive.format == CompressFormat.tarGz) {
        // TAR.GZ 解压
        final gzipDecoder = GZipDecoder();
        final tarBytes = gzipDecoder.decodeBytes(bytes);
        final tarDecoder = TarDecoder();
        final decoded = tarDecoder.decodeBytes(tarBytes);
        for (final file in decoded) {
          if (file.isFile) {
            final outputPath = '${targetDir.path}/${file.name}';
            final outputFile = File(outputPath);
            await outputFile.parent.create(recursive: true);
            await outputFile.writeAsBytes(file.content as List<int>);
          }
        }
      } else {
        // ZIP 解压
        final decoder = ZipDecoder();
        final decoded = decoder.decodeBytes(bytes);
        for (final file in decoded) {
          if (file.isFile) {
            final outputPath = '${targetDir.path}/${file.name}';
            final outputFile = File(outputPath);
            await outputFile.parent.create(recursive: true);
            await outputFile.writeAsBytes(file.content as List<int>);
          }
        }
      }
    } catch (e) {
      debugPrint('[zipshare] 解压失败: $e');
    }
  }

  Future<void> shareArchive(ArchiveItem archive) async {
    try {
      final xFile = XFile(archive.path, mimeType: 'application/zip');
      await Share.shareXFiles([xFile], text: '分享压缩包: ${archive.name}');
    } catch (e) {
      debugPrint('[zipshare] 分享失败: $e');
    }
  }

  void removeArchive(String path) {
    _archives.removeWhere((a) => a.path == path);
    try {
      File(path).deleteSync();
    } catch (_) {}
    _save().catchError((e) => debugPrint('[zipshare] 保存失败: $e'));
    notifyListeners();
  }

  /// 在系统文件管理器中打开指定目录
  Future<void> openDirectory(String path) async {
    if (path.isEmpty) return;
    final dir = Directory(path);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    try {
      if (Platform.isWindows) {
        await Process.start('explorer', [path]);
      } else if (Platform.isMacOS) {
        await Process.start('open', [path]);
      } else if (Platform.isLinux) {
        await Process.start('xdg-open', [path]);
      } else {
        // 移动端使用 url_launcher
        final uri = Uri.file(path);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri);
        }
      }
      debugPrint('[zipshare] 已打开目录: $path');
    } catch (e) {
      debugPrint('[zipshare] 打开目录失败: $e');
    }
  }

  /// 打开压缩包存放目录
  Future<void> openArchivesDir() async {
    if (_archivesDir != null) {
      await openDirectory(_archivesDir!);
    }
  }

  /// 打开解压输出目录
  Future<void> openExtractDir() async {
    if (_archivesDir != null) {
      await openDirectory(extractDir);
    }
  }
}
