import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/models/product.dart';
import 'package:layatanahi_mobile/models/product_query_params.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/cache/app_cache_store.dart';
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
  String? _cachedLocale;
  String? _filterOptionsEtag;
  DateTime? _filterOptionsValidatedAt;
  int _cacheGeneration = 0;
  Future<FilterOptionsData>? _inFlightFilterOptions;

  String get _activeLocale {
    final code = AppController.instance.locale.languageCode.trim().toLowerCase();
    return code.isEmpty ? 'en' : code;
  }

  /// Replaces the underlying [ApiService] instance in unit/widget tests.
  @visibleForTesting
  void setApiForTesting(ApiService api) {
    _api = api;
    clearFilterOptionsCache();
  }

  /// Clears cached filter options in memory and on disk (if initialized).
  void clearFilterOptionsCache() {
    _cacheGeneration++;
    _cachedFilterOptions = null;
    _cachedLocale = null;
    _filterOptionsEtag = null;
    _filterOptionsValidatedAt = null;
    _inFlightFilterOptions = null;
    if (AppCacheStore.instance.isInitialized) {
      AppCacheStore.instance.deleteEntrySync(
        scope: CacheScope.catalog,
        key: AppCacheStore.keyFilterOptions,
        locale: _activeLocale,
      );
    }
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
  /// `GET /api/v1/customer/filter-options` using stale-while-revalidate and
  /// 7-day offline persistence via [AppCacheStore].
  Future<FilterOptionsData> fetchFilterOptions({
    bool forceRefresh = false,
  }) async {
    final locale = _activeLocale;
    if (_cachedLocale != null && _cachedLocale != locale) {
      _cachedFilterOptions = null;
      _cachedLocale = null;
      _filterOptionsEtag = null;
      _filterOptionsValidatedAt = null;
      _inFlightFilterOptions = null;
    }

    if (!forceRefresh &&
        _cachedFilterOptions != null &&
        !_cachedFilterOptions!.isEmpty &&
        _cachedLocale == locale) {
      final validatedAt = _filterOptionsValidatedAt;
      final isStale = validatedAt != null &&
          AppCacheStore.instance.now.toUtc().difference(validatedAt) >
              CachePolicy.filterOptions.softTtl;
      if (isStale) {
        unawaited(_refreshFilterOptionsFromNetwork(locale));
      }
      return _cachedFilterOptions!;
    }

    if (!forceRefresh && AppCacheStore.instance.isInitialized) {
      try {
        final cached = await AppCacheStore.instance.read(
          scope: CacheScope.catalog,
          key: AppCacheStore.keyFilterOptions,
          locale: locale,
          policy: CachePolicy.filterOptions,
        );
        if (cached != null) {
          final parsed = FilterOptionsData.fromJson(cached.envelope.data);
          if (parsed != null && !parsed.isEmpty) {
            _cachedFilterOptions = parsed;
            _cachedLocale = locale;
            _filterOptionsEtag = cached.envelope.etag;
            _filterOptionsValidatedAt = cached.envelope.lastValidatedAt;
            if (cached.freshness == CacheFreshness.staleUsable) {
              unawaited(_refreshFilterOptionsFromNetwork(locale));
            }
            return parsed;
          }
        }
      } catch (_) {}
    }

    return _refreshFilterOptionsFromNetwork(
      locale,
      forceRefresh: forceRefresh,
    );
  }

  Future<FilterOptionsData> _refreshFilterOptionsFromNetwork(
    String locale, {
    bool forceRefresh = false,
  }) {
    if (!forceRefresh && _inFlightFilterOptions != null) {
      return _inFlightFilterOptions!;
    }

    final generation = _cacheGeneration;
    final etagToSend =
        (_cachedFilterOptions != null && _cachedLocale == locale)
            ? _filterOptionsEtag
            : null;

    final future = () async {
      try {
        final response = await _api.get(
          '/v1/customer/filter-options',
          headers: (etagToSend != null && etagToSend.isNotEmpty)
              ? {'If-None-Match': etagToSend}
              : null,
        );
        if (generation != _cacheGeneration) {
          return _cachedFilterOptions ?? const FilterOptionsData();
        }
        if (response.statusCode == 304 && _cachedFilterOptions != null) {
          _filterOptionsValidatedAt = AppCacheStore.instance.now.toUtc();
          if (response.etag != null && response.etag!.trim().isNotEmpty) {
            _filterOptionsEtag = response.etag!.trim();
          }
          if (AppCacheStore.instance.isInitialized) {
            await AppCacheStore.instance.touchValidation(
              scope: CacheScope.catalog,
              key: AppCacheStore.keyFilterOptions,
              locale: locale,
              etag: response.etag,
            );
          }
          return _cachedFilterOptions!;
        }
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
          _cachedLocale = locale;
          _filterOptionsEtag = response.etag;
          _filterOptionsValidatedAt = AppCacheStore.instance.now.toUtc();
          if (AppCacheStore.instance.isInitialized) {
            await AppCacheStore.instance.write(
              scope: CacheScope.catalog,
              key: AppCacheStore.keyFilterOptions,
              locale: locale,
              data: parsed.toJson(),
              etag: response.etag,
            );
          }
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
