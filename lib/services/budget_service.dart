import 'package:shared_preferences/shared_preferences.dart';
import 'database_service.dart';
import 'sync_service.dart';
import '../models/expense.dart';
import '../models/daily_record.dart';
import '../models/monthly_record.dart';

class BudgetService {
  static const String _dailyBudgetKey = 'daily_budget';
  static const double _defaultDailyBudget = 100.0;

  // ==================== BUDGET SETTINGS ====================

  static Future<double> getDailyBudget() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_dailyBudgetKey) ?? _defaultDailyBudget;
  }

  static Future<void> setDailyBudget(double budget) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_dailyBudgetKey, budget);
    
    // Sync settings to cloud
    SyncService().syncSettings();
  }

  // ==================== DAILY RECORD MANAGEMENT ====================

  /// Get or create today's daily record with proper budget calculation
  static Future<DailyRecord> getTodayRecord() async {
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    
    // Check if record exists
    var record = await DatabaseService.getDailyRecord(todayDate);
    
    if (record == null) {
      // Create new record for today
      record = await _createDailyRecord(todayDate);
    }
    
    return record;
  }

  /// Create a daily record with rolling budget calculation
  static Future<DailyRecord> _createDailyRecord(DateTime date) async {
    final dailyBudget = await getDailyBudget();
    double adjustedBudget = dailyBudget;
    double carryOver = 0;

    // Check if this is the first day of the month
    if (date.day > 1) {
      // Get yesterday's record to calculate carry over
      final yesterday = date.subtract(const Duration(days: 1));
      final yesterdayRecord = await DatabaseService.getDailyRecord(yesterday);
      
      if (yesterdayRecord != null) {
        // Calculate carry over from yesterday
        // Positive = surplus (under budget), Negative = deficit (over budget)
        carryOver = yesterdayRecord.remaining;
        adjustedBudget = dailyBudget + carryOver;
      }
    }

    // Ensure monthly record exists
    await _ensureMonthlyRecord(date.year, date.month, dailyBudget);

    final record = DailyRecord(
      date: date,
      originalBudget: dailyBudget,
      adjustedBudget: adjustedBudget,
      carryOver: carryOver,
      expenses: [],
    );

    await DatabaseService.insertOrUpdateDailyRecord(record);
    return record;
  }

  /// Ensure monthly record exists for the given month
  /// If creating a new record, startDay is set to the current day (for mid-month starts)
  static Future<void> _ensureMonthlyRecord(int year, int month, double dailyBudget, {int? startDay}) async {
    final existing = await DatabaseService.getMonthlyRecord(year, month);
    if (existing == null) {
      // If no start day provided, use today's day for the current month
      // or day 1 for past/future months
      final now = DateTime.now();
      int actualStartDay;
      if (startDay != null) {
        actualStartDay = startDay;
      } else if (year == now.year && month == now.month) {
        // Current month - start from today
        actualStartDay = now.day;
      } else {
        // Past or future month - start from day 1
        actualStartDay = 1;
      }
      
      final monthlyRecord = MonthlyRecord(
        month: month,
        year: year,
        dailyBudget: dailyBudget,
        startDay: actualStartDay,
      );
      await DatabaseService.insertOrUpdateMonthlyRecord(monthlyRecord);
      
      // Sync monthly record to cloud
      SyncService().syncMonthlyRecord(monthlyRecord);
    }
  }

  // ==================== EXPENSE MANAGEMENT ====================

  /// Add an expense and update the daily record
  static Future<void> addExpense(Expense expense) async {
    // Insert the expense
    await DatabaseService.insertExpense(expense);
    
    // Ensure daily record exists for the expense date
    final expenseDate = DateTime(
      expense.dateTime.year,
      expense.dateTime.month,
      expense.dateTime.day,
    );
    
    var record = await DatabaseService.getDailyRecord(expenseDate);
    if (record == null) {
      record = await _createDailyRecord(expenseDate);
    }
    
    // Recalculate future days' budgets if this affects them
    await _recalculateFutureBudgets(expenseDate);
    
    // Sync expense to cloud
    SyncService().syncExpense(expense);
    if (record != null) {
      SyncService().syncDailyRecord(record);
    }
  }

  /// Update an existing expense and recalculate budgets
  static Future<void> updateExpense(Expense expense) async {
    // Get the old expense to check if date changed
    final expenses = await DatabaseService.getAllExpenses();
    final oldExpense = expenses.firstWhere(
      (e) => e.id == expense.id,
      orElse: () => throw Exception('Expense not found'),
    );
    
    final oldDate = DateTime(
      oldExpense.dateTime.year,
      oldExpense.dateTime.month,
      oldExpense.dateTime.day,
    );
    
    final newDate = DateTime(
      expense.dateTime.year,
      expense.dateTime.month,
      expense.dateTime.day,
    );
    
    // Update the expense
    await DatabaseService.updateExpense(expense);
    
    // Recalculate budgets for affected dates
    await _recalculateFutureBudgets(oldDate);
    if (oldDate != newDate) {
      await _recalculateFutureBudgets(newDate);
    }
    
    // Sync expense to cloud
    SyncService().syncExpense(expense);
    
    // Sync affected daily records
    final oldRecord = await DatabaseService.getDailyRecord(oldDate);
    if (oldRecord != null) {
      SyncService().syncDailyRecord(oldRecord);
    }
    if (oldDate != newDate) {
      final newRecord = await DatabaseService.getDailyRecord(newDate);
      if (newRecord != null) {
        SyncService().syncDailyRecord(newRecord);
      }
    }
  }

  /// Delete an expense and recalculate budgets
  static Future<void> deleteExpense(String expenseId) async {
    // Get the expense first to know its date
    final expenses = await DatabaseService.getAllExpenses();
    final expense = expenses.firstWhere(
      (e) => e.id == expenseId,
      orElse: () => throw Exception('Expense not found'),
    );
    
    final expenseDate = DateTime(
      expense.dateTime.year,
      expense.dateTime.month,
      expense.dateTime.day,
    );
    
    // Delete the expense
    await DatabaseService.deleteExpense(expenseId);
    
    // Recalculate future days' budgets
    await _recalculateFutureBudgets(expenseDate);
    
    // Delete expense from cloud
    SyncService().deleteExpenseFromCloud(expenseId);
    
    // Sync affected daily record
    final record = await DatabaseService.getDailyRecord(expenseDate);
    if (record != null) {
      SyncService().syncDailyRecord(record);
    }
  }

  /// Recalculate budgets for days after the given date
  static Future<void> _recalculateFutureBudgets(DateTime fromDate) async {
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    
    // Only recalculate if the change affects today or future days in the same month
    if (fromDate.year != todayDate.year || fromDate.month != todayDate.month) {
      return;
    }
    
    final dailyBudget = await getDailyBudget();
    var currentDate = fromDate.add(const Duration(days: 1));
    
    while (currentDate.month == fromDate.month && 
           (currentDate.isBefore(todayDate) || currentDate.isAtSameMomentAs(todayDate))) {
      final previousDate = currentDate.subtract(const Duration(days: 1));
      final previousRecord = await DatabaseService.getDailyRecord(previousDate);
      
      if (previousRecord != null) {
        final carryOver = previousRecord.remaining;
        final adjustedBudget = dailyBudget + carryOver;
        
        final existingRecord = await DatabaseService.getDailyRecord(currentDate);
        if (existingRecord != null) {
          final updatedRecord = existingRecord.copyWith(
            carryOver: carryOver,
            adjustedBudget: adjustedBudget,
          );
          await DatabaseService.insertOrUpdateDailyRecord(updatedRecord);
        }
      }
      
      currentDate = currentDate.add(const Duration(days: 1));
    }
  }

  // ==================== MONTHLY SUMMARY ====================

  /// Get the current month's record with all data
  static Future<MonthlyRecord> getCurrentMonthRecord() async {
    final now = DateTime.now();
    return await getMonthRecord(now.year, now.month);
  }

  /// Get a specific month's record
  static Future<MonthlyRecord> getMonthRecord(int year, int month) async {
    final dailyBudget = await getDailyBudget();
    
    // Ensure monthly record exists
    await _ensureMonthlyRecord(year, month, dailyBudget);
    
    final record = await DatabaseService.getMonthlyRecord(year, month);
    if (record != null) {
      return record;
    }
    
    // Fallback - create with appropriate start day
    final now = DateTime.now();
    final startDay = (year == now.year && month == now.month) ? now.day : 1;
    return MonthlyRecord(
      month: month,
      year: year,
      dailyBudget: dailyBudget,
      startDay: startDay,
    );
  }

  /// Get all historical monthly records
  static Future<List<MonthlyRecord>> getAllMonthlyRecords() async {
    return await DatabaseService.getAllMonthlyRecords();
  }

  // ==================== STATISTICS ====================

  /// Get spending by category for a specific month
  static Future<Map<ExpenseCategory, double>> getCategorySpending(int year, int month) async {
    final expenses = await DatabaseService.getExpensesForMonth(year, month);
    final categorySpending = <ExpenseCategory, double>{};
    
    for (final expense in expenses) {
      categorySpending[expense.category] = 
          (categorySpending[expense.category] ?? 0) + expense.amount;
    }
    
    return categorySpending;
  }

  /// Get daily spending data for chart
  static Future<List<double>> getDailySpendingData(int year, int month) async {
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final data = List<double>.filled(daysInMonth, 0);
    
    final dailyRecords = await DatabaseService.getDailyRecordsForMonth(year, month);
    for (final record in dailyRecords) {
      final day = record.date.day;
      if (day >= 1 && day <= daysInMonth) {
        data[day - 1] = record.totalSpent;
      }
    }
    
    return data;
  }

  /// Check if it's the end of the month (last day)
  static bool isEndOfMonth() {
    final now = DateTime.now();
    final lastDayOfMonth = DateTime(now.year, now.month + 1, 0).day;
    return now.day == lastDayOfMonth;
  }

  /// Get the number of days remaining in the current month
  static int getDaysRemainingInMonth() {
    final now = DateTime.now();
    final lastDayOfMonth = DateTime(now.year, now.month + 1, 0).day;
    return lastDayOfMonth - now.day;
  }

  // ==================== PAST RECORD MANAGEMENT ====================

  /// Get or create a daily record for a specific date
  /// Used for viewing/editing past records
  static Future<DailyRecord> getRecordForDate(DateTime date) async {
    final targetDate = DateTime(date.year, date.month, date.day);
    
    // Check if record exists
    var record = await DatabaseService.getDailyRecord(targetDate);
    
    if (record == null) {
      // Create new record for the date
      record = await _createDailyRecord(targetDate);
    }
    
    return record;
  }

  /// Add an expense for a specific date (for adding forgotten expenses)
  static Future<void> addExpenseForDate(Expense expense, DateTime targetDate) async {
    // Create expense with the target date
    final expenseWithDate = Expense(
      id: expense.id,
      amount: expense.amount,
      category: expense.category,
      dateTime: DateTime(
        targetDate.year,
        targetDate.month,
        targetDate.day,
        DateTime.now().hour,
        DateTime.now().minute,
      ),
      note: expense.note,
    );
    
    // Insert the expense
    await DatabaseService.insertExpense(expenseWithDate);
    
    // Ensure daily record exists for the expense date
    final expenseDate = DateTime(
      expenseWithDate.dateTime.year,
      expenseWithDate.dateTime.month,
      expenseWithDate.dateTime.day,
    );
    
    var record = await DatabaseService.getDailyRecord(expenseDate);
    if (record == null) {
      record = await _createDailyRecord(expenseDate);
    }
    
    // Recalculate future days' budgets
    await _recalculateFutureBudgets(expenseDate);
    
    // Sync expense to cloud
    SyncService().syncExpense(expenseWithDate);
    if (record != null) {
      SyncService().syncDailyRecord(record);
    }
  }

  /// Check if a date is within the editable range (1st of current month to today)
  static bool isDateEditable(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final targetDate = DateTime(date.year, date.month, date.day);
    final firstOfMonth = DateTime(now.year, now.month, 1);
    
    // Date must be in current month and between 1st and today
    return targetDate.year == now.year &&
           targetDate.month == now.month &&
           !targetDate.isBefore(firstOfMonth) &&
           !targetDate.isAfter(today);
  }

  /// Get the valid date range for editing (1st of current month to today)
  static (DateTime, DateTime) getEditableDateRange() {
    final now = DateTime.now();
    final firstOfMonth = DateTime(now.year, now.month, 1);
    final today = DateTime(now.year, now.month, now.day);
    return (firstOfMonth, today);
  }
}
