import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:layatanahi_mobile/components/app_dialogs.dart';
import 'package:layatanahi_mobile/components/app_menu_tile.dart';
import 'package:layatanahi_mobile/components/app_segmented_tabs.dart';
import 'package:layatanahi_mobile/components/section_header.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/language_page.dart';
import 'package:layatanahi_mobile/layouts/rtl_slide_route.dart';
import 'package:layatanahi_mobile/services/system_notification_service.dart';
import 'package:layatanahi_mobile/widgets/cart_bottom_sheet.dart';

/// Full-screen Settings layout (without bottom navigation bar).
///
/// Features:
/// - Direction-aware navigation arrow:
///   * In LTR: `<- Settings` (back arrow points left, page slides in from right)
///   * In RTL: `Settings ->` (back arrow points right, page slides in from left)
/// - Single unified Theme Selector:
///   * System, Light, and Dark modes using [AppSegmentedTabs]
///   * Instantly applies theme across the whole app
/// - Dedicated Language Page navigation
/// - Standardized info dialogs using [showAppInfoDialog] and [showAppSupportDialog]
class SettingsLayout extends StatefulWidget {
  const SettingsLayout({super.key});

  @override
  State<SettingsLayout> createState() => _SettingsLayoutState();
}

class _SettingsLayoutState extends State<SettingsLayout> {
  static const Color brandColor = Colors.cyan;

  void _onThemeSelected(ThemeMode mode) {
    AppController.instance.setThemeMode(mode);
  }

