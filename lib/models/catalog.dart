import 'dart:convert';

import 'package:layatanahi_mobile/widgets/product_card.dart';

/// Shared helpers for the variant-first catalog payloads returned by the
/// Laravel customer API.

/// Formats a numeric amount with thousands separators and a currency suffix.
String formatCatalogMoney(num? value, [String currency = 'AFN']) {
  final amount = (value ?? 0).toDouble();
  final isWhole = amount == amount.roundToDouble();
  final raw = isWhole ? amount.toStringAsFixed(0) : amount.toStringAsFixed(2);
  final parts = raw.split('.');
  final withSeparators = parts.first.replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
    (m) => '${m[1]},',
  );
  final formatted = parts.length > 1
      ? '$withSeparators.${parts[1]}'
      : withSeparators;
  final code = currency.trim().isEmpty ? 'AFN' : currency.trim();
  return '$formatted $code';
}

/// Decodes a base64 identifier back to its integer value when possible.
/// Solid integer identifiers (e.g. `11`) are returned directly.
int? decodeCatalogId(String? value) {
  if (value == null) return null;
  final clean = value.trim();
  if (clean.isEmpty) return null;

  final direct = int.tryParse(clean);
  if (direct != null) return direct;

  try {
    final normalized = base64.normalize(clean);
    final decoded = utf8.decode(base64.decode(normalized)).trim();
    return int.tryParse(decoded);
  } catch (_) {
    return null;
  }
}

int? _asInt(dynamic value) {
  if (value is num) return value.toInt();
  if (value == null) return null;
  return int.tryParse(value.toString());
}

double? _asDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value == null) return null;
  final parsed = double.tryParse(value.toString().replaceAll(',', ''));
  return parsed;
}

String? _firstString(dynamic value) {
  if (value is String && value.trim().isNotEmpty) return value.trim();
  return null;
}

/// Brand reference attached to a variant.
class CatalogBrand {
  final int? id;
  final String name;

  const CatalogBrand({this.id, required this.name});

  bool get isEmpty => name.trim().isEmpty;

  factory CatalogBrand.fromJson(dynamic value) {
    if (value is Map) {
      final map = Map<String, dynamic>.from(value);
      return CatalogBrand(
        id: _asInt(map['id']),
        name: (map['name'] ?? map['brand_name'] ?? map['title'] ?? '')
            .toString(),
      );
    }
    if (value is String) {
      return CatalogBrand(name: value);
    }
    return const CatalogBrand(name: '');
  }
}

/// A single specification / attribute of a product variant.
class VariantAttribute {
  final String name;
  final String value;

  const VariantAttribute({required this.name, required this.value});

  factory VariantAttribute.fromJson(Map<String, dynamic> json) {
    final name =
        (json['attribute'] ??
                json['name'] ??
                json['attribute_name'] ??
                json['slug'] ??
                json['key'] ??
                '')
            .toString()
            .trim();
    final rawValue = (json['value'] ?? json['attribute_value'] ?? '')
        .toString();
    final unit =
        json['unit']?.toString() ??
        json['unit_symbol']?.toString() ??
        json['unit_code']?.toString() ??
        '';
    final value = '$rawValue $unit'.trim();
    return VariantAttribute(name: name, value: value);
  }

  static List<VariantAttribute> parseList(dynamic value) {
    final result = <VariantAttribute>[];
    if (value is List) {
      for (final item in value) {
        if (item is Map) {
          final attr = VariantAttribute.fromJson(
            Map<String, dynamic>.from(item),
          );
          if (attr.name.isNotEmpty && attr.value.isNotEmpty) result.add(attr);
        }
      }
    } else if (value is Map) {
      value.forEach((key, raw) {
        if (raw is Map) {
          final attr = VariantAttribute.fromJson({
            ...Map<String, dynamic>.from(raw),
            if (raw['name'] == null && raw['attribute'] == null)
              'name': key.toString(),
          });
          if (attr.name.isNotEmpty && attr.value.isNotEmpty) result.add(attr);
        } else if (raw != null) {
          final text = raw.toString().trim();
          if (text.isNotEmpty) {
            result.add(VariantAttribute(name: key.toString(), value: text));
          }
        }
      });
    }
    return result;
  }

  Map<String, String> get asMap => {name: value};
}

