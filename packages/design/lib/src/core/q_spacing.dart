import 'package:flutter/material.dart';

/// 清诚间距系统
///
/// 基于 8pt 网格系统，所有间距值为 4 的倍数
class QSpacing {
  QSpacing._();

  static const double xxs = 4.0;
  static const double xs = 8.0;
  static const double sm = 12.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
  static const double xxxl = 64.0;

  // ==================== 常用边距配置 ====================

  static const EdgeInsets pagePadding = EdgeInsets.all(md);
  static const EdgeInsets pagePaddingTablet = EdgeInsets.all(20);
  static const EdgeInsets pagePaddingDesktop = EdgeInsets.all(xl);

  static const EdgeInsets cardPadding = EdgeInsets.all(sm);
  static const EdgeInsets buttonPadding = EdgeInsets.symmetric(
    horizontal: md,
    vertical: sm,
  );
  static const EdgeInsets inputPadding = EdgeInsets.symmetric(
    horizontal: sm,
    vertical: xs,
  );
  static const EdgeInsets listItemPadding = EdgeInsets.all(sm);

  // ==================== 对称边距 ====================

  static EdgeInsets symmetricH({double? value}) =>
      EdgeInsets.symmetric(horizontal: value ?? sm);

  static EdgeInsets symmetricV({double? value}) =>
      EdgeInsets.symmetric(vertical: value ?? sm);

  static EdgeInsets symmetric({double? h, double? v}) =>
      EdgeInsets.symmetric(horizontal: h ?? sm, vertical: v ?? sm);

  // ==================== 组件间距快捷方式 ====================

  static const EdgeInsets paragraphSpacing = EdgeInsets.only(bottom: md);
  static const EdgeInsets titleSpacing = EdgeInsets.only(top: lg, bottom: sm);
  static const EdgeInsets groupSpacing = EdgeInsets.only(bottom: 20);
  static const EdgeInsets sectionSpacing = EdgeInsets.only(bottom: lg);

  static const double listItemHeight = 56.0;
  static const double gridSpacing = md;
}

/// 清诚圆角系统
///
/// 基于 8pt 网格系统
class QRadii {
  QRadii._();

  static const double none = 0.0;
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xxl = 28.0;
  static const double full = 9999.0;

  static const BorderRadius noneRadius = BorderRadius.zero;
  static const BorderRadius xsRadius = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius smRadius = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdRadius = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgRadius = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlRadius = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius xxlRadius = BorderRadius.all(Radius.circular(xxl));
  static const BorderRadius fullRadius = BorderRadius.all(
    Radius.circular(full),
  );

  // ==================== 组件圆角快捷方式 ====================

  static BorderRadius buttonRadius({double? value}) =>
      BorderRadius.circular(value ?? sm);

  static BorderRadius cardRadius({double? value}) =>
      BorderRadius.circular(value ?? md);

  static BorderRadius inputRadius({double? value}) =>
      BorderRadius.circular(value ?? sm);

  static BorderRadius dialogRadius({double? value}) =>
      BorderRadius.circular(value ?? md);

  static BorderRadius bottomSheetRadius({double? value}) =>
      BorderRadius.vertical(top: Radius.circular(value ?? xl));

  static BorderRadius circularRadius({double? value}) =>
      BorderRadius.circular(value ?? full);

  // ==================== 主题系列圆角 ====================

  static const double seriesAButton = sm;
  static const double seriesACard = md;
  static const double seriesAInput = sm;

  static const double seriesBButton = sm;
  static const double seriesBCard = md;
  static const double seriesBInput = sm;

  static const double seriesCButton = md;
  static const double seriesCCard = lg;
  static const double seriesCInput = md;
}

/// 清诚阴影系统
///
/// 基于 Material Design 3 阴影规范，采用多层阴影叠加
class QShadows {
  QShadows._();

  static const List<BoxShadow> none = [];

  // ==================== 暖调阴影（新基调，对齐设计稿） ====================
  //
  // 使用暖调 foreground (#1F1A15) 做 alpha，替代冷调黑色。
  // 静态表面 alpha <= 0.05；浮层更深。

