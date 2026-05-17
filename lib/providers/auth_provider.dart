import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  String? _role;
  bool _isLoading = false;

  String? get role => _role;
  bool get isLoading => _isLoading;

  AuthProvider() {
    _loadRole();
  }

  Future<void> _loadRole() async {
    _role = await AuthService.getRole();
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      final result = await AuthService.login(email: email, password: password);
      _role = result['user'].role;
      notifyListeners();
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> register(String name, String email, String password, String phone) async {
    _isLoading = true;
    notifyListeners();
    try {
      final result = await AuthService.register(
        name: name,
        email: email,
        password: password,
        phone: phone,
      );
      _role = result['user'].role;
      notifyListeners();
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await AuthService.logout();
    _role = null;
    notifyListeners();
  }
}