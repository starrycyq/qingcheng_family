import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:reminder/reminder.dart';
import '../models/health_models.dart';
import '../state/health_state.dart';

/// 久坐提醒页面 - 对齐设计稿（森林绿配色）
class SitScreen extends StatelessWidget {
  const SitScreen({super.key});

  // 设计稿配色：森林绿
  static const Color _forest = Color(0xFF1A4B3D);
  static const Color _forestLight = Color(0xFF2E5D4A);

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<HealthState>();
    final sit = state.sitReminder;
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
                  _buildStatusCard(sit),
                  const SizedBox(height: 24),

                  // 提醒设置
                  _buildSectionTitle('提醒设置', theme),
                  const SizedBox(height: 12),
                  _buildSettingsCard(context, sit, state, theme),

                  const SizedBox(height: 24),

                  // 快捷操作
                  _buildSectionTitle('快捷操作', theme),
                  const SizedBox(height: 12),
                  _buildQuickActionCard(context, sit, state, theme),

                  const SizedBox(height: 24),

                  // 健康小贴士
                  _buildSectionTitle('健康小贴士', theme),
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
                  '久坐提醒',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: theme.textPrimary,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '定时起身，活动筋骨',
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

  Widget _buildStatusCard(SitReminder sit) {
    final statusText =
        sit.enabled ? '每${sit.intervalMinutes}分钟提醒' : '提醒已关闭';
    final subtitleText = sit.enabled
        ? '${sit.startHour.toString().padLeft(2, '0')}:00 - ${sit.endHour.toString().padLeft(2, '0')}:00 活跃'
        : '开启后定时提醒起身';

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_forest, _forestLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _forest.withValues(alpha: 0.3),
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
            child: const Icon(Icons.event_seat, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 16),
          // 状态文字
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  statusText,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitleText,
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

  // ==================== 设置卡片 ====================

  Widget _buildSettingsCard(
    BuildContext context,
    SitReminder sit,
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
            sit.enabled ? '已开启 · 每${sit.intervalMinutes}分钟' : '已关闭',
            sit.enabled,
            (v) async {
              await state.updateSitReminder(sit.copyWith(enabled: v));

              // 更新提醒服务
              if (v) {
                // 启用久坐提醒 - 使用系统默认声音和温和震动
                final config = ReminderConfig(
                  type: ReminderType.SIT,
                  enabled: true,
                  repeatType: ReminderRepeatType.CUSTOM_INTERVAL,
                  customIntervalMinutes: sit.intervalMinutes,
                  title: '该活动一下了',
                  body: '您已经坐了很久了，起来活动一下吧',
                  soundEnabled: true,
                  soundPath: 'default', // 使用系统默认声音
                  vibrationEnabled: true,
                  vibrationPattern: [0, 500, 200, 500], // 温和震动
                  priority: ReminderPriority.DEFAULT,
                  channelId: 'sit_channel',
                  channelName: '久坐提醒',
                  channelDescription: '定时起身活动提醒',
                );

                await ReminderService.instance.sitReminder(
                  config: config,
                  intervalMinutes: sit.intervalMinutes,
                );
              } else {
                // 禁用久坐提醒
                await ReminderService.instance.cancelReminder(
                  ReminderType.SIT,
                );
              }
            },
            theme,
          ),
          if (sit.enabled) ...[
            Divider(height: 1, thickness: 1, color: QColors.warmDivider),
            // 提醒间隔选择器
            _buildIntervalSelector(sit, state, theme),
            // 活跃时段行
            Divider(height: 1, thickness: 1, color: QColors.warmDivider),
            _buildTimeRangeRow(
              '活跃时段',
              '${sit.startHour.toString().padLeft(2, '0')}:00 - ${sit.endHour.toString().padLeft(2, '0')}:00',
              () => _editTimeRange(context, sit, state),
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
                    color: value ? _forest : theme.textHint,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: _forest,
            activeThumbColor: Colors.white,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: QColors.warmBorder,
          ),
        ],
      ),
    );
  }

  Widget _buildIntervalSelector(
    SitReminder sit,
    HealthState state,
    QThemeData theme,
  ) {
    const intervals = [30, 45, 60, 90, 120];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 标题 + 提示
          Row(
            children: [
              Text(
                '提醒间隔',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: theme.textPrimary,
                ),
              ),
              const Spacer(),
              Text(
                '选择提醒频率',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: theme.textHint,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // 间隔选择 chip
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: intervals.map((min) {
              final isSelected = sit.intervalMinutes == min;
              return GestureDetector(
                onTap: () async {
                  await state.updateSitReminder(
                    sit.copyWith(intervalMinutes: min),
                  );

                  // 更新提醒服务
                  if (sit.enabled) {
                    final config = ReminderConfig(
                      type: ReminderType.SIT,
                      enabled: true,
                      repeatType: ReminderRepeatType.CUSTOM_INTERVAL,
                      customIntervalMinutes: min,
                      title: '该活动一下了',
                      body: '您已经坐了很久了，起来活动一下吧',
                      soundEnabled: true,
                      soundPath: 'default',
                      vibrationEnabled: true,
                      vibrationPattern: [0, 500, 200, 500],
                      priority: ReminderPriority.DEFAULT,
                      channelId: 'sit_channel',
                      channelName: '久坐提醒',
                      channelDescription: '定时起身活动提醒',
                    );

                    await ReminderService.instance.sitReminder(
                      config: config,
                      intervalMinutes: min,
                    );
                  }
                },
                child: Container(
                  height: 32,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected ? _forest : QColors.warmMuted,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '$min分钟',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? Colors.white : theme.textHint,
                      fontFeatures: const [FontFeature.tabularFigures()],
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
            // 36x36 图标容器
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: _forest.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.access_time, size: 18, color: _forest),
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
                fontWeight: FontWeight.w700,
                color: _forest,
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

  // ==================== 快捷操作卡片 ====================

  Widget _buildQuickActionCard(
    BuildContext context,
    SitReminder sit,
    HealthState state,
    QThemeData theme,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: QColors.warmBorder),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            state.recordStandUp();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('已记录起身活动！'),
                duration: Duration(seconds: 1),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // 44x44 图标容器
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _forest.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.directions_walk, size: 22, color: _forest),
                ),
                const SizedBox(width: 12),
                // 文字
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '记录起身',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: theme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        sit.lastStandTime.isNotEmpty
                            ? '上次起身：${sit.lastStandTime}'
                            : '点击记录起身活动',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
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

  // ==================== 健康小贴士 ====================

  Widget _buildTipsCard(QThemeData theme) {
    const tips = [
      '久坐超过1小时会增加心血管风险',
      '建议每45-60分钟起身活动5分钟',
      '简单的伸展运动就能有效缓解',
      '站起来走动、倒杯水都是好选择',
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
                          color: _forest,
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

  // ==================== 时间段编辑对话框 ====================

  Future<void> _editTimeRange(
    BuildContext context,
    SitReminder sit,
    HealthState state,
  ) async {
    final startHourController = TextEditingController(
      text: sit.startHour.toString(),
    );
    final endHourController = TextEditingController(
      text: sit.endHour.toString(),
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
                state.updateSitReminder(
                  sit.copyWith(startHour: startHour, endHour: endHour),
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
}
