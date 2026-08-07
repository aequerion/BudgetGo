import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/monthly_record.dart';
import '../models/daily_record.dart';
import '../services/budget_service.dart';
import '../widgets/expense_list.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<MonthlyRecord> _monthlyRecords = [];
  MonthlyRecord? _selectedMonth;
  DailyRecord? _selectedDay;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    try {
      final records = await BudgetService.getAllMonthlyRecords();
      final currentMonth = await BudgetService.getCurrentMonthRecord();
      
      // Add current month if not in list
      if (!records.any((r) => r.monthKey == currentMonth.monthKey)) {
        records.insert(0, currentMonth);
      }
      
      setState(() {
        _monthlyRecords = records;
        _selectedMonth = records.isNotEmpty ? records.first : null;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading history: $e'),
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'History',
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
          : _monthlyRecords.isEmpty
              ? _buildEmptyState()
              : Column(
                  children: [
                    // Month Selector
                    _buildMonthSelector(),
                    
                    // Content
                    Expanded(
                      child: _selectedDay != null
                          ? _buildDayDetail(currencyFormat)
                          : _buildMonthDetail(currencyFormat),
                    ),
                  ],
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history,
            size: 64,
            color: Colors.white.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'No history yet',
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start tracking your expenses to see history',
            style: TextStyle(
              color: Colors.white.withOpacity(0.3),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthSelector() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _monthlyRecords.length,
        itemBuilder: (context, index) {
          final record = _monthlyRecords[index];
          final isSelected = _selectedMonth?.monthKey == record.monthKey;
          
          return GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              setState(() {
                _selectedMonth = record;
                _selectedDay = null;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected 
                    ? const Color(0xFF6C5CE7)
                    : const Color(0xFF1E1E2E),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected 
                      ? const Color(0xFF6C5CE7)
                      : Colors.white.withOpacity(0.1),
                ),
              ),
              child: Text(
                '${record.monthName} ${record.year}',
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.white.withOpacity(0.7),
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMonthDetail(NumberFormat currencyFormat) {
    if (_selectedMonth == null) return const SizedBox.shrink();

    final record = _selectedMonth!;
    final isProfit = record.totalSavings >= 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Summary Card
          Card(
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
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${record.monthName} ${record.year}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: isProfit 
                              ? const Color(0xFF4CAF50).withOpacity(0.2)
                              : const Color(0xFFFF6B6B).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          isProfit ? 'Profit' : 'Loss',
                          style: TextStyle(
                            color: isProfit 
                                ? const Color(0xFF4CAF50)
                                : const Color(0xFFFF6B6B),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  Row(
                    children: [
                      Expanded(
                        child: _buildSummaryItem(
                          'Total Budget',
                          currencyFormat.format(record.totalBudget),
                          const Color(0xFF6C5CE7),
                        ),
                      ),
                      Expanded(
                        child: _buildSummaryItem(
                          'Total Spent',
                          currencyFormat.format(record.totalSpent),
                          const Color(0xFFFF6B6B),
                        ),
                      ),
                      Expanded(
                        child: _buildSummaryItem(
                          isProfit ? 'Saved' : 'Over',
                          currencyFormat.format(record.totalSavings.abs()),
                          isProfit ? const Color(0xFF4CAF50) : const Color(0xFFFF6B6B),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Daily Records
          const Text(
            'Daily Breakdown',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          
          if (record.dailyRecords.isEmpty)
            Container(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Text(
                  'No expenses recorded this month',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                  ),
                ),
              ),
            )
          else
            ...record.dailyRecords.reversed.map((daily) => _buildDailyCard(daily, currencyFormat)),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, Color color) {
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
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildDailyCard(DailyRecord daily, NumberFormat currencyFormat) {
    final dateFormat = DateFormat('EEE, MMM d');
    final isOverBudget = daily.totalSpent > daily.adjustedBudget;
    
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        setState(() {
          _selectedDay = daily;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E2E),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.white.withOpacity(0.1),
          ),
        ),
        child: Row(
          children: [
            // Date
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: isOverBudget 
                    ? const Color(0xFFFF6B6B).withOpacity(0.2)
                    : const Color(0xFF6C5CE7).withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  '${daily.date.day}',
                  style: TextStyle(
                    color: isOverBudget 
                        ? const Color(0xFFFF6B6B)
                        : const Color(0xFF6C5CE7),
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            
            const SizedBox(width: 16),
            
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dateFormat.format(daily.date),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${daily.expenses.length} expense${daily.expenses.length != 1 ? 's' : ''}',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.5),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            
            // Amount
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  currencyFormat.format(daily.totalSpent),
                  style: TextStyle(
                    color: isOverBudget 
                        ? const Color(0xFFFF6B6B)
                        : Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'of ${currencyFormat.format(daily.adjustedBudget)}',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            
            const SizedBox(width: 8),
            
            Icon(
              Icons.chevron_right,
              color: Colors.white.withOpacity(0.3),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayDetail(NumberFormat currencyFormat) {
    if (_selectedDay == null) return const SizedBox.shrink();

    final daily = _selectedDay!;
    final dateFormat = DateFormat('EEEE, MMMM d, yyyy');
    final isOverBudget = daily.totalSpent > daily.adjustedBudget;

    return Column(
      children: [
        // Back button
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  setState(() {
                    _selectedDay = null;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E2E),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Back to ${_selectedMonth?.monthName}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Day Summary Card
                Card(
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
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dateFormat.format(daily.date),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        
                        const SizedBox(height: 20),
                        
                        Row(
                          children: [
                            Expanded(
                              child: _buildSummaryItem(
                                'Budget',
                                currencyFormat.format(daily.adjustedBudget),
                                const Color(0xFF6C5CE7),
                              ),
                            ),
                            Expanded(
                              child: _buildSummaryItem(
                                'Spent',
                                currencyFormat.format(daily.totalSpent),
                                const Color(0xFFFF6B6B),
                              ),
                            ),
                            Expanded(
                              child: _buildSummaryItem(
                                isOverBudget ? 'Over' : 'Remaining',
                                currencyFormat.format(daily.remaining.abs()),
                                isOverBudget 
                                    ? const Color(0xFFFF6B6B)
                                    : const Color(0xFF4CAF50),
                              ),
                            ),
                          ],
                        ),
                        
                        if (daily.carryOver != 0) ...[
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  daily.carryOver > 0 
                                      ? Icons.trending_up 
                                      : Icons.trending_down,
                                  color: daily.carryOver > 0 
                                      ? const Color(0xFF4CAF50)
                                      : const Color(0xFFFF6B6B),
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  daily.carryOver > 0
                                      ? 'Carried over: +${currencyFormat.format(daily.carryOver)}'
                                      : 'Deficit: ${currencyFormat.format(daily.carryOver)}',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.7),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Expenses
                Text(
                  'Expenses (${daily.expenses.length})',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                
                ExpenseList(
                  expenses: daily.expenses,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}