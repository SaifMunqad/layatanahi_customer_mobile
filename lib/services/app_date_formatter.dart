import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';

/// Supported Calendar Systems in the application.
enum AppCalendarType {
  /// Follows the device / app system locale:
  /// - fa (Dari) or ps (Pashto) -> Solar Hijri (Afghanistan)
  /// - ar (Arabic) -> Islamic Hijri (Lunar)
  /// - others -> Gregorian
  system,

  /// Persian / Solar Hijri calendar (official calendar of Afghanistan).
  /// Month names: حمل، ثور، جوزا، سرطان، اسد، سنبله، میزان، عقرب، قوس، جدی، دلو، حوت
  solarHijri,

  /// Islamic Lunar Hijri calendar (هجری قمری).
  /// Month names: محرم، صفر، ربیع‌الاول، ربیع‌الثانی، جمادی‌الاول، جمادی‌الثانی، رجب، شعبان، رمضان، شوال، ذوالقعده، ذوالحجه
  islamicHijri,

  /// Standard Western Gregorian calendar (میلادی).
  gregorian,
}

extension AppCalendarTypeExtension on AppCalendarType {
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

  String label(Locale locale) {
    final lang = locale.languageCode.toLowerCase();
    switch (this) {
      case AppCalendarType.system:
        if (lang == 'fa') return 'پیش‌فرض سیستم (خودکار)';
        if (lang == 'ps') return 'د سیسټم اصلي (اتومات)';
        return 'System Default (Auto)';
      case AppCalendarType.solarHijri:
        if (lang == 'fa') return 'هجری خورشیدی / شمسی (افغانستان)';
        if (lang == 'ps') return 'لمریز هجري (افغانستان)';
        return 'Solar Hijri / Persian (Afghanistan)';
      case AppCalendarType.islamicHijri:
        if (lang == 'fa') return 'هجری قمری (اسلامی)';
        if (lang == 'ps') return 'سپوږمیز هجري (اسلامي)';
        return 'Islamic Hijri (Lunar)';
      case AppCalendarType.gregorian:
        if (lang == 'fa') return 'میلادی (گرگوری)';
        if (lang == 'ps') return 'میلادي (ګرګوري)';
        return 'Gregorian (Standard)';
    }
  }

  String subtitle(Locale locale) {
    final lang = locale.languageCode.toLowerCase();
    switch (this) {
      case AppCalendarType.system:
        if (lang == 'fa') return 'هماهنگ با زبان و منطقه جغرافیایی شما';
        if (lang == 'ps') return 'ستاسو د ژبې او سیمې سره سمون خوري';
        return 'Matches your selected language and region';
      case AppCalendarType.solarHijri:
        if (lang == 'fa') return 'ماه‌های افغانی: حمل، ثور، جوزا، سرطان...';
        if (lang == 'ps') return 'افغاني میاشتې: وری، غویی، غبرګولی...';
        return 'Afghan Months: Hamal, Sawr, Jawza, Saratan...';
      case AppCalendarType.islamicHijri:
        if (lang == 'fa') return 'تقویم هجری قمری (محرم، صفر، رمضان...)';
        if (lang == 'ps') return 'سپوږمیز اسلامي کلیز (محرم، صفر، روژه...)';
        return 'Lunar Months: Muharram, Safar, Ramadan...';
      case AppCalendarType.gregorian:
        if (lang == 'fa') return 'تقویم بین‌المللی میلادی (جنوری، فبروری...)';
        if (lang == 'ps') return 'نړیوال میلادي کلیز (جنوري، فبروري...)';
        return 'International Calendar: January, February...';
    }
  }
}

class JalaliDate {
  final int year;
  final int month;
  final int day;
  const JalaliDate(this.year, this.month, this.day);

  @override
  String toString() => '$year/$month/$day';
}

class HijriDate {
  final int year;
  final int month;
  final int day;
  const HijriDate(this.year, this.month, this.day);

  @override
  String toString() => '$year/$month/$day AH';
}

/// Central date & time formatting engine with Solar Hijri (Persian/Afghanistan),
/// Islamic Hijri (Lunar), and Gregorian calendar conversion and locale formatting.
class AppDateFormatter {
  AppDateFormatter._();

  // ---------------------------------------------------------------------------
  // Month Name Dictionaries
  // ---------------------------------------------------------------------------
  static const List<String> _solarHijriDari = [
    'حمل', 'ثور', 'جوزا', 'سرطان', 'اسد', 'سنبله',
    'میزان', 'عقرب', 'قوس', 'جدی', 'دلو', 'حوت',
  ];

