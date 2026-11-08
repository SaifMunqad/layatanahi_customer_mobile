import 'package:flutter/material.dart';

/// Global controller managing app-wide settings like ThemeMode and Locale.
///
/// Changes notified through this controller immediately re-build the root
/// [MaterialApp] with the updated theme and locale.
class AppController extends ChangeNotifier {
  AppController._();
  static final AppController instance = AppController._();

  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  Locale _locale = const Locale('en');
  Locale get locale => _locale;

  /// Changes the app theme immediately (system, light, or dark).
  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  /// Changes the app language and forces root reload.
  void setLocale(Locale newLocale) {
    if (_locale == newLocale) return;
    _locale = newLocale;
    notifyListeners();
  }
}
