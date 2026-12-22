import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';

/// 设置页 - 新芽绿主题
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // 颜色常量 — 新芽绿主题
  static const _primary = Color(0xFF2E7D32);
  static const _primaryLight = Color(0xFF4CAF50);
  static const _bg = Color(0xFFFAF7F2);
  static const _foreground = Color(0xFF1F1A15);
  static const _cardBg = Colors.white;
  static const _muted = Color(0xFFF1EAE0);
  static const _textMid = Color(0xFF6B5E51);
  static const _textLight = Color(0xFF9C8D7E);
  static const _border = Color(0xFFE8DCCB);
  static const _divider = Color(0xFFEFE6D8);

  bool _vibration = true;
  bool _randomOffset = true;
  bool _screenOn = false;
  bool _completeNotify = true;
  bool _scheduleNotify = true;
  bool _errorNotify = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _buildHeader(),
          _buildAppInfoCard(),
          _buildSection(
            title: '通用',
            children: [
              _settingsRow(
                Icons.language_outlined,
                '语言',
                _valueWithDropdown('简体中文'),
              ),
            ],
          ),
          _buildSection(
            title: '执行',
            children: [
              _settingsRow(
                Icons.timer_outlined,
                '默认超时时间',
                _valueText('300秒'),
              ),
              _settingsRow(
                Icons.vibration_outlined,
                '执行后震动反馈',
                _toggle(value: _vibration, onChanged: (v) => setState(() => _vibration = v)),
              ),
              _settingsRow(
                Icons.shuffle_outlined,
                '随机偏移防检测',
                _toggle(value: _randomOffset, onChanged: (v) => setState(() => _randomOffset = v)),
              ),
              _settingsRow(
                Icons.monitor_outlined,
                '保持屏幕常亮',
                _toggle(value: _screenOn, onChanged: (v) => setState(() => _screenOn = v)),
              ),
            ],
          ),
          _buildSection(
            title: '通知',
            children: [
              _settingsRow(
                Icons.notifications_active_outlined,
                '执行完成通知',
                _toggle(value: _completeNotify, onChanged: (v) => setState(() => _completeNotify = v)),
              ),
              _settingsRow(
                Icons.alarm_outlined,
                '定时执行提醒',
                _toggle(value: _scheduleNotify, onChanged: (v) => setState(() => _scheduleNotify = v)),
              ),
              _settingsRow(
                Icons.warning_amber_outlined,
                '错误提醒',
                _toggle(value: _errorNotify, onChanged: (v) => setState(() => _errorNotify = v)),
              ),
            ],
          ),
          _buildSection(
            title: '关于',
            children: [
              _settingsRow(
                Icons.description_outlined,
                '用户协议',
                _arrow(),
                onTap: _showAgreement,
              ),
              _settingsRow(
                Icons.privacy_tip_outlined,
                '隐私政策',
                _arrow(),
                onTap: _showPrivacy,
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // ===== Header — 简洁 sticky header =====
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: _bg,
        border: Border(bottom: BorderSide(color: _divider, width: 1)),
      ),
      child: Row(
        children: [
          Icon(Icons.terminal, color: _primary, size: 24),
          const SizedBox(width: 8),
          Text(
            '设置',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: _foreground,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  // ===== 应用信息卡 =====
  Widget _buildAppInfoCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _cardBg,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A1F1A15),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_primaryLight, _primary],
              ),
            ),
            child: const Icon(Icons.auto_fix_high, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '超级执行器',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: _foreground,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'v1.0.0',
                style: TextStyle(
                  fontSize: 12,
                  color: _textMid,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ===== 分组 =====
  Widget _buildSection({required String title, required List<Widget> children}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(title),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: _cardBg,
            border: Border.all(color: _border),
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A1F1A15),
                blurRadius: 2,
                offset: Offset(0, 1),
              ),
            ],
          ),
          child: Column(
            children: [
              for (int i = 0; i < children.length; i++) ...[
                children[i],
                if (i < children.length - 1)
                  Divider(color: _divider, height: 1, thickness: 1),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // ===== 分组标题: 左侧4x18新芽绿竖条 + 文字 =====
  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              color: _primary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: _textMid,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  // ===== 设置行: 图标 + 标题 + 右侧组件 =====
  Widget _settingsRow(IconData icon, String label, Widget trailing, {VoidCallback? onTap}) {
    final child = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Row(
        children: [
          Icon(icon, size: 20, color: _textMid),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _foreground,
              ),
            ),
          ),
          trailing,
        ],
      ),
    );
    if (onTap != null) {
      return GestureDetector(onTap: onTap, behavior: HitTestBehavior.opaque, child: child);
    }
    return child;
  }

  // ===== 自定义开关: activeColor 新芽绿 =====
  Widget _toggle({required bool value, required ValueChanged<bool> onChanged}) {
    return SizedBox(
      width: 44,
      height: 26,
      child: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: _primary,
        inactiveThumbColor: Colors.white,
        inactiveTrackColor: _border,
        trackOutlineWidth: WidgetStateProperty.all(0),
      ),
    );
  }

  // ===== 右侧值文字 =====
  Widget _valueText(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 13,
        color: _textMid,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }

  // ===== 右侧值 + 下拉箭头 =====
  Widget _valueWithDropdown(String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          text,
          style: TextStyle(
            fontSize: 13,
            color: _textMid,
          ),
        ),
        const SizedBox(width: 4),
        Icon(Icons.keyboard_arrow_down, size: 16, color: _textLight),
      ],
    );
  }

  // ===== 右侧值 + 右箭头 =====
  Widget _valueWithArrow(String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          text,
          style: TextStyle(
            fontSize: 13,
            color: _textMid,
          ),
        ),
        const SizedBox(width: 4),
        Icon(Icons.chevron_right, size: 18, color: _textLight),
      ],
    );
  }

  // ===== 右箭头 =====
  Widget _arrow() {
    return Icon(Icons.chevron_right, size: 18, color: _textLight);
  }

  // ===== 用户协议 =====
  void _showAgreement() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.description_outlined, color: _primary, size: 24),
            const SizedBox(width: 8),
            const Text('用户协议', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Text(
              '超级执行器用户协议\n\n'
              '1. 本应用是一款本地自动化脚本执行工具，所有脚本均在您的设备本地运行。\n\n'
              '2. 您应为自己创建和执行的脚本内容承担全部责任。请确保您的自动化操作符合相关法律法规及目标应用的使用条款。\n\n'
              '3. 请勿将本应用用于任何非法、侵权或破坏性的用途，包括但不限于批量注册、恶意刷量、欺诈等行为。\n\n'
              '4. 本应用提供的无障碍服务仅用于辅助执行您自主编写的自动化脚本，不会在后台收集或上传任何个人数据。\n\n'
              '5. 使用本应用可能导致的目标应用账号风险（如封号、限制等）由您自行承担，开发者不承担任何连带责任。\n\n'
              '6. 继续使用本应用即表示您已阅读并同意本协议的全部条款。',
              style: TextStyle(fontSize: 13, color: _textMid, height: 1.6),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('已阅读', style: TextStyle(fontWeight: FontWeight.w700))),
        ],
      ),
    );
  }

  // ===== 隐私政策 =====
  void _showPrivacy() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.privacy_tip_outlined, color: _primary, size: 24),
            const SizedBox(width: 8),
            const Text('隐私政策', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Text(
              '超级执行器隐私政策\n\n'
              '1. 数据存储：本应用的所有数据（脚本、设置、日志）均存储在您的设备本地，不会上传至任何服务器。\n\n'
              '2. 无障碍服务：本应用使用无障碍服务执行自动化操作（点击、滑动、输入等）。该服务仅在您主动运行脚本时工作，不会监控或记录您的日常操作。\n\n'
              '3. 权限说明：本应用可能请求悬浮窗权限（显示执行状态）、存储权限（导入导出脚本）等，所有权限均仅用于实现应用功能。\n\n'
              '4. 网络访问：本应用为纯本地应用，不主动进行任何网络通信。如需导入在线脚本，需您手动操作。\n\n'
              '5. 数据安全：您的脚本内容可能包含操作坐标和应用信息，请注意妥善保管，避免泄露敏感信息。\n\n'
              '6. 本政策可能随应用更新而调整，更新后的政策自应用启动时生效。',
              style: TextStyle(fontSize: 13, color: _textMid, height: 1.6),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('已阅读', style: TextStyle(fontWeight: FontWeight.w700))),
        ],
      ),
    );
  }
}
