# 01 — Architecture

## 🏗️ Flutter Project Structure

```
lib/
├── main.dart
├── firebase_options.dart
│
├── core/
│   ├── constants/
│   │   ├── app_colors.dart
│   │   ├── app_strings.dart
│   │   └── app_routes.dart
│   ├── theme/
│   │   ├── app_theme.dart
│   │   └── app_text_styles.dart
│   └── utils/
│       ├── currency_formatter.dart
│       ├── date_formatter.dart
│       └── validators.dart
│
├── models/
│   ├── transaction_model.dart
│   ├── debt_model.dart
│   ├── category_model.dart
│   ├── budget_model.dart
│   └── bill_model.dart
│
├── providers/
│   ├── auth_provider.dart
│   ├── transaction_provider.dart
│   ├── debt_provider.dart
│   ├── category_provider.dart
│   ├── budget_provider.dart
│   ├── bill_provider.dart
│   └── theme_provider.dart
│
├── services/
│   ├── firebase_auth_service.dart
│   ├── firestore_service.dart
│   ├── notification_service.dart
│   └── currency_service.dart
│
├── screens/
│   ├── splash/
│   ├── auth/
│   ├── dashboard/
│   ├── transaction/
│   ├── debt/
│   ├── budget/
│   ├── reports/
│   ├── bills/
│   └── settings/
│
└── widgets/
    ├── common/
    ├── cards/
    ├── charts/
    └── animations/
```

---

## ⚙️ State Management — Provider

### Pattern: ChangeNotifier + MultiProvider

```dart
// main.dart
MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => AuthProvider()),
    ChangeNotifierProvider(create: (_) => TransactionProvider()),
    ChangeNotifierProvider(create: (_) => DebtProvider()),
    ChangeNotifierProvider(create: (_) => CategoryProvider()),
    ChangeNotifierProvider(create: (_) => BudgetProvider()),
    ChangeNotifierProvider(create: (_) => BillProvider()),
    ChangeNotifierProvider(create: (_) => ThemeProvider()),
  ],
  child: MyApp(),
)
```

### Provider Responsibilities

| Provider | Manages |
|---|---|
| `AuthProvider` | Login, logout, current user |
| `TransactionProvider` | CRUD transactions, totals |
| `DebtProvider` | CRUD debts, mark paid |
| `CategoryProvider` | Default + custom categories |
| `BudgetProvider` | Monthly budget, usage % |
| `BillProvider` | Bill reminders, scheduling |
| `ThemeProvider` | Dark/light mode toggle |

---

## 🔥 Firebase Architecture

### Services Used

| Service | Purpose |
|---|---|
| Firebase Auth | User login (email/Google) |
| Cloud Firestore | All data storage |
| Firebase Messaging | Push notifications (future) |

### Firestore Collection Structure

```
users/
  {uid}/
    profile/
      name, currency, language, pin

    transactions/
      {txnId}/
        amount, type, categoryId, note, date, currency

    debts/
      {debtId}/
        personName, amount, dueDate, note, type, isPaid

    categories/
      {catId}/
        nameKh, nameEn, icon, color, isCustom

    budgets/
      {budgetId}/
        month, year, limit, categoryId

    bills/
      {billId}/
        title, amount, dueDate, remindBefore, isPaid
```

---

## 📦 pubspec.yaml Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter

  # Firebase
  firebase_core: ^3.0.0
  firebase_auth: ^5.0.0
  cloud_firestore: ^5.0.0

  # State Management
  provider: ^6.1.2

  # Navigation
  go_router: ^14.0.0

  # UI & Fonts
  google_fonts: ^6.2.1
  flutter_animate: ^4.5.0
  animations: ^2.0.11

  # Charts
  fl_chart: ^0.68.0

  # Notifications
  flutter_local_notifications: ^17.2.2
  timezone: ^0.9.4

  # Utilities
  intl: ^0.19.0
  shared_preferences: ^2.3.2
  uuid: ^4.4.0
  equatable: ^2.0.5

  # Icons
  flutter_svg: ^2.0.10+1
  iconsax: ^0.0.8
```

---

## 🌐 Offline Strategy

- Firestore has built-in offline persistence — enable it on init
- `shared_preferences` for PIN, theme, currency rate
- Transactions load from local Firestore cache when offline
- Sync automatically when connection restored

```dart
// Enable offline persistence
FirebaseFirestore.instance.settings = const Settings(
  persistenceEnabled: true,
  cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
);
```
