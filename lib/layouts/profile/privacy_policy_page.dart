import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_card.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/components/section_header.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/auth_guard.dart';
import 'package:layatanahi_mobile/layouts/notification_preferences_page.dart';
import 'package:layatanahi_mobile/layouts/security/security_account_flows.dart';
import 'package:layatanahi_mobile/layouts/security/security_action_handlers.dart';
import 'package:layatanahi_mobile/layouts/security_settings_page.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/external_launcher_service.dart';
import 'package:layatanahi_mobile/widgets/app_menu_tile.dart';

/// Public Privacy & Legal Center detailing data practices, live Privacy Policy
/// and Terms of Service links, notification controls, and account deletion.
class PrivacyPolicyPage extends StatefulWidget {
  /// Primary brand accent color.
  final Color brandColor;

  /// Creates a [PrivacyPolicyPage].
  const PrivacyPolicyPage({
    super.key,
    this.brandColor = Colors.cyan,
  });

  /// Canonical public Privacy Policy web URL.
  static String get privacyPolicyUrl => ApiConfig.privacyPolicyUrl;

  /// Canonical public Terms of Service web URL.
  static String get termsOfServiceUrl => ApiConfig.termsOfServiceUrl;

  /// Canonical public Return Policy web URL.
  static String get returnPolicyUrl => ApiConfig.returnPolicyUrl;

  static Locale _effectiveLocale(BuildContext context) {
    if (AppController.instance.isManualLocale) {
      return AppController.instance.locale;
    }
    return Localizations.maybeLocaleOf(context) ?? AppController.instance.locale;
  }

  /// Localized Privacy Policy web URL for [context].
  static String privacyPolicyUrlFor(BuildContext context) =>
      ApiConfig.privacyPolicyUrlFor(locale: _effectiveLocale(context));

  /// Localized Terms of Service web URL for [context].
  static String termsOfServiceUrlFor(BuildContext context) =>
      ApiConfig.termsOfServiceUrlFor(locale: _effectiveLocale(context));

  /// Localized Return Policy web URL for [context].
  static String returnPolicyUrlFor(BuildContext context) =>
      ApiConfig.returnPolicyUrlFor(locale: _effectiveLocale(context));

  /// Canonical public web account-deletion request URL.
  static String get accountDeletionWebUrl =>
      '${ApiConfig.serverOrigin}/account/delete';

  @override
  State<PrivacyPolicyPage> createState() => _PrivacyPolicyPageState();
}

class _PrivacyPolicyPageState extends State<PrivacyPolicyPage> {
  bool _deleting = false;

  Future<void> _openPrivacyPolicy() {
    final l10n = AppLocalizations.of(context);
    return ExternalLauncherService.openWebsite(
      context,
      PrivacyPolicyPage.privacyPolicyUrlFor(context),
      title: l10n?.footerLegalPrivacy ?? 'Privacy Policy',
      brandColor: widget.brandColor,
    );
  }

  Future<void> _openTermsOfService() {
    final l10n = AppLocalizations.of(context);
    return ExternalLauncherService.openWebsite(
      context,
      PrivacyPolicyPage.termsOfServiceUrlFor(context),
      title: l10n?.footerLegalTerms ?? 'Terms of Service',
      brandColor: widget.brandColor,
    );
  }

  Future<void> _openReturnPolicy() {
    final l10n = AppLocalizations.of(context);
    return ExternalLauncherService.openWebsite(
      context,
      PrivacyPolicyPage.returnPolicyUrlFor(context),
      title: l10n?.footerLegalReturns ?? 'Return Policy',
      brandColor: widget.brandColor,
    );
  }

