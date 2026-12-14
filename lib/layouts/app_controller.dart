import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:layatanahi_auth_kit/layatanahi_auth_kit.dart';
import 'package:layatanahi_mobile/layouts/controller/app_auth_session_coordinator.dart';
import 'package:layatanahi_mobile/layouts/controller/app_locale_helper.dart';
import 'package:layatanahi_mobile/layouts/controller/app_storage_initializer.dart';
import 'package:layatanahi_mobile/layouts/notification_preferences.dart';
import 'package:layatanahi_mobile/models/shipment_address.dart';
import 'package:layatanahi_mobile/models/user_profile.dart';
import 'package:layatanahi_mobile/services/ai_chat_service.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/services/app_date_formatter.dart';
import 'package:layatanahi_mobile/services/cache/app_cache_store.dart';
import 'package:layatanahi_mobile/services/cache/app_preferences_store.dart';
import 'package:layatanahi_mobile/services/connected_account_service.dart';
import 'package:layatanahi_mobile/services/customer_catalog_repository.dart';
import 'package:layatanahi_mobile/services/customer_notification_service.dart';
import 'package:layatanahi_mobile/services/profile/customer_profile_service.dart';
import 'package:layatanahi_mobile/services/secure_token_storage.dart';
import 'package:layatanahi_mobile/services/two_factor_service.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

export 'package:layatanahi_mobile/models/shipment_address.dart';
export 'package:layatanahi_mobile/models/user_profile.dart';

part 'controller/app_controller_auth_mixin.dart';
part 'controller/app_controller_cart_mixin.dart';
part 'controller/app_controller_prefs_mixin.dart';

abstract class _AppControllerBase extends ChangeNotifier {
  final AppAuthSessionCoordinator _session = AppAuthSessionCoordinator();
  bool _isLoggedIn = false;
  String? _authToken;
  int? _currentUserId;
  UserProfile _userProfile = _emptyProfile();

  static UserProfile _emptyProfile() => UserProfile(
    firstName: '',
    lastName: '',
    username: '',
    phone: '',
    email: '',
  );

  String get _cacheLocaleCode;
  String get cacheUserId;
  void _clearCartState();
  void _loadPersistedCartState({bool mergeGuest = false});
  void _clearPersistedCartKey(String? userId);
  void _resetPrefsState();
  void _clearAddressesState();
  Future<void> loadCachedShipmentAddresses();
  Future<void> _reloadPartitionData();
}

