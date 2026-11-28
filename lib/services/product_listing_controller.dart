import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:layatanahi_mobile/models/product.dart';
import 'package:layatanahi_mobile/models/product_query_params.dart';
import 'package:layatanahi_mobile/models/variant_search.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/services/customer_catalog_repository.dart';

/// Callback used in non-numeric/sample-data mode to select products matching
/// the current screen scope (category, business, or branch).
typedef LocalProductScopeFilter = List<Product> Function(List<Product> all);

/// Shared stateful controller driving paginated catalog product listings for
/// View Category, View Business, and View Business Branch pages.
class ProductListingController extends ChangeNotifier {
  final CustomerCatalogRepository _repository;
  LocalProductScopeFilter? _scopeFilter;
  bool _localFallbackMode;

  ProductQueryParams _query;
  List<Product> _products = [];
  List<VariantSearchResult> _variants = [];
  bool _isVariantSearchMode = false;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasAttemptedLoad = false;
  int _currentPage = 1;
  int _lastPage = 1;
  int _total = 0;
  String? _errorMessage;
  int _generation = 0;

  /// Creates a [ProductListingController].
  ///
  /// When [useLocalFallback] is `true` (e.g., synthetic non-numeric IDs in
  /// tests or sample fixtures), filtering runs synchronously against
  /// [AppDataManager.products] via [localScopeFilter] without issuing
  /// network requests.
  ProductListingController({
    required ProductQueryParams initialQuery,
    bool useLocalFallback = false,
    LocalProductScopeFilter? localScopeFilter,
    CustomerCatalogRepository? repository,
  }) : _query = initialQuery,
       _localFallbackMode = useLocalFallback,
       _scopeFilter = localScopeFilter,
       _repository = repository ?? CustomerCatalogRepository.instance;

  /// Current typed query parameters.
  ProductQueryParams get query => _query;

  /// Loaded stock items when [isVariantSearchMode] is `false`.
  List<Product> get products => _products;

  /// Loaded variant items when [isVariantSearchMode] is `true`.
  List<VariantSearchResult> get variants => _variants;

  /// Whether the latest response returned `search_mode == 'scout_variants'`.
  bool get isVariantSearchMode => _isVariantSearchMode;

  /// Whether page 1 is currently loading.
  bool get isLoading => _isLoading;

  /// Whether an incremental pagination request (`page > 1`) is in flight.
  bool get isLoadingMore => _isLoadingMore;

  /// Whether at least one load has completed or started.
  bool get hasAttemptedLoad => _hasAttemptedLoad;

  /// Whether additional pages can be loaded via [loadMore].
  bool get hasMore => !_localFallbackMode && _currentPage < _lastPage;

  /// Total items reported by the server (or local matched count).
  int get total => _total;

  /// Total items currently rendered in the active mode.
  int get itemCount =>
      _isVariantSearchMode ? _variants.length : _products.length;

  /// Whether any items are currently loaded.
  bool get isEmpty => itemCount == 0;

  /// Error message from the most recent failed page-1 request, if any.
  String? get errorMessage => _errorMessage;

  /// Whether this controller is operating on in-memory test/sample data.
  bool get isUsingLocalFallback => _localFallbackMode;

  /// Loads page 1 for the current [query].
  Future<void> loadInitial({bool clearExisting = true}) =>
      _fetchPage1(clearExisting: clearExisting);

  /// Refreshes page 1 (for pull-to-refresh or Retry button).
  Future<void> refresh() => _fetchPage1(clearExisting: false);

  /// Updates the primary listing scope (for example, switching from
  /// `business_id` to `business_branch_id`), resets `page = 1`, clears the list
  /// immediately, and fetches fresh items.
  Future<void> setScope({
    int? categoryId,
    bool clearCategoryId = false,
    int? businessId,
    bool clearBusinessId = false,
    int? businessBranchId,
    bool clearBusinessBranchId = false,
    bool? useLocalFallback,
    LocalProductScopeFilter? localScopeFilter,
  }) {
    if (useLocalFallback != null) {
      _localFallbackMode = useLocalFallback;
    }
    if (localScopeFilter != null) {
      _scopeFilter = localScopeFilter;
    }
    _query = _query.copyWith(
      page: 1,
      categoryId: categoryId,
      clearCategoryId: clearCategoryId,
      businessId: businessId,
      clearBusinessId: clearBusinessId,
      businessBranchId: businessBranchId,
      clearBusinessBranchId: clearBusinessBranchId,
    );
    return _fetchPage1(clearExisting: true);
  }

  /// Updates the search text, resets `page = 1`, and fetches results.
  Future<void> setSearch(String value) {
    final trimmed = value.trim();
    final currentSearch = _query.search?.trim() ?? '';
    if (trimmed == currentSearch && _hasAttemptedLoad) {
      return Future.value();
    }
    _query = _query.copyWith(
      page: 1,
      search: trimmed,
      clearSearch: trimmed.isEmpty,
    );
    return _fetchPage1(clearExisting: true);
  }

  /// Updates sort and filter parameters, resets `page = 1`, and reloads.
  Future<void> applyFilters({
    int? categoryId,
    bool clearCategoryId = false,
    int? brandId,
    bool clearBrandId = false,
    double? minPrice,
    bool clearMinPrice = false,
    double? maxPrice,
    bool clearMaxPrice = false,
    ProductSortOption? sort,
    bool? available,
    bool clearAvailable = false,
  }) {
    _query = _query.copyWith(
      page: 1,
      categoryId: categoryId,
      clearCategoryId: clearCategoryId,
      brandId: brandId,
      clearBrandId: clearBrandId,
      minPrice: minPrice,
      clearMinPrice: clearMinPrice,
      maxPrice: maxPrice,
      clearMaxPrice: clearMaxPrice,
      sort: sort,
      available: available,
      clearAvailable: clearAvailable,
    );
    return _fetchPage1(clearExisting: true);
  }

