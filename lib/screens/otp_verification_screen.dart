import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../mock/mock_data.dart';
import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({
    super.key,
    required this.phone,
    this.codeLength = 6,
    this.showDemoHint = true,
  });

  final String phone;
  final int codeLength;
  final bool showDemoHint;

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final _codeController = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _codeController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _submitCode(bool isAr) async {
    final code = _codeController.text.trim();
    final auth = context.read<AuthProvider>();

    if (code.length < widget.codeLength) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isAr
                ? 'أدخل الرمز المكون من ${widget.codeLength} أرقام'
                : 'Enter the ${widget.codeLength}-digit code',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    FocusScope.of(context).unfocus();
    final verified = await auth.verifyOtp(widget.phone, code);
    if (!mounted) return;

    if (verified) {
      Navigator.pop(context, true);
    }
  }

  Future<void> _resendCode(bool isAr) async {
    final auth = context.read<AuthProvider>();
    final sent = await auth.sendOtp(widget.phone);
    if (!mounted || !sent) return;

    _codeController.clear();
    _focusNode.requestFocus();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isAr ? 'تم إعادة إرسال رمز التحقق' : 'Verification code resent',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final auth = context.watch<AuthProvider>();
    final lang = context.watch<LanguageProvider>();
    final isAr = lang.isArabic;

    final code = _codeController.text;
    final canResend = auth.resendSecondsLeft == 0 && !auth.isSendingOtp;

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
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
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
                      IconButton(
                        onPressed: () {
                          auth.resetOtpState();
                          Navigator.pop(context, false);
                        },
                        icon: Icon(
                          isAr
                              ? Icons.arrow_forward_rounded
                              : Icons.arrow_back_rounded,
                          color: Colors.white,
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.16),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        isAr ? 'تأكيد رقم الهاتف' : 'Verify Phone Number',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isAr
                            ? 'أدخل الرمز المرسل إلى الرقم:'
                            : 'Enter the code sent to:',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          widget.phone,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                          ),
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: GestureDetector(
                                onTap: () => _focusNode.requestFocus(),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                      children: List.generate(widget.codeLength,
                                              (index) {
                                            final char = index < code.length
                                                ? code[index]
                                                : '';
                                            final isActive =
                                                _focusNode.hasFocus &&
                                                    (index == code.length ||
                                                        (code.length ==
                                                            widget.codeLength &&
                                                            index ==
                                                                widget.codeLength -
                                                                    1));

                                            return Container(
                                              width: 46,
                                              height: 54,
                                              alignment: Alignment.center,
                                              decoration: BoxDecoration(
                                                color: colorScheme.surfaceContainerLowest,
                                                borderRadius:
                                                BorderRadius.circular(14),
                                                border: Border.all(
                                                  color: isActive
                                                      ? colorScheme.primary
                                                      : colorScheme.outlineVariant,
                                                  width: isActive ? 1.8 : 1,
                                                ),
                                              ),
                                              child: Text(
                                                char,
                                                style: TextStyle(
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.w800,
                                                  color: colorScheme.onSurface,
                                                ),
                                              ),
                                            );
                                          }),
                                    ),
                                    Opacity(
                                      opacity: 0,
                                      child: TextField(
                                        controller: _codeController,
                                        focusNode: _focusNode,
                                        keyboardType: TextInputType.number,
                                        autofillHints: const [
                                          AutofillHints.oneTimeCode,
                                        ],
                                        inputFormatters: [
                                          FilteringTextInputFormatter.digitsOnly,
                                          LengthLimitingTextInputFormatter(
                                            widget.codeLength,
                                          ),
                                        ],
                                        onChanged: (_) => setState(() {}),
                                        onSubmitted: (_) => _submitCode(isAr),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (widget.showDemoHint) ...[
                              const SizedBox(height: 14),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: colorScheme.primaryContainer
                                      .withValues(alpha: 0.45),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  isAr
                                      ? 'رمز الاختبار التجريبي: ${MockData.demoOtpCode}'
                                      : 'Demo test code: ${MockData.demoOtpCode}',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: colorScheme.onSurface,
                                  ),
                                ),
                              ),
                            ],
                            if (auth.otpError != null) ...[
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
                                    color: colorScheme.error.withValues(alpha: 0.4),
                                  ),
                                ),
                                child: Text(
                                  auth.otpError!,
                                  style: TextStyle(
                                    color: colorScheme.onErrorContainer,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 20),
                            SizedBox(
                              height: 50,
                              child: FilledButton(
                                onPressed: auth.isVerifyingOtp
                                    ? null
                                    : () => _submitCode(isAr),
                                style: FilledButton.styleFrom(
                                  backgroundColor: colorScheme.primary,
                                  foregroundColor: colorScheme.onPrimary,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: auth.isVerifyingOtp
                                    ? SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.4,
                                    color: colorScheme.onPrimary,
                                  ),
                                )
                                    : Text(
                                  isAr ? 'تحقق من الرمز' : 'Verify Code',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextButton(
                              onPressed:
                              canResend ? () => _resendCode(isAr) : null,
                              child: auth.isSendingOtp
                                  ? Text(
                                isAr
                                    ? 'جاري الإرسال...'
                                    : 'Sending...',
                              )
                                  : Text(
                                auth.resendSecondsLeft > 0
                                    ? (isAr
                                    ? 'إعادة الإرسال خلال ${auth.resendSecondsLeft} ثانية'
                                    : 'Resend in ${auth.resendSecondsLeft}s')
                                    : (isAr
                                    ? 'إعادة إرسال الرمز'
                                    : 'Resend Code'),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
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
            ],
          ),
        ),
      ),
    );
  }
}