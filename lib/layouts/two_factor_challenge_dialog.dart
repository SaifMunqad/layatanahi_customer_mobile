import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/services/two_factor_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Interactive challenge dialog presented during login when an account has
/// Two-Factor Authentication (2FA / MFA) enabled.
///
/// Features:
/// - Supports verification via Authenticator App (TOTP), Email OTP, and Recovery Codes.
/// - Dynamic method switching between Authenticator App, Email OTP, and Recovery Code.
/// - Resend email code timer with automatic countdown.
/// - Returns [LoginResult] on successful verification or null on cancellation.
class TwoFactorChallengeDialog extends StatefulWidget {
  final String challengeToken;
  final List<String> availableMethods;
  final String? initialMessage;

  const TwoFactorChallengeDialog({
    super.key,
    required this.challengeToken,
    required this.availableMethods,
    this.initialMessage,
  });

  /// Helper to display the dialog as a modal bottom sheet or dialog.
  static Future<LoginResult?> show(
    BuildContext context, {
    required String challengeToken,
    required List<String> availableMethods,
    String? initialMessage,
  }) {
    return showDialog<LoginResult>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => TwoFactorChallengeDialog(
        challengeToken: challengeToken,
        availableMethods: availableMethods,
        initialMessage: initialMessage,
      ),
    );
  }

  @override
  State<TwoFactorChallengeDialog> createState() => _TwoFactorChallengeDialogState();
}

class _TwoFactorChallengeDialogState extends State<TwoFactorChallengeDialog> {
  static const Color brandColor = Colors.cyan;

  late String _activeMethod; // 'app', 'email', 'recovery'
  final _codeController = TextEditingController();
  final _focusNode = FocusNode();

  bool _isSubmitting = false;
  bool _isResending = false;
  String? _errorMessage;

  // Resend cooldown timer for email OTP
  int _resendCooldown = 60;
  Timer? _cooldownTimer;

