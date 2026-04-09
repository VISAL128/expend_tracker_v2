// providers/budget_provider.dart

import 'package:flutter/foundation.dart';
import '../models/budget_model.dart';
import '../models/transaction_model.dart';
import '../services/firestore_service.dart';

class BudgetProvider extends ChangeNotifier {

  // ── State ────────────────────────────────────────
  List<BudgetModel> _budgets = [];
  bool _isLoading = false;
  String? _error;

  // ── Getters ──────────────────────────────────────
  List<BudgetModel> get budgets => _budgets;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // ── Computed Getters ─────────────────────────────
  BudgetModel? getBudget(String? categoryId, int month, int year) {
    try {
      return _budgets.firstWhere(
        (b) => b.categoryId == categoryId && b.month == month && b.year == year,
      );
    } catch (_) {
      return null;
    }
  }

  double getUsagePercent(
    String? categoryId,
    int month,
    int year,
    List<TransactionModel> transactions,
  ) {
    final budget = getBudget(categoryId, month, year);
    if (budget == null || budget.limit == 0) return 0;

    final spent = transactions
        .where((t) =>
            t.type == TransactionType.expense &&
            t.date.month == month &&
            t.date.year == year &&
            (categoryId == null || t.categoryId == categoryId))
        .fold(0.0, (sum, t) => sum + t.amount);

    return (spent / budget.limit).clamp(0.0, double.infinity);
  }

  bool isExceeded(
    String? categoryId,
    int month,
    int year,
    List<TransactionModel> transactions,
  ) =>
      getUsagePercent(categoryId, month, year, transactions) >= 1.0;

  double getRemainingAmount(
    String? categoryId,
    int month,
    int year,
    List<TransactionModel> transactions,
  ) {
    final budget = getBudget(categoryId, month, year);
    if (budget == null) return 0;

    final spent = transactions
        .where((t) =>
            t.type == TransactionType.expense &&
            t.date.month == month &&
            t.date.year == year &&
            (categoryId == null || t.categoryId == categoryId))
        .fold(0.0, (sum, t) => sum + t.amount);

    return budget.limit - spent;
  }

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
      _budgets = await FirestoreService.instance.getAllBudgets(userId);
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> set(BudgetModel item) async {
    _setLoading(true);
    _setError(null);
    try {
      await FirestoreService.instance.setBudget(item);
      final index = _budgets.indexWhere((b) => b.id == item.id);
      if (index != -1) {
        _budgets[index] = item;
      } else {
        _budgets.add(item);
      }
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> update(BudgetModel updated) async {
    _setLoading(true);
    _setError(null);
    try {
      await FirestoreService.instance.updateBudget(updated);
      final index = _budgets.indexWhere((i) => i.id == updated.id);
      if (index != -1) {
        _budgets[index] = updated;
        notifyListeners();
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> delete(String uid, String id) async {
    _setLoading(true);
    _setError(null);
    try {
      await FirestoreService.instance.deleteBudget(uid, id);
      _budgets.removeWhere((i) => i.id == id);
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
    _budgets = [];
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}
