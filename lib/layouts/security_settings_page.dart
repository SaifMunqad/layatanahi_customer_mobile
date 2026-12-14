import 'package:flutter/material.dart';
import 'package:layatanahi_auth_kit/layatanahi_auth_kit.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/components/section_header.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/security/security_account_flows.dart';
import 'package:layatanahi_mobile/layouts/security/security_action_handlers.dart';
import 'package:layatanahi_mobile/layouts/security/security_change_password_sheet.dart';
import 'package:layatanahi_mobile/layouts/security/security_links_and_sessions_section.dart';
import 'package:layatanahi_mobile/layouts/security/security_sections.dart';
import 'package:layatanahi_mobile/layouts/security/security_two_factor_flows.dart';
import 'package:layatanahi_mobile/services/connected_account_service.dart';
import 'package:layatanahi_mobile/services/data_manager/tab_page_fetchers.dart';
import 'package:layatanahi_mobile/services/passkey_service.dart';
import 'package:layatanahi_mobile/services/two_factor_service.dart';
import 'package:layatanahi_mobile/widgets/app_menu_tile.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Comprehensive Security & Two-Factor Authentication (MFA) Management Page.
class SecuritySettingsPage extends StatefulWidget {
  /// Creates a [SecuritySettingsPage].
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
  String? _devicesError;
  bool _isLoading = true;
  bool _isActionLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSecurityData();
  }

  void _setActionLoading(bool loading) {
    if (mounted) {
      setState(() => _isActionLoading = loading);
    }
  }

  Future<void> _loadSecurityData() async {
    setState(() => _isLoading = true);
    var nextStatus = _status;
    var nextDevices = _devices;
    var nextConnected = _connectedAccounts;
    var nextPasskeys = _passkeys;
    String? nextDevicesError;
    Object? fatalError;

    await Future.wait([
      TwoFactorService.instance.getStatus().then((v) {
        nextStatus = v;
      }).catchError((Object e) {
        fatalError ??= e;
      }),
      TwoFactorService.instance.getDevices().then((v) {
        nextDevices = v;
        nextDevicesError = null;
      }).catchError((Object e) {
        nextDevicesError = formatUserError(
          e,
          fallback: 'Unable to load active device sessions. Please try again.',
        );
      }),
      ConnectedAccountService.instance.getConnectedAccounts().then((v) {
        nextConnected = v;
      }).catchError((Object e) {
        debugPrint('SecuritySettingsPage connected accounts error: $e');
      }),
      PasskeyService.instance.listPasskeys().then((v) {
        nextPasskeys = v;
      }).catchError((Object e) {
        debugPrint('SecuritySettingsPage passkeys error: $e');
      }),
    ]);

    if (nextDevices.isEmpty && nextStatus.devices.isNotEmpty) {
      nextDevices = nextStatus.devices;
      nextDevicesError = null;
    }

    if (!mounted) {
      return;
    }
    setState(() {
      _status = nextStatus;
      _devices = nextDevices;
      _connectedAccounts = nextConnected;
      _passkeys = nextPasskeys;
      _devicesError = nextDevicesError;
      _isLoading = false;
    });
    if (fatalError != null && nextDevicesError != null) {
      AppToast.error(
        formatUserError(
          fatalError!,
          fallback: 'Failed to load security settings. Please try again.',
          devPrefix: 'Failed to load security settings',
        ),
      );
    }
  }

  Future<void> _setupAuthenticatorApp() async {
    if (_isActionLoading) {
      return;
    }
    setState(() => _isActionLoading = true);
    final setup = await TwoFactorService.instance.enableApp();
    if (!mounted) {
      return;
    }
    setState(() => _isActionLoading = false);
    if (setup == null) {
      AppToast.error(
        'Could not initiate authenticator setup. Check server connection.',
      );
      return;
    }
    await showTotpSetupBottomSheet(
      context,
      setup: setup,
      brandColor: brandColor,
      onReloadSecurityData: _loadSecurityData,
    );
  }

  Future<void> _setupEmailTwoFactor() async {
    if (_isActionLoading) {
      return;
    }
    setState(() => _isActionLoading = true);
    final initRes = await TwoFactorService.instance.enableEmail();
    if (!mounted) {
      return;
    }
    setState(() => _isActionLoading = false);
    if (!initRes.isSuccess) {
      AppToast.error(initRes.message ?? 'Failed to send verification email.');
      return;
    }
    await showEmailTwoFactorBottomSheet(
      context,
      initMessage: initRes.message,
      brandColor: brandColor,
      onReloadSecurityData: _loadSecurityData,
    );
  }

  Future<void> _revokeDeviceSession(DeviceSession dev) async {
    if (!await confirmRevokeDeviceDialog(context, dev) || !mounted) {
      return;
    }
    setState(() => _isActionLoading = true);
    final res = await TwoFactorService.instance.revokeDevice(dev.id);
    if (!mounted) {
      return;
    }
    setState(() => _isActionLoading = false);
    if (res.isSuccess) {
      AppToast.success('Session revoked successfully.');
      _loadSecurityData();
    } else {
      AppToast.error(res.message ?? 'Failed to revoke session.');
    }
  }

  Future<void> _revokeOtherSessions() async {
    if (!await confirmRevokeOtherSessionsDialog(context) || !mounted) {
      return;
    }
    setState(() => _isActionLoading = true);
    final res = await TwoFactorService.instance.revokeOtherDevices();
    if (!mounted) {
      return;
    }
    setState(() => _isActionLoading = false);
    if (res.isSuccess) {
      AppToast.success('All other device sessions have been revoked.');
      _loadSecurityData();
    } else {
      AppToast.error(res.message ?? 'Failed to revoke device sessions.');
    }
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
          else if (!AppResponsive.isMobilePortrait(context))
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
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(vertical: 16),
                children: [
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
                  SecurityTwoFactorSection(
                    status: _status,
                    brandColor: brandColor,
                    onSetupApp: _setupAuthenticatorApp,
                    onSetupEmail: _setupEmailTwoFactor,
                    onViewRecoveryCodes: () => runSecurityRecoveryCodesAction(
                      context,
                      brandColor: brandColor,
                      setActionLoading: _setActionLoading,
                      onReload: _loadSecurityData,
                    ),
                    onDisableTwoFactor: () => runDisableTwoFactorAction(
                      context,
                      brandColor: brandColor,
                      setActionLoading: _setActionLoading,
                      onReload: _loadSecurityData,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SecurityPasskeysSection(
                    passkeys: _passkeys,
                    brandColor: brandColor,
                    isDark: isDark,
                    onRegisterPasskey: () => runRegisterPasskeyAction(
                      context,
                      brandColor: brandColor,
                      setActionLoading: _setActionLoading,
                      onReload: _loadSecurityData,
                    ),
                    onDeletePasskey: (pk) => runDeletePasskeyAction(
                      context,
                      pk,
                      setActionLoading: _setActionLoading,
                      onReload: _loadSecurityData,
                    ),
                  ),
                  const SizedBox(height: 24),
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
                      onTap: () => showChangePasswordBottomSheet(
                        context,
                        brandColor: brandColor,
                        onReloadSecurityData: _loadSecurityData,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SecurityConnectedAccountsSection(
                    connectedAccounts: _connectedAccounts,
                    brandColor: brandColor,
                    isActionLoading: _isActionLoading,
                    onConnectGoogle: () => runConnectGoogleAction(
                      context,
                      brandColor: brandColor,
                      setActionLoading: _setActionLoading,
                      onReload: _loadSecurityData,
                    ),
                    onConnectFacebook: () => runConnectFacebookAction(
                      context,
                      setActionLoading: _setActionLoading,
                      onReload: _loadSecurityData,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SecurityActiveDevicesSection(
                    devices: _devices,
                    brandColor: brandColor,
                    isDark: isDark,
                    errorMessage: _devicesError,
                    onRetry: _loadSecurityData,
                    onRevokeDevice: _revokeDeviceSession,
                    onRevokeOtherSessions: _revokeOtherSessions,
                  ),
                  const SizedBox(height: 24),
                  SectionHeader(
                    title: 'Account Deletion',
                    subtitle: 'Permanently close your Layatanahi account',
                    isCategoryDivider: true,
                    brandColor: Colors.redAccent,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: AppMenuTile(
                      key: const ValueKey('security_delete_account_tile'),
                      icon: Icons.delete_forever_outlined,
                      title: 'Delete Account',
                      subtitle:
                          'Permanently delete your account and associated data',
                      brandColor: Colors.redAccent,
                      onTap: () => runDeleteAccountAction(
                        context,
                        brandColor: brandColor,
                        setActionLoading: _setActionLoading,
                        onDeleted: () {
                          if (mounted && Navigator.of(context).canPop()) {
                            Navigator.of(context).pop();
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }
}
