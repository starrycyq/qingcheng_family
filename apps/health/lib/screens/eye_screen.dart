import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:reminder/reminder.dart';
import '../models/health_models.dart';
import '../state/health_state.dart';

/// 护眼提醒页面 - 对齐设计稿（新芽绿配色）
class EyeScreen extends StatelessWidget {
  const EyeScreen({super.key});

  // 设计稿配色：新芽绿
  static const Color _sprout = QColors.sproutGreen; // #4CAF50
  static const Color _sproutLight = Color(0xFF66BB6A);

  // 20-20-20 法则卡片配色（对齐设计稿 state-info / state-success）
  static const Color _ruleInfo = Color(0xFF3B82F6);
  static const Color _ruleSuccess = Color(0xFF10B981);

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<HealthState>();
    final eye = state.eyeReminder;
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
                  _buildStatusCard(eye),
                  const SizedBox(height: 24),

                  // 20-20-20法则
                  _buildSectionTitle('20-20-20 法则', theme),
                  const SizedBox(height: 12),
                  _buildRuleGrid(theme),
                  const SizedBox(height: 24),

                  // 提醒设置
                  _buildSectionTitle('提醒设置', theme),
                  const SizedBox(height: 12),
                  _buildSettingsCard(context, state, eye, theme),
                  const SizedBox(height: 24),

                  // 快捷操作
                  _buildSectionTitle('快捷操作', theme),
                  const SizedBox(height: 12),
                  _buildQuickAction(context, theme),
                  const SizedBox(height: 24),

                  // 护眼小贴士
                  _buildSectionTitle('护眼小贴士', theme),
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

