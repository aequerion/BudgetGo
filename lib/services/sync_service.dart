import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/expense.dart';
import '../models/daily_record.dart';
import '../models/monthly_record.dart';
import 'database_service.dart';

/// Sync status enum
enum SyncStatus {
  synced,
  syncing,
  offline,
  error,
}

/// Service to sync local SQLite data with Firebase Firestore
class SyncService extends ChangeNotifier {
  static final SyncService _instance = SyncService._internal();
  factory SyncService() => _instance;
  SyncService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  SyncStatus _status = SyncStatus.synced;
  String? _lastError;
  DateTime? _lastSyncTime;
  bool _isSyncing = false;

  SyncStatus get status => _status;
  String? get lastError => _lastError;
  DateTime? get lastSyncTime => _lastSyncTime;
  bool get isSyncing => _isSyncing;
  bool get isLoggedIn => _auth.currentUser != null;
  String? get userId => _auth.currentUser?.uid;

  /// Initialize sync service
  Future<void> initialize() async {
    // Load last sync time from preferences
    final prefs = await SharedPreferences.getInstance();
    final lastSyncStr = prefs.getString('last_sync_time');
    if (lastSyncStr != null) {
      _lastSyncTime = DateTime.tryParse(lastSyncStr);
    }
  }

  /// Pull all data from Firestore and replace local data
  /// Called when user logs in or app starts with logged-in user
  Future<bool> pullFromCloud() async {
    if (!isLoggedIn) return false;

    _setStatus(SyncStatus.syncing);
    _isSyncing = true;
    notifyListeners();

    try {
      final uid = userId!;

      // Clear local data first
      await DatabaseService.clearAllData();

      // Pull expenses
      final expensesSnapshot = await _firestore
          .collection('users')
          .doc(uid)
          .collection('expenses')
          .get();

      for (final doc in expensesSnapshot.docs) {
        final expense = _expenseFromFirestore(doc.data(), doc.id);
        await DatabaseService.insertExpense(expense);
      }

      // Pull daily records
      final dailySnapshot = await _firestore
          .collection('users')
          .doc(uid)
          .collection('dailyRecords')
          .get();

      for (final doc in dailySnapshot.docs) {
        final record = _dailyRecordFromFirestore(doc.data(), doc.id);
        await DatabaseService.insertOrUpdateDailyRecord(record);
      }

      // Pull monthly records
      final monthlySnapshot = await _firestore
          .collection('users')
          .doc(uid)
          .collection('monthlyRecords')
          .get();

      for (final doc in monthlySnapshot.docs) {
        final record = _monthlyRecordFromFirestore(doc.data());
        await DatabaseService.insertOrUpdateMonthlyRecord(record);
      }

      // Pull settings
      final settingsDoc = await _firestore
          .collection('users')
          .doc(uid)
          .collection('settings')
          .doc('preferences')
          .get();

      if (settingsDoc.exists) {
        final data = settingsDoc.data()!;
        final prefs = await SharedPreferences.getInstance();
        if (data['dailyBudget'] != null) {
          await prefs.setDouble('daily_budget', (data['dailyBudget'] as num).toDouble());
        }
        if (data['themeMode'] != null) {
          await prefs.setString('theme_mode', data['themeMode'] as String);
        }
      }

      await _updateLastSyncTime();
      _setStatus(SyncStatus.synced);
      _isSyncing = false;
      notifyListeners();
      return true;
    } catch (e) {
      _lastError = e.toString();
      _setStatus(SyncStatus.error);
      _isSyncing = false;
      notifyListeners();
      debugPrint('Pull from cloud error: $e');
      return false;
    }
  }

