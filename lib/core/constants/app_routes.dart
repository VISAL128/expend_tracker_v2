// core/constants/app_routes.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../screens/splash/splash_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/main_shell.dart';
import '../../screens/transaction/add_transaction_screen.dart';
import '../../screens/transaction/edit_transaction_screen.dart';
import '../../screens/transaction/transaction_detail_screen.dart';
import '../../screens/debt/add_debt_screen.dart';
import '../../screens/debt/edit_debt_screen.dart';
import '../../screens/budget/budget_screen.dart';
import '../../screens/budget/set_budget_screen.dart';
import '../../screens/bills/bill_screen.dart';
import '../../screens/bills/add_bill_screen.dart';
import '../../screens/settings/settings_screen.dart';
import '../../screens/settings/pin_screen.dart';
import '../../screens/settings/currency_settings_screen.dart';

class AppRoutes {
  AppRoutes._();

  // ── Route paths ──────────────────────────────────────────────────────────
  static const String splash        = '/';
  static const String login         = '/login';
  static const String register      = '/register';
  static const String dashboard     = '/dashboard';
  static const String transactions  = '/transactions';
  static const String addTransaction= '/transactions/add';
  static const String editTransaction = '/transactions/edit/:id';
  static const String debt          = '/debt';
  static const String addDebt       = '/debt/add';
  static const String editDebt      = '/debt/edit/:id';
  static const String budget        = '/budget';
  static const String addBudget     = '/budget/add';
  static const String reports       = '/reports';
  static const String bills         = '/bills';
  static const String addBill       = '/bills/add';
  static const String settings      = '/settings';
  static const String profile       = '/settings/pin';
  static const String categories    = '/settings/currency';

  // ── Router ───────────────────────────────────────────────────────────────
  static final GoRouter router = GoRouter(
    initialLocation: splash,
    debugLogDiagnostics: false,
    routes: [
      // ── Splash ──────────────────────────────────────
      GoRoute(
        path: splash,
        name: 'splash',
        builder: (_, __) => const SplashScreen(),
      ),

      // ── Auth ────────────────────────────────────────
      GoRoute(
        path: login,
        name: 'login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: register,
        name: 'register',
        pageBuilder: (_, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const RegisterScreen(),
          transitionsBuilder: (_, animation, __, child) => SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
                parent: animation, curve: Curves.easeOutCubic)),
            child: child,
          ),
        ),
      ),

      // ── Main shell (bottom nav) ──────────────────────
      GoRoute(
        path: dashboard,
        name: 'dashboard',
        builder: (_, __) => const MainShell(),
      ),

      // ── Transactions ─────────────────────────────────
      GoRoute(
        path: addTransaction,
        name: 'addTransaction',
        pageBuilder: (_, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const AddTransactionScreen(),
          transitionsBuilder: (_, animation, __, child) => SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(CurvedAnimation(
                parent: animation, curve: Curves.easeOutCubic)),
            child: child,
          ),
        ),
      ),
      GoRoute(
        path: editTransaction,
        name: 'editTransaction',
        pageBuilder: (_, state) => CustomTransitionPage(
          key: state.pageKey,
          child: EditTransactionScreen(
              transactionId: state.pathParameters['id'] ?? ''),
          transitionsBuilder: (_, animation, __, child) => SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(CurvedAnimation(
                parent: animation, curve: Curves.easeOutCubic)),
            child: child,
          ),
        ),
      ),
      GoRoute(
        path: '$transactions/:id',
        name: 'transactionDetail',
        pageBuilder: (_, state) => CustomTransitionPage(
          key: state.pageKey,
          child: TransactionDetailScreen(
              transactionId: state.pathParameters['id'] ?? ''),
          transitionsBuilder: (_, animation, __, child) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.05, 0),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                  parent: animation, curve: Curves.easeOut)),
              child: child,
            ),
          ),
        ),
      ),

      // ── Debt ────────────────────────────────────────
      GoRoute(
        path: addDebt,
        name: 'addDebt',
        pageBuilder: (_, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const AddDebtScreen(),
          transitionsBuilder: (_, animation, __, child) => SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(CurvedAnimation(
                parent: animation, curve: Curves.easeOutCubic)),
            child: child,
          ),
        ),
      ),
      GoRoute(
        path: editDebt,
        name: 'editDebt',
        pageBuilder: (_, state) => CustomTransitionPage(
          key: state.pageKey,
          child: EditDebtScreen(debtId: state.pathParameters['id'] ?? ''),
          transitionsBuilder: (_, animation, __, child) => SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(CurvedAnimation(
                parent: animation, curve: Curves.easeOutCubic)),
            child: child,
          ),
        ),
      ),

      // ── Budget ──────────────────────────────────────
      GoRoute(
        path: budget,
        name: 'budget',
        builder: (_, __) => const BudgetScreen(),
      ),
      GoRoute(
        path: addBudget,
        name: 'addBudget',
        pageBuilder: (_, state) => CustomTransitionPage(
          key: state.pageKey,
          child: SetBudgetScreen(
            budgetId: state.uri.queryParameters['id'],
          ),
          transitionsBuilder: (_, animation, __, child) => SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(CurvedAnimation(
                parent: animation, curve: Curves.easeOutCubic)),
            child: child,
          ),
        ),
      ),

      // ── Bills ────────────────────────────────────────
      GoRoute(
        path: bills,
        name: 'bills',
        builder: (_, __) => const BillScreen(),
      ),
      GoRoute(
        path: addBill,
        name: 'addBill',
        pageBuilder: (_, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const AddBillScreen(),
          transitionsBuilder: (_, animation, __, child) => SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(CurvedAnimation(
                parent: animation, curve: Curves.easeOutCubic)),
            child: child,
          ),
        ),
      ),

      // ── Settings ─────────────────────────────────────
      GoRoute(
        path: settings,
        name: 'settings',
        builder: (_, __) => const SettingsScreen(),
        routes: [
          GoRoute(
            path: 'pin',
            name: 'pin',
            builder: (_, __) => const PinScreen(),
          ),
          GoRoute(
            path: 'currency',
            name: 'currency',
            builder: (_, __) => const CurrencySettingsScreen(),
          ),
        ],
      ),
    ],
  );
}
