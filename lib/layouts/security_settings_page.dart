import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:layatanahi_auth_kit/layatanahi_auth_kit.dart';
import 'package:layatanahi_mobile/components/section_header.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/services/app_date_formatter.dart';
import 'package:layatanahi_mobile/services/connected_account_service.dart';
import 'package:layatanahi_mobile/services/mobile_auth_adapter.dart';
import 'package:layatanahi_mobile/services/passkey_service.dart';
import 'package:layatanahi_mobile/services/two_factor_service.dart';
import 'package:layatanahi_mobile/widgets/app_menu_tile.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';
import 'package:layatanahi_mobile/widgets/brand_logos.dart';

/// Comprehensive Security & Two-Factor Authentication (MFA) Management Page.
///
/// Uses shared UI primitives from `layatanahi_auth_kit` (`SharedTwoFactorStatusCard`,
/// `SharedTotpSetupContent`, `SharedEmailTwoFactorSetupContent`, `SharedRecoveryCodesDialog`,
/// `SharedChangePasswordContent`, `SharedRegisterPasskeyDialog`, `SharedPasswordPromptDialog`,
/// `SharedPasskeyCard`, `SharedDeviceSessionCard`, `SharedConnectedAccountCard`, and
/// `SharedOAuthTokenPromptDialog`).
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
      final connectedFuture =
          ConnectedAccountService.instance.getConnectedAccounts();
      final passkeysFuture = PasskeyService.instance.listPasskeys();

      final results = await Future.wait([
        statusFuture,
        devicesFuture,
        connectedFuture,
        passkeysFuture,
      ]);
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
      AppToast.error(
        'Could not initiate authenticator setup. Check server connection.',
      );
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetCtx) {
        final isDark = Theme.of(bottomSheetCtx).brightness == Brightness.dark;
        final bg = isDark ? const Color(0xFF1B232D) : Colors.white;

        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(bottomSheetCtx).viewInsets.bottom,
          ),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(bottomSheetCtx).size.height * 0.88,
            ),
            decoration: BoxDecoration(
              color: bg,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
            ),
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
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
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: brandColor.withValues(alpha: 0.15),
                        child: const Icon(
                          Icons.qr_code_2_rounded,
                          color: brandColor,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Set Up Authenticator App',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.of(bottomSheetCtx).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SharedTotpSetupContent(
                    setup: SharedTwoFactorAppSetup(
                      secret: setup.secret,
                      qrCodeUrl: setup.qrCodeUrl,
                      manualEntryKey: setup.manualEntryKey,
                    ),
                    brandColor: brandColor,
                    onCopySecret: (secret) {
                      Clipboard.setData(ClipboardData(text: secret));
                      AppToast.success('Secret key copied to clipboard!');
                    },
                    onConfirmCode: (code) async {
                      final res =
                          await TwoFactorService.instance.confirmApp(code);
                      if (!mounted || !bottomSheetCtx.mounted) return;
                      if (!res.isSuccess) {
                        throw AuthApiException(
                          res.message ?? 'Invalid code. Please try again.',
                          statusCode: res.statusCode,
                        );
                      }
                      Navigator.of(bottomSheetCtx).pop();
                      AppToast.success(
                        'Authenticator app configured successfully!',
                      );
                      final recoveryCodes =
                          SharedSecurityService.extractRecoveryCodes(
                        MobileAuthTransport.toAuthResponse(res),
                      );
                      if (recoveryCodes.isNotEmpty) {
                        _showRecoveryCodesDialog(recoveryCodes);
                      }
                      _loadSecurityData();
                    },
                  ),
                ],
              ),
            ),
          ),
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

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetCtx) {
        final isDark = Theme.of(bottomSheetCtx).brightness == Brightness.dark;
        final bg = isDark ? const Color(0xFF1B232D) : Colors.white;

        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(bottomSheetCtx).viewInsets.bottom,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: bg,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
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
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: brandColor.withValues(alpha: 0.15),
                        child: const Icon(
                          Icons.mark_email_read_rounded,
                          color: brandColor,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Enable Email Verification',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.of(bottomSheetCtx).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SharedEmailTwoFactorSetupContent(
                    initMessage: initRes.message ??
                        'A 6-digit verification code has been sent to your registered email address. Enter it below to activate Email 2FA.',
                    brandColor: brandColor,
                    onResend: () async {
                      final resendRes =
                          await TwoFactorService.instance.enableEmail();
                      if (!resendRes.isSuccess) {
                        throw AuthApiException(
                          resendRes.message ?? 'Failed to resend email code.',
                          statusCode: resendRes.statusCode,
                        );
                      }
                      AppToast.success('New code sent to your email!');
                    },
                    onConfirmCode: (code) async {
                      final res =
                          await TwoFactorService.instance.confirmEmail(code);
                      if (!mounted || !bottomSheetCtx.mounted) return;
                      if (!res.isSuccess) {
                        throw AuthApiException(
                          res.message ?? 'Invalid code. Please try again.',
                          statusCode: res.statusCode,
                        );
                      }
                      Navigator.of(bottomSheetCtx).pop();
                      AppToast.success(
                        'Email two-factor authentication enabled!',
                      );
                      _loadSecurityData();
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Recovery Codes Management Flow
  // ---------------------------------------------------------------------------
  Future<void> _handleRecoveryCodes() async {
    final password = await SharedPasswordPromptDialog.show(
      context,
      title: 'View Recovery Codes',
      message:
          'Enter your account password to generate and view your emergency backup recovery codes.',
      brandColor: brandColor,
    );
    if (password == null || password.isEmpty) return;

    setState(() => _isActionLoading = true);
    final res =
        await TwoFactorService.instance.regenerateRecoveryCodes(password);
    if (!mounted) return;
    setState(() => _isActionLoading = false);

    if (res.isSuccess) {
      final codes = SharedSecurityService.extractRecoveryCodes(
        MobileAuthTransport.toAuthResponse(res),
      );
      if (codes.isNotEmpty) {
        _showRecoveryCodesDialog(codes);
        _loadSecurityData();
        return;
      }
    }

    AppToast.error(res.message ?? 'Failed to retrieve recovery codes.');
  }

  void _showRecoveryCodesDialog(List<String> codes) {
    SharedRecoveryCodesDialog.show(
      context,
      codes: codes,
      useGridLayout: true,
      barrierDismissible: false,
      brandColor: brandColor,
      titleText: 'Emergency Recovery Codes',
      warningText:
          'Save these codes in a secure password manager. Each code can only be used once if you lose your phone or 2FA device.',
      onCopied: () {
        AppToast.success('All 8 recovery codes copied to clipboard!');
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Disable 2FA Flow
  // ---------------------------------------------------------------------------
  Future<void> _disableTwoFactor() async {
    final password = await SharedPasswordPromptDialog.show(
      context,
      title: 'Disable Two-Factor Authentication',
      message:
          'Are you sure you want to disable 2FA? This will remove the extra layer of security from your account.',
      brandColor: brandColor,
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
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetCtx) {
        final isDark = Theme.of(bottomSheetCtx).brightness == Brightness.dark;
        final bg = isDark ? const Color(0xFF1B232D) : Colors.white;

        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(bottomSheetCtx).viewInsets.bottom,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: bg,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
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
                        child: Icon(
                          Icons.lock_reset_rounded,
                          color: brandColor,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Change Password',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.of(bottomSheetCtx).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SharedChangePasswordContent(
                    brandColor: brandColor,
                    onSubmit: ({
                      required currentPassword,
                      required newPassword,
                      required confirmPassword,
                    }) async {
                      final res =
                          await TwoFactorService.instance.updatePassword(
                        currentPassword: currentPassword,
                        newPassword: newPassword,
                        confirmPassword: confirmPassword,
                      );
                      if (!mounted || !bottomSheetCtx.mounted) return;
                      if (!res.isSuccess) {
                        throw AuthApiException(
                          res.message ?? 'Failed to update password.',
                          statusCode: res.statusCode,
                        );
                      }
                      Navigator.of(bottomSheetCtx).pop();
                      AppToast.success('Password updated successfully!');
                      _loadSecurityData();
                    },
                  ),
                ],
              ),
            ),
          ),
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
        title:
            Text(dev.isWeb ? 'Revoke Web Session?' : 'Revoke Mobile Session?'),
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
      final entered = await SharedOAuthTokenPromptDialog.show(
        context,
        title: 'Google ID Token',
        labelText: 'Enter Google ID Token',
        hintText: 'Paste JWT id_token here',
        brandColor: brandColor,
        iconWidget: const GoogleLogo(size: 22),
        confirmLabel: 'Submit',
      );
      if (entered == null || entered.isEmpty) return;
      customToken = entered;
    }

    setState(() => _isActionLoading = true);
    try {
      final res = await ConnectedAccountService.instance.connectGoogle(
        idToken: customToken,
      );
      if (!mounted) return;

      if (res.isSuccess) {
        AppToast.success('Google account connected successfully.');
        _loadSecurityData();
      } else if (res.statusCode == 409) {
        AppToast.error(
          'This Google account is already connected to another user.',
        );
      } else if (res.statusCode == 0 &&
          (res.message?.toLowerCase().contains('cancel') ?? false)) {
        // User cancelled native Google picker
      } else {
        AppToast.error(res.message ?? 'Failed to connect Google account.');
      }
    } catch (e) {
      if (mounted) {
        AppToast.error('Google connection error: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isActionLoading = false);
      }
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
      final entered = await SharedOAuthTokenPromptDialog.show(
        context,
        title: 'Facebook Access Token',
        labelText: 'Enter Facebook Access Token',
        hintText: 'Paste OAuth access token here',
        brandColor: const Color(0xFF1877F2),
        iconWidget: const FacebookLogo(size: 22),
        confirmLabel: 'Submit',
      );
      if (entered == null || entered.isEmpty) return;
      customToken = entered;
    }

    setState(() => _isActionLoading = true);
    try {
      final res = await ConnectedAccountService.instance.connectFacebook(
        token: customToken,
      );
      if (!mounted) return;

      if (res.isSuccess) {
        AppToast.success('Facebook account connected successfully.');
        _loadSecurityData();
      } else if (res.statusCode == 409) {
        AppToast.error(
          'This Facebook account is already connected to another user.',
        );
      } else if (res.statusCode == 0 &&
          (res.message?.toLowerCase().contains('cancel') ?? false)) {
        // User cancelled native Facebook dialog
      } else {
        AppToast.error(res.message ?? 'Failed to connect Facebook account.');
      }
    } catch (e) {
      if (mounted) {
        AppToast.error(e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) {
        setState(() => _isActionLoading = false);
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Passkeys & Biometrics Management
  // ---------------------------------------------------------------------------
  Future<void> _handleRegisterPasskey() async {
    final name = await SharedRegisterPasskeyDialog.show(
      context,
      brandColor: brandColor,
    );
    if (name == null || !mounted) return;

    setState(() => _isActionLoading = true);
    try {
      final res = await PasskeyService.instance.registerPasskey(
        name: name.trim().isNotEmpty ? name.trim() : 'Mobile Passkey',
      );
      if (!mounted) return;

      if (PasskeyService.isCancelledResponse(res)) {
        return;
      }

      if (res.isSuccess) {
        AppToast.success(res.message ?? 'Passkey registered successfully!');
        _loadSecurityData();
      } else {
        AppToast.error(res.message ?? 'Failed to register passkey.');
      }
    } catch (e) {
      if (mounted) {
        AppToast.error('Passkey registration error: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isActionLoading = false);
      }
    }
  }

  Future<void> _handleDeletePasskey(PasskeyItem passkey) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Passkey'),
        content: Text(
          'Are you sure you want to remove the passkey "${passkey.name}"? You will no longer be able to use it to sign in.',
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
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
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
      final res = await PasskeyService.instance.deletePasskey(
        passkey.id,
        credentialId: passkey.credentialId,
      );
      if (!mounted) return;

      if (res.isSuccess) {
        AppToast.success(res.message ?? 'Passkey removed.');
        _loadSecurityData();
      } else {
        AppToast.error(res.message ?? 'Failed to delete passkey.');
      }
    } catch (e) {
      if (mounted) {
        AppToast.error('Error removing passkey: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isActionLoading = false);
      }
    }
  }

  Widget _buildPasskeysSection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Passkeys & Biometrics',
          subtitle:
              'Sign in instantly with your fingerprint, face, or screen lock',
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
              child: SharedPasskeyCard(
                name: pk.name,
                subtitle: pk.lastUsedAt != null
                    ? 'Last used: ${AppDateFormatter.formatDateTime(pk.lastUsedAt)}'
                    : (pk.createdAt != null
                        ? 'Created: ${AppDateFormatter.formatDateTime(pk.createdAt)}'
                        : 'Registered Passkey'),
                brandColor: brandColor,
                onDelete: () => _handleDeletePasskey(pk),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildConnectedAccountsSection() {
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
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: SharedConnectedAccountCard(
            providerName: 'Google',
            iconWidget: const GoogleLogo(size: 22),
            isConnected: _connectedAccounts.isGoogleConnected,
            buttonColor: brandColor,
            buttonKey: const ValueKey('connect_google_button'),
            busy: _isActionLoading,
            onConnect: _handleConnectGoogle,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: SharedConnectedAccountCard(
            providerName: 'Facebook',
            iconWidget: const FacebookLogo(size: 22),
            isConnected: _connectedAccounts.isFacebookConnected,
            buttonColor: const Color(0xFF1877F2),
            buttonKey: const ValueKey('connect_facebook_button'),
            busy: _isActionLoading,
            onConnect: _handleConnectFacebook,
          ),
        ),
      ],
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
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: brandColor,
                  ),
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
                  // Master 2FA Status Card
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SharedTwoFactorStatusCard(
                      enabled: _status.enabled,
                      activeTitle: l10n?.twoFactorStatusActive ??
                          'Two-Factor Auth is Active',
                      inactiveTitle: l10n?.twoFactorStatusInactive ??
                          'Two-Factor Auth is Off',
                      activeDescription:
                          'Your account requires an extra verification step during sign-in using your configured MFA methods.',
                      inactiveDescription:
                          'Add an extra layer of defense by requiring a verification code in addition to your password.',
                      brandColor: brandColor,
                      cardColor: _status.enabled
                          ? (_status.hasApp && _status.hasEmail
                              ? brandColor.withValues(alpha: 0.1)
                              : Colors.green.withValues(alpha: 0.08))
                          : (isDark ? const Color(0xFF1B232D) : Colors.white),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Two-Factor Authentication Methods
                  SectionHeader(
                    title: l10n?.twoFactorAuthentication ??
                        'Two-Factor Authentication (2FA)',
                    isCategoryDivider: true,
                    brandColor: brandColor,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                  ),
                  const SizedBox(height: 8),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: AppMenuTile(
                      icon: Icons.phonelink_lock_rounded,
                      title:
                          l10n?.authenticatorApp ?? 'Authenticator App (TOTP)',
                      subtitle: _status.hasApp
                          ? 'Active • Google Authenticator / 1Password'
                          : (l10n?.authenticatorAppDesc ??
                              'Generate secure codes on your phone'),
                      brandColor: brandColor,
                      trailing: _status.hasApp
                          ? const SharedSecurityActiveBadge()
                          : ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: brandColor,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                              ),
                              onPressed: _setupAuthenticatorApp,
                              child: const Text(
                                'Setup',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                      onTap: _setupAuthenticatorApp,
                    ),
                  ),
                  const SizedBox(height: 8),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: AppMenuTile(
                      icon: Icons.mark_email_read_rounded,
                      title: l10n?.emailOtp ?? 'Email Verification Codes',
                      subtitle: _status.hasEmail
                          ? 'Active • One-time codes sent to your email'
                          : (l10n?.emailOtpDesc ??
                              'Receive one-time security codes via email'),
                      brandColor: brandColor,
                      trailing: _status.hasEmail
                          ? const SharedSecurityActiveBadge()
                          : ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: brandColor,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                              ),
                              onPressed: _setupEmailTwoFactor,
                              child: const Text(
                                'Enable',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                      onTap: _setupEmailTwoFactor,
                    ),
                  ),

                  if (_status.enabled) ...[
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: AppMenuTile(
                        icon: Icons.key_rounded,
                        title:
                            l10n?.recoveryCodes ?? 'Emergency Recovery Codes',
                        subtitle: l10n?.recoveryCodesDesc ??
                            'Backup codes to access your account if you lose your phone',
                        brandColor: brandColor,
                        onTap: _handleRecoveryCodes,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.redAccent,
                          side: const BorderSide(color: Colors.redAccent),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.lock_open_rounded, size: 18),
                        label: Text(
                          l10n?.disableTwoFactor ??
                              'Disable Two-Factor Authentication',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        onPressed: _disableTwoFactor,
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // Passkeys & Biometrics
                  _buildPasskeysSection(isDark),

                  const SizedBox(height: 24),

                  // Password Security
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
                      subtitle: l10n?.changePasswordSubtitle ??
                          'Update your account password regularly',
                      brandColor: brandColor,
                      onTap: _handleChangePassword,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Connected Accounts (Google & Facebook)
                  _buildConnectedAccountsSection(),

                  const SizedBox(height: 24),

                  // Active Devices & Sessions
                  SectionHeader(
                    title: l10n?.activeDevices ?? 'Active Devices & Sessions',
                    isCategoryDivider: true,
                    brandColor: brandColor,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                  ),
                  const SizedBox(height: 8),

                  if (_devices.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      child: Text(
                        'No other active device sessions found.',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark
                              ? Colors.grey.shade400
                              : Colors.grey.shade600,
                        ),
                      ),
                    )
                  else ...[
                    ..._devices.map((dev) {
                      final primarySubtitle = [
                        if (dev.location != null && dev.location!.isNotEmpty)
                          dev.location!,
                        if (dev.ipAddress != null && dev.ipAddress!.isNotEmpty)
                          'IP: ${dev.ipAddress}',
                      ].join(' • ');
                      final secondarySubtitle = dev.lastUsedAt != null
                          ? 'Last active: ${AppDateFormatter.formatDateTime(dev.lastUsedAt, relativeIfRecent: true)}'
                          : (dev.createdAt != null
                              ? 'Created: ${AppDateFormatter.formatDateTime(dev.createdAt)}'
                              : 'Recently active');

                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        child: SharedDeviceSessionCard(
                          device: SharedDeviceSession(
                            id: dev.id,
                            type: dev.type,
                            deviceName: dev.deviceName,
                            ipAddress: dev.ipAddress,
                            location: dev.location,
                            browser: dev.browser,
                            os: dev.os,
                            isDesktop: dev.isDesktop,
                            lastUsedAt: dev.lastUsedAt,
                            createdAt: dev.createdAt,
                            isCurrent: dev.isCurrent,
                          ),
                          brandColor: brandColor,
                          primarySubtitle: primarySubtitle,
                          secondarySubtitle: secondarySubtitle,
                          onRevoke: () => _revokeDeviceSession(dev),
                        ),
                      );
                    }),
                    const SizedBox(height: 8),
                    if (_devices.any((d) => !d.isCurrent))
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: TextButton.icon(
                          onPressed: _revokeOtherSessions,
                          icon: const Icon(
                            Icons.logout_rounded,
                            size: 16,
                            color: Colors.redAccent,
                          ),
                          label: Text(
                            l10n?.revokeAllOtherSessions ??
                                'Log Out All Other Devices',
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