  static const List<String> _solarHijriPashto = [
    'وری', 'غویی', 'غبرګولی', 'چنګاښ', 'زمری', 'وږی',
    'تله', 'لړم', 'لیندۍ', 'مرغومی', 'سلواغه', 'کب',
  ];

  static const List<String> _solarHijriEnglish = [
    'Hamal', 'Sawr', 'Jawza', 'Saratan', 'Asad', 'Sonbola',
    'Mizan', 'Aqrab', 'Qaws', 'Jadi', 'Dalwa', 'Hoot',
  ];

  static const List<String> _islamicHijriDari = [
    'محرم', 'صفر', 'ربیع‌الاول', 'ربیع‌الثانی', 'جمادی‌الاول', 'جمادی‌الثانی',
    'رجب', 'شعبان', 'رمضان', 'شوال', 'ذوالقعده', 'ذوالحجه',
  ];

  static const List<String> _islamicHijriPashto = [
    'محرم', 'صفر', 'ربیع الاول', 'ربیع الثاني', 'جمادي الاول', 'جمادي الثاني',
    'رجب', 'شعبان', 'رمضان', 'شوال', 'ذوالقعده', 'ذوالحجه',
  ];

  static const List<String> _islamicHijriEnglish = [
    'Muharram', 'Safar', 'Rabi\' I', 'Rabi\' II', 'Jumada I', 'Jumada II',
    'Rajab', 'Sha\'ban', 'Ramadan', 'Shawwal', 'Dhu al-Qi\'dah', 'Dhu al-Hijjah',
  ];

  static const List<String> _gregorianDari = [
    'جنوری', 'فبروری', 'مارچ', 'اپریل', 'می', 'جون',
    'جولای', 'اگست', 'سپتمبر', 'اکتوبر', 'نومبر', 'دسمبر',
  ];

  static const List<String> _gregorianPashto = [
    'جنوري', 'فبروري', 'مارچ', 'اپرېل', 'می', 'جون',
    'جولای', 'اګست', 'سپټمبر', 'اکتوبر', 'نومبر', 'دسمبر',
  ];

  static const List<String> _gregorianEnglish = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  static const List<String> _gregorianEnglishShort = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  // ---------------------------------------------------------------------------
  // Astronomical Conversion Algorithms
  // ---------------------------------------------------------------------------
  /// Julian Day Number from Gregorian Date
  static int gregorianToJdn(int gy, int gm, int gd) {
    int a = (14 - gm) ~/ 12;
    int y = gy + 4800 - a;
    int m = gm + 12 * a - 3;
    return gd + ((153 * m + 2) ~/ 5) + 365 * y + (y ~/ 4) - (y ~/ 100) + (y ~/ 400) - 32045;
  }

