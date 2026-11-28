/// Localized month name dictionaries and lookups for Solar Hijri,
/// Islamic Lunar Hijri, and Gregorian calendars.
class DateMonthNames {
  DateMonthNames._();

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
    'Muharram', 'Safar', "Rabi' I", "Rabi' II", 'Jumada I', 'Jumada II',
    'Rajab', "Sha'ban", 'Ramadan', 'Shawwal', "Dhu al-Qi'dah", 'Dhu al-Hijjah',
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

  /// Returns the Solar Hijri month name for 1-based [month] and [lang].
  static String solarHijri(int month, String lang) {
    final idx = (month - 1).clamp(0, 11);
    if (lang == 'ps') {
      return _solarHijriPashto[idx];
    }
    if (lang == 'fa') {
      return _solarHijriDari[idx];
    }
    return _solarHijriEnglish[idx];
  }

  /// Returns the Islamic Lunar Hijri month name for 1-based [month] and [lang].
  static String islamicHijri(int month, String lang) {
    final idx = (month - 1).clamp(0, 11);
    if (lang == 'ps') {
      return _islamicHijriPashto[idx];
    }
    if (lang == 'fa') {
      return _islamicHijriDari[idx];
    }
    return _islamicHijriEnglish[idx];
  }

  /// Returns the full Gregorian month name for 1-based [month] and [lang].
  static String gregorian(int month, String lang) {
    final idx = (month - 1).clamp(0, 11);
    if (lang == 'ps') {
      return _gregorianPashto[idx];
    }
    if (lang == 'fa') {
      return _gregorianDari[idx];
    }
    return _gregorianEnglish[idx];
  }

  /// Returns the abbreviated English Gregorian month name for 1-based [month].
  static String gregorianEnglishShort(int month) {
    return _gregorianEnglishShort[(month - 1).clamp(0, 11)];
  }
}
