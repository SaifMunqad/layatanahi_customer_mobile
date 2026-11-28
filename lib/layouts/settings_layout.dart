import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:layatanahi_mobile/components/account_auth_tile.dart';
import 'package:layatanahi_mobile/components/app_dialogs.dart';
import 'package:layatanahi_mobile/components/section_header.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/profile/settings_sections.dart';
import 'package:layatanahi_mobile/widgets/app_segmented_tabs.dart';

/// Full-screen Settings layout (without bottom navigation bar).
///
/// Features:
/// - Direction-aware navigation arrow (LTR back vs RTL forward)
/// - Unified Theme Selector (`Light`, `System`, `Dark`) via [AppSegmentedTabs]
/// - Dedicated Language, Calendar, Notifications, Security, and Purchases rows
class SettingsLayout extends StatefulWidget {
  /// Creates a [SettingsLayout].
  const SettingsLayout({super.key});

  @override
  State<SettingsLayout> createState() => _SettingsLayoutState();
}

class _SettingsLayoutState extends State<SettingsLayout> {
  static const Color brandColor = Colors.cyan;

  void _onThemeSelected(ThemeMode mode) {
    AppController.instance.setThemeMode(mode);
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
              SectionHeader(
                title: l10n?.accountSection ?? 'Account',
                isCategoryDivider: true,
                brandColor: brandColor,
                padding: const EdgeInsets.symmetric(horizontal: 20),
              ),
              const SizedBox(height: 8),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    SwitchAccountTile(brandColor: brandColor),
                    AccountAuthTile(brandColor: brandColor),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SectionHeader(
                title: l10n?.appearanceAndTheme ?? 'Appearance & Theme',
                isCategoryDivider: true,
                brandColor: brandColor,
                padding: const EdgeInsets.symmetric(horizontal: 20),
              ),
              const SizedBox(height: 10),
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
              SettingsPreferenceSections(
                brandColor: brandColor,
                currentLocale: currentLocale,
              ),
              const SizedBox(height: 32),
            ],
          ),
        );
      },
    );
  }
}

/// Interactive preview for [SettingsLayout].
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
