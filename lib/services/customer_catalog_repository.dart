import 'package:flutter/foundation.dart';
import 'package:layatanahi_mobile/models/product.dart';
import 'package:layatanahi_mobile/models/product_query_params.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/data_manager/tab_page_fetchers.dart';
import 'package:layatanahi_mobile/services/discover/discover_search_parsers.dart';

/// Shared repository for customer catalog browsing, filtering, and search across
/// Category, Business Storefront, and Business Branch pages.
class CustomerCatalogRepository {
  CustomerCatalogRepository._();

  /// Shared singleton instance.
  static final CustomerCatalogRepository instance =
      CustomerCatalogRepository._();

  ApiService _api = ApiService.instance;
  FilterOptionsData? _cachedFilterOptions;
  Future<FilterOptionsData>? _inFlightFilterOptions;

  /// Replaces the underlying [ApiService] instance in unit/widget tests.
  @visibleForTesting
  void setApiForTesting(ApiService api) {
    _api = api;
    _cachedFilterOptions = null;
    _inFlightFilterOptions = null;
  }

  /// Clears cached filter options between tests.
  @visibleForTesting
  void clearFilterOptionsCache() {
    _cachedFilterOptions = null;
    _inFlightFilterOptions = null;
  }

  /// Fetches a page of customer products via `GET /api/v1/customer/products`.
  ///
  /// Automatically inspects `search_mode == 'scout_variants'` so non-empty
  /// searches return [ProductListingPage.variants] while browse requests return
  /// [ProductListingPage.products].
  Future<ProductListingPage> fetchProducts(ProductQueryParams params) async {
    final response = await _api.get(
      '/v1/customer/products',
      query: params.toQueryParameters(),
    );

    if (!response.isSuccess || response.data is! Map) {
      return ProductListingPage(
        success: false,
        currentPage: params.page,
        lastPage: params.page,
        perPage: params.perPage,
        message: response.message ?? 'Unable to load products',
      );
    }

    final root = Map<String, dynamic>.from(response.data as Map);
    final dataMap = root['data'] is Map ? root['data'] as Map : null;
    final searchMode = (root['search_mode'] ?? dataMap?['search_mode'] ?? '')
        .toString()
        .trim();
    final isScoutVariants = searchMode == 'scout_variants';

    if (isScoutVariants) {
      final parsed = parseVariantSearchPage(
        root,
        fallbackPage: params.page,
        fallbackPerPage: params.perPage,
      );
      return ProductListingPage(
        success: true,
        isVariantSearchMode: true,
        variants: parsed.items,
        currentPage: parsed.currentPage,
        lastPage: parsed.lastPage,
        perPage: parsed.perPage,
        total: parsed.total,
      );
    }

    final parsed = parsePaginatedPayload<Product>(
      root,
      requestedPage: params.page,
      alternateListKey: 'products',
      itemParser: Product.fromServerJson,
    );

    if (parsed == null) {
      return ProductListingPage(
        success: false,
        currentPage: params.page,
        lastPage: params.page,
        perPage: params.perPage,
        message: 'Unexpected product listing response format',
      );
    }

    return ProductListingPage(
      success: true,
      isVariantSearchMode: false,
      products: parsed.items,
      currentPage: parsed.currentPage,
      lastPage: parsed.lastPage,
      perPage: parsed.perPage,
      total: parsed.total,
    );
  }

  /// Fetches category and brand filter options via
  /// `GET /api/v1/customer/filter-options` and caches them for the session.
  Future<FilterOptionsData> fetchFilterOptions({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh &&
        _cachedFilterOptions != null &&
        !_cachedFilterOptions!.isEmpty) {
      return _cachedFilterOptions!;
    }
    if (!forceRefresh && _inFlightFilterOptions != null) {
      return _inFlightFilterOptions!;
    }

    final future = () async {
      try {
        final response = await _api.get('/v1/customer/filter-options');
        if (!response.isSuccess || response.data is! Map) {
          return _cachedFilterOptions ?? const FilterOptionsData();
        }
        final root = Map<String, dynamic>.from(response.data as Map);
        final payload = root['data'] is Map
            ? Map<String, dynamic>.from(root['data'] as Map)
            : root;

        final categories = _parseOptionsList(payload['categories']);
        final brands = _parseOptionsList(payload['brands']);
        final parsed = FilterOptionsData(
          categories: categories,
          brands: brands,
        );
        if (!parsed.isEmpty) {
          _cachedFilterOptions = parsed;
        }
        return parsed;
      } catch (_) {
        return _cachedFilterOptions ?? const FilterOptionsData();
      } finally {
        _inFlightFilterOptions = null;
      }
    }();

    _inFlightFilterOptions = future;
    return future;
  }

  List<FilterOptionItem> _parseOptionsList(dynamic raw) {
    if (raw is! List) return const [];
    final items = <FilterOptionItem>[];
    for (final entry in raw) {
      final parsed = FilterOptionItem.fromJson(entry);
      if (parsed != null) {
        items.add(parsed);
      }
    }
    return items;
  }
}
