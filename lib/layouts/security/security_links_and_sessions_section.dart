import 'package:flutter/material.dart';
import 'package:layatanahi_auth_kit/layatanahi_auth_kit.dart';
import 'package:layatanahi_mobile/components/section_header.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/services/app_date_formatter.dart';
import 'package:layatanahi_mobile/services/connected_account_service.dart';
import 'package:layatanahi_mobile/services/data_manager/tab_page_fetchers.dart';
import 'package:layatanahi_mobile/services/two_factor_service.dart';
import 'package:layatanahi_mobile/widgets/brand_logos.dart';

/// Displays third-party SSO account linking cards for Google and Facebook.
class SecurityConnectedAccountsSection extends StatelessWidget {
  /// Current linked status for third-party providers.
  final ConnectedAccountsStatus connectedAccounts;

  /// Primary brand accent color.
  final Color brandColor;

  /// Whether an account action is currently in progress.
  final bool isActionLoading;

  /// Invoked when the user taps Connect Google.
  final VoidCallback onConnectGoogle;

  /// Invoked when the user taps Connect Facebook.
  final VoidCallback onConnectFacebook;

  /// Creates a [SecurityConnectedAccountsSection].
  const SecurityConnectedAccountsSection({
    super.key,
    required this.connectedAccounts,
    required this.brandColor,
    required this.isActionLoading,
    required this.onConnectGoogle,
    required this.onConnectFacebook,
  });

  @override
  Widget build(BuildContext context) {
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
            isConnected: connectedAccounts.isGoogleConnected,
            buttonColor: brandColor,
            buttonKey: const ValueKey('connect_google_button'),
            busy: isActionLoading,
            onConnect: onConnectGoogle,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: SharedConnectedAccountCard(
            providerName: 'Facebook',
            iconWidget: const FacebookLogo(size: 22),
            isConnected: connectedAccounts.isFacebookConnected,
            buttonColor: const Color(0xFF1877F2),
            buttonKey: const ValueKey('connect_facebook_button'),
            busy: isActionLoading,
            onConnect: onConnectFacebook,
          ),
        ),
      ],
    );
  }
}

/// Displays active mobile and web sessions with individual and bulk revocation.
class SecurityActiveDevicesSection extends StatelessWidget {
  /// Active device and browser sessions returned by the server.
  final List<DeviceSession> devices;

  /// Primary brand accent color.
  final Color brandColor;

  /// Whether dark theme is active.
  final bool isDark;

  /// Invoked when revoking a specific device session.
  final ValueChanged<DeviceSession> onRevokeDevice;

  /// Invoked when revoking all non-current sessions.
  final VoidCallback onRevokeOtherSessions;

  /// Optional load error message when active device sessions failed to fetch.
  final String? errorMessage;

  /// Optional retry callback when [errorMessage] is shown.
  final VoidCallback? onRetry;

  /// Creates a [SecurityActiveDevicesSection].
  const SecurityActiveDevicesSection({
    super.key,
    required this.devices,
    required this.brandColor,
    required this.isDark,
    required this.onRevokeDevice,
    required this.onRevokeOtherSessions,
    this.errorMessage,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: l10n?.activeDevices ?? 'Active Devices & Sessions',
          isCategoryDivider: true,
          brandColor: brandColor,
          padding: const EdgeInsets.symmetric(horizontal: 20),
        ),
        const SizedBox(height: 8),
        if (devices.isEmpty && errorMessage != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  size: 18,
                  color: Colors.redAccent,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    sanitizeUserErrorMessage(
                      errorMessage!,
                      fallback:
                          'Unable to load active device sessions. Please try again.',
                    ),
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.grey.shade300 : Colors.grey.shade800,
                    ),
                  ),
                ),
                if (onRetry != null)
                  TextButton(
                    onPressed: onRetry,
                    child: const Text('Retry'),
                  ),
              ],
            ),
          )
        else if (devices.isEmpty)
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
          ...devices.map((dev) {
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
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
                onRevoke: () => onRevokeDevice(dev),
              ),
            );
          }),
          const SizedBox(height: 8),
          if (devices.any((d) => !d.isCurrent))
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextButton.icon(
                onPressed: onRevokeOtherSessions,
                icon: const Icon(
                  Icons.logout_rounded,
                  size: 16,
                  color: Colors.redAccent,
                ),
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
      ],
    );
  }
}