  /// 暖调小阴影 - 静态表面
  static const List<BoxShadow> warmSm = [
    BoxShadow(color: Color(0x0A1F1A15), offset: Offset(0, 1), blurRadius: 2),
  ];
  /// 暖调中阴影 - 静态表面
  static const List<BoxShadow> warmMd = [
    BoxShadow(color: Color(0x0D1F1A15), offset: Offset(0, 2), blurRadius: 6),
  ];
  /// 暖调大阴影 - 静态表面
  static const List<BoxShadow> warmLg = [
    BoxShadow(color: Color(0x0D1F1A15), offset: Offset(0, 4), blurRadius: 10),
  ];
  /// 暖调浮层阴影 - 模态/弹窗/抽屉
  static const List<BoxShadow> warmFloat = [
    BoxShadow(color: Color(0x241F1A15), offset: Offset(0, 12), blurRadius: 32),
  ];
  /// 暖调弹出阴影 - popover/dropdown
  static const List<BoxShadow> warmPop = [
    BoxShadow(color: Color(0x1F1F1A15), offset: Offset(0, 8), blurRadius: 24),
  ];

  static const List<BoxShadow> sm = [
    BoxShadow(color: Color(0x0A000000), offset: Offset(0, 1), blurRadius: 2),
  ];

  static const List<BoxShadow> md = [
    BoxShadow(color: Color(0x0A000000), offset: Offset(0, 1), blurRadius: 3),
    BoxShadow(color: Color(0x10000000), offset: Offset(0, 2), blurRadius: 6),
  ];

  static const List<BoxShadow> lg = [
    BoxShadow(color: Color(0x0A000000), offset: Offset(0, 4), blurRadius: 6),
    BoxShadow(color: Color(0x10000000), offset: Offset(0, 8), blurRadius: 16),
  ];

  static const List<BoxShadow> xl = [
    BoxShadow(color: Color(0x0A000000), offset: Offset(0, 4), blurRadius: 8),
    BoxShadow(color: Color(0x15000000), offset: Offset(0, 12), blurRadius: 24),
  ];

  static const List<BoxShadow> xxl = [
    BoxShadow(color: Color(0x0A000000), offset: Offset(0, 8), blurRadius: 16),
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 24), blurRadius: 48),
  ];

  // ==================== 主题特色阴影 ====================

  static List<BoxShadow> qingchengShadow(Color primaryColor) => [
    BoxShadow(
      color: primaryColor.withValues(alpha: 0.1),
      offset: const Offset(0, 2),
      blurRadius: 8,
    ),
  ];

  static List<BoxShadow> chengShadow(Color primaryColor) => [
    BoxShadow(
      color: primaryColor.withValues(alpha: 0.15),
      offset: const Offset(0, 4),
      blurRadius: 10,
    ),
  ];

  static List<BoxShadow> shikeShadow(Color primaryColor) => [
    BoxShadow(
      color: primaryColor.withValues(alpha: 0.2),
      offset: const Offset(0, 4),
      blurRadius: 12,
    ),
    BoxShadow(
      color: primaryColor.withValues(alpha: 0.1),
      offset: const Offset(0, 0),
      blurRadius: 20,
    ),
  ];

  static List<BoxShadow> zenShadow(Color primaryColor) => [
    BoxShadow(
      color: primaryColor.withValues(alpha: 0.08),
      offset: const Offset(0, 4),
      blurRadius: 12,
    ),
  ];

  static List<BoxShadow> techShadow(Color primaryColor) => [
    BoxShadow(
      color: primaryColor.withValues(alpha: 0.3),
      offset: const Offset(0, 0),
      blurRadius: 16,
    ),
    BoxShadow(
      color: primaryColor.withValues(alpha: 0.2),
      offset: const Offset(0, 0),
      blurRadius: 32,
    ),
  ];

  static List<BoxShadow> elegantShadow(Color primaryColor) => [
    BoxShadow(
      color: primaryColor.withValues(alpha: 0.1),
      offset: const Offset(0, 2),
      blurRadius: 8,
    ),
    BoxShadow(
      color: primaryColor.withValues(alpha: 0.05),
      offset: const Offset(0, 8),
      blurRadius: 24,
    ),
  ];

  // ==================== 阴影工具方法 ====================

  static List<BoxShadow> createColoredShadow({
    required Color color,
    double opacity = 0.1,
    Offset offset = const Offset(0, 4),
    double blurRadius = 12,
  }) {
    return [
      BoxShadow(
        color: color.withValues(alpha: opacity),
        offset: offset,
        blurRadius: blurRadius,
      ),
    ];
  }

  static List<BoxShadow> createMultiLayerShadow({
    required Color color,
    int layers = 2,
  }) {
    return List.generate(
      layers,
      (i) => BoxShadow(
        color: color.withValues(alpha: 0.1 * (i + 1)),
        offset: Offset(0, 4.0 * (i + 1)),
        blurRadius: 8.0 * (i + 1),
      ),
    );
  }
}
