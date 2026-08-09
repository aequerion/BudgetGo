import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/expense.dart';
import '../services/budget_service.dart';
import '../widgets/category_picker.dart';

class AddExpenseScreen extends StatefulWidget {
  final Expense? expenseToEdit;
  final DateTime? targetDate; // For adding expenses to past dates
  
  const AddExpenseScreen({
    super.key, 
    this.expenseToEdit,
    this.targetDate,
  });

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  ExpenseCategory? _selectedCategory;
  bool _isLoading = false;
  double _remainingBudget = 0;
  double _originalBudget = 0;
  late DateTime _effectiveDate;
  
  bool get _isEditing => widget.expenseToEdit != null;
  bool get _isPastDate {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final effectiveDate = DateTime(_effectiveDate.year, _effectiveDate.month, _effectiveDate.day);
    return effectiveDate.isBefore(today);
  }

  @override
  void initState() {
    super.initState();
    
    // Determine the effective date
    if (_isEditing) {
      _effectiveDate = widget.expenseToEdit!.dateTime;
    } else if (widget.targetDate != null) {
      _effectiveDate = widget.targetDate!;
    } else {
      _effectiveDate = DateTime.now();
    }
    
    _loadBudgetForDate();
    
    // Pre-fill fields if editing
    if (_isEditing) {
      _amountController.text = widget.expenseToEdit!.amount.toString();
      _noteController.text = widget.expenseToEdit!.note ?? '';
      _selectedCategory = widget.expenseToEdit!.category;
    }
  }

  Future<void> _loadBudgetForDate() async {
    final record = await BudgetService.getRecordForDate(_effectiveDate);
    setState(() {
      _originalBudget = record.adjustedBudget;
      _remainingBudget = record.remaining;
      // If editing, add back the original amount to show correct remaining
      if (_isEditing) {
        _remainingBudget += widget.expenseToEdit!.amount;
      }
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _saveExpense() async {
    final amountText = _amountController.text.trim();
    
    if (amountText.isEmpty) {
      _showError('Please enter an amount');
      return;
    }
    
    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      _showError('Please enter a valid amount');
      return;
    }
    
    if (_selectedCategory == null) {
      _showError('Please select a category');
      return;
    }
    
    // Show confirmation dialog for past date modifications
    if (_isPastDate) {
      final confirmed = await _showPastDateConfirmation();
      if (!confirmed) return;
    }
    
    setState(() => _isLoading = true);
    
    try {
      if (_isEditing) {
        // Update existing expense
        final updatedExpense = Expense(
          id: widget.expenseToEdit!.id,
          amount: amount,
          category: _selectedCategory!,
          dateTime: widget.expenseToEdit!.dateTime,
          note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
        );
        
        await BudgetService.updateExpense(updatedExpense);
        
        if (mounted) {
          HapticFeedback.mediumImpact();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Expense updated'),
              backgroundColor: Color(0xFF4CAF50),
            ),
          );
          Navigator.pop(context, true);
        }
      } else {
        // Create new expense
        // For past date entries, use noon of that day and mark as past date entry
        final isPastEntry = widget.targetDate != null;
        final expenseDateTime = isPastEntry
            ? DateTime(widget.targetDate!.year, widget.targetDate!.month, widget.targetDate!.day, 12, 0, 0)
            : DateTime.now();
        
        final expense = Expense(
          amount: amount,
          category: _selectedCategory!,
          dateTime: expenseDateTime,
          note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
          isPastDateEntry: isPastEntry,
        );
        
        // Use addExpenseForDate if target date is specified, otherwise use regular addExpense
        if (widget.targetDate != null) {
          await BudgetService.addExpenseForDate(expense, widget.targetDate!);
        } else {
          await BudgetService.addExpense(expense);
        }
        
        if (mounted) {
          HapticFeedback.mediumImpact();
          Navigator.pop(context, true);
        }
      }
    } catch (e) {
      _showError('Error saving expense: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<bool> _showPastDateConfirmation() async {
    final dateFormat = DateFormat('MMM d');
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFF9800).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.warning_amber_rounded,
                color: Color(0xFFFF9800),
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'Modify Past Record?',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isEditing 
                  ? 'Changing this expense will recalculate budgets for all days from ${dateFormat.format(_effectiveDate)} to today.'
                  : 'Adding this expense will recalculate budgets for all days from ${dateFormat.format(_effectiveDate)} to today.',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'This may affect your current day\'s budget.',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 13,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C5CE7),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Continue',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _onAmountChanged(String value) {
    setState(() {});
  }

