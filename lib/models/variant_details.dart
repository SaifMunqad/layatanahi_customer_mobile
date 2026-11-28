import 'package:layatanahi_mobile/models/available_stock.dart';
import 'package:layatanahi_mobile/models/catalog_attributes.dart';
import 'package:layatanahi_mobile/models/catalog_helpers.dart';
import 'package:layatanahi_mobile/services/api/api_models.dart';

/// Review summary embedded in a variant details payload.
class VariantReviewSummary {
  /// Average rating score from zero to five.
  final double averageRating;

  /// Total number of submitted reviews.
  final int totalReviews;

  /// Raw review payloads returned by the API.
  final List<Map<String, dynamic>> reviews;

  /// Creates a [VariantReviewSummary].
  const VariantReviewSummary({
    this.averageRating = 0,
    this.totalReviews = 0,
    this.reviews = const [],
  });

  /// Whether at least one customer review exists.
  bool get hasReviews => totalReviews > 0 || reviews.isNotEmpty;

  /// Parses a [VariantReviewSummary] from either a summary map or review [list].
  factory VariantReviewSummary.fromJson(dynamic value, {dynamic list}) {
    if (value is Map) {
      final map = Map<String, dynamic>.from(value);
      final parsedList = <Map<String, dynamic>>[];
      if (map['reviews'] is List) {
        for (final item in map['reviews'] as List) {
          if (item is Map) parsedList.add(Map<String, dynamic>.from(item));
        }
      }
      return VariantReviewSummary(
        averageRating:
            parseCatalogDouble(map['average_rating'] ?? map['rating'] ?? 0) ??
            0,
        totalReviews:
            parseCatalogInt(map['total_reviews'] ?? map['reviews_count']) ??
            parsedList.length,
        reviews: parsedList,
      );
    }

    if (list is List) {
      final parsedList = list
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      var average = 0.0;
      if (parsedList.isNotEmpty) {
        average =
            parsedList
                .map((e) => parseCatalogDouble(e['rating']) ?? 0)
                .fold<double>(0, (sum, rating) => sum + rating) /
            parsedList.length;
      }
      return VariantReviewSummary(
        averageRating: average,
        totalReviews: parsedList.length,
        reviews: parsedList,
      );
    }

    return const VariantReviewSummary();
  }
}

/// Full product variant details, including all sellers offering it.
class VariantDetails {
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

  /// Ordered gallery photo URLs.
  final List<String> photos;

  /// Full specification attributes for this variant.
  final List<VariantAttribute> specifications;

  /// Aggregated customer reviews for this variant.
  final VariantReviewSummary reviews;

  /// Seller stock lots currently offering this variant.
  final List<AvailableStock> availableStocks;

  /// Currency code for pricing fields.
  final String currency;

  /// Lowest available unit price across [availableStocks].
  final double startingPrice;

  /// Highest available unit price across [availableStocks], if higher.
  final double? maxPrice;

  /// Detailed product description.
  final String? description;

  /// Optional category label.
  final String? category;

  /// Total quantity available across all stock lots.
  final int totalQuantity;

  /// Creates a [VariantDetails] model.
  const VariantDetails({
    required this.id,
    this.rawId,
    this.productId,
    required this.title,
    this.brand,
    this.photos = const [],
    this.specifications = const [],
    this.reviews = const VariantReviewSummary(),
    this.availableStocks = const [],
    this.currency = 'AFN',
    this.startingPrice = 0,
    this.maxPrice,
    this.description,
    this.category,
    this.totalQuantity = 0,
  });

  /// Display name of [brand], or an empty string when absent.
  String get brandName => brand?.name ?? '';

  /// Formatted starting price including [currency].
  String get startingPriceLabel => formatCatalogMoney(startingPrice, currency);

  /// Number of seller stock listings in [availableStocks].
  int get stocksCount => availableStocks.length;

  /// Key-value map of specification names to formatted values.
  Map<String, String> get specificationsMap => {
    for (final spec in specifications) spec.name: spec.value,
  };

