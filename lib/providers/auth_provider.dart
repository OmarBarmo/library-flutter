
import 'dart:async';

import 'package:flutter/material.dart';
import '../mock/mock_data.dart';

class AuthProvider extends ChangeNotifier {
  Map<String, dynamic>? currentUser;

  bool isSendingOtp = false;
  bool isVerifyingOtp = false;
  bool otpSent = false;
  String? otpError;
  String? pendingOtpPhone;
  int resendSecondsLeft = 0;

  Timer? _resendTimer;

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
  bool resetPassword(String phone, String newPassword) {
    final cleanPhone = phone.trim();
    final index = MockData.users.indexWhere((u) => u['phone'] == cleanPhone);
    if (index == -1) return false;

    MockData.users[index] = {
      ...MockData.users[index],
      'password': newPassword,
    };
    notifyListeners();
    return true;
  }

  Future<bool> sendOtp(String phone) async {
    final cleanPhone = phone.trim();
    if (cleanPhone.isEmpty) {
      otpError = 'رقم الهاتف مطلوب';
      notifyListeners();
      return false;
    }

    isSendingOtp = true;
    otpError = null;
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 500));

    final existing = MockData.otpRecords[cleanPhone];
    final code = (existing?['code'] as String?) ?? MockData.demoOtpCode;

    MockData.otpRecords[cleanPhone] = {
      'code': code,
      'expires_at': DateTime.now().add(
        const Duration(minutes: MockData.otpExpiryMinutes),
      ),
      'attempts': 0,
      'verified': false,
    };

    pendingOtpPhone = cleanPhone;
    otpSent = true;
    isSendingOtp = false;
    _startResendTimer(MockData.otpResendSeconds);
    notifyListeners();
    return true;
  }

  Future<bool> verifyOtp(String phone, String code) async {
    final cleanPhone = phone.trim();
    final cleanCode = code.trim();

    isVerifyingOtp = true;
    otpError = null;
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 400));

    final record = MockData.otpRecords[cleanPhone];
    if (record == null) {
      otpError = 'لم يتم إرسال رمز تحقق لهذا الرقم';
      isVerifyingOtp = false;
      notifyListeners();
      return false;
    }

    final expiresAt = record['expires_at'] as DateTime?;
    if (expiresAt != null && DateTime.now().isAfter(expiresAt)) {
      otpError = 'انتهت صلاحية رمز التحقق، أعد الإرسال';
      isVerifyingOtp = false;
      notifyListeners();
      return false;
    }

    final expectedCode = '${record['code'] ?? MockData.demoOtpCode}';
    final attempts = (record['attempts'] as int? ?? 0) + 1;
    record['attempts'] = attempts;

    if (cleanCode != expectedCode) {
      otpError = 'رمز التحقق غير صحيح';
      isVerifyingOtp = false;
      notifyListeners();
      return false;
    }

    record['verified'] = true;
    isVerifyingOtp = false;
    otpError = null;
    notifyListeners();
    return true;
  }

  bool isPhoneVerified(String phone) {
    final record = MockData.otpRecords[phone.trim()];
    return record?['verified'] == true;
  }

  void resetOtpState() {
    _resendTimer?.cancel();
    resendSecondsLeft = 0;
    otpSent = false;
    otpError = null;
    pendingOtpPhone = null;
    isSendingOtp = false;
    isVerifyingOtp = false;
    notifyListeners();
  }

  void _startResendTimer(int seconds) {
    _resendTimer?.cancel();
    resendSecondsLeft = seconds;

    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendSecondsLeft <= 1) {
        resendSecondsLeft = 0;
        timer.cancel();
      } else {
        resendSecondsLeft--;
      }
      notifyListeners();
    });
  }

  void logout() {
    currentUser = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    super.dispose();
  }
}