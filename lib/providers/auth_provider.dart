import 'package:flutter/material.dart';
import '../mock/mock_data.dart';

class AuthProvider extends ChangeNotifier {
  Map<String, dynamic>? currentUser;

  bool get isLoggedIn => currentUser != null;

  bool login(String phone, String password) {
    try {
      final user = MockData.users.firstWhere(
            (u) => u['phone'] == phone && u['password'] == password,
      );
      currentUser = user;
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// ينشئ الحساب في MockData فقط دون تسجيل الدخول تلقائياً
  bool register(String name, String phone, String password) {
    final exists = MockData.users.any((u) => u['phone'] == phone);
    if (exists) return false;

    final newUser = {
      'id': MockData.users.length + 1,
      'name': name,
      'phone': phone,
      'password': password,
    };

    MockData.users.add(newUser);
    notifyListeners();
    return true;
  }

  void logout() {
    currentUser = null;
    notifyListeners();
  }
}