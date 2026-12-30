import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:reminder/reminder.dart';
import '../models/health_models.dart';
import '../state/health_state.dart';

/// 经期提醒页面 - 对齐设计稿（火焰橙红配色）
class PeriodScreen extends StatelessWidget {
  const PeriodScreen({super.key});

  // 设计稿配色：火焰橙红
  static const Color _flame = Color(0xFFE64A19);
  static const Color _flameLight = Color(0xFFFF6B35);

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<HealthState>();
    final period = state.periodReminder;
    final topInset = MediaQuery.of(context).padding.top;

    final nextPeriod = period.predictNextPeriod();
    final daysUntil = period.daysUntilNextPeriod();
    final isInPeriod = period.isInPeriod();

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
                  _buildStatusCard(period, nextPeriod, daysUntil, isInPeriod),
                  const SizedBox(height: 24),

                  // 提醒设置
                  _buildSectionTitle('提醒设置', theme),
                  const SizedBox(height: 12),
                  _buildSettingsCard(context, state, period, theme),

                  const SizedBox(height: 24),

                  // 记录经期
                  _buildSectionTitle('记录经期', theme),
                  const SizedBox(height: 12),
                  _buildRecordCard(context, state, period, theme),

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
                  '经期提醒',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: theme.textPrimary,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '贴心预测，提前准备',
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

