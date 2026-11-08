import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/language_page.dart';
import 'package:layatanahi_mobile/layouts/rtl_slide_route.dart';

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

  static const List<_ThemeModeOption> _themeOptions = [
    _ThemeModeOption(
      mode: ThemeMode.light,
      label: 'Light',
      icon: Icons.wb_sunny_rounded,
    ),
    _ThemeModeOption(
      mode: ThemeMode.system,
      label: 'System',
      icon: Icons.brightness_auto_rounded,
    ),
    _ThemeModeOption(
      mode: ThemeMode.dark,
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
        final currentThemeMode = AppController.instance.themeMode;
        final currentLocale = AppController.instance.locale;
        final isDark = Theme.of(context).brightness == Brightness.dark;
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

              // Interactive Theme Mode Tabs (Clickable Pills)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1B232D) : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark ? const Color(0xFF2C394A) : Colors.grey.shade200,
                    ),
                  ),
                  child: Row(
                    children: _themeOptions.map((opt) {
                      final isSelected = currentThemeMode == opt.mode;
                      return Expanded(
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              _onThemeSelected(opt.mode);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? brandColor
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: brandColor.withValues(alpha: 0.4),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    opt.icon,
                                    size: 18,
                                    color: isSelected
                                        ? Colors.white
                                        : (isDark ? Colors.grey.shade400 : Colors.grey.shade700),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    opt.label,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                      color: isSelected
                                          ? Colors.white
                                          : (isDark ? Colors.grey.shade300 : Colors.grey.shade800),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
          const SizedBox(height: 16),

          // Section: General Settings
          _buildSectionHeader('General'),
          const SizedBox(height: 8),

          // Language Tile (Navigates to LanguagePage via RtlSlideRoute)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildSettingTile(
              context: context,
              isDark: isDark,
              isRtl: isRtl,
              icon: Icons.language_rounded,
              title: 'Language',
              subtitle: _getLanguageLabel(currentLocale),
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

          // Security Button (Independent rounded tile with clipped ripple)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildSettingTile(
              context: context,
              isDark: isDark,
              isRtl: isRtl,
              icon: Icons.shield_outlined,
              title: 'Security',
              subtitle: 'Two-factor authentication, Biometrics, Password',
              onTap: () => _showPlaceholderDialog(
                'Security',
                'Security settings and features will be implemented in an upcoming update.',
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Privacy Button (Independent rounded tile with clipped ripple)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildSettingTile(
              context: context,
              isDark: isDark,
              isRtl: isRtl,
              icon: Icons.lock_outline_rounded,
              title: 'Privacy',
              subtitle: 'Data permissions, Activity log, Analytics',
              onTap: () => _showPlaceholderDialog(
                'Privacy',
                'Privacy controls and policy details will be configured here soon.',
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  },
);
  }

  Widget _buildSettingTile({
    required BuildContext context,
    required bool isDark,
    required bool isRtl,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final borderRadius = BorderRadius.circular(16);

    return Material(
      color: isDark ? const Color(0xFF1B232D) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius,
        side: BorderSide(
          color: isDark ? const Color(0xFF2C394A) : Colors.grey.shade200,
        ),
      ),
      clipBehavior: Clip.antiAlias, // Ensures hover, splash, and long-press ripples NEVER break the rounded corners
      child: InkWell(
        borderRadius: borderRadius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: const Color(0x2600BCD4),
                child: Icon(icon, color: brandColor, size: 22),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                isRtl ? Icons.chevron_left : Icons.chevron_right,
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade500,
                size: 20,
              ),
            ],
          ),
        ),
      ),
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

class _ThemeModeOption {
  final ThemeMode mode;
  final String label;
  final IconData icon;

  const _ThemeModeOption({
    required this.mode,
    required this.label,
    required this.icon,
  });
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
