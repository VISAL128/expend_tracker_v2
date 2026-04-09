// providers/auth_provider.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../services/firebase_auth_service.dart';

class AuthProvider extends ChangeNotifier {

  // ── State ────────────────────────────────────────
  User? _user;
  bool _isLoading = false;
  String? _error;

  // ── Getters ──────────────────────────────────────
  User? get user => _user;
  bool get isLoggedIn => _user != null;
  String? get userId => _user?.uid;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // ── Private Helpers ──────────────────────────────
  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  void _setError(String? msg) {
    _error = msg;
    notifyListeners();
  }

  // ── Auth Methods ─────────────────────────────────

  Future<void> signIn(String email, String password) async {
    _setLoading(true);
    _setError(null);
    try {
      final result = await FirebaseAuthService.instance
          .signInWithEmail(email, password);
      _user = result.user;
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signInWithGoogle() async {
    _setLoading(true);
    _setError(null);
    try {
      final result = await FirebaseAuthService.instance.signInWithGoogle();
      if (result != null) {
        _user = result.user;
        notifyListeners();
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> register(String email, String password) async {
    _setLoading(true);
    _setError(null);
    try {
      final result = await FirebaseAuthService.instance
          .registerWithEmail(email, password);
      _user = result.user;
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    _setLoading(true);
    _setError(null);
    try {
      await FirebaseAuthService.instance.signOut();
      _user = null;
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  void setUser(User? user) {
    _user = user;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