/// Aggregated search result for a single product variant.
///
/// The same variant can be offered by multiple sellers/branches; the search
/// endpoint collapses those stock lots into one card with aggregated pricing.
class VariantSearchResult {
  final String id;
  final int? rawId;
  final String? productId;
  final String title;
  final CatalogBrand? brand;
  final String? primaryPhoto;
  final double startingPrice;
  final double? maxPrice;
  final String currency;
  final int stocksCount;
  final int totalQuantity;
  final List<VariantAttribute> attributes;
  final String? description;
  final String? category;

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

  String get brandName => brand?.name ?? '';

  String get startingPriceLabel => formatCatalogMoney(startingPrice, currency);

  bool get hasPriceRange => maxPrice != null && maxPrice! > startingPrice;

  bool get inStock => stocksCount > 0 || totalQuantity > 0;

  factory VariantSearchResult.fromJson(Map<String, dynamic> json) {
    final rawId = _asInt(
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

    final price = _asDouble(
      json['starting_price'] ??
          json['min_price'] ??
          json['unit_price'] ??
          json['price'] ??
          0,
    );

    final maxPrice = _asDouble(
      json['max_price'] ?? json['maximum_price'] ?? json['highest_price'],
    );

    final attributes = VariantAttribute.parseList(
      json['attributes'] ?? json['specifications'] ?? json['attributes_map'],
    );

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
      primaryPhoto: _firstString(
        json['primary_photo'] ??
            json['image_path'] ??
            json['image'] ??
            json['imageUrl'] ??
            json['image_url'],
      ),
      startingPrice: price ?? 0,
      maxPrice: maxPrice,
      currency: (json['currency'] ?? json['currency_code'] ?? 'AFN').toString(),
      stocksCount:
          _asInt(
            json['stocks_count'] ??
                json['sellers_count'] ??
                json['stock_count'],
          ) ??
          0,
      totalQuantity:
          _asInt(json['total_quantity'] ?? json['available_quantity']) ?? 0,
      attributes: attributes,
      description: _firstString(json['description']),
      category: _firstString(json['category_name'] ?? json['category']),
    );
  }
}

/// Paginated wrapper for variant search results.
class VariantSearchPage {
  final bool success;
  final List<VariantSearchResult> items;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final String? message;

  const VariantSearchPage({
    required this.success,
    this.items = const [],
    this.currentPage = 1,
    this.lastPage = 1,
    this.perPage = 20,
    this.total = 0,
    this.message,
  });

  bool get hasMore => currentPage < lastPage;

  @override
  String toString() =>
      'VariantSearchPage(success: $success, total: $total, page: $currentPage/$lastPage, items: ${items.length})';
}

/// A seller/branch stock lot that offers a given variant.
class AvailableStock {
  final String stockId;
  final int? rawStockId;
  final String storeName;
  final String? storeSlug;
  final String? storeLogo;
  final String? branchName;
  final double unitPrice;
  final String currency;
  final int availableQuantity;
  final String? imageUrl;

  const AvailableStock({
    required this.stockId,
    this.rawStockId,
    required this.storeName,
    this.storeSlug,
    this.storeLogo,
    this.branchName,
    required this.unitPrice,
    this.currency = 'AFN',
    this.availableQuantity = 0,
    this.imageUrl,
  });

  String get priceLabel => formatCatalogMoney(unitPrice, currency);

  String get effectiveStoreName =>
      storeName.trim().isEmpty ? 'Layatanahi Store' : storeName.trim();

  factory AvailableStock.fromJson(Map<String, dynamic> json) {
    final rawStockId = _asInt(
      json['raw_stock_id'] ?? json['stock_id'] ?? json['id'],
    );
    final stockId =
        (json['stock_id'] ?? json['encoded_stock_id'] ?? rawStockId ?? '')
            .toString();

    return AvailableStock(
      stockId: stockId,
      rawStockId: rawStockId ?? decodeCatalogId(stockId),
      storeName:
          (json['store_name'] ??
                  json['business_name'] ??
                  json['seller_name'] ??
                  'Layatanahi Store')
              .toString(),
      storeSlug: _firstString(json['store_slug'] ?? json['business_slug']),
      storeLogo: _firstString(
        json['store_logo'] ??
            json['business_image'] ??
            json['seller_avatar_url'],
      ),
      branchName: _firstString(
        json['branch_name'] ??
            json['business_branch_name'] ??
            json['store_branch_name'],
      ),
      unitPrice: _asDouble(json['unit_price'] ?? json['price'] ?? 0) ?? 0,
      currency: (json['currency'] ?? json['currency_code'] ?? 'AFN').toString(),
      availableQuantity:
          _asInt(json['available_quantity'] ?? json['quantity'] ?? 0) ?? 0,
      imageUrl: _firstString(
        json['image_path'] ?? json['image'] ?? json['image_url'],
      ),
    );
  }

