import 'package:flutter/foundation.dart';
import 'package:layatanahi_mobile/components/brand_card.dart';
import 'package:layatanahi_mobile/components/category_card.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

/// Result wrapper for full paginated search from `/api/v1/customer/search`.
class SearchProductsResult {
  final bool success;
  final List<Product> products;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final String? message;

  const SearchProductsResult({
    required this.success,
    required this.products,
    this.currentPage = 1,
    this.lastPage = 1,
    this.perPage = 20,
    this.total = 0,
    this.message,
  });

  bool get hasMore => currentPage < lastPage;

  @override
  String toString() =>
      'SearchProductsResult(success: $success, total: $total, page: $currentPage/$lastPage, items: ${products.length})';
}

/// Result wrapper for live as-you-type suggestions from `/api/v1/customer/search/suggestions`.
class SearchSuggestionsResult {
  final bool success;
  final String query;
  final List<Product> products;
  final List<BrandItem> brands;
  final List<CategoryItem> categories;

  const SearchSuggestionsResult({
    required this.success,
    required this.query,
    this.products = const [],
    this.brands = const [],
    this.categories = const [],
  });

  bool get isEmpty => products.isEmpty && brands.isEmpty && categories.isEmpty;
  bool get isNotEmpty => !isEmpty;

  @override
  String toString() =>
      'SearchSuggestionsResult(query: "$query", products: ${products.length}, brands: ${brands.length}, categories: ${categories.length})';
}

/// Service managing catalog search queries, suggestions, and filtering.
///
/// Communicates with Laravel backend customer routes:
/// - `GET /api/v1/customer/search?q={query}`
/// - `GET /api/v1/customer/search/suggestions?q={query}`
class DiscoverSearchService {
  DiscoverSearchService._();
  static final DiscoverSearchService instance = DiscoverSearchService._();

  ApiService _api = ApiService.instance;

  @visibleForTesting
  void setApiForTesting(ApiService api) {
    _api = api;
  }

  /// 1. Full search for the Discover results page.
  ///
  /// Combines text queries with optional catalog filters (brand, category, price range, stock status, sorting).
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

    if (brandId != null) queryParams['brand_id'] = brandId;
    if (categoryId != null) queryParams['category_id'] = categoryId;
    if (minPrice != null && minPrice > 0) queryParams['min_price'] = minPrice;
    if (maxPrice != null && maxPrice > 0) queryParams['max_price'] = maxPrice;
    if (sort != null && sort.isNotEmpty) queryParams['sort'] = sort;
    if (available != null) queryParams['available'] = available.toString();

    final response = await _api.get('/v1/customer/search', query: queryParams);

    if (response.isSuccess && response.data is Map) {
      final dataMap = response.data as Map;
      final rawList = dataMap['data'];
      final List<Product> products = [];
      if (rawList is List) {
        for (final item in rawList) {
          if (item is Map) {
            products.add(Product.fromServerJson(Map<String, dynamic>.from(item)));
          }
        }
      }

      final meta = dataMap['meta'] is Map ? dataMap['meta'] as Map : null;
      final currentPage = meta?['current_page'] is num ? (meta!['current_page'] as num).toInt() : page;
      final lastPage = meta?['last_page'] is num ? (meta!['last_page'] as num).toInt() : 1;
      final perPageVal = meta?['per_page'] is num ? (meta!['per_page'] as num).toInt() : perPage;
      final total = meta?['total'] is num ? (meta!['total'] as num).toInt() : products.length;

      return SearchProductsResult(
        success: true,
        products: products,
        currentPage: currentPage,
        lastPage: lastPage,
        perPage: perPageVal,
        total: total,
      );
    }

    return SearchProductsResult(
      success: false,
      products: const [],
      message: response.message ?? 'Search request failed',
    );
  }

  /// 2. Fast suggestions for search bar dropdown (as you type).
  ///
  /// Returns top matching products, brands, and categories.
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
      final dataMap = response.data as Map;
      final payload = dataMap['data'] is Map ? dataMap['data'] as Map : dataMap;

      final List<Product> products = [];
      if (payload['products'] is List) {
        for (final item in payload['products']) {
          if (item is Map) {
            products.add(Product.fromServerJson(Map<String, dynamic>.from(item)));
          }
        }
      }

      final List<BrandItem> brands = [];
      if (payload['brands'] is List) {
        for (final item in payload['brands']) {
          if (item is Map) {
            brands.add(BrandItem.fromServerJson(Map<String, dynamic>.from(item)));
          }
        }
      }

      final List<CategoryItem> categories = [];
      if (payload['categories'] is List) {
        for (final item in payload['categories']) {
          if (item is Map) {
            categories.add(CategoryItem.fromServerJson(Map<String, dynamic>.from(item)));
          }
        }
      }

      return SearchSuggestionsResult(
        success: true,
        query: clean,
        products: products,
        brands: brands,
        categories: categories,
      );
    }

    return SearchSuggestionsResult(
      success: false,
      query: clean,
    );
  }
}
