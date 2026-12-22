import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

/// 随心记（账本）数据库服务
class DatabaseService {
  DatabaseService._();
  static DatabaseService? _instance;
  static DatabaseService get instance => _instance ??= DatabaseService._();

  Database? _db;
  Database get db => _db!;

  Future<void> initialize() async {
    _db = await _initDb();
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    return openDatabase(
      p.join(dbPath, 'qingcheng_suiyinzi.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE expenses (
            id TEXT PRIMARY KEY,
            amount REAL,
            category TEXT,
            note TEXT,
            date TEXT,
            payment_method TEXT DEFAULT 'cash',
            created_at TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE categories (
            id TEXT PRIMARY KEY,
            name TEXT,
            icon TEXT DEFAULT 'shopping_bag',
            color INTEGER DEFAULT 0xFF0EA5E9,
            is_default INTEGER DEFAULT 0
          )
        ''');
        await db.execute('''
          CREATE TABLE budgets (
            id TEXT PRIMARY KEY,
            amount REAL,
            period TEXT DEFAULT 'monthly',
            start_date TEXT,
            end_date TEXT,
            is_active INTEGER DEFAULT 1
          )
        ''');
        await db.execute('''
          CREATE TABLE ledger_settings (
            key TEXT PRIMARY KEY,
            value TEXT,
            updated_at TEXT
          )
        ''');

        // 插入默认分类
        final defaultCategories = [
          {'id': 'food', 'name': '餐饮', 'icon': 'restaurant', 'color': 0xFFEF4444},
          {'id': 'transport', 'name': '交通', 'icon': 'directions_bus', 'color': 0xFFF59E0B},
          {'id': 'shopping', 'name': '购物', 'icon': 'shopping_bag', 'color': 0xFF10B981},
          {'id': 'entertainment', 'name': '娱乐', 'icon': 'movie', 'color': 0xFF8B5CF6},
          {'id': 'housing', 'name': '居住', 'icon': 'home', 'color': 0xFF3B82F6},
          {'id': 'medical', 'name': '医疗', 'icon': 'local_hospital', 'color': 0xFFEC4899},
          {'id': 'education', 'name': '教育', 'icon': 'school', 'color': 0xFF14B8A6},
          {'id': 'other', 'name': '其他', 'icon': 'more_horiz', 'color': 0xFF6B7280},
        ];
        for (final cat in defaultCategories) {
          await db.insert('categories', cat);
        }
      },
    );
  }

  // ==================== 消费记录 ====================

  Future<String> addExpense({
    required double amount,
    required String category,
    String? note,
    DateTime? date,
    String paymentMethod = 'cash',
  }) async {
    final id = const Uuid().v4();
    await db.insert('expenses', {
      'id': id,
      'amount': amount,
      'category': category,
      'note': note,
      'date': (date ?? DateTime.now()).toIso8601String(),
      'payment_method': paymentMethod,
      'created_at': DateTime.now().toIso8601String(),
    });
    return id;
  }

  Future<void> deleteExpense(String id) async {
    await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> getExpensesForDate(DateTime date) async {
    final start = DateTime(date.year, date.month, date.day).toIso8601String();
    final end = DateTime(date.year, date.month, date.day, 23, 59, 59).toIso8601String();
    return await db.query(
      'expenses',
      where: 'date BETWEEN ? AND ?',
      whereArgs: [start, end],
      orderBy: 'date DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getExpensesForMonth(int year, int month) async {
    final start = DateTime(year, month, 1).toIso8601String();
    final end = DateTime(year, month + 1, 1).toIso8601String();
    return await db.query(
      'expenses',
      where: 'date BETWEEN ? AND ?',
      whereArgs: [start, end],
      orderBy: 'date DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getRecentExpenses({int limit = 50}) async {
    return await db.query('expenses', orderBy: 'date DESC', limit: limit);
  }

  Future<double> getTotalForPeriod(DateTime start, DateTime end) async {
    final result = await db.rawQuery(
      'SELECT SUM(amount) as total FROM expenses WHERE date BETWEEN ? AND ?',
      [start.toIso8601String(), end.toIso8601String()],
    );
    return (result.first['total'] as double?) ?? 0.0;
  }

  Future<Map<String, double>> getCategoryTotalsForMonth(int year, int month) async {
    final start = DateTime(year, month, 1).toIso8601String();
    final end = DateTime(year, month + 1, 1).toIso8601String();
    final result = await db.rawQuery(
      'SELECT category, SUM(amount) as total FROM expenses WHERE date BETWEEN ? AND ? GROUP BY category',
      [start, end],
    );
    return {for (final r in result) r['category'] as String: (r['total'] as double?) ?? 0.0};
  }

  // ==================== 分类 ====================

  Future<List<Map<String, dynamic>>> getAllCategories() async {
    return await db.query('categories');
  }

  Future<void> addCategory({
    required String name,
    String icon = 'shopping_bag',
    int color = 0xFF0EA5E9,
  }) async {
    await db.insert('categories', {
      'id': const Uuid().v4(),
      'name': name,
      'icon': icon,
      'color': color,
    });
  }

  // ==================== 预算 ====================

  Future<void> setBudget({
    required double amount,
    String period = 'monthly',
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    await db.insert('budgets', {
      'id': const Uuid().v4(),
      'amount': amount,
      'period': period,
      'start_date': (startDate ?? DateTime.now()).toIso8601String(),
      'end_date': endDate?.toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<Map<String, dynamic>?> getActiveBudget() async {
    final rows = await db.query('budgets', where: 'is_active = 1', limit: 1);
    return rows.isNotEmpty ? rows.first : null;
  }

  // ==================== 设置 ====================

  Future<String?> getSetting(String key) async {
    final rows = await db.query('ledger_settings', where: 'key = ?', whereArgs: [key]);
    return rows.isNotEmpty ? rows.first['value'] as String : null;
  }

  Future<void> setSetting(String key, String value) async {
    await db.insert('ledger_settings', {
      'key': key,
      'value': value,
      'updated_at': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> dispose() async {
    await _db?.close();
  }
}
