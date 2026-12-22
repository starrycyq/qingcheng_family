import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:suiyinzi/database/database_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('DatabaseService', () {
    late DatabaseService db;

    setUp(() async {
      db = DatabaseService.instance;
      await db.initialize();
    });

    tearDown(() async {
      await db.dispose();
    });

    test('should add and retrieve expense', () async {
      final id = await db.addExpense(
        amount: 35.5,
        category: 'food',
        note: 'Lunch',
      );
      expect(id, isNotNull);

      final expenses = await db.getRecentExpenses();
      expect(expenses.length, greaterThanOrEqualTo(1));
    });

    test('should calculate monthly totals', () async {
      await db.addExpense(amount: 100, category: 'food');
      await db.addExpense(amount: 50, category: 'transport');

      final now = DateTime.now();
      final totals = await db.getCategoryTotalsForMonth(now.year, now.month);

      expect(totals.containsKey('food'), isTrue);
      expect(totals.containsKey('transport'), isTrue);
    });

    test('should retrieve default categories', () async {
      final categories = await db.getAllCategories();
      expect(categories.length, greaterThanOrEqualTo(8));

      final food = categories.firstWhere((c) => c['id'] == 'food');
      expect(food['name'], '餐饮');
    });

    test('should save and retrieve settings', () async {
      await db.setSetting('currency', 'CNY');
      final value = await db.getSetting('currency');
      expect(value, 'CNY');
    });
  });
}
