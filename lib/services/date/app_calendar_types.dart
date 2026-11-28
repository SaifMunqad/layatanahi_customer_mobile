import 'package:flutter/material.dart';

/// Supported Calendar Systems in the application.
enum AppCalendarType {
  /// Follows the device / app system locale:
  /// - `fa` (Dari) or `ps` (Pashto) -> Solar Hijri (Afghanistan)
  /// - `ar` (Arabic) -> Islamic Hijri (Lunar)
  /// - others -> Gregorian
  system,

  /// Persian / Solar Hijri calendar (official calendar of Afghanistan).
  solarHijri,

  /// Islamic Lunar Hijri calendar.
  islamicHijri,

  /// Standard Western Gregorian calendar.
  gregorian,
}

/// Serialization and localized UI label helpers for [AppCalendarType].
extension AppCalendarTypeExtension on AppCalendarType {
  /// Persistence identifier stored in app preferences.
  String get id {
    switch (this) {
      case AppCalendarType.system:
        return 'system';
      case AppCalendarType.solarHijri:
        return 'solar_hijri';
      case AppCalendarType.islamicHijri:
        return 'islamic_hijri';
      case AppCalendarType.gregorian:
        return 'gregorian';
    }
  }

  /// Parses a persisted or user-supplied calendar name into [AppCalendarType].
  static AppCalendarType fromString(String? val) {
    switch (val?.toLowerCase()) {
      case 'solar_hijri':
      case 'persian':
      case 'shamsi':
      case 'afghanistan':
        return AppCalendarType.solarHijri;
      case 'islamic_hijri':
      case 'hijri':
      case 'qamari':
      case 'lunar':
        return AppCalendarType.islamicHijri;
      case 'gregorian':
      case 'miladi':
      case 'western':
        return AppCalendarType.gregorian;
      default:
        return AppCalendarType.system;
    }
  }

  /// Localized display title for calendar selection dialogs.
  String label(Locale locale) {
    final lang = locale.languageCode.toLowerCase();
    switch (this) {
      case AppCalendarType.system:
        if (lang == 'fa') {
          return 'پیش‌فرض سیستم (خودکار)';
        }
        if (lang == 'ps') {
          return 'د سیسټم اصلي (اتومات)';
        }
        return 'System Default (Auto)';
      case AppCalendarType.solarHijri:
        if (lang == 'fa') {
          return 'هجری خورشیدی / شمسی (افغانستان)';
        }
        if (lang == 'ps') {
          return 'لمریز هجري (افغانستان)';
        }
        return 'Solar Hijri / Persian (Afghanistan)';
      case AppCalendarType.islamicHijri:
        if (lang == 'fa') {
          return 'هجری قمری (اسلامی)';
        }
        if (lang == 'ps') {
          return 'سپوږمیز هجري (اسلامي)';
        }
        return 'Islamic Hijri (Lunar)';
      case AppCalendarType.gregorian:
        if (lang == 'fa') {
          return 'میلادی (گرگوری)';
        }
        if (lang == 'ps') {
          return 'میلادي (ګرګوري)';
        }
        return 'Gregorian (Standard)';
    }
  }

  /// Localized descriptive subtitle for calendar selection dialogs.
  String subtitle(Locale locale) {
    final lang = locale.languageCode.toLowerCase();
    switch (this) {
      case AppCalendarType.system:
        if (lang == 'fa') {
          return 'هماهنگ با زبان و منطقه جغرافیایی شما';
        }
        if (lang == 'ps') {
          return 'ستاسو د ژبې او سیمې سره سمون خوري';
        }
        return 'Matches your selected language and region';
      case AppCalendarType.solarHijri:
        if (lang == 'fa') {
          return 'ماه‌های افغانی: حمل، ثور، جوزا، سرطان...';
        }
        if (lang == 'ps') {
          return 'افغاني میاشتې: وری، غویی، غبرګولی...';
        }
        return 'Afghan Months: Hamal, Sawr, Jawza, Saratan...';
      case AppCalendarType.islamicHijri:
        if (lang == 'fa') {
          return 'تقویم هجری قمری (محرم، صفر، رمضان...)';
        }
        if (lang == 'ps') {
          return 'سپوږمیز اسلامي کلیز (محرم، صفر، روژه...)';
        }
        return 'Lunar Months: Muharram, Safar, Ramadan...';
      case AppCalendarType.gregorian:
        if (lang == 'fa') {
          return 'تقویم بین‌المللی میلادی (جنوری، فبروری...)';
        }
        if (lang == 'ps') {
          return 'نړیوال میلادي کلیز (جنوري، فبروري...)';
        }
        return 'International Calendar: January, February...';
    }
  }
}

/// Solar Hijri (Jalali) calendar date tuple.
class JalaliDate {
  /// Solar Hijri year.
  final int year;

  /// 1-based month index (1..12).
  final int month;

  /// 1-based day of month.
  final int day;

  /// Creates a [JalaliDate].
  const JalaliDate(this.year, this.month, this.day);

  @override
  String toString() => '$year/$month/$day';
}

/// Islamic Lunar Hijri calendar date tuple.
class HijriDate {
  /// Islamic Hijri year (AH).
  final int year;

  /// 1-based month index (1..12).
  final int month;

  /// 1-based day of month.
  final int day;

  /// Creates a [HijriDate].
  const HijriDate(this.year, this.month, this.day);

  @override
  String toString() => '$year/$month/$day AH';
}
