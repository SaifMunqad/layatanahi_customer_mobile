import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:layatanahi_mobile/layouts/notification_preferences.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/services/app_database.dart';
import 'package:layatanahi_mobile/services/app_date_formatter.dart';
import 'package:layatanahi_mobile/services/app_image_cache_service.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

/// User profile model for storing and editing user details.
class UserProfile {
  String firstName;
  String lastName;
  String username;
  String phone;
  String email;
  Uint8List? avatarBytes;
  bool isGoogleConnected;
  bool isFacebookConnected;

  UserProfile({
    required this.firstName,
    required this.lastName,
    required this.username,
    required this.phone,
    required this.email,
    this.avatarBytes,
    this.isGoogleConnected = false,
    this.isFacebookConnected = false,
  });

  String get fullName => '$firstName $lastName'.trim();

  UserProfile copyWith({
    String? firstName,
    String? lastName,
    String? username,
    String? phone,
    String? email,
    Uint8List? avatarBytes,
    bool? isGoogleConnected,
    bool? isFacebookConnected,
  }) {
    return UserProfile(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      username: username ?? this.username,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      avatarBytes: avatarBytes ?? this.avatarBytes,
      isGoogleConnected: isGoogleConnected ?? this.isGoogleConnected,
      isFacebookConnected: isFacebookConnected ?? this.isFacebookConnected,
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
    AppDatabase.instance.setSession(languageCode: newLocale.languageCode);
    AppDatabase.instance.savePreference('app_language', newLocale.languageCode);
    _reloadPartitionData();
    notifyListeners();
  }

  // Calendar system preference (System default, Solar Hijri, Islamic Hijri, Gregorian)
  AppCalendarType _calendarType = AppCalendarType.system;
  AppCalendarType get calendarType => _calendarType;

  /// Changes the calendar system preference (System default, Solar Hijri, Islamic Hijri, Gregorian).
  void setCalendarType(AppCalendarType type) {
    if (_calendarType == type) return;
    _calendarType = type;
    AppDatabase.instance.savePreference('app_calendar_type', type.id);
    notifyListeners();
  }

  /// Reloads cached entities for the newly active language or user partition.
  Future<void> _reloadPartitionData() async {
    try {
      final dbAddresses = await AppDatabase.instance.getShipmentAddresses();
      if (dbAddresses.isNotEmpty) {
        _shipmentAddresses.clear();
        for (final m in dbAddresses) {
          _shipmentAddresses.add(ShipmentAddress.fromMap(m));
        }
      }
      final settings = await AppDatabase.instance.getUserSettings();
      if (settings != null && settings['notification_prefs_json'] != null) {
        // Can reload notification preferences if desired
      }
      await AppDataManager.instance.loadFromLocalCache();
      AppDataManager.instance.syncFromBackend();
      notifyListeners();
    } catch (_) {}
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
    AppDatabase.instance.setSession(userId: updated.username);
    AppDatabase.instance.saveUserSession(UserSession(
      userId: updated.username,
      userName: updated.fullName,
      userEmail: updated.email,
      userPhone: updated.phone,
      isActive: true,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    ));
    _reloadPartitionData();
    notifyListeners();
  }

  /// Set user avatar bytes
  void updateAvatar(Uint8List? bytes) {
    _userProfile = _userProfile.copyWith(avatarBytes: bytes);
    notifyListeners();
  }

  /// Update connected social accounts flags without full partition reload
  void updateConnectedAccounts({
    required bool isGoogleConnected,
    required bool isFacebookConnected,
  }) {
    _userProfile = _userProfile.copyWith(
      isGoogleConnected: isGoogleConnected,
      isFacebookConnected: isFacebookConnected,
    );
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
    String? authToken,
    String? firstName,
    String? lastName,
    String? phone,
  }) {
    _isGuest = false;
    _userProfile = _userProfile.copyWith(
      email: email,
      username: username,
      firstName: firstName ?? _userProfile.firstName,
      lastName: lastName ?? _userProfile.lastName,
      phone: phone ?? _userProfile.phone,
    );
    AppDatabase.instance.setSession(userId: username);
    AppDatabase.instance.saveUserSession(UserSession(
      userId: username,
      authToken: authToken,
      userName: _userProfile.fullName,
      userEmail: email,
      userPhone: _userProfile.phone,
      isActive: true,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    ));
    _reloadPartitionData();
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

  bool _isKeyboardVisible = false;
  bool get isKeyboardVisible => _isKeyboardVisible;

  void setKeyboardVisible(bool visible) {
    if (_isKeyboardVisible != visible) {
      _isKeyboardVisible = visible;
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

  // ---------------------------------------------------------------------------
  // Notification Preferences Management
  // ---------------------------------------------------------------------------
  NotificationPreferences _notificationPreferences = const NotificationPreferences();
  NotificationPreferences get notificationPreferences => _notificationPreferences;

  void updateNotificationPreferences(NotificationPreferences prefs) {
    _notificationPreferences = prefs;
    notifyListeners();
  }

  void setMasterNotification(bool enabled) {
    if (_notificationPreferences.masterEnabled == enabled) return;
    _notificationPreferences = _notificationPreferences.copyWith(masterEnabled: enabled);
    notifyListeners();
  }

  void setNotificationSound(bool enabled) {
    if (_notificationPreferences.soundEnabled == enabled) return;
    _notificationPreferences = _notificationPreferences.copyWith(soundEnabled: enabled);
    notifyListeners();
  }

  void setNotificationSoundTone(String tone) {
    if (_notificationPreferences.soundTone == tone) return;
    _notificationPreferences = _notificationPreferences.copyWith(soundTone: tone);
    notifyListeners();
  }

  void setNotificationVibrate(bool enabled) {
    if (_notificationPreferences.vibrateEnabled == enabled) return;
    _notificationPreferences = _notificationPreferences.copyWith(vibrateEnabled: enabled);
    notifyListeners();
  }

  void setNotificationVibrationPattern(String pattern) {
    if (_notificationPreferences.vibrationPattern == pattern) return;
    _notificationPreferences = _notificationPreferences.copyWith(vibrationPattern: pattern);
    notifyListeners();
  }

  void setNotificationBanners(bool enabled) {
    if (_notificationPreferences.bannersEnabled == enabled) return;
    _notificationPreferences = _notificationPreferences.copyWith(bannersEnabled: enabled);
    notifyListeners();
  }

  void setNotificationBannerStyle(String style) {
    if (_notificationPreferences.bannerStyle == style) return;
    _notificationPreferences = _notificationPreferences.copyWith(bannerStyle: style);
    notifyListeners();
  }

  void setNotificationLockScreen(String visibility) {
    if (_notificationPreferences.lockScreenVisibility == visibility) return;
    _notificationPreferences = _notificationPreferences.copyWith(lockScreenVisibility: visibility);
    notifyListeners();
  }

  void setNotificationBadges(bool enabled) {
    if (_notificationPreferences.badgesEnabled == enabled) return;
    _notificationPreferences = _notificationPreferences.copyWith(badgesEnabled: enabled);
    notifyListeners();
  }

  void setCategoryNotification(String category, bool enabled) {
    switch (category) {
      case 'orderUpdates':
        _notificationPreferences = _notificationPreferences.copyWith(orderUpdates: enabled);
        break;
      case 'promotions':
        _notificationPreferences = _notificationPreferences.copyWith(promotions: enabled);
        break;
      case 'securityAlerts':
        _notificationPreferences = _notificationPreferences.copyWith(securityAlerts: enabled);
        break;
      case 'platformUpdates':
        _notificationPreferences = _notificationPreferences.copyWith(platformUpdates: enabled);
        break;
      case 'chatMessages':
        _notificationPreferences = _notificationPreferences.copyWith(chatMessages: enabled);
        break;
    }
    notifyListeners();
  }

  void setQuietHoursEnabled(bool enabled) {
    if (_notificationPreferences.quietHoursEnabled == enabled) return;
    _notificationPreferences = _notificationPreferences.copyWith(quietHoursEnabled: enabled);
    notifyListeners();
  }

  void setQuietHoursRange(TimeOfDay start, TimeOfDay end) {
    _notificationPreferences = _notificationPreferences.copyWith(
      quietHoursStart: start,
      quietHoursEnd: end,
    );
    notifyListeners();
  }

  void resetNotificationPreferencesToDefault() {
    _notificationPreferences = const NotificationPreferences();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Shipment / Delivery Addresses Management
  // ---------------------------------------------------------------------------
  final List<ShipmentAddress> _shipmentAddresses = [
    const ShipmentAddress(
      id: 'addr-1',
      recipientName: 'Ahmadullah Popal',
      phoneNumber: '+93 79 123 4567',
      province: 'Kabul',
      city: 'Kabul',
      district: 'District 10 (Shahr-e Naw)',
      streetAddress: 'Street 4, House 18, near Ansari Square',
      deliveryNotes: 'Near Safi Landmark Hotel, 2nd floor',
      label: 'Home',
      isDefault: true,
    ),
    const ShipmentAddress(
      id: 'addr-2',
      recipientName: 'Ahmadullah Popal (Office)',
      phoneNumber: '+93 70 987 6543',
      province: 'Kabul',
      city: 'Kabul',
      district: 'District 4 (Karte Parwan)',
      streetAddress: 'Main Square Commercial Tower, Floor 5, Suite 502',
      deliveryNotes: 'Reception desk accepts deliveries 8 AM - 5 PM',
      label: 'Office',
      isDefault: false,
    ),
  ];

  List<ShipmentAddress> get shipmentAddresses => List.unmodifiable(_shipmentAddresses);

  void addShipmentAddress(ShipmentAddress address) {
    if (address.isDefault) {
      for (int i = 0; i < _shipmentAddresses.length; i++) {
        if (_shipmentAddresses[i].isDefault) {
          _shipmentAddresses[i] = _shipmentAddresses[i].copyWith(isDefault: false);
        }
      }
    }
    _shipmentAddresses.add(address);
    AppDatabase.instance.saveShipmentAddress(address.toMap());
    notifyListeners();
  }

  void updateShipmentAddress(ShipmentAddress address) {
    final index = _shipmentAddresses.indexWhere((a) => a.id == address.id);
    if (index != -1) {
      if (address.isDefault) {
        for (int i = 0; i < _shipmentAddresses.length; i++) {
          if (_shipmentAddresses[i].isDefault && i != index) {
            _shipmentAddresses[i] = _shipmentAddresses[i].copyWith(isDefault: false);
          }
        }
      }
      _shipmentAddresses[index] = address;
      AppDatabase.instance.saveShipmentAddress(address.toMap());
      notifyListeners();
    }
  }

  void deleteShipmentAddress(String id) {
    final removed = _shipmentAddresses.indexWhere((a) => a.id == id);
    if (removed != -1) {
      final wasDefault = _shipmentAddresses[removed].isDefault;
      _shipmentAddresses.removeAt(removed);
      AppDatabase.instance.deleteShipmentAddress(id);
      if (wasDefault && _shipmentAddresses.isNotEmpty) {
        _shipmentAddresses[0] = _shipmentAddresses[0].copyWith(isDefault: true);
        AppDatabase.instance.setDefaultShipmentAddress(_shipmentAddresses[0].id);
      }
      notifyListeners();
    }
  }

  void setDefaultShipmentAddress(String id) {
    for (int i = 0; i < _shipmentAddresses.length; i++) {
      final a = _shipmentAddresses[i];
      if (a.id == id && !a.isDefault) {
        _shipmentAddresses[i] = a.copyWith(isDefault: true);
      } else if (a.id != id && a.isDefault) {
        _shipmentAddresses[i] = a.copyWith(isDefault: false);
      }
    }
    AppDatabase.instance.setDefaultShipmentAddress(id);
    notifyListeners();
  }

  /// Initializes the on-device SQLite database and photo cache storage.
  Future<void> initStorage() async {
    try {
      await AppDatabase.instance.init();
      await AppImageCacheService.instance.init();

      // Restore user's preferred language saved in local storage (if any)
      final savedLang = await AppDatabase.instance.getPreference('app_language');
      if (savedLang != null && savedLang.isNotEmpty) {
        _isManualLocale = true;
        if (savedLang == 'en') {
          _locale = const Locale('en');
        } else if (savedLang == 'ps') {
          _locale = const Locale('ps');
        } else {
          _locale = const Locale('fa', 'AF');
        }
      }

      // Restore saved server endpoint override if any
      final savedEndpoint = await AppDatabase.instance.getPreference('custom_server_endpoint');
      if (savedEndpoint != null && savedEndpoint.isNotEmpty) {
        ApiConfig.setCustomBaseUrl(savedEndpoint);
      }

      // Restore user's preferred calendar type (default: system)
      final savedCalendar = await AppDatabase.instance.getPreference('app_calendar_type');
      if (savedCalendar != null && savedCalendar.isNotEmpty) {
        _calendarType = AppCalendarTypeExtension.fromString(savedCalendar);
      }

      AppDatabase.instance.setSession(
        userId: _userProfile.username,
        languageCode: _locale.languageCode,
      );

      final activeSession = await AppDatabase.instance.getActiveUserSession();
      if (activeSession != null) {
        _userProfile = _userProfile.copyWith(
          username: activeSession.userId,
          email: activeSession.userEmail,
          phone: activeSession.userPhone,
          firstName: activeSession.userName.split(' ').first,
          lastName: activeSession.userName.split(' ').length > 1
              ? activeSession.userName.split(' ').sublist(1).join(' ')
              : '',
        );
      }

      final dbAddresses = await AppDatabase.instance.getShipmentAddresses();
      if (dbAddresses.isNotEmpty) {
        _shipmentAddresses.clear();
        for (final m in dbAddresses) {
          _shipmentAddresses.add(ShipmentAddress.fromMap(m));
        }
      } else {
        // Seed initial shipment addresses to SQLite
        for (final a in _shipmentAddresses) {
          await AppDatabase.instance.saveShipmentAddress(a.toMap());
        }
      }

      notifyListeners();
    } catch (_) {}
  }
}

/// Model representing a user's delivery/shipment address.
class ShipmentAddress {
  final String id;
  final String recipientName;
  final String phoneNumber;
  final String province;
  final String city;
  final String district;
  final String streetAddress;
  final String? deliveryNotes;
  final String label; // 'Home', 'Office', 'Other'
  final bool isDefault;

  const ShipmentAddress({
    required this.id,
    required this.recipientName,
    required this.phoneNumber,
    this.province = 'Kabul',
    required this.city,
    required this.district,
    required this.streetAddress,
    this.deliveryNotes,
    this.label = 'Home',
    this.isDefault = false,
  });

  ShipmentAddress copyWith({
    String? id,
    String? recipientName,
    String? phoneNumber,
    String? province,
    String? city,
    String? district,
    String? streetAddress,
    String? deliveryNotes,
    String? label,
    bool? isDefault,
  }) {
    return ShipmentAddress(
      id: id ?? this.id,
      recipientName: recipientName ?? this.recipientName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      province: province ?? this.province,
      city: city ?? this.city,
      district: district ?? this.district,
      streetAddress: streetAddress ?? this.streetAddress,
      deliveryNotes: deliveryNotes ?? this.deliveryNotes,
      label: label ?? this.label,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'recipient_name': recipientName,
        'phone_number': phoneNumber,
        'province': province,
        'city': city,
        'street_address': district.isNotEmpty ? '$district, $streetAddress' : streetAddress,
        'tag': label,
        'is_default': isDefault ? 1 : 0,
      };

  factory ShipmentAddress.fromMap(Map<String, dynamic> map) {
    final rawAddress = (map['street_address'] ?? map['streetAddress']) as String? ?? '';
    return ShipmentAddress(
      id: map['id'] as String,
      recipientName: (map['recipient_name'] ?? map['recipientName']) as String? ?? '',
      phoneNumber: (map['phone_number'] ?? map['phoneNumber']) as String? ?? '',
      province: map['province'] as String? ?? 'Kabul',
      city: map['city'] as String? ?? 'Kabul',
      district: '',
      streetAddress: rawAddress,
      label: (map['tag'] ?? map['label']) as String? ?? 'Home',
      isDefault: (map['is_default'] == 1 || map['isDefault'] == true),
    );
  }
}
