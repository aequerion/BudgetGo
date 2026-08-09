# BudgetGo v1.1.0 Release Notes

**Release Date:** August 8, 2026  
**Version Code:** 3  
**Version Name:** 1.1.0

---

## 🔐 New Feature: User Authentication

This release introduces Firebase Authentication, allowing users to create accounts and sign in to sync their expense data across devices.

### ✨ What's New

#### Authentication System
- **Email/Password Sign Up** - Create an account with your email and a secure password
  - Password requirements: minimum 8 characters with both letters and numbers
  - Full name capture for personalized greetings
  
- **Email/Password Sign In** - Sign in to your existing account
  
- **Google Sign-In** - Quick one-tap sign in with your Google account
  
- **Forgot Password** - Reset your password via email link
  
- **Guest Mode** - Continue using the app without signing in (data stored locally)

#### Profile Menu
- **Profile Icon** - New profile avatar in the app bar showing your initial or Google profile picture
- **Profile Bottom Sheet** - Tap the profile icon to see:
  - Personalized greeting ("Hi, [Name]!")
  - Email address (when signed in)
  - Sign In option (for guests)
  - Sync Data option (coming soon)
  - Sign Out option

#### App Branding
- App renamed from "Expense Tracker" to **BudgetGo**
- Updated app title throughout the interface

---

## 🛠️ Technical Details

### Firebase Integration
- Firebase Core for initialization
- Firebase Authentication for user management
- Cloud Firestore for user profile storage
- Google Sign-In for OAuth authentication

### New Files Added
```
lib/models/app_user.dart          - User data model
lib/services/auth_service.dart    - Authentication service
lib/screens/login_screen.dart     - Login screen
lib/screens/signup_screen.dart    - Sign up screen
lib/screens/forgot_password_screen.dart - Password reset screen
```

### Dependencies Added
```yaml
firebase_core: ^3.15.2
firebase_auth: ^5.7.0
cloud_firestore: ^5.6.12
google_sign_in: ^6.3.0
```

### Android Configuration
- Added Google Services plugin
- Configured Firebase in Gradle files
- Note: `google-services.json` must be added to `android/app/` for Firebase to work

---

## 📱 Screenshots

### Login Screen
- Clean, modern design with BudgetGo branding
- Email and password fields with validation
- Google Sign-In button
- Continue as Guest option
- Links to Sign Up and Forgot Password

### Sign Up Screen
- Full name, email, and password fields
- Password strength requirements displayed
- Confirm password validation
- Automatic sign-in after successful registration

### Profile Menu
- Profile avatar with user initial or photo
- Personalized greeting
- Quick access to account actions

---

## 🔄 Migration Notes

### For Existing Users
- Your existing expense data remains intact
- You can continue using the app as a guest
- Sign in anytime to enable cloud sync (coming in future update)

### For Developers
1. Add `google-services.json` to `android/app/`
2. Configure Firebase project with:
   - Email/Password authentication enabled
   - Google Sign-In enabled
   - Firestore database created
3. Run `flutter pub get` to install new dependencies

---

## 🐛 Bug Fixes
- Fixed unused import warnings
- Improved code organization

---

## 📋 Coming Soon
- Cloud sync for expenses across devices
- Data backup and restore
- Account deletion option
- Profile editing

---

## 📦 Build Information

```
Flutter: 3.x
Dart: 3.x
Min Android SDK: 21
Target Android SDK: 34
```

---

## 🙏 Feedback

We'd love to hear your feedback on the new authentication feature! Please report any issues or suggestions through the app's feedback system.