/// Global controller managing app-wide theme, locale, authentication sessions,
/// shopping cart, notification preferences, and shipment addresses.
class AppController extends _AppControllerBase
    with
        _AppControllerCartMixin,
        _AppControllerPrefsMixin,
        _AppControllerAuthMixin {
  AppController._() {
    _locale = resolveDefaultLocale();
    ApiConfig.setActiveLanguageCode(_locale.languageCode);
  }

  /// Singleton instance of [AppController].
  static final AppController instance = AppController._();

  ThemeMode _themeMode = ThemeMode.system;
  late Locale _locale;
  bool _isManualLocale = false;
  AppCalendarType _calendarType = AppCalendarType.system;
  Future<void>? _startupHydrationFuture;

  @override
  String get _cacheLocaleCode {
    final code = _locale.languageCode.trim().toLowerCase();
    return code.isEmpty ? 'en' : code;
  }

  @override
  String get cacheUserId {
    if (!_isLoggedIn) {
      return 'guest';
    }
    final acct = _session.activeAccountId?.trim() ?? '';
    if (acct.isNotEmpty) {
      return acct;
    }
    final uid = currentUserId;
    if (uid != null && uid > 0) {
      return 'uid_$uid';
    }
    final uname = _userProfile.username.trim();
    if (uname.isNotEmpty) {
      return uname;
    }
    final email = _userProfile.email.trim();
    if (email.isNotEmpty) {
      return email;
    }
    return 'guest';
  }

  /// Active theme mode (`system`, `light`, or `dark`).
  ThemeMode get themeMode => _themeMode;

  /// Active application [Locale].
  Locale get locale => _locale;

  /// Whether the user explicitly overrode the system locale.
  bool get isManualLocale => _isManualLocale;

  /// Active calendar display preference.
  AppCalendarType get calendarType => _calendarType;

  /// Whether a signed-in customer session is active.
  bool get isLoggedIn => _isLoggedIn;

  /// Whether the user is currently browsing as a guest.
  bool get isGuest => !_isLoggedIn;

  /// Active bearer token when signed in.
  String? get authToken => _authToken;

  /// Numeric backend user ID for the active session, when known.
  int? get currentUserId =>
      _currentUserId ?? _session.registry.state.activeAccount?.userId;

  /// Locally saved customer accounts available for fast switching.
  List<SavedAccountSession> get savedAccounts => _session.savedAccounts;

  /// Canonical identifier of the active saved account, if any.
  String? get activeAccountId => _session.activeAccountId;

  /// Sibling-app account hints eligible for 1-tap SSO sign-in.
  List<CrossAppAccountHint> get crossAppHints => _session.crossAppHints;

  /// Profile details for the active customer (empty when signed out).
  UserProfile get userProfile => _userProfile;

  /// Determines whether [locale] uses a Right-to-Left (RTL) text direction.
  static bool isRtlLocale(Locale locale) => AppLocaleHelper.isRtlLocale(locale);

  /// Resolves the app locale from [deviceLocale] or the platform locale.
  static Locale resolveDefaultLocale([Locale? deviceLocale]) =>
      AppLocaleHelper.resolveDefaultLocale(deviceLocale);

  /// Test hook forcing authentication state without touching storage.
  @visibleForTesting
  void debugSetLoggedIn(bool value) {
    _isLoggedIn = value;
    if (!value) {
      _authToken = null;
      _currentUserId = null;
      _session.resetInMemory();
      SecureTokenStorage.instance.clearMemoryForTesting();
    }
    notifyListeners();
  }

  /// Test hook clearing multi-account registry and token state between tests.
  @visibleForTesting
  Future<void> debugResetAccountRegistry() async {
    _session.resetInMemory();
    await SecureTokenStorage.instance.clearAccountsRegistryRaw();
    await SecureTokenStorage.instance.deleteToken();
    _isLoggedIn = false;
    _authToken = null;
    _currentUserId = null;
    _userProfile = _AppControllerBase._emptyProfile();
    notifyListeners();
  }

  /// Updates the active [ThemeMode].
  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) {
      return;
    }
    _themeMode = mode;
    notifyListeners();
  }

  void _invalidateLocaleDependentCaches() {
    CustomerCatalogRepository.instance.clearFilterOptionsCache();
    AiChatService.instance.clearCardCache();
    AppDataManager.instance.resetCatalogForLocaleSwitch();
  }

  /// Changes the app language manually and reloads partitioned cache data.
  void setLocale(Locale newLocale) {
    _isManualLocale = true;
    if (_locale == newLocale) {
      return;
    }
    _locale = newLocale;
    ApiConfig.setActiveLanguageCode(newLocale.languageCode);
    unawaited(
      AppPreferencesStore.instance.setString(
        AppPreferencesStore.keyAppLanguage,
        newLocale.languageCode,
      ),
    );
    _invalidateLocaleDependentCaches();
    _reloadPartitionData();
    if (_isLoggedIn) {
      unawaited(
        CustomerNotificationService.instance.registerCurrentPushToken(),
      );
    }
    notifyListeners();
  }

  /// Changes the calendar system preference (`system`, Solar Hijri, Hijri, Gregorian).
  void setCalendarType(AppCalendarType type) {
    if (_calendarType == type) {
      return;
    }
    _calendarType = type;
    unawaited(
      AppPreferencesStore.instance.setString(
        AppPreferencesStore.keyAppCalendarType,
        type.id,
      ),
    );
    notifyListeners();
  }

  @override
  Future<void> _reloadPartitionData() async {
    try {
      _clearAddressesState();
      await AppDataManager.instance.loadFromLocalCache();
      if (_isLoggedIn) {
        await loadCachedShipmentAddresses();
        await CustomerNotificationService.instance.loadCachedNotifications();
      }
      unawaited(AppDataManager.instance.syncFromBackend());
      notifyListeners();
    } catch (_) {}
  }

  /// Updates locale when system locale changes unless manually overridden.
  void handleSystemLocaleChanged(Locale newSystemLocale) {
    if (_isManualLocale) {
      return;
    }
    final resolved = resolveDefaultLocale(newSystemLocale);
    if (_locale != resolved) {
      _locale = resolved;
      ApiConfig.setActiveLanguageCode(_locale.languageCode);
      _invalidateLocaleDependentCaches();
      _reloadPartitionData();
      notifyListeners();
    }
  }

  /// Clears manual locale selection and follows the system default locale.
  void resetToSystemLocale() {
    _isManualLocale = false;
    final resolved = resolveDefaultLocale();
    if (_locale != resolved) {
      _locale = resolved;
      ApiConfig.setActiveLanguageCode(_locale.languageCode);
      _invalidateLocaleDependentCaches();
      _reloadPartitionData();
      notifyListeners();
    }
  }

  /// Non-blocking startup hydration future started by `main()`, if any.
  Future<void>? get startupHydrationFuture => _startupHydrationFuture;

  /// Starts local storage initialization and local JSON cache hydration in the
  /// background so the UI can open immediately on frame 1.
  Future<void> startBackgroundHydration() {
    return _startupHydrationFuture ??= _performStartupHydration();
  }

  Future<void> _performStartupHydration() async {
    try {
      await AppPreferencesStore.instance.init().timeout(
        const Duration(seconds: 2),
      );
      final savedLang = AppPreferencesStore.instance.getString(
        AppPreferencesStore.keyAppLanguage,
      );
      if (savedLang != null && savedLang.isNotEmpty) {
        final resolved = AppLocaleHelper.fromSavedLanguageCode(savedLang);
        if (resolved != _locale) {
          _isManualLocale = true;
          _locale = resolved;
          ApiConfig.setActiveLanguageCode(_locale.languageCode);
          notifyListeners();
        }
      }
      await AppCacheStore.instance.init().timeout(const Duration(seconds: 2));
      await AppDataManager.instance
          .loadFromLocalCache(onlyIfEmpty: true)
          .timeout(const Duration(seconds: 2));
    } catch (e) {
      debugPrint('Startup catalog cache load: $e');
    }
    try {
      await initStorage().timeout(const Duration(seconds: 3));
    } catch (e) {
      debugPrint('Startup storage initialization: $e');
    }
    try {
      await AppDataManager.instance
          .loadFromLocalCache(onlyIfEmpty: true)
          .timeout(const Duration(seconds: 2));
    } catch (e) {
      debugPrint('Startup local cache load: $e');
    }
  }

  /// Initializes preference storage, 7-day JSON cache, image cache, and
  /// multi-account session state.
  Future<void> initStorage() async {
    final init = await initializeAppStorage(
      accountRegistry: _session.registry,
      currentLocale: _locale,
    );
    if (init == null) {
      return;
    }
    if (init.savedLocale != null) {
      _isManualLocale = true;
      _locale = init.savedLocale!;
      ApiConfig.setActiveLanguageCode(_locale.languageCode);
    }
    if (init.calendarType != null) {
      _calendarType = init.calendarType!;
    }
    final active = init.activeAccount;
    if (active != null) {
      _isLoggedIn = true;
      _authToken = active.token;
      _currentUserId = active.userId;
      final dbUserId = active.userName.trim().isNotEmpty
          ? active.userName.trim()
          : active.accountId;
      _userProfile = _userProfile.copyWith(
        username: dbUserId,
        email: active.email,
        phone: active.phone ?? '',
        firstName: active.firstName,
        lastName: active.lastName,
        avatarUrl: ApiConfig.resolveImageUrl(active.avatarUrl),
      );
      _loadPersistedCartState();
      await CustomerProfileService.instance.loadCachedProfile();
      await loadCachedShipmentAddresses();
      await CustomerNotificationService.instance.loadCachedNotifications();
      unawaited(_session.syncCrossAppVault());
      unawaited(refreshCrossAppHints());
      unawaited(
        CustomerNotificationService.instance.onAuthenticatedSessionActive(),
      );
    } else {
      _clearAddressesState();
      _loadPersistedCartState();
      unawaited(refreshCrossAppHints());
    }
    notifyListeners();
  }
}
