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

  Expense({
    String? id,
    required this.amount,
    required this.category,
    DateTime? dateTime,
    this.note,
  })  : id = id ?? const Uuid().v4(),
        dateTime = dateTime ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'category': category.name,
      'dateTime': dateTime.toIso8601String(),
      'note': note,
    };
  }

  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'] as String,
      amount: (map['amount'] as num).toDouble(),
      category: ExpenseCategory.fromString(map['category'] as String),
      dateTime: DateTime.parse(map['dateTime'] as String),
      note: map['note'] as String?,
    );
  }

  Expense copyWith({
    String? id,
    double? amount,
    ExpenseCategory? category,
    DateTime? dateTime,
    String? note,
  }) {
    return Expense(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      dateTime: dateTime ?? this.dateTime,
      note: note ?? this.note,
    );
  }

  @override
  String toString() {
    return 'Expense(id: $id, amount: $amount, category: ${category.label}, dateTime: $dateTime)';
  }
}