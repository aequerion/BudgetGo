# BudgetGo v1.0.1 - Maintenance Release

**Release Date:** July 8, 2026

---

## 🔧 What's Changed

### CI/CD Improvements
- Updated GitHub Actions workflows to use latest stable Flutter channel
- Fixed Flutter version compatibility issues in CI pipeline
- Workflows now automatically use the latest stable Flutter version

### Code Fixes
- Fixed deprecated `WillPopScope` → migrated to `PopScope` in Settings screen
- Resolved `CardThemeData` and `DialogThemeData` compatibility issues
- Updated theme configuration for Flutter 3.41+ compatibility

### Infrastructure
- Added Flutter CI workflow for automated testing on push/PR
- Added Flutter Release workflow for automated APK builds on tags

---

## 📱 App Changes

**No functional changes** - This is a maintenance release focused on CI/CD and code compatibility.

---

## 📥 Download

| File | Architecture | Recommended For |
|------|--------------|-----------------|
| `BudgetGo-v1.0.1-arm64.apk` | ARM64 | Modern phones (2017+) ✅ |
| `BudgetGo-v1.0.1-arm32.apk` | ARM32 | Older phones |
| `BudgetGo-v1.0.1-x86_64.apk` | x86_64 | Emulators |
| `BudgetGo-v1.0.1.apk` | Universal | All devices |

> **Tip:** Most users should download the **arm64** version.

---

## 🔄 Upgrade Notes

- Direct install over v1.0.0 - no data loss
- All your expense data will be preserved

---

**Full Changelog:** [v1.0.0...v1.0.1](https://github.com/aequerion/BudgetGo/compare/v1.0.0...v1.0.1)