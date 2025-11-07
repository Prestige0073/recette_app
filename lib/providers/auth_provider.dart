import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService api = ApiService();
  bool isLoggedIn = false;
  // When true, skip real API calls and simulate successful auth.
  // Useful during UI development when you don't want server verification.
  // Toggle this to `false` to restore real authentication behavior.
  bool simulateAuth = true;

  Future<bool> login(String email, String password) async {
    if (simulateAuth) {
      // Small artificial delay to emulate network latency and show loading UI
      await Future.delayed(const Duration(milliseconds: 700));
      isLoggedIn = true;
      notifyListeners();
      return true;
    }

    final data = await api.login(email, password);
    if (data['access_token'] != null) {
      await api.saveToken(data['access_token']);
      isLoggedIn = true;
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    if (!simulateAuth) {
      await api.logout();
    }
    isLoggedIn = false;
    notifyListeners();
  }

  Future<bool> register(
    String name,
    String email,
    String password,
    String passwordConfirm,
  ) async {
    if (simulateAuth) {
      await Future.delayed(const Duration(milliseconds: 700));
      isLoggedIn = true;
      notifyListeners();
      return true;
    }

    final data = await api.register(name, email, password, passwordConfirm);
    if (data['access_token'] != null) {
      await api.saveToken(data['access_token']);
      isLoggedIn = true;
      notifyListeners();
      return true;
    }
    return false;
  }
}
