import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:layatanahi_mobile/components/brand_card.dart';
import 'package:layatanahi_mobile/components/category_card.dart';
import 'package:layatanahi_mobile/models/catalog.dart';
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

  /// Variant-first catalog search.
  ///
  /// Primary endpoint: `GET /api/v1/customer/discover/search?search={query}`
  /// (brand names, categories and product translations are all resolved by
  /// Laravel Scout). Falls back to the legacy `/v1/customer/search` route for
  /// older backends so the Discover page keeps working during a rollout.
  ///
  /// Results are distinct product variants with aggregated seller pricing —
  /// never raw stock lots — so the same variant never appears twice.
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
      return VariantSearchPage(success: true, items: const [], currentPage: page, lastPage: page);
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

    // Legacy backend fallback: the route/params may not exist yet.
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
      return _parseVariantSearchPage(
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

  /// Fetches the complete variant detail, including every seller/branch that
  /// currently offers it.
  ///
  /// Primary endpoint: `GET /api/v1/customer/variants/{variant_id}`.
  /// Accepts both a base64 ID (`MTE`) and a solid integer (`11`). If the new
  /// route is unavailable, falls back to the legacy product detail route so the
  /// same screen can still render a single seller.
  Future<VariantDetailsResult> fetchVariantDetails(String variantId) async {
    final identifier = variantId.trim();
    if (identifier.isEmpty) {
      return const VariantDetailsResult(success: false, message: 'Missing variant ID');
    }

    final encoded = Uri.encodeComponent(identifier);
    var response = await _api.get('/v1/customer/variants/$encoded');

    if (!response.isSuccess) {
      response = await _api.get('/v1/customer/products/variant/$encoded');
    }
    if (!response.isSuccess) {
      response = await _api.get('/v1/customer/products/$encoded');
    }

    if (response.isSuccess && response.data is Map) {
      final root = Map<String, dynamic>.from(response.data as Map);
      final rawData = root['data'];
      final payload = rawData is Map
          ? Map<String, dynamic>.from(rawData)
          : <String, dynamic>{};

      // Flatten legacy product payloads (data.variant / data.product / data.stock).
      final merged = <String, dynamic>{};
      for (final key in ['variant', 'product', 'stock']) {
        final nested = payload[key];
        if (nested is Map) {
          merged.addAll(Map<String, dynamic>.from(nested));
        }
      }
      merged.addAll(payload);

      final parsed = VariantDetails.fromJson(merged);
      if (parsed.title.trim().isEmpty && parsed.id.isEmpty) {
        return const VariantDetailsResult(
          success: false,
          message: 'Variant details unavailable',
        );
      }
      return VariantDetailsResult(success: true, details: parsed);
    }

    return VariantDetailsResult(
      success: false,
      message: response.message ?? 'Unable to load variant details',
    );
  }

  VariantSearchPage _parseVariantSearchPage(
    Map<String, dynamic> root, {
    required int fallbackPage,
    required int fallbackPerPage,
  }) {
    dynamic dataNode = root['data'];
    if (dataNode is Map && dataNode['data'] is Map && dataNode['data']['data'] is List) {
      dataNode = dataNode['data'];
    }

    List<dynamic> rawList = const [];
    Map<String, dynamic> meta = {};
    int currentPage = fallbackPage;
    int lastPage = fallbackPage;
    int perPage = fallbackPerPage;
    int total = 0;

    final rootMeta = root['meta'] is Map ? Map<String, dynamic>.from(root['meta'] as Map) : null;

    if (dataNode is Map) {
      final container = Map<String, dynamic>.from(dataNode);
      final listCandidate = container['data'] ?? container['items'] ?? container['results'];
      if (listCandidate is List) rawList = listCandidate;

      currentPage = _asIntValue(container['current_page'] ?? container['page']) ?? fallbackPage;
      perPage = _asIntValue(container['per_page'] ?? container['limit']) ?? fallbackPerPage;
      total = _asIntValue(container['total'] ?? container['count']) ?? rawList.length;
      lastPage = _asIntValue(container['last_page'] ?? container['total_pages']) ??
          (total > 0 ? math.max(1, (total / math.max(perPage, 1)).ceil()) : currentPage);
    } else if (dataNode is List) {
      rawList = dataNode;
      meta = rootMeta ?? const {};
      currentPage = _asIntValue(meta['current_page']) ?? fallbackPage;
      perPage = _asIntValue(meta['per_page']) ?? fallbackPerPage;
      total = _asIntValue(meta['total']) ?? rawList.length;
      lastPage = _asIntValue(meta['last_page']) ??
          (total > 0 ? math.max(1, (total / math.max(perPage, 1)).ceil()) : currentPage);
    } else {
      final listCandidate = root['items'] ?? root['results'];
      if (listCandidate is List) rawList = listCandidate;
      meta = rootMeta ?? const {};
      currentPage = _asIntValue(meta['current_page']) ?? fallbackPage;
      perPage = _asIntValue(meta['per_page']) ?? fallbackPerPage;
      total = _asIntValue(meta['total']) ?? rawList.length;
      lastPage = _asIntValue(meta['last_page']) ??
          (total > 0 ? math.max(1, (total / math.max(perPage, 1)).ceil()) : currentPage);
    }

    final items = <VariantSearchResult>[];
    for (final item in rawList) {
      if (item is Map) {
        final parsed = VariantSearchResult.fromJson(Map<String, dynamic>.from(item));
        if (parsed.title.isNotEmpty && parsed.id.isNotEmpty) {
          items.add(parsed);
        }
      }
    }

    if (items.isEmpty && total == 0) {
      total = items.length;
    }

    return VariantSearchPage(
      success: true,
      items: items,
      currentPage: currentPage,
      lastPage: lastPage,
      perPage: perPage,
      total: total,
    );
  }

  int? _asIntValue(dynamic value) {
    if (value is num) return value.toInt();
    if (value == null) return null;
    return int.tryParse(value.toString());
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
