import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../models/health_models.dart';
import '../state/health_state.dart';

/// 饮水追踪页面 - 对齐设计稿（嫩芽绿配色）
class WaterScreen extends StatelessWidget {
  const WaterScreen({super.key});

  // 设计稿配色：嫩芽绿渐变终点
  static const Color _sproutLight = Color(0xFF66BB6A);

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<HealthState>();
    final topInset = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            // 子页面头部
            _buildSubHeader(context, theme, topInset, state.waterGoal),
            // 内容区
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 48),
                children: [
                  // 大圆环进度英雄区
                  _buildHeroCard(theme, state),
                  const SizedBox(height: 24),

                  // 快捷添加
                  _buildSectionTitle('快捷添加', theme),
                  const SizedBox(height: 12),
                  _buildQuickAddCard(theme, state),

                  const SizedBox(height: 24),

                  // 今日记录
                  _buildRecordsHeader(theme, state),
                  const SizedBox(height: 12),
                  _buildRecordsCard(theme, state),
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
    int waterGoal,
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
                  '喝水追踪',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: theme.textPrimary,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '目标 ${waterGoal}ml',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: theme.textHint,
                    fontFeatures: const [FontFeature.tabularFigures()],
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

  // ==================== 大圆环进度英雄区 ====================

  Widget _buildHeroCard(QThemeData theme, HealthState state) {
    final todayWater = state.todayWater;
    final waterGoal = state.waterGoal;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: QColors.warmBorder),
      ),
      child: Column(
        children: [
          // 200x200 圆环
          SizedBox(
            width: 200,
            height: 200,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 200,
                  height: 200,
                  child: CircularProgressIndicator(
                    value: state.waterProgress,
                    strokeWidth: 16,
                    backgroundColor: theme.primaryColor.withValues(alpha: 0.1),
                    valueColor:
                        AlwaysStoppedAnimation<Color>(theme.primaryColor),
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$todayWater',
                      style: TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.w800,
                        color: theme.textPrimary,
                        height: 1.1,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '/ $waterGoal ml',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: theme.textSecondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // 提示文案
          Text(
            _buildHeroTip(todayWater, waterGoal),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              height: 1.5,
              color: theme.textHint,
            ),
          ),
        ],
      ),
    );
  }

  String _buildHeroTip(int todayWater, int waterGoal) {
    if (waterGoal <= 0) return '保持饮水，拥抱健康';
    final percent = ((todayWater / waterGoal) * 100).round().clamp(0, 100);
    final remaining = (waterGoal - todayWater).clamp(0, waterGoal);
    if (remaining <= 0) return '已达成今日目标，干得漂亮！';
    return '已完成$percent%，再喝${remaining}ml即可达成今日目标';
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

  // ==================== 快捷添加卡片 ====================

  Widget _buildQuickAddCard(QThemeData theme, HealthState state) {
    const amounts = [100, 200, 250, 350, 500];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: QColors.warmBorder),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: amounts
            .map((ml) => _buildQuickChip(ml, theme, state))
            .toList(),
      ),
    );
  }

  Widget _buildQuickChip(int ml, QThemeData theme, HealthState state) {
    return GestureDetector(
      onTap: () => state.addWater(ml),
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [theme.primaryColor, _sproutLight],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          '${ml}ml',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: QColors.pureWhite,
            letterSpacing: -0.01,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }

  // ==================== 今日记录头部（标题 + 撤销） ====================

  Widget _buildRecordsHeader(QThemeData theme, HealthState state) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildSectionTitle('今日记录', theme),
        if (state.waterRecords.isNotEmpty) _buildUndoButton(theme, state),
      ],
    );
  }

  Widget _buildUndoButton(QThemeData theme, HealthState state) {
    return SizedBox(
      height: 32,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => state.undoLastWater(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.undo, size: 14, color: theme.textSecondary),
                const SizedBox(width: 4),
                Text(
                  '撤销',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: theme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==================== 今日记录卡片 ====================

  Widget _buildRecordsCard(QThemeData theme, HealthState state) {
    final records = state.waterRecords;

    // 空状态
    if (records.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: QColors.warmBorder),
        ),
        child: Center(
          child: Text(
            '还没有饮水记录，点击上方按钮添加',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: theme.textHint,
            ),
          ),
        ),
      );
    }

    // 倒序展示（最新在前），杯号按时间顺序计数
    final reversed = records.reversed.toList();
    final total = records.length;

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: QColors.warmBorder),
      ),
      child: Column(
        children: [
          for (int i = 0; i < reversed.length; i++) ...[
            if (i > 0)
              Divider(height: 1, thickness: 1, color: QColors.warmDivider),
            _buildRecordItem(reversed[i], total - i, theme),
          ],
        ],
      ),
    );
  }

  Widget _buildRecordItem(
    WaterRecord record,
    int cupNumber,
    QThemeData theme,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          // 36x36 图标容器
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: theme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.water_drop, size: 18, color: theme.primaryColor),
          ),
          const SizedBox(width: 12),
          // 名称 + 副标题
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${record.ml}ml',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: theme.textPrimary,
                    letterSpacing: -0.01,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${_formatTime(record.time)} · 第 $cupNumber 杯',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: theme.textHint,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          // 时段标签
          Text(
            _timeOfDayLabel(record.time),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: theme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  String _timeOfDayLabel(DateTime time) {
    final h = time.hour;
    if (h >= 5 && h < 9) return '清晨';
    if (h >= 9 && h < 12) return '上午';
    if (h >= 12 && h < 14) return '中午';
    if (h >= 14 && h < 18) return '午后';
    if (h >= 18 && h < 21) return '傍晚';
    return '夜晚';
  }
}
