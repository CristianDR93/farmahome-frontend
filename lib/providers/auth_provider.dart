import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../services/notification_service.dart';

class AuthProvider extends ChangeNotifier {
  bool _isAuthenticated = false;
  String? _userEmail;
  String? _token;
  bool _isLoading = false;
  String? _errorMessage;

  bool get isAuthenticated => _isAuthenticated;
  String? get userEmail => _userEmail;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> checkAuthStatus() async {
    _isLoading = true;
    notifyListeners();

    try {
      final hasToken = await AuthService.hasToken();
      if (hasToken) {
        final user = await AuthService.getCurrentUser();
        if (user != null) {
          _isAuthenticated = true;
          _userEmail = user['email'];
          _token = await ApiService.getToken();
        } else {
          _isAuthenticated = false;
        }
      } else {
        _isAuthenticated = false;
      }
    } catch (e) {
      _isAuthenticated = false;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await AuthService.login(email, password);

      if (result['success']) {
        _isAuthenticated = true;
        _token = result['token'];
        try {
          final user = await AuthService.getCurrentUser();
          _userEmail = user?['email'];
        } catch (_) {
          _userEmail = email;
        }
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['error'];
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error de conexion: no se pudo contactar al servidor';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String email, String password, String nombre) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await AuthService.register(email, password, nombre);

      if (result['success']) {
        _isAuthenticated = true;
        _token = result['token'];
        try {
          final user = await AuthService.getCurrentUser();
          _userEmail = user?['email'];
        } catch (_) {
          _userEmail = email;
        }
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['error'];
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error de conexion: no se pudo contactar al servidor';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await NotificationService.cancelAll();
    await AuthService.logout();
    _isAuthenticated = false;
    _userEmail = null;
    _token = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
