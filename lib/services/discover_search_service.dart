import 'package:flutter/foundation.dart';
import 'package:layatanahi_mobile/models/catalog.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/discover/discover_search_models.dart';
import 'package:layatanahi_mobile/services/discover/discover_search_parsers.dart';

export 'package:layatanahi_mobile/services/discover/discover_search_models.dart';

/// Service managing catalog search queries, suggestions, and variant discovery.
///
/// Communicates with Laravel backend customer routes:
/// - `GET /api/v1/customer/search?q={query}`
/// - `GET /api/v1/customer/discover/search?search={query}`
/// - `GET /api/v1/customer/variants/{variant_id}`
/// - `GET /api/v1/customer/search/suggestions?q={query}`
class DiscoverSearchService {
  DiscoverSearchService._();

  /// Shared singleton instance used across the application.
  static final DiscoverSearchService instance = DiscoverSearchService._();

  ApiService _api = ApiService.instance;

  /// Overrides the underlying [ApiService] instance for tests.
  @visibleForTesting
  void setApiForTesting(ApiService api) {
    _api = api;
  }

  /// Performs a paginated product catalog search via `/api/v1/customer/search`.
  ///
  /// Combines text queries with optional catalog filters (brand, category,
  /// price range, stock availability, and sorting).
  Future<SearchProductsResult> searchProducts({
    required String query,
    int? brandId,
    int? categoryId,
    double? minPrice,
    double? maxPrice,
    String? sort,
    bool? available,
    int page = 1,
    int perPage = 20,
  }) async {
    final cleanQuery = query.trim();
    final queryParams = <String, dynamic>{
      'q': cleanQuery,
      'page': page,
      'per_page': perPage,
    };

    if (brandId != null) {
      queryParams['brand_id'] = brandId;
    }
    if (categoryId != null) {
      queryParams['category_id'] = categoryId;
    }
    if (minPrice != null && minPrice > 0) {
      queryParams['min_price'] = minPrice;
    }
    if (maxPrice != null && maxPrice > 0) {
      queryParams['max_price'] = maxPrice;
    }
    if (sort != null && sort.isNotEmpty) {
      queryParams['sort'] = sort;
    }
    if (available != null) {
      queryParams['available'] = available.toString();
    }

    final response = await _api.get('/v1/customer/search', query: queryParams);

    if (response.isSuccess && response.data is Map) {
      return parseProductsSearchPayload(
        response.data as Map,
        fallbackPage: page,
        fallbackPerPage: perPage,
      );
    }

    return SearchProductsResult(
      success: false,
      products: const [],
      message: response.message ?? 'Search request failed',
    );
  }

  /// Executes variant-first catalog search (`GET /api/v1/customer/discover/search`).
  ///
  /// Falls back to `/v1/customer/search` on older backend versions so the Discover
  /// screen continues working seamlessly during backend rollouts.
  Future<VariantSearchPage> searchVariants({
    required String query,
    int? brandId,
    int? categoryId,
    double? minPrice,
    double? maxPrice,
    String? sort,
    bool? available,
    int page = 1,
    int perPage = 20,
  }) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) {
      return VariantSearchPage(
        success: true,
        items: const [],
        currentPage: page,
        lastPage: page,
      );
    }

    final filters = <String, dynamic>{
      'brand_id': ?brandId,
      'category_id': ?categoryId,
      if (minPrice != null && minPrice > 0) 'min_price': minPrice,
      if (maxPrice != null && maxPrice > 0) 'max_price': maxPrice,
      if (sort != null && sort.isNotEmpty) 'sort': sort,
      if (available != null) 'available': available.toString(),
    };

    var response = await _api.get(
      '/v1/customer/discover/search',
      query: {
        'search': cleanQuery,
        'page': page,
        'per_page': perPage,
        ...filters,
      },
    );

    if (!response.isSuccess) {
      response = await _api.get(
        '/v1/customer/search',
        query: {
          'q': cleanQuery,
          'page': page,
          'per_page': perPage,
          ...filters,
        },
      );
    }

    if (response.isSuccess && response.data is Map) {
      return parseVariantSearchPage(
        Map<String, dynamic>.from(response.data as Map),
        fallbackPage: page,
        fallbackPerPage: perPage,
      );
    }

    return VariantSearchPage(
      success: false,
      currentPage: page,
      lastPage: page,
      perPage: perPage,
      message: response.message ?? 'Search request failed',
    );
  }

  /// Fetches complete variant details including every seller/branch offering it.
  ///
  /// Supports both base64 IDs (`MTE`) and numeric IDs (`11`). When
  /// [preferProductVariantEndpoint] is `true` (used when tapping a variant card
  /// returned by `scout_variants` on `/v1/customer/products`), calls
  /// `/v1/customer/products/variant/{variant_id}` first.
  Future<VariantDetailsResult> fetchVariantDetails(
    String variantId, {
    bool preferProductVariantEndpoint = false,
  }) async {
    final identifier = variantId.trim();
    if (identifier.isEmpty) {
      return const VariantDetailsResult(
        success: false,
        message: 'Missing variant ID',
      );
    }

    final encoded = Uri.encodeComponent(identifier);
    final endpoints = preferProductVariantEndpoint
        ? [
            '/v1/customer/products/variant/$encoded',
            '/v1/customer/variants/$encoded',
            '/v1/customer/products/$encoded',
          ]
        : [
            '/v1/customer/variants/$encoded',
            '/v1/customer/products/variant/$encoded',
            '/v1/customer/products/$encoded',
          ];

    ApiResponse? response;
    for (final endpoint in endpoints) {
      response = await _api.get(endpoint);
      if (response.isSuccess) break;
    }

    if (response != null && response.isSuccess && response.data is Map) {
      return parseVariantDetailsPayload(
        Map<String, dynamic>.from(response.data as Map),
      );
    }

    return VariantDetailsResult(
      success: false,
      message: response?.message ?? 'Unable to load variant details',
    );
  }

  /// Fetches live autocomplete suggestions for the search bar dropdown.
  Future<SearchSuggestionsResult> fetchSuggestions(String query) async {
    final clean = query.trim();
    if (clean.isEmpty) {
      return SearchSuggestionsResult(success: true, query: query);
    }

    final response = await _api.get(
      '/v1/customer/search/suggestions',
      query: {'q': clean},
      timeout: const Duration(seconds: 8),
    );

    if (response.isSuccess && response.data is Map) {
      return parseSearchSuggestionsPayload(response.data as Map, clean);
    }

    return SearchSuggestionsResult(success: false, query: clean);
  }
}
