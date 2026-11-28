import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:layatanahi_auth_kit/layatanahi_auth_kit.dart';
import 'package:layatanahi_mobile/services/mobile_auth_adapter.dart';
import 'package:layatanahi_mobile/services/two_factor_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Displays the modal sheet for configuring Authenticator App (TOTP) 2FA.
Future<void> showTotpSetupBottomSheet(
  BuildContext context, {
  required TwoFactorAppSetup setup,
  required Color brandColor,
  required VoidCallback onReloadSecurityData,
}) async {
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
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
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
                      child: Icon(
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
                    final res = await TwoFactorService.instance.confirmApp(code);
                    if (!context.mounted || !bottomSheetCtx.mounted) {
                      return;
                    }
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
                    if (recoveryCodes.isNotEmpty && context.mounted) {
                      showSecurityRecoveryCodesDialog(
                        context,
                        codes: recoveryCodes,
                        brandColor: brandColor,
                      );
                    }
                    onReloadSecurityData();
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

/// Displays the modal sheet for confirming Email Two-Factor Authentication.
Future<void> showEmailTwoFactorBottomSheet(
  BuildContext context, {
  required String? initMessage,
  required Color brandColor,
  required VoidCallback onReloadSecurityData,
}) async {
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
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: brandColor.withValues(alpha: 0.15),
                      child: Icon(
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
                  initMessage: initMessage ??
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
                    if (!context.mounted || !bottomSheetCtx.mounted) {
                      return;
                    }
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
                    onReloadSecurityData();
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

/// Shows the emergency recovery codes dialog.
void showSecurityRecoveryCodesDialog(
  BuildContext context, {
  required List<String> codes,
  required Color brandColor,
}) {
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
