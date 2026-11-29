import 'package:layatanahi_mobile/models/catalog_helpers.dart';
import 'package:layatanahi_mobile/models/product.dart';
import 'package:layatanahi_mobile/models/variant_search.dart';

/// Sort orders supported by `GET /api/v1/customer/products`.
enum ProductSortOption {
  /// Newest stock listings first (backend default).
  latest('latest'),

  /// Lowest unit price first.
  priceAsc('price_asc'),

  /// Highest unit price first.
  priceDesc('price_desc');

  /// Wire value expected by the backend `sort` query parameter.
  final String apiValue;

  const ProductSortOption(this.apiValue);

  /// Parses an API sort string into a [ProductSortOption].
  static ProductSortOption fromApi(String? value) {
    switch (value?.trim()) {
      case 'price_asc':
        return ProductSortOption.priceAsc;
      case 'price_desc':
        return ProductSortOption.priceDesc;
      case 'latest':
      default:
        return ProductSortOption.latest;
    }
  }
}

/// Typed query parameters for `GET /api/v1/customer/products`.
class ProductQueryParams {
  /// 1-based page index.
  final int page;

  /// Items per page (backend enforces max 50).
  final int perPage;

  /// Optional category filter ID.
  final int? categoryId;

  /// Optional business filter ID (matches all branches of that business).
  final int? businessId;

  /// Optional single branch filter ID.
  final int? businessBranchId;

  /// Optional brand filter ID.
  final int? brandId;

  /// Optional minimum price in AFN.
  final double? minPrice;

  /// Optional maximum price in AFN.
  final double? maxPrice;

  /// Sort order for results.
  final ProductSortOption sort;

  /// When `true`, restricts results to in-stock items only.
  final bool? available;

  /// Optional search string; triggers `scout_variants` mode when non-empty.
  final String? search;

  /// Creates a [ProductQueryParams] instance.
  const ProductQueryParams({
    this.page = 1,
    this.perPage = 20,
    this.categoryId,
    this.businessId,
    this.businessBranchId,
    this.brandId,
    this.minPrice,
    this.maxPrice,
    this.sort = ProductSortOption.latest,
    this.available,
    this.search,
  });

  /// Whether a non-empty search string is active.
  bool get hasSearch => search != null && search!.trim().isNotEmpty;

  /// Whether any user-facing filter (brand, price, availability, or sort;
  /// plus category if scoped inside a business/branch) is active.
  bool hasActiveFilters({bool includeCategory = true}) =>
      (includeCategory && categoryId != null) ||
      brandId != null ||
      minPrice != null ||
      maxPrice != null ||
      available == true ||
      sort != ProductSortOption.latest;

  /// Returns a copy of these query parameters with selective overrides or
  /// explicit field clears.
  ProductQueryParams copyWith({
    int? page,
    int? perPage,
    int? categoryId,
    bool clearCategoryId = false,
    int? businessId,
    bool clearBusinessId = false,
    int? businessBranchId,
    bool clearBusinessBranchId = false,
    int? brandId,
    bool clearBrandId = false,
    double? minPrice,
    bool clearMinPrice = false,
    double? maxPrice,
    bool clearMaxPrice = false,
    ProductSortOption? sort,
    bool? available,
    bool clearAvailable = false,
    String? search,
    bool clearSearch = false,
  }) {
    return ProductQueryParams(
      page: page ?? this.page,
      perPage: perPage ?? this.perPage,
      categoryId: clearCategoryId ? null : (categoryId ?? this.categoryId),
      businessId: clearBusinessId ? null : (businessId ?? this.businessId),
      businessBranchId: clearBusinessBranchId
          ? null
          : (businessBranchId ?? this.businessBranchId),
      brandId: clearBrandId ? null : (brandId ?? this.brandId),
      minPrice: clearMinPrice ? null : (minPrice ?? this.minPrice),
      maxPrice: clearMaxPrice ? null : (maxPrice ?? this.maxPrice),
      sort: sort ?? this.sort,
      available: clearAvailable ? null : (available ?? this.available),
      search: clearSearch ? null : (search ?? this.search),
    );
  }

