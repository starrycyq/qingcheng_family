import 'package:flutter/material.dart' hide MaterialButton;
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:uuid/uuid.dart';
import '../state/expense_state.dart';
import 'expense_edit_screen.dart';

/// 账本页面 - 全新视觉设计
class LedgerScreen extends StatefulWidget {
  const LedgerScreen({super.key});

  @override
  State<LedgerScreen> createState() => _LedgerScreenState();
}

class _LedgerScreenState extends State<LedgerScreen> {
  String _filterType = 'all';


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
              icon: Icons.account_balance_wallet_rounded,
              title: '碎银子',
              subtitle: '轻松记账，智慧理财',
              iconGradient: theme.gradientColors,
              backgroundGradient: [
                theme.primaryColor.withValues(alpha: 0.06),
                theme.backgroundColor,
              ],
            ),
          ),

          // 预算卡片
          SliverToBoxAdapter(child: _buildBudgetCard(state, theme)),

          // 本周收支卡片
          SliverToBoxAdapter(child: _buildWeeklyCard(state, theme)),

          // 最近记录标题
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
              child: Row(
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
                  Text(
                    '最近记录',
                    style: QTextStyles.titleSmall.copyWith(
                      color: theme.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  // 筛选标签
                  _buildFilterChip('全部', 'all', theme),
                  const SizedBox(width: 6),
                  _buildFilterChip('支出', 'expense', theme),
                ],
              ),
            ),
          ),

          // 记录列表
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final filtered = _getFilteredExpenses(state.expenses);
                  if (filtered.isEmpty) {
                    return _buildEmptyState(theme);
                  }
                  final expense = filtered[index];
                  return QAnimations.slideIn(
                    delay: Duration(milliseconds: index * 40),
                    child: _buildExpenseItem(expense, theme, state),
                  );
                },
                childCount: _getFilteredExpenses(state.expenses).isEmpty
                    ? 1
                    : (_getFilteredExpenses(state.expenses).length > 5
                          ? 5
                          : _getFilteredExpenses(state.expenses).length),
              ),
            ),
          ),

          const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
        ],
      ),
      floatingActionButton: GestureDetector(
        onTap: () => _showQuickAddDialog(context, theme),
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: theme.gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.add_rounded,
            color: QColors.pureWhite,
            size: 28,
          ),
        ),
      ),
    );
  }

  Widget _buildBudgetCard(ExpenseState state, QThemeData theme) {
    final budgetRemaining = state.budgetRemaining;
    final isOverBudget = state.monthTotal > state.monthlyBudget;
    final budgetPercent = (state.monthTotal / state.monthlyBudget).clamp(
      0.0,
      1.0,
    );

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isOverBudget
              ? [const Color(0xFFEF4444), const Color(0xFFDC2626)]
              : theme.gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (isOverBudget ? const Color(0xFFEF4444) : theme.primaryColor)
                .withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 顶部栏
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.savings_rounded,
                    color: QColors.pureWhite.withValues(alpha: 0.9),
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '本月预算',
                    style: QTextStyles.labelMedium.copyWith(
                      color: QColors.pureWhite.withValues(alpha: 0.9),
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => _showBudgetDialog(context, theme, state),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: QColors.pureWhite.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.edit_rounded,
                    size: 16,
                    color: QColors.pureWhite,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 预算金额
          Text(
            '¥${state.monthlyBudget.toStringAsFixed(0)}',
            style: const TextStyle(
              color: QColors.pureWhite,
              fontSize: 36,
              fontWeight: FontWeight.w700,
              letterSpacing: -1,
              height: 1,
            ),
          ),
          const SizedBox(height: 18),

          // 进度条
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: budgetPercent,
              backgroundColor: QColors.pureWhite.withValues(alpha: 0.2),
              valueColor: const AlwaysStoppedAnimation<Color>(
                QColors.pureWhite,
              ),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 12),

          // 数据行
          Row(
            children: [
              // 已支出
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '已支出',
                      style: TextStyle(
                        fontSize: 11,
                        color: QColors.pureWhite.withValues(alpha: 0.75),
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '¥${state.monthTotal.toStringAsFixed(0)}',
                      style: const TextStyle(
                        color: QColors.pureWhite,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              // 剩余
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      isOverBudget ? '超支' : '剩余',
                      style: TextStyle(
                        fontSize: 11,
                        color: QColors.pureWhite.withValues(alpha: 0.75),
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '¥${budgetRemaining.abs().toStringAsFixed(0)}',
                      style: const TextStyle(
                        color: QColors.pureWhite,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyCard(ExpenseState state, QThemeData theme) {
    final weeklyStats = _getWeeklyStats(state);
    final impulsePercent = weeklyStats['impulsePercent'] as double;
    final wastedPercent = weeklyStats['wastedPercent'] as double;
    final worthPercent = weeklyStats['worthPercent'] as double;
    final totalExpense = weeklyStats['totalExpense'] as double;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      theme.primaryColor.withValues(alpha: 0.15),
                      theme.primaryColor.withValues(alpha: 0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.analytics_rounded,
                  size: 18,
                  color: theme.primaryColor,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '本周消费',
                style: QTextStyles.titleSmall.copyWith(
                  color: theme.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 值得/被坑/冲动 三标签
          Row(
            children: [
              Expanded(
                child: _buildMiniStat(
                  label: '值得',
                  amount: '¥${_getTagAmount(state, ExpenseTag.worth)}',
                  color: ExpenseTag.worth.color,
                  icon: ExpenseTag.worth.icon,
                ),
              ),
              Container(
                width: 1,
                height: 48,
                color: theme.textHint.withValues(alpha: 0.12),
              ),
              Expanded(
                child: _buildMiniStat(
                  label: '冲动',
                  amount: '¥${_getTagAmount(state, ExpenseTag.impulse)}',
                  color: ExpenseTag.impulse.color,
                  icon: ExpenseTag.impulse.icon,
                ),
              ),
              Container(
                width: 1,
                height: 48,
                color: theme.textHint.withValues(alpha: 0.12),
              ),
              Expanded(
                child: _buildMiniStat(
                  label: '被坑',
                  amount: '¥${_getTagAmount(state, ExpenseTag.wasted)}',
                  color: ExpenseTag.wasted.color,
                  icon: ExpenseTag.wasted.icon,
                ),
              ),
            ],
          ),

          if (totalExpense > 0) ...[
            const SizedBox(height: 16),
            Divider(height: 1, color: theme.textHint.withValues(alpha: 0.08)),
            const SizedBox(height: 14),

            // 冲动消费
            _buildTagRow(
              icon: Icons.flash_on_rounded,
              label: '冲动消费',
              percent: impulsePercent,
              color: ExpenseTag.impulse.color,
              theme: theme,
            ),
            const SizedBox(height: 10),

            // 被坑消费
            _buildTagRow(
              icon: Icons.sentiment_dissatisfied_rounded,
              label: '被坑消费',
              percent: wastedPercent,
              color: ExpenseTag.wasted.color,
              theme: theme,
            ),
            const SizedBox(height: 10),

            // 值得消费
            _buildTagRow(
              icon: Icons.thumb_up_rounded,
              label: '值得消费',
              percent: worthPercent,
              color: ExpenseTag.worth.color,
              theme: theme,
            ),

            const SizedBox(height: 14),

            // 建议卡片
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    theme.primaryColor.withValues(alpha: 0.06),
                    theme.primaryColor.withValues(alpha: 0.02),
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: theme.primaryColor.withValues(alpha: 0.12),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.lightbulb_rounded, size: 16, color: theme.primaryColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _getSuggestion(impulsePercent, wastedPercent),
                      style: QTextStyles.bodySmall.copyWith(
                        color: theme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMiniStat({
    required String label,
    required String amount,
    required Color color,
    required IconData icon,
  }) {
    return Column(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(height: 8),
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
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: color,
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildTagRow({
    required IconData icon,
    required String label,
    required double percent,
    required Color color,
    required QThemeData theme,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Text(
          label,
          style: QTextStyles.bodyMedium.copyWith(
            color: theme.textPrimary,
            fontSize: 13,
          ),
        ),
        const Spacer(),
        SizedBox(
          width: 64,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: (percent / 100).clamp(0.0, 1.0),
              backgroundColor: color.withValues(alpha: 0.08),
              valueColor: AlwaysStoppedAnimation(color),
              minHeight: 4,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${percent.toStringAsFixed(1)}%',
          style: TextStyle(
            fontSize: 12,
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, String type, QThemeData theme) {
    final isSelected = _filterType == type;
    return GestureDetector(
      onTap: () => setState(() => _filterType = type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.primaryColor.withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? theme.primaryColor.withValues(alpha: 0.3)
                : theme.textHint.withValues(alpha: 0.15),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isSelected ? theme.primaryColor : theme.textSecondary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _buildExpenseItem(
    Expense record,
    QThemeData theme,
    ExpenseState state,
  ) {
    final hasTag = record.tag != null;
    final tagColor = record.tag?.color ?? theme.errorColor;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ExpenseEditScreen(expense: record),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: hasTag
                ? record.tag!.color.withValues(alpha: 0.15)
                : theme.textHint.withValues(alpha: 0.06),
          ),
          boxShadow: [
            BoxShadow(
              color: QColors.nearBlack.withValues(alpha: 0.03),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          children: [
            // 左侧图标
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    tagColor.withValues(alpha: 0.12),
                    tagColor.withValues(alpha: 0.04),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                hasTag ? record.tag!.icon : Icons.arrow_upward_rounded,
                color: tagColor,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),

            // 中间文字
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          record.description,
                          style: QTextStyles.bodyMedium.copyWith(
                            color: theme.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (hasTag) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: record.tag!.color.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                record.tag!.icon,
                                size: 10,
                                color: record.tag!.color,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                record.tag!.label,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: record.tag!.color,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${_formatDate(record.date)} · ${record.category.label}',
                    style: QTextStyles.bodySmall.copyWith(
                      color: theme.textHint,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            // 金额
            Text(
              '-¥${record.amount.toStringAsFixed(0)}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: theme.errorColor,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(QThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(vertical: 40),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.textHint.withValues(alpha: 0.08)),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.primaryColor.withValues(alpha: 0.1),
                  theme.primaryColor.withValues(alpha: 0.04),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              Icons.receipt_long_rounded,
              size: 30,
              color: theme.primaryColor,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            '暂无记录',
            style: QTextStyles.bodyLarge.copyWith(
              color: theme.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '点击右下角按钮开始记账',
            style: QTextStyles.bodySmall.copyWith(color: theme.textHint),
          ),
          const SizedBox(height: 18),
          GestureDetector(
            onTap: () => _showQuickAddDialog(context, theme),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: theme.gradientColors),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Text(
                '快速记一笔',
                style: TextStyle(
                  color: QColors.pureWhite,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== 对话框 ====================

  void _showQuickAddDialog(BuildContext context, QThemeData theme) {
    double amount = 0;
    ExpenseTag? tag;
    String description = '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final state = context.read<ExpenseState>();
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.72,
              ),
              decoration: BoxDecoration(
                color: theme.backgroundColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 拖拽指示器
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: theme.textHint.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                theme.errorColor,
                                theme.errorColor.withValues(alpha: 0.8),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.remove_rounded,
                            color: QColors.pureWhite,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '记支出',
                          style: QTextStyles.titleLarge.copyWith(
                            color: theme.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // 金额输入
                    TextField(
                      autofocus: true,
                      keyboardType: TextInputType.number,
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w700,
                        color: theme.errorColor,
                        letterSpacing: -1,
                      ),
                      decoration: InputDecoration(
                        prefixText: '¥ ',
                        prefixStyle: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w700,
                          color: theme.errorColor,
                        ),
                        hintText: '0.00',
                        hintStyle: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w700,
                          color: theme.textHint.withValues(alpha: 0.2),
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onChanged: (v) => amount = double.tryParse(v) ?? 0,
                    ),
                    const SizedBox(height: 20),

                    // 描述
                    TextField(
                      decoration: InputDecoration(
                        hintText: '简短描述（必填）',
                        hintStyle: QTextStyles.bodyMedium.copyWith(
                          color: theme.textHint,
                        ),
                        filled: true,
                        fillColor: theme.cardColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: theme.textHint.withValues(alpha: 0.1),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: theme.textHint.withValues(alpha: 0.1),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: theme.primaryColor,
                            width: 1.5,
                          ),
                        ),
                        contentPadding: const EdgeInsets.all(14),
                      ),
                      onChanged: (v) => description = v,
                    ),
                    const SizedBox(height: 16),

                    Text(
                      '消费标签',
                      style: QTextStyles.labelMedium.copyWith(
                        color: theme.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildTagChip(
                          label: '无标签',
                          color: theme.primaryColor,
                          isSelected: tag == null,
                          onTap: () => setModalState(() => tag = null),
                        ),
                        ...ExpenseTag.values.map((t) {
                          return _buildTagChip(
                            label: t.label,
                            color: t.color,
                            icon: t.icon,
                            isSelected: t == tag,
                            onTap: () => setModalState(() => tag = t),
                          );
                        }),
                      ],
                    ),

                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: MaterialButton(
                        label: '保存',
                        onPressed: () {
                          if (amount <= 0 || description.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('请输入金额和描述'),
                                duration: Duration(seconds: 1),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                            return;
                          }
                          state.addExpense(
                            Expense(
                              id: const Uuid().v4(),
                              amount: amount,
                              category: ExpenseCategory.other,
                              tag: tag,
                              type: RecordType.expense,
                              description: description,
                              date: DateTime.now(),
                            ),
                          );
                          Navigator.pop(ctx);
                        },
                        type: ButtonType.primary,
                        gradient: LinearGradient(
                          colors: [
                            theme.errorColor,
                            theme.errorColor.withValues(alpha: 0.8),
                          ],
                        ),
                        height: 52,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTagChip({
    required String label,
    required Color color,
    IconData? icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.1) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : Colors.grey.withValues(alpha: 0.15),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: isSelected ? color : Colors.grey),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: isSelected ? color : Colors.black87,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showBudgetDialog(
    BuildContext context,
    QThemeData theme,
    ExpenseState state,
  ) {
    final controller = TextEditingController(
      text: state.monthlyBudget.toStringAsFixed(0),
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.backgroundColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          '设置月预算',
          style: QTextStyles.titleMedium.copyWith(
            color: theme.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: QTextStyles.bodyLarge.copyWith(color: theme.textPrimary),
          decoration: InputDecoration(
            prefixText: '¥ ',
            hintText: '输入预算金额',
            filled: true,
            fillColor: theme.cardColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(
                color: theme.textHint.withValues(alpha: 0.1),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(
                color: theme.textHint.withValues(alpha: 0.1),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: theme.primaryColor, width: 1.5),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('取消', style: TextStyle(color: theme.textSecondary)),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: theme.gradientColors),
              borderRadius: BorderRadius.circular(20),
            ),
            child: TextButton(
              onPressed: () {
                final value = double.tryParse(controller.text);
                if (value != null && value > 0) {
                  state.setBudget(value);
                  Navigator.pop(ctx);
                }
              },
              child: const Text(
                '确定',
                style: TextStyle(color: QColors.pureWhite),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== 工具方法 ====================

  List<Expense> _getFilteredExpenses(List<Expense> expenses) {
    if (_filterType == 'expense') {
      return expenses.where((e) => e.type == RecordType.expense).toList();
    }
    return expenses;
  }

  double _getTagAmount(ExpenseState state, ExpenseTag tag) {
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));
    return state.expenses
        .where(
          (e) =>
              e.type == RecordType.expense &&
              e.date.isAfter(weekAgo) &&
              e.tag == tag,
        )
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  Map<String, double> _getWeeklyStats(ExpenseState state) {
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));
    final weeklyExpenses = state.expenses.where((e) {
      return e.type == RecordType.expense && e.date.isAfter(weekAgo);
    }).toList();

    final totalExpense = weeklyExpenses.fold(0.0, (sum, e) => sum + e.amount);
    final impulseTotal = weeklyExpenses
        .where((e) => e.tag == ExpenseTag.impulse)
        .fold(0.0, (sum, e) => sum + e.amount);
    final wastedTotal = weeklyExpenses
        .where((e) => e.tag == ExpenseTag.wasted)
        .fold(0.0, (sum, e) => sum + e.amount);
    final worthTotal = weeklyExpenses
        .where((e) => e.tag == ExpenseTag.worth)
        .fold(0.0, (sum, e) => sum + e.amount);

    return {
      'totalExpense': totalExpense,
      'impulsePercent': totalExpense > 0
          ? (impulseTotal / totalExpense * 100)
          : 0,
      'wastedPercent': totalExpense > 0
          ? (wastedTotal / totalExpense * 100)
          : 0,
      'worthPercent': totalExpense > 0 ? (worthTotal / totalExpense * 100) : 0,
    };
  }

  String _getSuggestion(double impulsePercent, double wastedPercent) {
    if (impulsePercent > 30) {
      return '冲动消费占比过高，建议购买前等待3天再决定';
    }
    if (wastedPercent > 20) {
      return '被坑消费较多，建议多比较价格，查看评价后再购买';
    }
    if (impulsePercent > 15 && wastedPercent > 10) {
      return '消费习惯需要改善，建议记账时认真反思每笔消费';
    }
    return '继续保持理性消费，你的消费习惯很好！';
  }

  String _formatDate(DateTime d) => '${d.month}/${d.day}';
}
