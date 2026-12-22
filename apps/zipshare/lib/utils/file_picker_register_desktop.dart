/// file_picker 平台注册 - 桌面版本
///
/// file_picker 8.0.7 在桌面平台（Windows/Linux/macOS）上不会自动注册
/// 平台实现，需要手动调用 registerWith() 初始化 FilePicker.platform。
/// 不注册会导致访问 FilePicker.platform 时抛出 LateInitializationError。
///
/// 此文件通过条件导入 (dart.library.ffi) 仅在桌面平台被导入，
/// 因此直接导入内部实现文件是安全的。
library;

import 'dart:io';

// ignore: implementation_imports
import 'package:file_picker/src/windows/file_picker_windows.dart';
import 'package:flutter/foundation.dart';

void registerFilePicker() {
  try {
    if (Platform.isWindows) {
      FilePickerWindows.registerWith();
      debugPrint('[zipshare] file_picker Windows 平台已注册');
    }
  } catch (e) {
    debugPrint('[zipshare] file_picker 平台注册失败: $e');
  }
}
