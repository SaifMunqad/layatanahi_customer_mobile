import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:layatanahi_auth_kit/layatanahi_auth_kit.dart';
import 'package:layatanahi_mobile/layouts/notification_preferences.dart';
import 'package:layatanahi_mobile/services/ai_chat_service.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/services/app_database.dart';
import 'package:layatanahi_mobile/services/app_date_formatter.dart';
import 'package:layatanahi_mobile/services/app_image_cache_service.dart';
import 'package:layatanahi_mobile/services/connected_account_service.dart';
import 'package:layatanahi_mobile/services/device_info_service.dart';
import 'package:layatanahi_mobile/services/mobile_auth_adapter.dart';
import 'package:layatanahi_mobile/services/secure_token_storage.dart';
import 'package:layatanahi_mobile/services/social_auth_service.dart';
import 'package:layatanahi_mobile/services/two_factor_service.dart';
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

  // Authentication status. The app starts signed out; a user becomes signed in
  // through [login] (or by restoring a persisted session in [initStorage]) and
  // returns to the signed-out state through [logout].
  bool _isLoggedIn = false;
  bool get isLoggedIn => _isLoggedIn;

  String? _authToken;
  String? get authToken => _authToken;

  SavedAccountRegistry _accountRegistry = SavedAccountRegistry(
    const MobileAccountRegistryStore(),
  );
  List<CrossAppAccountHint> _crossAppHints = const [];

  List<SavedAccountSession> get savedAccounts =>
      _accountRegistry.state.accounts;
  String? get activeAccountId => _accountRegistry.state.activeAccountId;
  List<CrossAppAccountHint> get crossAppHints => _crossAppHints;

  /// True while nobody is signed in (browsing without an account).
  bool get isGuest => !_isLoggedIn;

  /// Test hook to force the authentication state without touching storage.
  @visibleForTesting
  void debugSetLoggedIn(bool value) {
    _isLoggedIn = value;
    if (!value) {
      _authToken = null;
      _accountRegistry = SavedAccountRegistry(const MobileAccountRegistryStore());
      _crossAppHints = const [];
      SecureTokenStorage.instance.clearMemoryForTesting();
    }
    notifyListeners();
  }

  /// Test hook to reset multi-account registry and hints cleanly between tests.
  @visibleForTesting
  Future<void> debugResetAccountRegistry() async {
    _accountRegistry = SavedAccountRegistry(const MobileAccountRegistryStore());
    _crossAppHints = const [];
    await SecureTokenStorage.instance.clearAccountsRegistryRaw();
    await SecureTokenStorage.instance.deleteToken();
    _isLoggedIn = false;
    _authToken = null;
    _userProfile = _emptyProfile();
    notifyListeners();
  }

  static UserProfile _emptyProfile() => UserProfile(
    firstName: '',
    lastName: '',
    username: '',
    phone: '',
    email: '',
  );

  // Current logged in user profile (empty while signed out)
  UserProfile _userProfile = _emptyProfile();
  UserProfile get userProfile => _userProfile;

  /// Determines if a given locale uses a Right-to-Left (RTL) text direction.
  static bool isRtlLocale(Locale locale) {
    final lang = locale.languageCode.toLowerCase();
    final script = locale.scriptCode?.toLowerCase();

    // Check known RTL scripts
    const rtlScripts = {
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
    if (script != null && rtlScripts.contains(script)) {
      return true;
    }

    // Comprehensive check of RTL language codes
    const rtlLanguages = {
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
      _shipmentAddresses.clear();
      if (AppDatabase.instance.isOpen) {
        final settings = await AppDatabase.instance.getUserSettings();
        if (settings != null && settings['notification_prefs_json'] != null) {
          // Can reload notification preferences if desired
        }
        await AppDataManager.instance.loadFromLocalCache();
      }
      unawaited(AppDataManager.instance.syncFromBackend());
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
    _isLoggedIn = true;
    AppDatabase.instance.setSession(userId: updated.username);
    if (AppDatabase.instance.isOpen) {
      unawaited(
        AppDatabase.instance.saveUserSession(
          UserSession(
            userId: updated.username,
            authToken: _authToken,
            userName: updated.fullName,
            userEmail: updated.email,
            userPhone: updated.phone,
            isActive: true,
            createdAt: DateTime.now().millisecondsSinceEpoch,
            updatedAt: DateTime.now().millisecondsSinceEpoch,
          ),
        ),
      );
    }
    notifyListeners();
  }

  /// Set user avatar bytes
  void updateAvatar(Uint8List? bytes) {
    _userProfile = _userProfile.copyWith(avatarBytes: bytes);
    notifyListeners();
  }

  /// Update connected social accounts flags without full partition reload
  void updateConnectedAccounts({
    bool? isGoogleConnected,
    bool? isFacebookConnected,
  }) {
    _userProfile = _userProfile.copyWith(
      isGoogleConnected: isGoogleConnected ?? _userProfile.isGoogleConnected,
      isFacebookConnected: isFacebookConnected ?? _userProfile.isFacebookConnected,
    );
    notifyListeners();
  }

  /// Login as user and upsert the account into the local multi-account switcher.
  void login({
    required String email,
    required String username,
    int? userId,
    String? avatarUrl,
    String? authToken,
    String? firstName,
    String? lastName,
    String? phone,
  }) {
    final previousUserId = _userProfile.username;
    _isLoggedIn = true;
    if (authToken != null && authToken.trim().isNotEmpty) {
      _authToken = authToken.trim();
      unawaited(SecureTokenStorage.instance.writeToken(_authToken!));
    }
    if (previousUserId != username) {
      _shipmentAddresses.clear();
      AppDataManager.instance.clearUserSessionData();
      AiChatService.instance.setActiveSessionUuid(null);
      ConnectedAccountService.instance.reset();
    }
    _userProfile = _userProfile.copyWith(
      email: email,
      username: username,
      firstName: firstName ?? _userProfile.firstName,
      lastName: lastName ?? _userProfile.lastName,
      phone: phone ?? _userProfile.phone,
    );
    AppDatabase.instance.setSession(userId: username);
    if (AppDatabase.instance.isOpen) {
      AppDatabase.instance.saveUserSession(
        UserSession(
          userId: username,
          authToken: _authToken,
          userName: _userProfile.fullName,
          userEmail: email,
          userPhone: _userProfile.phone,
          avatarUrl: avatarUrl,
          isActive: true,
          createdAt: DateTime.now().millisecondsSinceEpoch,
          updatedAt: DateTime.now().millisecondsSinceEpoch,
        ),
      );
    }

    final effectiveToken = (_authToken ?? '').trim();
    if (effectiveToken.isNotEmpty) {
      final accountId = SavedAccountSession.canonicalId(
        userId: userId,
        email: email,
        userName: username,
      );
      final sessionEntry = SavedAccountSession(
        accountId: accountId,
        userId: userId,
        email: email.trim(),
        userName: username.trim(),
        firstName: _userProfile.firstName,
        lastName: _userProfile.lastName,
        phone: _userProfile.phone.isNotEmpty ? _userProfile.phone : null,
        avatarUrl: avatarUrl,
        token: effectiveToken,
        scope: 'customer',
        lastUsedAt: DateTime.now(),
      );
      unawaited(_persistAccountToRegistry(sessionEntry));
    }

    _reloadPartitionData();
    notifyListeners();
  }

  /// Async login variant that awaits persisting the multi-account registry and
  /// cross-app SSO vault sync.
  Future<void> loginAndPersist({
    required String email,
    required String username,
    int? userId,
    String? avatarUrl,
    required String authToken,
    String? firstName,
    String? lastName,
    String? phone,
  }) async {
    login(
      email: email,
      username: username,
      userId: userId,
      avatarUrl: avatarUrl,
      authToken: authToken,
      firstName: firstName,
      lastName: lastName,
      phone: phone,
    );
    final accountId = SavedAccountSession.canonicalId(
      userId: userId,
      email: email,
      userName: username,
    );
    final sessionEntry = SavedAccountSession(
      accountId: accountId,
      userId: userId,
      email: email.trim(),
      userName: username.trim(),
      firstName: _userProfile.firstName,
      lastName: _userProfile.lastName,
      phone: _userProfile.phone.isNotEmpty ? _userProfile.phone : null,
      avatarUrl: avatarUrl,
      token: authToken.trim(),
      scope: 'customer',
      lastUsedAt: DateTime.now(),
    );
    await _persistAccountToRegistry(sessionEntry);
  }

  Future<void> _persistAccountToRegistry(SavedAccountSession entry) async {
    try {
      await _accountRegistry.upsertAccount(
        entry,
        setActive: true,
        clearManualSignOut: true,
      );
      await _syncCrossAppVault();
      _crossAppHints = await _fetchFilteredCrossAppHints();
      notifyListeners();
    } catch (_) {}
  }

  Future<List<CrossAppAccountHint>> _fetchFilteredCrossAppHints() async {
    try {
      final raw = await CrossAppSsoBridge.instance.querySiblingAccounts(
        siblingAppKind: 'business',
      );
      return raw
          .where(
            (hint) =>
                _accountRegistry.state.findAccount(
                  userId: hint.userId,
                  email: hint.email,
                  accountId: hint.accountId,
                ) ==
                null,
          )
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> refreshCrossAppHints() async {
    _crossAppHints = await _fetchFilteredCrossAppHints();
    notifyListeners();
  }

  Future<void> _syncCrossAppVault() async {
    try {
      await CrossAppSsoBridge.instance.syncOwnAccounts(
        appKind: 'customer',
        baseUrl: ApiConfig.serverOrigin,
        accounts: _accountRegistry.state.accounts,
        activeAccountId: _accountRegistry.state.activeAccountId,
      );
    } catch (_) {}
  }

  /// Explicit 1-tap "Continue as ..." using an account currently signed in on
  /// Layatanahi Business. Clears any local sign-out tombstone for that account.
  Future<bool> loginWithCrossAppHint(CrossAppAccountHint hint) async {
    await _accountRegistry.clearManualSignOut(
      userId: hint.userId,
      email: hint.email,
      accountId: hint.accountId,
    );

    final ssoCodeRes =
        await CrossAppSsoBridge.instance.requestSsoCodeFromSibling(
      siblingAppKind: 'business',
      targetPortal: 'customer',
      userId: hint.userId,
      email: hint.email,
      accountId: hint.accountId,
    );
    if (ssoCodeRes == null || !ssoCodeRes.isValid) {
      await refreshCrossAppHints();
      return false;
    }

    final deviceName = await DeviceInfoService.instance.getDeviceModelName();
    final result = await MobileAuthKit.auth.exchangeSsoCode(
      code: ssoCodeRes.ssoCode,
      deviceName: deviceName,
      persistToken: true,
    );
    if (!result.isSuccess || (result.token?.trim().isNotEmpty != true)) {
      return false;
    }

    await _completeSsoLogin(result, fallbackHint: hint);
    return true;
  }

  Future<void> _completeSsoLogin(
    SharedLoginResult result, {
    CrossAppAccountHint? fallbackHint,
  }) async {
    final userData = result.user ?? const {};
    final customerData = result.customer ?? const {};
    final userId = (userData['id'] as num?)?.toInt() ??
        int.tryParse(userData['id']?.toString() ?? '') ??
        fallbackHint?.userId;
    final email = (userData['email'] ??
            customerData['email'] ??
            fallbackHint?.email ??
            '')
        .toString()
        .trim();
    final firstName = (customerData['first_name'] ??
            userData['first_name'] ??
            fallbackHint?.firstName ??
            '')
        .toString()
        .trim();
    final lastName = (customerData['last_name'] ??
            userData['last_name'] ??
            fallbackHint?.lastName ??
            '')
        .toString()
        .trim();
    final phone = (customerData['phone'] ?? userData['phone'] ?? '')
        .toString()
        .trim();
    final rawUsername = (customerData['username'] ??
            userData['user_name'] ??
            userData['username'] ??
            fallbackHint?.userName ??
            '')
        .toString()
        .trim();
    final username = rawUsername.isNotEmpty
        ? rawUsername
        : (email.isNotEmpty ? email.split('@').first : 'user');
    final avatarUrl = (userData['photo_link'] ??
            userData['avatar_url'] ??
            fallbackHint?.avatarUrl)
        ?.toString();

    await loginAndPersist(
      email: email,
      username: username,
      userId: userId,
      avatarUrl: avatarUrl,
      authToken: result.token!.trim(),
      firstName: firstName,
      lastName: lastName,
      phone: phone,
    );
  }

  /// Switches the active signed-in customer account cleanly without signing out
  /// other saved accounts in this app or touching Layatanahi Business.
  Future<bool> switchAccount(SavedAccountSession target) async {
    if (target.accountId == _accountRegistry.state.activeAccountId &&
        _isLoggedIn &&
        _authToken == target.token) {
      return true;
    }

    final updated = await _accountRegistry.switchActive(target.accountId);
    final active = updated.activeAccount;
    if (active == null) return false;

    await _activateSavedAccount(active);
    return true;
  }

  Future<void> _activateSavedAccount(SavedAccountSession active) async {
    _isLoggedIn = true;
    _authToken = active.token;
    await SecureTokenStorage.instance.writeToken(active.token);

    _shipmentAddresses.clear();
    AppDataManager.instance.clearUserSessionData();
    AiChatService.instance.setActiveSessionUuid(null);
    ConnectedAccountService.instance.reset();

    final dbUserId = active.userName.trim().isNotEmpty
        ? active.userName.trim()
        : active.accountId;

    _userProfile = UserProfile(
      firstName: active.firstName,
      lastName: active.lastName,
      username: dbUserId,
      phone: active.phone ?? '',
      email: active.email,
    );

    AppDatabase.instance.setSession(userId: dbUserId);
    if (AppDatabase.instance.isOpen) {
      await AppDatabase.instance.saveUserSession(
        UserSession(
          userId: dbUserId,
          authToken: active.token,
          userName: active.fullName,
          userEmail: active.email,
          userPhone: active.phone ?? '',
          avatarUrl: active.avatarUrl,
          isActive: true,
          createdAt: DateTime.now().millisecondsSinceEpoch,
          updatedAt: DateTime.now().millisecondsSinceEpoch,
        ),
      );
      await _reloadPartitionData();
    }

    await _syncCrossAppVault();
    _crossAppHints = await _fetchFilteredCrossAppHints();
    notifyListeners();
  }

  /// App-scoped sign-out of a single account ([accountId]).
  /// Removes only [accountId] from this Customer app (and records an anti-loop
  /// tombstone), switches to another saved account if one exists, and leaves
  /// Layatanahi Business untouched.
  Future<void> logoutAccount(
    String accountId, {
    bool revokeRemote = true,
  }) async {
    final target = _accountRegistry.state.findAccount(accountId: accountId);
    final nextRegistry = await _accountRegistry.removeAccount(
      accountId,
      recordManualSignOut: true,
    );

    if (revokeRemote && target != null && target.token.trim().isNotEmpty) {
      unawaited(
        TwoFactorService.instance
            .logout(token: target.token)
            .catchError((_) => ApiResponse.error(0, '')),
      );
    }

    if (AppDatabase.instance.isOpen && target != null) {
      try {
        if (target.userName.trim().isNotEmpty) {
          await AppDatabase.instance.signOutUserSession(target.userName);
        }
        await AppDatabase.instance.signOutUserSession(target.accountId);
      } catch (_) {}
    }

    final remainingActive = nextRegistry.activeAccount;
    if (remainingActive != null) {
      await _activateSavedAccount(remainingActive);
      return;
    }

    _isLoggedIn = false;
    _authToken = null;
    await SecureTokenStorage.instance.deleteToken();
    _shipmentAddresses.clear();
    _userProfile = _emptyProfile();
    _cartItems.clear();
    _notificationPreferences = const NotificationPreferences();
    AppDataManager.instance.clearUserSessionData();
    AiChatService.instance.setActiveSessionUuid(null);
    ConnectedAccountService.instance.reset();
    unawaited(SocialAuthService.instance.signOutNativeProviders());
    try {
      if (AppDatabase.instance.isOpen) {
        await AppDatabase.instance.signOutAllSessions();
        await _reloadPartitionData();
      }
    } catch (_) {}
    await _syncCrossAppVault();
    _crossAppHints = await _fetchFilteredCrossAppHints();
    notifyListeners();
  }

  /// Signs out all saved accounts in **this** Customer app while keeping
  /// Layatanahi Business untouched.
  Future<void> logoutAll({bool revokeRemote = true}) async {
    final tokens = _accountRegistry.state.accounts
        .map((a) => a.token.trim())
        .where((t) => t.isNotEmpty)
        .toList();
    if (tokens.isEmpty && (_authToken ?? '').trim().isNotEmpty) {
      tokens.add(_authToken!.trim());
    }

    await _accountRegistry.removeAll(recordManualSignOut: true);

    if (revokeRemote) {
      for (final token in tokens) {
        unawaited(
          TwoFactorService.instance
              .logout(token: token)
              .catchError((_) => ApiResponse.error(0, '')),
        );
      }
    }

    _isLoggedIn = false;
    _authToken = null;
    await SecureTokenStorage.instance.deleteToken();
    _shipmentAddresses.clear();
    _userProfile = _emptyProfile();
    _cartItems.clear();
    _notificationPreferences = const NotificationPreferences();
    AppDataManager.instance.clearUserSessionData();
    AiChatService.instance.setActiveSessionUuid(null);
    ConnectedAccountService.instance.reset();
    unawaited(SocialAuthService.instance.signOutNativeProviders());

    try {
      if (AppDatabase.instance.isOpen) {
        await AppDatabase.instance.signOutAllSessions();
        await _reloadPartitionData();
      }
    } catch (_) {}

    await _syncCrossAppVault();
    _crossAppHints = await _fetchFilteredCrossAppHints();
    notifyListeners();
  }

  /// Signs the active user out (app-scoped). If another saved account exists in
  /// this app, switches to it automatically; otherwise returns to guest mode.
  Future<void> logout() async {
    final activeId = _accountRegistry.state.activeAccount?.accountId;
    if (activeId != null) {
      await logoutAccount(activeId, revokeRemote: true);
      return;
    }

    final tokenToRevoke = _authToken ?? SecureTokenStorage.instance.cachedToken;
    await _accountRegistry.removeAll(recordManualSignOut: true);
    _isLoggedIn = false;
    _authToken = null;
    await SecureTokenStorage.instance.deleteToken();
    _shipmentAddresses.clear();
    _userProfile = _emptyProfile();
    _cartItems.clear();
    _notificationPreferences = const NotificationPreferences();
    AppDataManager.instance.clearUserSessionData();
    AiChatService.instance.setActiveSessionUuid(null);
    ConnectedAccountService.instance.reset();
    unawaited(SocialAuthService.instance.signOutNativeProviders());
    notifyListeners();

    if (tokenToRevoke != null && tokenToRevoke.isNotEmpty) {
      unawaited(
        TwoFactorService.instance
            .logout(token: tokenToRevoke)
            .catchError((_) => ApiResponse.error(0, '')),
      );
    }

    try {
      if (AppDatabase.instance.isOpen) {
        await AppDatabase.instance.signOutAllSessions();
        await _reloadPartitionData();
      }
    } catch (_) {}
    await _syncCrossAppVault();
    _crossAppHints = await _fetchFilteredCrossAppHints();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Cart State Management (stores only actual added Products)
  // ---------------------------------------------------------------------------
  final Map<String, CartItem> _cartItems = {};

  List<CartItem> get cartItems => _cartItems.values.toList();

  int get cartItemCount =>
      _cartItems.values.fold(0, (sum, item) => sum + item.quantity);

  bool isInCart(String productId) => _cartItems.containsKey(productId);

  int getProductQuantity(String productId) =>
      _cartItems[productId]?.quantity ?? 0;

  double get cartTotalPrice =>
      _cartItems.values.fold(0.0, (sum, item) => sum + item.totalPrice);

  String get cartFormattedTotal {
    final total = cartTotalPrice;
    final formatted = total
        .toStringAsFixed(0)
        .replaceAllMapped(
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
  NotificationPreferences _notificationPreferences =
      const NotificationPreferences();
  NotificationPreferences get notificationPreferences =>
      _notificationPreferences;

  void updateNotificationPreferences(NotificationPreferences prefs) {
    _notificationPreferences = prefs;
    notifyListeners();
  }

  void setMasterNotification(bool enabled) {
    if (_notificationPreferences.masterEnabled == enabled) return;
    _notificationPreferences = _notificationPreferences.copyWith(
      masterEnabled: enabled,
    );
    notifyListeners();
  }

  void setNotificationSound(bool enabled) {
    if (_notificationPreferences.soundEnabled == enabled) return;
    _notificationPreferences = _notificationPreferences.copyWith(
      soundEnabled: enabled,
    );
    notifyListeners();
  }

  void setNotificationSoundTone(String tone) {
    if (_notificationPreferences.soundTone == tone) return;
    _notificationPreferences = _notificationPreferences.copyWith(
      soundTone: tone,
    );
    notifyListeners();
  }

  void setNotificationVibrate(bool enabled) {
    if (_notificationPreferences.vibrateEnabled == enabled) return;
    _notificationPreferences = _notificationPreferences.copyWith(
      vibrateEnabled: enabled,
    );
    notifyListeners();
  }

  void setNotificationVibrationPattern(String pattern) {
    if (_notificationPreferences.vibrationPattern == pattern) return;
    _notificationPreferences = _notificationPreferences.copyWith(
      vibrationPattern: pattern,
    );
    notifyListeners();
  }

  void setNotificationBanners(bool enabled) {
    if (_notificationPreferences.bannersEnabled == enabled) return;
    _notificationPreferences = _notificationPreferences.copyWith(
      bannersEnabled: enabled,
    );
    notifyListeners();
  }

  void setNotificationBannerStyle(String style) {
    if (_notificationPreferences.bannerStyle == style) return;
    _notificationPreferences = _notificationPreferences.copyWith(
      bannerStyle: style,
    );
    notifyListeners();
  }

  void setNotificationLockScreen(String visibility) {
    if (_notificationPreferences.lockScreenVisibility == visibility) return;
    _notificationPreferences = _notificationPreferences.copyWith(
      lockScreenVisibility: visibility,
    );
    notifyListeners();
  }

  void setNotificationBadges(bool enabled) {
    if (_notificationPreferences.badgesEnabled == enabled) return;
    _notificationPreferences = _notificationPreferences.copyWith(
      badgesEnabled: enabled,
    );
    notifyListeners();
  }

  void setCategoryNotification(String category, bool enabled) {
    switch (category) {
      case 'orderUpdates':
        _notificationPreferences = _notificationPreferences.copyWith(
          orderUpdates: enabled,
        );
        break;
      case 'promotions':
        _notificationPreferences = _notificationPreferences.copyWith(
          promotions: enabled,
        );
        break;
      case 'securityAlerts':
        _notificationPreferences = _notificationPreferences.copyWith(
          securityAlerts: enabled,
        );
        break;
      case 'platformUpdates':
        _notificationPreferences = _notificationPreferences.copyWith(
          platformUpdates: enabled,
        );
        break;
      case 'chatMessages':
        _notificationPreferences = _notificationPreferences.copyWith(
          chatMessages: enabled,
        );
        break;
    }
    notifyListeners();
  }

  void setQuietHoursEnabled(bool enabled) {
    if (_notificationPreferences.quietHoursEnabled == enabled) return;
    _notificationPreferences = _notificationPreferences.copyWith(
      quietHoursEnabled: enabled,
    );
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
  final List<ShipmentAddress> _shipmentAddresses = [];

  List<ShipmentAddress> get shipmentAddresses =>
      List.unmodifiable(_shipmentAddresses);

  void replaceShipmentAddresses(List<ShipmentAddress> addresses) {
    _shipmentAddresses
      ..clear()
      ..addAll(addresses);
    notifyListeners();
  }

  void addShipmentAddress(ShipmentAddress address) {
    if (address.isDefault) {
      for (int i = 0; i < _shipmentAddresses.length; i++) {
        if (_shipmentAddresses[i].isDefault) {
          _shipmentAddresses[i] = _shipmentAddresses[i].copyWith(
            isDefault: false,
          );
        }
      }
    }
    _shipmentAddresses.add(address);
    notifyListeners();
  }

  void updateShipmentAddress(ShipmentAddress address) {
    final index = _shipmentAddresses.indexWhere((a) => a.id == address.id);
    if (index != -1) {
      if (address.isDefault) {
        for (int i = 0; i < _shipmentAddresses.length; i++) {
          if (_shipmentAddresses[i].isDefault && i != index) {
            _shipmentAddresses[i] = _shipmentAddresses[i].copyWith(
              isDefault: false,
            );
          }
        }
      }
      _shipmentAddresses[index] = address;
      notifyListeners();
    }
  }

  void deleteShipmentAddress(String id) {
    final removed = _shipmentAddresses.indexWhere((a) => a.id == id);
    if (removed != -1) {
      _shipmentAddresses.removeAt(removed);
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
    notifyListeners();
  }

  Future<void>? _startupHydrationFuture;

  /// Non-blocking startup hydration future started by `main()`, if any.
  Future<void>? get startupHydrationFuture => _startupHydrationFuture;

  /// Starts local storage initialization and SQLite cache hydration in the
  /// background so the UI can open immediately on frame 1.
  Future<void> startBackgroundHydration() {
    return _startupHydrationFuture ??= _performStartupHydration();
  }

  Future<void> _performStartupHydration() async {
    try {
      await initStorage().timeout(const Duration(seconds: 3));
    } catch (e) {
      debugPrint('Startup storage initialization: $e');
    }
    try {
      await AppDataManager.instance
          .loadFromLocalCache(onlyIfEmpty: true)
          .timeout(const Duration(seconds: 3));
    } catch (e) {
      debugPrint('Startup local cache load: $e');
    }
  }

  /// Initializes the on-device SQLite database and photo cache storage.
  Future<void> initStorage() async {
    try {
      await AppDatabase.instance.init();
      await AppImageCacheService.instance.init();

      // Restore user's preferred language saved in local storage (if any)
      final savedLang = await AppDatabase.instance.getPreference(
        'app_language',
      );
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

      // Restore user's preferred calendar type (default: system)
      final savedCalendar = await AppDatabase.instance.getPreference(
        'app_calendar_type',
      );
      if (savedCalendar != null && savedCalendar.isNotEmpty) {
        _calendarType = AppCalendarTypeExtension.fromString(savedCalendar);
      }

      AppDatabase.instance.setSession(languageCode: _locale.languageCode);

      final activeSession = await AppDatabase.instance.getActiveUserSession();
      final secureToken = await SecureTokenStorage.instance.readToken();
      final resolvedToken = (secureToken != null && secureToken.isNotEmpty)
          ? secureToken
          : activeSession?.authToken?.trim();

      final registryState = await _accountRegistry.load(
        legacyToken: resolvedToken,
        legacyHydrator: (tok) async {
          if (activeSession == null) return null;
          final parts = activeSession.userName.trim().split(RegExp(r'\s+'));
          return SavedAccountSession(
            accountId: SavedAccountSession.canonicalId(
              email: activeSession.userEmail,
              userName: activeSession.userId,
            ),
            email: activeSession.userEmail,
            userName: activeSession.userId,
            firstName: parts.isNotEmpty ? parts.first : '',
            lastName: parts.length > 1 ? parts.sublist(1).join(' ') : '',
            phone: activeSession.userPhone,
            avatarUrl: activeSession.avatarUrl,
            token: tok,
            scope: 'customer',
            lastUsedAt: DateTime.fromMillisecondsSinceEpoch(
              activeSession.updatedAt,
            ),
          );
        },
      );

      final activeAccount = registryState.activeAccount;
      if (activeAccount != null) {
        _isLoggedIn = true;
        _authToken = activeAccount.token;
        await SecureTokenStorage.instance.writeToken(activeAccount.token);
        final dbUserId = activeAccount.userName.trim().isNotEmpty
            ? activeAccount.userName.trim()
            : activeAccount.accountId;
        AppDatabase.instance.setSession(userId: dbUserId);
        _userProfile = _userProfile.copyWith(
          username: dbUserId,
          email: activeAccount.email,
          phone: activeAccount.phone ?? '',
          firstName: activeAccount.firstName,
          lastName: activeAccount.lastName,
        );
        unawaited(_syncCrossAppVault());
        unawaited(refreshCrossAppHints());
      } else {
        if (activeSession != null) {
          await SecureTokenStorage.instance.deleteToken();
          await AppDatabase.instance.signOutAllSessions();
        }
        unawaited(refreshCrossAppHints());
      }

      _shipmentAddresses.clear();

      notifyListeners();
    } catch (_) {}
  }
}

/// Model representing a user's delivery/shipment address.
class ShipmentAddress {
  final String id;
  final int customerCityId;
  final String recipientName;
  final String phoneNumber;
  final String province;
  final String city;
  final String district;
  final String streetAddress;
  final String? deliveryNotes;
  final String label; // 'Home', 'Office', 'Other'
  final bool isDefault;
  final double latitude;
  final double longitude;

  const ShipmentAddress({
    required this.id,
    this.customerCityId = 0,
    required this.recipientName,
    required this.phoneNumber,
    this.province = 'Kabul',
    required this.city,
    required this.district,
    required this.streetAddress,
    this.deliveryNotes,
    this.label = 'Home',
    this.isDefault = false,
    this.latitude = 0,
    this.longitude = 0,
  });

  ShipmentAddress copyWith({
    String? id,
    int? customerCityId,
    String? recipientName,
    String? phoneNumber,
    String? province,
    String? city,
    String? district,
    String? streetAddress,
    String? deliveryNotes,
    String? label,
    bool? isDefault,
    double? latitude,
    double? longitude,
  }) {
    return ShipmentAddress(
      id: id ?? this.id,
      customerCityId: customerCityId ?? this.customerCityId,
      recipientName: recipientName ?? this.recipientName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      province: province ?? this.province,
      city: city ?? this.city,
      district: district ?? this.district,
      streetAddress: streetAddress ?? this.streetAddress,
      deliveryNotes: deliveryNotes ?? this.deliveryNotes,
      label: label ?? this.label,
      isDefault: isDefault ?? this.isDefault,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'customer_city_id': customerCityId,
    'recipient_name': recipientName,
    'phone_number': phoneNumber,
    'province': province,
    'city': city,
    'district': district,
    'street_address': district.isNotEmpty
        ? '$district, $streetAddress'
        : streetAddress,
    'tag': label,
    'is_default': isDefault ? 1 : 0,
    'latitude': latitude,
    'longitude': longitude,
    'delivery_notes': deliveryNotes,
  };

  factory ShipmentAddress.fromApi(Map<String, dynamic> map) {
    final city = map['customer_city'] is Map
        ? Map<String, dynamic>.from(map['customer_city'] as Map)
        : (map['city'] is Map
            ? Map<String, dynamic>.from(map['city'] as Map)
            : <String, dynamic>{});
    final cityName = city['name']?.toString() ??
        city['title']?.toString() ??
        city['name_en']?.toString() ??
        city['name_prs']?.toString() ??
        city['code']?.toString() ??
        (map['city'] is String ? map['city'].toString() : null) ??
        map['city_name']?.toString() ??
        '';

    return ShipmentAddress(
      id: map['id']?.toString() ?? '',
      customerCityId:
          int.tryParse(map['customer_city_id']?.toString() ?? '') ?? 0,
      recipientName: map['recipient_name']?.toString() ??
          map['contact_name']?.toString() ??
          map['name']?.toString() ??
          map['full_name']?.toString() ??
          '',
      phoneNumber: map['phone']?.toString() ??
          map['phone_number']?.toString() ??
          map['mobile']?.toString() ??
          map['contact_phone']?.toString() ??
          '',
      province: map['province']?.toString() ??
          city['province']?.toString() ??
          'Kabul',
      city: cityName,
      district: map['district']?.toString() ??
          map['address_two']?.toString() ??
          map['area']?.toString() ??
          map['nahia']?.toString() ??
          '',
      streetAddress: map['address_one']?.toString() ??
          map['street_address']?.toString() ??
          map['address']?.toString() ??
          map['address_line_1']?.toString() ??
          '',
      deliveryNotes: map['delivery_instructions']?.toString() ??
          map['notes']?.toString() ??
          map['instructions']?.toString() ??
          map['delivery_notes']?.toString(),
      label: map['label']?.toString() ??
          map['tag']?.toString() ??
          map['type']?.toString() ??
          'Home',
      isDefault: map['is_default'] == true ||
          map['is_default'] == 1 ||
          map['is_default'] == '1' ||
          map['default'] == true ||
          map['default'] == 1,
      latitude: double.tryParse(
              map['latitude']?.toString() ?? map['lat']?.toString() ?? '') ??
          0,
      longitude: double.tryParse(map['longitude']?.toString() ??
              map['lng']?.toString() ??
              map['long']?.toString() ??
              '') ??
          0,
    );
  }

  factory ShipmentAddress.fromMap(Map<String, dynamic> map) {
    final rawAddress = (map['street_address'] ??
            map['streetAddress'] ??
            map['address_one'] ??
            map['address']) as String? ??
        '';
    return ShipmentAddress(
      id: map['id']?.toString() ?? '',
      customerCityId:
          int.tryParse(map['customer_city_id']?.toString() ?? '') ?? 0,
      recipientName: (map['recipient_name'] ??
              map['recipientName'] ??
              map['name']) as String? ??
          '',
      phoneNumber: (map['phone_number'] ??
              map['phoneNumber'] ??
              map['phone']) as String? ??
          '',
      province: map['province'] as String? ?? 'Kabul',
      city: map['city'] as String? ?? 'Kabul',
      district: map['district'] as String? ?? '',
      streetAddress: rawAddress,
      deliveryNotes: (map['delivery_notes'] ??
              map['deliveryNotes'] ??
              map['delivery_instructions'] ??
              map['notes']) as String?,
      label: (map['tag'] ?? map['label']) as String? ?? 'Home',
      isDefault: (map['is_default'] == 1 ||
          map['is_default'] == true ||
          map['isDefault'] == true),
      latitude: double.tryParse(
              map['latitude']?.toString() ?? map['lat']?.toString() ?? '') ??
          0,
      longitude: double.tryParse(map['longitude']?.toString() ??
              map['lng']?.toString() ??
              map['long']?.toString() ??
              '') ??
          0,
    );
  }
}
