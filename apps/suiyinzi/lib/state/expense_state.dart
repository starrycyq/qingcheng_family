import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:storage/storage.dart';

/// 消费分类
enum ExpenseCategory {
  food('餐饮', Icons.restaurant, '🍜'),
  transport('交通', Icons.directions_car, '🚗'),
  shopping('购物', Icons.shopping_bag, '🛍️'),
  entertainment('娱乐', Icons.sports_esports, '🎮'),
  health('健康', Icons.favorite, '💊'),
  education('学习', Icons.school, '📚'),
  housing('住房', Icons.home, '🏠'),
  other('其他', Icons.more_horiz, '📦');

  const ExpenseCategory(this.label, this.icon, this.emoji);
  final String label;
  final IconData icon;
  final String emoji;
}

/// 收入分类
enum IncomeCategory {
  salary('工资', Icons.work, '💰'),
  bonus('奖金', Icons.emoji_events, '🎉'),
  investment('投资', Icons.trending_up, '📈'),
  partTime('兼职', Icons.schedule, '⏰'),
  gift('红包', Icons.card_giftcard, '🧧'),
  refund('退款', Icons.currency_exchange, '💱'),
  other('其他', Icons.more_horiz, '📦');

  const IncomeCategory(this.label, this.icon, this.emoji);
  final String label;
  final IconData icon;
  final String emoji;
}

/// 消费标签
enum ExpenseTag {
  worth('值得', Icons.thumb_up, Colors.green),
  impulse('冲动', Icons.flash_on, Colors.orange),
  wasted('被坑', Icons.sentiment_dissatisfied, Colors.red);

  const ExpenseTag(this.label, this.icon, this.color);
  final String label;
  final IconData icon;
  final Color color;
}

/// 记录类型
enum RecordType { expense, income }

/// 账本记录
class Expense {
  const Expense({
    required this.id,
    required this.amount,
    required this.category,
    this.tag,
    this.incomeCategory,
    required this.type,
    required this.description,
    required this.date,
    this.note,
  });

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
    id: json['id'] as String,
    amount: (json['amount'] as num).toDouble(),
    category: ExpenseCategory.values.byName(json['category'] as String),
    tag: json['tag'] != null
        ? ExpenseTag.values.byName(json['tag'] as String)
        : null,
    incomeCategory: json['incomeCategory'] != null
        ? IncomeCategory.values.byName(json['incomeCategory'] as String)
        : null,
    type: json['type'] != null
        ? RecordType.values.byName(json['type'] as String)
        : RecordType.expense,
    description: json['description'] as String,
    date: DateTime.parse(json['date'] as String),
    note: json['note'] as String?,
  );

  final String id;
  final double amount;
  final ExpenseCategory category;
  final ExpenseTag? tag;
  final IncomeCategory? incomeCategory;
  final RecordType type;
  final String description;
  final DateTime date;
  final String? note;

  Map<String, dynamic> toJson() => {
    'id': id,
    'amount': amount,
    'category': category.name,
    'tag': tag?.name,
    'incomeCategory': incomeCategory?.name,
    'type': type.name,
    'description': description,
    'date': date.toIso8601String(),
    'note': note,
  };
}

/// 碎银子状态
class ExpenseState extends ChangeNotifier {
  List<Expense> _expenses = [];
  List<Expense> get expenses => List.unmodifiable(_expenses);

  double _monthlyBudget = 5000;
  double get monthlyBudget => _monthlyBudget;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  ExpenseCategory? _filterCategory;
  ExpenseCategory? get filterCategory => _filterCategory;

