# 02 — Screens & Navigation

## 🗺️ All Screens

| Screen | Route | Description |
|---|---|---|
| Splash | `/splash` | Logo + loading |
| Login | `/login` | Email/Google sign in |
| Register | `/register` | Create account |
| Dashboard | `/` | Main home screen |
| Add Transaction | `/transaction/add` | Add expense/income |
| Edit Transaction | `/transaction/edit/:id` | Edit existing |
| Transaction History | `/history` | Full list + filter |
| Transaction Detail | `/transaction/:id` | View single |
| Debt List | `/debt` | All debts |
| Add Debt | `/debt/add` | New debt entry |
| Edit Debt | `/debt/edit/:id` | Edit debt |
| Budget | `/budget` | Monthly budget overview |
| Set Budget | `/budget/set` | Set budget per category |
| Reports | `/reports` | Charts & analytics |
| Bill List | `/bills` | All bill reminders |
| Add Bill | `/bills/add` | New bill |
| Categories | `/categories` | Manage categories |
| Settings | `/settings` | App settings |
| PIN Setup | `/settings/pin` | Set/change PIN |
| Currency Settings | `/settings/currency` | USD/KHR rate |

---

## 🧭 GoRouter Setup

```dart
// core/constants/app_routes.dart

final GoRouter appRouter = GoRouter(
  initialLocation: '/splash',
  redirect: (context, state) {
    final auth = context.read<AuthProvider>();
    final isLoggedIn = auth.isLoggedIn;
    final isSplash = state.matchedLocation == '/splash';
    final isAuth = state.matchedLocation.startsWith('/login') ||
                   state.matchedLocation.startsWith('/register');

    if (isSplash) return null;
    if (!isLoggedIn && !isAuth) return '/login';
    if (isLoggedIn && isAuth) return '/';
    return null;
  },
  routes: [
    GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
    GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
    GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
    ShellRoute(
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        GoRoute(path: '/', builder: (_, __) => const DashboardScreen()),
        GoRoute(path: '/history', builder: (_, __) => const HistoryScreen()),
        GoRoute(path: '/debt', builder: (_, __) => const DebtScreen()),
        GoRoute(path: '/budget', builder: (_, __) => const BudgetScreen()),
        GoRoute(path: '/reports', builder: (_, __) => const ReportsScreen()),
      ],
    ),
    GoRoute(path: '/transaction/add', builder: (_, __) => const AddTransactionScreen()),
    GoRoute(
      path: '/transaction/edit/:id',
      builder: (_, state) => EditTransactionScreen(id: state.pathParameters['id']!),
    ),
    GoRoute(path: '/debt/add', builder: (_, __) => const AddDebtScreen()),
    GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
  ],
);
```

---

## 🔻 Bottom Navigation Bar

```
[ 🏠 ដើម ]  [ 📜 ប្រវត្តិ ]  [ ➕ ]  [ 💰 បំណុល ]  [ 📊 របាយ ]
 Dashboard    History      FAB      Debt        Reports
```

- 5 tabs with center FAB (Add Transaction)
- Active tab highlighted with custom indicator
- Animated tab switch using `AnimatedContainer`

---

## 🔄 Auth Flow

```
App Launch
    ↓
SplashScreen (2s)
    ↓
Check AuthProvider.isLoggedIn
    ↓                    ↓
Logged In            Not Logged In
    ↓                    ↓
Dashboard            LoginScreen
                         ↓
                    Email / Google
                         ↓
                    Dashboard
```

---

## 📱 Screen Transition Strategy

| Transition | Used For |
|---|---|
| Fade + Slide Up | Bottom nav switches |
| Slide Left | Push to detail screens |
| Slide Up (modal) | Add Transaction, Add Debt |
| Fade | Splash → Login/Dashboard |

Full animation details in `07_theme_and_animation.md`.
