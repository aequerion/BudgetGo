import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/monthly_record.dart';
import '../models/expense.dart';
import '../services/budget_service.dart';
import '../widgets/spending_chart.dart';
import '../widgets/treat_card.dart';

class SummaryScreen extends StatefulWidget {
  const SummaryScreen({super.key});

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  MonthlyRecord? _monthlyRecord;
  Map<ExpenseCategory, double>? _categorySpending;
  bool _isLoading = true;
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    try {
      final record = await BudgetService.getMonthRecord(_selectedYear, _selectedMonth);
      final categorySpending = await BudgetService.getCategorySpending(_selectedYear, _selectedMonth);
      
      setState(() {
        _monthlyRecord = record;
        _categorySpending = categorySpending;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading summary: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _changeMonth(int delta) {
    HapticFeedback.lightImpact();
    setState(() {
      _selectedMonth += delta;
      if (_selectedMonth > 12) {
        _selectedMonth = 1;
        _selectedYear++;
      } else if (_selectedMonth < 1) {
        _selectedMonth = 12;
        _selectedYear--;
      }
    });
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹');
    final now = DateTime.now();
    final isCurrentMonth = _selectedMonth == now.month && _selectedYear == now.year;
    final isFutureMonth = _selectedYear > now.year || 
        (_selectedYear == now.year && _selectedMonth > now.month);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D1A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Monthly Summary',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF6C5CE7),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Month Selector
                  _buildMonthSelector(isCurrentMonth, isFutureMonth),
                  
                  const SizedBox(height: 24),
                  
                  if (_monthlyRecord != null) ...[
                    // Summary Card
                    _buildSummaryCard(currencyFormat),
                    
                    const SizedBox(height: 24),
                    
                    // Spending Chart
                    _buildChartCard(),
                    
                    const SizedBox(height: 24),
                    
                    // Category Breakdown
                    _buildCategoryBreakdown(currencyFormat),
                    
                    const SizedBox(height: 24),
                    
                    // Treat Suggestion (only for completed months or end of current month)
                    if (!isFutureMonth && _monthlyRecord!.dailyRecords.isNotEmpty)
                      _buildTreatSection(),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildMonthSelector(bool isCurrentMonth, bool isFutureMonth) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2E),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => _changeMonth(-1),
            icon: const Icon(Icons.chevron_left, color: Colors.white),
          ),
          Column(
            children: [
              Text(
                months[_selectedMonth - 1],
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '$_selectedYear',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 14,
                ),
              ),
            ],
          ),
          IconButton(
            onPressed: isFutureMonth ? null : () => _changeMonth(1),
            icon: Icon(
              Icons.chevron_right,
              color: isFutureMonth ? Colors.white.withOpacity(0.3) : Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(NumberFormat currencyFormat) {
    final record = _monthlyRecord!;
    final isProfit = record.totalSavings >= 0;
    final savingsPercentage = record.savingsPercentage;

    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isProfit
                ? [const Color(0xFF1E3A2F), const Color(0xFF1E1E2E)]
                : [const Color(0xFF3A1E1E), const Color(0xFF1E1E2E)],
          ),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Main stat
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isProfit ? Icons.trending_up : Icons.trending_down,
                  color: isProfit ? const Color(0xFF4CAF50) : const Color(0xFFFF6B6B),
                  size: 32,
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isProfit ? 'Total Savings' : 'Total Loss',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      currencyFormat.format(record.totalSavings.abs()),
                      style: TextStyle(
                        color: isProfit ? const Color(0xFF4CAF50) : const Color(0xFFFF6B6B),
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            
            const SizedBox(height: 8),
            
            Text(
              '${savingsPercentage.abs().toStringAsFixed(1)}% ${isProfit ? 'saved' : 'over budget'}',
              style: TextStyle(
                color: Colors.white.withOpacity(0.5),
                fontSize: 14,
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Stats row
            Row(
              children: [
                Expanded(
                  child: _buildStatColumn(
                    'Total Budget',
                    currencyFormat.format(record.totalBudget),
                    const Color(0xFF6C5CE7),
                  ),
                ),
                Container(
                  width: 1,
                  height: 40,
                  color: Colors.white.withOpacity(0.1),
                ),
                Expanded(
                  child: _buildStatColumn(
                    'Total Spent',
                    currencyFormat.format(record.totalSpent),
                    const Color(0xFFFF6B6B),
                  ),
                ),
                Container(
                  width: 1,
                  height: 40,
                  color: Colors.white.withOpacity(0.1),
                ),
                Expanded(
                  child: _buildStatColumn(
                    'Daily Budget',
                    currencyFormat.format(record.dailyBudget),
                    Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatColumn(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.5),
            fontSize: 11,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildChartCard() {
    final record = _monthlyRecord!;
    
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: const Color(0xFF1E1E2E),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Daily Spending',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            
            if (record.dailyRecords.isEmpty)
              Container(
                height: 200,
                alignment: Alignment.center,
                child: Text(
                  'No spending data yet',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                  ),
                ),
              )
            else
              SpendingChart(
                dailySpending: record.dailySpendingData,
                dailyBudget: record.dailyBudget,
                month: _selectedMonth,
                year: _selectedYear,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryBreakdown(NumberFormat currencyFormat) {
    if (_categorySpending == null || _categorySpending!.isEmpty) {
      return const SizedBox.shrink();
    }

    final sortedCategories = _categorySpending!.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    final total = sortedCategories.fold<double>(0, (sum, e) => sum + e.value);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: const Color(0xFF1E1E2E),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Spending by Category',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            
            ...sortedCategories.map((entry) {
              final percentage = total > 0 ? (entry.value / total * 100) : 0.0;
              return _buildCategoryRow(
                entry.key,
                entry.value,
                percentage,
                currencyFormat,
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryRow(
    ExpenseCategory category,
    double amount,
    double percentage,
    NumberFormat currencyFormat,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _getCategoryColor(category).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(
                    category.emoji,
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '${percentage.toStringAsFixed(1)}%',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.5),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                currencyFormat.format(amount),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percentage / 100,
              minHeight: 6,
              backgroundColor: Colors.white.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(_getCategoryColor(category)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTreatSection() {
    final record = _monthlyRecord!;
    final treatSuggestion = record.getTreatSuggestion();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Your Reward',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        
        if (treatSuggestion != null)
          TreatCard(suggestion: treatSuggestion)
        else
          NoTreatCard(loss: record.totalSavings),
      ],
    );
  }

  Color _getCategoryColor(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.food:
        return const Color(0xFFFF6B6B);
      case ExpenseCategory.transport:
        return const Color(0xFF4ECDC4);
      case ExpenseCategory.shopping:
        return const Color(0xFFFFE66D);
      case ExpenseCategory.entertainment:
        return const Color(0xFF95E1D3);
      case ExpenseCategory.bills:
        return const Color(0xFFA8E6CF);
      case ExpenseCategory.health:
        return const Color(0xFFDDA0DD);
      case ExpenseCategory.other:
        return const Color(0xFFB8B8B8);
    }
  }
}