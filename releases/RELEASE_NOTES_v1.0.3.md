# BudgetGo v1.0.3 Release Notes

## 📅 Release Date: August 9, 2026

## 🎯 Overview
This release introduces the ability to **modify past expense records** within the current month, along with significant **UX improvements** for better expense management. Users can now add forgotten expenses, edit existing ones, delete expenses from any day, and enjoy a more intuitive interface.

---

## ✨ New Features

### 1. Add Forgotten Expenses to Past Dates
- Navigate to **History** → Select a day → Tap **"+ Add Expense"**
- Add expenses you forgot to record on previous days
- Budget automatically recalculates for all affected days

### 2. Edit Past Expenses
- Tap any expense in the History day view to edit it
- Modify amount, category, or note
- Changes propagate through the budget chain

### 3. Delete Past Expenses
- Swipe left on any expense to delete (or tap and use delete option)
- Confirmation dialog shows impact on future budgets
- Budget recalculates automatically after deletion

### 4. Smart Budget Recalculation
- When modifying past records, all subsequent days' budgets are automatically recalculated
- Carry-over amounts update correctly through the chain
- Today's budget reflects all historical changes

### 5. Confirmation Dialogs
- Warning dialogs appear when modifying past records
- Shows which dates will be affected by the change
- Prevents accidental modifications

### 6. Long Press Options for Expenses ✨ NEW
- **Long press** on any expense to reveal a beautiful bottom sheet with options
- Quick access to **Update** and **Delete** actions
- Haptic feedback for better tactile response
- Shows expense details (category, amount) in the bottom sheet

### 7. Category Unselection ✨ NEW
- **Tap a selected category again** to unselect it
- Makes it easier to change your mind when adding expenses
- Visual feedback when category is selected/unselected

### 8. Expenses Sorted by Time ✨ NEW
- All expense lists now show **most recent expenses at the top**
- Applies to both Home screen and History screen
- New expenses appear at the top immediately after adding

### 9. Smart Past Date Entry Handling ✨ NEW
- Expenses added for **past dates no longer show the current time**
- Past date entries display without time subtitle (cleaner look)
- Uses noon as default time for past entries (for sorting purposes)
- Clear visual distinction between real-time and past date entries

---

## 🎨 UI/UX Improvements

### History Screen Enhancements
- **"Editable" badge** on days within the current month
- **"+ Add Expense" button** in day detail view
- **Tap-to-edit** functionality on expense list
- **Swipe-to-delete** with confirmation
- Clear indication of which records can be modified

### Add Expense Screen Updates
- Shows **target date** when adding to past dates
- Displays **budget for that specific day** (not today's)
- Orange date indicator for past date entries
- Warning about budget recalculation

### Expense List Enhancements ✨ NEW
- **Long press bottom sheet** with Update/Delete options
- Cleaner display for past date entries (no time shown)
- Expenses sorted in descending order (latest first)
- Improved visual hierarchy

### Category Picker Updates ✨ NEW
- **Toggle selection** - tap again to unselect
- Better feedback when changing categories
- Smoother interaction flow

---

## 📋 Constraints

| Constraint | Value |
|------------|-------|
| Editable Date Range | 1st of current month → Today |
| Past Month Records | Read-only (cannot be modified) |
| Budget Recalculation | Automatic for all affected days |

---

## 🔧 Technical Changes

### BudgetService
- Added `getRecordForDate(date)` - Get budget info for any date
- Added `addExpenseForDate(expense, date)` - Add expense to specific date
- Added `isDateEditable(date)` - Check if date can be modified
- Added `getEditableDateRange()` - Get valid date range for editing

### AddExpenseScreen
- New `targetDate` parameter for past date entries
- Dynamic budget loading based on target date
- Past date confirmation dialog
- Handle `isPastDateEntry` flag for past dates

### HistoryScreen
- Full edit/delete/add functionality for current month
- Confirmation dialogs for all modifications
- Real-time data refresh after changes
- Uses sorted expenses

### Database Schema (v3) ✨ NEW
- Added `isPastDateEntry` column to expenses table
- Automatic migration from v2 to v3
- Backward compatible with existing data

### Model Updates ✨ NEW
- `Expense` model: Added `isPastDateEntry` field
- `DailyRecord` model: Added `sortedExpenses` getter

### Widget Updates ✨ NEW
- `ExpenseList`: Long press bottom sheet, conditional time display
- `CategoryPicker`: Toggle selection support

---

## 📱 How to Use

### Adding a Forgotten Expense
1. Open the app → Tap **History** (clock icon)
2. Select the current month
3. Tap on the day you want to add an expense to
4. Tap **"+ Add Expense"** button
5. Enter the expense details
6. Confirm the budget recalculation warning
7. Save the expense

### Editing a Past Expense
1. Open **History** → Select the day
2. Tap on the expense you want to edit
3. Modify the details
4. Confirm the changes

### Deleting a Past Expense
1. Open **History** → Select the day
2. Swipe left on the expense (or tap to open)
3. Confirm deletion in the dialog

### Using Long Press Options ✨ NEW
1. **Long press** on any expense in the list
2. A bottom sheet appears with expense details
3. Choose **Update** to edit or **Delete** to remove
4. Alternatively, still use swipe-to-delete

### Unselecting a Category ✨ NEW
1. When adding an expense, tap a category to select it
2. **Tap the same category again** to unselect it
3. Select a different category if needed

---

## 🐛 Bug Fixes
- Fixed: Past date entries incorrectly showing current time
- Fixed: Expenses not sorted consistently across screens

---

## 📦 Installation

Download the APK for your device:
- **Universal**: `BudgetGo-v1.0.3.apk` (works on all devices)
- **ARM64**: `BudgetGo-v1.0.3-arm64.apk` (most modern phones)
- **ARM32**: `BudgetGo-v1.0.3-arm32.apk` (older devices)
- **x86_64**: `BudgetGo-v1.0.3-x86_64.apk` (emulators/tablets)

---

## 🔄 Upgrade Notes
- Database will automatically migrate to v3
- All existing expenses and records are preserved
- Existing past date entries will show time (only new entries affected)
- New features are immediately available after update

---

## 📋 Files Changed

| File | Changes |
|------|---------|
| `lib/models/expense.dart` | Added `isPastDateEntry` field |
| `lib/models/daily_record.dart` | Added `sortedExpenses` getter |
| `lib/widgets/expense_list.dart` | Long press bottom sheet, hide time for past entries |
| `lib/widgets/category_picker.dart` | Toggle selection support |
| `lib/screens/add_expense_screen.dart` | Handle past date entries, targetDate parameter |
| `lib/screens/home_screen.dart` | Use sorted expenses |
| `lib/screens/history_screen.dart` | Use sorted expenses, edit/delete/add functionality |
| `lib/services/database_service.dart` | Schema v3 with migration |
| `lib/services/budget_service.dart` | Past date expense management |