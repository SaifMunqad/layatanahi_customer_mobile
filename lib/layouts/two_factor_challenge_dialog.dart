import 'package:flutter/material.dart';
import 'package:layatanahi_auth_kit/layatanahi_auth_kit.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/services/two_factor_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Interactive challenge dialog presented during login when an account has
/// Two-Factor Authentication (2FA / MFA) enabled.
///
/// Delegates verification, method switching, cooldown timer, and controller
/// lifecycle to [SharedTwoFactorChallengeView] from `layatanahi_auth_kit`.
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

  /// Helper to display the dialog.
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
  State<TwoFactorChallengeDialog> createState() =>
      _TwoFactorChallengeDialogState();
}

class _TwoFactorChallengeDialogState extends State<TwoFactorChallengeDialog> {
  static const Color brandColor = Colors.cyan;

  final GlobalKey<SharedTwoFactorChallengeViewState> _viewKey =
      GlobalKey<SharedTwoFactorChallengeViewState>();
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      title: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: brandColor.withValues(alpha: 0.15),
            child: const Icon(
              Icons.verified_user_rounded,
              color: brandColor,
              size: 22,
            ),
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
          child: SharedTwoFactorChallengeView(
            key: _viewKey,
            challengeToken: widget.challengeToken,
            availableMethods: widget.availableMethods,
            initialMessage: widget.initialMessage,
            autoSubmitSixDigits: true,
            brandColor: brandColor,
            appMethodLabel: 'App Code',
            emailMethodLabel: 'Email OTP',
            appPromptText:
                'Enter the 6-digit code from your authenticator app (Google Authenticator, Microsoft Authenticator, Authy, etc.).',
            emailPromptText:
                'A 6-digit verification code was sent to your registered email address.',
            recoveryPromptText:
                'Enter one of your 10-character emergency backup recovery codes.',
            useRecoveryLabel: 'Lost access to device? Use a recovery code',
            useVerificationLabel: 'Back to regular 2FA verification',
            resendButtonLabel: 'Resend Code',
            showResendOnlyForEmail: true,
            centeredPinInput: true,
            autoFocusInput: true,
            underlineRecoveryToggle: true,
            showActionButtons: false,
            onVerify: ({code, recoveryCode, type}) async {
              if (mounted) setState(() => _isSubmitting = true);
              try {
                final result = await TwoFactorService.instance.verifyChallenge(
                  challengeToken: widget.challengeToken,
                  code: code,
                  recoveryCode: recoveryCode,
                  type: type,
                );
                return SharedLoginResult(
                  isSuccess: result.isSuccess,
                  twoFactorRequired: result.twoFactorRequired,
                  challengeToken: result.challengeToken,
                  availableMethods: result.availableMethods,
                  token: result.token,
                  user: result.user,
                  customer: result.customer,
                  message: result.message,
                );
              } finally {
                if (mounted) setState(() => _isSubmitting = false);
              }
            },
            onResend: () async {
              final res = await TwoFactorService.instance
                  .resendEmailCode(widget.challengeToken);
              if (!res.isSuccess) {
                throw AuthApiException(
                  res.message ?? 'Failed to resend code.',
                  statusCode: res.statusCode,
                );
              }
              return res.message ??
                  'A new verification code has been sent to your email.';
            },
            onNotify: (msg, {isError = false}) {
              if (isError) {
                AppToast.error(msg);
              } else {
                AppToast.success(msg);
              }
            },
            onSuccess: (shared) {
              Navigator.of(context).pop(LoginResult.fromShared(shared));
            },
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
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed:
              _isSubmitting ? null : () => _viewKey.currentState?.submit(),
          child: _isSubmitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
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
