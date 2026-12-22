import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:reminder/reminder.dart';
import '../models/health_models.dart';
import '../state/health_state.dart';

/// 睡眠准备页面 - 对齐设计稿（信息蓝配色）
class SleepScreen extends StatelessWidget {
  const SleepScreen({super.key});

  // 设计稿配色：信息蓝
  static const Color _infoBlue = Color(0xFF3B82F6);
  static const Color _infoBlueLight = Color(0xFF60A5FA);

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<HealthState>();
    final sleep = state.sleepReminder;
    final topInset = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            // 子页面头部
            _buildSubHeader(context, theme, topInset),
            // 内容区
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 48),
                children: [
                  // 状态卡片
                  _buildStatusCard(sleep),
                  const SizedBox(height: 24),

                  // 提醒设置
                  _buildSectionTitle('提醒设置', theme),
                  const SizedBox(height: 12),
                  _buildSettingsCard(context, sleep, state, theme),

                  const SizedBox(height: 24),

                  // 睡前准备
                  _buildSectionTitle('睡前准备', theme),
                  const SizedBox(height: 12),
                  _buildPrepCard(sleep, state, theme),

                  const SizedBox(height: 24),

                  // 睡眠小贴士
                  _buildSectionTitle('睡眠小贴士', theme),
                  const SizedBox(height: 12),
                  _buildTipsCard(theme),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== 子页面头部 ====================

  Widget _buildSubHeader(
    BuildContext context,
    QThemeData theme,
    double topInset,
  ) {
    return Container(
      height: 56 + topInset,
      padding: EdgeInsets.only(top: topInset, left: 8, right: 8),
      child: Row(
        children: [
          // 返回按钮
          SizedBox(
            width: 40,
            height: 40,
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => Navigator.of(context).maybePop(),
                child: const Icon(Icons.arrow_back, size: 20),
              ),
            ),
          ),
          // 标题 + 副标题
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '睡眠准备',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: theme.textPrimary,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '提前断网，安心入睡',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: theme.textHint,
                  ),
                ),
              ],
            ),
          ),
          // 右侧占位（与返回按钮对称）
          const SizedBox(width: 40),
        ],
      ),
    );
  }

  // ==================== 状态卡片 ====================

  Widget _buildStatusCard(SleepReminder sleep) {
    final chips = <Widget>[];
    if (sleep.disconnectWifi) chips.add(_buildHeroChip('断网'));
    if (sleep.nightMode) chips.add(_buildHeroChip('夜间模式'));
    if (sleep.dndMode) chips.add(_buildHeroChip('勿扰'));

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_infoBlue, _infoBlueLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _infoBlue.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          // 48x48 图标容器
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.bedtime, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 16),
          // 状态文字
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sleep.enabled
                      ? '${sleep.prepareTime} 准备睡觉'
                      : '提醒已关闭',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                if (sleep.enabled && chips.isNotEmpty)
                  Wrap(spacing: 6, runSpacing: 6, children: chips)
                else
                  Text(
                    sleep.enabled ? '已开启睡眠准备提醒' : '开启后定时提醒准备睡觉',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withValues(alpha: 0.92),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }

  // ==================== 章节标题 ====================

  Widget _buildSectionTitle(String title, QThemeData theme) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: theme.textPrimary,
      ),
    );
  }

  // ==================== 提醒设置卡片 ====================

  Widget _buildSettingsCard(
    BuildContext context,
    SleepReminder sleep,
    HealthState state,
    QThemeData theme,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: QColors.warmBorder),
      ),
      child: Column(
        children: [
          // 启用提醒开关行
          _buildToggleRow(
            '启用提醒',
            sleep.enabled ? '已开启 · ${sleep.prepareTime}' : '已关闭',
            sleep.enabled,
            (v) async {
              await state.updateSleepReminder(sleep.copyWith(enabled: v));

              // 更新提醒服务
              if (v) {
                // 启用睡眠提醒 - 使用系统默认声音和温和震动
                final parts = sleep.prepareTime.split(':');
                final hour = int.tryParse(parts[0]) ?? 22;
                final minute = int.tryParse(parts[1]) ?? 0;

                final config = ReminderConfig(
                  type: ReminderType.SLEEP,
                  enabled: true,
                  hour: hour,
                  minute: minute,
                  repeatType: ReminderRepeatType.DAILY,
                  title: '该休息了',
                  body: '现在是休息时间，早点睡吧',
                  soundEnabled: true,
                  soundPath: 'default', // 使用系统默认声音
                  vibrationEnabled: true,
                  vibrationPattern: [0, 800, 400, 800], // 温和震动
                  priority: ReminderPriority.HIGH,
                  channelId: 'sleep_channel',
                  channelName: '睡眠提醒',
                  channelDescription: '按时作息提醒',
                  customData: {
                    'disconnectWifi': sleep.disconnectWifi, // WiFi断开检测
                  },
                );

                await ReminderService.instance.sleepReminder(
                  config: config,
                  hour: hour,
                  minute: minute,
                );
              } else {
                // 禁用睡眠提醒
                await ReminderService.instance.cancelReminder(
                  ReminderType.SLEEP,
                );
              }
            },
            theme,
          ),
          if (sleep.enabled) ...[
            Divider(height: 1, thickness: 1, color: QColors.warmDivider),
            // 提醒时间
            _buildTimeRow(
              icon: Icons.bedtime,
              title: '提醒时间',
              value: sleep.prepareTime,
              onTap: () => _selectTime(context, sleep, state),
              theme: theme,
            ),
          ],
        ],
      ),
    );
  }

  // ==================== 睡前准备卡片 ====================

  Widget _buildPrepCard(
    SleepReminder sleep,
    HealthState state,
    QThemeData theme,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: QColors.warmBorder),
      ),
      child: Column(
        children: [
          _buildIconToggleRow(
            icon: Icons.wifi_off,
            title: '断开WiFi',
            subtitle: '睡前自动断开网络连接',
            value: sleep.disconnectWifi,
            onChanged: (v) => state.updateSleepReminder(
              sleep.copyWith(disconnectWifi: v),
            ),
            theme: theme,
          ),
          Divider(height: 1, thickness: 1, color: QColors.warmDivider),
          _buildIconToggleRow(
            icon: Icons.dark_mode,
            title: '夜间模式',
            subtitle: '降低屏幕亮度和色温',
            value: sleep.nightMode,
            onChanged: (v) => state.updateSleepReminder(
              sleep.copyWith(nightMode: v),
            ),
            theme: theme,
          ),
          Divider(height: 1, thickness: 1, color: QColors.warmDivider),
          _buildIconToggleRow(
            icon: Icons.do_not_disturb_on,
            title: '勿扰模式',
            subtitle: '静音通知和来电',
            value: sleep.dndMode,
            onChanged: (v) => state.updateSleepReminder(
              sleep.copyWith(dndMode: v),
            ),
            theme: theme,
          ),
        ],
      ),
    );
  }

  // ==================== 行组件 ====================

  /// 无图标的开关行（启用提醒）
  Widget _buildToggleRow(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
    QThemeData theme,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: theme.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: value ? _infoBlue : theme.textHint,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: _infoBlue,
            activeThumbColor: Colors.white,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: QColors.warmBorder,
          ),
        ],
      ),
    );
  }

  /// 带图标的开关行（断开WiFi / 夜间模式 / 勿扰模式）
  Widget _buildIconToggleRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required QThemeData theme,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          // 36x36 图标容器（信息蓝 10% 着色）
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _infoBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: _infoBlue),
          ),
          const SizedBox(width: 12),
          // 标题 + 副标题
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: theme.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: theme.textHint,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: _infoBlue,
            activeThumbColor: Colors.white,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: QColors.warmBorder,
          ),
        ],
      ),
    );
  }

  /// 时间设置行（提醒时间）
  Widget _buildTimeRow({
    required IconData icon,
    required String title,
    required String value,
    required VoidCallback onTap,
    required QThemeData theme,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            // 36x36 图标容器（信息蓝 10% 着色）
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: _infoBlue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 18, color: _infoBlue),
            ),
            const SizedBox(width: 12),
            // 标题
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: theme.textPrimary,
                ),
              ),
            ),
            // 时间值
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: _infoBlue,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right, size: 20, color: theme.textHint),
          ],
        ),
      ),
    );
  }

  // ==================== 时间选择对话框 ====================

  Future<void> _selectTime(
    BuildContext context,
    SleepReminder sleep,
    HealthState state,
  ) async {
    final parts = sleep.prepareTime.split(':');
    final hourController = TextEditingController(text: parts[0]);
    final minuteController = TextEditingController(text: parts[1]);

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('设置提醒时间'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 时输入
            const Text(
              '时',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: hourController,
              keyboardType: TextInputType.number,
              maxLength: 2,
              decoration: const InputDecoration(
                hintText: '00-23',
                counterText: '',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            // 分输入
            const Text(
              '分',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: minuteController,
              keyboardType: TextInputType.number,
              maxLength: 2,
              decoration: const InputDecoration(
                hintText: '00-59',
                counterText: '',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              final hour = int.tryParse(hourController.text);
              final minute = int.tryParse(minuteController.text);
              if (hour != null &&
                  minute != null &&
                  hour >= 0 &&
                  hour < 24 &&
                  minute >= 0 &&
                  minute < 60) {
                final timeStr =
                    '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
                state.updateSleepReminder(sleep.copyWith(prepareTime: timeStr));
                Navigator.pop(ctx);
              }
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  // ==================== 睡眠小贴士 ====================

  Widget _buildTipsCard(QThemeData theme) {
    const tips = [
      '成人每天需要7-9小时睡眠',
      '建议睡前1小时放下电子设备',
      '固定作息时间有助于提高睡眠质量',
      '睡前避免咖啡因和剧烈运动',
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: QColors.warmBorder),
      ),
      child: Column(
        children: tips
            .map(
              (tip) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      margin: const EdgeInsets.only(top: 7, right: 12),
                      decoration: const BoxDecoration(
                        color: _infoBlue,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        tip,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          height: 1.5,
                          color: theme.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
