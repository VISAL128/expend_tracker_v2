# SKILL — Flutter Provider Pattern
# Finance App KH | Provider + Firebase

---

## 🎯 Purpose
When asked to build any Provider class, ALWAYS follow this exact pattern.
Never deviate from this structure unless explicitly told to.

---

## 📐 Standard Provider Template

```dart
import 'package:flutter/foundation.dart';
import '../models/{model_name}_model.dart';
import '../services/firestore_service.dart';

class {Name}Provider extends ChangeNotifier {

  // ── State ────────────────────────────────────────
  List<{Model}> _{items} = [];
  bool _isLoading = false;
  String? _error;

  // ── Getters ──────────────────────────────────────
  List<{Model}> get {items} => _{items};
  bool get isLoading => _isLoading;
  String? get error => _error;

  // ── Computed Getters ─────────────────────────────
  // Add domain-specific computed properties here
  // Example: double get totalAmount => ...

  // ── Private Helpers ──────────────────────────────
  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  void _setError(String? msg) {
    _error = msg;
    notifyListeners();
  }

  // ── CRUD Methods ─────────────────────────────────

  Future<void> fetchAll(String userId) async {
    _setLoading(true);
    _setError(null);
    try {
      _{items} = await FirestoreService.instance.getAll{Model}s(userId);
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> add({Model} item) async {
    _setLoading(true);
    _setError(null);
    try {
      await FirestoreService.instance.add{Model}(item);
      _{items}.add(item);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> update({Model} updated) async {
    _setLoading(true);
    _setError(null);
    try {
      await FirestoreService.instance.update{Model}(updated);
      final index = _{items}.indexWhere((i) => i.id == updated.id);
      if (index != -1) {
        _{items}[index] = updated;
        notifyListeners();
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> delete(String id) async {
    _setLoading(true);
    _setError(null);
    try {
      await FirestoreService.instance.delete{Model}(id);
      _{items}.removeWhere((i) => i.id == id);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void reset() {
    _{items} = [];
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}
```

---

## ✅ Rules Claude MUST Follow

1. **Always** use `_setLoading()` and `_setError()` helpers — never set them directly
2. **Always** wrap every async call in try/catch/finally
3. **Always** call `notifyListeners()` after any state change
4. **Always** call `_setLoading(false)` in `finally` block — never in try or catch
5. **Always** add computed getters for derived data (totals, filtered lists)
6. **Never** put UI logic inside a Provider
7. **Never** use `BuildContext` inside a Provider
8. **Always** add `reset()` method for logout cleanup

---

## 📦 Specific Providers for This App

### TransactionProvider — extra computed getters required:
```dart
double get totalIncome => _transactions
    .where((t) => t.type == TransactionType.income)
    .fold(0, (sum, t) => sum + t.amount);

double get totalExpense => _transactions
    .where((t) => t.type == TransactionType.expense)
    .fold(0, (sum, t) => sum + t.amount);

double get balance => totalIncome - totalExpense;

List<TransactionModel> getByDateRange(DateTime from, DateTime to) =>
    _transactions.where((t) => t.date.isAfter(from) && t.date.isBefore(to)).toList();

List<TransactionModel> getByCategory(String categoryId) =>
    _transactions.where((t) => t.categoryId == categoryId).toList();
```

### DebtProvider — extra methods required:
```dart
Future<void> markPaid(String id) async { ... }

List<DebtModel> get iOweList =>
    _debts.where((d) => d.type == DebtType.iOwe && !d.isPaid).toList();

List<DebtModel> get theyOweList =>
    _debts.where((d) => d.type == DebtType.theyOwe && !d.isPaid).toList();

List<DebtModel> get overdueList =>
    _debts.where((d) => !d.isPaid && d.dueDate.isBefore(DateTime.now())).toList();
```

### BudgetProvider — extra methods required:
```dart
double getUsagePercent(String? categoryId, int month, int year) { ... }
bool isExceeded(String? categoryId, int month, int year) { ... }
double getRemainingAmount(String? categoryId, int month, int year) { ... }
```

### AuthProvider — special structure:
```dart
class AuthProvider extends ChangeNotifier {
  User? _user;
  bool _isLoading = false;

  User? get user => _user;
  bool get isLoggedIn => _user != null;
  String? get userId => _user?.uid;
  bool get isLoading => _isLoading;

  Future<void> signIn(String email, String password) async { ... }
  Future<void> signInWithGoogle() async { ... }
  Future<void> register(String email, String password) async { ... }
  Future<void> signOut() async { ... }
  void setUser(User? user) { _user = user; notifyListeners(); }
}
```

---

## 🔗 How to Register in main.dart

```dart
MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => AuthProvider()),
    ChangeNotifierProxyProvider<AuthProvider, TransactionProvider>(
      create: (_) => TransactionProvider(),
      update: (_, auth, prev) => prev!..fetchAll(auth.userId ?? ''),
    ),
    ChangeNotifierProxyProvider<AuthProvider, DebtProvider>(
      create: (_) => DebtProvider(),
      update: (_, auth, prev) => prev!..fetchAll(auth.userId ?? ''),
    ),
    ChangeNotifierProvider(create: (_) => CategoryProvider()),
    ChangeNotifierProvider(create: (_) => BudgetProvider()),
    ChangeNotifierProvider(create: (_) => BillProvider()),
    ChangeNotifierProvider(create: (_) => ThemeProvider()),
  ],
  child: const MyApp(),
)
```

---

## 📖 How Claude Should Use This SKILL

When user says: *"Build the TransactionProvider"*
→ Claude reads this SKILL
→ Follows the template exactly
→ Adds TransactionProvider-specific computed getters
→ Returns complete, ready-to-use Dart file