  /// Push all local data to Firestore
  /// Called after initial login if user has local data
  Future<bool> pushToCloud() async {
    if (!isLoggedIn) return false;

    _setStatus(SyncStatus.syncing);
    _isSyncing = true;
    notifyListeners();

    try {
      final uid = userId!;

      // Push all expenses
      final expenses = await DatabaseService.getAllExpenses();
      for (final expense in expenses) {
        await _firestore
            .collection('users')
            .doc(uid)
            .collection('expenses')
            .doc(expense.id)
            .set(_expenseToFirestore(expense));
      }

      // Push all monthly records (which will give us daily records info)
      final monthlyRecords = await DatabaseService.getAllMonthlyRecords();
      for (final monthly in monthlyRecords) {
        await _firestore
            .collection('users')
            .doc(uid)
            .collection('monthlyRecords')
            .doc(monthly.monthKey)
            .set(_monthlyRecordToFirestore(monthly));

        // Push daily records for this month
        for (final daily in monthly.dailyRecords) {
          await _firestore
              .collection('users')
              .doc(uid)
              .collection('dailyRecords')
              .doc(daily.dateKey)
              .set(_dailyRecordToFirestore(daily));
        }
      }

      // Push settings
      final prefs = await SharedPreferences.getInstance();
      final dailyBudget = prefs.getDouble('daily_budget') ?? 100.0;
      final themeMode = prefs.getString('theme_mode') ?? 'system';

      await _firestore
          .collection('users')
          .doc(uid)
          .collection('settings')
          .doc('preferences')
          .set({
        'dailyBudget': dailyBudget,
        'themeMode': themeMode,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      await _updateLastSyncTime();
      _setStatus(SyncStatus.synced);
      _isSyncing = false;
      notifyListeners();
      return true;
    } catch (e) {
      _lastError = e.toString();
      _setStatus(SyncStatus.error);
      _isSyncing = false;
      notifyListeners();
      debugPrint('Push to cloud error: $e');
      return false;
    }
  }

  // ==================== INDIVIDUAL SYNC METHODS ====================

  /// Sync a single expense to cloud (called after add/update)
  Future<void> syncExpense(Expense expense) async {
    if (!isLoggedIn) return;

    try {
      await _firestore
          .collection('users')
          .doc(userId!)
          .collection('expenses')
          .doc(expense.id)
          .set(_expenseToFirestore(expense));
      
      _setStatus(SyncStatus.synced);
    } catch (e) {
      _lastError = e.toString();
      _setStatus(SyncStatus.error);
      debugPrint('Sync expense error: $e');
    }
    notifyListeners();
  }

  /// Delete expense from cloud
  Future<void> deleteExpenseFromCloud(String expenseId) async {
    if (!isLoggedIn) return;

    try {
      await _firestore
          .collection('users')
          .doc(userId!)
          .collection('expenses')
          .doc(expenseId)
          .delete();
      
      _setStatus(SyncStatus.synced);
    } catch (e) {
      _lastError = e.toString();
      _setStatus(SyncStatus.error);
      debugPrint('Delete expense from cloud error: $e');
    }
    notifyListeners();
  }

  /// Sync a daily record to cloud
  Future<void> syncDailyRecord(DailyRecord record) async {
    if (!isLoggedIn) return;

    try {
      await _firestore
          .collection('users')
          .doc(userId!)
          .collection('dailyRecords')
          .doc(record.dateKey)
          .set(_dailyRecordToFirestore(record));
      
      _setStatus(SyncStatus.synced);
    } catch (e) {
      _lastError = e.toString();
      _setStatus(SyncStatus.error);
      debugPrint('Sync daily record error: $e');
    }
    notifyListeners();
  }

  /// Sync a monthly record to cloud
  Future<void> syncMonthlyRecord(MonthlyRecord record) async {
    if (!isLoggedIn) return;

    try {
      await _firestore
          .collection('users')
          .doc(userId!)
          .collection('monthlyRecords')
          .doc(record.monthKey)
          .set(_monthlyRecordToFirestore(record));
      
      _setStatus(SyncStatus.synced);
    } catch (e) {
      _lastError = e.toString();
      _setStatus(SyncStatus.error);
      debugPrint('Sync monthly record error: $e');
    }
    notifyListeners();
  }

  /// Sync settings to cloud
  Future<void> syncSettings() async {
    if (!isLoggedIn) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final dailyBudget = prefs.getDouble('daily_budget') ?? 100.0;
      final themeMode = prefs.getString('theme_mode') ?? 'system';

      await _firestore
          .collection('users')
          .doc(userId!)
          .collection('settings')
          .doc('preferences')
          .set({
        'dailyBudget': dailyBudget,
        'themeMode': themeMode,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      
      _setStatus(SyncStatus.synced);
    } catch (e) {
      _lastError = e.toString();
      _setStatus(SyncStatus.error);
      debugPrint('Sync settings error: $e');
    }
    notifyListeners();
  }

  // ==================== HELPER METHODS ====================

  void _setStatus(SyncStatus status) {
    _status = status;
    if (status != SyncStatus.error) {
      _lastError = null;
    }
  }

  Future<void> _updateLastSyncTime() async {
    _lastSyncTime = DateTime.now();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_sync_time', _lastSyncTime!.toIso8601String());
  }

  // ==================== FIRESTORE CONVERSION METHODS ====================

  Map<String, dynamic> _expenseToFirestore(Expense expense) {
    return {
      'amount': expense.amount,
      'category': expense.category.name,
      'dateTime': Timestamp.fromDate(expense.dateTime),
      'note': expense.note,
      'isPastDateEntry': expense.isPastDateEntry,
    };
  }

  Expense _expenseFromFirestore(Map<String, dynamic> data, String id) {
    return Expense(
      id: id,
      amount: (data['amount'] as num).toDouble(),
      category: ExpenseCategory.fromString(data['category'] as String),
      dateTime: (data['dateTime'] as Timestamp).toDate(),
      note: data['note'] as String?,
      isPastDateEntry: data['isPastDateEntry'] as bool? ?? false,
    );
  }

  Map<String, dynamic> _dailyRecordToFirestore(DailyRecord record) {
    return {
      'date': Timestamp.fromDate(record.date),
      'originalBudget': record.originalBudget,
      'adjustedBudget': record.adjustedBudget,
      'carryOver': record.carryOver,
    };
  }

  DailyRecord _dailyRecordFromFirestore(Map<String, dynamic> data, String dateKey) {
    final parts = dateKey.split('-');
    final date = DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
    
    return DailyRecord(
      date: date,
      originalBudget: (data['originalBudget'] as num).toDouble(),
      adjustedBudget: (data['adjustedBudget'] as num).toDouble(),
      carryOver: (data['carryOver'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> _monthlyRecordToFirestore(MonthlyRecord record) {
    return {
      'month': record.month,
      'year': record.year,
      'dailyBudget': record.dailyBudget,
      'startDay': record.startDay,
    };
  }

  MonthlyRecord _monthlyRecordFromFirestore(Map<String, dynamic> data) {
    return MonthlyRecord(
      month: data['month'] as int,
      year: data['year'] as int,
      dailyBudget: (data['dailyBudget'] as num).toDouble(),
      startDay: data['startDay'] as int? ?? 1,
    );
  }

  /// Check if cloud has data for this user
  Future<bool> hasCloudData() async {
    if (!isLoggedIn) return false;

    try {
      final expensesSnapshot = await _firestore
          .collection('users')
          .doc(userId!)
          .collection('expenses')
          .limit(1)
          .get();

      return expensesSnapshot.docs.isNotEmpty;
    } catch (e) {
      debugPrint('Check cloud data error: $e');
      return false;
    }
  }

  /// Clear all cloud data for current user
  Future<void> clearCloudData() async {
    if (!isLoggedIn) return;

    try {
      final uid = userId!;
      
      // Delete expenses
      final expenses = await _firestore
          .collection('users')
          .doc(uid)
          .collection('expenses')
          .get();
      for (final doc in expenses.docs) {
        await doc.reference.delete();
      }

      // Delete daily records
      final dailyRecords = await _firestore
          .collection('users')
          .doc(uid)
          .collection('dailyRecords')
          .get();
      for (final doc in dailyRecords.docs) {
        await doc.reference.delete();
      }

      // Delete monthly records
      final monthlyRecords = await _firestore
          .collection('users')
          .doc(uid)
          .collection('monthlyRecords')
          .get();
      for (final doc in monthlyRecords.docs) {
        await doc.reference.delete();
      }

      // Delete settings
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('settings')
          .doc('preferences')
          .delete();

    } catch (e) {
      debugPrint('Clear cloud data error: $e');
    }
  }
}