import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/daily_record.dart';
import '../models/expense.dart';
import '../models/monthly_record.dart';
import '../services/budget_service.dart';
import '../services/widget_service.dart';
import '../widgets/budget_card.dart';
import '../widgets/expense_list.dart';
import '../widgets/spending_chart.dart';
import 'add_expense_screen.dart';
import 'history_screen.dart';
import 'summary_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DailyRecord? _todayRecord;
  MonthlyRecord? _monthlyRecord;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    try {
      final todayRecord = await BudgetService.getTodayRecord();
      final monthlyRecord = await BudgetService.getCurrentMonthRecord();
      
      setState(() {
        _todayRecord = todayRecord;
        _monthlyRecord = monthlyRecord;
        _isLoading = false;
      });
      
      // Update widget
      await WidgetService.updateWidget();
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _onRefresh() async {
    HapticFeedback.mediumImpact();
    await _loadData();
  }

  void _navigateToAddExpense() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddExpenseScreen(),
      ),
    );
    
    if (result == true) {
      await _loadData();
    }
  }

  void _navigateToHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const HistoryScreen(),
      ),
    );
  }

  void _navigateToSummary() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SummaryScreen(),
      ),
    );
  }

  void _navigateToSettings() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => const SettingsScreen(),
      ),
    );
    
    if (result == true) {
      await _loadData();
    }
  }

  Future<void> _deleteExpense(Expense expense) async {
    try {
      await BudgetService.deleteExpense(expense.id);
      await _loadData();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Expense deleted'),
            backgroundColor: Color(0xFF4CAF50),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting expense: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹');
    
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D1A),
        elevation: 0,
        title: const Text(
          'Expense Tracker',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart, color: Colors.white),
            onPressed: _navigateToSummary,
            tooltip: 'Monthly Summary',
          ),
          IconButton(
            icon: const Icon(Icons.history, color: Colors.white),
            onPressed: _navigateToHistory,
            tooltip: 'History',
          ),
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white),
            onPressed: _navigateToSettings,
            tooltip: 'Settings',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        color: const Color(0xFF6C5CE7),
        backgroundColor: const Color(0xFF1E1E2E),
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  color: Color(0xFF6C5CE7),
                ),
              )
            : SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Budget Card
                    if (_todayRecord != null)
                      BudgetCard(
                        record: _todayRecord!,
                        onAddExpense: _navigateToAddExpense,
                      ),
                    
                    const SizedBox(height: 24),
                    
                    // Month Progress Card
                    if (_monthlyRecord != null)
                      _buildMonthProgressCard(currencyFormat),
                    
                    const SizedBox(height: 24),
                    
                    // Today's Expenses
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Today\'s Expenses',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (_todayRecord != null && _todayRecord!.expenses.isNotEmpty)
                          Text(
                            '${_todayRecord!.expenses.length} items',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.5),
                              fontSize: 14,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    
                    if (_todayRecord != null)
                      ExpenseList(
                        expenses: _todayRecord!.expenses,
                        onDelete: _deleteExpense,
                      ),
                    
                    const SizedBox(height: 80), // Space for FAB
                  ],
                ),
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToAddExpense,
        backgroundColor: const Color(0xFF6C5CE7),
        icon: const Icon(Icons.add),
        label: const Text('Add Expense'),
      ),
    );
  }

  Widget _buildMonthProgressCard(NumberFormat currencyFormat) {
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final daysPassed = now.day;
    final progress = daysPassed / daysInMonth;
    
    final totalBudget = _monthlyRecord!.totalBudget;
    final totalSpent = _monthlyRecord!.totalSpent;
    final savings = _monthlyRecord!.totalSavings;
    final isProfit = savings >= 0;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1E1E2E),
              Color(0xFF2D2D44),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${_monthlyRecord!.monthName} Progress',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isProfit 
                          ? const Color(0xFF4CAF50).withOpacity(0.2)
                          : const Color(0xFFFF6B6B).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      isProfit ? 'On Track' : 'Over Budget',
                      style: TextStyle(
                        color: isProfit 
                            ? const Color(0xFF4CAF50)
                            : const Color(0xFFFF6B6B),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: Colors.white.withOpacity(0.1),
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF6C5CE7)),
                ),
              ),
              
              const SizedBox(height: 8),
              
              Text(
                'Day $daysPassed of $daysInMonth',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 12,
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Stats row
              Row(
                children: [
                  Expanded(
                    child: _buildStatItem(
                      'Budget',
                      currencyFormat.format(totalBudget),
                      const Color(0xFF6C5CE7),
                    ),
                  ),
                  Expanded(
                    child: _buildStatItem(
                      'Spent',
                      currencyFormat.format(totalSpent),
                      const Color(0xFFFF6B6B),
                    ),
                  ),
                  Expanded(
                    child: _buildStatItem(
                      isProfit ? 'Saved' : 'Over',
                      currencyFormat.format(savings.abs()),
                      isProfit ? const Color(0xFF4CAF50) : const Color(0xFFFF6B6B),
                    ),
                  ),
                ],
              ),
              
              // Mini chart
              if (_monthlyRecord!.dailyRecords.isNotEmpty) ...[
                const SizedBox(height: 16),
                MiniSpendingChart(
                  dailySpending: _monthlyRecord!.dailySpendingData,
                  dailyBudget: _monthlyRecord!.dailyBudget,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.5),
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}