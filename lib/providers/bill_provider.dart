// providers/bill_provider.dart

import 'package:flutter/foundation.dart';
import '../models/bill_model.dart';
import '../services/firestore_service.dart';

class BillProvider extends ChangeNotifier {

  // ── State ────────────────────────────────────────
  List<BillModel> _bills = [];
  bool _isLoading = false;
  String? _error;

  // ── Getters ──────────────────────────────────────
  List<BillModel> get bills => _bills;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // ── Computed Getters ─────────────────────────────
  List<BillModel> get unpaidBills =>
      _bills.where((b) => !b.isPaid).toList();

  List<BillModel> get overdueBills =>
      _bills.where((b) => !b.isPaid && b.dueDate.isBefore(DateTime.now())).toList();

  List<BillModel> get upcomingBills => _bills.where((b) {
    if (b.isPaid) return false;
    final reminderDate =
        b.dueDate.subtract(Duration(days: b.remindBeforeDays));
    return reminderDate.isBefore(DateTime.now()) &&
        b.dueDate.isAfter(DateTime.now());
  }).toList();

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
      _bills = await FirestoreService.instance.getAllBills(userId);
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> add(BillModel item) async {
    _setLoading(true);
    _setError(null);
    try {
      await FirestoreService.instance.addBill(item);
      _bills.add(item);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> update(BillModel updated) async {
    _setLoading(true);
    _setError(null);
    try {
      await FirestoreService.instance.updateBill(updated);
      final index = _bills.indexWhere((i) => i.id == updated.id);
      if (index != -1) {
        _bills[index] = updated;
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
      await FirestoreService.instance.markBillPaid(uid, id);
      final index = _bills.indexWhere((b) => b.id == id);
      if (index != -1) {
        _bills[index] = _bills[index].copyWith(isPaid: true);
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
      await FirestoreService.instance.deleteBill(uid, id);
      _bills.removeWhere((i) => i.id == id);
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
    _bills = [];
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}
