// providers/debt_provider.dart

import 'package:flutter/foundation.dart';
import '../models/debt_model.dart';
import '../services/firestore_service.dart';

class DebtProvider extends ChangeNotifier {

  // ── State ────────────────────────────────────────
  List<DebtModel> _debts = [];
  bool _isLoading = false;
  String? _error;

  // ── Getters ──────────────────────────────────────
  List<DebtModel> get debts => _debts;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // ── Computed Getters ─────────────────────────────
  List<DebtModel> get iOweList =>
      _debts.where((d) => d.type == DebtType.iOwe && !d.isPaid).toList();

  List<DebtModel> get theyOweList =>
      _debts.where((d) => d.type == DebtType.theyOwe && !d.isPaid).toList();

  List<DebtModel> get overdueList =>
      _debts.where((d) => !d.isPaid && d.dueDate.isBefore(DateTime.now())).toList();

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
      _debts = await FirestoreService.instance.getAllDebts(userId);
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> add(DebtModel item) async {
    _setLoading(true);
    _setError(null);
    try {
      await FirestoreService.instance.addDebt(item);
      _debts.add(item);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> update(DebtModel updated) async {
    _setLoading(true);
    _setError(null);
    try {
      await FirestoreService.instance.updateDebt(updated);
      final index = _debts.indexWhere((i) => i.id == updated.id);
      if (index != -1) {
        _debts[index] = updated;
        notifyListeners();
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> markPaid(String uid, String id) async {
    _setLoading(true);
    _setError(null);
    try {
      await FirestoreService.instance.markDebtPaid(uid, id);
      final index = _debts.indexWhere((d) => d.id == id);
      if (index != -1) {
        _debts[index] = _debts[index].copyWith(isPaid: true);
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
      await FirestoreService.instance.deleteDebt(uid, id);
      _debts.removeWhere((i) => i.id == id);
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
    _debts = [];
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}
