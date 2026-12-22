import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/expense_state.dart';

/// 统计页面 - 全新视觉设计
class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});


  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<ExpenseState>();

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: CustomScrollView(
        slivers: [
          // 顶部标题
          SliverToBoxAdapter(
            child: QAppHeader.gradient(
              icon: Icons.pie_chart_rounded,
              title: '消费统计',
              subtitle: '了解你的消费习惯',
              iconGradient: theme.gradientColors,
              backgroundGradient: [
                theme.primaryColor.withValues(alpha: 0.06),
                theme.backgroundColor,
              ],
            ),
          ),

          // 本月概览
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            sliver: SliverToBoxAdapter(
              child: _buildSectionHeader(
                '本月概览',
                Icons.calendar_month_rounded,
                theme,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(child: _buildOverviewCard(state, theme)),
          ),

          // 消费反思
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
            sliver: SliverToBoxAdapter(
              child: _buildSectionHeader(
                '消费反思',
                Icons.psychology_rounded,
                theme,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(
              child: _buildReflectionCard(state, theme),
            ),
          ),

          // 理性度评估
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
            sliver: SliverToBoxAdapter(
              child: _buildSectionHeader(
                '理性度评估',
                Icons.lightbulb_rounded,
                theme,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(
              child: _buildRationalityCard(state, theme),
            ),
          ),

          const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, QThemeData theme) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: theme.gradientColors),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: theme.primaryColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 14, color: theme.primaryColor),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: QTextStyles.titleSmall.copyWith(
            color: theme.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildOverviewCard(ExpenseState state, QThemeData theme) {
    final budgetRemaining = state.budgetRemaining;
    final isOverBudget = state.monthTotal > state.monthlyBudget;
    final budgetPercent = (state.monthTotal / state.monthlyBudget).clamp(0.0, 1.0);

    final worthTotal = _getCurrentMonthTagTotal(state, ExpenseTag.worth);
    final impulseTotal = _getCurrentMonthTagTotal(state, ExpenseTag.impulse);
    final wastedTotal = _getCurrentMonthTagTotal(state, ExpenseTag.wasted);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.textHint.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: QColors.nearBlack.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        children: [
          // 值得/冲动/被坑 三卡片
          Row(
            children: [
              Expanded(
                child: _buildOverviewItem(
                  icon: ExpenseTag.worth.icon,
                  label: '值得',
                  amount: '¥${worthTotal.toStringAsFixed(0)}',
                  color: ExpenseTag.worth.color,
                  theme: theme,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildOverviewItem(
                  icon: ExpenseTag.impulse.icon,
                  label: '冲动',
                  amount: '¥${impulseTotal.toStringAsFixed(0)}',
                  color: ExpenseTag.impulse.color,
                  theme: theme,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildOverviewItem(
                  icon: ExpenseTag.wasted.icon,
                  label: '被坑',
                  amount: '¥${wastedTotal.toStringAsFixed(0)}',
                  color: ExpenseTag.wasted.color,
                  theme: theme,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildOverviewItem(
                  icon: Icons.trending_down_rounded,
                  label: '本月消费',
                  amount: '¥${state.monthTotal.toStringAsFixed(0)}',
                  color: theme.errorColor,
                  theme: theme,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // 预算信息
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.primaryColor.withValues(alpha: 0.06),
                  theme.primaryColor.withValues(alpha: 0.02),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: theme.primaryColor.withValues(alpha: 0.1)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '预算使用',
                      style: QTextStyles.bodySmall.copyWith(
                        color: theme.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          isOverBudget ? '超支 ' : '剩余 ',
                          style: TextStyle(
                            fontSize: 12,
                            color: isOverBudget ? theme.errorColor : QColors.success,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '¥${budgetRemaining.abs().toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: isOverBudget ? theme.errorColor : QColors.success,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: budgetPercent,
                    backgroundColor: theme.textHint.withValues(alpha: 0.08),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isOverBudget ? theme.errorColor : theme.primaryColor,
                    ),
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '¥${state.monthlyBudget.toStringAsFixed(0)}',
                      style: const TextStyle(fontSize: 11, color: QColors.mediumGray),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: isOverBudget
                            ? theme.errorColor.withValues(alpha: 0.1)
                            : theme.primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${(budgetPercent * 100).toInt()}%',
                        style: TextStyle(
                          fontSize: 11,
                          color: isOverBudget ? theme.errorColor : theme.primaryColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  double _getCurrentMonthTagTotal(ExpenseState state, ExpenseTag tag) {
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);
    return state.expenses
        .where((e) =>
            e.type == RecordType.expense &&
            e.date.isAfter(monthStart) &&
            e.tag == tag)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  Widget _buildOverviewItem({
    required IconData icon,
    required String label,
    required String amount,
    required Color color,
    required QThemeData theme,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.08),
            color.withValues(alpha: 0.02),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(height: 14),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: QColors.mediumGray,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            amount,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReflectionCard(ExpenseState state, QThemeData theme) {
    final percentages = state.tagPercentages;
    final hasTags = percentages.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.textHint.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: QColors.nearBlack.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: hasTags
          ? Column(
              children: ExpenseTag.values.map((tag) {
                final percent = percentages[tag] ?? 0;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              tag.color.withValues(alpha: 0.15),
                              tag.color.withValues(alpha: 0.05),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(tag.icon, size: 18, color: tag.color),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  tag.label,
                                  style: QTextStyles.bodyMedium.copyWith(
                                    color: theme.textPrimary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Row(
                                  children: [
                                    Text(
                                      '${percent.toStringAsFixed(0)}%',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: tag.color,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    if (tag == ExpenseTag.worth &&
                                        percent >= 60)
                                      Padding(
                                        padding: const EdgeInsets.only(left: 4),
                                        child: Icon(
                                          Icons.check_circle_rounded,
                                          size: 14,
                                          color: QColors.success,
                                        ),
                                      )
                                    else if (tag == ExpenseTag.impulse &&
                                        percent > 20)
                                      Padding(
                                        padding: const EdgeInsets.only(left: 4),
                                        child: Icon(
                                          Icons.warning_rounded,
                                          size: 14,
                                          color: theme.warningColor,
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(3),
                              child: LinearProgressIndicator(
                                value: (percent / 100).clamp(0.0, 1.0),
                                backgroundColor: tag.color.withValues(
                                  alpha: 0.06,
                                ),
                                valueColor: AlwaysStoppedAnimation(tag.color),
                                minHeight: 5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            )
          : Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Column(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: theme.primaryColor.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.inbox_rounded,
                        size: 24,
                        color: theme.primaryColor,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '暂无消费反思数据',
                      style: QTextStyles.bodyMedium.copyWith(
                        color: theme.textHint,
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildRationalityCard(ExpenseState state, QThemeData theme) {
    final score = state.rationalityScore;
    final message = state.rationalityMessage;
    final scoreColor = score >= 80
        ? QColors.success
        : score >= 60
        ? theme.primaryColor
        : score >= 40
        ? theme.warningColor
        : theme.errorColor;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.textHint.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: QColors.nearBlack.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              // 分数圆环
              SizedBox(
                width: 72,
                height: 72,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 72,
                      height: 72,
                      child: CircularProgressIndicator(
                        value: score / 100,
                        strokeWidth: 5,
                        backgroundColor: scoreColor.withValues(alpha: 0.08),
                        valueColor: AlwaysStoppedAnimation(scoreColor),
                        strokeCap: StrokeCap.round,
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$score',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: scoreColor,
                            letterSpacing: -1,
                          ),
                        ),
                        Text(
                          '分',
                          style: TextStyle(
                            fontSize: 10,
                            color: scoreColor.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '消费理性度',
                      style: QTextStyles.titleSmall.copyWith(
                        color: theme.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      message,
                      style: QTextStyles.bodyMedium.copyWith(
                        color: theme.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // 分数段位标签
          Row(
            children: [
              _buildScoreLabel(
                '需改善',
                0,
                40,
                score < 40,
                const Color(0xFFEF4444),
              ),
              _buildScoreLabel(
                '一般',
                40,
                60,
                score >= 40 && score < 60,
                theme.warningColor,
              ),
              _buildScoreLabel(
                '良好',
                60,
                80,
                score >= 60 && score < 80,
                theme.primaryColor,
              ),
              _buildScoreLabel('优秀', 80, 100, score >= 80, QColors.success),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildScoreLabel(
    String label,
    int min,
    int max,
    bool isActive,
    Color color,
  ) {
    return Expanded(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          gradient: isActive
              ? LinearGradient(
                  colors: [
                    color.withValues(alpha: 0.15),
                    color.withValues(alpha: 0.05),
                  ],
                )
              : null,
          borderRadius: BorderRadius.circular(10),
          border: isActive
              ? Border.all(color: color.withValues(alpha: 0.2))
              : null,
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: isActive ? color : Colors.grey,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '$min-$max',
              style: TextStyle(
                fontSize: 10,
                color: isActive
                    ? color.withValues(alpha: 0.6)
                    : Colors.grey.withValues(alpha: 0.4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