  /// Converts this stock lot into the app's cart-friendly [Product] model.
  Product toProduct({
    required String title,
    String brand = '',
    String? image,
    List<String> images = const [],
    String model = '',
    String category = '',
    String description = '',
    Map<String, String> attributes = const {},
    double? rating,
    int reviewsCount = 0,
  }) {
    final productImage = image ?? imageUrl;
    final cleanCategory = category.trim().toLowerCase() == 'general'
        ? ''
        : category.trim();
    return Product(
      id: stockId.isNotEmpty ? stockId : 'stock-${rawStockId ?? unitPrice}',
      name: title,
      model: model,
      sellerBusiness: effectiveStoreName,
      brand: brand,
      sellerAvatarUrl: storeLogo,
      price: priceLabel,
      imageUrl: productImage,
      images: images.isNotEmpty
          ? images
          : (productImage != null && productImage.isNotEmpty
                ? [productImage]
                : const []),
      category: cleanCategory,
      description: description,
      attributes: attributes,
      rating: rating,
      reviewsCount: reviewsCount,
      stockId: rawStockId,
      encodedStockId: stockId,
      availableQuantity: availableQuantity,
    );
  }
}

/// Review summary embedded in the variant details payload.
class VariantReviewSummary {
  final double averageRating;
  final int totalReviews;
  final List<Map<String, dynamic>> reviews;

  const VariantReviewSummary({
    this.averageRating = 0,
    this.totalReviews = 0,
    this.reviews = const [],
  });

  bool get hasReviews => totalReviews > 0 || reviews.isNotEmpty;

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
            _asDouble(map['average_rating'] ?? map['rating'] ?? 0) ?? 0,
        totalReviews:
            _asInt(map['total_reviews'] ?? map['reviews_count']) ??
            parsedList.length,
        reviews: parsedList,
      );
    }

    if (list is List) {
      final parsedList = list
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      double average = 0;
      if (parsedList.isNotEmpty) {
        average =
            parsedList
                .map((e) => _asDouble(e['rating']) ?? 0)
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
  final String id;
  final int? rawId;
  final String? productId;
  final String title;
  final CatalogBrand? brand;
  final List<String> photos;
  final List<VariantAttribute> specifications;
  final VariantReviewSummary reviews;
  final List<AvailableStock> availableStocks;
  final String currency;
  final double startingPrice;
  final double? maxPrice;
  final String? description;
  final String? category;
  final int totalQuantity;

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

  String get brandName => brand?.name ?? '';

  String get startingPriceLabel => formatCatalogMoney(startingPrice, currency);

  int get stocksCount => availableStocks.length;

  Map<String, String> get specificationsMap => {
    for (final spec in specifications) spec.name: spec.value,
  };

  factory VariantDetails.fromJson(Map<String, dynamic> json) {
    final rawId = _asInt(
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
          final url = _firstString(
            item['url'] ?? item['image_path'] ?? item['path'] ?? item['image'],
          );
          if (url != null) photos.add(url);
        } else if (item != null) {
          final url = _firstString(item);
          if (url != null) photos.add(url);
        }
      }
    }
    if (photos.isEmpty) {
      final primary = _firstString(
        json['primary_photo'] ??
            json['image_path'] ??
            json['image'] ??
            json['imageUrl'],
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
        _asDouble(
          json['starting_price'] ??
              json['min_price'] ??
              json['unit_price'] ??
              json['price'] ??
              (stocks.isEmpty ? 0 : stocks.first.unitPrice),
        ) ??
        0;

    final maxPrice =
        _asDouble(json['max_price'] ?? json['maximum_price']) ??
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
      description: _firstString(json['description']),
      category: _firstString(json['category_name'] ?? json['category']),
      totalQuantity:
          _asInt(json['total_quantity']) ??
          stocks.fold<int>(0, (sum, stock) => sum + stock.availableQuantity),
    );
  }
}

/// Result wrapper for the variant details endpoint.
class VariantDetailsResult {
  final bool success;
  final VariantDetails? details;
  final String? message;

  const VariantDetailsResult({
    required this.success,
    this.details,
    this.message,
  });
}
