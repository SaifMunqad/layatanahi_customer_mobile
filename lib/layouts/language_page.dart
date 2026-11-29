import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/services/profile/customer_profile_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Language option model.
class LanguageOption {
  final String code;
  final String? countryCode;
  final String englishName;
  final String nativeName;
  final String flag;

  const LanguageOption({
    required this.code,
    this.countryCode,
    required this.englishName,
    required this.nativeName,
    required this.flag,
  });

  Locale get locale => Locale(code, countryCode);

  bool matches(Locale l) {
    if (countryCode != null) {
      return l.languageCode == code && l.countryCode == countryCode;
    }
    return l.languageCode == code;
  }
}

/// A dedicated full-page language selector.
///
/// Users select their desired language (English, Pashto, or Dari/Persian).
/// An "Apply & Restart App" button appears at the bottom once selected.
/// Clicking "Apply" updates the app locale and rebuilds/re-opens the app.
class LanguagePage extends StatefulWidget {
  const LanguagePage({super.key});

  @override
  State<LanguagePage> createState() => _LanguagePageState();
}

class _LanguagePageState extends State<LanguagePage> {
  static const Color brandColor = Colors.cyan;

  static const List<LanguageOption> supportedLanguages = [
    LanguageOption(
      code: 'en',
      englishName: 'English',
      nativeName: 'English (US)',
      flag: '🇺🇸',
    ),
    LanguageOption(
      code: 'ps',
      englishName: 'Pashto',
      nativeName: 'پښتو',
      flag: '🇦🇫',
    ),
    LanguageOption(
      code: 'fa',
      countryCode: 'AF',
      englishName: 'Dari (Persian Afghan)',
      nativeName: 'دری (افغانستان)',
      flag: '🇦🇫',
    ),
  ];

  late LanguageOption _selectedLanguage;

  @override
  void initState() {
    super.initState();
    final currentLocale = AppController.instance.locale;
    _selectedLanguage = supportedLanguages.firstWhere(
      (lang) => lang.matches(currentLocale),
      orElse: () => supportedLanguages.first,
    );
  }

  void _applyLanguage() {
    final l10n = AppLocalizations.of(context);
    // Apply language globally
    AppController.instance.setLocale(_selectedLanguage.locale);
    unawaited(
      CustomerProfileService.instance
          .syncLanguagePreference(_selectedLanguage.locale)
          .catchError((_) => null),
    );

    // Pop all pages to re-open/return to the freshly rebuilt app root
    Navigator.of(context).popUntil((route) => route.isFirst);

    AppToast.info(
      l10n?.languageChangedTo(_selectedLanguage.nativeName) ??
          'Language changed to ${_selectedLanguage.nativeName}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      appBar: AppBar(
        // In LTR: arrow points left (<- Language)
        // In RTL: arrow points right (Language ->)
        leading: IconButton(
          icon: Icon(isRtl ? Icons.arrow_forward : Icons.arrow_back),
          tooltip: l10n?.back ?? 'Back',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          l10n?.language ?? 'Language',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Text(
                l10n?.selectLanguageDescription ??
                    'Select your preferred application language. Changes will take effect immediately upon applying.',
                style: TextStyle(color: isDark ? Colors.grey.shade400 : Colors.grey.shade600),
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: supportedLanguages.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final lang = supportedLanguages[index];
                  final isSelected = lang.code == _selectedLanguage.code &&
                      lang.countryCode == _selectedLanguage.countryCode;

                  return InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      setState(() {
                        _selectedLanguage = lang;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? brandColor.withValues(alpha: isDark ? 0.2 : 0.1)
                            : (isDark ? const Color(0xFF1E2630) : Colors.grey.shade50),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected
                              ? brandColor
                              : Colors.grey.withValues(alpha: 0.2),
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(lang.flag, style: const TextStyle(fontSize: 28)),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  lang.nativeName,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                    color: isSelected ? brandColor : null,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  lang.englishName,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            const CircleAvatar(
                              radius: 12,
                              backgroundColor: brandColor,
                              child: Icon(Icons.check, size: 16, color: Colors.white),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            // Apply Button anchored at the bottom
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: brandColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 2,
                  ),
                  onPressed: _applyLanguage,
                  icon: const Icon(Icons.restart_alt_rounded),
                  label: Text(
                    l10n?.applyAndReopen(_selectedLanguage.nativeName) ??
                        'Apply & Re-open with ${_selectedLanguage.nativeName}',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Preview for Language Page
// ---------------------------------------------------------------------------
@Preview(name: 'Language Page Preview')
Widget previewLanguagePage() {
  return MaterialApp(
    theme: ThemeData(
      colorSchemeSeed: Colors.cyan,
      useMaterial3: true,
    ),
    home: const LanguagePage(),
  );
}
