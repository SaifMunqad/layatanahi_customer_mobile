import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Locale detection and RTL direction helpers for the application controller.
abstract final class AppLocaleHelper {
  static const Set<String> _rtlScripts = {
    'arab',
    'hebr',
    'syrc',
    'thaa',
    'mand',
    'samr',
    'nkoo',
    'adlm',
    'rohg',
  };

  static const Set<String> _rtlLanguages = {
    'ar',
    'fa',
    'prs',
    'ps',
    'ur',
    'he',
    'iw',
    'yi',
    'ji',
    'ug',
    'sd',
    'ku',
    'ckb',
    'bal',
    'dv',
    'ks',
    'pnb',
  };

  /// Determines whether [locale] uses a Right-to-Left (RTL) text direction.
  static bool isRtlLocale(Locale locale) {
    final lang = locale.languageCode.toLowerCase();
    final script = locale.scriptCode?.toLowerCase();

    if (script != null && _rtlScripts.contains(script)) {
      return true;
    }
    if (_rtlLanguages.contains(lang)) {
      return true;
    }
    try {
      return Bidi.isRtlLanguage(lang);
    } catch (_) {
      return false;
    }
  }

  /// Resolves the default [Locale] from [deviceLocale] (or platform locale).
  ///
  /// Uses directly supported locales (`en`, `fa`/`fa_AF`, `ps`), falling back
  /// to `fa_AF` for RTL system locales and `en` for LTR system locales.
  static Locale resolveDefaultLocale([Locale? deviceLocale]) {
    final systemLocale = deviceLocale ?? ui.PlatformDispatcher.instance.locale;
    final lang = systemLocale.languageCode.toLowerCase();

    if (lang == 'en') {
      return const Locale('en');
    }
    if (lang == 'fa' || lang == 'prs') {
      return const Locale('fa', 'AF');
    }
    if (lang == 'ps') {
      return const Locale('ps');
    }
    return isRtlLocale(systemLocale)
        ? const Locale('fa', 'AF')
        : const Locale('en');
  }

  /// Maps a persisted language code string (`en`, `ps`, `fa`) to its [Locale].
  static Locale fromSavedLanguageCode(String code) {
    if (code == 'en') {
      return const Locale('en');
    }
    if (code == 'ps') {
      return const Locale('ps');
    }
    return const Locale('fa', 'AF');
  }
}
