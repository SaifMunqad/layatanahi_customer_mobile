/// @docImport 'package:layatanahi_mobile/layouts/variant_details_page.dart';
library;

import 'package:layatanahi_mobile/models/catalog.dart';
import 'package:layatanahi_mobile/models/product.dart';

/// Extracts a clean image URL when a backend path has a duplicated prefix.
String? cleanAiImageUrl(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  final idxHttps = raw.indexOf('https://');
  if (idxHttps > 0) return raw.substring(idxHttps);
  final idxHttp = raw.indexOf('http://', 7);
  if (idxHttp > 0) return raw.substring(idxHttp);
  return raw;
}

/// Extracts a non-empty string label from a raw JSON scalar or object map.
String? parseAiNamedValue(dynamic raw) {
  if (raw == null) return null;
  if (raw is Map) {
    final name = raw['name'] ?? raw['title'] ?? raw['label'];
    return name?.toString();
  }
  final str = raw.toString().trim();
  return str.isEmpty ? null : str;
}

/// Hydrated product card model returned by batch card resolution or inline AI results.
class HydratedProductCard {
  /// Product or stock identifier.
  final int id;

  /// Display title of the product.
  final String name;

  /// Brand name, if available.
  final String? brand;

  /// Category name, if available.
  final String? category;

  /// Variant or model identifier label.
  final String? model;

  /// Numeric selling price.
  final num price;

  /// Currency code for [price] (defaults to `'AFN'`).
  final String currency;

  /// Whether stock is currently available.
  final bool available;

  /// Branch names carrying this product.
  final List<String> branches;

  /// Primary image URL for the product.
  final String? imageUrl;

  /// Web or deep-link URL for the product.
  final String? url;

  /// Numeric variant ID, when provided.
  final int? variantId;

  /// Encoded variant ID, when provided.
  final String? encodedVariantId;

  /// Number of stock listings across branches.
  final int? stocksCount;

  /// Aggregate available quantity across branches.
  final int? totalQuantity;

  /// Parsed variant specification attributes.
  final List<VariantAttribute> attributes;

  /// Creates a [HydratedProductCard].
  const HydratedProductCard({
    required this.id,
    required this.name,
    this.brand,
    this.category,
    this.model,
    required this.price,
    this.currency = 'AFN',
    this.available = true,
    this.branches = const [],
    this.imageUrl,
    this.url,
    this.variantId,
    this.encodedVariantId,
    this.stocksCount,
    this.totalQuantity,
    this.attributes = const [],
  });

  /// Identifier accepted by [VariantDetailsPage].
  ///
  /// Prefers an explicit variant field from the API and falls back to the
  /// variant segment of [url] (for example, `/discover/products/variant/MTE`).
  String? get variantIdentifier {
    final encoded = encodedVariantId?.trim();
    if (encoded != null && encoded.isNotEmpty) return encoded;
    if (variantId != null && variantId! > 0) return variantId.toString();
    return variantIdFromUrl(url);
  }

  /// Extracts the variant identifier from a relative or absolute [rawUrl].
  static String? variantIdFromUrl(String? rawUrl) {
    if (rawUrl == null || rawUrl.trim().isEmpty) return null;
    final trimmed = rawUrl.trim();
    final path = Uri.tryParse(trimmed)?.path ?? trimmed;
    final segments = path.split('/').where((s) => s.isNotEmpty).toList();
    for (var i = 0; i < segments.length - 1; i++) {
      if (segments[i] == 'variant' || segments[i] == 'variants') {
        return segments[i + 1];
      }
    }
    return null;
  }

  /// Cleans a potentially prefixed image URL string.
  static String? cleanImageUrl(String? raw) => cleanAiImageUrl(raw);

  /// Parses a [HydratedProductCard] from JSON.
  factory HydratedProductCard.fromJson(Map<String, dynamic> json) {
    final rawBranches = json['branches'];
    final branchList = <String>[];
    if (rawBranches is List) {
      for (final b in rawBranches) {
        if (b is Map) {
          final bName = b['name'] ?? b['branch_name'];
          if (bName != null) branchList.add(bName.toString());
        } else if (b != null) {
          branchList.add(b.toString());
        }
      }
    }

    final rawPrice =
        json['price'] ?? json['unit_price'] ?? json['starting_price'] ?? 0;
    final numPrice =
        rawPrice is num ? rawPrice : num.tryParse(rawPrice.toString()) ?? 0;

    final rawVariantId =
        json['variant_id'] ?? json['product_variant_id'] ?? json['raw_variant_id'];
    final parsedVariantId = rawVariantId is num
        ? rawVariantId.toInt()
        : int.tryParse(rawVariantId?.toString() ?? '');

    final rawStockCount = json['stocks_count'] ?? json['sellers_count'];
    final parsedStockCount = rawStockCount is num
        ? rawStockCount.toInt()
        : int.tryParse(rawStockCount?.toString() ?? '');

    final rawTotalQuantity =
        json['total_quantity'] ?? json['available_quantity'];
    final parsedTotalQuantity = rawTotalQuantity is num
        ? rawTotalQuantity.toInt()
        : int.tryParse(rawTotalQuantity?.toString() ?? '');

    final availFlag = json['available'] ?? json['in_stock'];
    final isAvailable = availFlag == true ||
        availFlag == 1 ||
        availFlag?.toString().toLowerCase() == 'true' ||
        (parsedTotalQuantity != null && parsedTotalQuantity > 0);

    return HydratedProductCard(
      id: json['id'] is num
          ? (json['id'] as num).toInt()
          : (json['stock_id'] is num
              ? (json['stock_id'] as num).toInt()
              : int.tryParse(
                    json['id']?.toString() ?? json['stock_id']?.toString() ?? '',
                  ) ??
                  0),
      name: (json['name'] ??
              json['product_name'] ??
              json['title'] ??
              'Product')
          .toString(),
      brand: parseAiNamedValue(json['brand']) ??
          parseAiNamedValue(json['brand_name']),
      category: parseAiNamedValue(json['category']) ??
          parseAiNamedValue(json['category_name']),
      model:
          json['model']?.toString() ?? json['product_variant_model']?.toString(),
      price: numPrice,
      currency:
          (json['currency'] ?? json['currency_code'] ?? 'AFN').toString(),
      available: isAvailable,
      branches: branchList,
      imageUrl: cleanAiImageUrl(
        json['image_url']?.toString() ??
            json['primary_photo']?.toString() ??
            json['image_path']?.toString() ??
            json['image']?.toString(),
      ),
      url: json['url']?.toString(),
      variantId: parsedVariantId,
      encodedVariantId: json['encoded_variant_id']?.toString(),
      stocksCount: parsedStockCount ??
          (branchList.isNotEmpty ? branchList.length : null),
      totalQuantity: parsedTotalQuantity,
      attributes: VariantAttribute.parseList(
        json['attributes'] ?? json['specifications'] ?? json['attributes_map'],
      ),
    );
  }

  /// Converts this hydrated card into a core [Product] for storefront widgets.
  Product toProduct() {
    final formattedPrice = price.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]},',
        );

    return Product(
      id: id.toString(),
      name: name,
      model: model ?? '',
      sellerBusiness:
          branches.isNotEmpty ? branches.first : 'Layatanahi Store',
      brand: brand ?? '',
      price: '$formattedPrice $currency',
      imageUrl: imageUrl,
      category: category ?? 'Electronics',
      description: '',
      stockId: id,
      encodedStockId: id.toString(),
      availableQuantity: totalQuantity ?? (available ? 10 : 0),
    );
  }
}