  /// Resets sort, brand, price, availability, and (optionally) category filters.
  Future<void> clearFilters({bool preserveCategory = true}) {
    return applyFilters(
      clearCategoryId: !preserveCategory,
      clearBrandId: true,
      clearMinPrice: true,
      clearMaxPrice: true,
      sort: ProductSortOption.latest,
      clearAvailable: true,
    );
  }

  /// Loads the next page (`currentPage + 1`) when [hasMore] is `true` and no
  /// request is currently running.
  Future<void> loadMore() async {
    if (_localFallbackMode || !hasMore || _isLoading || _isLoadingMore) {
      return;
    }

    final generation = _generation;
    final nextPage = _currentPage + 1;
    _isLoadingMore = true;
    notifyListeners();

    try {
      final result = await _repository.fetchProducts(
        _query.copyWith(page: nextPage),
      );
      if (generation != _generation) return;

      if (result.success) {
        if (result.isVariantSearchMode) {
          _appendUniqueVariants(result.variants);
        } else {
          _appendUniqueProducts(result.products);
        }
        _currentPage = result.currentPage;
        _lastPage = math.max(result.currentPage, result.lastPage);
        _total = result.total;
      }
    } catch (e) {
      debugPrint('ProductListingController.loadMore error: $e');
    } finally {
      if (generation == _generation) {
        _isLoadingMore = false;
        notifyListeners();
      }
    }
  }

  Future<void> _fetchPage1({required bool clearExisting}) async {
    final generation = ++_generation;
    _query = _query.copyWith(page: 1);
    _errorMessage = null;
    _hasAttemptedLoad = true;

    if (_localFallbackMode) {
      _applyLocalFallback();
      return;
    }

    if (clearExisting) {
      _products = [];
      _variants = [];
      _isVariantSearchMode = false;
      _currentPage = 1;
      _lastPage = 1;
      _total = 0;
    }

    _isLoading = true;
    _isLoadingMore = false;
    notifyListeners();

    try {
      final result = await _repository.fetchProducts(_query);
      if (generation != _generation) return;

      if (result.success) {
        _isVariantSearchMode = result.isVariantSearchMode;
        if (result.isVariantSearchMode) {
          _variants = List<VariantSearchResult>.from(result.variants);
          _products = [];
        } else {
          _products = List<Product>.from(result.products);
          _variants = [];
        }
        _currentPage = result.currentPage;
        _lastPage = math.max(result.currentPage, result.lastPage);
        _total = result.total;
        _errorMessage = null;
      } else {
        _errorMessage = result.message ?? 'Unable to load products';
      }
    } catch (e) {
      if (generation != _generation) return;
      _errorMessage = 'Connection problem. Please try again.';
    } finally {
      if (generation == _generation) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  void _applyLocalFallback() {
    final all = AppDataManager.instance.products;
    var filtered = _scopeFilter != null
        ? List<Product>.from(_scopeFilter!(all))
        : List<Product>.from(all);

    final searchTerm = _query.search?.trim().toLowerCase() ?? '';
    if (searchTerm.isNotEmpty) {
      filtered = filtered.where((p) {
        return p.name.toLowerCase().contains(searchTerm) ||
            p.brand.toLowerCase().contains(searchTerm) ||
            p.model.toLowerCase().contains(searchTerm) ||
            p.sellerBusiness.toLowerCase().contains(searchTerm);
      }).toList();
    }

    if (_query.minPrice != null) {
      filtered = filtered
          .where((p) => p.numericPrice >= _query.minPrice!)
          .toList();
    }
    if (_query.maxPrice != null && _query.maxPrice! > 0) {
      filtered = filtered
          .where((p) => p.numericPrice <= _query.maxPrice!)
          .toList();
    }
    if (_query.available == true) {
      filtered = filtered
          .where((p) => p.availableQuantity == null || p.availableQuantity! > 0)
          .toList();
    }

    if (_query.sort == ProductSortOption.priceAsc) {
      filtered.sort((a, b) => a.numericPrice.compareTo(b.numericPrice));
    } else if (_query.sort == ProductSortOption.priceDesc) {
      filtered.sort((a, b) => b.numericPrice.compareTo(a.numericPrice));
    }

    _isVariantSearchMode = false;
    _products = filtered;
    _variants = [];
    _currentPage = 1;
    _lastPage = 1;
    _total = filtered.length;
    _isLoading = false;
    _isLoadingMore = false;
    _errorMessage = null;
    notifyListeners();
  }

  void _appendUniqueProducts(List<Product> incoming) {
    final seen = _products.map((p) => p.id).where((id) => id.isNotEmpty).toSet();
    final updated = List<Product>.from(_products);
    for (final item in incoming) {
      if (item.id.isEmpty || seen.add(item.id)) {
        updated.add(item);
      }
    }
    _products = updated;
  }

  void _appendUniqueVariants(List<VariantSearchResult> incoming) {
    final seen = _variants.map((v) => v.id).where((id) => id.isNotEmpty).toSet();
    final updated = List<VariantSearchResult>.from(_variants);
    for (final item in incoming) {
      if (item.id.isEmpty || seen.add(item.id)) {
        updated.add(item);
      }
    }
    _variants = updated;
  }
}
