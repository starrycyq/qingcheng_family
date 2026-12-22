import 'native_channel.dart';

/// 存储清理
class StorageCleaner {
  StorageCleaner._();

  /// 清理所有应用缓存
  /// 返回释放的字节数
  static Future<CleanResult> cleanCache() async {
    final result = await NativeChannel.invoke<Map<dynamic, dynamic>>('cleanCache');
    if (result != null) {
      return CleanResult(
        freedBytes: (result['freedBytes'] as num?)?.toInt() ?? 0,
        success: result['success'] as bool? ?? false,
        message: result['message'] as String? ?? '',
      );
    }
    return CleanResult(freedBytes: 0, success: false, message: '原生桥接不可用');
  }

  /// 扫描大文件（>50MB）
  static Future<List<FileItem>> scanLargeFiles() async {
    final result = await NativeChannel.invoke<List<dynamic>>('scanLargeFiles');
    if (result != null) {
      return result
          .map((e) => FileItem.fromMap((e as Map<dynamic, dynamic>).cast<String, dynamic>()))
          .toList();
    }
    return [];
  }

  /// 删除指定文件
  /// 返回释放的字节数
  static Future<int> deleteFiles(List<String> paths) async {
    final result = await NativeChannel.invoke<int>('deleteFiles', {
      'paths': paths,
    });
    return result ?? 0;
  }

  /// 扫描重复图片
  static Future<List<DuplicateGroup>> scanDuplicates() async {
    final result = await NativeChannel.invoke<List<dynamic>>('scanDuplicates');
    if (result != null) {
      return result
          .map((e) => DuplicateGroup.fromMap((e as Map<dynamic, dynamic>).cast<String, dynamic>()))
          .toList();
    }
    return [];
  }

  /// 清理临时文件
  static Future<CleanResult> cleanTempFiles() async {
    final result = await NativeChannel.invoke<Map<dynamic, dynamic>>('cleanTempFiles');
    if (result != null) {
      return CleanResult(
        freedBytes: (result['freedBytes'] as num?)?.toInt() ?? 0,
        success: result['success'] as bool? ?? false,
        message: result['message'] as String? ?? '',
      );
    }
    return CleanResult(freedBytes: 0, success: false, message: '原生桥接不可用');
  }

  /// 获取存储概览
  static Future<StorageOverview> getStorageOverview() async {
    final result = await NativeChannel.invoke<Map<dynamic, dynamic>>('getStorageOverview');
    if (result != null) {
      return StorageOverview.fromMap(result.cast<String, dynamic>());
    }
    return StorageOverview.empty();
  }
}

/// 清理结果
class CleanResult {
  final int freedBytes;
  final bool success;
  final String message;

  const CleanResult({
    required this.freedBytes,
    required this.success,
    this.message = '',
  });
}

/// 文件项
class FileItem {
  final String name;
  final String path;
  final int sizeBytes;
  final int lastModified;

  const FileItem({
    required this.name,
    required this.path,
    this.sizeBytes = 0,
    this.lastModified = 0,
  });

  factory FileItem.fromMap(Map<String, dynamic> map) {
    return FileItem(
      name: map['name'] as String? ?? '',
      path: map['path'] as String? ?? '',
      sizeBytes: (map['sizeBytes'] as num?)?.toInt() ?? 0,
      lastModified: (map['lastModified'] as num?)?.toInt() ?? 0,
    );
  }
}

/// 重复文件组
class DuplicateGroup {
  final List<String> files;
  final int sizeBytes;

  const DuplicateGroup({
    required this.files,
    this.sizeBytes = 0,
  });

  factory DuplicateGroup.fromMap(Map<String, dynamic> map) {
    final files = (map['files'] as List<dynamic>?)?.cast<String>() ?? [];
    return DuplicateGroup(
      files: files,
      sizeBytes: (map['sizeBytes'] as num?)?.toInt() ?? 0,
    );
  }
}

/// 存储概览
class StorageOverview {
  final int totalBytes;
  final int usedBytes;
  final int freeBytes;
  final int cacheBytes;
  final int largeFileBytes;

  const StorageOverview({
    this.totalBytes = 0,
    this.usedBytes = 0,
    this.freeBytes = 0,
    this.cacheBytes = 0,
    this.largeFileBytes = 0,
  });

  factory StorageOverview.fromMap(Map<String, dynamic> map) {
    return StorageOverview(
      totalBytes: (map['totalBytes'] as num?)?.toInt() ?? 0,
      usedBytes: (map['usedBytes'] as num?)?.toInt() ?? 0,
      freeBytes: (map['freeBytes'] as num?)?.toInt() ?? 0,
      cacheBytes: (map['cacheBytes'] as num?)?.toInt() ?? 0,
      largeFileBytes: (map['largeFileBytes'] as num?)?.toInt() ?? 0,
    );
  }

  factory StorageOverview.empty() => const StorageOverview();
}