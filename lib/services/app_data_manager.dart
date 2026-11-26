import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/brand_card.dart';
import 'package:layatanahi_mobile/components/business_card.dart';
import 'package:layatanahi_mobile/components/category_card.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/app_database.dart';
import 'package:layatanahi_mobile/services/app_image_cache_service.dart';
import 'package:layatanahi_mobile/services/app_log_service.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

/// Parsed page payload from a Laravel/REST endpoint.
class _ParsedPage<T> {
  final List<T> items;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final bool isNotModified;

  const _ParsedPage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    this.isNotModified = false,
  });

  const _ParsedPage.notModified()
      : items = const [],
        currentPage = 1,
        lastPage = 1,
        perPage = 0,
        total = 0,
        isNotModified = true;
}

/// Independent, paginated state container for a single Home tab feed.
class PaginatedTabState<T> extends ChangeNotifier {
  final String Function(T item) idSelector;
  final String Function(T item)? signatureSelector;

  PaginatedTabState({
    required this.idSelector,
    this.signatureSelector,
  });

  List<T> _items = [];
  int _currentPage = 0;
  int _lastPage = 1;
  int _perPage = 0;
  int _total = 0;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasAttemptedSync = false;
  String? _error;
  DateTime? _lastSyncTime;
  int _generation = 0;
  Future<bool>? _inFlightRefresh;
  Future<bool>? _inFlightLoadMore;

  List<T> get items => UnmodifiableListView(_items);
  int get currentPage => _currentPage;
  int get lastPage => _lastPage;
  int get perPage => _perPage;
  int get total => _total;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasAttemptedSync => _hasAttemptedSync;
  String? get error => _error;
  DateTime? get lastSyncTime => _lastSyncTime;

  /// True only when page 1+ has been synced and server pagination indicates more pages remain.
  bool get hasMore =>
      _hasAttemptedSync && _currentPage > 0 && _currentPage < _lastPage;

  void _setCachedItems(List<T> items) {
    _items = List<T>.from(items);
    notifyListeners();
  }

  void _setTestItems(List<T> items) {
    _generation++;
    _inFlightRefresh = null;
    _inFlightLoadMore = null;
    _items = List<T>.from(items);
    _currentPage = 1;
    _lastPage = 1;
    _perPage = items.length;
    _total = items.length;
    _isLoading = false;
    _isLoadingMore = false;
    _hasAttemptedSync = true;
    _error = null;
    notifyListeners();
  }

  void _reset() {
    _generation++;
    _inFlightRefresh = null;
    _inFlightLoadMore = null;
    _items = [];
    _currentPage = 0;
    _lastPage = 1;
    _perPage = 0;
    _total = 0;
    _isLoading = false;
    _isLoadingMore = false;
    _hasAttemptedSync = false;
    _error = null;
    _lastSyncTime = null;
    notifyListeners();
  }

  void _notify() => notifyListeners();
}

/// Centralized manager for synchronizing, caching, and serving application data
/// from the local Laravel backend (Docker test environment) to the mobile app.
class AppDataManager extends ChangeNotifier {
  AppDataManager._();
  static final AppDataManager instance = AppDataManager._();

