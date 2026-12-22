/// 系统入口分类
enum EntryCategory {
  developer,
  permission,
  battery,
  storage,
  network,
  system,
  security,
  accessibility,
  appManage,
  hidden;

  String get label => switch (this) {
    EntryCategory.developer => '开发者',
    EntryCategory.permission => '权限',
    EntryCategory.battery => '电池',
    EntryCategory.storage => '存储',
    EntryCategory.network => '网络',
    EntryCategory.system => '系统',
    EntryCategory.security => '安全',
    EntryCategory.accessibility => '无障碍',
    EntryCategory.appManage => '应用',
    EntryCategory.hidden => '隐藏',
  };

  int get colorValue => switch (this) {
    EntryCategory.developer => 0xFF8B5CF6,
    EntryCategory.permission => 0xFFEF4444,
    EntryCategory.battery => 0xFF10B981,
    EntryCategory.storage => 0xFF3B82F6,
    EntryCategory.network => 0xFF06B6D4,
    EntryCategory.system => 0xFF6B7280,
    EntryCategory.security => 0xFFDC2626,
    EntryCategory.accessibility => 0xFFF59E0B,
    EntryCategory.appManage => 0xFF7C3AED,
    EntryCategory.hidden => 0xFFEC4899,
  };

  /// Emoji图标
  String get emoji => switch (this) {
    EntryCategory.developer => '\u{1F527}',     // 🛠
    EntryCategory.permission => '\u{1F510}',   // 🔐
    EntryCategory.battery => '\u{1F50B}',      // 🔋
    EntryCategory.storage => '\u{1F4BE}',       // 💾
    EntryCategory.network => '\u{1F4F6}',       // 📶
    EntryCategory.system => '\u2699\uFE0F',     // ⚙
    EntryCategory.security => '\u{1F512}',      // 🔒
    EntryCategory.accessibility => '\u267F',   // ♿
    EntryCategory.appManage => '\u{1F4E6}',     // 📦
    EntryCategory.hidden => '\u{1F3AD}',        // 🎭
  };
}

/// 隐藏系统入口
class SystemEntry {
  const SystemEntry({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    this.keywords = const [],
    this.pinyinKeywords = const [],
    this.settingsAction = '',
  });

  final String id;
  final String name;
  final String description;
  final EntryCategory category;
  final List<String> keywords;
  final List<String> pinyinKeywords;

  /// Android Settings Action（用于MethodChannel跳转）
  final String settingsAction;
}

/// 隐藏系统入口库 - 收集30+个不易发现的系统设置入口
class HiddenEntriesLibrary {
  HiddenEntriesLibrary._();

