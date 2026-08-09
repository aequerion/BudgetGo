import 'expense.dart';

class DailyRecord {
  final DateTime date;
  final double originalBudget;
  final double adjustedBudget;
  final double carryOver; // Amount carried from previous day (positive = surplus, negative = deficit)
  final List<Expense> expenses;

  DailyRecord({
    required this.date,
    required this.originalBudget,
    required this.adjustedBudget,
    this.carryOver = 0,
    List<Expense>? expenses,
  }) : expenses = expenses ?? [];

  double get totalSpent => expenses.fold(0, (sum, e) => sum + e.amount);
  
  double get remaining => adjustedBudget - totalSpent;
  
  /// Returns expenses sorted by time (latest first)
  List<Expense> get sortedExpenses {
    final sorted = List<Expense>.from(expenses);
    sorted.sort((a, b) => b.dateTime.compareTo(a.dateTime));
    return sorted;
  }
  
  double get surplus => remaining; // Positive = under budget, Negative = over budget
  
  bool get isOverBudget => totalSpent > adjustedBudget;
  
  bool get isUnderBudget => totalSpent < adjustedBudget;

  String get dateKey => '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Map<String, dynamic> toMap() {
    return {
      'date': date.toIso8601String(),
      'originalBudget': originalBudget,
      'adjustedBudget': adjustedBudget,
      'carryOver': carryOver,
    };
  }

  factory DailyRecord.fromMap(Map<String, dynamic> map, {List<Expense>? expenses}) {
    return DailyRecord(
      date: DateTime.parse(map['date'] as String),
      originalBudget: (map['originalBudget'] as num).toDouble(),
      adjustedBudget: (map['adjustedBudget'] as num).toDouble(),
      carryOver: (map['carryOver'] as num?)?.toDouble() ?? 0,
      expenses: expenses,
    );
  }

  DailyRecord copyWith({
    DateTime? date,
    double? originalBudget,
    double? adjustedBudget,
    double? carryOver,
    List<Expense>? expenses,
  }) {
    return DailyRecord(
      date: date ?? this.date,
      originalBudget: originalBudget ?? this.originalBudget,
      adjustedBudget: adjustedBudget ?? this.adjustedBudget,
      carryOver: carryOver ?? this.carryOver,
      expenses: expenses ?? this.expenses,
    );
  }

  @override
  String toString() {
    return 'DailyRecord(date: $dateKey, budget: $adjustedBudget, spent: $totalSpent, remaining: $remaining)';
  }
}