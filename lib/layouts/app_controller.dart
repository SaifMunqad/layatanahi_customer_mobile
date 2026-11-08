import 'dart:typed_data';
import 'package:flutter/material.dart';

/// User profile model for storing and editing user details.
class UserProfile {
  String firstName;
  String lastName;
  String username;
  String phone;
  String email;
  Uint8List? avatarBytes;

  UserProfile({
    required this.firstName,
    required this.lastName,
    required this.username,
    required this.phone,
    required this.email,
    this.avatarBytes,
  });

  String get fullName => '$firstName $lastName'.trim();

  UserProfile copyWith({
    String? firstName,
    String? lastName,
    String? username,
    String? phone,
    String? email,
    Uint8List? avatarBytes,
  }) {
    return UserProfile(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      username: username ?? this.username,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      avatarBytes: avatarBytes ?? this.avatarBytes,
    );
  }
}

/// Global controller managing app-wide settings like ThemeMode, Locale,
/// and User authentication / profile state.
class AppController extends ChangeNotifier {
  AppController._();
  static final AppController instance = AppController._();

  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  Locale _locale = const Locale('en');
  Locale get locale => _locale;

  // Guest status: if true, user is browsing as a guest
  bool _isGuest = false;
  bool get isGuest => _isGuest;

  // Current logged in user profile
  UserProfile _userProfile = UserProfile(
    firstName: 'Saif',
    lastName: 'Munqad',
    username: 'saifmunqad',
    phone: '+93 700 123 456',
    email: 'user@layatanahi.com',
  );
  UserProfile get userProfile => _userProfile;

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

  /// Update user profile details
  void updateUserProfile(UserProfile updated) {
    _userProfile = updated;
    _isGuest = false;
    notifyListeners();
  }

  /// Set user avatar bytes
  void updateAvatar(Uint8List? bytes) {
    _userProfile = _userProfile.copyWith(avatarBytes: bytes);
    notifyListeners();
  }

  /// Toggle guest state for testing & authentication flows
  void setGuest(bool guest) {
    _isGuest = guest;
    notifyListeners();
  }

  /// Login as user
  void login({
    required String email,
    required String username,
  }) {
    _isGuest = false;
    _userProfile = _userProfile.copyWith(
      email: email,
      username: username,
    );
    notifyListeners();
  }

  /// Logout and switch to guest mode
  void logoutToGuest() {
    _isGuest = true;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Cart State Management
  // ---------------------------------------------------------------------------
  int _cartItemCount = 3;
  int get cartItemCount => _cartItemCount;

  /// Update the cart item count
  void setCartItemCount(int count) {
    if (_cartItemCount == count) return;
    _cartItemCount = count.clamp(0, 999);
    notifyListeners();
  }

  /// Add items to cart
  void addToCart([int quantity = 1]) {
    _cartItemCount += quantity;
    notifyListeners();
  }

  /// Remove items from cart
  void removeFromCart([int quantity = 1]) {
    if (_cartItemCount > 0) {
      _cartItemCount = (_cartItemCount - quantity).clamp(0, 999);
      notifyListeners();
    }
  }

  /// Clear all items from cart
  void clearCart() {
    if (_cartItemCount == 0) return;
    _cartItemCount = 0;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Bottom Navigation Visibility (collapses on scroll down in portrait mode)
  // ---------------------------------------------------------------------------
  bool _isBottomNavVisible = true;
  bool get isBottomNavVisible => _isBottomNavVisible;

  void setBottomNavVisible(bool visible) {
    if (_isBottomNavVisible != visible) {
      _isBottomNavVisible = visible;
      notifyListeners();
    }
  }
}
