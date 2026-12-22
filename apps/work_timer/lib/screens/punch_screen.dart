import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/work_state.dart';

/// 打卡页面 - 对齐设计稿圆盘环绕式布局
class PunchScreen extends StatefulWidget {
  const PunchScreen({super.key});

  @override
  State<PunchScreen> createState() => _PunchScreenState();
}

class _PunchScreenState extends State<PunchScreen> {
  String _getWeekDay(DateTime date) {
    const days = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
    return days[date.weekday - 1];
  }

  String _formatTimer(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  String _formatShort(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    if (h > 0) return '${h}h ${m}m';
    return '${m}m';
  }

  double _getHourlyRate(WorkState state) {
    final s = state.currentSettings;
    switch (state.salaryMode) {
      case SalaryMode.hourly:
        return s.hourlyRate;
      case SalaryMode.daily:
        return s.dailyRate / 8;
      case SalaryMode.monthly:
        return s.monthlyRate / 21.75 / 8;
      case SalaryMode.hourlyWorker:
        return s.hourlyWorkerType == HourlyWorkerType.fixed
            ? s.fixedRate
            : s.rateBelow;
      case SalaryMode.equalPay:
        return s.baseSalary / 21.75 / 8;
      case SalaryMode.total:
        return 0;
    }
  }

  void _showEncouragement(String message, {Color? color}) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.celebration_rounded,
              color: color ?? QColors.warmBronzeLight,
              size: 18,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: QColors.warmForeground,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 80),
        duration: const Duration(seconds: 3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _onPunch(WorkState state, bool isWorking) {
    if (isWorking) {
      state.punchOut();
      _showEncouragement(
        Encouragement.getDone(),
        color: QColors.success,
      );
    } else {
      state.punchIn();
      _showEncouragement(
        Encouragement.getWorking(),
        color: QColors.warmBronzeLight,
      );
    }
  }

  // ==================== 设置底部菜单 ====================

  void _showSettingsSheet(WorkState state) {
    showModalBottomSheet(
      context: context,
      backgroundColor: QColors.warmCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(top: 12, bottom: 16),
                decoration: BoxDecoration(
                  color: QColors.warmBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              ListTile(
                leading: Icon(Icons.payments_rounded, color: QColors.warmBronze, size: 20),
                title: const Text('切换薪资模式', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                subtitle: Text('当前: ${state.salaryMode.label}', style: TextStyle(fontSize: 12, color: QColors.warmMutedForeground)),
                onTap: () {
                  Navigator.pop(ctx);
                  _showModePickerDialog(state);
                },
              ),
              ListTile(
                leading: Icon(Icons.engineering_rounded, color: QColors.warmBronze, size: 20),
                title: const Text('设置工作类型', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                subtitle: Text(
                  state.workType.isNotEmpty ? '当前: ${state.workType}' : '未设置',
                  style: TextStyle(fontSize: 12, color: QColors.warmMutedForeground),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _showWorkTypeDialog(state);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  // ==================== 薪资模式选择对话框 ====================

  void _showModePickerDialog(WorkState state) {
    showDialog(
      context: context,
      builder: (ctx) {
        return SimpleDialog(
          backgroundColor: QColors.warmCard,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('选择薪资模式', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          children: SalaryMode.values.map((mode) {
            final isSelected = state.salaryMode == mode;
            return SimpleDialogOption(
              onPressed: () {
                state.setSalaryMode(mode);
                Navigator.pop(ctx);
              },
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: mode.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      mode.label,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected ? QColors.warmBronze : QColors.warmForeground,
                      ),
                    ),
                  ),
                  if (isSelected)
                    Icon(Icons.check_rounded, size: 18, color: QColors.warmBronze),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }

  // ==================== 设置工种对话框 ====================

  void _showWorkTypeDialog(WorkState state) {
    final ctrl = TextEditingController(text: state.workType);
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: QColors.warmCard,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('设置工作类型', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          content: TextField(
            controller: ctrl,
            autofocus: true,
            style: TextStyle(fontSize: 15, color: QColors.warmForeground),
            decoration: InputDecoration(
              hintText: '如：搬砖、送外卖、前台...',
              hintStyle: TextStyle(fontSize: 14, color: QColors.warmSubtleForeground),
              filled: true,
              fillColor: QColors.warmBackground,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: QColors.warmBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: QColors.warmBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: QColors.warmBronze, width: 1.5),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('取消', style: TextStyle(color: QColors.warmMutedForeground, fontSize: 14, fontWeight: FontWeight.w600)),
            ),
            TextButton(
              onPressed: () {
                final text = ctrl.text.trim();
                if (text.isNotEmpty) {
                  state.setWorkType(text);
                }
                Navigator.pop(ctx);
              },
              child: Text('确定', style: TextStyle(color: QColors.warmBronze, fontSize: 14, fontWeight: FontWeight.w700)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<WorkState>();
    final now = state.currentTime;
    final isWorking = state.isPunchedIn;
    final isPaused = state.isPaused;

    final targetHours = 8.0;
    final currentHours = state.currentWorkHours;
    final progress = isWorking ? (currentHours / targetHours).clamp(0.0, 1.0) : 0.0;

    final estimatedEarning = isWorking
        ? state.todayFinishedStats.earning +
            state.currentWorkHours * _getHourlyRate(state)
        : state.todayFinishedStats.earning;

    final todayTotalDuration = state.todayDuration;

    return Scaffold(
      backgroundColor: QColors.warmBackground,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(now, theme, state),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 88),
                children: [
                  _buildPunchHero(
                    state, theme, isWorking, isPaused,
                    progress, estimatedEarning, now,
                  ),
                  const SizedBox(height: 20),
                  if (state.todayFinishedRecords.isNotEmpty) ...[
                    _buildTodayOverview(state, theme, todayTotalDuration),
                    const SizedBox(height: 16),
                  ],
                  _buildQuickActions(state, theme, isWorking),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== App Header ====================

  Widget _buildHeader(DateTime now, QThemeData theme, WorkState state) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: QColors.warmBackground,
        border: Border(
          bottom: BorderSide(color: QColors.warmDivider, width: 1),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Text(
                  '${now.month}月${now.day}日',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: QColors.warmForeground,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  _getWeekDay(now),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: QColors.warmMutedForeground,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '打工计时',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: QColors.warmForeground,
              letterSpacing: -0.01 * 16,
            ),
          ),
          const Expanded(child: SizedBox(width: 48)),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _showSettingsSheet(state),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: QColors.warmCard,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: QColors.warmBorder),
              ),
              child: Icon(
                Icons.settings_rounded,
                size: 18,
                color: QColors.warmMutedForeground,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== 圆盘环绕式核心区 ====================

  Widget _buildPunchHero(
    WorkState state, QThemeData theme, bool isWorking, bool isPaused,
    double progress, double estimatedEarning, DateTime now,
  ) {
    final activePunch = state.activePunch;
    final startStr = activePunch != null
        ? '${activePunch.punchIn.hour.toString().padLeft(2, '0')}:${activePunch.punchIn.minute.toString().padLeft(2, '0')}'
        : '--:--';

    final statusText = isWorking
        ? (isPaused ? '已暂停' : '工作中')
        : '未打卡';

    return Column(
      children: [
        // 上方环绕信息卡
        _buildOrbitRow(
          left: _OrbitData(
            icon: Icons.schedule_rounded,
            label: '今日工时',
            value: _formatShort(state.currentDuration),
            isPrimary: false,
          ),
          right: _OrbitData(
            icon: Icons.account_balance_wallet_rounded,
            label: '预计日薪',
            value: '¥${estimatedEarning.toStringAsFixed(0)}',
            isPrimary: true,
          ),
        ),
        const SizedBox(height: 12),

        // 中心圆盘进度环
        _buildProgressRing(
          isWorking, isPaused, progress, state.currentDuration,
        ),
        const SizedBox(height: 12),

        // 下方环绕信息卡
        _buildOrbitRow(
          left: _OrbitData(
            icon: Icons.login_rounded,
            label: '上班时间',
            value: startStr,
            isPrimary: false,
          ),
          right: _OrbitData(
            icon: Icons.show_chart_rounded,
            label: '当前状态',
            value: statusText,
            isPrimary: false,
          ),
        ),
        const SizedBox(height: 20),

        // 打卡按钮
        _buildPunchButton(state, isWorking),
        const SizedBox(height: 8),

        // 暂停按钮
        if (isWorking) _buildPauseButton(state, isPaused),
      ],
    );
  }

  Widget _buildOrbitRow({required _OrbitData left, required _OrbitData right}) {
    return Row(
      children: [
        Expanded(child: _buildOrbitCell(left)),
        const SizedBox(width: 8),
        Expanded(child: _buildOrbitCell(right)),
      ],
    );
  }

  Widget _buildOrbitCell(_OrbitData data) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: QColors.warmCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: QColors.warmBorder),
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
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: QColors.warmBronze.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              data.icon,
              size: 16,
              color: QColors.warmBronze,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: QColors.warmSubtleForeground,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  data.value,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: data.isPrimary
                        ? QColors.warmBronze
                        : QColors.warmForeground,
                    letterSpacing: -0.01 * 15,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==================== 进度环 ====================

  Widget _buildProgressRing(
    bool isWorking, bool isPaused, double progress, Duration duration,
  ) {
    final statusColor = isWorking
        ? (isPaused ? QColors.warning : QColors.warmBronze)
        : QColors.warmSubtleForeground;

    return SizedBox(
      width: 210,
      height: 210,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(210, 210),
            painter: _ProgressRingPainter(
              progress: isWorking ? progress : 0.0,
              trackColor: QColors.warmMuted,
              progressColor: statusColor,
              strokeWidth: 14,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isWorking) ...[
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isPaused ? '已暂停' : '工作中',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
              ] else ...[
                Icon(
                  Icons.fingerprint_rounded,
                  size: 28,
                  color: QColors.warmSubtleForeground,
                ),
                const SizedBox(height: 4),
              ],
              Text(
                isWorking ? _formatTimer(duration) : '00:00:00',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: QColors.warmForeground,
                  letterSpacing: -0.02 * 32,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 2),
              Text(
                isWorking ? '今日已工时 · 目标 8h' : '点击下方按钮开始打卡',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: QColors.warmMutedForeground,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==================== 打卡按钮 ====================

  Widget _buildPunchButton(WorkState state, bool isWorking) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _onPunch(state, isWorking),
      child: Container(
        width: double.infinity,
        height: 52,
        decoration: BoxDecoration(
          color: isWorking ? QColors.warmBronzeDark : QColors.warmBronze,
          borderRadius: BorderRadius.circular(9999),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1E000000),
              blurRadius: 24,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isWorking ? Icons.logout_rounded : Icons.login_rounded,
              color: QColors.pureWhite,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              isWorking ? '下班打卡' : '上班打卡',
              style: const TextStyle(
                color: QColors.pureWhite,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPauseButton(WorkState state, bool isPaused) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => state.togglePause(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isPaused
              ? QColors.success.withValues(alpha: 0.08)
              : QColors.warning.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(9999),
          border: Border.all(
            color: isPaused
                ? QColors.success.withValues(alpha: 0.2)
                : QColors.warning.withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
              size: 16,
              color: isPaused ? QColors.success : QColors.warning,
            ),
            const SizedBox(width: 4),
            Text(
              isPaused ? '继续工作' : '暂停',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isPaused ? QColors.success : QColors.warning,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== 今日概览 ====================

  Widget _buildTodayOverview(
    WorkState state, QThemeData theme, Duration todayTotal,
  ) {
    final stats = state.todayFinishedStats;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '今日概览',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: QColors.warmForeground,
              ),
            ),
            Text(
              '${state.todayFinishedRecords.length} 次打卡',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: QColors.warmMutedForeground,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                icon: Icons.timer_rounded,
                label: '累计工时',
                value: _formatShort(todayTotal),
                valueColor: QColors.warmBronze,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildStatCard(
                icon: Icons.paid_rounded,
                label: '累计收入',
                value: '¥${stats.earning.toStringAsFixed(0)}',
                valueColor: QColors.warmForeground,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: QColors.warmCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: QColors.warmBorder),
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
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: QColors.warmBronze.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 14, color: QColors.warmBronze),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: QColors.warmSubtleForeground,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: valueColor,
                    letterSpacing: -0.01 * 16,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==================== 快速操作 ====================

  Widget _buildQuickActions(
    WorkState state, QThemeData theme, bool isWorking,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '快速操作',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: QColors.warmForeground,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            // 薪资模式 chip - 点击弹出模式选择
            _buildActionChip(
              icon: Icons.payments_rounded,
              label: state.salaryMode.label,
              onTap: () => _showModePickerDialog(state),
            ),
            // 工种 chip - 点击弹出设置工种
            _buildActionChip(
              icon: Icons.engineering_rounded,
              label: state.workType.isNotEmpty ? state.workType : '未设置工种',
              onTap: () => _showWorkTypeDialog(state),
            ),
            // 鼓励语 - 纯展示，不可点击
            _buildDisplayChip(
              icon: Icons.emoji_events_rounded,
              label: state.encouragement,
            ),
          ],
        ),
      ],
    );
  }

  /// 可点击的操作 chip
  Widget _buildActionChip({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: QColors.warmCard,
          borderRadius: BorderRadius.circular(9999),
          border: Border.all(color: QColors.warmBronze.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: QColors.warmBronze),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: QColors.warmBronze,
              ),
            ),
            const SizedBox(width: 2),
            Icon(Icons.chevron_right_rounded, size: 14, color: QColors.warmSubtleForeground),
          ],
        ),
      ),
    );
  }

  /// 纯展示 chip（鼓励语）
  Widget _buildDisplayChip({
    required IconData icon,
    required String label,
  }) {
    return Container(
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: QColors.warmBronze.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: QColors.warmBronze),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: QColors.warmBronze,
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== 数据类 ====================

class _OrbitData {
  final IconData icon;
  final String label;
  final String value;
  final bool isPrimary;

  const _OrbitData({
    required this.icon,
    required this.label,
    required this.value,
    this.isPrimary = false,
  });
}

// ==================== 进度环 Painter ====================

class _ProgressRingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color progressColor;
  final double strokeWidth;

  const _ProgressRingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
    this.strokeWidth = 14,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Track
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, trackPaint);

    // Progress
    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    final sweepAngle = 2 * math.pi * progress;
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ProgressRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.progressColor != progressColor;
  }
}