  String _getScreenTitle() {
    final dateFormat = DateFormat('MMM d');
    if (_isEditing) {
      if (_isPastDate) {
        return 'Edit Expense (${dateFormat.format(_effectiveDate)})';
      }
      return 'Edit Expense';
    } else if (widget.targetDate != null) {
      return 'Add Expense for ${dateFormat.format(_effectiveDate)}';
    }
    return 'Add Expense';
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹');
    final enteredAmount = double.tryParse(_amountController.text) ?? 0;
    final newRemaining = _remainingBudget - enteredAmount;
    final willExceedBudget = newRemaining < 0;
    final dateFormat = DateFormat('EEEE, MMMM d, yyyy');

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D1A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _getScreenTitle(),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _saveExpense,
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF6C5CE7),
                    ),
                  )
                : Text(
                    _isEditing ? 'Update' : 'Save',
                    style: const TextStyle(
                      color: Color(0xFF6C5CE7),
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date indicator for past dates
            if (_isPastDate || widget.targetDate != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF9800).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFFF9800).withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_today,
                      color: Color(0xFFFF9800),
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            dateFormat.format(_effectiveDate),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _isPastDate ? 'Past date - budgets will be recalculated' : 'Adding expense for this date',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.6),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
            
            // Amount Input
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E2E),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: willExceedBudget && enteredAmount > 0
                      ? const Color(0xFFFF6B6B).withValues(alpha: 0.5)
                      : Colors.white.withValues(alpha: 0.1),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    _isEditing ? 'Edit Amount' : 'Enter Amount',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '₹',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _amountController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                          decoration: InputDecoration(
                            hintText: '0',
                            hintStyle: TextStyle(
                              color: Colors.white.withValues(alpha: 0.3),
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                            ),
                            border: InputBorder.none,
                          ),
                          onChanged: _onAmountChanged,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Budget info
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: willExceedBudget && enteredAmount > 0
                          ? const Color(0xFFFF6B6B).withValues(alpha: 0.1)
                          : Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _isPastDate ? 'Budget for that day:' : 'Today\'s budget:',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.6),
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              currencyFormat.format(_originalBudget),
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Remaining after:',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.6),
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              currencyFormat.format(newRemaining),
                              style: TextStyle(
                                color: willExceedBudget && enteredAmount > 0
                                    ? const Color(0xFFFF6B6B)
                                    : const Color(0xFF4CAF50),
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  
                  if (willExceedBudget && enteredAmount > 0) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: Color(0xFFFF6B6B),
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _isPastDate 
                                ? 'This will exceed the budget for that day'
                                : 'This will exceed your daily budget',
                            style: TextStyle(
                              color: const Color(0xFFFF6B6B).withValues(alpha: 0.8),
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Category Selection
            Text(
              'Category',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            
            CategoryPicker(
              selectedCategory: _selectedCategory,
              onCategorySelected: (category) {
                setState(() {
                  _selectedCategory = category; // Can be null if unselected
                });
              },
            ),
            
            const SizedBox(height: 24),
            
            // Note (Optional)
            Text(
              'Note (Optional)',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            
            TextField(
              controller: _noteController,
              style: const TextStyle(color: Colors.white),
              maxLines: 2,
              decoration: InputDecoration(
                hintText: 'Add a note...',
                hintStyle: TextStyle(
                  color: Colors.white.withValues(alpha: 0.3),
                ),
                filled: true,
                fillColor: const Color(0xFF1E1E2E),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFF6C5CE7),
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Quick amounts (only show when adding new expense, not editing)
            if (!_isEditing) ...[
              Text(
                'Quick Add',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [10, 20, 50, 100, 200, 500].map((amount) {
                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      _amountController.text = amount.toString();
                      _onAmountChanged(amount.toString());
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E2E),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.1),
                        ),
                      ),
                      child: Text(
                        '₹$amount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              
              const SizedBox(height: 40),
            ],
            
            // Save Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveExpense,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C5CE7),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  disabledBackgroundColor: const Color(0xFF6C5CE7).withValues(alpha: 0.5),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        _isEditing ? 'Update Expense' : 'Add Expense',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
            
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}