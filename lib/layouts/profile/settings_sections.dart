import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/section_header.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/auth_guard.dart';
import 'package:layatanahi_mobile/layouts/language_page.dart';
import 'package:layatanahi_mobile/layouts/my_orders_page.dart';
import 'package:layatanahi_mobile/layouts/my_payments_page.dart';
import 'package:layatanahi_mobile/layouts/notification_preferences_page.dart';
import 'package:layatanahi_mobile/layouts/profile/privacy_policy_page.dart';
import 'package:layatanahi_mobile/layouts/profile/settings_calendar_sheet.dart';
import 'package:layatanahi_mobile/layouts/profile/settings_clear_cache_tile.dart';
import 'package:layatanahi_mobile/layouts/rtl_slide_route.dart';
import 'package:layatanahi_mobile/layouts/security_settings_page.dart';
import 'package:layatanahi_mobile/services/app_date_formatter.dart';
import 'package:layatanahi_mobile/services/system_notification_service.dart';
import 'package:layatanahi_mobile/widgets/app_menu_tile.dart';
import 'package:layatanahi_mobile/widgets/cart_bottom_sheet.dart';

/// General, Security/Privacy, and Orders/Purchases sections for SettingsLayout.
class SettingsPreferenceSections extends StatelessWidget {
  /// Primary brand accent color.
  final Color brandColor;

  /// Active app locale.
  final Locale currentLocale;

  /// Creates a [SettingsPreferenceSections].
  const SettingsPreferenceSections({
    super.key,
    required this.brandColor,
    required this.currentLocale,
  });

  String _languageLabel(Locale locale) {
    if (locale.languageCode == 'ps') {
      return 'پښتو (Pashto)';
    }
    if (locale.languageCode == 'fa') {
      return 'دری (Dari - Afghan)';
    }
    return 'English (US)';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cartCount = AppController.instance.cartItemCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // General Settings
        SectionHeader(
          title: l10n?.general ?? 'General',
          isCategoryDivider: true,
          brandColor: brandColor,
          padding: const EdgeInsets.symmetric(horizontal: 20),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AppMenuTile(
            icon: Icons.language_rounded,
            title: l10n?.language ?? 'Language',
            subtitle: _languageLabel(currentLocale),
            brandColor: brandColor,
            onTap: () {
              Navigator.of(context).push(
                RtlSlideRoute(page: const LanguagePage()),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AppMenuTile(
            icon: Icons.calendar_month_rounded,
            title: currentLocale.languageCode == 'fa'
                ? 'تقویم و گاه‌شماری'
                : (currentLocale.languageCode == 'ps'
                    ? 'کلیز او تقویم'
                    : 'Calendar System'),
            subtitle: AppController.instance.calendarType.label(currentLocale),
            brandColor: brandColor,
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
            onTap: () => showCalendarPickerSheet(
              context,
              currentLocale: currentLocale,
              brandColor: brandColor,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AppMenuTile(
            icon: Icons.notifications_active_outlined,
            title: l10n?.notifications ?? 'Notifications',
            subtitle: l10n?.notificationSettingsSubtitle ??
                'Alerts, sound, vibration & banners',
            brandColor: brandColor,
            onTap: () {
              SystemNotificationService.instance
                  .openSystemNotificationSettings();
            },
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AppMenuTile(
            icon: Icons.tune_outlined,
            title: l10n?.notificationSettings ?? 'Notification Preferences',
            subtitle: 'Manage in-app, push & email alert categories',
            brandColor: brandColor,
            onTap: () => pushSignedIn<void>(
              context,
              CustomerNotificationPreferencesPage(brandColor: brandColor),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SettingsClearCacheTile(
            brandColor: brandColor,
            currentLocale: currentLocale,
          ),
        ),
        const SizedBox(height: 24),

        // Security & Privacy
        SectionHeader(
          title: l10n?.securityAndPrivacy ?? 'Security & Privacy',
          isCategoryDivider: true,
          brandColor: brandColor,
          padding: const EdgeInsets.symmetric(horizontal: 20),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AppMenuTile(
            icon: Icons.shield_outlined,
            title: l10n?.security ?? 'Security',
            subtitle: l10n?.securitySubtitle ??
                'Two-factor authentication, Biometrics, Password',
            brandColor: brandColor,
            onTap: () =>
                pushSignedIn<void>(context, const SecuritySettingsPage()),
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AppMenuTile(
            key: const ValueKey('settings_privacy_tile'),
            icon: Icons.lock_outline_rounded,
            title: l10n?.privacy ?? 'Privacy',
            subtitle: l10n?.privacySubtitle ??
                'Privacy policy, data practices & account deletion',
            brandColor: brandColor,
            onTap: () {
              Navigator.of(context).push(
                RtlSlideRoute(
                  page: PrivacyPolicyPage(brandColor: brandColor),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 24),

        // Orders & Purchases
        SectionHeader(
          title: l10n?.ordersAndPurchases ?? 'Orders & Purchases',
          isCategoryDivider: true,
          brandColor: brandColor,
          padding: const EdgeInsets.symmetric(horizontal: 20),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AppMenuTile(
            icon: Icons.shopping_cart_outlined,
            title: l10n?.myCart ?? 'My Cart',
            subtitle: cartCount == 0
                ? (l10n?.cartEmpty ?? 'Your cart is empty')
                : (l10n?.cartItemsWaiting(cartCount) ??
                    '$cartCount items waiting for checkout'),
            brandColor: brandColor,
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: cartCount > 0
                    ? brandColor
                    : (isDark
                        ? const Color(0xFF2C394A)
                        : Colors.grey.shade300),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$cartCount',
                style: TextStyle(
                  color: cartCount > 0
                      ? Colors.white
                      : (isDark ? Colors.grey.shade400 : Colors.grey.shade700),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            onTap: () => showCartBottomSheet(context, brandColor),
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AppMenuTile(
            icon: Icons.shopping_bag_outlined,
            title: l10n?.myOrders ?? 'My Orders',
            subtitle: l10n?.ordersSubtitle ??
                'Track active, completed & cancelled orders',
            brandColor: brandColor,
            onTap: () => pushSignedIn<void>(
              context,
              MyOrdersPage(brandColor: brandColor),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AppMenuTile(
            icon: Icons.credit_card_outlined,
            title: l10n?.myPayments ?? 'My Payments',
            subtitle: l10n?.paymentsSubtitle ??
                'Saved cards, wallet & billing receipts',
            brandColor: brandColor,
            onTap: () => pushSignedIn<void>(
              context,
              MyPaymentsPage(brandColor: brandColor),
            ),
          ),
        ),
      ],
    );
  }
}
