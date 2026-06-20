import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../models/transaction.dart';
import '../models/category.dart';
import '../models/budget.dart';

class DatabaseService {
  DatabaseService._privateConstructor();

  static final DatabaseService instance = DatabaseService._privateConstructor();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'dompetku.db');

    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        icon TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount REAL NOT NULL,
        type TEXT NOT NULL,
        categoryId INTEGER NOT NULL,
        date TEXT NOT NULL,
        note TEXT,
        FOREIGN KEY (categoryId) REFERENCES categories (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE budgets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        month INTEGER NOT NULL,
        year INTEGER NOT NULL,
        totalLimit REAL NOT NULL
      )
    ''');

    await db.execute('''
  CREATE TABLE category_budgets (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    month INTEGER,
    year INTEGER,
    category_id INTEGER,
    budget_limit REAL,
    FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE CASCADE
  )
''');

    final defaultCategories = [
      {'name': 'Makanan & Minuman', 'icon': 'fastfood'},
      {'name': 'Transportasi', 'icon': 'directions_bus'},
      {'name': 'Dana Darurat', 'icon': 'account_balance_wallet'},
      {'name': 'Tugas & Kuliah', 'icon': 'menu_book'},
      {'name': 'Hiburan', 'icon': 'movie'},
      {'name': 'Kos & Tagihan', 'icon': 'home'},
    ];

    for (var cat in defaultCategories) {
      await db.insert('categories', cat);
    }
  }

  Future<List<Category>> getAllCategories() async {
    final db = await instance.database;
    final result = await db.query('categories');
    return result.map((json) => Category.fromMap(json)).toList();
  }

  Future<int> insertTransaction(TransactionModel transaction) async {
    final db = await instance.database;
    return await db.insert('transactions', transaction.toMap());
  }

  Future<List<Map<String, dynamic>>> getTransactionsWithCategory({
    String? monthRaw,
    String? type,
  }) async {
    final db = await instance.database;

    String whereClause = '';
    List<dynamic> whereArgs = [];

    if (monthRaw != null) {
      whereClause += "transactions.date LIKE ?";
      whereArgs.add('$monthRaw%');
    }

    if (type != null) {
      if (whereClause.isNotEmpty) whereClause += " AND ";
      whereClause += "transactions.type = ?";
      whereArgs.add(type);
    }

    final String query =
        '''
      SELECT transactions.*, categories.name as categoryName, categories.icon as categoryIcon 
      FROM transactions
      LEFT JOIN categories ON transactions.categoryId = categories.id
      ${whereClause.isNotEmpty ? 'WHERE $whereClause' : ''}
      ORDER BY transactions.date DESC
    ''';

    return await db.rawQuery(query, whereArgs);
  }

  Future<int> deleteTransaction(int id) async {
    final db = await instance.database;
    return await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<String, double>> getSummaryMonthly(String monthRaw) async {
    final db = await instance.database;

    final incomeResult = await db.rawQuery(
      '''
      SELECT SUM(amount) as total FROM transactions WHERE type = 'income' AND date LIKE ?
    ''',
      ['$monthRaw%'],
    );

    final expenseResult = await db.rawQuery(
      '''
      SELECT SUM(amount) as total FROM transactions WHERE type = 'expense' AND date LIKE ?
    ''',
      ['$monthRaw%'],
    );

    final allIncome = await db.rawQuery(
      "SELECT SUM(amount) as total FROM transactions WHERE type = 'income'",
    );
    final allExpense = await db.rawQuery(
      "SELECT SUM(amount) as total FROM transactions WHERE type = 'expense'",
    );

    double totalIncomeThisMonth =
        (incomeResult.first['total'] as num?)?.toDouble() ?? 0.0;
    double totalExpenseThisMonth =
        (expenseResult.first['total'] as num?)?.toDouble() ?? 0.0;

    double totalAllIncome =
        (allIncome.first['total'] as num?)?.toDouble() ?? 0.0;
    double totalAllExpense =
        (allExpense.first['total'] as num?)?.toDouble() ?? 0.0;
    double currentBalance = totalAllIncome - totalAllExpense;

    return {
      'currentBalance': currentBalance,
      'totalIncome': totalIncomeThisMonth,
      'totalExpense': totalExpenseThisMonth,
    };
  }

  Future<List<Map<String, dynamic>>> getExpenseGroupedByCategory(
    String monthRaw,
  ) async {
    final db = await instance.database;
    return await db.rawQuery(
      '''
      SELECT categories.name, SUM(transactions.amount) as totalAmount, categories.icon
      FROM transactions
      INNER JOIN categories ON transactions.categoryId = categories.id
      WHERE transactions.type = 'expense' AND transactions.date LIKE ?
      GROUP BY transactions.categoryId
    ''',
      ['$monthRaw%'],
    );
  }

  Future<int> setOrUpdateBudget(Budget budget) async {
    final db = await instance.database;

    final existing = await db.query(
      'budgets',
      where: 'month = ? AND year = ?',
      whereArgs: [budget.month, budget.year],
    );

    if (existing.isNotEmpty) {
      return await db.update(
        'budgets',
        budget.toMap(),
        where: 'month = ? AND year = ?',
        whereArgs: [budget.month, budget.year],
      );
    } else {
      return await db.insert('budgets', budget.toMap());
    }
  }

  Future<Budget?> getBudgetByMonth(int month, int year) async {
    final db = await instance.database;
    final result = await db.query(
      'budgets',
      where: 'month = ? AND year = ?',
      whereArgs: [month, year],
    );

    if (result.isNotEmpty) {
      return Budget.fromMap(result.first);
    }
    return null;
  }

  Future<List<Map<String, dynamic>>> getBudgetBreakdownByCategory(
    int month,
    int year,
  ) async {
    final db = await instance.database;
    String monthStr = month < 10 ? '0$month' : '$month';
    final String monthRaw = '$year-$monthStr';

    return await db.rawQuery(
      '''
    SELECT 
      c.id as categoryId, 
      c.name, 
      c.icon,
      COALESCE(cb.budget_limit, 0.0) as budgetLimit,
      COALESCE(SUM(CASE WHEN t.type = 'expense' THEN t.amount ELSE 0 END), 0) as totalUsed
    FROM categories c
    LEFT JOIN category_budgets cb ON c.id = cb.category_id AND cb.month = ? AND cb.year = ?
    LEFT JOIN transactions t ON c.id = t.categoryId AND t.date LIKE ?
    GROUP BY c.id
  ''',
      [month, year, '$monthRaw%'],
    );
  }

  Future<void> saveCategoryBudget(
    int month,
    int year,
    int categoryId,
    double limit,
  ) async {
    final db = await instance.database;

    final List<Map<String, dynamic>> existing = await db.query(
      'category_budgets',
      where: 'month = ? AND year = ? AND category_id = ?',
      whereArgs: [month, year, categoryId],
    );

    if (existing.isNotEmpty) {
      await db.update(
        'category_budgets',
        {'budget_limit': limit},
        where: 'id = ?',
        whereArgs: [existing.first['id']],
      );
    } else {
      await db.insert('category_budgets', {
        'month': month,
        'year': year,
        'category_id': categoryId,
        'budget_limit': limit,
      });
    }
  }
}
