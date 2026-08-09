import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/expense.dart';
import '../models/daily_record.dart';
import '../models/monthly_record.dart';

class DatabaseService {
  static Database? _database;
  static const String _dbName = 'expense_tracker.db';
  static const int _dbVersion = 3;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  static Future<void> _onCreate(Database db, int version) async {
    // Expenses table
    await db.execute('''
      CREATE TABLE expenses (
        id TEXT PRIMARY KEY,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        dateTime TEXT NOT NULL,
        note TEXT,
        isPastDateEntry INTEGER DEFAULT 0
      )
    ''');

    // Daily records table
    await db.execute('''
      CREATE TABLE daily_records (
        date TEXT PRIMARY KEY,
        originalBudget REAL NOT NULL,
        adjustedBudget REAL NOT NULL,
        carryOver REAL DEFAULT 0
      )
    ''');

    // Monthly records table
    await db.execute('''
      CREATE TABLE monthly_records (
        monthKey TEXT PRIMARY KEY,
        month INTEGER NOT NULL,
        year INTEGER NOT NULL,
        dailyBudget REAL NOT NULL,
        startDay INTEGER DEFAULT 1
      )
    ''');

    // Create indexes for faster queries
    await db.execute('CREATE INDEX idx_expenses_date ON expenses(dateTime)');
    await db.execute('CREATE INDEX idx_daily_records_date ON daily_records(date)');
  }

  static Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle database migrations here
    if (oldVersion < 2) {
      // Add startDay column to monthly_records
      await db.execute('ALTER TABLE monthly_records ADD COLUMN startDay INTEGER DEFAULT 1');
    }
    if (oldVersion < 3) {
      // Add isPastDateEntry column to expenses
      await db.execute('ALTER TABLE expenses ADD COLUMN isPastDateEntry INTEGER DEFAULT 0');
    }
  }

  // ==================== EXPENSE OPERATIONS ====================

  static Future<void> insertExpense(Expense expense) async {
    final db = await database;
    await db.insert(
      'expenses',
      expense.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<void> updateExpense(Expense expense) async {
    final db = await database;
    await db.update(
      'expenses',
      expense.toMap(),
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  static Future<void> deleteExpense(String id) async {
    final db = await database;
    await db.delete(
      'expenses',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<List<Expense>> getExpensesForDate(DateTime date) async {
    final db = await database;
    final dateStr = _dateToString(date);
    final nextDateStr = _dateToString(date.add(const Duration(days: 1)));

    final maps = await db.query(
      'expenses',
      where: 'dateTime >= ? AND dateTime < ?',
      whereArgs: [dateStr, nextDateStr],
      orderBy: 'dateTime DESC',
    );

    return maps.map((map) => Expense.fromMap(map)).toList();
  }

  static Future<List<Expense>> getExpensesForMonth(int year, int month) async {
    final db = await database;
    final startDate = DateTime(year, month, 1);
    final endDate = DateTime(year, month + 1, 1);

    final maps = await db.query(
      'expenses',
      where: 'dateTime >= ? AND dateTime < ?',
      whereArgs: [startDate.toIso8601String(), endDate.toIso8601String()],
      orderBy: 'dateTime DESC',
    );

    return maps.map((map) => Expense.fromMap(map)).toList();
  }

  static Future<List<Expense>> getAllExpenses() async {
    final db = await database;
    final maps = await db.query('expenses', orderBy: 'dateTime DESC');
    return maps.map((map) => Expense.fromMap(map)).toList();
  }

  // ==================== DAILY RECORD OPERATIONS ====================

  static Future<void> insertOrUpdateDailyRecord(DailyRecord record) async {
    final db = await database;
    await db.insert(
      'daily_records',
      {
        'date': record.dateKey,
        ...record.toMap(),
      }..remove('date')..['date'] = record.dateKey,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<DailyRecord?> getDailyRecord(DateTime date) async {
    final db = await database;
    final dateKey = _dateKeyFromDateTime(date);

    final maps = await db.query(
      'daily_records',
      where: 'date = ?',
      whereArgs: [dateKey],
    );

    if (maps.isEmpty) return null;

    final expenses = await getExpensesForDate(date);
    return DailyRecord(
      date: date,
      originalBudget: (maps.first['originalBudget'] as num).toDouble(),
      adjustedBudget: (maps.first['adjustedBudget'] as num).toDouble(),
      carryOver: (maps.first['carryOver'] as num?)?.toDouble() ?? 0,
      expenses: expenses,
    );
  }

  static Future<List<DailyRecord>> getDailyRecordsForMonth(int year, int month) async {
    final db = await database;
    final startKey = '$year-${month.toString().padLeft(2, '0')}-01';
    final endKey = '$year-${month.toString().padLeft(2, '0')}-32';

    final maps = await db.query(
      'daily_records',
      where: 'date >= ? AND date < ?',
      whereArgs: [startKey, endKey],
      orderBy: 'date ASC',
    );

    final records = <DailyRecord>[];
    for (final map in maps) {
      final dateStr = map['date'] as String;
      final parts = dateStr.split('-');
      final date = DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
      final expenses = await getExpensesForDate(date);
      
      records.add(DailyRecord(
        date: date,
        originalBudget: (map['originalBudget'] as num).toDouble(),
        adjustedBudget: (map['adjustedBudget'] as num).toDouble(),
        carryOver: (map['carryOver'] as num?)?.toDouble() ?? 0,
        expenses: expenses,
      ));
    }

    return records;
  }

  // ==================== MONTHLY RECORD OPERATIONS ====================

  static Future<void> insertOrUpdateMonthlyRecord(MonthlyRecord record) async {
    final db = await database;
    await db.insert(
      'monthly_records',
      {
        'monthKey': record.monthKey,
        ...record.toMap(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<MonthlyRecord?> getMonthlyRecord(int year, int month) async {
    final db = await database;
    final monthKey = '$year-${month.toString().padLeft(2, '0')}';

    final maps = await db.query(
      'monthly_records',
      where: 'monthKey = ?',
      whereArgs: [monthKey],
    );

    if (maps.isEmpty) return null;

    final dailyRecords = await getDailyRecordsForMonth(year, month);
    return MonthlyRecord(
      month: month,
      year: year,
      dailyBudget: (maps.first['dailyBudget'] as num).toDouble(),
      startDay: (maps.first['startDay'] as int?) ?? 1,
      dailyRecords: dailyRecords,
    );
  }

  static Future<List<MonthlyRecord>> getAllMonthlyRecords() async {
    final db = await database;
    final maps = await db.query('monthly_records', orderBy: 'year DESC, month DESC');

    final records = <MonthlyRecord>[];
    for (final map in maps) {
      final year = map['year'] as int;
      final month = map['month'] as int;
      final dailyRecords = await getDailyRecordsForMonth(year, month);
      
      records.add(MonthlyRecord(
        month: month,
        year: year,
        dailyBudget: (map['dailyBudget'] as num).toDouble(),
        startDay: (map['startDay'] as int?) ?? 1,
        dailyRecords: dailyRecords,
      ));
    }

    return records;
  }

  // ==================== UTILITY METHODS ====================

  static String _dateToString(DateTime date) {
    return date.toIso8601String().split('T')[0] + 'T00:00:00.000';
  }

  static String _dateKeyFromDateTime(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  static Future<void> clearAllData() async {
    final db = await database;
    await db.delete('expenses');
    await db.delete('daily_records');
    await db.delete('monthly_records');
  }

  static Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}