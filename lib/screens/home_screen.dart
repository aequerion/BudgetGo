import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/daily_record.dart';
import '../models/expense.dart';
import '../models/monthly_record.dart';
import '../models/app_user.dart';
import '../services/budget_service.dart';
import '../services/widget_service.dart';
import '../services/auth_service.dart';
import '../services/sync_service.dart';
import '../widgets/budget_card.dart';
import '../widgets/expense_list.dart';
import '../widgets/spending_chart.dart';
import 'add_expense_screen.dart';
import 'history_screen.dart';
import 'summary_screen.dart';
import 'settings_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onLogout;
  
  const HomeScreen({super.key, this.onLogout});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DailyRecord? _todayRecord;
  MonthlyRecord? _monthlyRecord;
  bool _isLoading = true;
  final AuthService _authService = AuthService();
  final SyncService _syncService = SyncService();
  AppUser? _currentUser;

  @override
  void initState() {
    super.initState();
    _syncService.addListener(_onSyncStatusChanged);
    _loadData();
    _loadUserData();
    _initializeSync();
  }

  @override
  void dispose() {
    _syncService.removeListener(_onSyncStatusChanged);
    super.dispose();
  }

  void _onSyncStatusChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _initializeSync() async {
    await _syncService.initialize();
    // If user is logged in, pull data from cloud
    if (_syncService.isLoggedIn) {
      final hasCloudData = await _syncService.hasCloudData();
      if (hasCloudData) {
        await _syncService.pullFromCloud();
        await _loadData();
      }
    }
  }

  Future<void> _loadUserData() async {
    final user = await _authService.getCurrentAppUser();
    if (mounted) {
      setState(() => _currentUser = user);
    }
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
    await _loadUserData();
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

  void _navigateToLogin() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LoginScreen(
          onLoginSuccess: () async {
            Navigator.pop(context);
            await _loadUserData();
            // After login, sync data
            await _handlePostLoginSync();
          },
        ),
      ),
    );
  }

  Future<void> _handlePostLoginSync() async {
    if (!_syncService.isLoggedIn) return;

    // Check if cloud has data
    final hasCloudData = await _syncService.hasCloudData();
    
    if (hasCloudData) {
      // Pull data from cloud (restore previous data)
      final success = await _syncService.pullFromCloud();
      if (success) {
        await _loadData();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Data restored from cloud!'),
              backgroundColor: Color(0xFF4CAF50),
            ),
          );
        }
      }
    } else {
      // No cloud data, push local data to cloud
      final success = await _syncService.pushToCloud();
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Data backed up to cloud!'),
            backgroundColor: Color(0xFF4CAF50),
          ),
        );
      }
    }
  }

  Future<void> _signOut() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _authService.signOut();
      setState(() => _currentUser = null);
      widget.onLogout?.call();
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

  void _editExpense(Expense expense) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => AddExpenseScreen(expenseToEdit: expense),
      ),
    );
    
    if (result == true) {
      await _loadData();
    }
  }

  void _showProfileMenu() {
    final user = FirebaseAuth.instance.currentUser;
    final isLoggedIn = user != null;
    final displayName = _currentUser?.displayName ?? user?.displayName ?? 'Guest';
    final email = _currentUser?.email ?? user?.email ?? '';
    final photoUrl = _currentUser?.photoUrl ?? user?.photoURL;

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            
            // Profile header
            Row(
              children: [
                // Avatar
                CircleAvatar(
                  radius: 32,
                  backgroundColor: const Color(0xFF6C5CE7),
                  backgroundImage: photoUrl != null ? NetworkImage(photoUrl) : null,
                  child: photoUrl == null
                      ? Text(
                          displayName.isNotEmpty ? displayName[0].toUpperCase() : 'G',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 16),
                
                // User info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isLoggedIn ? 'Hi, ${_currentUser?.firstName ?? displayName.split(' ').first}!' : 'Welcome, Guest!',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      if (isLoggedIn && email.isNotEmpty)
                        Text(
                          email,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.6),
                          ),
                        ),
                      if (!isLoggedIn)
                        Text(
                          'Sign in to sync your data',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.6),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            const Divider(color: Colors.white12),
            const SizedBox(height: 8),
            
            // Menu items
            if (isLoggedIn) ...[
              _buildMenuItem(
                icon: Icons.cloud_sync_outlined,
                title: 'Sync Data',
                subtitle: 'Sync expenses to cloud',
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Cloud sync coming soon!')),
                  );
                },
              ),
              _buildMenuItem(
                icon: Icons.logout,
                title: 'Sign Out',
                subtitle: 'Sign out of your account',
                onTap: () {
                  Navigator.pop(context);
                  _signOut();
                },
                isDestructive: true,
              ),
            ] else ...[
              _buildMenuItem(
                icon: Icons.login,
                title: 'Sign In',
                subtitle: 'Sign in to sync your expenses',
                onTap: () {
                  Navigator.pop(context);
                  _navigateToLogin();
                },
              ),
            ],
            
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: (isDestructive ? Colors.red : const Color(0xFF6C5CE7)).withOpacity(0.2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: isDestructive ? Colors.red : const Color(0xFF6C5CE7),
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isDestructive ? Colors.red : Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: Colors.white.withOpacity(0.5),
          fontSize: 12,
        ),
      ),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹');
    final user = FirebaseAuth.instance.currentUser;
    final photoUrl = _currentUser?.photoUrl ?? user?.photoURL;
    final displayName = _currentUser?.displayName ?? user?.displayName ?? 'G';
    final isLoggedIn = user != null;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = Theme.of(context).scaffoldBackgroundColor;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A2E);
    
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        title: Row(
          children: [
            Text(
              'BudgetGo',
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            // Sync status indicator
            _buildSyncStatusIndicator(),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.bar_chart, color: textColor),
            onPressed: _navigateToSummary,
            tooltip: 'Monthly Summary',
          ),
          IconButton(
            icon: Icon(Icons.history, color: textColor),
            onPressed: _navigateToHistory,
            tooltip: 'History',
          ),
          IconButton(
            icon: Icon(Icons.settings, color: textColor),
            onPressed: _navigateToSettings,
            tooltip: 'Settings',
          ),
          const SizedBox(width: 4),
          // Profile Icon
          GestureDetector(
            onTap: _showProfileMenu,
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              child: CircleAvatar(
                radius: 18,
                backgroundColor: const Color(0xFF6C5CE7),
                backgroundImage: photoUrl != null ? NetworkImage(photoUrl) : null,
                child: photoUrl == null
                    ? Text(
                        displayName.isNotEmpty ? displayName[0].toUpperCase() : 'G',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      )
                    : null,
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        color: const Color(0xFF6C5CE7),
        backgroundColor: Theme.of(context).colorScheme.surface,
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
                    // Guest Warning Banner
                    if (!isLoggedIn)
                      _buildGuestWarningBanner(),
                    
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
                        expenses: _todayRecord!.sortedExpenses, // Use sorted expenses (latest first)
                        onDelete: _deleteExpense,
                        onTap: _editExpense,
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

  Widget _buildSyncStatusIndicator() {
    if (!_syncService.isLoggedIn) {
      return const SizedBox.shrink();
    }

    IconData icon;
    Color color;
    String tooltip;

    switch (_syncService.status) {
      case SyncStatus.synced:
        icon = Icons.cloud_done_outlined;
        color = const Color(0xFF4CAF50);
        tooltip = 'Synced';
        break;
      case SyncStatus.syncing:
        icon = Icons.sync;
        color = const Color(0xFF6C5CE7);
        tooltip = 'Syncing...';
        break;
      case SyncStatus.offline:
        icon = Icons.cloud_off_outlined;
        color = Colors.orange;
        tooltip = 'Offline';
        break;
      case SyncStatus.error:
        icon = Icons.error_outline;
        color = const Color(0xFFFF6B6B);
        tooltip = _syncService.lastError ?? 'Sync error';
        break;
    }

    return Tooltip(
      message: tooltip,
      child: _syncService.status == SyncStatus.syncing
          ? SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            )
          : Icon(
              icon,
              size: 18,
              color: color,
            ),
    );
  }

  Widget _buildGuestWarningBanner() {
    return GestureDetector(
      onTap: _navigateToLogin,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFA726).withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFFFFA726).withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFA726).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.warning_amber_rounded,
                color: Color(0xFFFFA726),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Data not backed up',
                    style: TextStyle(
                      color: Color(0xFFFFA726),
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Sign in to sync your expenses to the cloud',
                    style: TextStyle(
                      color: const Color(0xFFFFA726).withValues(alpha: 0.8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: Color(0xFFFFA726),
            ),
          ],
        ),
      ),
    );
  }
}
