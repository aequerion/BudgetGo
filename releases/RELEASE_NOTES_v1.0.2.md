# BudgetGo v1.0.2 Release Notes

**Release Date:** August 9, 2026

## 🎉 What's New

### Google Auto Password Save (Autofill Support)
Your login credentials can now be saved and auto-filled by Google Password Manager!

- **Auto-fill on Login**: Tap the email field and Google will offer to fill saved credentials
- **Save Password Prompt**: After successful login/signup, Google prompts to save your password
- **Cross-device Sync**: Saved passwords sync across all your devices with your Google account
- **Secure & Convenient**: No more remembering passwords - let Google handle it securely

### Edit & Delete Expenses
Made a mistake? Now you can easily fix it!

- **Tap to Edit**: Simply tap any expense in the list to open the edit screen
- **Swipe to Delete**: Swipe left on any expense to delete it (with confirmation dialog)
- **Smart Budget Recalculation**: When you edit or delete an expense, all affected daily budgets are automatically recalculated
- **Pre-filled Edit Form**: Edit screen shows the original amount, category, and note for easy modification

## 🔧 Technical Improvements

- Added `AutofillGroup` wrapper to login, signup, and forgot password forms
- Implemented autofill hints (`AutofillHints.email`, `AutofillHints.password`, `AutofillHints.newPassword`, `AutofillHints.name`)
- Added `TextInput.finishAutofillContext()` to trigger save prompts after successful authentication
- Added `updateExpense()` method to `BudgetService` for expense editing
- Modified `AddExpenseScreen` to support both add and edit modes
- Enhanced `ExpenseList` widget with `onTap` callback for editing

## 📱 Compatibility

- **Minimum Android Version:** Android 5.0 (API 21)
- **Target Android Version:** Android 16 (API 36)
- **Flutter Version:** 3.x

## 🐛 Bug Fixes

- None in this release

## 📦 Download

Download the APK from the [Releases](https://github.com/your-username/expense-tracker/releases/tag/v1.0.2) page.

## 🔄 Upgrade Instructions

1. Download the new APK
2. Install over the existing app (your data will be preserved)
3. Open the app and enjoy the new features!

---

**Full Changelog:** [v1.1.0...v1.0.2](https://github.com/your-username/expense-tracker/compare/v1.1.0...v1.0.2)