import 'package:home_widget/home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'budget_service.dart';

const String appGroupId = 'com.expense.tracker.widget';
const String widgetName = 'ExpenseTrackerWidget';

class WidgetService {
  static Future<void> initialize() async {
    await HomeWidget.setAppGroupId(appGroupId);
  }

  /// Update the home screen widget with current budget data
  static Future<void> updateWidget() async {
    try {
      final record = await BudgetService.getTodayRecord();
      final dailyBudget = await BudgetService.getDailyBudget();
      
      // Save data for widget
      await HomeWidget.saveWidgetData<double>('remaining', record.remaining);
      await HomeWidget.saveWidgetData<double>('spent', record.totalSpent);
      await HomeWidget.saveWidgetData<double>('budget', record.adjustedBudget);
      await HomeWidget.saveWidgetData<double>('originalBudget', dailyBudget);
      await HomeWidget.saveWidgetData<String>('lastUpdated', DateTime.now().toIso8601String());
      
      // Determine status
      String status;
      if (record.remaining >= dailyBudget * 0.5) {
        status = 'good'; // More than 50% remaining
      } else if (record.remaining >= 0) {
        status = 'warning'; // Less than 50% but still positive
      } else {
        status = 'danger'; // Over budget
      }
      await HomeWidget.saveWidgetData<String>('status', status);
      
      // Update the widget
      await HomeWidget.updateWidget(
        name: widgetName,
        androidName: 'ExpenseTrackerWidget',
        qualifiedAndroidName: 'com.expense.tracker.expense_tracker.ExpenseTrackerWidget',
      );
    } catch (e) {
      print('Error updating widget: $e');
    }
  }

  /// Get cached widget data
  static Future<Map<String, dynamic>> getWidgetData() async {
    final remaining = await HomeWidget.getWidgetData<double>('remaining', defaultValue: 0);
    final spent = await HomeWidget.getWidgetData<double>('spent', defaultValue: 0);
    final budget = await HomeWidget.getWidgetData<double>('budget', defaultValue: 100);
    final status = await HomeWidget.getWidgetData<String>('status', defaultValue: 'good');
    final lastUpdated = await HomeWidget.getWidgetData<String>('lastUpdated', defaultValue: '');
    
    return {
      'remaining': remaining,
      'spent': spent,
      'budget': budget,
      'status': status,
      'lastUpdated': lastUpdated,
    };
  }

  /// Handle widget click action
  static Future<void> handleWidgetClick(Uri? uri) async {
    if (uri != null) {
      final action = uri.host;
      switch (action) {
        case 'add_expense':
          // This will be handled by the app to open add expense screen
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool('open_add_expense', true);
          break;
        case 'refresh':
          await updateWidget();
          break;
      }
    }
  }

  /// Register widget callback for background updates
  static Future<void> registerBackgroundCallback() async {
    await HomeWidget.registerInteractivityCallback(backgroundCallback);
  }
}

/// Background callback for widget interactions
@pragma('vm:entry-point')
Future<void> backgroundCallback(Uri? uri) async {
  if (uri != null) {
    if (uri.host == 'refresh') {
      await WidgetService.updateWidget();
    }
  }
}