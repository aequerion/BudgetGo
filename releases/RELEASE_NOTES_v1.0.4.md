# BudgetGo v1.0.4 Release Notes

## 📅 Release Date: August 10, 2026

## 🎯 Overview
This release introduces **Light/Dark/System theme support**, allowing users to customize the app's appearance according to their preference or follow the system-wide theme setting.

---

## ✨ New Features

### 1. Theme Selection 🎨
Choose from three theme options in Settings:

| Theme | Icon | Description |
|-------|------|-------------|
| **Light** | ☀️ Sun | Bright, clean interface with light backgrounds |
| **Dark** | 🌙 Moon | Dark interface (existing theme) - easier on eyes |
| **System Default** | 💻 Computer | Automatically follows your device's theme setting |

### 2. Appearance Settings Section
- New **"Appearance"** section in Settings screen
- Theme card displays current theme with corresponding icon
- Tap to open theme selector bottom sheet

### 3. Instant Theme Switching
- Theme changes apply immediately without app restart
- Smooth transition between light and dark modes
- All screens adapt to the selected theme

### 4. Persistent Theme Preference
- Your theme choice is saved automatically
- Preference restored when you reopen the app
- Uses SharedPreferences for reliable storage

---

## 🎨 Theme Details

### Light Theme
- **Background**: Clean light gray (#F5F5F7)
- **Cards**: Pure white with subtle shadows
- **Text**: Dark navy (#1A1A2E) for excellent readability
- **Accent**: Purple (#6C5CE7) - consistent with dark theme

### Dark Theme (Existing)
- **Background**: Deep navy (#0D0D1A)
- **Cards**: Dark surface (#1E1E2E)
- **Text**: White with appropriate opacity levels
- **Accent**: Purple (#6C5CE7)

### System Default
- Automatically switches between Light and Dark
- Follows your Android device's system theme setting
- Perfect for users who use scheduled dark mode

---

## 📱 How to Use

### Changing Theme
1. Open the app → Tap **Settings** (gear icon)
2. Scroll to **"Appearance"** section
3. Tap on the **Theme** card
4. Select your preferred theme from the bottom sheet:
   - ☀️ **Light** - For bright environments
   - 🌙 **Dark** - For low-light conditions
   - 💻 **System Default** - Let your device decide

### Theme Selector Features
- Current theme is highlighted with a checkmark
- Icons help identify each option quickly
- Haptic feedback when selecting a theme

---

## 🔧 Technical Changes

### New Files
| File | Description |
|------|-------------|
| `lib/services/theme_service.dart` | Theme management service with light/dark theme definitions |

### Modified Files
| File | Changes |
|------|---------|
| `lib/main.dart` | Added ListenableBuilder for reactive theme changes |
| `lib/screens/settings_screen.dart` | Added Appearance section with theme selector |

### ThemeService Features
- `AppThemeMode` enum: `light`, `dark`, `system`
- Singleton pattern for global access
- `ChangeNotifier` for reactive updates
- Complete `ThemeData` definitions for both themes
- Helper methods: `getDisplayName()`, `getIcon()`

---

## 🐛 Bug Fixes
- None in this release

---

## 📦 Installation

Download the APK for your device:
- **Universal**: `BudgetGo-v1.0.4.apk` (works on all devices)
- **ARM64**: `BudgetGo-v1.0.4-arm64.apk` (most modern phones)
- **ARM32**: `BudgetGo-v1.0.4-arm32.apk` (older devices)
- **x86_64**: `BudgetGo-v1.0.4-x86_64.apk` (emulators/tablets)

---

## 🔄 Upgrade Notes
- No database changes in this version
- Theme defaults to "System Default" for new installations
- Existing users will see "System Default" as initial theme
- All existing features continue to work as expected

---

## 📋 What's Next (v1.0.5+)
- Export expense data to CSV
- Monthly budget goals
- Expense categories customization
- Notification reminders

---

## 🙏 Feedback
If you encounter any issues or have suggestions, please report them on our GitHub repository.