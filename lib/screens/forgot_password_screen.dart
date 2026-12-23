import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../mock/mock_data.dart';
import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';
import '../providers/theme_provider.dart';
import 'otp_verification_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _otpVerified = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  String? _errorMessage;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  String? _validatePhone(String? value, bool isAr) {
    final phone = value?.trim() ?? '';
    if (phone.isEmpty) {
      return isAr ? 'الرجاء إدخال رقم الهاتف' : 'Please enter phone number';
    }
    if (!RegExp(r'^09[0-9]+$').hasMatch(phone)) {
      return isAr
          ? 'يجب أن يبدأ الرقم بـ 09 ويكون أرقام فقط'
          : 'Phone must start with 09 and contain digits only';
    }
    if (phone.length != 10) {
      return isAr
          ? 'يجب أن يتكون رقم الهاتف من 10 أرقام'
          : 'Phone number must be 10 digits';
    }
    return null;
  }

  String? _validatePassword(String? value, bool isAr) {
    final text = value ?? '';
    if (text.length < 8) {
      return isAr
          ? 'كلمة المرور يجب أن تكون 8 محارف على الأقل'
          : 'Password must be at least 8 characters';
    }
    final hasLetter = RegExp(r'[A-Za-z\u0600-\u06FF]').hasMatch(text);
    final hasDigit = RegExp(r'\d').hasMatch(text);
    if (!hasLetter || !hasDigit) {
      return isAr
          ? 'يجب أن تحتوي كلمة المرور على أحرف وأرقام معاً'
          : 'Password must contain both letters and numbers';
    }
    return null;
  }

  Future<void> _sendAndVerifyOtp(bool isAr) async {
    FocusScope.of(context).unfocus();
    setState(() => _errorMessage = null);

    final phone = _phoneController.text.trim();
    final phoneError = _validatePhone(phone, isAr);
    if (phoneError != null) {
      setState(() => _errorMessage = phoneError);
      return;
    }

    final auth = context.read<AuthProvider>();
    if (!MockData.users.any((u) => u['phone'] == phone)) {
      setState(() {
        _errorMessage = isAr
            ? 'لا يوجد حساب مسجل بهذا الرقم'
            : 'No account found with this phone number';
      });
      return;
    }

    final sent = await auth.sendOtp(phone);
    if (!mounted) return;

    if (!sent) {
      setState(() {
        _errorMessage = auth.otpError ??
            (isAr ? 'تعذر إرسال رمز التحقق' : 'Failed to send OTP');
      });
      return;
    }

    final verified = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => OtpVerificationScreen(phone: phone),
      ),
    );
    if (!mounted) return;

    if (verified == true) {
      setState(() => _otpVerified = true);
    }
  }

  void _saveNewPassword(bool isAr) {
    FocusScope.of(context).unfocus();
    setState(() => _errorMessage = null);

    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final phone = _phoneController.text.trim();
    final updated = auth.resetPassword(phone, _passwordController.text);
    auth.resetOtpState();

    if (!updated) {
      setState(() {
        _errorMessage = isAr
            ? 'تعذر تحديث كلمة المرور'
            : 'Could not update password';
      });
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isAr
              ? 'تم تحديث كلمة المرور، سجل الدخول الآن'
              : 'Password updated, sign in now',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final auth = context.watch<AuthProvider>();
    final lang = context.watch<LanguageProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final isAr = lang.isArabic;

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          context.read<AuthProvider>().resetOtpState();
        }
      },
      child: Directionality(
        textDirection: lang.textDirection,
        child: Scaffold(
          backgroundColor: colorScheme.surfaceContainerLowest,
          body: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [const Color(0xFF0369A1), const Color(0xFF0F172A)]
                        : [colorScheme.primary, colorScheme.primaryContainer],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(32),
                    bottomRight: Radius.circular(32),
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            onPressed: () {
                              auth.resetOtpState();
                              Navigator.pop(context);
                            },
                            icon: Icon(
                              isAr
                                  ? Icons.arrow_forward_rounded
                                  : Icons.arrow_back_rounded,
                              color: Colors.white,
                            ),
                            style: IconButton.styleFrom(
                              backgroundColor:
                              Colors.white.withValues(alpha: 0.16),
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TextButton.icon(
                                onPressed: themeProvider.toggleTheme,
                                icon: Icon(
                                  isDark
                                      ? Icons.light_mode_rounded
                                      : Icons.dark_mode_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                                label: Text(
                                  isAr
                                      ? (isDark ? 'نهاري' : 'ليلي')
                                      : (isDark ? 'Light' : 'Dark'),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                style: TextButton.styleFrom(
                                  backgroundColor:
                                  Colors.white.withValues(alpha: 0.16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              TextButton.icon(
                                onPressed: lang.toggleLanguage,
                                icon: const Icon(
                                  Icons.language,
                                  color: Colors.white,
                                  size: 18,
                                ),
                                label: Text(
                                  isAr ? 'EN' : 'عربي',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                style: TextButton.styleFrom(
                                  backgroundColor:
                                  Colors.white.withValues(alpha: 0.16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        isAr ? 'نسيت كلمة المرور' : 'Forgot Password',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _otpVerified
                            ? (isAr
                            ? 'أدخل كلمة المرور الجديدة لحسابك'
                            : 'Enter a new password for your account')
                            : (isAr
                            ? 'سنرسل رمز تحقق إلى رقم هاتفك أولاً'
                            : 'We will send a verification code first'),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: colorScheme.surface,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: colorScheme.outlineVariant),
                          boxShadow: [
                            BoxShadow(
                              color: colorScheme.shadow.withValues(alpha: 0.06),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                isAr ? 'رقم الهاتف' : 'Phone Number',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Directionality(
                                textDirection: TextDirection.ltr,
                                child: TextFormField(
                                  controller: _phoneController,
                                  enabled: !_otpVerified,
                                  keyboardType: TextInputType.phone,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(10),
                                  ],
                                  decoration: _inputDecoration(
                                    hint: '09XXXXXXXX',
                                    icon: Icons.phone_outlined,
                                  ),
                                  validator: (v) => _validatePhone(v, isAr),
                                ),
                              ),
                              if (_otpVerified) ...[
                                const SizedBox(height: 16),
                                Text(
                                  isAr ? 'كلمة المرور الجديدة' : 'New Password',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: colorScheme.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: TextFormField(
                                    controller: _passwordController,
                                    obscureText: _obscurePassword,
                                    decoration: _inputDecoration(
                                      hint: isAr
                                          ? '8+ أحرف وأرقام'
                                          : '8+ letters & digits',
                                      icon: Icons.lock_rounded,
                                      suffix: IconButton(
                                        onPressed: () => setState(
                                              () => _obscurePassword =
                                          !_obscurePassword,
                                        ),
                                        icon: Icon(
                                          _obscurePassword
                                              ? Icons.visibility_off_rounded
                                              : Icons.visibility_rounded,
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                    validator: (v) => _validatePassword(v, isAr),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  isAr
                                      ? 'تأكيد كلمة المرور'
                                      : 'Confirm Password',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: colorScheme.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: TextFormField(
                                    controller: _confirmController,
                                    obscureText: _obscureConfirm,
                                    decoration: _inputDecoration(
                                      hint: isAr
                                          ? 'أعد إدخال كلمة المرور'
                                          : 'Re-enter password',
                                      icon: Icons.lock_reset_rounded,
                                      suffix: IconButton(
                                        onPressed: () => setState(
                                              () => _obscureConfirm =
                                          !_obscureConfirm,
                                        ),
                                        icon: Icon(
                                          _obscureConfirm
                                              ? Icons.visibility_off_rounded
                                              : Icons.visibility_rounded,
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                    validator: (v) {
                                      if (v != _passwordController.text) {
                                        return isAr
                                            ? 'كلمتا المرور غير متطابقتين'
                                            : 'Passwords do not match';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                              ],
                              if (_errorMessage != null) ...[
                                const SizedBox(height: 14),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colorScheme.errorContainer,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: colorScheme.error
                                          .withValues(alpha: 0.4),
                                    ),
                                  ),
                                  child: Text(
                                    _errorMessage!,
                                    style: TextStyle(
                                      color: colorScheme.onErrorContainer,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 22),
                              SizedBox(
                                height: 50,
                                child: FilledButton(
                                  onPressed: auth.isSendingOtp
                                      ? null
                                      : () => _otpVerified
                                      ? _saveNewPassword(isAr)
                                      : _sendAndVerifyOtp(isAr),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: colorScheme.primary,
                                    foregroundColor: colorScheme.onPrimary,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  child: auth.isSendingOtp
                                      ? SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.4,
                                      color: colorScheme.onPrimary,
                                    ),
                                  )
                                      : Text(
                                    _otpVerified
                                        ? (isAr
                                        ? 'حفظ كلمة المرور'
                                        : 'Save Password')
                                        : (isAr
                                        ? 'إرسال رمز التحقق'
                                        : 'Send Verification Code'),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: colorScheme.onSurfaceVariant),
      prefixIcon: Icon(
        icon,
        color: colorScheme.onSurfaceVariant,
        size: 20,
      ),
      suffixIcon: suffix,
      filled: true,
      fillColor: colorScheme.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colorScheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colorScheme.primary, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colorScheme.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colorScheme.error, width: 1.6),
      ),
    );
  }
}