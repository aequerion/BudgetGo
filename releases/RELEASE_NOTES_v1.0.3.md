# BudgetGo v1.0.3 Release Notes

## 📅 Release Date: August 9, 2026

## 🎯 Overview
This release introduces the ability to **modify past expense records** within the current month. Users can now add forgotten expenses, edit existing ones, and delete expenses from any day between the 1st of the month and today.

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

### HistoryScreen
- Full edit/delete/add functionality for current month
- Confirmation dialogs for all modifications
- Real-time data refresh after changes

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

---

## 🐛 Bug Fixes
- None in this release

---

## 📦 Installation

Download the APK for your device:
- **Universal**: `BudgetGo-v1.0.3.apk` (works on all devices)
- **ARM64**: `BudgetGo-v1.0.3-arm64.apk` (most modern phones)
- **ARM32**: `BudgetGo-v1.0.3-arm32.apk` (older devices)
- **x86_64**: `BudgetGo-v1.0.3-x86_64.apk` (emulators/tablets)

---

## 🔄 Upgrade Notes
- No data migration required
- All existing expenses and records are preserved
- New features are immediately available after update