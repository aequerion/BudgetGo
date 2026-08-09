import 'package:uuid/uuid.dart';

enum ExpenseCategory {
  food('Food', '🍔'),
  transport('Transport', '🚗'),
  shopping('Shopping', '🛍️'),
  entertainment('Entertainment', '🎬'),
  bills('Bills', '📄'),
  health('Health', '💊'),
  other('Other', '📦');

  final String label;
  final String emoji;

  const ExpenseCategory(this.label, this.emoji);

  static ExpenseCategory fromString(String value) {
    return ExpenseCategory.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ExpenseCategory.other,
    );
  }
}

class Expense {
  final String id;
  final double amount;
  final ExpenseCategory category;
  final DateTime dateTime;
  final String? note;
  final bool isPastDateEntry; // True if this expense was added for a past date

  Expense({
    String? id,
    required this.amount,
    required this.category,
    DateTime? dateTime,
    this.note,
    this.isPastDateEntry = false,
  })  : id = id ?? const Uuid().v4(),
        dateTime = dateTime ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'category': category.name,
      'dateTime': dateTime.toIso8601String(),
      'note': note,
      'isPastDateEntry': isPastDateEntry ? 1 : 0,
    };
  }

  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'] as String,
      amount: (map['amount'] as num).toDouble(),
      category: ExpenseCategory.fromString(map['category'] as String),
      dateTime: DateTime.parse(map['dateTime'] as String),
      note: map['note'] as String?,
      isPastDateEntry: (map['isPastDateEntry'] as int?) == 1,
    );
  }

  Expense copyWith({
    String? id,
    double? amount,
    ExpenseCategory? category,
    DateTime? dateTime,
    String? note,
    bool? isPastDateEntry,
  }) {
    return Expense(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      dateTime: dateTime ?? this.dateTime,
      note: note ?? this.note,
      isPastDateEntry: isPastDateEntry ?? this.isPastDateEntry,
    );
  }

  @override
  String toString() {
    return 'Expense(id: $id, amount: $amount, category: ${category.label}, dateTime: $dateTime)';
  }
}