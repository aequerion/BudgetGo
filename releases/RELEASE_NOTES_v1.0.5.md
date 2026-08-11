# BudgetGo v1.0.5 - Cloud Sync Feature

## 🚀 What's New

### ☁️ Cloud Sync (Major Feature)
Your expense data is now automatically synced to the cloud when you're signed in!

**Key Features:**
- **Data Persistence**: Your expenses, daily records, and monthly records are now backed up to Firebase Firestore
- **Reinstall Recovery**: When you reinstall the app and sign in, all your previous data is automatically restored
- **Real-time Sync**: Every expense you add, edit, or delete is immediately synced to the cloud
- **Settings Sync**: Your daily budget and theme preferences are also synced

### 🔄 Sync Status Indicator
- A new sync status icon appears next to the app title when you're signed in
- **Green cloud** ✓ - Data is synced
- **Spinning indicator** - Syncing in progress
- **Orange cloud** - Offline mode
- **Red warning** - Sync error

### ⚠️ Guest Warning Banner
- If you're not signed in, a warning banner appears at the top of the home screen
- Reminds you that your data is not backed up
- Tap the banner to quickly navigate to the sign-in screen

## 🔧 Technical Details

### Sync Architecture
- **Pull on Login**: When you sign in, the app fetches all your data from the cloud
- **Push on Change**: Every data modification is immediately pushed to Firestore
- **Local-first**: Data is always saved locally first for instant response, then synced in the background

### Data Synced
- All expenses (amount, category, date, notes)
- Daily records (budget, carry-over amounts)
- Monthly records (daily budget, start day)
- User settings (daily budget, theme preference)

## 📱 How to Use

1. **Sign in** to your account (Google or Email)
2. Your data will automatically sync to the cloud
3. If you reinstall the app, just sign in again to restore all your data
4. The sync status indicator shows the current sync state

## 🐛 Bug Fixes
- Improved theme support across all screens
- Better error handling for network issues

## 📋 Files Changed
- `lib/services/sync_service.dart` - New cloud sync service
- `lib/services/budget_service.dart` - Added sync triggers
- `lib/screens/home_screen.dart` - Added sync indicator and guest warning

---

**Note**: This feature requires an active internet connection for syncing. Data is always saved locally first, so you can use the app offline and it will sync when you're back online.