  @override
  void initState() {
    super.initState();
    // Default to app if available, else email, else fallback
    if (widget.availableMethods.contains('app')) {
      _activeMethod = 'app';
    } else if (widget.availableMethods.contains('email')) {
      _activeMethod = 'email';
      _startCooldown();
    } else {
      _activeMethod = widget.availableMethods.isNotEmpty
          ? widget.availableMethods.first
          : 'app';
    }

    _codeController.addListener(() {
      if (_errorMessage != null) {
        setState(() => _errorMessage = null);
      }
      // Auto-submit 6 digits if TOTP or Email
      if (_activeMethod != 'recovery' && _codeController.text.trim().length == 6 && !_isSubmitting) {
        _verifyCode();
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  void _startCooldown() {
    _cooldownTimer?.cancel();
    _resendCooldown = 60;
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendCooldown <= 1) {
        timer.cancel();
        setState(() => _resendCooldown = 0);
      } else {
        setState(() => _resendCooldown--);
      }
    });
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _codeController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _resendEmailCode() async {
    if (_resendCooldown > 0 || _isResending) return;
    setState(() {
      _isResending = true;
      _errorMessage = null;
    });

    final res = await TwoFactorService.instance.resendEmailCode(widget.challengeToken);

    if (!mounted) return;
    setState(() => _isResending = false);

    if (res.isSuccess) {
      _startCooldown();
      AppToast.success(res.message ?? 'A new verification code has been sent to your email.');
    } else {
      setState(() => _errorMessage = res.message ?? 'Failed to resend code.');
    }
  }

  Future<void> _verifyCode() async {
    final input = _codeController.text.trim();
    if (input.isEmpty) {
      setState(() => _errorMessage = 'Please enter your verification code.');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final LoginResult result;
    if (_activeMethod == 'recovery') {
      result = await TwoFactorService.instance.verifyChallenge(
        challengeToken: widget.challengeToken,
        recoveryCode: input,
      );
    } else {
      result = await TwoFactorService.instance.verifyChallenge(
        challengeToken: widget.challengeToken,
        code: input,
        type: _activeMethod,
      );
    }

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result.isSuccess && result.token != null) {
      Navigator.of(context).pop(result);
    } else {
      setState(() {
        _errorMessage = result.message ?? 'Invalid verification code. Please try again.';
      });
      _codeController.clear();
      _focusNode.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasMultipleMethods = widget.availableMethods.length > 1;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      title: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: brandColor.withValues(alpha: 0.15),
            child: const Icon(Icons.verified_user_rounded, color: brandColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l10n?.twoFactorAuthentication ?? 'Two-Factor Authentication',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 380,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _activeMethod == 'recovery'
                    ? 'Enter one of your 10-character emergency backup recovery codes.'
                    : _activeMethod == 'email'
                        ? 'A 6-digit verification code was sent to your registered email address.'
                        : 'Enter the 6-digit code from your authenticator app (Google Authenticator, Microsoft Authenticator, Authy, etc.).',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),

              // Method Switcher (if user has both app and email enabled)
              if (hasMultipleMethods && _activeMethod != 'recovery') ...[
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E2836) : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      if (widget.availableMethods.contains('app'))
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                _activeMethod = 'app';
                                _errorMessage = null;
                                _codeController.clear();
                              });
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: _activeMethod == 'app'
                                    ? (isDark ? const Color(0xFF2C394A) : Colors.white)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: _activeMethod == 'app'
                                    ? [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.05),
                                          blurRadius: 4,
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.phonelink_lock_rounded,
                                    size: 16,
                                    color: _activeMethod == 'app' ? brandColor : Colors.grey,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'App Code',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: _activeMethod == 'app'
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                      color: _activeMethod == 'app'
                                          ? (isDark ? Colors.white : Colors.black87)
                                          : Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      if (widget.availableMethods.contains('email'))
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                _activeMethod = 'email';
                                _errorMessage = null;
                                _codeController.clear();
                              });
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: _activeMethod == 'email'
                                    ? (isDark ? const Color(0xFF2C394A) : Colors.white)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: _activeMethod == 'email'
                                    ? [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.05),
                                          blurRadius: 4,
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.email_outlined,
                                    size: 16,
                                    color: _activeMethod == 'email' ? brandColor : Colors.grey,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Email OTP',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: _activeMethod == 'email'
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                      color: _activeMethod == 'email'
                                          ? (isDark ? Colors.white : Colors.black87)
                                          : Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Verification Code Input Field
              TextField(
                controller: _codeController,
                focusNode: _focusNode,
                textAlign: TextAlign.center,
                autofocus: true,
                style: const TextStyle(
                  fontSize: 22,
                  letterSpacing: 6,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'monospace',
                ),
                keyboardType: _activeMethod == 'recovery'
                    ? TextInputType.text
                    : TextInputType.number,
                inputFormatters: _activeMethod == 'recovery'
                    ? [
                        FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\-]')),
                        LengthLimitingTextInputFormatter(25),
                      ]
                    : [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6),
                      ],
                decoration: InputDecoration(
                  hintText: _activeMethod == 'recovery' ? 'XXXXX-XXXXX' : '000000',
                  hintStyle: TextStyle(
                    color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
                    letterSpacing: 4,
                  ),
                  filled: true,
                  fillColor: isDark ? const Color(0xFF1B232D) : const Color(0xFFF8FAFC),
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: isDark ? const Color(0xFF2C394A) : const Color(0xFFCBD5E1),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: brandColor, width: 2),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Colors.redAccent),
                  ),
                ),
                onSubmitted: (_) => _verifyCode(),
              ),

              if (_errorMessage != null) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 16),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ],

              // Email OTP Resend Button
              if (_activeMethod == 'email') ...[
                const SizedBox(height: 10),
                Center(
                  child: TextButton.icon(
                    onPressed: _resendCooldown == 0 && !_isResending ? _resendEmailCode : null,
                    icon: _isResending
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2, color: brandColor),
                          )
                        : const Icon(Icons.refresh_rounded, size: 16),
                    label: Text(
                      _resendCooldown > 0
                          ? 'Resend Code ($_resendCooldown s)'
                          : 'Resend Verification Code',
                      style: TextStyle(
                        fontSize: 12,
                        color: _resendCooldown == 0 ? brandColor : Colors.grey,
                      ),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 12),

              // Recovery Code Link Toggle
              Center(
                child: TextButton(
                  onPressed: () {
                    setState(() {
                      if (_activeMethod == 'recovery') {
                        _activeMethod = widget.availableMethods.contains('app')
                            ? 'app'
                            : 'email';
                      } else {
                        _activeMethod = 'recovery';
                      }
                      _errorMessage = null;
                      _codeController.clear();
                    });
                  },
                  child: Text(
                    _activeMethod == 'recovery'
                        ? 'Back to regular 2FA verification'
                        : 'Lost access to device? Use a recovery code',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
          child: Text(l10n?.cancel ?? 'Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: brandColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: _isSubmitting ? null : _verifyCode,
          child: _isSubmitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : Text(
                  l10n?.verifyAndContinue ?? 'Verify & Sign In',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
        ),
      ],
    );
  }
}
