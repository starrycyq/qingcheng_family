import 'package:flutter/material.dart';
import '../theme/theme.dart';

/// 清诚统一主题管理器
///
/// 管理 9 套主题的切换和应用
class QThemeProvider extends ChangeNotifier {
  String _themeId = 'qingcheng';
  QThemeData? _customTheme;

  QThemeProvider({String initialTheme = 'qingcheng', QThemeData? customTheme})
      : _themeId = initialTheme,
        _customTheme = customTheme;

  /// 当前主题 ID
  String get themeId => _themeId;

  /// 当前主题数据
  QThemeData get currentTheme => _customTheme ?? QThemes.byId(_themeId);

  /// 当前 Material ThemeData
  ThemeData get materialTheme => currentTheme.toMaterialTheme();

  /// 是否暗色主题
  bool get isDark => currentTheme.isDark;

  /// 获取所有主题
  List<QThemeData> get allThemes => QThemes.all;

  /// 切换主题（清除自定义主题）
  void setTheme(String themeId) {
    _customTheme = null;
    if (_themeId != themeId) {
      _themeId = themeId;
      notifyListeners();
    }
  }

  /// 设置自定义主题
  void setCustomTheme(QThemeData theme) {
    _customTheme = theme;
    _themeId = theme.id;
    notifyListeners();
  }

  /// 切换到下一个主题
  void nextTheme() {
    _customTheme = null;
    final themes = QThemes.all;
    final currentIndex = themes.indexWhere((t) => t.id == _themeId);
    final nextIndex = (currentIndex + 1) % themes.length;
    _themeId = themes[nextIndex].id;
    notifyListeners();
  }

  /// 切换到上一个主题
  void previousTheme() {
    _customTheme = null;
    final themes = QThemes.all;
    final currentIndex = themes.indexWhere((t) => t.id == _themeId);
    final prevIndex = (currentIndex - 1 + themes.length) % themes.length;
    _themeId = themes[prevIndex].id;
    notifyListeners();
  }

  /// 从 context 获取 QThemeData 的快捷方法
  static QThemeData of(BuildContext context) {
    return Theme.of(context).extension<QThemeData>() ?? QThemes.qingcheng;
  }
}
