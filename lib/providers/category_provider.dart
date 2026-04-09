// providers/category_provider.dart

import 'package:flutter/foundation.dart';
import '../models/category_model.dart';
import '../services/firestore_service.dart';

class CategoryProvider extends ChangeNotifier {

  // ── State ────────────────────────────────────────
  List<CategoryModel> _categories = [];
  bool _isLoading = false;
  String? _error;

  // ── Getters ──────────────────────────────────────
  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // ── Computed Getters ─────────────────────────────
  List<CategoryModel> get customCategories =>
      _categories.where((c) => c.isCustom).toList();

  CategoryModel? getById(String id) {
    try {
      return _categories.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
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
      _categories = await FirestoreService.instance.getAllCategories(userId);
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> seedDefaults(String userId) async {
    _setLoading(true);
    _setError(null);
    try {
      await FirestoreService.instance
          .seedDefaultCategories(userId, defaultCategories);
      _categories = List.from(defaultCategories);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> add(String userId, CategoryModel item) async {
    _setLoading(true);
    _setError(null);
    try {
      await FirestoreService.instance.addCategory(userId, item);
      _categories.add(item);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> update(String userId, CategoryModel updated) async {
    _setLoading(true);
    _setError(null);
    try {
      await FirestoreService.instance.updateCategory(userId, updated);
      final index = _categories.indexWhere((i) => i.id == updated.id);
      if (index != -1) {
        _categories[index] = updated;
        notifyListeners();
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> delete(String userId, String id) async {
    _setLoading(true);
    _setError(null);
    try {
      await FirestoreService.instance.deleteCategory(userId, id);
      _categories.removeWhere((i) => i.id == id);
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
    _categories = [];
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}
