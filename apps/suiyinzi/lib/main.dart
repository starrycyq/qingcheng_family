import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:capability/capability.dart';
import 'package:storage/storage.dart';
import 'package:ipc/ipc.dart';
import 'state/expense_state.dart';
import 'screens/ledger_screen.dart';
import 'screens/calculator_screen.dart';
import 'screens/stats_screen.dart';
import 'screens/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await QingChengStorage.instance.init();
  QingChengStorage.instance.setCurrentAppId('com.qingcheng.suiyinzi');

  final expenseState = ExpenseState();
  await expenseState.init();

  CapabilityRegistry.instance.register(SuiyinziRecordCapability(expenseState));
  CapabilityRegistry.instance.register(SuiyinziAnalyzeCapability(expenseState));

  try {
    final discovery = IpcDiscovery(appId: 'suiyinzi', packageName: 'com.qingcheng.suiyinzi');
    await discovery.register(
      FamilyAppInfo(
        appId: 'suiyinzi',
        packageName: 'com.qingcheng.suiyinzi',
        version: '1.0.0',
        displayName: '碎银子',
        capabilities: [
          const AppCapability(method: 'record_expense', description: '记录消费'),
          const AppCapability(method: 'analyze', description: '消费分析'),
        ],
      ),
    );
  } catch (e) {
    debugPrint('[suiyinzi] 注册到家族生态失败: $e');
    // 注册失败不影响应用独立运行
  }

    // 启动 IPC 服务端，把进程内能力桥接为跨进程能力
  final ipcServer = IpcServer(appId: 'suiyinzi', packageName: 'com.qingcheng.suiyinzi');
  ipcServer.registerCapabilityHandlers(CapabilityRegistry.instance);
  await ipcServer.start();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => QThemeProvider(initialTheme: 'bronze'),
        ),
        ChangeNotifierProvider.value(value: expenseState),
      ],
      child: const QingChengSuiyinziApp(),
    ),
  );
}

class QingChengSuiyinziApp extends StatelessWidget {
  const QingChengSuiyinziApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<QThemeProvider>();
    return MaterialApp(
      title: '碎银子',
      debugShowCheckedModeBanner: false,
      theme: themeProvider.materialTheme,
      home: const QBaseAppMainScreen(
        screens: [
          LedgerScreen(),
          CalculatorScreen(),
          StatsScreen(),
          SettingsScreen(),
        ],
        navItems: [
          QNavItem(
            label: '账本',
            icon: Icons.book_outlined,
            activeIcon: Icons.book,
          ),
          QNavItem(
            label: '计算器',
            icon: Icons.calculate_outlined,
            activeIcon: Icons.calculate,
          ),
          QNavItem(
            label: '统计',
            icon: Icons.pie_chart_outline,
            activeIcon: Icons.pie_chart,
          ),
          QNavItem(
            label: '设置',
            icon: Icons.settings_outlined,
            activeIcon: Icons.settings,
          ),
        ],
      ),
    );
  }
}

class SuiyinziRecordCapability extends CapabilityHandler {
  final ExpenseState state;
  SuiyinziRecordCapability(this.state);

  @override
  String get app => 'suiyinzi';
  @override
  CapabilityIdentifier get identifier => CapabilityIdentifier(
    app: 'suiyinzi',
    action: 'record_expense',
    description: '记录消费',
  );
  @override
  String get description => '记录消费';
  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    final amount = (params['amount'] as num?)?.toDouble() ?? 0;
    final category = params['category'] as String? ?? 'food';
    final description = params['description'] as String? ?? '无描述';
    final type = (params['type'] as String?) == 'income'
        ? RecordType.income
        : RecordType.expense;
    final note = params['note'] as String?;

    final expense = Expense(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      amount: amount,
      category: ExpenseCategory.values.firstWhere(
        (c) => c.name == category,
        orElse: () => ExpenseCategory.other,
      ),
      type: type,
      description: description,
      date: DateTime.now(),
      note: note,
    );
    state.addExpense(expense);
    return CapabilityResult.success({
      'recorded': true,
      'amount': amount,
      'category': expense.category.label,
      'type': type.name,
      'todayTotal': state.todayTotal,
      'monthTotal': state.monthTotal,
      'budgetRemaining': state.budgetRemaining,
      'message': '已记录 ${type == RecordType.income ? "收入" : "消费"} ¥$amount',
    });
  }
}

class SuiyinziAnalyzeCapability extends CapabilityHandler {
  final ExpenseState state;
  SuiyinziAnalyzeCapability(this.state);

  @override
  String get app => 'suiyinzi';
  @override
  CapabilityIdentifier get identifier => CapabilityIdentifier(
    app: 'suiyinzi',
    action: 'analyze',
    description: '消费分析',
  );
  @override
  String get description => '消费分析';
  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    final categoryTotals = state.categoryTotals.map(
      (k, v) => MapEntry(k.label, v),
    );
    return CapabilityResult.success({
      'monthTotal': state.monthTotal,
      'monthIncome': state.monthIncome,
      'todayTotal': state.todayTotal,
      'todayIncome': state.todayIncome,
      'budgetProgress': state.budgetProgress,
      'budgetRemaining': state.budgetRemaining,
      'monthlyBudget': state.monthlyBudget,
      'categoryTotals': categoryTotals,
      'totalRecords': state.expenses.length,
      'message':
          '本月消费 ¥${state.monthTotal.toStringAsFixed(2)}，预算剩余 ¥${state.budgetRemaining.toStringAsFixed(2)}',
    });
  }
}
