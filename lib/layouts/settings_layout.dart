import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:layatanahi_mobile/components/account_auth_tile.dart';
import 'package:layatanahi_mobile/components/app_dialogs.dart';
import 'package:layatanahi_mobile/components/app_menu_tile.dart';
import 'package:layatanahi_mobile/components/app_segmented_tabs.dart';
import 'package:layatanahi_mobile/components/section_header.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/auth_guard.dart';
import 'package:layatanahi_mobile/layouts/language_page.dart';
import 'package:layatanahi_mobile/layouts/log_files_page.dart';
import 'package:layatanahi_mobile/layouts/rtl_slide_route.dart';
import 'package:layatanahi_mobile/layouts/security_settings_page.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/services/app_database.dart';
import 'package:layatanahi_mobile/services/app_date_formatter.dart';
import 'package:layatanahi_mobile/services/system_notification_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';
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

  void _showCalendarDialog(BuildContext context, Locale currentLocale) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();

    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.calendar_month_rounded, color: brandColor, size: 26),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          currentLocale.languageCode == 'fa'
                              ? 'انتخاب تقویم'
                              : (currentLocale.languageCode == 'ps' ? 'د کلیز ټاکنه' : 'Select Calendar System'),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    currentLocale.languageCode == 'fa'
                        ? 'تاریخ‌ها، سفارش‌ها و نشست‌ها طبق تقویم مورد نظر شما نمایش داده می‌شوند.'
                        : (currentLocale.languageCode == 'ps'
                            ? 'نیټې، سپارښتنې او ناستې به ستاسو د خوښې کلیز سره سم وښودل شي.'
                            : 'Dates, orders, and sessions will be formatted according to your preferred calendar.'),
                    style: TextStyle(
                      fontSize: 12.5,
                      color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...AppCalendarType.values.map((type) {
                    final isSelected = AppController.instance.calendarType == type;
                    final preview = AppDateFormatter.getCalendarPreview(type, now, currentLocale);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          AppController.instance.setCalendarType(type);
                          Navigator.of(ctx).pop();
                          AppToast.info(
                            currentLocale.languageCode == 'fa'
                                ? 'تقویم به ${type.label(currentLocale)} تنظیم شد.'
                                : (currentLocale.languageCode == 'ps'
                                    ? 'کلیز ${type.label(currentLocale)} ته وټاکل شو.'
                                    : 'Calendar set to ${type.label(currentLocale)}.'),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? brandColor.withValues(alpha: 0.12)
                                : (isDark ? const Color(0xFF1E293B) : Colors.grey.shade50),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected
                                  ? brandColor
                                  : (isDark ? const Color(0xFF334155) : Colors.grey.shade300),
                              width: isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                                color: isSelected ? brandColor : (isDark ? Colors.grey.shade600 : Colors.grey.shade400),
                                size: 22,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      type.label(currentLocale),
                                      style: TextStyle(
                                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                        fontSize: 14,
                                        color: isSelected ? brandColor : null,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      type.subtitle(currentLocale),
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: brandColor.withValues(alpha: 0.08),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        'Preview: $preview',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: brandColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (isSelected)
                                const Icon(Icons.verified_rounded, color: Colors.green, size: 20),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showEndpointDialog(BuildContext context) {
    final currentCustom = ApiConfig.customBaseUrl ?? '';
    final controller = TextEditingController(text: currentCustom);

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final currentText = controller.text.trim();
            final preview = currentText.isNotEmpty
                ? ApiConfig.normalizeEndpoint(currentText)
                : ApiConfig.baseUrl;

            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Row(
                children: [
                  Icon(Icons.dns_rounded, color: brandColor),
                  SizedBox(width: 8),
                  Text('Server Endpoint', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Enter your backend endpoint. You can specify either http:// or https:// (e.g. http://192.168.1.5:8000 or https://xya.sd).',
                      style: TextStyle(fontSize: 12.5),
                    ),
                    const SizedBox(height: 12),
                    // Quick protocol toggle chips
                    Row(
                      children: [
                        const Text('Protocol: ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                        const SizedBox(width: 4),
                        ActionChip(
                          label: const Text('http://', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          onPressed: () {
                            var text = controller.text.trim();
                            if (text.startsWith('https://')) {
                              text = 'http://${text.substring(8)}';
                            } else if (text.startsWith('https/')) {
                              text = 'http://${text.substring(6)}';
                            } else if (text.startsWith('http/')) {
                              text = 'http://${text.substring(5)}';
                            } else if (!text.startsWith('http://')) {
                              text = 'http://$text';
                            }
                            controller.text = text;
                            controller.selection = TextSelection.fromPosition(TextPosition(offset: text.length));
                            setDialogState(() {});
                          },
                        ),
                        const SizedBox(width: 6),
                        ActionChip(
                          label: const Text('https://', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          onPressed: () {
                            var text = controller.text.trim();
                            if (text.startsWith('http://')) {
                              text = 'https://${text.substring(7)}';
                            } else if (text.startsWith('http/')) {
                              text = 'https://${text.substring(5)}';
                            } else if (text.startsWith('https/')) {
                              text = 'https://${text.substring(6)}';
                            } else if (!text.startsWith('https://')) {
                              text = 'https://$text';
                            }
                            controller.text = text;
                            controller.selection = TextSelection.fromPosition(TextPosition(offset: text.length));
                            setDialogState(() {});
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: controller,
                      autofocus: true,
                      onChanged: (_) => setDialogState(() {}),
                      decoration: InputDecoration(
                        hintText: 'http://192.168.1.5:8000 or https://xya.sd',
                        labelText: 'Server URL / Host',
                        prefixIcon: const Icon(Icons.link_rounded),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 18),
                          onPressed: () {
                            controller.clear();
                            setDialogState(() {});
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? const Color(0xFF1B232D)
                            : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? const Color(0xFF2C394A)
                              : Colors.grey.shade300,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Resolved Endpoint:', style: TextStyle(fontSize: 10.5, color: Colors.grey)),
                          const SizedBox(height: 2),
                          SelectableText(
                            preview,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: preview.startsWith('https') ? Colors.green : Colors.orange,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    ApiConfig.setCustomBaseUrl(null);
                    AppDatabase.instance.savePreference('custom_server_endpoint', '');
                    Navigator.of(ctx).pop();
                    setState(() {});
                    AppDataManager.instance.syncFromBackend();
                    AppToast.info('Reset endpoint to default (${ApiConfig.baseUrl})');
                  },
                  child: const Text('Reset Default', style: TextStyle(color: Colors.red)),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: brandColor),
                  onPressed: () {
                    final input = controller.text.trim();
                    ApiConfig.setCustomBaseUrl(input.isNotEmpty ? input : null);
                    AppDatabase.instance.savePreference('custom_server_endpoint', input);
                    Navigator.of(ctx).pop();
                    setState(() {});
                    AppDataManager.instance.syncFromBackend();
                    AppToast.success('Saved endpoint: ${ApiConfig.baseUrl}');
                  },
                  child: const Text('Save & Reconnect'),
                ),
              ],
            );
          },
        );
      },
    );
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
              // Section: Account (Sign In / Sign Out)
              SectionHeader(
                title: l10n?.accountSection ?? 'Account',
                isCategoryDivider: true,
                brandColor: brandColor,
                padding: const EdgeInsets.symmetric(horizontal: 20),
              ),
              const SizedBox(height: 8),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: AccountAuthTile(brandColor: brandColor),
              ),
              const SizedBox(height: 24),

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

              // Calendar System Tile
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AppMenuTile(
                  icon: Icons.calendar_month_rounded,
                  title: currentLocale.languageCode == 'fa'
                      ? 'تقویم و گاه‌شماری'
                      : (currentLocale.languageCode == 'ps' ? 'کلیز او تقویم' : 'Calendar System'),
                  subtitle: AppController.instance.calendarType.label(currentLocale),
                  brandColor: brandColor,
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                  onTap: () => _showCalendarDialog(context, currentLocale),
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

              // Section: Developer & Server Environment
              SectionHeader(
                title: 'Developer & Server Endpoint',
                isCategoryDivider: true,
                brandColor: brandColor,
                padding: const EdgeInsets.symmetric(horizontal: 20),
              ),
              const SizedBox(height: 8),

              // Server Endpoint Configuration Tile
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AppMenuTile(
                  icon: Icons.dns_outlined,
                  title: 'Server Endpoint',
                  subtitle: ApiConfig.baseUrl,
                  brandColor: brandColor,
                  trailing: const Icon(Icons.edit_outlined, size: 18),
                  onTap: () => _showEndpointDialog(context),
                ),
              ),
              const SizedBox(height: 8),

              // Clear Cache & Reload Tile
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AppMenuTile(
                  icon: Icons.cleaning_services_outlined,
                  title: 'Clear Cache & Reload Data',
                  subtitle: 'Purges SQLite product cache and refetches from backend',
                  brandColor: brandColor,
                  trailing: const Icon(Icons.refresh_rounded, size: 18),
                  onTap: () async {
                    await AppDataManager.instance.clearProductsCache();
                    AppToast.success('Product cache cleared! Reloaded from server.');
                  },
                ),
              ),
              const SizedBox(height: 8),

              // Log Files & System Errors Tile
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AppMenuTile(
                  icon: Icons.bug_report_outlined,
                  title: 'Log Files & System Errors',
                  subtitle: 'View persistent error logs, network diagnostics & stack traces',
                  brandColor: brandColor,
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                  onTap: () {
                    Navigator.of(context).push(
                      RtlSlideRoute(page: LogFilesPage(brandColor: brandColor)),
                    );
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
                  onTap: () => pushSignedIn<void>(context, const SecuritySettingsPage()),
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