  /// Converts Gregorian Date (year, month, day) to Solar Hijri (Jalali).
  static JalaliDate gregorianToJalali(int gy, int gm, int gd) {
    final gDM = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334];
    int gy2 = (gm > 2) ? (gy + 1) : gy;
    int days = 355666 + (365 * gy) + ((gy2 + 3) ~/ 4) - ((gy2 + 99) ~/ 100) + ((gy2 + 399) ~/ 400) + gd + gDM[gm - 1];
    int jy = -1595 + (33 * (days ~/ 12053));
    days %= 12053;
    jy += 4 * (days ~/ 1461);
    days %= 1461;
    if (days > 365) {
      jy += ((days - 1) ~/ 365);
      days = (days - 1) % 365;
    }
    int jm = (days < 186) ? 1 + (days ~/ 31) : 7 + ((days - 186) ~/ 30);
    int jd = (days < 186) ? 1 + (days % 31) : 1 + ((days - 186) % 30);
    return JalaliDate(jy, jm, jd);
  }

  /// Converts Gregorian Date (year, month, day) to Islamic Lunar Hijri.
  static HijriDate gregorianToHijri(int gy, int gm, int gd) {
    int jdn = gregorianToJdn(gy, gm, gd);
    int l = jdn - 1948440 + 10632;
    int n = (l - 1) ~/ 10631;
    l = l - 10631 * n + 354;
    int j = ((10985 - l) ~/ 5316) * ((50 * l) ~/ 17719) + (l ~/ 5670) * ((43 * l) ~/ 15238);
    l = l - ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) - (j ~/ 16) * ((15238 * j) ~/ 43) + 29;
    int m = (24 * l) ~/ 709;
    int d = l - (709 * m) ~/ 24;
    int y = 30 * n + j - 30;
    return HijriDate(y, m, d);
  }

  // ---------------------------------------------------------------------------
  // Input Parsing
  // ---------------------------------------------------------------------------
  /// Robustly parses any backend timestamp (ISO 8601, Laravel default, epoch) to local DateTime.
  static DateTime? parse(dynamic input) {
    if (input == null) return null;
    if (input is DateTime) return input.toLocal();

    if (input is int) {
      // Milliseconds vs Seconds
      if (input > 10000000000) {
        return DateTime.fromMillisecondsSinceEpoch(input, isUtc: true).toLocal();
      }
      return DateTime.fromMillisecondsSinceEpoch(input * 1000, isUtc: true).toLocal();
    }

    final str = input.toString().trim();
    if (str.isEmpty || str == 'null') return null;

    // Check if numeric string
    final numeric = int.tryParse(str);
    if (numeric != null) {
      return parse(numeric);
    }

    // Replace space between date and time for ISO compatibility (e.g. "2026-11-12 11:30:00")
    final normalized = str.contains('T') ? str : str.replaceFirst(' ', 'T');
    return DateTime.tryParse(normalized)?.toLocal();
  }

  /// Resolves effective calendar according to user preference and system locale.
  static AppCalendarType resolveCalendarType({
    AppCalendarType? preference,
    Locale? locale,
  }) {
    final pref = preference ?? AppController.instance.calendarType;
    if (pref != AppCalendarType.system) {
      return pref;
    }

    final loc = locale ?? AppController.instance.locale;
    final lang = loc.languageCode.toLowerCase();
    if (lang == 'fa' || lang == 'ps') {
      return AppCalendarType.solarHijri; // Afghanistan official calendar
    }
    if (lang == 'ar') {
      return AppCalendarType.islamicHijri;
    }
    return AppCalendarType.gregorian;
  }

  // ---------------------------------------------------------------------------
  // Formatting APIs
  // ---------------------------------------------------------------------------
  /// Formats date and time according to user's preferred calendar and active locale.
  static String formatDateTime(
    dynamic input, {
    Locale? locale,
    AppCalendarType? calendarType,
    bool includeTime = true,
    bool relativeIfRecent = false,
  }) {
    final dt = parse(input);
    if (dt == null) {
      return input?.toString() ?? '';
    }

    final loc = locale ?? AppController.instance.locale;
    final lang = loc.languageCode.toLowerCase();

    // Check relative formatting if requested (e.g. for active sessions)
    if (relativeIfRecent) {
      final now = DateTime.now();
      final diff = now.difference(dt);
      if (diff.inSeconds >= 0 && diff.inMinutes < 1) {
        if (lang == 'fa') return 'همین اکنون';
        if (lang == 'ps') return 'همدا اوس';
        return 'Just now';
      }
      if (diff.inMinutes >= 1 && diff.inHours < 1) {
        final m = diff.inMinutes;
        if (lang == 'fa') return '$m دقیقه پیش';
        if (lang == 'ps') return '$m دقیقې مخکې';
        return '$m min ago';
      }
      if (diff.inHours >= 1 && diff.inHours < 24 && dt.day == now.day) {
        final timeStr = _formatTime(dt, loc);
        if (lang == 'fa') return 'امروز ساعت $timeStr';
        if (lang == 'ps') return 'نن په $timeStr';
        return 'Today at $timeStr';
      }
    }

    final cal = resolveCalendarType(preference: calendarType, locale: loc);
    final timeStr = includeTime ? _formatTime(dt, loc) : '';

    switch (cal) {
      case AppCalendarType.solarHijri:
        final j = gregorianToJalali(dt.year, dt.month, dt.day);
        final monthName = _getSolarHijriMonthName(j.month, lang);
        if (includeTime) {
          if (lang == 'fa') {
            return '${j.day} $monthName ${j.year}، ساعت $timeStr';
          } else if (lang == 'ps') {
            return 'د ${j.year} کال د $monthName ${j.day}، $timeStr';
          }
          return '${j.day} $monthName ${j.year}, $timeStr';
        } else {
          if (lang == 'fa') {
            return '${j.day} $monthName ${j.year}';
          } else if (lang == 'ps') {
            return 'د $monthName ${j.day}، ${j.year}';
          }
          return '${j.day} $monthName ${j.year}';
        }

      case AppCalendarType.islamicHijri:
        final h = gregorianToHijri(dt.year, dt.month, dt.day);
        final monthName = _getIslamicHijriMonthName(h.month, lang);
        if (includeTime) {
          if (lang == 'fa') {
            return '${h.day} $monthName ${h.year} هـ.ق، $timeStr';
          } else if (lang == 'ps') {
            return '${h.day} $monthName ${h.year} هـ.ق، $timeStr';
          }
          return '${h.day} $monthName ${h.year} AH, $timeStr';
        } else {
          return '${h.day} $monthName ${h.year}';
        }

      case AppCalendarType.gregorian:
      case AppCalendarType.system:
        final monthName = _getGregorianMonthName(dt.month, lang);
        if (includeTime) {
          if (lang == 'fa' || lang == 'ps') {
            return '${dt.day} $monthName ${dt.year}، $timeStr';
          }
          return '$monthName ${dt.day}, ${dt.year}, $timeStr';
        } else {
          if (lang == 'fa' || lang == 'ps') {
            return '${dt.day} $monthName ${dt.year}';
          }
          return '$monthName ${dt.day}, ${dt.year}';
        }
    }
  }

  /// Formats short date (e.g. '21 Aqrab' or 'Nov 12') for tables, badges and summary tags.
  static String formatShortDate(
    dynamic input, {
    Locale? locale,
    AppCalendarType? calendarType,
  }) {
    final dt = parse(input);
    if (dt == null) return input?.toString() ?? '';

    final loc = locale ?? AppController.instance.locale;
    final lang = loc.languageCode.toLowerCase();
    final cal = resolveCalendarType(preference: calendarType, locale: loc);

    switch (cal) {
      case AppCalendarType.solarHijri:
        final j = gregorianToJalali(dt.year, dt.month, dt.day);
        final monthName = _getSolarHijriMonthName(j.month, lang);
        return '${j.day} $monthName';

      case AppCalendarType.islamicHijri:
        final h = gregorianToHijri(dt.year, dt.month, dt.day);
        final monthName = _getIslamicHijriMonthName(h.month, lang);
        return '${h.day} $monthName';

      case AppCalendarType.gregorian:
      case AppCalendarType.system:
        if (lang == 'fa') {
          return '${dt.day} ${_getGregorianMonthName(dt.month, lang)}';
        }
        if (lang == 'ps') {
          return '${dt.day} ${_getGregorianMonthName(dt.month, lang)}';
        }
        return '${_gregorianEnglishShort[dt.month - 1]} ${dt.day}';
    }
  }

  /// Formats time component only (e.g. '12:23 PM' or '12:23 ب.ظ').
  static String formatTime(dynamic input, {Locale? locale}) {
    final dt = parse(input);
    if (dt == null) return '';
    return _formatTime(dt, locale ?? AppController.instance.locale);
  }

  static String _formatTime(DateTime dt, Locale locale) {
    try {
      final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
      final minute = dt.minute.toString().padLeft(2, '0');
      final isPm = dt.hour >= 12;

      final lang = locale.languageCode.toLowerCase();
      if (lang == 'fa') {
        final period = isPm ? 'بعد از ظهر' : 'قبل از ظهر';
        return '$hour12:$minute $period';
      } else if (lang == 'ps') {
        final period = isPm ? 'ماسپښین' : 'غرمه مخکې';
        return '$hour12:$minute $period';
      }

      final period = isPm ? 'PM' : 'AM';
      return '$hour12:$minute $period';
    } catch (_) {
      return DateFormat('h:mm a').format(dt);
    }
  }

  static String _getSolarHijriMonthName(int month, String lang) {
    final idx = (month - 1).clamp(0, 11);
    if (lang == 'ps') return _solarHijriPashto[idx];
    if (lang == 'fa') return _solarHijriDari[idx];
    return _solarHijriEnglish[idx];
  }

  static String _getIslamicHijriMonthName(int month, String lang) {
    final idx = (month - 1).clamp(0, 11);
    if (lang == 'ps') return _islamicHijriPashto[idx];
    if (lang == 'fa') return _islamicHijriDari[idx];
    return _islamicHijriEnglish[idx];
  }

  static String _getGregorianMonthName(int month, String lang) {
    final idx = (month - 1).clamp(0, 11);
    if (lang == 'ps') return _gregorianPashto[idx];
    if (lang == 'fa') return _gregorianDari[idx];
    return _gregorianEnglish[idx];
  }

  /// Live preview of a given calendar type for the settings dialog.
  static String getCalendarPreview(AppCalendarType type, [DateTime? date, Locale? locale]) {
    final dt = date ?? DateTime.now();
    final loc = locale ?? AppController.instance.locale;
    return formatDateTime(dt, locale: loc, calendarType: type, includeTime: false);
  }
}
