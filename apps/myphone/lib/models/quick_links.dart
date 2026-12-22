/// 快捷跳转分类
enum LinkCategory {
  pay,
  shopping,
  food,
  social,
  tools,
  entertainment,
  health;

  String get label => switch (this) {
    LinkCategory.pay => '支付',
    LinkCategory.shopping => '购物',
    LinkCategory.food => '美食',
    LinkCategory.social => '社交',
    LinkCategory.tools => '工具',
    LinkCategory.entertainment => '娱乐',
    LinkCategory.health => '健康',
  };

  /// 分类颜色
  int get colorValue => switch (this) {
    LinkCategory.pay => 0xFF1677FF,
    LinkCategory.shopping => 0xFFF59E0B,
    LinkCategory.food => 0xFF10B981,
    LinkCategory.social => 0xFF8B5CF6,
    LinkCategory.tools => 0xFF06B6D4,
    LinkCategory.entertainment => 0xFFEC4899,
    LinkCategory.health => 0xFF00C853,
  };

  /// 图标名称映射（用于 Flutter Icons）
  String get iconName => switch (this) {
    LinkCategory.pay => 'payment',
    LinkCategory.shopping => 'shopping_bag',
    LinkCategory.food => 'restaurant',
    LinkCategory.social => 'chat',
    LinkCategory.tools => 'build',
    LinkCategory.entertainment => 'movie',
    LinkCategory.health => 'local_hospital',
  };
}

/// 快捷跳转条目
class QuickLink {
  const QuickLink({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.packageName,
    this.scheme = '',
    this.iconName = 'launch',
    this.iconColor = '#3B82F6',
    this.keywords = const [],
    this.pinyinKeywords = const [],
  });

  final String id;
  final String name;
  final String description;
  final LinkCategory category;
  final String packageName;
  final String scheme;
  final String iconName;
  final String iconColor;
  final List<String> keywords;
  final List<String> pinyinKeywords;
}

/// 快捷跳转库 - 收集常用App的Deep Link，一键直达特定功能页面
class QuickLinksLibrary {
  QuickLinksLibrary._();