  static const entries = [
    // ===== 开发者 =====
    SystemEntry(
      id: 'developer_options', name: '开发者选项', description: 'USB调试等高级设置',
      category: EntryCategory.developer,
      keywords: ['开发者', 'developer', 'usb调试', 'adb'],
      pinyinKeywords: ['kaifazhe', 'diaoshi'],
      settingsAction: 'ACTION_APPLICATION_DEVELOPMENT_SETTINGS',
    ),
    SystemEntry(
      id: 'running_services', name: '运行中的服务', description: '查看后台运行的服务',
      category: EntryCategory.developer,
      keywords: ['运行服务', 'running', '后台', '进程'],
      pinyinKeywords: ['yunxingfuwu', 'houtai', 'jincheng'],
      settingsAction: 'ACTION_APPLICATION_DEVELOPMENT_SETTINGS',
    ),

    // ===== 权限 =====
    SystemEntry(
      id: 'app_permissions', name: '应用权限管理', description: '管理所有应用的权限',
      category: EntryCategory.permission,
      keywords: ['权限', 'permission', '应用权限'],
      pinyinKeywords: ['quanxian'],
      settingsAction: 'ACTION_APPLICATION_SETTINGS',
    ),
    SystemEntry(
      id: 'usage_access', name: '使用情况访问', description: '允许应用查看使用情况',
      category: EntryCategory.permission,
      keywords: ['使用情况', 'usage access'],
      pinyinKeywords: ['shiyongqingkuang'],
      settingsAction: 'ACTION_USAGE_ACCESS_SETTINGS',
    ),
    SystemEntry(
      id: 'notification_access', name: '通知访问权限', description: '管理哪些应用可以读取通知',
      category: EntryCategory.permission,
      keywords: ['通知权限', 'notification'],
      pinyinKeywords: ['tongzhi'],
      settingsAction: 'ACTION_NOTIFICATION_LISTENER_SETTINGS',
    ),
    SystemEntry(
      id: 'draw_over_apps', name: '显示在其他应用上层', description: '悬浮窗权限',
      category: EntryCategory.permission,
      keywords: ['悬浮窗', 'overlay', '上层显示'],
      pinyinKeywords: ['xuanfuchuang'],
      settingsAction: 'ACTION_MANAGE_OVERLAY_PERMISSION',
    ),
    SystemEntry(
      id: 'modify_system', name: '修改系统设置', description: '允许应用修改系统设置',
      category: EntryCategory.permission,
      keywords: ['修改系统', 'modify system'],
      pinyinKeywords: ['xiugaixitong'],
      settingsAction: 'ACTION_MANAGE_WRITE_SETTINGS',
    ),

    // ===== 电池 =====
    SystemEntry(
      id: 'battery_optimization', name: '电池优化', description: '管理应用的电池优化设置',
      category: EntryCategory.battery,
      keywords: ['电池优化', 'battery', '省电'],
      pinyinKeywords: ['dianchiyouhua', 'shengdian'],
      settingsAction: 'ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS',
    ),
    SystemEntry(
      id: 'battery_saver', name: '省电模式', description: '开启或设置省电模式',
      category: EntryCategory.battery,
      keywords: ['省电模式', 'battery saver'],
      pinyinKeywords: ['shengdianmoshi'],
      settingsAction: 'BATTERY_SAVER_SETTINGS',
    ),

    // ===== 存储 =====
    SystemEntry(
      id: 'storage_settings', name: '存储设置', description: '查看存储空间使用情况',
      category: EntryCategory.storage,
      keywords: ['存储', 'storage', '空间'],
      pinyinKeywords: ['cunchu', 'kongjian'],
      settingsAction: 'ACTION_INTERNAL_STORAGE_SETTINGS',
    ),

    // ===== 网络 =====
    SystemEntry(
      id: 'wifi_settings', name: 'WiFi设置', description: 'WiFi连接和管理',
      category: EntryCategory.network,
      keywords: ['wifi', '无线', 'wlan'],
      pinyinKeywords: ['wifi', 'wuxian'],
      settingsAction: 'ACTION_WIFI_SETTINGS',
    ),
    SystemEntry(
      id: 'mobile_data', name: '移动数据', description: '流量使用和设置',
      category: EntryCategory.network,
      keywords: ['移动数据', '流量'],
      pinyinKeywords: ['yidongshuju', 'liuliang'],
      settingsAction: 'ACTION_DATA_ROAMING_SETTINGS',
    ),
    SystemEntry(
      id: 'data_usage', name: '流量使用情况', description: '查看流量统计',
      category: EntryCategory.network,
      keywords: ['流量统计', 'data usage'],
      pinyinKeywords: ['liuliangtongji'],
      settingsAction: 'ACTION_DATA_USAGE_SETTINGS',
    ),
    SystemEntry(
      id: 'vpn_settings', name: 'VPN设置', description: '虚拟专用网络',
      category: EntryCategory.network,
      keywords: ['vpn', '代理'],
      pinyinKeywords: ['vpn', 'daili'],
      settingsAction: 'ACTION_VPN_SETTINGS',
    ),
    SystemEntry(
      id: 'airplane_mode', name: '飞行模式', description: '快速切换飞行模式',
      category: EntryCategory.network,
      keywords: ['飞行模式', 'airplane'],
      pinyinKeywords: ['feixingmoshi'],
      settingsAction: 'ACTION_AIRPLANE_MODE_SETTINGS',
    ),

    // ===== 应用管理 =====
    SystemEntry(
      id: 'all_apps', name: '所有应用', description: '查看所有已安装应用',
      category: EntryCategory.appManage,
      keywords: ['应用列表', 'all apps', '应用管理'],
      pinyinKeywords: ['yingyongliebiao'],
      settingsAction: 'ACTION_APPLICATION_SETTINGS',
    ),
    SystemEntry(
      id: 'default_apps', name: '默认应用', description: '设置默认浏览器、电话等',
      category: EntryCategory.appManage,
      keywords: ['默认应用', 'default apps'],
      pinyinKeywords: ['morenyingyong'],
      settingsAction: 'ACTION_MANAGE_DEFAULT_APPS_SETTINGS',
    ),
    SystemEntry(
      id: 'special_access', name: '特殊应用权限', description: '安装未知应用等',
      category: EntryCategory.appManage,
      keywords: ['特殊权限', 'special access', '未知来源'],
      pinyinKeywords: ['teshuquanxian'],
      settingsAction: 'ACTION_APPLICATION_DETAILS_SETTINGS',
    ),

    // ===== 安全 =====
    SystemEntry(
      id: 'security_settings', name: '安全设置', description: '锁屏、加密等安全选项',
      category: EntryCategory.security,
      keywords: ['安全', 'security'],
      pinyinKeywords: ['anquan'],
      settingsAction: 'ACTION_SECURITY_SETTINGS',
    ),
    SystemEntry(
      id: 'fingerprint', name: '指纹设置', description: '添加或管理指纹',
      category: EntryCategory.security,
      keywords: ['指纹', 'fingerprint'],
      pinyinKeywords: ['zhiwen'],
      settingsAction: 'ACTION_FINGERPRINT_ENROLL',
    ),
    SystemEntry(
      id: 'privacy_settings', name: '隐私设置', description: '隐私权限和数据处理',
      category: EntryCategory.security,
      keywords: ['隐私', 'privacy'],
      pinyinKeywords: ['yinsi'],
      settingsAction: 'ACTION_PRIVACY_SETTINGS',
    ),

    // ===== 无障碍 =====
    SystemEntry(
      id: 'accessibility', name: '无障碍服务', description: '辅助功能和无障碍服务',
      category: EntryCategory.accessibility,
      keywords: ['无障碍', 'accessibility', '辅助功能'],
      pinyinKeywords: ['wuzhangai', 'fuzhugongneng'],
      settingsAction: 'ACTION_ACCESSIBILITY_SETTINGS',
    ),

    // ===== 系统 =====
    SystemEntry(
      id: 'about_phone', name: '关于手机', description: '设备信息、系统版本',
      category: EntryCategory.system,
      keywords: ['关于手机', 'about phone', '设备信息'],
      pinyinKeywords: ['guanyushouji', 'shebeixinxi'],
      settingsAction: 'ACTION_DEVICE_INFO_SETTINGS',
    ),
    SystemEntry(
      id: 'date_time', name: '日期和时间', description: '设置日期、时间、时区',
      category: EntryCategory.system,
      keywords: ['日期时间', 'date time', '时区'],
      pinyinKeywords: ['riqishijian', 'shiqu'],
      settingsAction: 'ACTION_DATE_SETTINGS',
    ),
    SystemEntry(
      id: 'language_input', name: '语言和输入法', description: '系统语言和输入法设置',
      category: EntryCategory.system,
      keywords: ['语言', 'language', '输入法'],
      pinyinKeywords: ['yuyan', 'shurufa'],
      settingsAction: 'ACTION_INPUT_METHOD_SETTINGS',
    ),
    SystemEntry(
      id: 'display_settings', name: '显示设置', description: '亮度、字体、主题',
      category: EntryCategory.system,
      keywords: ['显示', 'display', '亮度', '字体'],
      pinyinKeywords: ['xianshi', 'liangdu', 'ziti'],
      settingsAction: 'ACTION_DISPLAY_SETTINGS',
    ),
    SystemEntry(
      id: 'sound_settings', name: '声音设置', description: '音量、铃声、振动',
      category: EntryCategory.system,
      keywords: ['声音', 'sound', '音量', '铃声'],
      pinyinKeywords: ['shengyin', 'yinliang'],
      settingsAction: 'ACTION_SOUND_SETTINGS',
    ),
    SystemEntry(
      id: 'location_settings', name: '位置信息', description: 'GPS和位置服务',
      category: EntryCategory.system,
      keywords: ['位置', 'location', 'gps', '定位'],
      pinyinKeywords: ['weizhi', 'dingwei'],
      settingsAction: 'ACTION_LOCATION_SOURCE_SETTINGS',
    ),

    // ===== 隐藏 =====
    SystemEntry(
      id: 'zen_mode', name: '勿扰模式', description: '免打扰详细设置',
      category: EntryCategory.hidden,
      keywords: ['勿扰', 'zen mode', '免打扰'],
      pinyinKeywords: ['wurao', 'miandarao'],
      settingsAction: 'ZEN_MODE_SETTINGS',
    ),
    SystemEntry(
      id: 'picture_in_picture', name: '画中画', description: '管理应用的画中画权限',
      category: EntryCategory.hidden,
      keywords: ['画中画', 'pip'],
      pinyinKeywords: ['huazhonghua'],
      settingsAction: 'PICTURE_IN_PICTURE_SETTINGS',
    ),
  ];

  /// 按分类获取
  static List<SystemEntry> getByCategory(EntryCategory category) =>
      entries.where((e) => e.category == category).toList();

  /// 搜索
  static List<SystemEntry> search(String query) {
    final q = _normalize(query);
    if (q.isEmpty) return entries;
    return entries.where((entry) {
      return _normalize(entry.name).contains(q) ||
          entry.keywords.any((k) => _normalize(k).contains(q)) ||
          entry.pinyinKeywords.any((k) => k.contains(q)) ||
          _normalize(entry.description).contains(q);
    }).toList();
  }

  static String _normalize(String input) =>
      input.toLowerCase().replaceAll(RegExp(r'[\s\p{Punct}]'), '').trim();
}
