import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:layatanahi_mobile/components/app_card.dart';
import 'package:layatanahi_mobile/components/section_header.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/services/app_date_formatter.dart';
import 'package:layatanahi_mobile/services/connected_account_service.dart';
import 'package:layatanahi_mobile/services/device_info_service.dart';
import 'package:layatanahi_mobile/services/passkey_service.dart';
import 'package:layatanahi_mobile/services/two_factor_service.dart';
import 'package:layatanahi_mobile/widgets/app_menu_tile.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';
import 'package:layatanahi_mobile/widgets/brand_logos.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// Comprehensive Security & Two-Factor Authentication (MFA) Management Page.
///
/// Features:
/// - Real-time 2FA / MFA status inspection from Laravel backend.
/// - Authenticator App setup with live QR code generation (`qr_flutter`) and manual secret key.
/// - Email OTP Two-Factor Authentication configuration and resend cooldown.
/// - Emergency Recovery Codes management & regeneration.
/// - Password verification dialogs for sensitive security operations.
/// - Change account password flow.
/// - Connected Accounts (Google & Facebook) linking and status.
/// - Passkeys & Biometrics management (WebAuthn / FIDO2).
/// - Active device session inspection & remote device revocation.
class SecuritySettingsPage extends StatefulWidget {
  const SecuritySettingsPage({super.key});

  @override
  State<SecuritySettingsPage> createState() => _SecuritySettingsPageState();
}

class _SecuritySettingsPageState extends State<SecuritySettingsPage> {
  static const Color brandColor = Colors.cyan;