  final PaginatedTabState<Product> productsState = PaginatedTabState<Product>(
    idSelector: (p) => p.id,
    signatureSelector: (p) =>
        '${p.id}|${p.name}|${p.price}|${p.oldPrice ?? ''}|${p.imageUrl ?? ''}|${p.sellerBusiness}',
  );
  final PaginatedTabState<CategoryItem> categoriesState =
      PaginatedTabState<CategoryItem>(
    idSelector: (c) => c.id,
    signatureSelector: (c) => '${c.id}|${c.title}|${c.count}|${c.imageUrl ?? ''}',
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

  List<Map<String, dynamic>> _banners = [];
  List<Map<String, dynamic>> _orders = [];

  bool _isSyncingAll = false;
  bool _hasAttemptedSync = false;
  String? _syncError;
  DateTime? _lastSyncTime;
  Future<bool>? _activeSyncFuture;

  List<Product> get products => productsState.items;
  List<CategoryItem> get categories => categoriesState.items;
  List<BrandItem> get brands => brandsState.items;
  List<BusinessItem> get businesses => businessesState.items;
  List<Map<String, dynamic>> get banners => _banners;
  List<Map<String, dynamic>> get orders => _orders;
  bool get isLoading =>
      _isSyncingAll ||
      productsState.isLoading ||
      categoriesState.isLoading ||
      businessesState.isLoading ||
      brandsState.isLoading;
  bool get hasAttemptedSync =>
      _hasAttemptedSync ||
      productsState.hasAttemptedSync ||
      categoriesState.hasAttemptedSync ||
      businessesState.hasAttemptedSync ||
      brandsState.hasAttemptedSync;
  String? get syncError => _syncError;
  DateTime? get lastSyncTime => _lastSyncTime;

  /// Sets test data for widget and integration testing without network calls.
  void setTestData({
    List<Product>? products,
    List<CategoryItem>? categories,
    List<BrandItem>? brands,
    List<BusinessItem>? businesses,
  }) {
    if (products != null) productsState._setTestItems(products);
    if (categories != null) categoriesState._setTestItems(categories);
    if (brands != null) brandsState._setTestItems(brands);
    if (businesses != null) businessesState._setTestItems(businesses);
    _syncError = null;
    notifyListeners();
  }

  /// Resets in-memory sync state for widget/unit tests.
  @visibleForTesting
  void resetForTesting({
    List<Product>? cachedProducts,
    List<CategoryItem>? cachedCategories,
    List<BusinessItem>? cachedBusinesses,
    List<BrandItem>? cachedBrands,
  }) {
    _activeSyncFuture = null;
    _isSyncingAll = false;
    _hasAttemptedSync = false;
    _syncError = null;
    _lastSyncTime = null;
    _banners = [];
    _orders = [];
    productsState._reset();
    categoriesState._reset();
    businessesState._reset();
    brandsState._reset();
    if (cachedProducts != null) productsState._setCachedItems(cachedProducts);
    if (cachedCategories != null) {
      categoriesState._setCachedItems(cachedCategories);
    }
    if (cachedBusinesses != null) {
      businessesState._setCachedItems(cachedBusinesses);
    }
    if (cachedBrands != null) brandsState._setCachedItems(cachedBrands);
    notifyListeners();
  }

  /// Clears user-specific session data (such as orders) upon sign-out.
  void clearUserSessionData() {
    _orders = [];
    notifyListeners();
  }

  /// Clears cache for a specific product and evicts its cached photos, then updates listeners.
  Future<void> clearProductCache(Product product) async {
    productsState._items.removeWhere(
      (p) =>
          p.id == product.id ||
          (product.stockId != null && p.stockId == product.stockId),
    );
    productsState._notify();
    if (AppDatabase.instance.isOpen) {
      await AppDatabase.instance.clearCachedProduct(product.id);
    }
    for (final img in product.allImages) {
      await AppImageCacheService.instance.evictUrl(img);
    }
    notifyListeners();
  }

  /// Clears all product cache in memory, SQLite, and disk image cache, then re-fetches products page 1.
  Future<void> clearProductsCache() async {
    productsState._generation++;
    productsState._items.clear();
    productsState._currentPage = 0;
    productsState._lastPage = 1;
    productsState._hasAttemptedSync = false;
    productsState._notify();
    if (AppDatabase.instance.isOpen) {
      await AppDatabase.instance.clearCachedProducts();
    }
    await AppImageCacheService.instance.clearAll();
    notifyListeners();
    await refreshProducts();
  }

  /// Loads initial cached data from SQLite immediately so the UI is instantaneous,
  /// then asynchronously initiates synchronization with the backend server.
  Future<void> initAndSync() async {
    await loadFromLocalCache();
    await syncFromBackend();
  }

  /// Loads data from the local SQLite cache for the active user & language partition.
  /// When [onlyIfEmpty] is true, existing non-empty or already-synced tabs are preserved
  /// so background cache hydration never overwrites fresh network data.
  Future<void> loadFromLocalCache({bool onlyIfEmpty = false}) async {
    try {
      if (!onlyIfEmpty ||
          (!productsState.hasAttemptedSync && productsState.items.isEmpty)) {
        final cachedProds = await AppDatabase.instance.getCachedProducts();
        if (cachedProds.isNotEmpty &&
            (!onlyIfEmpty ||
                (!productsState.hasAttemptedSync &&
                    productsState.items.isEmpty))) {
          // Filter out any legacy mock product IDs (p1, p2, etc.)
          productsState._setCachedItems(
            cachedProds
                .map(Product.fromDbMap)
                .where((p) => !p.id.startsWith('p'))
                .toList(),
          );
        }
      }

      if (!onlyIfEmpty ||
          (!categoriesState.hasAttemptedSync &&
              categoriesState.items.isEmpty)) {
        final cachedCats = await AppDatabase.instance.getCachedCategories();
        if (cachedCats.isNotEmpty &&
            (!onlyIfEmpty ||
                (!categoriesState.hasAttemptedSync &&
                    categoriesState.items.isEmpty))) {
          categoriesState._setCachedItems(
            cachedCats.map(CategoryItem.fromDbMap).toList(),
          );
        }
      }

      if (!onlyIfEmpty ||
          (!brandsState.hasAttemptedSync && brandsState.items.isEmpty)) {
        final cachedBrands = await AppDatabase.instance.getCachedBrands();
        if (cachedBrands.isNotEmpty &&
            (!onlyIfEmpty ||
                (!brandsState.hasAttemptedSync &&
                    brandsState.items.isEmpty))) {
          brandsState._setCachedItems(
            cachedBrands.map((b) {
              final rawCountry = (b['country'] ?? '').toString().trim();
              final country =
                  rawCountry.toLowerCase() == 'global' ? '' : rawCountry;
              final flag = (b['country_flag'] ?? '').toString().trim();
              return BrandItem(
                id: b['id']?.toString() ?? '',
                name: b['name']?.toString() ?? '',
                tag: b['category']?.toString() ?? 'Brand',
                country: country,
                countryFlag: flag.isNotEmpty ? flag : '🌐',
                website: '',
                icon: Icons.verified_rounded,
                description: 'Official brand on Layatanahi',
              );
            }).toList(),
          );
        }
      }

      if (!onlyIfEmpty ||
          (!businessesState.hasAttemptedSync &&
              businessesState.items.isEmpty)) {
        final cachedBusinesses =
            await AppDatabase.instance.getCachedBusinesses();
        if (cachedBusinesses.isNotEmpty &&
            (!onlyIfEmpty ||
                (!businessesState.hasAttemptedSync &&
                    businessesState.items.isEmpty))) {
          businessesState._setCachedItems(
            cachedBusinesses.map((b) {
              final id = b['id']?.toString() ?? '';
              final name = b['name']?.toString() ?? 'Business';
              final address =
                  b['address']?.toString() ?? 'Central City, Afghanistan';
              final phone = b['phone']?.toString() ?? '';
              final whatsapp = b['whatsapp']?.toString() ?? phone;

              List<BusinessBranch> parsedBranches = [];
              final rawBranchesJson = b['branches_json']?.toString() ?? '';
              if (rawBranchesJson.isNotEmpty) {
                try {
                  final decoded = jsonDecode(rawBranchesJson);
                  final rawMaps = BusinessItem.extractBranchMaps(decoded);
                  parsedBranches = rawMaps
                      .map(
                        (br) => BusinessBranch.fromMap(
                          br,
                          fallbackBusinessName: name,
                          fallbackAddress: address,
                          fallbackPhone: phone,
                          fallbackWhatsapp: whatsapp,
                          fallbackCity: 'Kabul',
                        ),
                      )
                      .toList();
                } catch (_) {}
              }

              if (parsedBranches.isEmpty) {
                parsedBranches = [
                  BusinessBranch(
                    id: id.isNotEmpty ? 'fallback_$id' : 'fallback_main',
                    name: '$name - Main Branch',
                    address: '$address, Kabul',
                    phone: phone,
                    whatsapp: whatsapp.isNotEmpty ? whatsapp : null,
                    workingHours: 'Sat - Thu: 8:30 AM - 7:00 PM',
                    city: 'Kabul',
                  ),
                ];
              }

              return BusinessItem(
                id: id,
                name: name,
                category: b['category']?.toString() ?? 'Official Merchant',
                address: address,
                city: 'Kabul',
                icon: Icons.storefront_rounded,
                logoUrl: b['avatar_url']?.toString(),
                coverUrl: b['cover_url']?.toString(),
                website: b['website']?.toString() ?? '',
                phone: phone,
                whatsapp: whatsapp,
                description: b['description']?.toString() ?? '',
                isVerified: b['verified'] == 1,
                branches: parsedBranches,
              );
            }).toList(),
          );
        }
      }

      if (!onlyIfEmpty || _orders.isEmpty) {
        final cachedOrders = await AppDatabase.instance.getCachedOrders();
        if (cachedOrders.isNotEmpty && (!onlyIfEmpty || _orders.isEmpty)) {
          _orders = cachedOrders;
        }
      }

      _normalizeProductsBusinessNames();
      notifyListeners();
    } catch (_) {}
  }

  // ---------------------------------------------------------------------------
  // Independent Per-Tab Fetch & Pagination (Products, Categories, Businesses, Brands)
  // ---------------------------------------------------------------------------

  Future<bool> refreshProducts() => _refreshTab<Product>(
        state: productsState,
        fetcher: _fetchProductsPage,
        onSuccessCache: (items) async {
          _normalizeProductsBusinessNames();
          if (AppDatabase.instance.isOpen) {
            await AppDatabase.instance
                .cacheProducts(items.map((p) => p.toMap()).toList());
          }
        },
      );

  Future<bool> loadMoreProducts() => _loadMoreTab<Product>(
        state: productsState,
        fetcher: _fetchProductsPage,
        onSuccessCache: (items) async {
          _normalizeProductsBusinessNames();
          if (AppDatabase.instance.isOpen) {
            await AppDatabase.instance
                .cacheProducts(items.map((p) => p.toMap()).toList());
          }
        },
      );

  Future<bool> refreshCategories() => _refreshTab<CategoryItem>(
        state: categoriesState,
        fetcher: _fetchCategoriesPage,
        onSuccessCache: (items) async {
          if (AppDatabase.instance.isOpen) {
            await AppDatabase.instance
                .cacheCategories(items.map((c) => c.toDbMap()).toList());
            for (final c in items) {
              if (c.imageUrl != null && c.imageUrl!.isNotEmpty) {
                unawaited(
                  AppImageCacheService.instance.getOrFetchImageFile(c.imageUrl!),
                );
              }
            }
          }
        },
      );

  Future<bool> loadMoreCategories() => _loadMoreTab<CategoryItem>(
        state: categoriesState,
        fetcher: _fetchCategoriesPage,
        onSuccessCache: (items) async {
          if (AppDatabase.instance.isOpen) {
            await AppDatabase.instance
                .cacheCategories(items.map((c) => c.toDbMap()).toList());
            for (final c in items) {
              if (c.imageUrl != null && c.imageUrl!.isNotEmpty) {
                unawaited(
                  AppImageCacheService.instance.getOrFetchImageFile(c.imageUrl!),
                );
              }
            }
          }
        },
      );

  Future<bool> refreshBusinesses() => _refreshTab<BusinessItem>(
        state: businessesState,
        fetcher: _fetchBusinessesPage,
        onSuccessCache: (items) async {
          _normalizeProductsBusinessNames();
          if (AppDatabase.instance.isOpen) {
            await _persistBusinessesToCache(items);
          }
        },
      );

  Future<bool> loadMoreBusinesses() => _loadMoreTab<BusinessItem>(
        state: businessesState,
        fetcher: _fetchBusinessesPage,
        onSuccessCache: (items) async {
          _normalizeProductsBusinessNames();
          if (AppDatabase.instance.isOpen) {
            await _persistBusinessesToCache(items);
          }
        },
      );

  Future<bool> refreshBrands() => _refreshTab<BrandItem>(
        state: brandsState,
        fetcher: _fetchBrandsPage,
        onSuccessCache: (items) async {
          if (AppDatabase.instance.isOpen) {
            await AppDatabase.instance.cacheBrands(
              items
                  .map(
                    (b) => {
                      'id': b.id,
                      'name': b.name,
                      'category': b.tag,
                      'country': b.country,
                      'countryFlag': b.countryFlag,
                    },
                  )
                  .toList(),
            );
          }
        },
      );

  Future<bool> loadMoreBrands() => _loadMoreTab<BrandItem>(
        state: brandsState,
        fetcher: _fetchBrandsPage,
        onSuccessCache: (items) async {
          if (AppDatabase.instance.isOpen) {
            await AppDatabase.instance.cacheBrands(
              items
                  .map(
                    (b) => {
                      'id': b.id,
                      'name': b.name,
                      'category': b.tag,
                      'country': b.country,
                      'countryFlag': b.countryFlag,
                    },
                  )
                  .toList(),
            );
          }
        },
      );

  Future<bool> _refreshTab<T>({
    required PaginatedTabState<T> state,
    required Future<_ParsedPage<T>?> Function(int page) fetcher,
    Future<void> Function(List<T> items)? onSuccessCache,
  }) {
    if (state._inFlightRefresh != null) {
      return state._inFlightRefresh!;
    }

    final generation = ++state._generation;
    state._inFlightLoadMore = null;
    state._isLoading = true;
    state._isLoadingMore = false;
    state._error = null;
    state._notify();
    notifyListeners();

    final future = () async {
      bool success = false;
      try {
        final parsed = await fetcher(1);
        if (generation != state._generation) return false;

        if (parsed != null) {
          success = true;
          state._error = null;
          state._lastSyncTime = DateTime.now();
          _lastSyncTime = state._lastSyncTime;
          _syncError = null;

          if (!parsed.isNotModified) {
            final deduped = _dedupeList(parsed.items, state.idSelector);
            final isUnchanged = state._items.isNotEmpty &&
                _areItemsEquivalent(state._items, deduped, state);

            state._currentPage = parsed.currentPage;
            state._lastPage = math.max(parsed.currentPage, parsed.lastPage);
            state._perPage = parsed.perPage;
            state._total = parsed.total;

            if (!isUnchanged) {
              state._items = deduped;
              if (onSuccessCache != null) {
                try {
                  await onSuccessCache(state._items);
                } catch (_) {}
              }
            }
          }
        } else {
          const msg =
              'Could not connect to server. Check your network connection or DNS settings.';
          state._error = msg;
          if (identical(state, productsState) || !_hasAttemptedSync) {
            _syncError = msg;
          }
        }
      } catch (e) {
        if (generation != state._generation) return false;
        final msg = e.toString();
        state._error = msg;
        if (identical(state, productsState) || !_hasAttemptedSync) {
          _syncError = msg;
        }
      } finally {
        if (generation == state._generation) {
          state._isLoading = false;
          state._hasAttemptedSync = true;
          state._inFlightRefresh = null;
          state._notify();
          notifyListeners();
        }
      }
      return success;
    }();

    state._inFlightRefresh = future;
    return future;
  }

  Future<bool> _loadMoreTab<T>({
    required PaginatedTabState<T> state,
    required Future<_ParsedPage<T>?> Function(int page) fetcher,
    Future<void> Function(List<T> items)? onSuccessCache,
  }) {
    // Strictly stop when already on or past lastPage, or currently refreshing
    if (!state.hasMore || state._isLoading) {
      return Future.value(false);
    }
    if (state._inFlightLoadMore != null) {
      return state._inFlightLoadMore!;
    }

    final nextPage = state._currentPage + 1;
    if (nextPage > state._lastPage) {
      return Future.value(false);
    }

    final generation = state._generation;
    state._isLoadingMore = true;
    state._notify();

    final future = () async {
      bool success = false;
      try {
        final parsed = await fetcher(nextPage);
        if (generation != state._generation) return false;

        if (parsed != null) {
          success = true;
          if (parsed.items.isEmpty) {
            // Server returned no items on this page — clamp to lastPage so no further requests fire.
            state._currentPage = state._lastPage;
          } else {
            final existingIds = <String>{};
            for (final item in state._items) {
              final id = state.idSelector(item).trim();
              if (id.isNotEmpty) existingIds.add(id);
            }
            for (final item in parsed.items) {
              final id = state.idSelector(item).trim();
              if (id.isEmpty || existingIds.add(id)) {
                state._items.add(item);
              }
            }
            state._currentPage = parsed.currentPage;
            state._lastPage = math.max(parsed.currentPage, parsed.lastPage);
            state._perPage = parsed.perPage;
            state._total = parsed.total;
            state._lastSyncTime = DateTime.now();
            _lastSyncTime = state._lastSyncTime;
            if (onSuccessCache != null) {
              try {
                await onSuccessCache(state._items);
              } catch (_) {}
            }
          }
        }
      } catch (e) {
        debugPrint('Load more page $nextPage failed: $e');
      } finally {
        if (generation == state._generation) {
          state._isLoadingMore = false;
          state._inFlightLoadMore = null;
          state._notify();
          notifyListeners();
        }
      }
      return success;
    }();

    state._inFlightLoadMore = future;
    return future;
  }

  List<T> _dedupeList<T>(List<T> items, String Function(T) idSelector) {
    final seen = <String>{};
    final result = <T>[];
    for (final item in items) {
      final id = idSelector(item).trim();
      if (id.isEmpty || seen.add(id)) {
        result.add(item);
      }
    }
    return result;
  }

  bool _areItemsEquivalent<T>(
    List<T> existing,
    List<T> incoming,
    PaginatedTabState<T> state,
  ) {
    if (existing.length != incoming.length) return false;
    final sig = state.signatureSelector ?? state.idSelector;
    for (int i = 0; i < existing.length; i++) {
      if (sig(existing[i]) != sig(incoming[i])) return false;
    }
    return true;
  }

  Future<_ParsedPage<Product>?> _fetchProductsPage(int page) async {
    final res = await ApiService.instance.get(
      '/v1/customer/products',
      query: {'page': page},
    );
    if (res.statusCode == 304) return const _ParsedPage.notModified();
    if (!res.isSuccess || res.data == null) return null;
    return _parsePaginatedPayload<Product>(
      res.data,
      requestedPage: page,
      alternateListKey: 'products',
      itemParser: Product.fromServerJson,
    );
  }

  Future<_ParsedPage<CategoryItem>?> _fetchCategoriesPage(int page) async {
    final res = await ApiService.instance.get(
      '/v1/customer/categories',
      query: {'page': page},
    );
    if (res.statusCode == 304) return const _ParsedPage.notModified();
    if (res.isSuccess && res.data != null) {
      return _parsePaginatedPayload<CategoryItem>(
        res.data,
        requestedPage: page,
        alternateListKey: 'categories',
        itemParser: CategoryItem.fromServerJson,
      );
    }

    // Fallback to /v1/customer/home categories only on page 1 if /v1/customer/categories is unavailable
    if (page == 1 && (res.statusCode == 404 || res.statusCode == 405)) {
      final homeRes = await ApiService.instance.get('/v1/customer/home');
      if (homeRes.statusCode == 304) return const _ParsedPage.notModified();
      if (homeRes.isSuccess && homeRes.data is Map) {
        final data = homeRes.data['data'] as Map<String, dynamic>? ?? {};
        if (data['banners'] is List) {
          _banners = (data['banners'] as List)
              .whereType<Map<String, dynamic>>()
              .toList();
        }
        if (data['categories'] is List) {
          final cats = (data['categories'] as List)
              .whereType<Map>()
              .map((m) => CategoryItem.fromServerJson(Map<String, dynamic>.from(m)))
              .toList();
          return _ParsedPage<CategoryItem>(
            items: cats,
            currentPage: 1,
            lastPage: 1,
            perPage: cats.length,
            total: cats.length,
          );
        }
      }
    }

    return null;
  }

  Future<_ParsedPage<BusinessItem>?> _fetchBusinessesPage(int page) async {
    final res = await ApiService.instance.get(
      '/v1/customer/businesses',
      query: {'page': page},
    );
    if (res.statusCode == 304) return const _ParsedPage.notModified();
    if (!res.isSuccess || res.data == null) return null;
    return _parsePaginatedPayload<BusinessItem>(
      res.data,
      requestedPage: page,
      alternateListKey: 'businesses',
      itemParser: BusinessItem.fromServerJson,
    );
  }

  Future<_ParsedPage<BrandItem>?> _fetchBrandsPage(int page) async {
    final res = await ApiService.instance.get(
      '/v1/customer/brands',
      query: {'page': page},
    );
    if (res.statusCode == 304) return const _ParsedPage.notModified();
    if (!res.isSuccess || res.data == null) return null;
    return _parsePaginatedPayload<BrandItem>(
      res.data,
      requestedPage: page,
      alternateListKey: 'brands',
      itemParser: BrandItem.fromServerJson,
    );
  }

  _ParsedPage<T>? _parsePaginatedPayload<T>(
    dynamic body, {
    required int requestedPage,
    required T Function(Map<String, dynamic>) itemParser,
    String? alternateListKey,
  }) {
    if (body is List) {
      final items = body
          .whereType<Map>()
          .map((m) => itemParser(Map<String, dynamic>.from(m)))
          .toList();
      return _ParsedPage<T>(
        items: items,
        currentPage: requestedPage,
        lastPage: requestedPage,
        perPage: items.length,
        total: items.length,
      );
    }

    if (body is! Map) return null;
    final root = Map<String, dynamic>.from(body);
    dynamic dataNode = root['data'];
    if (dataNode is Map &&
        dataNode['data'] is Map &&
        (dataNode['data']['data'] is List || dataNode['data']['items'] is List)) {
      dataNode = dataNode['data'];
    }

    List<dynamic>? rawList;
    Map<String, dynamic>? container;
    Map<String, dynamic> meta = const {};

    final rootMeta = root['meta'] is Map
        ? Map<String, dynamic>.from(root['meta'] as Map)
        : (root['pagination'] is Map
            ? Map<String, dynamic>.from(root['pagination'] as Map)
            : null);

    if (dataNode is Map) {
      container = Map<String, dynamic>.from(dataNode);
      final candidate = container['data'] ??
          container['items'] ??
          container['results'] ??
          (alternateListKey != null ? container[alternateListKey] : null);
      if (candidate is List) {
        rawList = candidate;
      }
      meta = container['meta'] is Map
          ? Map<String, dynamic>.from(container['meta'] as Map)
          : (container['pagination'] is Map
              ? Map<String, dynamic>.from(container['pagination'] as Map)
              : (rootMeta ?? container));
    } else if (dataNode is List) {
      rawList = dataNode;
      meta = rootMeta ?? root;
    } else {
      final candidate = root['items'] ??
          root['results'] ??
          (alternateListKey != null ? root[alternateListKey] : null);
      if (candidate is List) {
        rawList = candidate;
      }
      meta = rootMeta ?? root;
    }

    if (rawList == null) return null;

    final items = rawList
        .whereType<Map>()
        .map((m) => itemParser(Map<String, dynamic>.from(m)))
        .toList();

    final links = container?['links'] is Map
        ? container!['links'] as Map
        : (root['links'] is Map ? root['links'] as Map : null);

    final currentPage = _asInt(
          meta['current_page'] ?? meta['currentPage'] ?? meta['page'],
        ) ??
        requestedPage;
    final perPage = _asInt(
          meta['per_page'] ?? meta['perPage'] ?? meta['limit'],
        ) ??
        items.length;
    final total = _asInt(
          meta['total'] ?? meta['total_items'] ?? meta['count'],
        ) ??
        items.length;

    final explicitLastPage = _asInt(
      meta['last_page'] ??
          meta['lastPage'] ??
          meta['total_pages'] ??
          meta['totalPages'],
    );
    final nextUrl = meta['next_page_url'] ??
        container?['next_page_url'] ??
        root['next_page_url'] ??
        links?['next'];
    final hasNextUrl = nextUrl != null &&
        nextUrl.toString().trim().isNotEmpty &&
        nextUrl.toString().trim() != 'null';
    final hasMoreFlag =
        meta['has_more'] == true || meta['has_more_pages'] == true;

    int lastPage;
    if (explicitLastPage != null && explicitLastPage >= 1) {
      lastPage = explicitLastPage;
    } else if (_asInt(meta['total'] ?? meta['total_items']) != null &&
        perPage > 0) {
      lastPage = math.max(currentPage, (total / perPage).ceil());
    } else if (hasMoreFlag || hasNextUrl) {
      lastPage = currentPage + 1;
    } else {
      lastPage = currentPage;
    }

    return _ParsedPage<T>(
      items: items,
      currentPage: currentPage,
      lastPage: lastPage,
      perPage: perPage,
      total: total,
    );
  }

  int? _asInt(dynamic value) {
    if (value is num) return value.toInt();
    if (value == null) return null;
    return int.tryParse(value.toString());
  }

  /// Synchronizes all tabs and authenticated user data from the Laravel backend once.
  /// Concurrent calls coalesce onto the active future so no duplicate requests fire.
  Future<bool> syncFromBackend() {
    if (_activeSyncFuture != null) {
      return _activeSyncFuture!;
    }

    final future = _performFullSync().whenComplete(() {
      _activeSyncFuture = null;
    });
    _activeSyncFuture = future;
    return future;
  }

  Future<bool> _performFullSync() async {
    _isSyncingAll = true;
    _syncError = null;
    notifyListeners();

    bool hasAnySuccess = false;

    try {
      // Stage 1: Fetch ONLY Home -> Products first so the initial screen gets
      // full network and UI priority.
      final productsOk = await refreshProducts();
      if (productsOk) {
        hasAnySuccess = true;
        _syncError = null;
        _lastSyncTime = DateTime.now();
      }
      _isSyncingAll = false;
      _hasAttemptedSync = true;
      notifyListeners();

      // Stage 2: Only after the Products page has finished loading, progressively
      // fetch the remaining Home tabs and secondary authenticated data in the
      // background (skipping any tab the user already opened on demand).
      if (productsOk) {
        if (!categoriesState.hasAttemptedSync && !categoriesState.isLoading) {
          if (await refreshCategories()) {
            hasAnySuccess = true;
          }
        }
        if (!businessesState.hasAttemptedSync && !businessesState.isLoading) {
          if (await refreshBusinesses()) {
            hasAnySuccess = true;
          }
        }
        if (!brandsState.hasAttemptedSync && !brandsState.isLoading) {
          if (await refreshBrands()) {
            hasAnySuccess = true;
          }
        }

        if (AppController.instance.isLoggedIn) {
          if (await _syncUserProfile()) {
            hasAnySuccess = true;
          }
          if (await syncShipmentInfo()) {
            hasAnySuccess = true;
          }
          final orders = await fetchUserOrders();
          if (orders.isNotEmpty) {
            hasAnySuccess = true;
          }
          await fetchUserPayments();
        }
      }

      _lastSyncTime = DateTime.now();
    } catch (e) {
      if (!hasAnySuccess) {
        _syncError = e.toString();
      }
    } finally {
      _isSyncingAll = false;
      _hasAttemptedSync = true;
      if (hasAnySuccess) {
        _syncError = null;
      } else {
        _syncError ??=
            'Could not connect to server. Check your network connection or DNS settings.';
      }
      notifyListeners();
    }

    return hasAnySuccess;
  }

  Future<bool> _syncUserProfile() async {
    if (!AppController.instance.isLoggedIn) return false;
    try {
      final userRes = await ApiService.instance.get('/v1/auth/me');
      if (userRes.isSuccess &&
          userRes.data is Map &&
          AppController.instance.isLoggedIn) {
        final data = userRes.data['data'] is Map
            ? Map<String, dynamic>.from(userRes.data['data'] as Map)
            : Map<String, dynamic>.from(userRes.data as Map);
        final userMap = data['user'] is Map
            ? Map<String, dynamic>.from(data['user'] as Map)
            : <String, dynamic>{};
        final customerMap = data['customer'] is Map
            ? Map<String, dynamic>.from(data['customer'] as Map)
            : <String, dynamic>{};
        if (userMap.isNotEmpty || customerMap.isNotEmpty) {
          final fName =
              (customerMap['first_name'] ?? userMap['first_name'] ?? '')
                  .toString()
                  .trim();
          final lName =
              (customerMap['last_name'] ?? userMap['last_name'] ?? '')
                  .toString()
                  .trim();
          final uName = (customerMap['username'] ?? userMap['username'] ?? '')
              .toString()
              .trim();
          final email =
              (customerMap['email'] ?? userMap['email'] ?? '').toString().trim();
          final phone =
              (customerMap['phone'] ?? userMap['phone'] ?? '').toString().trim();

          final current = AppController.instance.userProfile;
          final nextFirst = fName.isNotEmpty ? fName : current.firstName;
          final nextLast = lName.isNotEmpty ? lName : current.lastName;
          final nextUser = uName.isNotEmpty ? uName : current.username;
          final nextEmail = email.isNotEmpty ? email : current.email;
          final nextPhone = phone.isNotEmpty ? phone : current.phone;

          if (nextFirst != current.firstName ||
              nextLast != current.lastName ||
              nextUser != current.username ||
              nextEmail != current.email ||
              nextPhone != current.phone) {
            AppController.instance.updateUserProfile(
              current.copyWith(
                firstName: nextFirst,
                lastName: nextLast,
                username: nextUser,
                email: nextEmail,
                phone: nextPhone,
              ),
            );
          }
        }
        return true;
      }
    } catch (_) {}
    return false;
  }

  /// Synchronizes all authenticated user data (profile, orders, payments, shipment info).
  Future<void> syncUserData() async {
    if (!AppController.instance.isLoggedIn) return;
    try {
      await Future.wait([
        fetchUserOrders(forceRefresh: true),
        fetchUserPayments(forceRefresh: true),
        syncShipmentInfo(),
      ]);
    } catch (e, stack) {
      AppLogService.instance.logError(
        'syncUserData failed: $e',
        error: e,
        stackTrace: stack,
        tag: 'AppDataManager',
      );
    }
  }

  static String _extractAddress(dynamic val) {
    if (val == null) return '';
    if (val is String && val.trim().isNotEmpty) return val.trim();
    if (val is Map) {
      final street = val['address_one'] ?? val['street_address'] ?? val['address'] ?? '';
      final district = val['district'] ?? '';
      final city = val['city'] ?? (val['customer_city'] is Map ? val['customer_city']['name'] : null) ?? val['province'] ?? '';
      final parts = [street, district, city]
          .where((s) => s != null && s.toString().trim().isNotEmpty)
          .map((s) => s.toString().trim())
          .toList();
      if (parts.isNotEmpty) return parts.join(', ');
    }
    return '';
  }

  /// Synchronizes customer shipment addresses from `/v1/customer/shipment-info`.
  Future<bool> syncShipmentInfo() async {
    if (!AppController.instance.isLoggedIn) return false;
    try {
      final shipRes = await ApiService.instance.get(
        '/v1/customer/shipment-info',
      );

      if (shipRes.isSuccess && shipRes.data != null && AppController.instance.isLoggedIn) {
        List? rawList;
        if (shipRes.data is List) {
          rawList = shipRes.data as List;
        } else if (shipRes.data is Map) {
          final d = shipRes.data['data'];
          if (d is List) {
            rawList = d;
          } else if (d is Map && d['data'] is List) {
            rawList = d['data'] as List;
          } else if (shipRes.data['shipment_info'] is List) {
            rawList = shipRes.data['shipment_info'] as List;
          } else if (shipRes.data['addresses'] is List) {
            rawList = shipRes.data['addresses'] as List;
          }
        }

        if (rawList != null) {
          final addresses = rawList
              .whereType<Map>()
              .map(
                (item) => ShipmentAddress.fromApi(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList();
          AppController.instance.replaceShipmentAddresses(addresses);
          return true;
        }
      }
    } catch (e, stack) {
      AppLogService.instance.logError(
        'syncShipmentInfo failed: $e',
        error: e,
        stackTrace: stack,
        tag: 'AppDataManager',
      );
    }
    return false;
  }

  /// Fetches orders from `/v1/customer/orders`.
  /// Handles both direct lists, wrapped JSON, and paginated Laravel collections.
  Future<List<Map<String, dynamic>>> fetchUserOrders({bool forceRefresh = false}) async {
    if (!AppController.instance.isLoggedIn) {
      return _orders;
    }

    try {
      final orderRes = await ApiService.instance.get('/v1/customer/orders');

      if (orderRes.isSuccess && orderRes.data != null && AppController.instance.isLoggedIn) {
        List? rawList;
        if (orderRes.data is List) {
          rawList = orderRes.data as List;
        } else if (orderRes.data is Map) {
          final d = orderRes.data['data'];
          if (d is List) {
            rawList = d;
          } else if (d is Map && d['data'] is List) {
            rawList = d['data'] as List;
          } else if (orderRes.data['orders'] is List) {
            rawList = orderRes.data['orders'] as List;
          }
        }

        if (rawList != null) {
          final orderMaps = <Map<String, dynamic>>[];
          for (final item in rawList) {
            if (item is Map) {
              final m = Map<String, dynamic>.from(item);
              final inv = m['invoice'] is Map ? Map<String, dynamic>.from(m['invoice'] as Map) : <String, dynamic>{};

              final payMethod = inv['payments'] is List && (inv['payments'] as List).isNotEmpty
                  ? (inv['payments'][0]['payment_method']?['name']?.toString() ?? 'HesabPay')
                  : (m['payment_method']?.toString() ??
                      (inv['notes']?.toString().contains('CHK-') == true ? 'HesabPay' : 'Standard Payment'));

              final double grandTot = double.tryParse(inv['grand_total']?.toString() ?? '') ??
                  double.tryParse(inv['total']?.toString() ?? '') ??
                  double.tryParse(m['total_price']?.toString() ?? '') ??
                  double.tryParse(m['grand_total']?.toString() ?? '') ??
                  double.tryParse(m['total']?.toString() ?? '') ??
                  double.tryParse(m['total_amount']?.toString() ?? '') ??
                  double.tryParse(m['amount']?.toString() ?? '') ??
                  0.0;
              final double paidAmt = double.tryParse(inv['paid_amount']?.toString() ?? '') ??
                  double.tryParse(m['paid_amount']?.toString() ?? '') ??
                  double.tryParse(m['amount_paid']?.toString() ?? '') ??
                  0.0;
              final payStatusStr = (m['payment_status'] ?? inv['payment_status'] ?? m['status'] ?? '').toString().toLowerCase();
              final bool isPaid = (paidAmt >= grandTot && grandTot > 0) ||
                  inv['payment_status_id'] == 2 ||
                  payStatusStr == 'paid' ||
                  payStatusStr == 'completed' ||
                  payStatusStr == 'successful' ||
                  payStatusStr == 'success' ||
                  m['is_paid'] == true ||
                  m['is_paid'] == 1;

              final orderStatus = (m['order_status'] ?? m['status'] ?? m['state'] ?? 'processing').toString();
              final businessName = m['business_name']?.toString() ??
                  m['business']?['name']?.toString() ??
                  inv['issuing_source']?['name']?.toString() ??
                  inv['issuing_source']?['code']?.toString() ??
                  'Layatanahi Merchant';
              final branchName = m['branch_name']?.toString() ?? m['branch']?['name']?.toString() ?? 'Main Branch';
              final orderNum = m['order_number']?.toString() ??
                  m['order_no']?.toString() ??
                  m['tracking_number']?.toString() ??
                  m['code']?.toString() ??
                  '#ORD-${m['id'] ?? 'N/A'}';
              final orderId = m['id']?.toString() ?? '';
              final invoiceId = inv['id']?.toString() ?? m['invoice_id']?.toString();
              final orderDate = m['created_at']?.toString() ?? m['order_date']?.toString() ?? m['date']?.toString() ?? DateTime.now().toIso8601String();
              final paymentUrl = m['payment_url']?.toString() ?? inv['payment_url']?.toString();
              final paymentExpiresAt = m['payment_expires_at']?.toString() ?? inv['payment_expires_at']?.toString();
              final items = inv['purchase_products'] ?? m['items'] ?? m['order_items'] ?? m['products'] ?? [];
              final rawAddr = m['delivery_address'] ??
                  m['shipping_address'] ??
                  m['shipment_info'] ??
                  inv['delivery_address'] ??
                  inv['shipment_info'];
              final deliveryAddress = _extractAddress(rawAddr);

              orderMaps.add({
                'id': orderId,
                'order_number': orderNum,
                'business_name': businessName,
                'branch_name': branchName,
                'business_avatar_url': m['business_avatar_url']?.toString() ?? m['business']?['logo']?.toString() ?? m['business']?['avatar']?.toString(),
                'order_status': orderStatus,
                'payment_status': isPaid ? 'paid' : 'unpaid',
                'payment_method': payMethod,
                'invoice_id': invoiceId,
                'total_price': grandTot.toString(),
                'order_date': orderDate,
                'payment_url': paymentUrl,
                'payment_expires_at': paymentExpiresAt,
                'items': items,
                'delivery_address': deliveryAddress.isNotEmpty ? deliveryAddress : 'Kabul, Afghanistan',
              });
            }
          }

          _orders = orderMaps;
          if (AppDatabase.instance.isOpen) {
            await AppDatabase.instance.cacheOrders(orderMaps);
          }
          notifyListeners();
        }
      }
    } catch (e, stack) {
      AppLogService.instance.logError(
        'Fetch customer orders failed: $e',
        error: e,
        stackTrace: stack,
        tag: 'AppDataManager',
      );
    }
    return _orders;
  }

  /// Fetches customer payment history from server endpoints and syncs payment statuses.
  Future<List<Map<String, dynamic>>> fetchUserPayments({bool forceRefresh = false}) async {
    if (!AppController.instance.isLoggedIn) {
      return [];
    }

    try {
      final payRes = await ApiService.instance.get('/v1/customer/payments');

      if (payRes.isSuccess && payRes.data != null) {
        List? rawList;
        if (payRes.data is List) {
          rawList = payRes.data as List;
        } else if (payRes.data is Map) {
          final d = payRes.data['data'];
          if (d is List) {
            rawList = d;
          } else if (d is Map && d['data'] is List) {
            rawList = d['data'] as List;
          } else if (payRes.data['payments'] is List) {
            rawList = payRes.data['payments'] as List;
          }
        }

        if (rawList != null && rawList.isNotEmpty) {
          for (final item in rawList) {
            if (item is Map) {
              final p = Map<String, dynamic>.from(item);
              final ordId = p['order_id'] ?? p['orderNumber'] ?? p['id'];
              if (ordId != null) {
                final isPaid = p['status']?.toString().toLowerCase() == 'completed' ||
                    p['status']?.toString().toLowerCase() == 'paid';
                await updateOrderPaymentStatus(
                  orderId: ordId,
                  isPaid: isPaid,
                  statusText: isPaid ? 'paid' : 'unpaid',
                );
              }
            }
          }
        }
      }

      // Also ensure latest orders and invoice payments are fetched
      await fetchUserOrders(forceRefresh: forceRefresh);
    } catch (e, stack) {
      AppLogService.instance.logError(
        'Fetch customer payments failed: $e',
        error: e,
        stackTrace: stack,
        tag: 'AppDataManager',
      );
    }
    return _orders;
  }

  /// Inserts or updates an order in memory and local SQLite database.
  Future<void> saveOrUpdateOrder(Map<String, dynamic> orderMap) async {
    final existingIdx = _orders.indexWhere((o) =>
        o['id']?.toString() == orderMap['id']?.toString() ||
        o['order_number']?.toString() == orderMap['order_number']?.toString());
    if (existingIdx >= 0) {
      _orders[existingIdx] = {..._orders[existingIdx], ...orderMap};
    } else {
      _orders.insert(0, orderMap);
    }
    await AppDatabase.instance.saveOrUpdateOrder(orderMap);
    notifyListeners();
  }

  /// Updates the payment status of an order across memory and SQLite.
  Future<void> updateOrderPaymentStatus({
    required dynamic orderId,
    required bool isPaid,
    String? statusText,
  }) async {
    final status = statusText ?? (isPaid ? 'paid' : 'unpaid');
    final idStr = orderId.toString();
    for (int i = 0; i < _orders.length; i++) {
      if (_orders[i]['id']?.toString() == idStr ||
          _orders[i]['order_number']?.toString() == idStr ||
          _orders[i]['invoice_id']?.toString() == idStr) {
        _orders[i]['payment_status'] = status;
      }
    }
    await AppDatabase.instance.updateOrderPaymentStatus(idStr, status);
    notifyListeners();
  }

  Future<void> _persistBusinessesToCache(List<BusinessItem> list) async {
    await AppDatabase.instance.cacheBusinesses(
      list
          .map(
            (b) => {
              'id': b.id,
              'name': b.name,
              'category': b.category,
              'rating': 5.0,
              'isVerified': b.isVerified,
              'avatarUrl': b.logoUrl,
              'coverUrl': b.coverUrl,
              'description': b.description,
              'address': b.address,
              'phone': b.phone,
              'whatsapp': b.whatsapp,
              'website': b.website,
              'branches': b.branches.map((br) => br.toMap()).toList(),
            },
          )
          .toList(),
    );
  }

  /// Resolves the best matching [BusinessItem] for a [Product] from cached
  /// businesses (matching by ID, business name, or branch name), or constructs
  /// a fallback [BusinessItem] if none is cached yet.
  BusinessItem resolveBusinessForProduct(Product product) {
    final targetId = product.businessId?.trim() ?? '';
    final rawSeller = product.sellerBusiness.trim();
    final targetName = rawSeller.toLowerCase();
    final cachedBusinesses = businessesState._items;

    if (targetId.isNotEmpty) {
      for (final b in cachedBusinesses) {
        if (b.id == targetId) return b;
      }
    }

    if (targetName.isNotEmpty) {
      for (final b in cachedBusinesses) {
        if (b.name.toLowerCase().trim() == targetName) return b;
      }
      for (final b in cachedBusinesses) {
        for (final br in b.branches) {
          if (br.name.toLowerCase().trim() == targetName) return b;
        }
      }
      for (final b in cachedBusinesses) {
        final bLower = b.name.toLowerCase().trim();
        if (bLower.isNotEmpty &&
            (targetName.contains(bLower) || bLower.contains(targetName))) {
          return b;
        }
      }
    }

    final cleanName = rawSeller.isNotEmpty
        ? rawSeller.split(' - ').first.trim()
        : 'Layatanahi Store';

    return BusinessItem(
      id: targetId,
      name: cleanName.isNotEmpty ? cleanName : 'Layatanahi Store',
      category: 'Official Merchant',
      address: 'Kabul, Afghanistan',
      city: 'Kabul',
      icon: Icons.storefront_rounded,
      logoUrl: product.sellerAvatarUrl,
      coverUrl: product.sellerAvatarUrl,
      website: '',
      phone: '',
      whatsapp: '',
      description: '',
      isVerified: true,
      branches: const [],
    );
  }

  /// Normalizes any product's [Product.sellerBusiness] that still holds a
  /// branch name (e.g. from older cache entries) to its parent business name.
  void _normalizeProductsBusinessNames() {
    final cachedBusinesses = businessesState._items;
    final cachedProducts = productsState._items;
    if (cachedBusinesses.isEmpty || cachedProducts.isEmpty) return;
    bool changed = false;
    final updated = cachedProducts.map((p) {
      final sLower = p.sellerBusiness.toLowerCase().trim();
      if (sLower.isEmpty) return p;
      // If it already matches a business name directly, keep it
      if (cachedBusinesses.any((b) => b.name.toLowerCase().trim() == sLower)) {
        return p;
      }
      // Check if it matches a branch name or contains the business name with a branch suffix
      for (final b in cachedBusinesses) {
        final bLower = b.name.toLowerCase().trim();
        final matchesBranch = b.branches.any(
          (br) => br.name.toLowerCase().trim() == sLower,
        );
        if (matchesBranch || (bLower.isNotEmpty && sLower.startsWith(bLower))) {
          changed = true;
          return p.copyWith(
            sellerBusiness: b.name,
            businessId: p.businessId ?? (b.id.isNotEmpty ? b.id : null),
            sellerAvatarUrl: p.sellerAvatarUrl ?? b.logoUrl,
          );
        }
      }
      return p;
    }).toList();
    if (changed) {
      productsState._items = updated;
    }
  }

  /// Fetches full business details and branches from `/v1/customer/businesses/{id}`
  /// (with fallback to `/v1/customer/businesses/{id}/branches`), updates the
  /// in-memory and SQLite cache, and returns the hydrated [BusinessItem].
  Future<BusinessItem> fetchBusinessDetail(BusinessItem initial) async {
    BusinessItem current = initial;
    final cachedBusinesses = businessesState._items;
    final existingIdx = cachedBusinesses.indexWhere(
      (b) =>
          (initial.id.isNotEmpty && b.id == initial.id) ||
          b.name.toLowerCase().trim() == initial.name.toLowerCase().trim(),
    );
    if (existingIdx >= 0 &&
        current.branches.isEmpty &&
        cachedBusinesses[existingIdx].branches.isNotEmpty) {
      current = cachedBusinesses[existingIdx];
    }

    if (current.id.isEmpty) {
      return current;
    }

    try {
      Map<String, dynamic>? detailMap;
      List<Map<String, dynamic>> rawBranchMaps = const [];

      final detailRes = await ApiService.instance.get(
        '/v1/customer/businesses/${current.id}',
      );
      if (detailRes.isSuccess && detailRes.data is Map) {
        final payload = detailRes.data as Map;
        if (payload['data'] is Map) {
          detailMap = Map<String, dynamic>.from(payload['data'] as Map);
        } else {
          detailMap = Map<String, dynamic>.from(payload);
        }
        rawBranchMaps = BusinessItem.extractBranchMaps(detailMap);
        if (rawBranchMaps.isEmpty) {
          rawBranchMaps = BusinessItem.extractBranchMaps(payload);
        }
      }

      // If the detail endpoint didn't include branches, check `/v1/customer/businesses/{id}/branches`
      if (rawBranchMaps.isEmpty) {
        final branchesRes = await ApiService.instance.get(
          '/v1/customer/businesses/${current.id}/branches',
        );
        if (branchesRes.isSuccess && branchesRes.data != null) {
          rawBranchMaps = BusinessItem.extractBranchMaps(branchesRes.data);
        }
      }

      bool didUpdateFromServer = false;
      if (detailMap != null) {
        didUpdateFromServer = true;
        if (rawBranchMaps.isNotEmpty) {
          detailMap['branches'] = rawBranchMaps;
        }
        final parsed = BusinessItem.fromServerJson(detailMap);
        // Preserve existing non-fallback branches if the server returned none
        final hasExistingRealBranches = current.branches.any(
          (br) => !br.id.startsWith('fallback_'),
        );
        final parsedHasRealBranches = parsed.branches.any(
          (br) => !br.id.startsWith('fallback_'),
        );
        current = parsed.copyWith(
          icon: current.icon,
          branches: (!parsedHasRealBranches && hasExistingRealBranches)
              ? current.branches
              : parsed.branches,
        );
      } else if (rawBranchMaps.isNotEmpty) {
        didUpdateFromServer = true;
        final parsedBranches = rawBranchMaps
            .map(
              (br) => BusinessBranch.fromMap(
                br,
                fallbackBusinessName: current.name,
                fallbackAddress: current.address,
                fallbackPhone: current.phone,
                fallbackWhatsapp: current.whatsapp,
                fallbackCity: current.city,
              ),
            )
            .toList();
        current = current.copyWith(branches: parsedBranches);
      }

      if (didUpdateFromServer && existingIdx >= 0) {
        final updatedList = List<BusinessItem>.from(businessesState._items);
        updatedList[existingIdx] = current;
        businessesState._items = updatedList;
        businessesState._notify();
        if (AppDatabase.instance.isOpen) {
          try {
            await _persistBusinessesToCache(businessesState._items);
          } catch (_) {}
        }
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Fetch business detail failed: $e');
    }

    return current;
  }
}
