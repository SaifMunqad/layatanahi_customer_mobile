import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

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
  AppController._() {
    _locale = resolveDefaultLocale();
  }
  static final AppController instance = AppController._();

  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  late Locale _locale;
  Locale get locale => _locale;

  // Track if user explicitly selected a manual language in the app
  bool _isManualLocale = false;
  bool get isManualLocale => _isManualLocale;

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

  /// Determines if a given locale uses a Right-to-Left (RTL) text direction.
  static bool isRtlLocale(Locale locale) {
    final lang = locale.languageCode.toLowerCase();
    final script = locale.scriptCode?.toLowerCase();

    // Check known RTL scripts
    const rtlScripts = {'arab', 'hebr', 'syrc', 'thaa', 'mand', 'samr', 'nkoo', 'adlm', 'rohg'};
    if (script != null && rtlScripts.contains(script)) {
      return true;
    }

    // Comprehensive check of RTL language codes
    const rtlLanguages = {
      'ar', 'fa', 'prs', 'ps', 'ur', 'he', 'iw', 'yi', 'ji',
      'ug', 'sd', 'ku', 'ckb', 'bal', 'dv', 'ks', 'pnb',
    };
    if (rtlLanguages.contains(lang)) {
      return true;
    }

    try {
      return Bidi.isRtlLanguage(lang);
    } catch (_) {
      return false;
    }
  }

  /// Resolves the app locale based on the user's device / system default locale:
  /// 1. If the system default locale is directly supported (en, fa/fa_AF, ps), use it.
  /// 2. If not available in the app:
  ///    - Check the device localization direction:
  ///      * If RTL -> default to `fa_AF` (Afghan Persian / Dari).
  ///      * If LTR -> default to `en` (English).
  static Locale resolveDefaultLocale([Locale? deviceLocale]) {
    final systemLocale = deviceLocale ?? ui.PlatformDispatcher.instance.locale;
    final lang = systemLocale.languageCode.toLowerCase();

    // 1. Direct match with supported locales
    if (lang == 'en') {
      return const Locale('en');
    }
    if (lang == 'fa' || lang == 'prs') {
      return const Locale('fa', 'AF');
    }
    if (lang == 'ps') {
      return const Locale('ps');
    }

    // 2. Fallback based on device localization direction
    if (isRtlLocale(systemLocale)) {
      return const Locale('fa', 'AF');
    } else {
      return const Locale('en');
    }
  }

  /// Changes the app theme immediately (system, light, or dark).
  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  /// Changes the app language manually and forces root reload.
  void setLocale(Locale newLocale) {
    _isManualLocale = true;
    if (_locale == newLocale) return;
    _locale = newLocale;
    notifyListeners();
  }

  /// Updates locale automatically when system locale changes,
  /// unless the user has manually set a custom locale.
  void handleSystemLocaleChanged(Locale newSystemLocale) {
    if (_isManualLocale) return;
    final resolved = resolveDefaultLocale(newSystemLocale);
    if (_locale != resolved) {
      _locale = resolved;
      notifyListeners();
    }
  }

  /// Reset manual selection to follow system default locale
  void resetToSystemLocale() {
    _isManualLocale = false;
    final resolved = resolveDefaultLocale();
    if (_locale != resolved) {
      _locale = resolved;
      notifyListeners();
    }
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
  // Cart State Management (stores only actual added Products)
  // ---------------------------------------------------------------------------
  final Map<String, CartItem> _cartItems = {};

  List<CartItem> get cartItems => _cartItems.values.toList();

  int get cartItemCount => _cartItems.values.fold(0, (sum, item) => sum + item.quantity);

  bool isInCart(String productId) => _cartItems.containsKey(productId);

  int getProductQuantity(String productId) => _cartItems[productId]?.quantity ?? 0;

  double get cartTotalPrice => _cartItems.values.fold(0.0, (sum, item) => sum + item.totalPrice);

  String get cartFormattedTotal {
    final total = cartTotalPrice;
    final formatted = total.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return '$formatted AFN';
  }

  /// Add a specific product to cart
  void addProductToCart(Product product, [int quantity = 1]) {
    if (_cartItems.containsKey(product.id)) {
      _cartItems[product.id]!.quantity += quantity;
    } else {
      _cartItems[product.id] = CartItem(product: product, quantity: quantity);
    }
    notifyListeners();
  }

  /// Toggle product in cart. Returns true if added, false if removed.
  bool toggleProductInCart(Product product) {
    if (_cartItems.containsKey(product.id)) {
      _cartItems.remove(product.id);
      notifyListeners();
      return false;
    } else {
      _cartItems[product.id] = CartItem(product: product, quantity: 1);
      notifyListeners();
      return true;
    }
  }

  /// Increment a product's quantity in cart
  void incrementProduct(String productId) {
    if (_cartItems.containsKey(productId)) {
      _cartItems[productId]!.quantity++;
      notifyListeners();
    }
  }

  /// Decrement a product's quantity in cart (removes item if quantity reaches 0)
  void decrementProduct(String productId) {
    if (_cartItems.containsKey(productId)) {
      if (_cartItems[productId]!.quantity > 1) {
        _cartItems[productId]!.quantity--;
      } else {
        _cartItems.remove(productId);
      }
      notifyListeners();
    }
  }

  /// Remove a specific product completely from cart
  void removeProductFromCart(String productId) {
    if (_cartItems.containsKey(productId)) {
      _cartItems.remove(productId);
      notifyListeners();
    }
  }

  /// Clear all items from cart
  void clearCart() {
    if (_cartItems.isEmpty) return;
    _cartItems.clear();
    notifyListeners();
  }

  /// Legacy helper for general counter compatibility
  void addToCart([int quantity = 1]) {
    notifyListeners();
  }

  /// Legacy helper for general counter compatibility
  void removeFromCart([int quantity = 1]) {
    if (_cartItems.isNotEmpty) {
      decrementProduct(_cartItems.keys.first);
    }
  }

  // ---------------------------------------------------------------------------
  // Bottom Navigation & Cart Button Visibility (collapses on scroll down)
  // ---------------------------------------------------------------------------
  bool _isBottomNavVisible = true;
  bool get isBottomNavVisible => _isBottomNavVisible;

  void setBottomNavVisible(bool visible) {
    if (_isBottomNavVisible != visible) {
      _isBottomNavVisible = visible;
      notifyListeners();
    }
  }

  bool _isCartButtonVisible = true;
  bool get isCartButtonVisible => _isCartButtonVisible;

  void setCartButtonVisible(bool visible) {
    if (_isCartButtonVisible != visible) {
      _isCartButtonVisible = visible;
      notifyListeners();
    }
  }

  /// Force-shows the cart button and bottom navigation bar (e.g. when adding to cart).
  void forceShowCart() {
    bool changed = false;
    if (!_isCartButtonVisible) {
      _isCartButtonVisible = true;
      changed = true;
    }
    if (!_isBottomNavVisible) {
      _isBottomNavVisible = true;
      changed = true;
    }
    if (changed) {
      notifyListeners();
    }
  }
}
