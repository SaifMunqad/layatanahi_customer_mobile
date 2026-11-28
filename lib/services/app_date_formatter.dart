import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/services/date/app_calendar_types.dart';
import 'package:layatanahi_mobile/services/date/date_month_names.dart';

export 'package:layatanahi_mobile/services/date/app_calendar_types.dart';

/// Central date & time formatting engine with Solar Hijri (Persian/Afghanistan),
/// Islamic Hijri (Lunar), and Gregorian calendar conversion and locale formatting.
class AppDateFormatter {
  AppDateFormatter._();

  /// Computes the Julian Day Number from a Gregorian date ([gy], [gm], [gd]).
  static int gregorianToJdn(int gy, int gm, int gd) {
    final a = (14 - gm) ~/ 12;
    final y = gy + 4800 - a;
    final m = gm + 12 * a - 3;
    return gd +
        ((153 * m + 2) ~/ 5) +
        365 * y +
        (y ~/ 4) -
        (y ~/ 100) +
        (y ~/ 400) -
        32045;
  }

  /// Converts a Gregorian date ([gy], [gm], [gd]) to Solar Hijri ([JalaliDate]).
  static JalaliDate gregorianToJalali(int gy, int gm, int gd) {
    const gDM = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334];
    final gy2 = (gm > 2) ? (gy + 1) : gy;
    var days =
        355666 +
        (365 * gy) +
        ((gy2 + 3) ~/ 4) -
        ((gy2 + 99) ~/ 100) +
        ((gy2 + 399) ~/ 400) +
        gd +
        gDM[gm - 1];
    var jy = -1595 + (33 * (days ~/ 12053));
    days %= 12053;
    jy += 4 * (days ~/ 1461);
    days %= 1461;
    if (days > 365) {
      jy += (days - 1) ~/ 365;
      days = (days - 1) % 365;
    }
    final jm = (days < 186) ? 1 + (days ~/ 31) : 7 + ((days - 186) ~/ 30);
    final jd = (days < 186) ? 1 + (days % 31) : 1 + ((days - 186) % 30);
    return JalaliDate(jy, jm, jd);
  }

  /// Converts a Gregorian date ([gy], [gm], [gd]) to Islamic Lunar Hijri ([HijriDate]).
  static HijriDate gregorianToHijri(int gy, int gm, int gd) {
    final jdn = gregorianToJdn(gy, gm, gd);
    var l = jdn - 1948440 + 10632;
    final n = (l - 1) ~/ 10631;
    l = l - 10631 * n + 354;
    final j =
        ((10985 - l) ~/ 5316) * ((50 * l) ~/ 17719) +
        (l ~/ 5670) * ((43 * l) ~/ 15238);
    l =
        l -
        ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) -
        (j ~/ 16) * ((15238 * j) ~/ 43) +
        29;
    final m = (24 * l) ~/ 709;
    final d = l - (709 * m) ~/ 24;
    final y = 30 * n + j - 30;
    return HijriDate(y, m, d);
  }

  /// Robustly parses any backend timestamp (ISO 8601, Laravel format, or epoch)
  /// into a local [DateTime].
  static DateTime? parse(dynamic input) {
    if (input == null) {
      return null;
    }
    if (input is DateTime) {
      return input.toLocal();
    }

    if (input is int) {
      if (input > 10000000000) {
        return DateTime.fromMillisecondsSinceEpoch(
          input,
          isUtc: true,
        ).toLocal();
      }
      return DateTime.fromMillisecondsSinceEpoch(
        input * 1000,
        isUtc: true,
      ).toLocal();
    }

    final str = input.toString().trim();
    if (str.isEmpty || str == 'null') {
      return null;
    }

    final numeric = int.tryParse(str);
    if (numeric != null) {
      return parse(numeric);
    }

    final normalized = str.contains('T') ? str : str.replaceFirst(' ', 'T');
    return DateTime.tryParse(normalized)?.toLocal();
  }

  /// Resolves the effective [AppCalendarType] from user preference and locale.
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
      return AppCalendarType.solarHijri;
    }
    if (lang == 'ar') {
      return AppCalendarType.islamicHijri;
    }
    return AppCalendarType.gregorian;
  }

  /// Formats date and optional time according to user's preferred calendar and active locale.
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

    if (relativeIfRecent) {
      final now = DateTime.now();
      final diff = now.difference(dt);
      if (diff.inSeconds >= 0 && diff.inMinutes < 1) {
        if (lang == 'fa') {
          return 'همین اکنون';
        }
        if (lang == 'ps') {
          return 'همدا اوس';
        }
        return 'Just now';
      }
      if (diff.inMinutes >= 1 && diff.inHours < 1) {
        final m = diff.inMinutes;
        if (lang == 'fa') {
          return '$m دقیقه پیش';
        }
        if (lang == 'ps') {
          return '$m دقیقې مخکې';
        }
        return '$m min ago';
      }
      if (diff.inHours >= 1 && diff.inHours < 24 && dt.day == now.day) {
        final timeStr = _formatTime(dt, loc);
        if (lang == 'fa') {
          return 'امروز ساعت $timeStr';
        }
        if (lang == 'ps') {
          return 'نن په $timeStr';
        }
        return 'Today at $timeStr';
      }
    }

    final cal = resolveCalendarType(preference: calendarType, locale: loc);
    final timeStr = includeTime ? _formatTime(dt, loc) : '';

    switch (cal) {
      case AppCalendarType.solarHijri:
        final j = gregorianToJalali(dt.year, dt.month, dt.day);
        final monthName = DateMonthNames.solarHijri(j.month, lang);
        if (includeTime) {
          if (lang == 'fa') {
            return '${j.day} $monthName ${j.year}، ساعت $timeStr';
          }
          if (lang == 'ps') {
            return 'د ${j.year} کال د $monthName ${j.day}، $timeStr';
          }
          return '${j.day} $monthName ${j.year}, $timeStr';
        }
        if (lang == 'fa') {
          return '${j.day} $monthName ${j.year}';
        }
        if (lang == 'ps') {
          return 'د $monthName ${j.day}، ${j.year}';
        }
        return '${j.day} $monthName ${j.year}';

      case AppCalendarType.islamicHijri:
        final h = gregorianToHijri(dt.year, dt.month, dt.day);
        final monthName = DateMonthNames.islamicHijri(h.month, lang);
        if (includeTime) {
          if (lang == 'fa' || lang == 'ps') {
            return '${h.day} $monthName ${h.year} هـ.ق، $timeStr';
          }
          return '${h.day} $monthName ${h.year} AH, $timeStr';
        }
        return '${h.day} $monthName ${h.year}';

      case AppCalendarType.gregorian:
      case AppCalendarType.system:
        final monthName = DateMonthNames.gregorian(dt.month, lang);
        if (includeTime) {
          if (lang == 'fa' || lang == 'ps') {
            return '${dt.day} $monthName ${dt.year}، $timeStr';
          }
          return '$monthName ${dt.day}, ${dt.year}, $timeStr';
        }
        if (lang == 'fa' || lang == 'ps') {
          return '${dt.day} $monthName ${dt.year}';
        }
        return '$monthName ${dt.day}, ${dt.year}';
    }
  }

  /// Formats short date (e.g. `21 Aqrab` or `Nov 12`) for tables, badges, and summary tags.
  static String formatShortDate(
    dynamic input, {
    Locale? locale,
    AppCalendarType? calendarType,
  }) {
    final dt = parse(input);
    if (dt == null) {
      return input?.toString() ?? '';
    }

    final loc = locale ?? AppController.instance.locale;
    final lang = loc.languageCode.toLowerCase();
    final cal = resolveCalendarType(preference: calendarType, locale: loc);

    switch (cal) {
      case AppCalendarType.solarHijri:
        final j = gregorianToJalali(dt.year, dt.month, dt.day);
        return '${j.day} ${DateMonthNames.solarHijri(j.month, lang)}';

      case AppCalendarType.islamicHijri:
        final h = gregorianToHijri(dt.year, dt.month, dt.day);
        return '${h.day} ${DateMonthNames.islamicHijri(h.month, lang)}';

      case AppCalendarType.gregorian:
      case AppCalendarType.system:
        if (lang == 'fa' || lang == 'ps') {
          return '${dt.day} ${DateMonthNames.gregorian(dt.month, lang)}';
        }
        return '${DateMonthNames.gregorianEnglishShort(dt.month)} ${dt.day}';
    }
  }

  /// Formats time component only (e.g. `12:23 PM` or `12:23 بعد از ظهر`).
  static String formatTime(dynamic input, {Locale? locale}) {
    final dt = parse(input);
    if (dt == null) {
      return '';
    }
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
      }
      if (lang == 'ps') {
        final period = isPm ? 'ماسپښین' : 'غرمه مخکې';
        return '$hour12:$minute $period';
      }

      final period = isPm ? 'PM' : 'AM';
      return '$hour12:$minute $period';
    } catch (_) {
      return DateFormat('h:mm a').format(dt);
    }
  }

  /// Returns a live preview string of [type] for settings dialogs.
  static String getCalendarPreview(
    AppCalendarType type, [
    DateTime? date,
    Locale? locale,
  ]) {
    final dt = date ?? DateTime.now();
    final loc = locale ?? AppController.instance.locale;
    return formatDateTime(
      dt,
      locale: loc,
      calendarType: type,
      includeTime: false,
    );
  }
}
