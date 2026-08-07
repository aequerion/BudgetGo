# BudgetGo v1.0.0 - Initial Release

**Release Date:** July 8, 2026

---

## 🎉 What's New

### Core Features
- **Daily Budget Management** - Set your daily spending limit (default ₹100)
- **Rolling Budget System** - Overspend today? It's deducted from tomorrow's budget. Underspend? It carries over!
- **Mid-Month Start Support** - Start tracking anytime; budget calculates from your start date, not the full month

### Expense Tracking
- Quick expense entry with amount and optional notes
- 7 categories: 🍔 Food, 🚗 Transport, 🛍️ Shopping, 🎬 Entertainment, 📄 Bills, 💊 Health, 📦 Other
- Swipe to delete expenses
- Quick amount buttons (₹10, ₹20, ₹50, ₹100, ₹200, ₹500)

### Monthly Summary
- Beautiful bar chart showing daily spending patterns
- Category-wise breakdown with percentages
- Total profit/loss calculation
- Browse historical months

### 🎁 Treat Suggestions
Based on your savings percentage, get personalized treat recommendations:
| Savings | Treat Level | Budget |
|---------|-------------|--------|
| 40%+ | Big treat 🏆 | ₹300-500 |
| 20-40% | Medium treat 🌟 | ₹100-300 |
| 10-20% | Small treat ☕ | ₹50-100 |
| <10% | Tiny treat 🍵 | ₹20-50 |

*Treat budget = 20% of your total savings (never consumes all savings)*

### Android Home Widget
- See remaining budget at a glance
- Quick "Add Expense" button
- Color-coded status indicator:
  - 🟢 Green: On track (>50% remaining)
  - 🟡 Yellow: Caution (20-50% remaining)
  - 🔴 Red: Over budget or <20% remaining

### Settings
- Configurable daily budget with quick presets (₹50, ₹100, ₹150, ₹200, ₹300, ₹500)
- Clear all data option
- App version info

---

## 📱 Requirements
- Android 5.0 (API 21) or higher
- ~19 MB storage space

## 🔒 Privacy
- ✅ All data stored locally on your device (SQLite)
- ✅ No internet connection required
- ✅ No data collection or tracking
- ✅ No ads

---

## 📥 Installation

### Download Options:
| File | Size | For |
|------|------|-----|
| `BudgetGo-v1.0.0-arm64.apk` | 18.1 MB | Modern phones (2017+) - **Recommended** |
| `BudgetGo-v1.0.0-arm32.apk` | 15.5 MB | Older phones |
| `BudgetGo-v1.0.0.apk` | 50.6 MB | Universal (all devices) |

### Steps:
1. Download the appropriate APK for your device
2. Enable "Install from unknown sources" if prompted
3. Install and start tracking your expenses!

> **Tip:** Most modern Android phones use arm64. If unsure, download the universal APK.

---

## 🐛 Known Issues
- None reported yet

## 📝 Feedback
Report issues at: https://github.com/aequerion/BudgetGo/issues

---

**Built with ❤️ using Flutter**