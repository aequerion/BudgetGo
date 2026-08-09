# BudgetGo v1.0.4 Release Notes

## 📅 Release Date: August 9, 2026

## 🎯 Overview
This release focuses on **UX improvements** to make expense management more intuitive and user-friendly. Key enhancements include long press options, improved expense sorting, and smarter handling of past date entries.

---

## ✨ New Features

### 1. Long Press Options for Expenses
- **Long press** on any expense to reveal a beautiful bottom sheet with options
- Quick access to **Update** and **Delete** actions
- Haptic feedback for better tactile response
- Shows expense details (category, amount) in the bottom sheet

### 2. Category Unselection
- **Tap a selected category again** to unselect it
- Makes it easier to change your mind when adding expenses
- Visual feedback when category is selected/unselected

### 3. Expenses Sorted by Time (Latest First)
- All expense lists now show **most recent expenses at the top**
- Applies to both Home screen and History screen
- New expenses appear at the top immediately after adding

### 4. Smart Past Date Entry Handling
- Expenses added for **past dates no longer show the current time**
- Past date entries display without time subtitle (cleaner look)
- Uses noon as default time for past entries (for sorting purposes)
- Clear visual distinction between real-time and past date entries

---

## 🎨 UI/UX Improvements

### Expense List Enhancements
- **Long press bottom sheet** with Update/Delete options
- Cleaner display for past date entries (no time shown)
- Expenses sorted in descending order (latest first)
- Improved visual hierarchy

### Category Picker Updates
- **Toggle selection** - tap again to unselect
- Better feedback when changing categories
- Smoother interaction flow

---

## 🔧 Technical Changes

### Database Schema (v3)
- Added `isPastDateEntry` column to expenses table
- Automatic migration from v2 to v3
- Backward compatible with existing data

### Model Updates
- `Expense` model: Added `isPastDateEntry` field
- `DailyRecord` model: Added `sortedExpenses` getter

### Widget Updates
- `ExpenseList`: Long press bottom sheet, conditional time display
- `CategoryPicker`: Toggle selection support

---

## 📱 How to Use

### Long Press Options
1. **Long press** on any expense in the list
2. A bottom sheet appears with expense details
3. Choose **Update** to edit or **Delete** to remove
4. Alternatively, still use swipe-to-delete

### Unselecting a Category
1. When adding an expense, tap a category to select it
2. **Tap the same category again** to unselect it
3. Select a different category if needed

### Viewing Expenses
- Expenses are automatically sorted with **newest at top**
- Past date entries show category and amount only (no time)
- Today's entries show the actual time they were added

---

## 🐛 Bug Fixes
- Fixed: Past date entries incorrectly showing current time
- Fixed: Expenses not sorted consistently across screens

---

## 📦 Installation

Download the APK for your device:
- **Universal**: `BudgetGo-v1.0.4.apk` (works on all devices)
- **ARM64**: `BudgetGo-v1.0.4-arm64.apk` (most modern phones)
- **ARM32**: `BudgetGo-v1.0.4-arm32.apk` (older devices)
- **x86_64**: `BudgetGo-v1.0.4-x86_64.apk` (emulators/tablets)

---

## 🔄 Upgrade Notes
- Database will automatically migrate to v3
- All existing expenses are preserved
- Existing past date entries will show time (only new entries affected)
- No manual action required

---

## 📋 Files Changed

| File | Changes |
|------|---------|
| `lib/models/expense.dart` | Added `isPastDateEntry` field |
| `lib/models/daily_record.dart` | Added `sortedExpenses` getter |
| `lib/widgets/expense_list.dart` | Long press bottom sheet, hide time for past entries |
| `lib/widgets/category_picker.dart` | Toggle selection support |
| `lib/screens/add_expense_screen.dart` | Handle past date entries |
| `lib/screens/home_screen.dart` | Use sorted expenses |
| `lib/screens/history_screen.dart` | Use sorted expenses |
| `lib/services/database_service.dart` | Schema v3 with migration |