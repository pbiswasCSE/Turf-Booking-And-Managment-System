import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:turf_time/models/user_model.dart';
import 'package:turf_time/services/auth_service.dart';
import 'package:turf_time/config/app_config.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _currentUser != null;

  AuthProvider() {
    // Subscribe to auth changes only when Firebase is ready
    if (AppConfig.firebaseReady) {
      _authService.authStateChanges.listen((User? user) async {
        if (user != null) {
          _currentUser = await _authService.getUserData(user.uid);
        } else {
          _currentUser = null;
        }
        notifyListeners();
      });
    }
  }

  Future<void> initialize() async {
    if (!AppConfig.firebaseReady) return; // No-op when backend isn't configured
    final user = _authService.currentUser;
    if (user != null) {
      _currentUser = await _authService.getUserData(user.uid);
      notifyListeners();
    }
  }

  Future<bool> signIn(String email, String password) async {
    if (!AppConfig.firebaseReady) {
      _errorMessage = 'Backend not configured. Open the Firebase panel in Dreamflow to connect your project.';
      notifyListeners();
      return false;
    }
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _currentUser = await _authService.signIn(email, password);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String name,
    required String phone,
  }) async {
    if (!AppConfig.firebaseReady) {
      _errorMessage = 'Backend not configured. Open the Firebase panel in Dreamflow to connect your project.';
      notifyListeners();
      return false;
    }
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _currentUser = await _authService.signUp(
        email: email,
        password: password,
        name: name,
        phone: phone,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    if (!AppConfig.firebaseReady) return;
    await _authService.signOut();
    _currentUser = null;
    notifyListeners();
  }

  Future<bool> resetPassword(String email) async {
    if (!AppConfig.firebaseReady) {
      _errorMessage = 'Backend not configured. Open the Firebase panel in Dreamflow to connect your project.';
      notifyListeners();
      return false;
    }
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await _authService.resetPassword(email);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> refreshUserData() async {
    if (!AppConfig.firebaseReady) return;
    if (_authService.currentUser != null) {
      _currentUser = await _authService.getUserData(_authService.currentUser!.uid);
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