  /// Parses [VariantDetails] from a backend variant details response map.
  factory VariantDetails.fromJson(Map<String, dynamic> json) {
    final rawId = parseCatalogInt(
      json['raw_id'] ?? json['variant_id'] ?? json['product_variant_id'],
    );
    final id =
        (json['id'] ??
                json['variant_id'] ??
                json['product_variant_id'] ??
                rawId ??
                '')
            .toString();

    final rawPhotos = json['photos'] ?? json['images'] ?? json['gallery'];
    final photos = <String>[];
    if (rawPhotos is List) {
      for (final item in rawPhotos) {
        if (item is Map) {
          final url = ApiConfig.resolveImageUrl(
            firstNonEmptyCatalogString(
              item['url'] ??
                  item['image_path'] ??
                  item['path'] ??
                  item['image'],
            ),
          );
          if (url != null) photos.add(url);
        } else if (item != null) {
          final url = ApiConfig.resolveImageUrl(
            firstNonEmptyCatalogString(item),
          );
          if (url != null) photos.add(url);
        }
      }
    }
    if (photos.isEmpty) {
      final primary = ApiConfig.resolveImageUrl(
        firstNonEmptyCatalogString(
          json['primary_photo'] ??
              json['image_path'] ??
              json['image'] ??
              json['imageUrl'],
        ),
      );
      if (primary != null) photos.add(primary);
    }

    final specifications = VariantAttribute.parseList(
      json['specifications'] ?? json['attributes'] ?? json['attributes_map'],
    );

    final reviews = VariantReviewSummary.fromJson(
      json['reviews'],
      list: json['reviews'] is List
          ? json['reviews']
          : json['customer_reviews'],
    );

    var stocks = <AvailableStock>[];
    final rawStocks =
        json['available_stocks'] ?? json['stocks'] ?? json['sellers'];
    if (rawStocks is List) {
      for (final item in rawStocks) {
        if (item is Map) {
          stocks.add(AvailableStock.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }

    // Legacy product detail payload: build a single stock lot from the product.
    if (stocks.isEmpty && json['stock_id'] != null) {
      stocks = [
        AvailableStock.fromJson({
          ...json,
          'store_name': json['store_name'] ?? json['business_name'],
          'store_logo': json['store_logo'] ?? json['business_image'],
          'branch_name': json['branch_name'] ?? json['business_branch_name'],
          'unit_price': json['unit_price'] ?? json['price'],
          'currency': json['currency'] ?? json['currency_code'],
          'available_quantity': json['available_quantity'],
        }),
      ];
    }

    final startingPrice =
        parseCatalogDouble(
          json['starting_price'] ??
              json['min_price'] ??
              json['unit_price'] ??
              json['price'] ??
              (stocks.isEmpty ? 0 : stocks.first.unitPrice),
        ) ??
        0;

    final maxPrice =
        parseCatalogDouble(json['max_price'] ?? json['maximum_price']) ??
        (stocks.isEmpty
            ? null
            : stocks.map((s) => s.unitPrice).reduce((a, b) => a > b ? a : b));

    return VariantDetails(
      id: id,
      rawId: rawId ?? decodeCatalogId(id),
      productId: (json['product_id'] ?? '').toString().isEmpty
          ? null
          : json['product_id'].toString(),
      title:
          (json['title'] ?? json['product_name'] ?? json['name'] ?? 'Product')
              .toString(),
      brand: json['brand'] != null
          ? CatalogBrand.fromJson(json['brand'])
          : (json['brand_name'] != null
                ? CatalogBrand.fromJson(json['brand_name'])
                : null),
      photos: photos,
      specifications: specifications,
      reviews: reviews,
      availableStocks: stocks,
      currency: (json['currency'] ?? json['currency_code'] ?? 'AFN').toString(),
      startingPrice: startingPrice,
      maxPrice: maxPrice,
      description: firstNonEmptyCatalogString(json['description']),
      category: firstNonEmptyCatalogString(
        json['category_name'] ?? json['category'],
      ),
      totalQuantity:
          parseCatalogInt(json['total_quantity']) ??
          stocks.fold<int>(0, (sum, stock) => sum + stock.availableQuantity),
    );
  }
}

/// Result wrapper for the variant details endpoint.
class VariantDetailsResult {
  /// Whether the variant details request succeeded.
  final bool success;

  /// Parsed variant details when [success] is `true`.
  final VariantDetails? details;

  /// Optional status or error message.
  final String? message;

  /// Creates a [VariantDetailsResult].
  const VariantDetailsResult({
    required this.success,
    this.details,
    this.message,
  });
}
