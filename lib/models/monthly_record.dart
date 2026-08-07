import 'daily_record.dart';

class MonthlyRecord {
  final int month;
  final int year;
  final double dailyBudget;
  final int startDay; // The day of the month when tracking started
  final List<DailyRecord> dailyRecords;

  MonthlyRecord({
    required this.month,
    required this.year,
    required this.dailyBudget,
    int? startDay,
    List<DailyRecord>? dailyRecords,
  }) : startDay = startDay ?? 1,
       dailyRecords = dailyRecords ?? [];

  int get daysInMonth => DateTime(year, month + 1, 0).day;
  
  /// Number of days we're tracking (from start day to end of month)
  int get trackingDays => daysInMonth - startDay + 1;
  
  /// Total budget is based on tracking days, not full month
  double get totalBudget => dailyBudget * trackingDays;
  
  double get totalSpent => dailyRecords.fold(0, (sum, r) => sum + r.totalSpent);
  
  double get totalSavings => totalBudget - totalSpent;
  
  double get savingsPercentage => totalBudget > 0 ? (totalSavings / totalBudget) * 100 : 0;
  
  bool get isProfit => totalSavings >= 0;
  
  String get monthKey => '$year-${month.toString().padLeft(2, '0')}';
  
  String get monthName {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month - 1];
  }

  /// Get daily spending data for chart
  List<double> get dailySpendingData {
    final data = List<double>.filled(daysInMonth, 0);
    for (final record in dailyRecords) {
      final day = record.date.day;
      if (day >= 1 && day <= daysInMonth) {
        data[day - 1] = record.totalSpent;
      }
    }
    return data;
  }

  /// Get treat suggestion based on savings
  TreatSuggestion? getTreatSuggestion() {
    if (totalSavings <= 0) return null;
    
    final treatBudget = totalSavings * 0.20; // 20% of savings
    final percentage = savingsPercentage;
    
    if (percentage >= 40) {
      return TreatSuggestion(
        title: 'Amazing Savings! 🎉',
        description: 'You saved ${percentage.toStringAsFixed(1)}% of your budget! Treat yourself to something special.',
        suggestions: [
          'A fancy dinner at your favorite restaurant',
          'That gadget you\'ve been eyeing',
          'A spa day or wellness experience',
          'A shopping spree for something you love',
        ],
        maxBudget: treatBudget.clamp(300, 500),
        emoji: '🏆',
      );
    } else if (percentage >= 20) {
      return TreatSuggestion(
        title: 'Great Job! 👏',
        description: 'You saved ${percentage.toStringAsFixed(1)}% of your budget! You deserve a nice treat.',
        suggestions: [
          'A movie night with snacks',
          'A nice meal out',
          'That book or game you wanted',
          'A relaxing cafe visit',
        ],
        maxBudget: treatBudget.clamp(100, 300),
        emoji: '🌟',
      );
    } else if (percentage >= 10) {
      return TreatSuggestion(
        title: 'Good Effort! 👍',
        description: 'You saved ${percentage.toStringAsFixed(1)}% of your budget! A small treat is in order.',
        suggestions: [
          'A nice coffee or dessert',
          'Your favorite snack',
          'A small indulgence',
          'A refreshing drink',
        ],
        maxBudget: treatBudget.clamp(50, 100),
        emoji: '☕',
      );
    } else {
      return TreatSuggestion(
        title: 'You Made It! 💪',
        description: 'You stayed within budget! Every little saving counts.',
        suggestions: [
          'A cup of chai',
          'A small sweet treat',
          'Something simple you enjoy',
        ],
        maxBudget: treatBudget.clamp(20, 50),
        emoji: '🍵',
      );
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'month': month,
      'year': year,
      'dailyBudget': dailyBudget,
      'startDay': startDay,
    };
  }

  factory MonthlyRecord.fromMap(Map<String, dynamic> map, {List<DailyRecord>? dailyRecords}) {
    return MonthlyRecord(
      month: map['month'] as int,
      year: map['year'] as int,
      dailyBudget: (map['dailyBudget'] as num).toDouble(),
      startDay: map['startDay'] as int? ?? 1,
      dailyRecords: dailyRecords,
    );
  }

  @override
  String toString() {
    return 'MonthlyRecord(month: $monthName $year, startDay: $startDay, trackingDays: $trackingDays, budget: $totalBudget, spent: $totalSpent, savings: $totalSavings)';
  }
}

class TreatSuggestion {
  final String title;
  final String description;
  final List<String> suggestions;
  final double maxBudget;
  final String emoji;

  TreatSuggestion({
    required this.title,
    required this.description,
    required this.suggestions,
    required this.maxBudget,
    required this.emoji,
  });
}