  Widget _buildSubHeader(BuildContext context, QThemeData theme, double topInset) {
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
                  '护眼提醒',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: theme.textPrimary,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '20-20-20护眼法则',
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

  // ==================== 状态卡片（渐变） ====================

  Widget _buildStatusCard(EyeReminder eye) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_sprout, _sproutLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _sprout.withValues(alpha: 0.3),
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
            child: const Icon(Icons.visibility, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 16),
          // 状态文字
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eye.enabled ? '每${eye.intervalMinutes}分钟提醒' : '提醒已关闭',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  eye.enabled ? '看远处20秒，放松眼睛' : '开启后定时提醒护眼休息',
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

  // ==================== 20-20-20 法则网格 ====================

  Widget _buildRuleGrid(QThemeData theme) {
    return Row(
      children: [
        Expanded(
          child: _buildRuleCard(
            '20',
            '分钟',
            '每用眼20分钟',
            _sprout,
            theme,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildRuleCard(
            '20',
            '英尺',
            '看20英尺远处',
            _ruleInfo,
            theme,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildRuleCard(
            '20',
            '秒',
            '持续20秒',
            _ruleSuccess,
            theme,
          ),
        ),
      ],
    );
  }

  Widget _buildRuleCard(
    String number,
    String unit,
    String desc,
    Color color,
    QThemeData theme,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Text(
            number,
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: color,
              height: 1.1,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            unit,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: theme.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            desc,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              height: 1.4,
              color: theme.textHint,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // ==================== 提醒设置卡片 ====================

  Widget _buildSettingsCard(
    BuildContext context,
    HealthState state,
    EyeReminder eye,
    QThemeData theme,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: QColors.warmBorder),
        boxShadow: QShadows.warmSm,
      ),
      child: Column(
        children: [
          // 启用提醒开关行
          _buildToggleRow(
            '启用提醒',
            eye.enabled ? '已开启 · 每${eye.intervalMinutes}分钟' : '已关闭',
            eye.enabled,
            (v) async {
              await state.updateEyeReminder(eye.copyWith(enabled: v));

              // 更新提醒服务
              if (v) {
                // 启用护眼提醒 - 使用系统默认声音和温和震动
                final config = ReminderConfig(
                  type: ReminderType.EYE,
                  enabled: true,
                  repeatType: ReminderRepeatType.CUSTOM_INTERVAL,
                  customIntervalMinutes: eye.intervalMinutes,
                  title: '让眼睛休息一下',
                  body: '您已经用眼较长时间了，休息一下吧',
                  soundEnabled: true,
                  soundPath: 'default', // 使用系统默认声音
                  vibrationEnabled: true,
                  vibrationPattern: [0, 400, 200, 400], // 温和震动
                  priority: ReminderPriority.DEFAULT,
                  channelId: 'eye_channel',
                  channelName: '护眼提醒',
                  channelDescription: '定时护眼休息提醒',
                );

                await ReminderService.instance.eyeReminder(
                  config: config,
                  intervalMinutes: eye.intervalMinutes,
                );
              } else {
                // 禁用护眼提醒
                await ReminderService.instance.cancelReminder(
                  ReminderType.EYE,
                );
              }
            },
            theme,
          ),
          if (eye.enabled) ...[
            Divider(height: 1, thickness: 1, color: QColors.warmDivider),
            // 提醒间隔
            _buildIntervalSelector(eye, state, theme),
            Divider(height: 1, thickness: 1, color: QColors.warmDivider),
            // 活跃时段
            _buildTimeRangeRow(
              '活跃时段',
              '${eye.startHour.toString().padLeft(2, '0')}:00 - ${eye.endHour.toString().padLeft(2, '0')}:00',
              () => _editTimeRange(context, eye, state),
              theme,
            ),
          ],
        ],
      ),
    );
  }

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
                    color: value ? _sprout : theme.textHint,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: _sprout,
            activeThumbColor: Colors.white,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: QColors.warmBorder,
          ),
        ],
      ),
    );
  }

  Widget _buildIntervalSelector(
    EyeReminder eye,
    HealthState state,
    QThemeData theme,
  ) {
    const intervals = [15, 20, 30, 45, 60];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '提醒间隔',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: theme.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: intervals.map((min) {
              final isSelected = eye.intervalMinutes == min;
              return GestureDetector(
                onTap: () async {
                  await state.updateEyeReminder(
                    eye.copyWith(intervalMinutes: min),
                  );

                  // 更新提醒服务
                  if (eye.enabled) {
                    final config = ReminderConfig(
                      type: ReminderType.EYE,
                      enabled: true,
                      repeatType: ReminderRepeatType.CUSTOM_INTERVAL,
                      customIntervalMinutes: min,
                      title: '让眼睛休息一下',
                      body: '您已经用眼较长时间了，休息一下吧',
                      soundEnabled: true,
                      soundPath: 'default',
                      vibrationEnabled: true,
                      vibrationPattern: [0, 400, 200, 400],
                      priority: ReminderPriority.DEFAULT,
                      channelId: 'eye_channel',
                      channelName: '护眼提醒',
                      channelDescription: '定时护眼休息提醒',
                    );

                    await ReminderService.instance.eyeReminder(
                      config: config,
                      intervalMinutes: min,
                    );
                  }
                },
                child: Container(
                  height: 32,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected ? _sprout : theme.cardColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected ? _sprout : QColors.warmBorder,
                    ),
                  ),
                  child: Text(
                    '$min分钟',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? QColors.pureWhite
                          : theme.textSecondary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeRangeRow(
    String title,
    String value,
    VoidCallback onTap,
    QThemeData theme,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            // 36x36 图标容器（accent 10% tint）
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: _sprout.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.access_time, size: 18, color: _sprout),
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
            // 数值
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: theme.textHint,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right, color: theme.textHint, size: 20),
          ],
        ),
      ),
    );
  }

  Future<void> _editTimeRange(
    BuildContext context,
    EyeReminder eye,
    HealthState state,
  ) async {
    final startHourController = TextEditingController(
      text: eye.startHour.toString(),
    );
    final endHourController = TextEditingController(
      text: eye.endHour.toString(),
    );

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('设置时间段'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 开始时间
            const Text(
              '开始时间(时)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: startHourController,
              keyboardType: TextInputType.number,
              maxLength: 2,
              decoration: const InputDecoration(
                hintText: '0-23',
                counterText: '',
                suffixText: '时',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            // 结束时间
            const Text(
              '结束时间(时)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: endHourController,
              keyboardType: TextInputType.number,
              maxLength: 2,
              decoration: const InputDecoration(
                hintText: '0-23',
                counterText: '',
                suffixText: '时',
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
              final startHour = int.tryParse(startHourController.text);
              final endHour = int.tryParse(endHourController.text);
              if (startHour != null &&
                  endHour != null &&
                  startHour >= 0 &&
                  startHour < 24 &&
                  endHour >= 0 &&
                  endHour < 24) {
                state.updateEyeReminder(
                  eye.copyWith(startHour: startHour, endHour: endHour),
                );
                Navigator.pop(ctx);
              }
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  // ==================== 快捷操作 ====================

  Widget _buildQuickAction(BuildContext context, QThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: QColors.warmBorder),
        boxShadow: QShadows.warmSm,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('请远眺20英尺外20秒，放松眼睛'),
                duration: Duration(seconds: 3),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                // 44x44 图标容器
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _sprout.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.visibility, size: 22, color: _sprout),
                ),
                const SizedBox(width: 12),
                // 文字
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '开始护眼休息',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: theme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '远眺20秒放松眼睛',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w400,
                          color: theme.textHint,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, size: 20, color: theme.textHint),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==================== 护眼小贴士 ====================

  Widget _buildTipsCard(QThemeData theme) {
    const tips = [
      '遵循20-20-20法则保护眼睛',
      '长时间用眼后做眼保健操缓解疲劳',
      '保持屏幕与眼睛50-70cm距离',
      '确保光线充足，避免在暗处看屏幕',
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: QColors.warmBorder),
        boxShadow: QShadows.warmSm,
      ),
      child: Column(
        children: tips
            .map((tip) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        margin: const EdgeInsets.only(top: 7, right: 12),
                        decoration: const BoxDecoration(
                          color: _sprout,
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
                ))
            .toList(),
      ),
    );
  }
}