  static const links = [
    // ========== 支付宝 ==========
    QuickLink(
      id: 'alipay_scan', name: '扫一扫', description: '扫码支付、添加好友',
      category: LinkCategory.pay, packageName: 'com.eg.android.AlipayGphone',
      scheme: 'alipays://platformapi/startapp?saId=10000007',
      iconName: 'qr_code_scanner', iconColor: '#1677FF',
      keywords: ['扫一扫', '扫码', '支付宝扫码'], pinyinKeywords: ['saoyisao', 'saoma'],
    ),
    QuickLink(
      id: 'alipay_pay', name: '付款码', description: '出示付款码支付',
      category: LinkCategory.pay, packageName: 'com.eg.android.AlipayGphone',
      scheme: 'alipayqr://platformapi/startapp?saId=20000056',
      iconName: 'payments', iconColor: '#1677FF',
      keywords: ['付款码', '付款', '支付宝付款'], pinyinKeywords: ['fukuanma', 'fukuan'],
    ),
    QuickLink(
      id: 'alipay_collect', name: '收款码', description: '出示收款码收钱',
      category: LinkCategory.pay, packageName: 'com.eg.android.AlipayGphone',
      scheme: 'alipayqr://platformapi/startapp?saId=20000123',
      iconName: 'attach_money', iconColor: '#1677FF',
      keywords: ['收款码', '收款', '支付宝收款'], pinyinKeywords: ['shoukuanma', 'shoukuan'],
    ),
    QuickLink(
      id: 'alipay_transfer', name: '转账', description: '转账给朋友',
      category: LinkCategory.pay, packageName: 'com.eg.android.AlipayGphone',
      scheme: 'alipays://platformapi/startapp?appId=20000221',
      iconName: 'send', iconColor: '#1677FF',
      keywords: ['转账', '支付宝转账'], pinyinKeywords: ['zhuanzhang'],
    ),
    QuickLink(
      id: 'alipay_recharge', name: '充值', description: '话费、流量充值',
      category: LinkCategory.pay, packageName: 'com.eg.android.AlipayGphone',
      scheme: 'alipays://platformapi/startapp?appId=10000003',
      iconName: 'battery_charging_full', iconColor: '#1677FF',
      keywords: ['充值', '话费充值', '流量充值'], pinyinKeywords: ['chongzhi', 'huafei'],
    ),
    QuickLink(
      id: 'alipay_bill', name: '账单', description: '查看收支明细',
      category: LinkCategory.pay, packageName: 'com.eg.android.AlipayGphone',
      scheme: 'alipays://platformapi/startapp?appId=20000003',
      iconName: 'receipt_long', iconColor: '#1677FF',
      keywords: ['账单', '支付宝账单', '收支'], pinyinKeywords: ['zhangdan', 'shouzhi'],
    ),

    // ========== 淘宝 ==========
    QuickLink(
      id: 'taobao_home', name: '淘宝', description: '逛淘宝购物',
      category: LinkCategory.shopping, packageName: 'com.taobao.taobao',
      scheme: 'taobao://', iconName: 'shopping_bag', iconColor: '#FF5000',
      keywords: ['淘宝', '购物', '买东西'], pinyinKeywords: ['taobao', 'gouwu'],
    ),
    QuickLink(
      id: 'taobao_cart', name: '淘宝购物车', description: '查看购物车',
      category: LinkCategory.shopping, packageName: 'com.taobao.taobao',
      scheme: 'taobao://cart.taobao.com/myCart.htm',
      iconName: 'shopping_cart', iconColor: '#FF5000',
      keywords: ['购物车', '淘宝购物车'], pinyinKeywords: ['gouwuche'],
    ),

    // ========== 京东 ==========
    QuickLink(
      id: 'jd_home', name: '京东', description: '逛京东购物',
      category: LinkCategory.shopping, packageName: 'com.jingdong.app.mall',
      scheme: 'openapp.jdmobile://', iconName: 'store_mall_directory', iconColor: '#E2231A',
      keywords: ['京东', 'JD', '购物'], pinyinKeywords: ['jingdong'],
    ),
    QuickLink(
      id: 'jd_cart', name: '京东购物车', description: '查看购物车',
      category: LinkCategory.shopping, packageName: 'com.jingdong.app.mall',
      scheme: 'openapp.jdmobile://virtual?params={"category":"jump","des":"cart"}',
      iconName: 'shopping_cart_checkout', iconColor: '#E2231A',
      keywords: ['京东购物车'], pinyinKeywords: ['jingdonggouwuche'],
    ),

    // ========== 拼多多 ==========
    QuickLink(
      id: 'pinduoduo', name: '拼多多', description: '拼多多购物',
      category: LinkCategory.shopping, packageName: 'com.xunmeng.pinduoduo',
      scheme: 'pinduoduo://', iconName: 'local_offer', iconColor: '#E02E24',
      keywords: ['拼多多', '拼团', 'pdd'], pinyinKeywords: ['pinduoduo', 'pdd'],
    ),

    // ========== 美团外卖 ==========
    QuickLink(
      id: 'meituan_waimai', name: '美团外卖', description: '点外卖送上门',
      category: LinkCategory.food, packageName: 'com.sankuai.meituan',
      scheme: 'imeituan://www.meituan.com/web?url=https://waimai.meituan.com',
      iconName: 'ramen_dining', iconColor: '#FFC300',
      keywords: ['外卖', '美团外卖', '点外卖'], pinyinKeywords: ['waimai', 'dianwaimai'],
    ),
    QuickLink(
      id: 'meituan_scan', name: '美团扫码', description: '美团扫码功能',
      category: LinkCategory.food, packageName: 'com.sankuai.meituan',
      scheme: 'imeituan://www.meituan.com/scanQRCode?openAR=1',
      iconName: 'qr_code_scanner', iconColor: '#FFC300',
      keywords: ['美团扫码', '美团扫一扫'], pinyinKeywords: ['meituansaoma'],
    ),

    // ========== 饿了么 ==========
    QuickLink(
      id: 'eleme', name: '饿了么', description: '点外卖',
      category: LinkCategory.food, packageName: 'me.ele',
      scheme: 'eleme://', iconName: 'fastfood', iconColor: '#0097FF',
      keywords: ['饿了么', '外卖'], pinyinKeywords: ['eleme', 'waimai'],
    ),

    // ========== 大众点评 ==========
    QuickLink(
      id: 'dianping', name: '大众点评', description: '找美食、看评价',
      category: LinkCategory.food, packageName: 'com.dianping.v1',
      scheme: 'dianping://', iconName: 'restaurant', iconColor: '#FF6633',
      keywords: ['大众点评', '点评', '美食'], pinyinKeywords: ['dazhongdianping', 'dianping'],
    ),

    // ========== 微信 ==========
    QuickLink(
      id: 'wechat', name: '微信', description: '打开微信',
      category: LinkCategory.social, packageName: 'com.tencent.mm',
      scheme: 'weixin://', iconName: 'chat', iconColor: '#07C160',
      keywords: ['微信'], pinyinKeywords: ['weixin'],
    ),

    // ========== QQ ==========
    QuickLink(
      id: 'qq', name: 'QQ', description: '打开QQ',
      category: LinkCategory.social, packageName: 'com.tencent.mobileqq',
      scheme: 'mqq://', iconName: 'chat_bubble', iconColor: '#12B7F5',
      keywords: ['QQ', 'qq'], pinyinKeywords: ['qq'],
    ),

    // ========== 小红书 ==========
    QuickLink(
      id: 'xiaohongshu', name: '小红书', description: '种草、看笔记',
      category: LinkCategory.social, packageName: 'com.xingin.xhs',
      scheme: 'xhsdiscover://home', iconName: 'auto_stories', iconColor: '#FF2442',
      keywords: ['小红书', '种草', '笔记'], pinyinKeywords: ['xiaohongshu', 'zhongcao'],
    ),

    // ========== 微博 ==========
    QuickLink(
      id: 'weibo', name: '微博', description: '看热搜吃瓜',
      category: LinkCategory.social, packageName: 'com.sina.weibo',
      scheme: 'sinaweibo://splash', iconName: 'public', iconColor: '#E6162D',
      keywords: ['微博', 'weibo', '热搜'], pinyinKeywords: ['weibo', 'resou'],
    ),

    // ========== 抖音 ==========
    QuickLink(
      id: 'douyin', name: '抖音', description: '刷短视频',
      category: LinkCategory.entertainment, packageName: 'com.ss.android.ugc.aweme',
      scheme: 'snssdk1128://', iconName: 'music_note', iconColor: '#000000',
      keywords: ['抖音', '短视频'], pinyinKeywords: ['douyin', 'duanshipin'],
    ),

    // ========== 高德地图 ==========
    QuickLink(
      id: 'amap', name: '高德地图', description: '导航地图',
      category: LinkCategory.tools, packageName: 'com.autonavi.minimap',
      scheme: 'androidamap://', iconName: 'map', iconColor: '#00A6FF',
      keywords: ['地图', '导航', '高德'], pinyinKeywords: ['ditu', 'daohang', 'gaode'],
    ),

    // ========== 美团酒店 ==========
    QuickLink(
      id: 'meituan_hotel', name: '美团酒店', description: '预订酒店民宿',
      category: LinkCategory.tools, packageName: 'com.sankuai.meituan',
      scheme: 'imeituan://www.meituan.com/hotel', iconName: 'hotel', iconColor: '#FFC300',
      keywords: ['酒店', '美团酒店', '民宿'], pinyinKeywords: ['jiudian', 'minsu'],
    ),

    // ========== 健康160 ==========
    QuickLink(
      id: 'health160', name: '健康160', description: '预约挂号、在线问诊',
      category: LinkCategory.health, packageName: 'cn.kidyn.qdmedical160',
      scheme: 'qdmedical160://', iconName: 'local_hospital', iconColor: '#00C853',
      keywords: ['挂号', '医院', '预约', '问诊', '健康160', '就医160'],
      pinyinKeywords: ['guahao', 'yiyuan', 'yuyue', 'jiankang160'],
    ),

    // ========== i深圳 ==========
    QuickLink(
      id: 'ishenzhen', name: 'i深圳', description: '深圳政务服务、挂号缴费',
      category: LinkCategory.health, packageName: 'com.pingan.smt',
      scheme: 'pingan://', iconName: 'account_balance', iconColor: '#2196F3',
      keywords: ['i深圳', '深圳政务', '挂号', '社保', '公积金'],
      pinyinKeywords: ['ishenzhen', 'guahao', 'shebao'],
    ),
  ];

  /// 按分类获取
  static List<QuickLink> getByCategory(LinkCategory category) =>
      links.where((l) => l.category == category).toList();

  /// 所有分类
  static List<LinkCategory> get categories => LinkCategory.values;

  /// 搜索（关键词+拼音）
  static List<QuickLink> search(String query) {
    final q = query.toLowerCase().trim();
    if (q.isEmpty) return links;
    return links.where((link) {
      return link.name.toLowerCase().contains(q) ||
          link.description.toLowerCase().contains(q) ||
          link.keywords.any((k) => k.toLowerCase().contains(q)) ||
          link.pinyinKeywords.any((k) => k.toLowerCase().contains(q));
    }).toList();
  }
}
