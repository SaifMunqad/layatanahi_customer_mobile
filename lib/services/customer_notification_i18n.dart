import 'dart:ui';

import 'package:layatanahi_mobile/services/notifications/notification_i18n_en.dart';
import 'package:layatanahi_mobile/services/notifications/notification_i18n_fa_af.dart';
import 'package:layatanahi_mobile/services/notifications/notification_i18n_ps.dart';

/// Translates backend notification keys (`components.notifications.*`), category
/// labels, and interpolates `:placeholder` tokens from `metadata` across `en`,
/// `fa_AF` (Dari), and `ps` (Pashto).
///
/// Mirrors keys from `translations/{en,fa_AF,ps}/shared.json` and falls back
/// cleanly to the raw string if a translation key is unknown.
class CustomerNotificationI18n {
  CustomerNotificationI18n._();

  /// Supported customer notification preference category slugs.
  static const List<String> customerCategories = <String>[
    'orders',
    'delivery',
    'payments',
    'support',
    'account',
    'promotions',
  ];

  static const Map<String, Map<String, String>> _dictionaries = {
    'en': customerNotificationStringsEn,
    'fa_AF': customerNotificationStringsFaAf,
    'ps': customerNotificationStringsPs,
  };

  /// Maps a Flutter [Locale] to the backend locale code (`en`, `fa_AF`, or `ps`).
  static String normalizeLocaleCode(Locale locale) {
    final lang = locale.languageCode.toLowerCase();
    if (lang == 'ps') {
      return 'ps';
    }
    if (lang == 'fa' || lang == 'prs') {
      return 'fa_AF';
    }
    return 'en';
  }

  /// Resolves a backend i18n key (or raw text) and substitutes `:placeholder`
  /// tokens using [metadata].
  static String translate(
    String? rawKeyOrText, {
    Locale locale = const Locale('en'),
    Map<String, dynamic> metadata = const {},
  }) {
    final raw = rawKeyOrText?.trim() ?? '';
    if (raw.isEmpty) {
      return '';
    }

    final code = normalizeLocaleCode(locale);
    final dict = _dictionaries[code] ?? _dictionaries['en']!;
    final template = dict[raw] ?? _dictionaries['en']?[raw] ?? raw;

    return interpolate(template, metadata);
  }

  /// Substitutes `:token` placeholders in [template] using [metadata].
  static String interpolate(String template, Map<String, dynamic> metadata) {
    if (template.isEmpty || metadata.isEmpty || !template.contains(':')) {
      return template;
    }
    return template.replaceAllMapped(RegExp(r':([a-zA-Z0-9_]+)'), (match) {
      final key = match.group(1);
      if (key == null || !metadata.containsKey(key)) {
        return match.group(0) ?? '';
      }
      final val = metadata[key];
      if (val == null) {
        return '';
      }
      return val.toString();
    });
  }

  /// Returns the localized label for a notification [category] slug.
  static String categoryLabel(
    String category, {
    Locale locale = const Locale('en'),
  }) {
    final normalized = category.trim().toLowerCase();
    final key = 'components.notifications.categories.$normalized';
    final code = normalizeLocaleCode(locale);
    final translated = _dictionaries[code]?[key] ?? _dictionaries['en']?[key];
    if (translated != null && translated.isNotEmpty) {
      return translated;
    }
    if (normalized.isEmpty) {
      return '';
    }
    return normalized[0].toUpperCase() + normalized.substring(1);
  }
}
