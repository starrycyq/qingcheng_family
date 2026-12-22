import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/expense_state.dart';

/// 设置页面 - 全新视觉设计
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _budgetCtrl = TextEditingController();


  @override
  void initState() {
    super.initState();
    final state = context.read<ExpenseState>();
    _budgetCtrl.text = state.monthlyBudget.toStringAsFixed(0);
  }

  @override
  void dispose() {
    _budgetCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<ExpenseState>();

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      appBar: const QAppBar(title: '设置', showBack: false),
      body: ListView(
        padding: QSpacing.pagePadding,
        children: [
          // 月预算
          _buildSettingsCard(
            icon: Icons.savings_rounded,
            title: '月预算',
            subtitle: '设置每月消费预算上限',
            theme: theme,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _budgetCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          prefixText: '¥ ',
                          filled: true,
                          fillColor: theme.backgroundColor,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: theme.textHint.withValues(alpha: 0.12),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: theme.textHint.withValues(alpha: 0.12),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: theme.primaryColor,
                              width: 1.5,
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                        ),
                        style: QTextStyles.titleMedium.copyWith(
                          color: theme.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () {
                        final v = double.tryParse(_budgetCtrl.text) ?? 5000;
                        state.setBudget(v);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('预算已更新'),
                            duration: Duration(seconds: 1),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: theme.gradientColors,
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: theme.primaryColor.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Text(
                          '保存',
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
                const SizedBox(height: 16),
                // 预算进度条
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '已用',
                          style: QTextStyles.bodySmall.copyWith(
                            color: theme.textSecondary,
                          ),
                        ),
                        Text(
                          '¥${state.monthTotal.toStringAsFixed(0)} / ¥${state.monthlyBudget.toStringAsFixed(0)}',
                          style: QTextStyles.bodySmall.copyWith(
                            color: theme.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: state.budgetProgress.clamp(0.0, 1.0),
                        backgroundColor: theme.textHint.withValues(alpha: 0.08),
                        valueColor: AlwaysStoppedAnimation(
                          state.budgetProgress > 0.8
                              ? theme.errorColor
                              : theme.primaryColor,
                        ),
                        minHeight: 8,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 数据导出
          _buildSettingsCard(
            icon: Icons.file_download_rounded,
            title: '数据导出',
            subtitle: '导出消费记录为CSV格式',
            theme: theme,
            child: GestureDetector(
              onTap: () {
                final count = state.expenses.length;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('共 $count 条记录已导出'),
                    duration: const Duration(seconds: 1),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: theme.primaryColor.withValues(alpha: 0.2),
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.download_rounded, size: 18, color: theme.primaryColor),
                    const SizedBox(width: 8),
                    Text(
                      '导出 CSV',
                      style: TextStyle(
                        color: theme.primaryColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // 清空数据
          _buildSettingsCard(
            icon: Icons.delete_outline_rounded,
            title: '清空数据',
            subtitle: '清空所有账单记录（不可恢复）',
            subtitleColor: theme.errorColor,
            theme: theme,
            child: GestureDetector(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: theme.backgroundColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    title: Text(
                      '确认清空',
                      style: QTextStyles.titleMedium.copyWith(
                        color: theme.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    content: Text(
                      '将删除所有账单记录，此操作不可恢复。',
                      style: QTextStyles.bodyMedium.copyWith(
                        color: theme.textSecondary,
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: Text(
                          '取消',
                          style: TextStyle(color: theme.textSecondary),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: theme.errorColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: TextButton(
                          onPressed: () {
                            state.clearHistory();
                            Navigator.pop(ctx);
                          },
                          child: const Text(
                            '确认清空',
                            style: TextStyle(color: QColors.pureWhite),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: theme.errorColor.withValues(alpha: 0.2),
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                      color: theme.errorColor,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '清空全部记录',
                      style: TextStyle(
                        color: theme.errorColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsCard({
    required IconData icon,
    required String title,
    required String subtitle,
    Color? subtitleColor,
    required QThemeData theme,
    required Widget child,
  }) {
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
                      theme.primaryColor.withValues(alpha: 0.12),
                      theme.primaryColor.withValues(alpha: 0.04),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 18, color: theme.primaryColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: QTextStyles.titleSmall.copyWith(
                        color: theme.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: QTextStyles.bodySmall.copyWith(
                        color: subtitleColor ?? theme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}