  Future<void> _startAccountDeletion() async {
    await runDeleteAccountAction(
      context,
      brandColor: widget.brandColor,
      setActionLoading: (loading) {
        if (mounted) setState(() => _deleting = loading);
      },
      onDeleted: () {
        if (mounted && Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hPadding = AppResponsive.horizontalPadding(context, defaultPadding: 16);
    final isLoggedIn = AppController.instance.isLoggedIn;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n?.privacy ?? 'Privacy & Data',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(hPadding, 16, hPadding, 32),
        children: [
          AppCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: widget.brandColor.withValues(alpha: 0.14),
                  child: Icon(
                    Icons.privacy_tip_outlined,
                    color: widget.brandColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n?.footerLegalPrivacy ?? 'Your Privacy Matters',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Layatanahi collects only the information needed to manage your account, process orders and deliveries, secure sign-in sessions, and send order or support notifications.',
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.45,
                          color: isDark
                              ? Colors.grey.shade300
                              : Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SectionHeader(
            title: 'Data & Permissions Overview',
            isCategoryDivider: true,
            brandColor: widget.brandColor,
            padding: const EdgeInsets.symmetric(horizontal: 4),
          ),
          const SizedBox(height: 8),
          _DataSummaryCard(
            isDark: isDark,
            brandColor: widget.brandColor,
          ),
          const SizedBox(height: 20),
          SectionHeader(
            title: l10n?.footerLegalLegal ?? 'Legal Documents',
            isCategoryDivider: true,
            brandColor: widget.brandColor,
            padding: const EdgeInsets.symmetric(horizontal: 4),
          ),
          const SizedBox(height: 8),
          AppMenuTile(
            key: const ValueKey('privacy_open_policy_tile'),
            icon: Icons.description_outlined,
            title: l10n?.footerLegalPrivacy ?? 'Privacy Policy',
            subtitle: PrivacyPolicyPage.privacyPolicyUrlFor(context),
            brandColor: widget.brandColor,
            onTap: _openPrivacyPolicy,
          ),
          const SizedBox(height: 8),
          AppMenuTile(
            key: const ValueKey('privacy_open_terms_tile'),
            icon: Icons.gavel_outlined,
            title: l10n?.footerLegalTerms ?? 'Terms of Service',
            subtitle: PrivacyPolicyPage.termsOfServiceUrlFor(context),
            brandColor: widget.brandColor,
            onTap: _openTermsOfService,
          ),
          const SizedBox(height: 8),
          AppMenuTile(
            key: const ValueKey('privacy_open_return_policy_tile'),
            icon: Icons.assignment_return_outlined,
            title: l10n?.footerLegalReturns ?? 'Return Policy',
            subtitle: PrivacyPolicyPage.returnPolicyUrlFor(context),
            brandColor: widget.brandColor,
            onTap: _openReturnPolicy,
          ),
          const SizedBox(height: 20),
          SectionHeader(
            title: 'Your Controls',
            isCategoryDivider: true,
            brandColor: widget.brandColor,
            padding: const EdgeInsets.symmetric(horizontal: 4),
          ),
          const SizedBox(height: 8),
          AppMenuTile(
            icon: Icons.tune_outlined,
            title: l10n?.notificationSettings ?? 'Notification Preferences',
            subtitle: 'Control push, email, and in-app alert categories',
            brandColor: widget.brandColor,
            onTap: () => pushSignedIn<void>(
              context,
              CustomerNotificationPreferencesPage(brandColor: widget.brandColor),
            ),
          ),
          const SizedBox(height: 8),
          AppMenuTile(
            icon: Icons.shield_outlined,
            title: l10n?.security ?? 'Security & 2FA',
            subtitle: 'Manage passwords, passkeys, and active sessions',
            brandColor: widget.brandColor,
            onTap: () =>
                pushSignedIn<void>(context, const SecuritySettingsPage()),
          ),
          const SizedBox(height: 20),
          SectionHeader(
            title: 'Account & Data Deletion',
            isCategoryDivider: true,
            brandColor: Colors.redAccent,
            padding: const EdgeInsets.symmetric(horizontal: 4),
          ),
          const SizedBox(height: 8),
          if (isLoggedIn)
            AppMenuTile(
              key: const ValueKey('privacy_delete_account_tile'),
              icon: Icons.delete_forever_outlined,
              title: 'Delete Account',
              subtitle: _deleting
                  ? 'Processing deletion request...'
                  : 'Permanently delete your Layatanahi account and data',
              brandColor: Colors.redAccent,
              onTap: _deleting ? () {} : _startAccountDeletion,
            )
          else
            AppMenuTile(
              key: const ValueKey('privacy_web_delete_account_tile'),
              icon: Icons.delete_outline_rounded,
              title: 'Request Account Deletion',
              subtitle: PrivacyPolicyPage.accountDeletionWebUrl,
              brandColor: Colors.redAccent,
              onTap: () => openWebAccountDeletionPage(
                context,
                brandColor: widget.brandColor,
              ),
            ),
        ],
      ),
    );
  }
}

class _DataSummaryCard extends StatelessWidget {
  final bool isDark;
  final Color brandColor;

  const _DataSummaryCard({
    required this.isDark,
    required this.brandColor,
  });

  @override
  Widget build(BuildContext context) {
    final items = const [
      (
        icon: Icons.person_outline_rounded,
        title: 'Account & Profile',
        desc:
            'Name, email, username, and phone number used for sign-in, order receipts, and support.',
      ),
      (
        icon: Icons.location_on_outlined,
        title: 'Delivery Location (Optional)',
        desc:
            'Requested only while pinning your delivery address on the map; never tracked in the background.',
      ),
      (
        icon: Icons.shopping_bag_outlined,
        title: 'Orders & Payments',
        desc:
            'Purchase history, delivery status, and payment references (processed securely via HesabPay).',
      ),
      (
        icon: Icons.devices_outlined,
        title: 'Device & Security Identifiers',
        desc:
            'Device model name, app session UUID, and push token for 2FA session security and alerts.',
      ),
    ];

    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(items[i].icon, size: 19, color: brandColor),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        items[i].title,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        items[i].desc,
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.4,
                          color: isDark
                              ? Colors.grey.shade300
                              : Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (i < items.length - 1) const Divider(height: 18),
          ],
        ],
      ),
    );
  }
}