  Widget _buildStatusCard(
    PeriodReminder period,
    String nextPeriod,
    int? daysUntil,
    bool isInPeriod,
  ) {
    String statusText;
    String subtitleText;
    IconData statusIcon;

    if (!period.enabled) {
      statusText = '提醒已关闭';
      subtitleText = '开启后可预测经期';
      statusIcon = Icons.calendar_month;
    } else if (isInPeriod) {
      statusText = '经期中';
      subtitleText = '注意休息，保持温暖';
      statusIcon = Icons.favorite;
    } else if (daysUntil != null && daysUntil <= period.remindBefore && daysUntil >= 0) {
      statusText = '经期即将到来';
      subtitleText = '还有$daysUntil天，提前准备';
      statusIcon = Icons.calendar_month;
    } else if (period.lastDate.isEmpty) {
      statusText = '请记录上次经期';
      subtitleText = '记录后可预测下次时间';
      statusIcon = Icons.calendar_today;
    } else {
      statusText = '下次经期：$nextPeriod';
      subtitleText = daysUntil != null ? '还有$daysUntil天' : '';
      statusIcon = Icons.event;
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_flame, _flameLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _flame.withValues(alpha: 0.3),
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
            child: Icon(statusIcon, color: Colors.white, size: 26),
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
    HealthState state,
    PeriodReminder period,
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
            period.enabled ? '已开启 · 提前${period.remindBefore}天' : '已关闭',
            period.enabled,
            (v) async {
              await state.updatePeriodReminder(period.copyWith(enabled: v));
              if (v) {
                final config = ReminderConfig(
                  type: ReminderType.PERIOD,
                  enabled: true,
                  repeatType: ReminderRepeatType.CUSTOM_INTERVAL,
                  customIntervalMinutes: period.cycleDays * 24 * 60,
                  title: '经期提醒',
                  body: '您的经期即将到来，请注意身体',
                  soundEnabled: true,
                  soundPath: 'default',
                  vibrationEnabled: false,
                  vibrationPattern: null,
                  priority: ReminderPriority.DEFAULT,
                  channelId: 'period_channel',
                  channelName: '经期提醒',
                  channelDescription: '经期周期追踪提醒',
                  customData: {
                    'cycleDays': period.cycleDays,
                    'durationDays': period.durationDays,
                    'remindBefore': period.remindBefore,
                  },
                );
                await ReminderService.instance.periodReminder(
                  config: config,
                  cycleDays: period.cycleDays,
                );
              } else {
                await ReminderService.instance.cancelReminder(ReminderType.PERIOD);
              }
            },
            theme,
          ),
          if (period.enabled) ...[
            Divider(height: 1, thickness: 1, color: QColors.warmDivider),
            // 周期天数
            _buildStepperRow(
              icon: Icons.repeat,
              title: '周期天数',
              subtitle: '两次经期间隔天数',
              value: '${period.cycleDays}天',
              onDecrease: period.cycleDays > 20
                  ? () => state.updatePeriodReminder(
                        period.copyWith(cycleDays: period.cycleDays - 1),
                      )
                  : null,
              onIncrease: period.cycleDays < 45
                  ? () => state.updatePeriodReminder(
                        period.copyWith(cycleDays: period.cycleDays + 1),
                      )
                  : null,
              theme: theme,
            ),
            Divider(height: 1, thickness: 1, color: QColors.warmDivider),
            // 持续天数
            _buildStepperRow(
              icon: Icons.date_range,
              title: '持续天数',
              subtitle: '单次经期持续天数',
              value: '${period.durationDays}天',
              onDecrease: period.durationDays > 2
                  ? () => state.updatePeriodReminder(
                        period.copyWith(durationDays: period.durationDays - 1),
                      )
                  : null,
              onIncrease: period.durationDays < 10
                  ? () => state.updatePeriodReminder(
                        period.copyWith(durationDays: period.durationDays + 1),
                      )
                  : null,
              theme: theme,
            ),
            Divider(height: 1, thickness: 1, color: QColors.warmDivider),
            // 提前提醒
            _buildStepperRow(
              icon: Icons.notifications_active,
              title: '提前提醒',
              subtitle: '经期前几天开始提醒',
              value: '${period.remindBefore}天',
              onDecrease: period.remindBefore > 1
                  ? () => state.updatePeriodReminder(
                        period.copyWith(remindBefore: period.remindBefore - 1),
                      )
                  : null,
              onIncrease: period.remindBefore < 7
                  ? () => state.updatePeriodReminder(
                        period.copyWith(remindBefore: period.remindBefore + 1),
                      )
                  : null,
              theme: theme,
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
                    color: value ? _flame : theme.textHint,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: _flame,
            activeThumbColor: Colors.white,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: QColors.warmBorder,
          ),
        ],
      ),
    );
  }

  Widget _buildStepperRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required String value,
    required VoidCallback? onDecrease,
    required VoidCallback? onIncrease,
    required QThemeData theme,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          // 36x36 图标容器
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _flame.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: _flame),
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
          // 步进器
          Row(
            children: [
              // 减少按钮
              SizedBox(
                width: 32,
                height: 32,
                child: Material(
                  color: onDecrease != null
                      ? _flame.withValues(alpha: 0.1)
                      : _flame.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: onDecrease,
                    child: Icon(
                      Icons.remove,
                      size: 16,
                      color: onDecrease != null ? _flame : _flame.withValues(alpha: 0.4),
                    ),
                  ),
                ),
              ),
              // 数值
              Container(
                width: 48,
                alignment: Alignment.center,
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: theme.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              // 增加按钮
              SizedBox(
                width: 32,
                height: 32,
                child: Material(
                  color: onIncrease != null
                      ? _flame.withValues(alpha: 0.1)
                      : _flame.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: onIncrease,
                    child: Icon(
                      Icons.add,
                      size: 16,
                      color: onIncrease != null ? _flame : _flame.withValues(alpha: 0.4),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==================== 记录经期卡片 ====================

  Widget _buildRecordCard(
    BuildContext context,
    HealthState state,
    PeriodReminder period,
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
          onTap: () async {
            // 月日选择器（不用日历那么复杂）
            final now = DateTime.now();
            int month = now.month;
            int day = now.day;
            final picked = await showDialog<({int m, int d})>(
              context: context,
              builder: (ctx) => StatefulBuilder(
                builder: (ctx, setSt) => AlertDialog(
                  title: const Text('选择经期开始日期'),
                  content: SizedBox(
                    width: 260,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // 月份下拉
                        Row(
                          children: [
                            const Text('月'),
                            const Spacer(),
                            DropdownButton<int>(
                              value: month,
                              items: [
                                for (var i = 1; i <= 12; i++)
                                  DropdownMenuItem(value: i, child: Text('$i月')),
                              ],
                              onChanged: (v) => setSt(() => month = v!),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        // 日期下拉
                        Row(
                          children: [
                            const Text('日'),
                            const Spacer(),
                            DropdownButton<int>(
                              value: day,
                              items: [
                                for (var i = 1; i <= 31; i++)
                                  DropdownMenuItem(value: i, child: Text('$i日')),
                              ],
                              onChanged: (v) => setSt(() => day = v!),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('取消'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(ctx, (m: month, d: day)),
                      child: const Text('确定'),
                    ),
                  ],
                ),
              ),
            );
            if (picked != null) {
              final dateStr =
                  '${now.year}-${picked.m.toString().padLeft(2, '0')}-${picked.d.toString().padLeft(2, '0')}';
              await state.recordPeriodStartOn(dateStr);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('已记录 $dateStr 为经期开始'),
                    duration: const Duration(seconds: 1),
                  ),
                );
              }
            }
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
                    color: _flame.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.event_available, size: 22, color: _flame),
                ),
                const SizedBox(width: 12),
                // 文字
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        period.lastDate.isNotEmpty
                            ? '经期开始：${period.lastDate}'
                            : '记录经期开始',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: theme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        period.lastDate.isNotEmpty
                            ? '上次记录：${period.lastDate}'
                            : '点击记录今日经期',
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
      '平均周期28天，21-35天均属正常',
      '经期前可能出现情绪波动和身体不适',
      '保持规律作息有助缓解经期不适',
      '记录经期有助于预测下次时间',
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
                          color: _flame,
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
