import 'package:flutter/material.dart';
import 'package:layatanahi_auth_kit/layatanahi_auth_kit.dart';
import 'package:layatanahi_mobile/components/section_header.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/services/app_date_formatter.dart';
import 'package:layatanahi_mobile/services/passkey_service.dart';
import 'package:layatanahi_mobile/services/two_factor_service.dart';
import 'package:layatanahi_mobile/widgets/app_menu_tile.dart';

/// Displays Authenticator App, Email Verification, Recovery Codes, and Disable
/// 2FA controls.
class SecurityTwoFactorSection extends StatelessWidget {
  /// Current MFA enrollment status.
  final TwoFactorStatus status;

  /// Primary brand accent color.
  final Color brandColor;

  /// Invoked to launch TOTP app setup.
  final VoidCallback onSetupApp;

  /// Invoked to launch email 2FA setup.
  final VoidCallback onSetupEmail;

  /// Invoked to inspect or regenerate recovery codes.
  final VoidCallback onViewRecoveryCodes;

  /// Invoked to disable two-factor authentication.
  final VoidCallback onDisableTwoFactor;

  /// Creates a [SecurityTwoFactorSection].
  const SecurityTwoFactorSection({
    super.key,
    required this.status,
    required this.brandColor,
    required this.onSetupApp,
    required this.onSetupEmail,
    required this.onViewRecoveryCodes,
    required this.onDisableTwoFactor,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
            title: l10n?.authenticatorApp ?? 'Authenticator App (TOTP)',
            subtitle: status.hasApp
                ? 'Active • Google Authenticator / 1Password'
                : (l10n?.authenticatorAppDesc ??
                    'Generate secure codes on your phone'),
            brandColor: brandColor,
            trailing: status.hasApp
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
                    onPressed: onSetupApp,
                    child: const Text(
                      'Setup',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
            onTap: onSetupApp,
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AppMenuTile(
            icon: Icons.mark_email_read_rounded,
            title: l10n?.emailOtp ?? 'Email Verification Codes',
            subtitle: status.hasEmail
                ? 'Active • One-time codes sent to your email'
                : (l10n?.emailOtpDesc ??
                    'Receive one-time security codes via email'),
            brandColor: brandColor,
            trailing: status.hasEmail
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
                    onPressed: onSetupEmail,
                    child: const Text(
                      'Enable',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
            onTap: onSetupEmail,
          ),
        ),
        if (status.enabled) ...[
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: AppMenuTile(
              icon: Icons.key_rounded,
              title: l10n?.recoveryCodes ?? 'Emergency Recovery Codes',
              subtitle: l10n?.recoveryCodesDesc ??
                  'Backup codes to access your account if you lose your phone',
              brandColor: brandColor,
              onTap: onViewRecoveryCodes,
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
                l10n?.disableTwoFactor ?? 'Disable Two-Factor Authentication',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              onPressed: onDisableTwoFactor,
            ),
          ),
        ],
      ],
    );
  }
}

/// Displays biometric passkey registration CTA and registered device passkeys.
class SecurityPasskeysSection extends StatelessWidget {
  /// Registered passkeys for the current customer.
  final List<PasskeyItem> passkeys;

  /// Primary brand accent color.
  final Color brandColor;

  /// Whether dark theme is active.
  final bool isDark;

  /// Invoked to register a new passkey on this device.
  final VoidCallback onRegisterPasskey;

  /// Invoked when removing an existing passkey.
  final ValueChanged<PasskeyItem> onDeletePasskey;

  /// Creates a [SecurityPasskeysSection].
  const SecurityPasskeysSection({
    super.key,
    required this.passkeys,
    required this.brandColor,
    required this.isDark,
    required this.onRegisterPasskey,
    required this.onDeletePasskey,
  });

  @override
  Widget build(BuildContext context) {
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
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add, size: 16, color: brandColor),
                  const SizedBox(width: 4),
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
            onTap: onRegisterPasskey,
          ),
        ),
        const SizedBox(height: 8),
        if (passkeys.isEmpty)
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
        else
          ...passkeys.map(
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
                onDelete: () => onDeletePasskey(pk),
              ),
            ),
          ),
      ],
    );
  }
}