  List<Expense> get filteredExpenses {
    var list = _expenses;
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list
          .where(
            (e) =>
                e.description.toLowerCase().contains(q) ||
                e.category.label.toLowerCase().contains(q) ||
                (e.note?.toLowerCase().contains(q) ?? false),
          )
          .toList();
    }
    if (_filterCategory != null) {
      list = list.where((e) => e.category == _filterCategory).toList();
    }
    return list;
  }

  Future<void> init() async {
    final data = QingChengStorage.instance.getFamilyData<String>(
      'suiyinzi_expenses',
    );
    if (data != null) {
      final list = jsonDecode(data) as List;
      _expenses = list
          .map((e) => Expense.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    final budgetData = QingChengStorage.instance.getFamilyData<double>(
      'suiyinzi_budget',
    );
    if (budgetData != null) {
      _monthlyBudget = budgetData;
    }
    notifyListeners();
  }

  Future<void> _save() async {
    await QingChengStorage.instance.setFamilyData(
      'suiyinzi_expenses',
      jsonEncode(_expenses.map((e) => e.toJson()).toList()),
    );
  }

  void addExpense(Expense expense) {
    _expenses.insert(0, expense);
    _save();
    notifyListeners();
  }

  void updateExpense(Expense expense) {
    final index = _expenses.indexWhere((e) => e.id == expense.id);
    if (index != -1) {
      _expenses[index] = expense;
      _save();
      notifyListeners();
    }
  }

  void deleteExpense(String id) {
    _expenses.removeWhere((e) => e.id == id);
    _save();
    notifyListeners();
  }

  void clearHistory() {
    _expenses = [];
    _save();
    notifyListeners();
  }

  void setSearchQuery(String q) {
    _searchQuery = q;
    notifyListeners();
  }

  void setFilterCategory(ExpenseCategory? cat) {
    _filterCategory = cat;
    notifyListeners();
  }

  double get totalAmount => _expenses.fold(0, (sum, e) => sum + e.amount);

  // 今日消费
  double get todayTotal {
    final today = DateTime.now();
    return _expenses
        .where(
          (e) =>
              e.date.year == today.year &&
              e.date.month == today.month &&
              e.date.day == today.day &&
              e.type == RecordType.expense,
        )
        .fold(0, (sum, e) => sum + e.amount);
  }

  // 今日收入
  double get todayIncome {
    final today = DateTime.now();
    return _expenses
        .where(
          (e) =>
              e.date.year == today.year &&
              e.date.month == today.month &&
              e.date.day == today.day &&
              e.type == RecordType.income,
        )
        .fold(0, (sum, e) => sum + e.amount);
  }

  // 本月消费
  double get monthTotal {
    final now = DateTime.now();
    return _expenses
        .where(
          (e) =>
              e.date.year == now.year &&
              e.date.month == now.month &&
              e.type == RecordType.expense,
        )
        .fold(0, (sum, e) => sum + e.amount);
  }

  // 本月收入
  double get monthIncome {
    final now = DateTime.now();
    return _expenses
        .where(
          (e) =>
              e.date.year == now.year &&
              e.date.month == now.month &&
              e.type == RecordType.income,
        )
        .fold(0, (sum, e) => sum + e.amount);
  }

  // 预算进度（0-1）
  double get budgetProgress => (monthTotal / _monthlyBudget).clamp(0, 1);

  // 预算剩余
  double get budgetRemaining =>
      (_monthlyBudget - monthTotal).clamp(0, double.infinity);

  // 设置预算
  Future<void> setBudget(double budget) async {
    _monthlyBudget = budget;
    await QingChengStorage.instance.setFamilyData('suiyinzi_budget', budget);
    notifyListeners();
  }

  Map<ExpenseCategory, double> get categoryTotals {
    final now = DateTime.now();
    final totals = <ExpenseCategory, double>{};
    for (final e in _expenses) {
      if (e.date.year == now.year &&
          e.date.month == now.month &&
          e.type == RecordType.expense) {
        totals[e.category] = (totals[e.category] ?? 0) + e.amount;
      }
    }
    return totals;
  }

  Map<IncomeCategory, double> get incomeCategoryTotals {
    final now = DateTime.now();
    final totals = <IncomeCategory, double>{};
    for (final e in _expenses) {
      if (e.date.year == now.year &&
          e.date.month == now.month &&
          e.type == RecordType.income) {
        final ic = e.incomeCategory ?? IncomeCategory.other;
        totals[ic] = (totals[ic] ?? 0) + e.amount;
      }
    }
    return totals;
  }

  // 最近6个月消费趋势
  List<Map<String, dynamic>> get recentMonthsTrend {
    final now = DateTime.now();
    final result = <Map<String, dynamic>>[];
    for (var i = 5; i >= 0; i--) {
      final d = DateTime(now.year, now.month - i, 1);
      final total = _expenses
          .where(
            (e) =>
                e.date.year == d.year &&
                e.date.month == d.month &&
                e.type == RecordType.expense,
          )
          .fold(0.0, (sum, e) => sum + e.amount);
      result.add({'month': '${d.month}月', 'total': total});
    }
    return result;
  }

  // 本月各标签消费总额
  Map<ExpenseTag, double> get tagTotals {
    final now = DateTime.now();
    final totals = <ExpenseTag, double>{};
    for (final e in _expenses) {
      if (e.date.year == now.year &&
          e.date.month == now.month &&
          e.type == RecordType.expense &&
          e.tag != null) {
        totals[e.tag!] = (totals[e.tag!] ?? 0) + e.amount;
      }
    }
    return totals;
  }

  // 本月各标签消费占比
  Map<ExpenseTag, double> get tagPercentages {
    final totals = tagTotals;
    if (monthTotal == 0) return {};
    return totals.map((tag, amount) => MapEntry(tag, (amount / monthTotal * 100).clamp(0, 100)));
  }

  // 本月未标记的消费金额
  double get untaggedAmount {
    final now = DateTime.now();
    return _expenses
        .where(
          (e) =>
              e.date.year == now.year &&
              e.date.month == now.month &&
              e.type == RecordType.expense &&
              e.tag == null,
        )
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  // 消费理性度评估（0-100）
  int get rationalityScore {
    if (monthTotal == 0) return 100;
    final percentages = tagPercentages;
    final worthPercent = percentages[ExpenseTag.worth] ?? 0;
    final impulsePercent = percentages[ExpenseTag.impulse] ?? 0;
    final wastedPercent = percentages[ExpenseTag.wasted] ?? 0;
    // 值得消费加分，冲动和被坑扣分
    final score = (worthPercent * 1.0 - impulsePercent * 0.5 - wastedPercent * 1.0).clamp(0, 100);
    return score.round();
  }

  // 理性度评估文字
  String get rationalityMessage {
    final score = rationalityScore;
    if (score >= 80) return '本月消费较理性，继续保持!';
    if (score >= 60) return '消费基本合理，可以更精打细算';
    if (score >= 40) return '冲动消费偏多，下次购物前多思考';
    return '消费较不理性，建议记账时认真反思';
  }
}
