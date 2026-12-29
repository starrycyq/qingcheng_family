import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:io';
import 'dart:math';
import 'dart:convert';

/// 数据隔离范围
enum DataScope { private, shared, public }

/// 清诚统一存储层
class QingChengStorage {
  QingChengStorage._();

  static const _familyBoxName = 'qingcheng_family';

  static QingChengStorage? _instance;
  static QingChengStorage get instance => _instance ??= QingChengStorage._();

  SharedPreferences? _prefs;
  Box<dynamic>? _familyBox;
  Directory? _familyDir;
  bool _initialized = false;

  String _currentAppId = '';

  static const _hiveKeyName = 'qingcheng_hive_key';

  /// 初始化
  Future<void> init({String? encryptionKey}) async {
    if (_initialized) return;

    _prefs = await SharedPreferences.getInstance();

    try {
      await Hive.initFlutter();

      String? key = encryptionKey;
      if (key == null) {
        // 优先从安全存储读取（Android Keystore / iOS Keychain），
        // 避免加密密钥明文落在 SharedPreferences XML 中。
        try {
          key = await FlutterSecureStorage().read(key: _hiveKeyName);
        } catch (e) {
          debugPrint('[QingChengStorage] 安全存储不可用，回退 SharedPreferences: $e');
          key = null;
        }
      }
      if (key == null) {
        key = _prefs?.getString(_hiveKeyName);
      }
      if (key == null) {
        key = _generateKey();
        try {
          await FlutterSecureStorage().write(key: _hiveKeyName, value: key);
        } catch (e) {
          // 安全存储不可用（桌面/测试环境）时回退 SharedPreferences，保证可用
          debugPrint('[QingChengStorage] 安全存储写入失败，回退 SharedPreferences: $e');
          await _prefs?.setString(_hiveKeyName, key);
        }
      }

      // key 是 _generateKey 生成的 base64Url 字符串，必须 decode 成 32 字节才能用。
      // 之前直接传 key.codeUnits（UTF-16 code units）导致 openBox 必然失败，
      // 且被 catch 静默吞掉——整个家族的 Hive familyBox 从未打开过。
      final keyBytes = base64Url.decode(key);
      _familyBox = await Hive.openBox(
        _familyBoxName,
        encryptionCipher: HiveAesCipher(keyBytes),
      );
    } catch (e) {
      debugPrint('[QingChengStorage] Hive 初始化失败，familyBox 不可用: $e');
      _familyBox = null;
    }

    try {
      final appDir = await getApplicationDocumentsDirectory();
      _familyDir = Directory(p.join(appDir.path, 'family'));
      if (!_familyDir!.existsSync()) {
        _familyDir!.createSync(recursive: true);
      }
    } catch (e) {
      debugPrint('[QingChengStorage] 文件系统目录初始化失败（测试环境正常）: $e');
      _familyDir = null;
    }

    _initialized = true;
  }

  void setCurrentAppId(String appId) {
    _currentAppId = appId;
  }

  String? getConfig(String key) => _prefs?.getString(key);

  Future<bool> setConfig(String key, String value) async {
    return await _prefs?.setString(key, value) ?? false;
  }

  Future<bool> removeConfig(String key) async {
    return await _prefs?.remove(key) ?? false;
  }

  /// 获取启动参数（跨应用打开时传递的参数）
  ///
  /// 读取后自动删除，避免重复消费。
  Future<Map<String, dynamic>?> getLaunchParams() async {
    final raw = _prefs?.getString('app_launch_intent');
    if (raw == null) return null;
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      await _prefs?.remove('app_launch_intent');
      return data;
    } catch (e) {
      debugPrint('[QingChengStorage] 解析启动参数失败: $e');
      return null;
    }
  }

  String? getApiKey(String provider) =>
      _familyBox?.get('api_key_$provider') as String?;

  Future<void> setApiKey(String provider, String key) async {
    if (_familyBox == null) {
      debugPrint('[QingChengStorage] setApiKey 被忽略：Hive 未初始化（密钥可能已丢失）');
      return;
    }
    await _familyBox!.put('api_key_$provider', key);
  }

  T? getFamilyData<T>(String key) => _familyBox?.get(key) as T?;

  Future<void> setFamilyData<T>(String key, T value) {
    return _familyBox?.put(key, value) ?? Future.value();
  }

  Map<String, dynamic> getAllFamilyData() {
    final data = <String, dynamic>{};
    if (_familyBox != null) {
      for (final key in _familyBox!.keys) {
        data[key.toString()] = _familyBox!.get(key);
      }
    }
    return data;
  }

  /// 权限检查
  bool canAccess(String appId, String key, DataScope scope) {
    switch (scope) {
      case DataScope.private:
        return appId == _currentAppId;
      case DataScope.shared:
        return _isFamilyMember(appId);
      case DataScope.public:
        return true;
    }
  }

  bool _isFamilyMember(String appId) {
    // 家族成员 = 各 App 的真实 applicationId（与 android/app/build.gradle 一致）
    const familyApps = [
      'com.qingcheng.brain',
      'com.qingcheng.aiya',
      'com.preboot.preboot',
      'com.qingcheng.calendar',
      'com.qingcheng.health',
      'com.qingcheng.myphone',
      'com.qingcheng.notes',
      'com.qingcheng.quicksearch',
      'com.qingcheng.shisheng',
      'com.qingcheng.snowwhite',
      'com.qingcheng.suiyinzi',
      'com.qingcheng.superexecutor',
      'com.qingcheng.translate',
      'com.qingcheng.worktimer',
      'com.qingcheng.zipshare',
      'com.qingcheng.filetransfer',
    ];
    return familyApps.contains(appId);
  }

  String _generateKey() {
    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    return base64Url.encode(bytes);
  }

  Future<void> dispose() async {
    await _familyBox?.close();
    _instance = null;
    _initialized = false;
  }
}

/// 家族存储快捷方法
class FamilyStorage {
  static final _storage = QingChengStorage.instance;

  static String? getSharedApiKey(String provider) =>
      _storage.getApiKey(provider);

  static Future<void> setSharedApiKey(String provider, String key) =>
      _storage.setApiKey(provider, key);

  static String? getSharedConfig(String key) => _storage.getConfig(key);

  static Future<bool> setSharedConfig(String key, String value) =>
      _storage.setConfig(key, value);

  static Map<String, dynamic>? getUserInfo() {
    final data = _storage.getFamilyData<String>('user_info');
    if (data == null) return null;
    try {
      return Map<String, dynamic>.from(
        jsonDecode(data) as Map<dynamic, dynamic>,
      );
    } catch (e) {
      debugPrint('[QingChengStorage] 解析用户信息失败: $e');
      return null;
    }
  }

  static Future<void> setUserInfo(Map<String, dynamic> info) =>
      _storage.setFamilyData('user_info', jsonEncode(info));

  static List<Map<String, dynamic>>? getAppCapabilities(String appId) {
    final data = _storage.getFamilyData<String>('capabilities_$appId');
    if (data == null) return null;
    try {
      final list = jsonDecode(data) as List<dynamic>;
      return list
          .map((e) => Map<String, dynamic>.from(e as Map<dynamic, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('[QingChengStorage] 解析应用能力列表失败: $e');
      return null;
    }
  }

  static Future<void> registerAppCapabilities(
    String appId,
    List<Map<String, dynamic>> capabilities,
  ) => _storage.setFamilyData('capabilities_$appId', jsonEncode(capabilities));
}
