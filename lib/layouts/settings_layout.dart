import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/language_page.dart';
import 'package:layatanahi_mobile/layouts/rtl_slide_route.dart';
import 'package:layatanahi_mobile/widgets/app_menu_tile.dart';
import 'package:layatanahi_mobile/widgets/app_segmented_tabs.dart';
import 'package:layatanahi_mobile/widgets/cart_bottom_sheet.dart';

/// Full-screen Settings layout (without bottom navigation bar).
///
/// Features:
/// - Direction-aware navigation arrow:
///   * In LTR: `<- Settings` (back arrow points left, page slides in from right)
///   * In RTL: `Settings ->` (back arrow points right, page slides in from left)
/// - Single unified Theme Selector:
///   * System, Light, and Dark modes
///   * High-contrast active selection state (distinct Cyan glow, badge, and border)
///   * Supports direct clicking and horizontal dragging/swiping
///   * Instantly applies theme across the whole app
/// - Dedicated Language Page navigation
/// - Security & Privacy placeholders
/// - Support button dialog
class SettingsLayout extends StatefulWidget {
  const SettingsLayout({super.key});

  @override
  State<SettingsLayout> createState() => _SettingsLayoutState();
}

class _SettingsLayoutState extends State<SettingsLayout> {
  static const Color brandColor = Colors.cyan;

  static const List<SegmentItem<ThemeMode>> _themeOptions = [
    SegmentItem(
      value: ThemeMode.light,
      label: 'Light',
      icon: Icons.wb_sunny_rounded,
    ),
    SegmentItem(
      value: ThemeMode.system,
      label: 'System',
      icon: Icons.brightness_auto_rounded,
    ),
    SegmentItem(
      value: ThemeMode.dark,
      label: 'Dark',
      icon: Icons.nightlight_round,
    ),
  ];

  void _onThemeSelected(ThemeMode mode) {
    AppController.instance.setThemeMode(mode);
  }

  void _showPlaceholderDialog(String title, String description) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              const Icon(Icons.info_outline, color: brandColor),
              const SizedBox(width: 10),
              Text(title),
            ],
          ),
          content: Text(description),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK', style: TextStyle(color: brandColor)),
            ),
          ],
        );
      },
    );
  }

  void _showSupportDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.headset_mic_rounded, color: brandColor),
              SizedBox(width: 10),
              Text('Support & Help'),
            ],
          ),
          content: const Text(
            'Need help with Layatanahi? Reach out to our 24/7 support team or email us at support@layatanahi.com',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close', style: TextStyle(color: brandColor)),
            ),
          ],
        );
      },
    );
  }

  String _getLanguageLabel(Locale locale) {
    if (locale.languageCode == 'ps') return 'پښتو (Pashto)';
    if (locale.languageCode == 'fa') return 'دری (Dari - Afghan)';
    return 'English (US)';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppController.instance,
      builder: (context, _) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final currentThemeMode = AppController.instance.themeMode;
        final currentLocale = AppController.instance.locale;
        final isRtl = Directionality.of(context) == TextDirection.rtl;

        return Scaffold(
          appBar: AppBar(
            // In LTR: arrow points left (<- Settings)
            // In RTL: arrow points right (Settings ->)
            leading: IconButton(
              icon: Icon(isRtl ? Icons.arrow_forward : Icons.arrow_back),
              tooltip: 'Back',
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: const Text(
              'Settings',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            centerTitle: false,
            actions: [
              IconButton(
                icon: const Icon(Icons.headset_mic_outlined),
                tooltip: 'Support',
                onPressed: _showSupportDialog,
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            children: [
              // Section: Appearance & Theme
              _buildSectionHeader('Appearance & Theme'),
              const SizedBox(height: 10),

              // Interactive Theme Mode Tabs (Clickable Pills using AppSegmentedTabs)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AppSegmentedTabs<ThemeMode>(
                  items: _themeOptions,
                  selectedValue: currentThemeMode,
                  brandColor: brandColor,
                  onSelected: _onThemeSelected,
                ),
              ),
              const SizedBox(height: 16),
          const SizedBox(height: 16),

          // Section: General Settings
          _buildSectionHeader('General'),
          const SizedBox(height: 8),

          // Language Tile (Navigates to LanguagePage via RtlSlideRoute)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: AppMenuTile(
              icon: Icons.language_rounded,
              title: 'Language',
              subtitle: _getLanguageLabel(currentLocale),
              brandColor: brandColor,
              onTap: () {
                Navigator.of(context).push(
                  RtlSlideRoute(page: const LanguagePage()),
                );
              },
            ),
          ),
          const SizedBox(height: 24),

          // Section: Security & Privacy
          _buildSectionHeader('Security & Privacy'),
          const SizedBox(height: 8),

          // Security Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: AppMenuTile(
              icon: Icons.shield_outlined,
              title: 'Security',
              subtitle: 'Two-factor authentication, Biometrics, Password',
              brandColor: brandColor,
              onTap: () => _showPlaceholderDialog(
                'Security',
                'Security settings and features will be implemented in an upcoming update.',
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Privacy Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: AppMenuTile(
              icon: Icons.lock_outline_rounded,
              title: 'Privacy',
              subtitle: 'Data permissions, Activity log, Analytics',
              brandColor: brandColor,
              onTap: () => _showPlaceholderDialog(
                'Privacy',
                'Privacy controls and policy details will be configured here soon.',
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Section: Orders & Purchases
          _buildSectionHeader('Orders & Purchases'),
          const SizedBox(height: 8),

          // Cart Tile with real-time product count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: AppMenuTile(
              icon: Icons.shopping_cart_outlined,
              title: 'My Cart',
              subtitle: AppController.instance.cartItemCount == 0
                  ? 'Your cart is empty'
                  : '${AppController.instance.cartItemCount} items waiting for checkout',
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

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
          color: brandColor,
        ),
      ),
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
