import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/expense_state.dart';
// 使用别名避免 MaterialButton 冲突
import 'package:design/src/widgets/material_button.dart'
    as qcd_button;

/// 消费记录编辑界面
class ExpenseEditScreen extends StatefulWidget {
  final Expense expense;

  const ExpenseEditScreen({super.key, required this.expense});

  @override
  State<ExpenseEditScreen> createState() => _ExpenseEditScreenState();
}

class _ExpenseEditScreenState extends State<ExpenseEditScreen> {
  late TextEditingController _amountController;
  late TextEditingController _descriptionController;
  late ExpenseCategory _selectedCategory;
  ExpenseTag? _selectedTag;
  late DateTime _selectedDate;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: widget.expense.amount.toStringAsFixed(2),
    );
    _descriptionController = TextEditingController(
      text: widget.expense.description,
    );
    _selectedCategory = widget.expense.category;
    _selectedTag = widget.expense.tag;
    _selectedDate = widget.expense.date;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.read<ExpenseState>();

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      appBar: AppBar(
        backgroundColor: theme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: theme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          '编辑消费记录',
          style: QTextStyles.titleLarge.copyWith(
            color: theme.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 原始信息卡片
            _buildOriginalInfoCard(theme),
            const SizedBox(height: 24),

            // 编辑区域标题
            Text(
              '修改信息',
              style: QTextStyles.titleMedium.copyWith(
                color: theme.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),

            // 金额编辑
            _buildAmountField(theme),
            const SizedBox(height: 16),

            // 描述编辑
            _buildDescriptionField(theme),
            const SizedBox(height: 16),

            // 标签选择
            _buildTagSelection(theme),
            const SizedBox(height: 16),

            // 分类选择
            _buildCategorySelection(theme),
            const SizedBox(height: 16),

            // 日期选择
            _buildDateSelection(theme),
            const SizedBox(height: 32),

            // 操作按钮
            _buildActionButtons(theme, state),
          ],
        ),
      ),
    );
  }

  /// 原始信息卡片
  Widget _buildOriginalInfoCard(QThemeData theme) {
    final isIncome = widget.expense.type == RecordType.income;
    final color = isIncome ? theme.successColor : theme.errorColor;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.textHint.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.history, size: 18, color: theme.textSecondary),
              const SizedBox(width: 8),
              Text(
                '原始信息',
                style: QTextStyles.labelLarge.copyWith(
                  color: theme.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                '金额: ',
                style: QTextStyles.bodyMedium.copyWith(color: theme.textHint),
              ),
              Text(
                '${isIncome ? '+' : '-'}¥${widget.expense.amount.toStringAsFixed(0)}',
                style: QTextStyles.titleSmall.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                '描述: ',
                style: QTextStyles.bodyMedium.copyWith(color: theme.textHint),
              ),
              Expanded(
                child: Text(
                  widget.expense.description,
                  style: QTextStyles.bodyMedium.copyWith(
                    color: theme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          if (widget.expense.tag != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  '标签: ',
                  style: QTextStyles.bodyMedium.copyWith(color: theme.textHint),
                ),
                Icon(
                  widget.expense.tag!.icon,
                  size: 14,
                  color: widget.expense.tag!.color,
                ),
                const SizedBox(width: 4),
                Text(
                  widget.expense.tag!.label,
                  style: QTextStyles.bodySmall.copyWith(
                    color: widget.expense.tag!.color,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  /// 金额输入框
  Widget _buildAmountField(QThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '金额',
          style: QTextStyles.labelMedium.copyWith(color: theme.textSecondary),
        ),
        const SizedBox(height: 8),
        Container(
          height: 56,
          decoration: BoxDecoration(
            color: theme.surfaceColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: theme.primaryColor.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: theme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      final current =
                          double.tryParse(_amountController.text) ?? 0;
                      if (current > 0) {
                        final newAmount = (current - 1).clamp(0, 9999);
                        _amountController.text = newAmount.toStringAsFixed(2);
                        setState(() {});
                      }
                    },
                    borderRadius: BorderRadius.circular(12),
                    splashColor: theme.primaryColor.withValues(alpha: 0.2),
                    child: Center(
                      child: Icon(
                        Icons.remove,
                        color: theme.primaryColor,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    '¥${_amountController.text}',
                    style: QTextStyles.numericMedium.copyWith(
                      color: theme.textPrimary,
                    ),
                  ),
                ),
              ),
              Container(
                width: 56,
                height: 56,
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: theme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      final current =
                          double.tryParse(_amountController.text) ?? 0;
                      if (current < 9999) {
                        final newAmount = (current + 1).clamp(0, 9999);
                        _amountController.text = newAmount.toStringAsFixed(2);
                        setState(() {});
                      }
                    },
                    borderRadius: BorderRadius.circular(12),
                    splashColor: theme.primaryColor.withValues(alpha: 0.2),
                    child: Center(
                      child: Icon(
                        Icons.add,
                        color: theme.primaryColor,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// 描述输入框
  Widget _buildDescriptionField(QThemeData theme) {
    return MaterialTextField(
      label: '描述',
      controller: _descriptionController,
      hint: '输入消费描述',
      enableHapticFeedback: true,
    );
  }

  /// 标签选择
  Widget _buildTagSelection(QThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '标签',
          style: QTextStyles.labelMedium.copyWith(color: theme.textSecondary),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildTagButton(
              theme,
              null,
              '无标签',
              Colors.grey,
              Icons.label_outline,
            ),
            ...ExpenseTag.values.map((tag) {
              return _buildTagButton(
                theme,
                tag,
                '${tag.label} ',
                tag.color,
                tag.icon,
              );
            }),
          ],
        ),
      ],
    );
  }

  Widget _buildTagButton(
    QThemeData theme,
    ExpenseTag? tag,
    String label,
    Color color,
    IconData icon,
  ) {
    final isSelected = _selectedTag == tag;

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _selectedTag = tag);
      },
      child: AnimatedContainer(
        duration: MaterialAnimationConfig.quick,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.15) : theme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : theme.textHint.withValues(alpha: 0.2),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: isSelected ? color : theme.textHint),
            const SizedBox(width: 6),
            Text(
              label,
              style: QTextStyles.bodySmall.copyWith(
                color: isSelected ? color : theme.textPrimary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 分类选择
  Widget _buildCategorySelection(QThemeData theme) {
    return MaterialSelectField<ExpenseCategory>(
      label: '分类',
      value: _selectedCategory,
      options: ExpenseCategory.values.map((cat) {
        return SelectOption<ExpenseCategory>(
          label: '${cat.emoji} ${cat.label}',
          value: cat,
          icon: cat.icon,
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          setState(() => _selectedCategory = value);
        }
      },
      enableHapticFeedback: true,
    );
  }

  /// 日期选择
  Widget _buildDateSelection(QThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '日期',
          style: QTextStyles.labelMedium.copyWith(color: theme.textSecondary),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () async {
            HapticFeedback.lightImpact();
            final selected = await showDatePicker(
              context: context,
              initialDate: _selectedDate,
              firstDate: DateTime(2020),
              lastDate: DateTime.now().add(const Duration(days: 365)),
              builder: (context, child) {
                return Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: ColorScheme.light(
                      primary: theme.primaryColor,
                      onPrimary: QColors.pureWhite,
                      surface: theme.surfaceColor,
                      onSurface: theme.textPrimary,
                    ),
                  ),
                  child: child!,
                );
              },
            );
            if (selected != null) {
              setState(() => _selectedDate = selected);
            }
          },
          child: AnimatedContainer(
            duration: MaterialAnimationConfig.quick,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: theme.surfaceColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: theme.primaryColor.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.calendar_today, size: 20, color: theme.primaryColor),
                const SizedBox(width: 12),
                Text(
                  '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}',
                  style: QTextStyles.bodyMedium.copyWith(
                    color: theme.textPrimary,
                  ),
                ),
                const Spacer(),
                Icon(Icons.expand_more, size: 20, color: theme.textHint),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// 操作按钮
  Widget _buildActionButtons(QThemeData theme, ExpenseState state) {
    return Column(
      children: [
        // 删除按钮
        SizedBox(
          width: double.infinity,
          child: qcd_button.MaterialButton(
            label: '删除记录',
            type: qcd_button.ButtonType.destructive,
            icon: Icons.delete_outline,
            onPressed: () => _showDeleteDialog(theme, state),
            enableHapticFeedback: true,
          ),
        ),
        const SizedBox(height: 16),
        // 保存按钮
        SizedBox(
          width: double.infinity,
          child: qcd_button.MaterialButton(
            label: '保存修改',
            type: qcd_button.ButtonType.primary,
            icon: Icons.save_outlined,
            isLoading: _isLoading,
            onPressed: () => _saveExpense(theme, state),
            enableHapticFeedback: true,
          ),
        ),
      ],
    );
  }

  /// 删除确认对话框
  void _showDeleteDialog(QThemeData theme, ExpenseState state) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.backgroundColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          '确认删除',
          style: QTextStyles.titleMedium.copyWith(
            color: theme.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          '删除后无法恢复，确定删除这条记录吗？',
          style: QTextStyles.bodyMedium.copyWith(color: theme.textSecondary),
        ),
        actions: [
          MaterialTextButton(
            label: '取消',
            onPressed: () => Navigator.pop(ctx),
            color: theme.textHint,
          ),
          MaterialTextButton(
            label: '删除',
            onPressed: () {
              HapticFeedback.heavyImpact();
              state.deleteExpense(widget.expense.id);
              Navigator.pop(ctx); // 关闭对话框
              Navigator.pop(context); // 关闭编辑界面
            },
            isDestructive: true,
          ),
        ],
      ),
    );
  }

  /// 保存消费记录
  void _saveExpense(QThemeData theme, ExpenseState state) async {
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      _showErrorDialog(theme, '请输入有效的金额');
      return;
    }

    if (_descriptionController.text.trim().isEmpty) {
      _showErrorDialog(theme, '请输入消费描述');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final updatedExpense = Expense(
        id: widget.expense.id,
        amount: amount,
        category: _selectedCategory,
        tag: _selectedTag,
        incomeCategory: widget.expense.incomeCategory,
        type: widget.expense.type,
        description: _descriptionController.text.trim(),
        date: _selectedDate,
        note: widget.expense.note,
      );

      state.updateExpense(updatedExpense);

      HapticFeedback.mediumImpact();

      // 显示成功动画
      await Future.delayed(const Duration(milliseconds: 300));

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        _showErrorDialog(theme, '保存失败，请重试');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  /// 错误对话框
  void _showErrorDialog(QThemeData theme, String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.backgroundColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Icon(Icons.error_outline, color: theme.errorColor, size: 32),
        content: Text(
          message,
          style: QTextStyles.bodyMedium.copyWith(color: theme.textPrimary),
        ),
        actions: [
          MaterialTextButton(label: '确定', onPressed: () => Navigator.pop(ctx)),
        ],
      ),
    );
  }
}