  TwoFactorStatus _status = const TwoFactorStatus();
  List<DeviceSession> _devices = [];
  ConnectedAccountsStatus _connectedAccounts = const ConnectedAccountsStatus();
  List<PasskeyItem> _passkeys = [];
  bool _isLoading = true;
  bool _isActionLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSecurityData();
  }

  Future<void> _loadSecurityData() async {
    setState(() => _isLoading = true);
    try {
      final statusFuture = TwoFactorService.instance.getStatus();
      final devicesFuture = TwoFactorService.instance.getDevices();
      final connectedFuture = ConnectedAccountService.instance.getConnectedAccounts();
      final passkeysFuture = PasskeyService.instance.listPasskeys();

      final results = await Future.wait([statusFuture, devicesFuture, connectedFuture, passkeysFuture]);
      if (!mounted) return;

      setState(() {
        _status = results[0] as TwoFactorStatus;
        _devices = results[1] as List<DeviceSession>;
        _connectedAccounts = results[2] as ConnectedAccountsStatus;
        _passkeys = results[3] as List<PasskeyItem>;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      AppToast.error('Failed to load security settings: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // Authenticator App (TOTP) Setup Flow
  // ---------------------------------------------------------------------------
  Future<void> _setupAuthenticatorApp() async {
    setState(() => _isActionLoading = true);
    final setup = await TwoFactorService.instance.enableApp();
    if (!mounted) return;
    setState(() => _isActionLoading = false);

    if (setup == null) {
      AppToast.error('Could not initiate authenticator setup. Check server connection.');
      return;
    }

    final codeController = TextEditingController();
    bool isSubmitting = false;
    String? localError;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final isDark = Theme.of(ctx).brightness == Brightness.dark;
            final bg = isDark ? const Color(0xFF1B232D) : Colors.white;

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(ctx).size.height * 0.88,
                ),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                ),
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Handle bar
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: brandColor.withValues(alpha: 0.15),
                            child: const Icon(Icons.qr_code_2_rounded, color: brandColor, size: 22),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(
                              'Set Up Authenticator App',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => Navigator.of(ctx).pop(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '1. Scan this QR code in Google Authenticator, 1Password, Microsoft Authenticator, or Authy.',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // QR Code Container
                      Center(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.grey.shade300),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: QrImageView(
                            data: setup.qrCodeUrl,
                            version: QrVersions.auto,
                            size: 180.0,
                            backgroundColor: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Manual Entry Secret Key
                      Text(
                        'Or enter key manually:',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF24303F) : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isDark ? const Color(0xFF2C394A) : const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: SelectableText(
                                setup.manualEntryKey,
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  letterSpacing: 2,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.copy_rounded, size: 20, color: brandColor),
                              tooltip: 'Copy Key',
                              onPressed: () {
                                Clipboard.setData(ClipboardData(text: setup.secret));
                                AppToast.success('Secret key copied to clipboard!');
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      Text(
                        '2. Enter the 6-digit verification code generated by your app:',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),

                      TextField(
                        controller: codeController,
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(6),
                        ],
                        style: const TextStyle(
                          fontSize: 22,
                          letterSpacing: 6,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                        ),
                        decoration: InputDecoration(
                          hintText: '000000',
                          filled: true,
                          fillColor: isDark ? const Color(0xFF24303F) : const Color(0xFFF8FAFC),
                          contentPadding: const EdgeInsets.symmetric(vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: isDark ? const Color(0xFF2C394A) : const Color(0xFFCBD5E1),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: brandColor, width: 2),
                          ),
                        ),
                      ),

                      if (localError != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          localError!,
                          style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                          textAlign: TextAlign.center,
                        ),
                      ],

                      const SizedBox(height: 20),

                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: brandColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: isSubmitting
                            ? null
                            : () async {
                                final code = codeController.text.trim();
                                if (code.length != 6) {
                                  setModalState(() {
                                    localError = 'Please enter a valid 6-digit code.';
                                  });
                                  return;
                                }

                                setModalState(() {
                                  isSubmitting = true;
                                  localError = null;
                                });

                                final res = await TwoFactorService.instance.confirmApp(code);

                                if (!mounted || !ctx.mounted) return;
                                setModalState(() => isSubmitting = false);

                                if (res.isSuccess) {
                                  Navigator.of(ctx).pop();
                                  AppToast.success('Authenticator app configured successfully!');

                                  // Extract recovery codes if available
                                  List<String> recoveryCodes = [];
                                  if (res.data is Map && res.data['data'] is Map) {
                                    final list = res.data['data']['recovery_codes'] as List?;
                                    if (list != null) {
                                      recoveryCodes = list.map((e) => e.toString()).toList();
                                    }
                                  }

                                  if (recoveryCodes.isNotEmpty) {
                                    _showRecoveryCodesDialog(recoveryCodes);
                                  }
                                  _loadSecurityData();
                                } else {
                                  setModalState(() {
                                    localError = res.message ?? 'Invalid code. Please try again.';
                                  });
                                }
                              },
                        child: isSubmitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Text(
                                'Verify & Activate',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Email 2FA Setup Flow
  // ---------------------------------------------------------------------------
  Future<void> _setupEmailTwoFactor() async {
    setState(() => _isActionLoading = true);
    final initRes = await TwoFactorService.instance.enableEmail();
    if (!mounted) return;
    setState(() => _isActionLoading = false);

    if (!initRes.isSuccess) {
      AppToast.error(initRes.message ?? 'Failed to send verification email.');
      return;
    }

    final codeController = TextEditingController();
    bool isSubmitting = false;
    bool isResending = false;
    String? localError;
    int cooldown = 60;
    Timer? timer;

    void startTimer(void Function(void Function()) setModalState) {
      timer?.cancel();
      cooldown = 60;
      timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (cooldown <= 1) {
          t.cancel();
          setModalState(() => cooldown = 0);
        } else {
          setModalState(() => cooldown--);
        }
      });
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            timer ??= Timer.periodic(const Duration(seconds: 1), (t) {
              if (cooldown <= 1) {
                t.cancel();
                setModalState(() => cooldown = 0);
              } else {
                setModalState(() => cooldown--);
              }
            });

            final isDark = Theme.of(ctx).brightness == Brightness.dark;
            final bg = isDark ? const Color(0xFF1B232D) : Colors.white;

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                ),
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: brandColor.withValues(alpha: 0.15),
                          child: const Icon(Icons.mark_email_read_rounded, color: brandColor, size: 22),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Enable Email Verification',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => Navigator.of(ctx).pop(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      initRes.message ??
                          'A 6-digit verification code has been sent to your registered email address. Enter it below to activate Email 2FA.',
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 20),

                    TextField(
                      controller: codeController,
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6),
                      ],
                      style: const TextStyle(
                        fontSize: 22,
                        letterSpacing: 6,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'monospace',
                      ),
                      decoration: InputDecoration(
                        hintText: '000000',
                        filled: true,
                        fillColor: isDark ? const Color(0xFF24303F) : const Color(0xFFF8FAFC),
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: isDark ? const Color(0xFF2C394A) : const Color(0xFFCBD5E1),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: brandColor, width: 2),
                        ),
                      ),
                    ),

                    if (localError != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        localError!,
                        style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                    ],

                    const SizedBox(height: 8),
                    Center(
                      child: TextButton.icon(
                        onPressed: cooldown == 0 && !isResending
                            ? () async {
                                setModalState(() {
                                  isResending = true;
                                  localError = null;
                                });
                                final resendRes = await TwoFactorService.instance.enableEmail();
                                if (!mounted) return;
                                setModalState(() => isResending = false);
                                if (resendRes.isSuccess) {
                                  startTimer(setModalState);
                                  AppToast.success('New code sent to your email!');
                                } else {
                                  setModalState(() {
                                    localError = resendRes.message ?? 'Failed to resend email code.';
                                  });
                                }
                              }
                            : null,
                        icon: isResending
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(strokeWidth: 2, color: brandColor),
                              )
                            : const Icon(Icons.refresh_rounded, size: 16),
                        label: Text(
                          cooldown > 0 ? 'Resend Code (${cooldown}s)' : 'Resend Verification Code',
                          style: TextStyle(
                            fontSize: 12,
                            color: cooldown == 0 ? brandColor : Colors.grey,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: brandColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: isSubmitting
                          ? null
                          : () async {
                              final code = codeController.text.trim();
                              if (code.length != 6) {
                                setModalState(() {
                                  localError = 'Please enter a valid 6-digit code.';
                                });
                                return;
                              }

                              setModalState(() {
                                isSubmitting = true;
                                localError = null;
                              });

                              final res = await TwoFactorService.instance.confirmEmail(code);

                              if (!mounted || !ctx.mounted) return;
                              setModalState(() => isSubmitting = false);

                              if (res.isSuccess) {
                                Navigator.of(ctx).pop();
                                AppToast.success('Email two-factor authentication enabled!');
                                _loadSecurityData();
                              } else {
                                setModalState(() {
                                  localError = res.message ?? 'Invalid code. Please try again.';
                                });
                              }
                            },
                      child: isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Text(
                              'Verify & Activate',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    timer?.cancel();
  }

  // ---------------------------------------------------------------------------
  // Recovery Codes Management Flow
  // ---------------------------------------------------------------------------
  Future<void> _handleRecoveryCodes() async {
    final password = await _promptPassword(
      title: 'View Recovery Codes',
      message: 'Enter your account password to generate and view your emergency backup recovery codes.',
    );
    if (password == null || password.isEmpty) return;

    setState(() => _isActionLoading = true);
    final res = await TwoFactorService.instance.regenerateRecoveryCodes(password);
    if (!mounted) return;
    setState(() => _isActionLoading = false);

    if (res.isSuccess && res.data is Map && res.data['data'] is Map) {
      final list = res.data['data']['recovery_codes'] as List?;
      if (list != null && list.isNotEmpty) {
        final codes = list.map((e) => e.toString()).toList();
        _showRecoveryCodesDialog(codes);
        _loadSecurityData();
        return;
      }
    }

    AppToast.error(res.message ?? 'Failed to retrieve recovery codes.');
  }

  void _showRecoveryCodesDialog(List<String> codes) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;

        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Row(
            children: [
              const CircleAvatar(
                radius: 20,
                backgroundColor: Color(0x2600BCD4),
                child: Icon(Icons.key_rounded, color: brandColor, size: 22),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Emergency Recovery Codes',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 400,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.amber.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.amber.shade700.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.warning_amber_rounded, color: Colors.amber.shade800, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Save these codes in a secure password manager. Each code can only be used once if you lose your phone or 2FA device.',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? Colors.amber.shade200 : Colors.amber.shade900,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Grid of Recovery Codes
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1B232D) : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark ? const Color(0xFF2C394A) : const Color(0xFFE2E8F0),
                      ),
                    ),
                    child: Column(
                      children: List.generate(
                        (codes.length / 2).ceil(),
                        (rowIndex) {
                          final first = codes[rowIndex * 2];
                          final second = (rowIndex * 2 + 1 < codes.length)
                              ? codes[rowIndex * 2 + 1]
                              : '';
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Expanded(
                                  child: SelectableText(
                                    first,
                                    style: const TextStyle(
                                      fontFamily: 'monospace',
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ),
                                if (second.isNotEmpty)
                                  Expanded(
                                    child: SelectableText(
                                      second,
                                      style: const TextStyle(
                                        fontFamily: 'monospace',
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: brandColor,
                      side: const BorderSide(color: brandColor),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.copy_all_rounded, size: 18),
                    label: const Text('Copy All Codes to Clipboard'),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: codes.join('\n')));
                      AppToast.success('All 8 recovery codes copied to clipboard!');
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: brandColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Done, I Saved Them'),
            ),
          ],
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Disable 2FA Flow
  // ---------------------------------------------------------------------------
  Future<void> _disableTwoFactor() async {
    final password = await _promptPassword(
      title: 'Disable Two-Factor Authentication',
      message: 'Are you sure you want to disable 2FA? This will remove the extra layer of security from your account.',
      isDestructive: true,
      actionText: 'Disable 2FA',
    );
    if (password == null || password.isEmpty) return;

    setState(() => _isActionLoading = true);
    final res = await TwoFactorService.instance.disable(password);
    if (!mounted) return;
    setState(() => _isActionLoading = false);

    if (res.isSuccess) {
      AppToast.success('Two-factor authentication has been disabled.');
      _loadSecurityData();
    } else {
      AppToast.error(res.message ?? 'Failed to disable 2FA.');
    }
  }

  // ---------------------------------------------------------------------------
  // Change Password Flow
  // ---------------------------------------------------------------------------
  Future<void> _handleChangePassword() async {
    final currentPassController = TextEditingController();
    final newPassController = TextEditingController();
    final confirmPassController = TextEditingController();
    bool isSubmitting = false;
    String? errorText;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final isDark = Theme.of(ctx).brightness == Brightness.dark;
            final bg = isDark ? const Color(0xFF1B232D) : Colors.white;

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                ),
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      Row(
                        children: [
                          const CircleAvatar(
                            radius: 20,
                            backgroundColor: Color(0x2600BCD4),
                            child: Icon(Icons.lock_reset_rounded, color: brandColor, size: 22),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(
                              'Change Password',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => Navigator.of(ctx).pop(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      TextField(
                        controller: currentPassController,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: 'Current Password',
                          prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 14),

                      TextField(
                        controller: newPassController,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: 'New Password',
                          prefixIcon: const Icon(Icons.key_rounded, size: 20),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 14),

                      TextField(
                        controller: confirmPassController,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: 'Confirm New Password',
                          prefixIcon: const Icon(Icons.check_circle_outline_rounded, size: 20),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),

                      if (errorText != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          errorText!,
                          style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                        ),
                      ],

                      const SizedBox(height: 20),

                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: brandColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: isSubmitting
                            ? null
                            : () async {
                                final current = currentPassController.text;
                                final newP = newPassController.text;
                                final confirm = confirmPassController.text;

                                if (current.isEmpty || newP.isEmpty || confirm.isEmpty) {
                                  setModalState(() {
                                    errorText = 'All password fields are required.';
                                  });
                                  return;
                                }

                                if (newP != confirm) {
                                  setModalState(() {
                                    errorText = 'New passwords do not match.';
                                  });
                                  return;
                                }

                                if (newP.length < 8) {
                                  setModalState(() {
                                    errorText = 'Password must be at least 8 characters long.';
                                  });
                                  return;
                                }

                                setModalState(() {
                                  isSubmitting = true;
                                  errorText = null;
                                });

                                final res = await TwoFactorService.instance.updatePassword(
                                  currentPassword: current,
                                  newPassword: newP,
                                  confirmPassword: confirm,
                                );

                                if (!mounted || !ctx.mounted) return;
                                setModalState(() => isSubmitting = false);

                                if (res.isSuccess) {
                                  Navigator.of(ctx).pop();
                                  AppToast.success('Password updated successfully!');
                                  _loadSecurityData();
                                } else {
                                  setModalState(() {
                                    errorText = res.message ?? 'Failed to update password.';
                                  });
                                }
                              },
                        child: isSubmitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Text(
                                'Update Password',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Device Sessions Flow
  // ---------------------------------------------------------------------------
  Future<void> _revokeDeviceSession(DeviceSession dev) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(dev.isWeb ? 'Revoke Web Session?' : 'Revoke Mobile Session?'),
        content: Text(
          'Are you sure you want to log out ${dev.deviceName}? This session will be terminated immediately.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Revoke Session'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isActionLoading = true);
    final res = await TwoFactorService.instance.revokeDevice(dev.id);
    if (!mounted) return;
    setState(() => _isActionLoading = false);

    if (res.isSuccess) {
      AppToast.success('Session revoked successfully.');
      _loadSecurityData();
    } else {
      AppToast.error(res.message ?? 'Failed to revoke session.');
    }
  }

  Future<void> _revokeOtherSessions() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Log Out Other Devices & Browsers?'),
        content: const Text(
          'This will revoke all active mobile tokens and web browser sessions except for this device. Any other phones or computers will be required to log in again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Log Out Other Devices'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isActionLoading = true);
    final res = await TwoFactorService.instance.revokeOtherDevices();
    if (!mounted) return;
    setState(() => _isActionLoading = false);

    if (res.isSuccess) {
      AppToast.success('All other device sessions have been revoked.');
      _loadSecurityData();
    } else {
      AppToast.error(res.message ?? 'Failed to revoke device sessions.');
    }
  }

  // ---------------------------------------------------------------------------
  // Connected Accounts Flow (Google & Facebook)
  // ---------------------------------------------------------------------------
  Future<void> _handleConnectGoogle() async {
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            GoogleLogo(size: 24),
            SizedBox(width: 10),
            Text('Connect Google'),
          ],
        ),
        content: const Text(
          'Link your Google account to Layatanahi for seamless one-tap sign-in.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop('token'),
            child: const Text('Custom Token'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: brandColor,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop('auto'),
            icon: const Icon(Icons.link_rounded, size: 18),
            label: const Text('Connect with Google'),
          ),
        ],
      ),
    );

    if (choice == null || !mounted) return;

    String? customToken;
    if (choice == 'token') {
      final ctrl = TextEditingController();
      final entered = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Google ID Token'),
          content: TextField(
            controller: ctrl,
            decoration: const InputDecoration(
              labelText: 'Enter Google ID Token',
              hintText: 'Paste JWT id_token here',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Submit'),
            ),
          ],
        ),
      );
      if (entered != true || ctrl.text.trim().isEmpty) return;
      customToken = ctrl.text.trim();
    }

    setState(() => _isActionLoading = true);
    final res = await ConnectedAccountService.instance.connectGoogle(
      idToken: customToken,
    );
    if (!mounted) return;
    setState(() => _isActionLoading = false);

    if (res.isSuccess) {
      AppToast.success('Google account connected successfully.');
      _loadSecurityData();
    } else if (res.statusCode == 409) {
      AppToast.error('This Google account is already connected to another user.');
    } else {
      AppToast.error(res.message ?? 'Failed to connect Google account.');
    }
  }

  Future<void> _handleConnectFacebook() async {
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            FacebookLogo(size: 24),
            SizedBox(width: 10),
            Text('Connect Facebook'),
          ],
        ),
        content: const Text(
          'Link your Facebook account to Layatanahi for seamless one-tap sign-in.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop('token'),
            child: const Text('Custom Token'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1877F2),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop('auto'),
            icon: const Icon(Icons.link_rounded, size: 18),
            label: const Text('Connect with Facebook'),
          ),
        ],
      ),
    );

    if (choice == null || !mounted) return;

    String? customToken;
    if (choice == 'token') {
      final ctrl = TextEditingController();
      final entered = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Facebook Access Token'),
          content: TextField(
            controller: ctrl,
            decoration: const InputDecoration(
              labelText: 'Enter Facebook Access Token',
              hintText: 'Paste OAuth access token here',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Submit'),
            ),
          ],
        ),
      );
      if (entered != true || ctrl.text.trim().isEmpty) return;
      customToken = ctrl.text.trim();
    }

    setState(() => _isActionLoading = true);
    final res = await ConnectedAccountService.instance.connectFacebook(
      token: customToken,
    );
    if (!mounted) return;
    setState(() => _isActionLoading = false);

    if (res.isSuccess) {
      AppToast.success('Facebook account connected successfully.');
      _loadSecurityData();
    } else if (res.statusCode == 409) {
      AppToast.error('This Facebook account is already connected to another user.');
    } else {
      AppToast.error(res.message ?? 'Failed to connect Facebook account.');
    }
  }

  // ---------------------------------------------------------------------------
  // Passkeys & Biometrics Management
  // ---------------------------------------------------------------------------
  Future<void> _handleRegisterPasskey() async {
    final defaultDeviceName = await DeviceInfoService.instance.getDefaultPasskeyName();
    final nameController = TextEditingController(text: defaultDeviceName);
    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.fingerprint_rounded, color: brandColor, size: 28),
              SizedBox(width: 10),
              Text('Register Passkey'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Create a passkey on this device using your screen lock (Fingerprint, Face ID, or PIN) for fast, secure passwordless login.',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'Passkey / Device Name',
                  hintText: 'e.g. My Phone Fingerprint',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.badge_rounded, color: brandColor),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: brandColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Create Passkey'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    setState(() => _isActionLoading = true);
    try {
      final res = await PasskeyService.instance.registerPasskey(
        name: nameController.text.trim().isNotEmpty ? nameController.text.trim() : 'Mobile Passkey',
      );
      if (!mounted) return;
      setState(() => _isActionLoading = false);

      if (res.isSuccess) {
        AppToast.success(res.message ?? 'Passkey registered successfully!');
        _loadSecurityData();
      } else {
        AppToast.error(res.message ?? 'Failed to register passkey.');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isActionLoading = false);
        AppToast.error('Passkey registration error: $e');
      }
    }
  }

  Future<void> _handleDeletePasskey(PasskeyItem passkey) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Passkey'),
        content: Text('Are you sure you want to remove the passkey "${passkey.name}"? You will no longer be able to use it to sign in.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isActionLoading = true);
    try {
      final res = await PasskeyService.instance.deletePasskey(passkey.id);
      if (!mounted) return;
      setState(() => _isActionLoading = false);

      if (res.isSuccess) {
        AppToast.success(res.message ?? 'Passkey removed.');
        _loadSecurityData();
      } else {
        AppToast.error(res.message ?? 'Failed to delete passkey.');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isActionLoading = false);
        AppToast.error('Error removing passkey: $e');
      }
    }
  }

  Widget _buildPasskeysSection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Passkeys & Biometrics',
          subtitle: 'Sign in instantly with your fingerprint, face, or screen lock',
          isCategoryDivider: true,
          brandColor: brandColor,
          padding: const EdgeInsets.symmetric(horizontal: 20),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AppMenuTile(
            icon: Icons.fingerprint_rounded,
            title: 'Add a Passkey',
            subtitle: 'Register biometric credential on this device',
            brandColor: brandColor,
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: brandColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add, size: 16, color: brandColor),
                  SizedBox(width: 4),
                  Text(
                    'Add',
                    style: TextStyle(
                      color: brandColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            onTap: _handleRegisterPasskey,
          ),
        ),
        const SizedBox(height: 8),
        if (_passkeys.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Text(
              'No passkeys registered yet. Add a passkey to sign in without entering your password.',
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
              ),
            ),
          )
        else ...[
          ..._passkeys.map(
            (pk) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: brandColor.withValues(alpha: 0.15),
                      child: const Icon(Icons.key_rounded, size: 18, color: brandColor),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pk.name,
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            pk.lastUsedAt != null
                                ? 'Last used: ${AppDateFormatter.formatDateTime(pk.lastUsedAt)}'
                                : (pk.createdAt != null
                                    ? 'Created: ${AppDateFormatter.formatDateTime(pk.createdAt)}'
                                    : 'Registered Passkey'),
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 20),
                      tooltip: 'Remove Passkey',
                      onPressed: () => _handleDeletePasskey(pk),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildConnectedAccountsSection(bool isDark) {
    final isGoogleConnected = _connectedAccounts.isGoogleConnected;
    final isFacebookConnected = _connectedAccounts.isFacebookConnected;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Connected Accounts',
          subtitle: 'Link third-party accounts for faster one-tap sign-in',
          isCategoryDivider: true,
          brandColor: brandColor,
          padding: const EdgeInsets.symmetric(horizontal: 20),
        ),
        const SizedBox(height: 8),

        // Google Account Card
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                  child: const GoogleLogo(size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Google',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                          if (!isGoogleConnected) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.grey.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'Not connected',
                                style: TextStyle(
                                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isGoogleConnected
                            ? 'Linked securely to your account for fast 1-tap sign-in'
                            : 'Link your Google account for faster login',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isGoogleConnected)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle_rounded, size: 14, color: Colors.green),
                        SizedBox(width: 4),
                        Text(
                          'Connected',
                          style: TextStyle(
                            color: Colors.green,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ElevatedButton(
                    key: const ValueKey('connect_google_button'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: brandColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                    onPressed: _isActionLoading ? null : _handleConnectGoogle,
                    child: const Text('Connect', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  ),
              ],
            ),
          ),
        ),

        // Facebook Account Card
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                  child: const FacebookLogo(size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Facebook',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                          if (!isFacebookConnected) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.grey.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'Not connected',
                                style: TextStyle(
                                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isFacebookConnected
                            ? 'Linked securely to your account for fast 1-tap sign-in'
                            : 'Link your Facebook account for faster login',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isFacebookConnected)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle_rounded, size: 14, color: Colors.green),
                        SizedBox(width: 4),
                        Text(
                          'Connected',
                          style: TextStyle(
                            color: Colors.green,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ElevatedButton(
                    key: const ValueKey('connect_facebook_button'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1877F2),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                    onPressed: _isActionLoading ? null : _handleConnectFacebook,
                    child: const Text('Connect', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Generic Password Confirmation Prompt
  // ---------------------------------------------------------------------------
  Future<String?> _promptPassword({
    required String title,
    required String message,
    bool isDestructive = false,
    String? actionText,
  }) async {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(
              isDestructive ? Icons.warning_amber_rounded : Icons.lock_outline_rounded,
              color: isDestructive ? Colors.redAccent : brandColor,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message, style: const TextStyle(fontSize: 13, height: 1.3)),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              obscureText: true,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'Account Password',
                prefixIcon: const Icon(Icons.key_rounded, size: 20),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(null),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isDestructive ? Colors.redAccent : brandColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => Navigator.of(ctx).pop(controller.text),
            child: Text(actionText ?? 'Confirm'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(isRtl ? Icons.arrow_forward : Icons.arrow_back),
          tooltip: l10n?.back ?? 'Back',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          l10n?.security ?? 'Security & 2FA',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (_isActionLoading)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: brandColor),
                ),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              tooltip: 'Refresh',
              onPressed: _loadSecurityData,
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: brandColor))
          : RefreshIndicator(
              color: brandColor,
              onRefresh: _loadSecurityData,
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 16),
                children: [
                  // -----------------------------------------------------------
                  // Master 2FA Status Card
                  // -----------------------------------------------------------
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: AppCard(
                      padding: const EdgeInsets.all(20),
                      color: _status.enabled
                          ? (_status.hasApp && _status.hasEmail
                              ? brandColor.withValues(alpha: 0.1)
                              : Colors.green.withValues(alpha: 0.08))
                          : (isDark ? const Color(0xFF1B232D) : Colors.white),
                      borderColor: _status.enabled
                          ? brandColor.withValues(alpha: 0.4)
                          : (isDark ? const Color(0xFF2C394A) : Colors.grey.shade300),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 26,
                            backgroundColor: _status.enabled
                                ? brandColor.withValues(alpha: 0.2)
                                : Colors.amber.withValues(alpha: 0.15),
                            child: Icon(
                              _status.enabled
                                  ? Icons.verified_user_rounded
                                  : Icons.shield_outlined,
                              color: _status.enabled ? brandColor : Colors.amber.shade700,
                              size: 30,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        _status.enabled
                                            ? (l10n?.twoFactorStatusActive ?? 'Two-Factor Auth is Active')
                                            : (l10n?.twoFactorStatusInactive ?? 'Two-Factor Auth is Off'),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: _status.enabled
                                            ? Colors.green.withValues(alpha: 0.2)
                                            : Colors.amber.withValues(alpha: 0.2),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        _status.enabled ? 'ACTIVE' : 'INACTIVE',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: _status.enabled
                                              ? Colors.green.shade700
                                              : Colors.amber.shade800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _status.enabled
                                      ? 'Your account requires an extra verification step during sign-in using your configured MFA methods.'
                                      : 'Add an extra layer of defense by requiring a verification code in addition to your password.',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                                    height: 1.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // -----------------------------------------------------------
                  // Section: Two-Factor Authentication Methods
                  // -----------------------------------------------------------
                  SectionHeader(
                    title: l10n?.twoFactorAuthentication ?? 'Two-Factor Authentication (2FA)',
                    isCategoryDivider: true,
                    brandColor: brandColor,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                  ),
                  const SizedBox(height: 8),

                  // Method 1: Authenticator App (TOTP)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: AppMenuTile(
                      icon: Icons.phonelink_lock_rounded,
                      title: l10n?.authenticatorApp ?? 'Authenticator App (TOTP)',
                      subtitle: _status.hasApp
                          ? 'Active • Google Authenticator / 1Password'
                          : (l10n?.authenticatorAppDesc ?? 'Generate secure codes on your phone'),
                      brandColor: brandColor,
                      trailing: _status.hasApp
                          ? Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.green.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.check_circle_rounded, size: 14, color: Colors.green),
                                  SizedBox(width: 4),
                                  Text(
                                    'Active',
                                    style: TextStyle(
                                      color: Colors.green,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: brandColor,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                              ),
                              onPressed: _setupAuthenticatorApp,
                              child: const Text('Setup', style: TextStyle(fontWeight: FontWeight.bold)),
                            ),
                      onTap: _setupAuthenticatorApp,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Method 2: Email Verification Codes
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: AppMenuTile(
                      icon: Icons.mark_email_read_rounded,
                      title: l10n?.emailOtp ?? 'Email Verification Codes',
                      subtitle: _status.hasEmail
                          ? 'Active • One-time codes sent to your email'
                          : (l10n?.emailOtpDesc ?? 'Receive one-time security codes via email'),
                      brandColor: brandColor,
                      trailing: _status.hasEmail
                          ? Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.green.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.check_circle_rounded, size: 14, color: Colors.green),
                                  SizedBox(width: 4),
                                  Text(
                                    'Active',
                                    style: TextStyle(
                                      color: Colors.green,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: brandColor,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                              ),
                              onPressed: _setupEmailTwoFactor,
                              child: const Text('Enable', style: TextStyle(fontWeight: FontWeight.bold)),
                            ),
                      onTap: _setupEmailTwoFactor,
                    ),
                  ),

                  // Method 3: Recovery Codes (if 2FA is active)
                  if (_status.enabled) ...[
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: AppMenuTile(
                        icon: Icons.key_rounded,
                        title: l10n?.recoveryCodes ?? 'Emergency Recovery Codes',
                        subtitle: l10n?.recoveryCodesDesc ??
                            'Backup codes to access your account if you lose your phone',
                        brandColor: brandColor,
                        onTap: _handleRecoveryCodes,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Turn off 2FA
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.redAccent,
                          side: const BorderSide(color: Colors.redAccent),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        icon: const Icon(Icons.lock_open_rounded, size: 18),
                        label: Text(
                          l10n?.disableTwoFactor ?? 'Disable Two-Factor Authentication',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        onPressed: _disableTwoFactor,
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // -----------------------------------------------------------
                  // Section: Passkeys & Biometrics
                  // -----------------------------------------------------------
                  _buildPasskeysSection(isDark),

                  const SizedBox(height: 24),

                  // -----------------------------------------------------------
                  // Section: Password & Login Security
                  // -----------------------------------------------------------
                  SectionHeader(
                    title: 'Password Security',
                    isCategoryDivider: true,
                    brandColor: brandColor,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                  ),
                  const SizedBox(height: 8),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: AppMenuTile(
                      icon: Icons.lock_reset_rounded,
                      title: l10n?.changePassword ?? 'Change Password',
                      subtitle: l10n?.changePasswordSubtitle ?? 'Update your account password regularly',
                      brandColor: brandColor,
                      onTap: _handleChangePassword,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // -----------------------------------------------------------
                  // Section: Connected Accounts (Google & Facebook)
                  // -----------------------------------------------------------
                  _buildConnectedAccountsSection(isDark),

                  const SizedBox(height: 24),

                  // -----------------------------------------------------------
                  // Section: Active Devices & Sessions
                  // -----------------------------------------------------------
                  SectionHeader(
                    title: l10n?.activeDevices ?? 'Active Devices & Sessions',
                    isCategoryDivider: true,
                    brandColor: brandColor,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                  ),
                  const SizedBox(height: 8),

                  if (_devices.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      child: Text(
                        'No other active device sessions found.',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                        ),
                      ),
                    )
                  else ...[
                    ..._devices.map(
                      (dev) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: AppCard(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 18,
                                backgroundColor: dev.isCurrent
                                    ? brandColor.withValues(alpha: 0.15)
                                    : (dev.isWeb
                                        ? Colors.blue.withValues(alpha: 0.15)
                                        : Colors.teal.withValues(alpha: 0.15)),
                                child: Icon(
                                  dev.isWeb
                                      ? (dev.isDesktop
                                          ? Icons.desktop_windows_rounded
                                          : Icons.laptop_chromebook_rounded)
                                      : Icons.smartphone_rounded,
                                  size: 18,
                                  color: dev.isCurrent
                                      ? brandColor
                                      : (dev.isWeb ? Colors.blue.shade600 : Colors.teal.shade600),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            dev.deviceName,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        // Type Badge (WEB vs MOBILE)
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                          decoration: BoxDecoration(
                                            color: dev.isWeb
                                                ? Colors.blue.withValues(alpha: 0.15)
                                                : Colors.teal.withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(4),
                                            border: Border.all(
                                              color: dev.isWeb
                                                  ? Colors.blue.withValues(alpha: 0.3)
                                                  : Colors.teal.withValues(alpha: 0.3),
                                            ),
                                          ),
                                          child: Text(
                                            dev.platformBadge,
                                            style: TextStyle(
                                              color: dev.isWeb ? Colors.blue.shade700 : Colors.teal.shade700,
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                        ),
                                        if (dev.isCurrent) ...[
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: brandColor.withValues(alpha: 0.15),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: const Text(
                                              'THIS DEVICE',
                                              style: TextStyle(
                                                color: brandColor,
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    if (dev.location != null || dev.ipAddress != null)
                                      Text(
                                        [
                                          if (dev.location != null && dev.location!.isNotEmpty) dev.location!,
                                          if (dev.ipAddress != null && dev.ipAddress!.isNotEmpty) 'IP: ${dev.ipAddress}',
                                        ].join(' • '),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: isDark ? Colors.grey.shade400 : Colors.grey.shade700,
                                        ),
                                      ),
                                    const SizedBox(height: 1),
                                    Text(
                                      dev.lastUsedAt != null
                                          ? 'Last active: ${AppDateFormatter.formatDateTime(dev.lastUsedAt, relativeIfRecent: true)}'
                                          : (dev.createdAt != null
                                              ? 'Created: ${AppDateFormatter.formatDateTime(dev.createdAt)}'
                                              : 'Recently active'),
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: isDark ? Colors.grey.shade500 : Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (!dev.isCurrent)
                                IconButton(
                                  icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 20),
                                  tooltip: 'Revoke session',
                                  onPressed: () => _revokeDeviceSession(dev),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),

                    if (_devices.any((d) => !d.isCurrent))
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: TextButton.icon(
                          onPressed: _revokeOtherSessions,
                          icon: const Icon(Icons.logout_rounded, size: 16, color: Colors.redAccent),
                          label: Text(
                            l10n?.revokeAllOtherSessions ?? 'Log Out All Other Devices',
                            style: const TextStyle(
                              color: Colors.redAccent,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],

                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }
}
