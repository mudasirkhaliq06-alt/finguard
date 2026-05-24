# FinGuard

FinGuard is a production-structured Flutter fintech app with Firebase backend, AI-powered finance insights, analytics, subscriptions calendar, voice expense entry, offline-first transaction sync, export tools, and a full settings center.

## Features
- Firebase Auth: email/password + Google Sign-In
- Real-time Firestore dashboard (balance, income, expenses)
- Expense/income CRUD with category tracking
- AI assistant + overspending alerts + budget recommendations
- Analytics: pie chart + monthly trend line
- Calendar with recurring subscription reminders
- Voice-driven note entry for transactions
- Offline support through Firestore local persistence + sync
- Export transactions to CSV/PDF
- Settings: profile, theme, notifications, currency, language, backup, password reset, logout
- Localization (EN/ES/FR)

## Tech
- Flutter + Riverpod + GoRouter
- Firebase Core/Auth/Firestore/Storage
- fl_chart, table_calendar, speech_to_text, local notifications, pdf/csv exports

## Project structure
```
lib/
  app.dart
  main.dart
  core/
    localization/
    theme/
  models/
  providers/
  screens/
    auth/
    dashboard/
    transactions/
    analytics/
    chat/
    calendar/
    settings/
  services/
  widgets/
```

## Firebase setup
1. Create Firebase project.
2. Enable Authentication providers: Email/Password + Google.
3. Create Firestore + Storage.
4. Add `google-services.json` (Android) and `GoogleService-Info.plist` (iOS).
5. Run `flutterfire configure` to generate platform Firebase configuration.

## Run
```bash
flutter pub get
flutter run
```

## Firestore data shape
```
users/{uid}/transactions/{transactionId}
```

Transaction document fields:
- id, userId, amount, note, date, type, category, isSubscription
