import 'package:layatanahi_mobile/models/catalog_attributes.dart';
import 'package:layatanahi_mobile/models/catalog_helpers.dart';
import 'package:layatanahi_mobile/services/api/api_models.dart';

/// Aggregated search result for a single product variant.
///
/// The same variant can be offered by multiple sellers or branches; the search
/// endpoint collapses those stock lots into one card with aggregated pricing.
class VariantSearchResult {
  /// Encoded or canonical variant identifier.
  final String id;

  /// Decoded numeric variant identifier, when available.
  final int? rawId;

  /// Parent product identifier, if provided.
  final String? productId;

  /// Variant display title.
  final String title;

  /// Optional brand reference.
  final CatalogBrand? brand;

  /// Primary thumbnail photo URL.
  final String? primaryPhoto;

  /// Lowest unit price offered across available sellers.
  final double startingPrice;

  /// Highest unit price offered across available sellers, if higher.
  final double? maxPrice;

  /// Currency code for [startingPrice] and [maxPrice].
  final String currency;

  /// Number of stock listings offering this variant.
  final int stocksCount;

  /// Total quantity available across all stock listings.
  final int totalQuantity;

  /// Key variant specification attributes.
  final List<VariantAttribute> attributes;

  /// Optional description snippet.
  final String? description;

  /// Optional category name.
  final String? category;

  /// Creates a [VariantSearchResult].
  const VariantSearchResult({
    required this.id,
    this.rawId,
    this.productId,
    required this.title,
    this.brand,
    this.primaryPhoto,
    required this.startingPrice,
    this.maxPrice,
    this.currency = 'AFN',
    this.stocksCount = 0,
    this.totalQuantity = 0,
    this.attributes = const [],
    this.description,
    this.category,
  });

  /// Display name of [brand], or an empty string when absent.
  String get brandName => brand?.name ?? '';

  /// Formatted starting price label including [currency].
  String get startingPriceLabel => formatCatalogMoney(startingPrice, currency);

  /// Whether sellers offer multiple distinct prices above [startingPrice].
  bool get hasPriceRange => maxPrice != null && maxPrice! > startingPrice;

  /// Whether at least one stock listing or unit is available.
  bool get inStock => stocksCount > 0 || totalQuantity > 0;

  /// Parses a [VariantSearchResult] from a backend JSON object.
  factory VariantSearchResult.fromJson(Map<String, dynamic> json) {
    final rawId = parseCatalogInt(
      json['raw_id'] ?? json['variant_id'] ?? json['product_variant_id'],
    );
    final id =
        (json['id'] ??
                json['encoded_variant_id'] ??
                json['variant_id'] ??
                json['product_variant_id'] ??
                rawId ??
                json['encoded_stock_id'] ??
                json['stock_id'] ??
                '')
            .toString();

    final price = parseCatalogDouble(
      json['starting_price'] ??
          json['min_price'] ??
          json['unit_price'] ??
          json['price'] ??
          0,
    );

    final maxPrice = parseCatalogDouble(
      json['max_price'] ?? json['maximum_price'] ?? json['highest_price'],
    );

    final attributes = VariantAttribute.parseList(
      json['attributes'] ?? json['specifications'] ?? json['attributes_map'],
    );

    var rawPhoto = firstNonEmptyCatalogString(
      json['primary_photo'] ??
          json['image_path'] ??
          json['image'] ??
          json['imageUrl'] ??
          json['image_url'],
    );
    if (rawPhoto == null && json['images'] is List) {
      for (final item in json['images'] as List) {
        if (item is Map) {
          rawPhoto = firstNonEmptyCatalogString(
            item['url'] ?? item['image_path'] ?? item['path'] ?? item['image'],
          );
        } else {
          rawPhoto = firstNonEmptyCatalogString(item);
        }
        if (rawPhoto != null) break;
      }
    }

    return VariantSearchResult(
      id: id,
      rawId: rawId ?? decodeCatalogId(id),
      productId:
          (json['product_id'] ?? json['encoded_product_id'] ?? '')
              .toString()
              .isEmpty
          ? null
          : (json['product_id'] ?? json['encoded_product_id']).toString(),
      title:
          (json['title'] ?? json['product_name'] ?? json['name'] ?? 'Product')
              .toString(),
      brand: json['brand'] != null
          ? CatalogBrand.fromJson(json['brand'])
          : (json['brand_name'] != null
                ? CatalogBrand.fromJson(json['brand_name'])
                : null),
      primaryPhoto: ApiConfig.resolveImageUrl(rawPhoto),
      startingPrice: price ?? 0,
      maxPrice: maxPrice,
      currency: (json['currency'] ?? json['currency_code'] ?? 'AFN').toString(),
      stocksCount:
          parseCatalogInt(
            json['stocks_count'] ??
                json['sellers_count'] ??
                json['stock_count'],
          ) ??
          0,
      totalQuantity:
          parseCatalogInt(json['total_quantity'] ?? json['available_quantity']) ??
          0,
      attributes: attributes,
      description: firstNonEmptyCatalogString(json['description']),
      category: firstNonEmptyCatalogString(
        json['category_name'] ?? json['category'],
      ),
    );
  }
}

/// Paginated wrapper for [VariantSearchResult] responses.
class VariantSearchPage {
  /// Whether the search request succeeded.
  final bool success;

  /// Variant items returned on this page.
  final List<VariantSearchResult> items;

  /// One-based index of the current page.
  final int currentPage;

  /// One-based index of the final available page.
  final int lastPage;

  /// Requested page size.
  final int perPage;

  /// Total matching variants across all pages.
  final int total;

  /// Optional status or error message.
  final String? message;

  /// Creates a [VariantSearchPage].
  const VariantSearchPage({
    required this.success,
    this.items = const [],
    this.currentPage = 1,
    this.lastPage = 1,
    this.perPage = 20,
    this.total = 0,
    this.message,
  });

  /// Whether additional pages are available after [currentPage].
  bool get hasMore => currentPage < lastPage;

  @override
  String toString() =>
      'VariantSearchPage(success: $success, total: $total, page: $currentPage/$lastPage, items: ${items.length})';
}
