# Expense Tracker

A Flutter-based Android expense tracking application with a rolling budget system to help you manage your daily expenses and avoid overspending.

## Features

### 📊 Daily Budget Management
- Set a configurable daily budget (default: ₹100)
- Rolling budget system: If you overspend today, it's deducted from tomorrow's budget
- If you underspend, the surplus carries over to the next day
- Visual indicators show your budget status (On Track, Caution, Over Budget)

### 💰 Expense Tracking
- Quick expense entry with amount and category
- 7 expense categories: Food, Transport, Shopping, Entertainment, Bills, Health, Other
- View today's expenses with easy swipe-to-delete
- Quick amount buttons for fast entry

### 📅 Calendar Month Tracking
- Follows the actual calendar month (28-31 days)
- Auto-resets at the start of each month
- Historical data preserved forever

### 📈 Monthly Summary
- Beautiful bar chart showing daily spending
- Total profit/loss calculation
- Category breakdown with percentages
- Spending trends visualization

### 🎁 Treat Suggestions
Based on your savings percentage:
- **40%+ savings**: Big treat (₹300-500) - Fancy dinner, gadget, spa day
- **20-40% savings**: Medium treat (₹100-300) - Movie night, nice meal
- **10-20% savings**: Small treat (₹50-100) - Coffee, dessert
- **<10% savings**: Tiny treat (₹20-50) - Cup of chai

*Treat budget = 20% of total savings (never consumes all savings)*

### 📱 Home Screen Widget
- Shows today's remaining budget at a glance
- Quick add expense button
- Color-coded status (green/yellow/red)

### ⚙️ Settings
- Editable daily budget anytime
- Quick preset buttons (₹50, ₹100, ₹150, ₹200, ₹300, ₹500)
- Clear all data option

## Tech Stack

- **Framework**: Flutter
- **Language**: Dart
- **Local Storage**: SQLite (sqflite)
- **Preferences**: SharedPreferences
- **Charts**: fl_chart
- **Widget**: home_widget package

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/
│   ├── expense.dart          # Expense model with categories
│   ├── daily_record.dart     # Daily budget record
│   └── monthly_record.dart   # Monthly summary with treat logic
├── screens/
│   ├── home_screen.dart      # Main dashboard
│   ├── add_expense_screen.dart
│   ├── history_screen.dart   # View past records
│   ├── summary_screen.dart   # Monthly charts & treats
│   └── settings_screen.dart
├── services/
│   ├── database_service.dart # SQLite operations
│   ├── budget_service.dart   # Budget calculations
│   └── widget_service.dart   # Home widget updates
└── widgets/
    ├── budget_card.dart      # Today's budget display
    ├── expense_list.dart     # Expense items list
    ├── category_picker.dart  # Category selection grid
    ├── spending_chart.dart   # Bar chart component
    └── treat_card.dart       # Treat suggestion card
```

## Getting Started

### Prerequisites
- Flutter SDK (>=3.0.0)
- Android Studio / VS Code
- Android device or emulator

### Installation

1. Clone the repository or navigate to the project:
```bash
cd expense_tracker
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

### Building APK

```bash
flutter build apk --release
```

The APK will be available at `build/app/outputs/flutter-apk/app-release.apk`

## How the Rolling Budget Works

1. **Day 1**: Budget = ₹100, Spent = ₹80 → Remaining = ₹20 (surplus)
2. **Day 2**: Budget = ₹100 + ₹20 = ₹120, Spent = ₹150 → Over by ₹30 (deficit)
3. **Day 3**: Budget = ₹100 - ₹30 = ₹70
4. And so on...

At the end of the month, the app calculates your total savings/loss and suggests an appropriate treat!

## Currency

Currently supports Indian Rupees (₹) only.

## License

This project is for personal use.