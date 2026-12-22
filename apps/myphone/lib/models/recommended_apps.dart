/// 推荐App分类
enum RecommendCategory {
  travel,
  health,
  government,
  shopping,
  tools,
  social;

  String get label => switch (this) {
    RecommendCategory.travel => '出行',
    RecommendCategory.health => '健康',
    RecommendCategory.government => '政务',
    RecommendCategory.shopping => '购物',
    RecommendCategory.tools => '工具',
    RecommendCategory.social => '社交',
  };

  int get colorValue => switch (this) {
    RecommendCategory.travel => 0xFFE53935,
    RecommendCategory.health => 0xFF00C853,
    RecommendCategory.government => 0xFF2196F3,
    RecommendCategory.shopping => 0xFFFF5000,
    RecommendCategory.tools => 0xFFFFC300,
    RecommendCategory.social => 0xFF8B5CF6,
  };
}

/// 推荐应用条目
class RecommendedApp {
  const RecommendedApp({
    required this.id,
    required this.name,
    required this.description,
    required this.packageName,
    this.iconName = 'launch',
    this.iconColor = '#3B82F6',
    required this.category,
    this.keywords = const [],
  });

  final String id;
  final String name;
  final String description;
  final String packageName;
  final String iconName;
  final String iconColor;
  final RecommendCategory category;
  final List<String> keywords;
}

/// 推荐App库 - 展示实用但用户可能未安装的App
class RecommendedApps {
  RecommendedApps._();

  static const apps = [
    // ========== 出行 ==========
    RecommendedApp(
      id: 'railway_12306', name: '铁路12306', description: '官方火车票购票App',
      packageName: 'com.MobileTicket', iconName: 'train', iconColor: '#E53935',
      category: RecommendCategory.travel,
      keywords: ['火车', '高铁', '12306', '购票'],
    ),
    RecommendedApp(
      id: 'didachuxing', name: '滴滴出行', description: '打车、网约车平台',
      packageName: 'com.sdu.didi.psnger', iconName: 'directions_car', iconColor: '#FF9800',
      category: RecommendCategory.travel,
      keywords: ['打车', '滴滴', '网约车'],
    ),
    RecommendedApp(
      id: 'amap_rec', name: '高德地图', description: '导航、路线规划',
      packageName: 'com.autonavi.minimap', iconName: 'map', iconColor: '#00A6FF',
      category: RecommendCategory.travel,
      keywords: ['地图', '导航', '高德'],
    ),

    // ========== 健康 ==========
    RecommendedApp(
      id: 'health160_rec', name: '健康160', description: '预约挂号、在线问诊',
      packageName: 'cn.kidyn.qdmedical160', iconName: 'local_hospital', iconColor: '#00C853',
      category: RecommendCategory.health,
      keywords: ['挂号', '医院', '预约', '问诊'],
    ),

    // ========== 政务 ==========
    RecommendedApp(
      id: 'ishenzhen_rec', name: 'i深圳', description: '深圳政务服务',
      packageName: 'com.pingan.smt', iconName: 'account_balance', iconColor: '#2196F3',
      category: RecommendCategory.government,
      keywords: ['深圳', '政务', '社保', '公积金'],
    ),
    RecommendedApp(
      id: 'alipay_health_rec', name: '支付宝医疗', description: '支付宝挂号、医保',
      packageName: 'com.eg.android.AlipayGphone', iconName: 'medical_services', iconColor: '#1677FF',
      category: RecommendCategory.health,
      keywords: ['支付宝', '医疗', '医保', '挂号'],
    ),

    // ========== 购物 ==========
    RecommendedApp(
      id: 'taobao_rec', name: '淘宝', description: '网购、购物平台',
      packageName: 'com.taobao.taobao', iconName: 'shopping_bag', iconColor: '#FF5000',
      category: RecommendCategory.shopping,
      keywords: ['淘宝', '购物', '网购'],
    ),
    RecommendedApp(
      id: 'jd_rec', name: '京东', description: '网购、电子产品',
      packageName: 'com.jingdong.app.mall', iconName: 'store_mall_directory', iconColor: '#E2231A',
      category: RecommendCategory.shopping,
      keywords: ['京东', 'JD', '购物'],
    ),
    RecommendedApp(
      id: 'pinduoduo_rec', name: '拼多多', description: '拼团购、优惠购物',
      packageName: 'com.xunmeng.pinduoduo', iconName: 'local_offer', iconColor: '#E02E24',
      category: RecommendCategory.shopping,
      keywords: ['拼多多', '拼团', 'PDD'],
    ),

    // ========== 工具 ==========
    RecommendedApp(
      id: 'meituan_rec', name: '美团', description: '外卖、酒店、团购',
      packageName: 'com.sankuai.meituan', iconName: 'restaurant', iconColor: '#FFC300',
      category: RecommendCategory.tools,
      keywords: ['美团', '外卖', '酒店'],
    ),
    RecommendedApp(
      id: 'eleme_rec', name: '饿了么', description: '外卖点餐平台',
      packageName: 'me.ele', iconName: 'fastfood', iconColor: '#0097FF',
      category: RecommendCategory.tools,
      keywords: ['饿了么', '外卖'],
    ),
    RecommendedApp(
      id: 'dianping_rec', name: '大众点评', description: '美食、商户评价',
      packageName: 'com.dianping.v1', iconName: 'rate_review', iconColor: '#FF6633',
      category: RecommendCategory.tools,
      keywords: ['点评', '美食', '评价'],
    ),

    // ========== 社交 ==========
    RecommendedApp(
      id: 'wechat_rec', name: '微信', description: '社交、支付平台',
      packageName: 'com.tencent.mm', iconName: 'chat', iconColor: '#07C160',
      category: RecommendCategory.social,
      keywords: ['微信', '社交'],
    ),
    RecommendedApp(
      id: 'qq_rec', name: 'QQ', description: '社交、聊天工具',
      packageName: 'com.tencent.mobileqq', iconName: 'chat_bubble', iconColor: '#12B7F5',
      category: RecommendCategory.social,
      keywords: ['QQ', '社交'],
    ),
  ];

  /// 按分类获取
  static List<RecommendedApp> getByCategory(RecommendCategory category) =>
      apps.where((a) => a.category == category).toList();

  /// 搜索
  static List<RecommendedApp> search(String query) {
    final q = query.toLowerCase().trim();
    if (q.isEmpty) return apps;
    return apps.where((app) {
      return app.name.toLowerCase().contains(q) ||
          app.description.toLowerCase().contains(q) ||
          app.keywords.any((k) => k.toLowerCase().contains(q));
    }).toList();
  }

  /// 获取商店URL
  static String getMarketUrl(String packageName) => 'market://details?id=$packageName';

  /// 获取网页下载URL（备用）
  static String getWebUrl(String packageName) =>
      'https://play.google.com/store/apps/details?id=$packageName';
}
