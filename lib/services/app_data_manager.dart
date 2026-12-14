import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/brand_card.dart';
import 'package:layatanahi_mobile/components/business_card.dart';
import 'package:layatanahi_mobile/components/category_card.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/app_image_cache_service.dart';
import 'package:layatanahi_mobile/services/app_log_service.dart';
import 'package:layatanahi_mobile/services/cache/app_cache_store.dart';
import 'package:layatanahi_mobile/services/data_manager/cache_loader_helper.dart';
import 'package:layatanahi_mobile/services/data_manager/order_normalizer.dart';
import 'package:layatanahi_mobile/services/data_manager/payment_normalizer.dart';
import 'package:layatanahi_mobile/services/data_manager/tab_page_fetchers.dart';
import 'package:layatanahi_mobile/services/profile/customer_profile_service.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

part 'data_manager/app_data_businesses_mixin.dart';
part 'data_manager/app_data_orders_mixin.dart';
part 'data_manager/app_data_payments_mixin.dart';
part 'data_manager/app_data_sync_mixin.dart';
part 'data_manager/app_data_tabs_mixin.dart';
part 'data_manager/paginated_tab_state.dart';

abstract class _AppDataManagerBase extends ChangeNotifier {
  final PaginatedTabState<Product> productsState = PaginatedTabState<Product>(
    idSelector: (p) => p.id,
    signatureSelector: (p) =>
        '${p.id}|${p.name}|${p.price}|${p.oldPrice ?? ''}|${p.imageUrl ?? ''}|${p.sellerBusiness}',
  );
  final PaginatedTabState<CategoryItem> categoriesState =
      PaginatedTabState<CategoryItem>(
        idSelector: (c) => c.id,
        signatureSelector: (c) =>
            '${c.id}|${c.title}|${c.count}|${c.imageUrl ?? ''}',
      );
  final PaginatedTabState<BusinessItem> businessesState =
      PaginatedTabState<BusinessItem>(
        idSelector: (b) => b.id,
        signatureSelector: (b) =>
            '${b.id}|${b.name}|${b.category}|${b.address}|${b.logoUrl ?? ''}',
      );
  final PaginatedTabState<BrandItem> brandsState = PaginatedTabState<BrandItem>(
    idSelector: (b) => b.id,
    signatureSelector: (b) =>
        '${b.id}|${b.name}|${b.tag}|${b.country}|${b.countryFlag}',
  );

  final Map<String, String> _etags = <String, String>{};
  final Map<String, CacheFreshness> _cacheFreshness = <String, CacheFreshness>{};
  final Map<String, DateTime> _lastValidatedAt = <String, DateTime>{};

  List<Map<String, dynamic>> _banners = [];
  List<Map<String, dynamic>> _orders = [];
  int _ordersCurrentPage = 1;
  int _ordersLastPage = 1;
  int _ordersPerPage = 15;
  int _ordersTotal = 0;
  bool _hasSyncedOrdersFromServer = false;

  List<Map<String, dynamic>> _payments = [];
  int _paymentsCurrentPage = 1;
  int _paymentsLastPage = 1;
  int _paymentsPerPage = 15;
  int _paymentsTotal = 0;

  bool _isSyncingAll = false;
  bool _hasAttemptedSync = false;
  String? _syncError;
  DateTime? _lastSyncTime;
  Future<bool>? _activeSyncFuture;
  int _syncContextVersion = 0;
  int? _activeSyncContextVersion;

  String get _activeLocale {
    final code = AppController.instance.locale.languageCode.trim().toLowerCase();
    return code.isEmpty ? 'en' : code;
  }

  String get _activeUserId => AppController.instance.cacheUserId;

  String _validationMapKey(String cacheKey) =>
      '$_activeLocale::$_activeUserId::$cacheKey';

  bool _isCacheFresh(String cacheKey, CachePolicy policy) {
    final mapKey = _validationMapKey(cacheKey);
    final validated = _lastValidatedAt[mapKey];
    if (validated == null) {
      return false;
    }
    final age = AppCacheStore.instance.now.toUtc().difference(validated);
    return !age.isNegative && age <= policy.softTtl;
  }

  void _recordValidation(
    String cacheKey, {
    String? etag,
    CacheFreshness freshness = CacheFreshness.fresh,
    DateTime? validatedAt,
  }) {
    final mapKey = _validationMapKey(cacheKey);
    _cacheFreshness[mapKey] = freshness;
    _lastValidatedAt[mapKey] =
        (validatedAt ?? AppCacheStore.instance.now).toUtc();
    if (etag != null && etag.trim().isNotEmpty) {
      _etags[mapKey] = etag.trim();
    }
  }