  String _getLanguageLabel(Locale locale) {
    if (locale.languageCode == 'ps') return 'پښتو (Pashto)';
    if (locale.languageCode == 'fa') return 'دری (Dari - Afghan)';
    return 'English (US)';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final themeOptions = [
      SegmentItem(
        value: ThemeMode.light,
        label: l10n?.themeLight ?? 'Light',
        icon: Icons.wb_sunny_rounded,
      ),
      SegmentItem(
        value: ThemeMode.system,
        label: l10n?.themeSystem ?? 'System',
        icon: Icons.brightness_auto_rounded,
      ),
      SegmentItem(
        value: ThemeMode.dark,
        label: l10n?.themeDark ?? 'Dark',
        icon: Icons.nightlight_round,
      ),
    ];

    return ListenableBuilder(
      listenable: AppController.instance,
      builder: (context, _) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final currentThemeMode = AppController.instance.themeMode;
        final currentLocale = AppController.instance.locale;
        final isRtl = Directionality.of(context) == TextDirection.rtl;

        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: Icon(isRtl ? Icons.arrow_forward : Icons.arrow_back),
              tooltip: l10n?.back ?? 'Back',
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Text(
              l10n?.settings ?? 'Settings',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            centerTitle: false,
            actions: [
              IconButton(
                icon: const Icon(Icons.headset_mic_outlined),
                tooltip: l10n?.support ?? 'Support',
                onPressed: () => showAppSupportDialog(
                  context,
                  title: l10n?.supportAndHelp ?? 'Support & Help',
                  message: l10n?.supportDialogMessage ??
                      'Need help with Layatanahi? Reach out to our 24/7 support team or email us at support@layatanahi.com',
                  brandColor: brandColor,
                  closeText: l10n?.close ?? 'Close',
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            children: [
              // Section: Appearance & Theme
              SectionHeader(
                title: l10n?.appearanceAndTheme ?? 'Appearance & Theme',
                isCategoryDivider: true,
                brandColor: brandColor,
                padding: const EdgeInsets.symmetric(horizontal: 20),
              ),
              const SizedBox(height: 10),

              // Interactive Theme Mode Tabs (Clickable Pills using AppSegmentedTabs)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AppSegmentedTabs<ThemeMode>(
                  items: themeOptions,
                  selectedValue: currentThemeMode,
                  brandColor: brandColor,
                  onSelected: _onThemeSelected,
                ),
              ),
              const SizedBox(height: 16),

              // Section: General Settings
              SectionHeader(
                title: l10n?.general ?? 'General',
                isCategoryDivider: true,
                brandColor: brandColor,
                padding: const EdgeInsets.symmetric(horizontal: 20),
              ),
              const SizedBox(height: 8),

              // Language Tile
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AppMenuTile(
                  icon: Icons.language_rounded,
                  title: l10n?.language ?? 'Language',
                  subtitle: _getLanguageLabel(currentLocale),
                  brandColor: brandColor,
                  onTap: () {
                    Navigator.of(context).push(
                      RtlSlideRoute(page: const LanguagePage()),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),

              // Notification Settings Tile (Directs to Android System Notification Settings)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AppMenuTile(
                  icon: Icons.notifications_active_outlined,
                  title: l10n?.notifications ?? 'Notifications',
                  subtitle: l10n?.notificationSettingsSubtitle ?? 'Alerts, sound, vibration & banners',
                  brandColor: brandColor,
                  onTap: () {
                    SystemNotificationService.instance.openSystemNotificationSettings();
                  },
                ),
              ),
              const SizedBox(height: 24),

              // Section: Security & Privacy
              SectionHeader(
                title: l10n?.securityAndPrivacy ?? 'Security & Privacy',
                isCategoryDivider: true,
                brandColor: brandColor,
                padding: const EdgeInsets.symmetric(horizontal: 20),
              ),
              const SizedBox(height: 8),

              // Security Button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AppMenuTile(
                  icon: Icons.shield_outlined,
                  title: l10n?.security ?? 'Security',
                  subtitle: l10n?.securitySubtitle ?? 'Two-factor authentication, Biometrics, Password',
                  brandColor: brandColor,
                  onTap: () => showAppInfoDialog(
                    context,
                    title: l10n?.security ?? 'Security',
                    message: 'Security settings and features will be implemented in an upcoming update.',
                    brandColor: brandColor,
                    actionText: l10n?.ok ?? 'OK',
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // Privacy Button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AppMenuTile(
                  icon: Icons.lock_outline_rounded,
                  title: l10n?.privacy ?? 'Privacy',
                  subtitle: l10n?.privacySubtitle ?? 'Data permissions, Activity log, Analytics',
                  brandColor: brandColor,
                  onTap: () => showAppInfoDialog(
                    context,
                    title: l10n?.privacy ?? 'Privacy',
                    message: 'Privacy controls and policy details will be configured here soon.',
                    brandColor: brandColor,
                    actionText: l10n?.ok ?? 'OK',
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Section: Orders & Purchases
              SectionHeader(
                title: l10n?.ordersAndPurchases ?? 'Orders & Purchases',
                isCategoryDivider: true,
                brandColor: brandColor,
                padding: const EdgeInsets.symmetric(horizontal: 20),
              ),
              const SizedBox(height: 8),

              // Cart Tile with real-time product count
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AppMenuTile(
                  icon: Icons.shopping_cart_outlined,
                  title: l10n?.myCart ?? 'My Cart',
                  subtitle: AppController.instance.cartItemCount == 0
                      ? (l10n?.cartEmpty ?? 'Your cart is empty')
                      : (l10n?.cartItemsWaiting(AppController.instance.cartItemCount) ??
                          '${AppController.instance.cartItemCount} items waiting for checkout'),
                  brandColor: brandColor,
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppController.instance.cartItemCount > 0
                          ? brandColor
                          : (isDark ? const Color(0xFF2C394A) : Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${AppController.instance.cartItemCount}',
                      style: TextStyle(
                        color: AppController.instance.cartItemCount > 0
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
              const SizedBox(height: 32),
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Preview for Settings Layout
// ---------------------------------------------------------------------------
@Preview(name: 'Settings Layout Preview')
Widget previewSettingsLayout() {
  return MaterialApp(
    theme: ThemeData(
      colorSchemeSeed: Colors.cyan,
      useMaterial3: true,
    ),
    home: const SettingsLayout(),
  );
}