  /// Serializes these parameters into query parameters for `ApiService.get`.
  Map<String, dynamic> toQueryParameters() {
    final effectivePerPage = perPage.clamp(1, 50);
    final params = <String, dynamic>{
      'page': page < 1 ? 1 : page,
      'per_page': effectivePerPage,
    };

    if (categoryId != null) params['category_id'] = categoryId;
    if (businessId != null) params['business_id'] = businessId;
    if (businessBranchId != null) {
      params['business_branch_id'] = businessBranchId;
    }
    if (brandId != null) params['brand_id'] = brandId;
    if (minPrice != null && minPrice! >= 0) {
      params['min_price'] = _formatNumericParam(minPrice!);
    }
    if (maxPrice != null && maxPrice! > 0) {
      params['max_price'] = _formatNumericParam(maxPrice!);
    }
    if (sort != ProductSortOption.latest) {
      params['sort'] = sort.apiValue;
    }
    if (available != null) {
      params['available'] = available! ? '1' : '0';
    }
    final trimmedSearch = search?.trim();
    if (trimmedSearch != null && trimmedSearch.isNotEmpty) {
      params['search'] = trimmedSearch;
    }
    return params;
  }

  static dynamic _formatNumericParam(double val) {
    return val == val.roundToDouble() ? val.round() : val;
  }
}

/// Unified paginated response from `GET /api/v1/customer/products`.
///
/// When `search` is omitted or empty, [isVariantSearchMode] is `false` and
/// [products] contains stock items. When `search` is non-empty and the backend
/// returns `"search_mode": "scout_variants"`, [isVariantSearchMode] is `true`
/// and [variants] contains aggregated product variants.
class ProductListingPage {
  /// Whether the API request succeeded.
  final bool success;

  /// Whether the server responded with `search_mode == 'scout_variants'`.
  final bool isVariantSearchMode;

  /// Stock-level items returned in browse mode.
  final List<Product> products;

  /// Variant-level items returned in `scout_variants` search mode.
  final List<VariantSearchResult> variants;

  /// 1-based current page.
  final int currentPage;

  /// 1-based final available page.
  final int lastPage;

  /// Requested page size.
  final int perPage;

  /// Total matching items across all pages.
  final int total;

  /// Optional error or diagnostic message when [success] is `false`.
  final String? message;

  /// Creates a [ProductListingPage].
  const ProductListingPage({
    required this.success,
    this.isVariantSearchMode = false,
    this.products = const [],
    this.variants = const [],
    this.currentPage = 1,
    this.lastPage = 1,
    this.perPage = 20,
    this.total = 0,
    this.message,
  });

  /// Whether additional pages exist after [currentPage].
  bool get hasMore => currentPage < lastPage;
}

/// Option item returned by `GET /api/v1/customer/filter-options`.
class FilterOptionItem {
  /// Numeric backend identifier.
  final int id;

  /// Localized display name.
  final String name;

  /// Creates a [FilterOptionItem].
  const FilterOptionItem({required this.id, required this.name});

  /// Parses a [FilterOptionItem] from JSON.
  static FilterOptionItem? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = parseCatalogInt(raw['id']);
    final name = (raw['name'] ?? raw['title'] ?? '').toString().trim();
    if (id == null || name.isEmpty) return null;
    return FilterOptionItem(id: id, name: name);
  }

  /// Serializes this filter option to a JSON-compatible map.
  Map<String, dynamic> toJson() => <String, dynamic>{'id': id, 'name': name};
}

/// Category and brand filter choices from `GET /api/v1/customer/filter-options`.
class FilterOptionsData {
  /// Available category options (max 50).
  final List<FilterOptionItem> categories;

  /// Available brand options (max 50).
  final List<FilterOptionItem> brands;

  /// Creates a [FilterOptionsData].
  const FilterOptionsData({
    this.categories = const [],
    this.brands = const [],
  });

  /// Whether both lists are empty.
  bool get isEmpty => categories.isEmpty && brands.isEmpty;

  /// Serializes filter options to a JSON-compatible map.
  Map<String, dynamic> toJson() => <String, dynamic>{
        'categories': categories.map((c) => c.toJson()).toList(),
        'brands': brands.map((b) => b.toJson()).toList(),
      };

  /// Reconstructs [FilterOptionsData] from decoded cache JSON, or `null`.
  static FilterOptionsData? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final rawCats = raw['categories'];
    final rawBrands = raw['brands'];
    final categories = rawCats is List
        ? rawCats.map(FilterOptionItem.fromJson).whereType<FilterOptionItem>().toList()
        : const <FilterOptionItem>[];
    final brands = rawBrands is List
        ? rawBrands.map(FilterOptionItem.fromJson).whereType<FilterOptionItem>().toList()
        : const <FilterOptionItem>[];
    return FilterOptionsData(categories: categories, brands: brands);
  }
}