  String? _etagFor(String cacheKey) => _etags[_validationMapKey(cacheKey)];

  void _setEtagFor(String cacheKey, String? etag) {
    final mapKey = _validationMapKey(cacheKey);
    if (etag != null && etag.trim().isNotEmpty) {
      _etags[mapKey] = etag.trim();
    } else {
      _etags.remove(mapKey);
    }
  }

  void _clearValidationFor(String cacheKey) {
    final mapKey = _validationMapKey(cacheKey);
    _etags.remove(mapKey);
    _cacheFreshness.remove(mapKey);
    _lastValidatedAt.remove(mapKey);
  }

  void _normalizeProductsBusinessNames();
  Future<void> _persistBusinessesToCache(
    List<BusinessItem> list, {
    String? etag,
  });
  Future<void> _persistOrdersToCache({String? etag});
  Future<void> _persistPaymentsToCache({String? etag});
  Future<bool> syncFromBackend({bool force = false});
  Future<bool> refreshProducts();
  Future<bool> refreshCategories();
  Future<bool> refreshBusinesses();
  Future<bool> refreshBrands();
  Future<bool> syncShipmentInfo();
  Future<bool> pruneExpiredAndOrphanedPayments({bool notify = true});
  Future<List<Map<String, dynamic>>> fetchUserOrders({
    int page = 1,
    int perPage = 15,
    String? status,
    bool append = false,
    bool forceRefresh = false,
  });
  Future<List<Map<String, dynamic>>> fetchUserPayments({
    int page = 1,
    int perPage = 15,
    String? status,
    String? search,
    bool append = false,
    bool forceRefresh = false,
  });
  Future<void> saveOrUpdateOrder(Map<String, dynamic> orderMap);
}

