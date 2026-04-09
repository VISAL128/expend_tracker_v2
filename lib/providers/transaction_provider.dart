// providers/transaction_provider.dart

import 'package:flutter/foundation.dart';
import '../models/transaction_model.dart';
import '../services/firestore_service.dart';

class TransactionProvider extends ChangeNotifier {

  // ── State ────────────────────────────────────────
  List<TransactionModel> _transactions = [];
  bool _isLoading = false;
  String? _error;

  // ── Getters ──────────────────────────────────────
  List<TransactionModel> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // ── Computed Getters ─────────────────────────────
  double get totalIncome => _transactions
      .where((t) => t.type == TransactionType.income)
      .fold(0, (sum, t) => sum + t.amount);

  double get totalExpense => _transactions
      .where((t) => t.type == TransactionType.expense)
      .fold(0, (sum, t) => sum + t.amount);

  double get balance => totalIncome - totalExpense;

  List<TransactionModel> getByDateRange(DateTime from, DateTime to) =>
      _transactions
          .where((t) => t.date.isAfter(from) && t.date.isBefore(to))
          .toList();

  List<TransactionModel> getByCategory(String categoryId) =>
      _transactions.where((t) => t.categoryId == categoryId).toList();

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
      _transactions = await FirestoreService.instance.getAllTransactions(userId);
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> add(TransactionModel item) async {
    _setLoading(true);
    _setError(null);
    try {
      await FirestoreService.instance.addTransaction(item);
      _transactions.add(item);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> update(TransactionModel updated) async {
    _setLoading(true);
    _setError(null);
    try {
      await FirestoreService.instance.updateTransaction(updated);
      final index = _transactions.indexWhere((i) => i.id == updated.id);
      if (index != -1) {
        _transactions[index] = updated;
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
      await FirestoreService.instance.deleteTransaction(uid, id);
      _transactions.removeWhere((i) => i.id == id);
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
    _transactions = [];
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}