/// Centralized manager for synchronizing, caching, and serving application data
/// from the backend API and the 7-day offline [AppCacheStore].
class AppDataManager extends _AppDataManagerBase
    with
        _AppDataTabsMixin,
        _AppDataOrdersMixin,
        _AppDataPaymentsMixin,
        _AppDataBusinessesMixin,
        _AppDataSyncMixin {
  AppDataManager._();

  /// Singleton instance of [AppDataManager].
  static final AppDataManager instance = AppDataManager._();

  /// Loaded products list for the Home feed.
  List<Product> get products => productsState.items;

  /// Loaded storefront categories list.
  List<CategoryItem> get categories => categoriesState.items;

  /// Loaded official brands list.
  List<BrandItem> get brands => brandsState.items;

  /// Loaded verified businesses list.
  List<BusinessItem> get businesses => businessesState.items;

  /// Cached promotional banner payloads.
  List<Map<String, dynamic>> get banners => _banners;

  /// Cached / synced customer orders list.
  List<Map<String, dynamic>> get orders => _orders;

  /// Current orders page index.
  int get ordersCurrentPage => _ordersCurrentPage;

  /// Last available orders page index.
  int get ordersLastPage => _ordersLastPage;

  /// Orders page size.
  int get ordersPerPage => _ordersPerPage;

  /// Total order count reported by backend.
  int get ordersTotal => _ordersTotal;

  /// Whether more order pages are available.
  bool get hasMoreOrders => _ordersCurrentPage < _ordersLastPage;

  /// Whether unfiltered orders have synced from the server.
  bool get hasSyncedOrdersFromServer => _hasSyncedOrdersFromServer;

  /// Cached / synced customer payment records.
  List<Map<String, dynamic>> get payments => _payments;

  /// Current payments page index.
  int get paymentsCurrentPage => _paymentsCurrentPage;

  /// Last available payments page index.
  int get paymentsLastPage => _paymentsLastPage;

  /// Payments page size.
  int get paymentsPerPage => _paymentsPerPage;

  /// Total payment count reported by backend.
  int get paymentsTotal => _paymentsTotal;

  /// Whether more payment pages are available.
  bool get hasMorePayments => _paymentsCurrentPage < _paymentsLastPage;

  /// Whether a global sync or any Home tab refresh is currently running.
  bool get isLoading =>
      _isSyncingAll ||
      productsState.isLoading ||
      categoriesState.isLoading ||
      businessesState.isLoading ||
      brandsState.isLoading;

  /// Whether any sync cycle has been attempted.
  bool get hasAttemptedSync =>
      _hasAttemptedSync ||
      productsState.hasAttemptedSync ||
      categoriesState.hasAttemptedSync ||
      businessesState.hasAttemptedSync ||
      brandsState.hasAttemptedSync;

  /// Most recent synchronization error message, if any.
  String? get syncError => _syncError;

  /// Timestamp of the last completed sync cycle.
  DateTime? get lastSyncTime => _lastSyncTime;

  /// Returns `true` when [p] represents an expired timed payment.
  static bool isPaymentExpiredMap(Map<String, dynamic> p) =>
      isPaymentExpiredRecord(p);

  /// Returns `true` when [payment] matches any order in [orders].
  static bool doesPaymentMatchAnyOrder(
    Map<String, dynamic> payment,
    List<Map<String, dynamic>> orders,
  ) => doesPaymentMatchOrderList(payment, orders);

  @override
  void _normalizeProductsBusinessNames() {
    final updated = normalizeProductBusinessNames(
      productsState._items,
      businessesState._items,
    );
    if (updated != null) {
      productsState._items = updated;
    }
  }

  @override
  Future<void> _persistBusinessesToCache(
    List<BusinessItem> list, {
    String? etag,
  }) async {
    if (!AppCacheStore.instance.isInitialized) {
      return;
    }
    await AppCacheStore.instance.write(
      scope: CacheScope.catalog,
      key: AppCacheStore.keyBusinesses,
      locale: _activeLocale,
      data: list.map(businessToCacheRow).toList(),
      etag: etag ?? _etagFor(AppCacheStore.keyBusinesses),
    );
  }

  @override
  Future<void> _persistOrdersToCache({String? etag}) async {
    if (!AppCacheStore.instance.isInitialized ||
        !AppController.instance.isLoggedIn) {
      return;
    }
    await AppCacheStore.instance.write(
      scope: CacheScope.user,
      key: AppCacheStore.keyOrders,
      locale: _activeLocale,
      userId: _activeUserId,
      data: _orders,
      etag: etag ?? _etagFor(AppCacheStore.keyOrders),
    );
  }

  @override
  Future<void> _persistPaymentsToCache({String? etag}) async {
    if (!AppCacheStore.instance.isInitialized ||
        !AppController.instance.isLoggedIn) {
      return;
    }
    await AppCacheStore.instance.write(
      scope: CacheScope.user,
      key: AppCacheStore.keyPayments,
      locale: _activeLocale,
      userId: _activeUserId,
      data: _payments,
      etag: etag ?? _etagFor(AppCacheStore.keyPayments),
    );
  }

  /// Marks shipment address cache validation timestamp after external fetches.
  void markAddressesValidated() {
    _recordValidation(AppCacheStore.keyAddresses);
  }

  /// Injects synthetic catalog data for widget/integration testing.
  void setTestData({
    List<Product>? products,
    List<CategoryItem>? categories,
    List<BrandItem>? brands,
    List<BusinessItem>? businesses,
  }) {
    if (products != null) {
      productsState._setTestItems(products);
    }
    if (categories != null) {
      categoriesState._setTestItems(categories);
    }
    if (brands != null) {
      brandsState._setTestItems(brands);
    }
    if (businesses != null) {
      businessesState._setTestItems(businesses);
    }
    _syncError = null;
    notifyListeners();
  }

  /// Resets in-memory sync state and caches between unit/widget tests.
  @visibleForTesting
  void resetForTesting({
    List<Product>? cachedProducts,
    List<CategoryItem>? cachedCategories,
    List<BusinessItem>? cachedBusinesses,
    List<BrandItem>? cachedBrands,
  }) {
    _syncContextVersion++;
    _activeSyncFuture = null;
    _activeSyncContextVersion = null;
    _isSyncingAll = false;
    _hasAttemptedSync = false;
    _syncError = null;
    _lastSyncTime = null;
    _banners = [];
    _etags.clear();
    _cacheFreshness.clear();
    _lastValidatedAt.clear();
    _orders = [];
    _ordersCurrentPage = 1;
    _ordersLastPage = 1;
    _ordersPerPage = 15;
    _ordersTotal = 0;
    _hasSyncedOrdersFromServer = false;
    _payments = [];
    _paymentsCurrentPage = 1;
    _paymentsLastPage = 1;
    _paymentsPerPage = 15;
    _paymentsTotal = 0;
    productsState._reset();
    categoriesState._reset();
    businessesState._reset();
    brandsState._reset();
    if (cachedProducts != null) {
      productsState._setCachedItems(cachedProducts);
    }
    if (cachedCategories != null) {
      categoriesState._setCachedItems(cachedCategories);
    }
    if (cachedBusinesses != null) {
      businessesState._setCachedItems(cachedBusinesses);
    }
    if (cachedBrands != null) {
      brandsState._setCachedItems(cachedBrands);
    }
    notifyListeners();
  }

  /// Clears catalog tab caches and ETag/freshness state when switching locale.
  void resetCatalogForLocaleSwitch() {
    _syncContextVersion++;
    _activeSyncFuture = null;
    _activeSyncContextVersion = null;
    _isSyncingAll = false;
    _hasAttemptedSync = false;
    _syncError = null;
    _lastSyncTime = null;
    _banners = [];
    _etags.clear();
    _cacheFreshness.clear();
    _lastValidatedAt.clear();
    productsState._reset();
    categoriesState._reset();
    businessesState._reset();
    brandsState._reset();
    notifyListeners();
  }

  /// Clears user-specific session data (orders and payments) on sign-out.
  void clearUserSessionData() {
    _syncContextVersion++;
    _activeSyncFuture = null;
    _activeSyncContextVersion = null;
    _orders = [];
    _ordersCurrentPage = 1;
    _ordersLastPage = 1;
    _ordersTotal = 0;
    _hasSyncedOrdersFromServer = false;
    _payments = [];
    _paymentsCurrentPage = 1;
    _paymentsLastPage = 1;
    _paymentsTotal = 0;
    final userSuffixes = const [
      '::${AppCacheStore.keyOrders}',
      '::${AppCacheStore.keyPayments}',
      '::${AppCacheStore.keyAddresses}',
    ];
    _etags.removeWhere((k, _) => userSuffixes.any(k.endsWith));
    _cacheFreshness.removeWhere((k, _) => userSuffixes.any(k.endsWith));
    _lastValidatedAt.removeWhere((k, _) => userSuffixes.any(k.endsWith));
    notifyListeners();
  }

  /// Clears cache entries and cached photos for [product], notifying listeners.
  Future<void> clearProductCache(Product product) async {
    productsState._items.removeWhere(
      (p) =>
          p.id == product.id ||
          (product.stockId != null && p.stockId == product.stockId),
    );
    productsState._notify();
    _clearValidationFor(AppCacheStore.keyProducts);

    if (AppCacheStore.instance.isInitialized) {
      if (productsState._items.isEmpty) {
        await AppCacheStore.instance.deleteEntry(
          scope: CacheScope.catalog,
          key: AppCacheStore.keyProducts,
          locale: _activeLocale,
        );
      } else {
        await AppCacheStore.instance.write(
          scope: CacheScope.catalog,
          key: AppCacheStore.keyProducts,
          locale: _activeLocale,
          data: productsState._items.map((p) => p.toMap()).toList(),
        );
      }
    }
    for (final img in product.allImages) {
      await AppImageCacheService.instance.evictUrl(img);
    }
    notifyListeners();
  }

  /// Clears all cached products from memory, disk cache, and image disk cache,
  /// then refreshes page 1.
  Future<void> clearProductsCache() async {
    productsState._generation++;
    productsState._items.clear();
    productsState._currentPage = 0;
    productsState._lastPage = 1;
    productsState._hasAttemptedSync = false;
    productsState._notify();
    _clearValidationFor(AppCacheStore.keyProducts);

    if (AppCacheStore.instance.isInitialized) {
      await AppCacheStore.instance.deleteEntry(
        scope: CacheScope.catalog,
        key: AppCacheStore.keyProducts,
        locale: _activeLocale,
      );
    }
    await AppImageCacheService.instance.clearAll();
    notifyListeners();
    await refreshProducts();
  }

  /// Clears all local catalog, user, and image caches and triggers a fresh sync.
  Future<void> clearAllCaches() async {
    _syncContextVersion++;
    _activeSyncFuture = null;
    _activeSyncContextVersion = null;
    _etags.clear();
    _cacheFreshness.clear();
    _lastValidatedAt.clear();
    productsState._reset();
    categoriesState._reset();
    businessesState._reset();
    brandsState._reset();
    _banners = [];
    _orders = [];
    _ordersCurrentPage = 1;
    _ordersLastPage = 1;
    _ordersTotal = 0;
    _hasSyncedOrdersFromServer = false;
    _payments = [];
    _paymentsCurrentPage = 1;
    _paymentsLastPage = 1;
    _paymentsTotal = 0;

    if (AppCacheStore.instance.isInitialized) {
      await AppCacheStore.instance.clearAll();
    }
    await AppImageCacheService.instance.clearAll();
    notifyListeners();
    unawaited(syncFromBackend(force: true));
  }
}
