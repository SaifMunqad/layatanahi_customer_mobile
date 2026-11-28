import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

/// Parsed live product payload returned from `/v1/customer/products/{id}`.
class ProductLiveDetailsResult {
  /// Updated product instance merged with live server fields.
  final Product product;

  /// Live customer reviews returned by the endpoint.
  final List<Map<String, dynamic>> reviews;

  /// Live product/stock specification attributes map.
  final Map<String, String> attributes;

  /// Creates a [ProductLiveDetailsResult].
  const ProductLiveDetailsResult({
    required this.product,
    required this.reviews,
    required this.attributes,
  });
}

/// Fetches live product specifications, gallery photos, and reviews for [current].
///
/// Calls `GET /v1/customer/products/view/{stock_id}` (falling back to
/// `/v1/customer/products/{id}` if needed). Returns `null` if no stock
/// identifier is available or the request fails.
Future<ProductLiveDetailsResult?> fetchProductLiveDetails(
  Product current,
) async {
  final viewIdentifier = current.stockId?.toString() ??
      (current.encodedStockId?.isNotEmpty == true
          ? current.encodedStockId
          : null);
  final fallbackIdentifier = current.encodedStockId?.isNotEmpty == true
      ? current.encodedStockId!
      : current.stockId?.toString();

  if (viewIdentifier == null &&
      (fallbackIdentifier == null || fallbackIdentifier.isEmpty)) {
    return null;
  }

  try {
    final encodedView = Uri.encodeComponent(viewIdentifier ?? fallbackIdentifier!);
    var res = await ApiService.instance.get(
      '/v1/customer/products/view/$encodedView',
    );
    if (!res.isSuccess && fallbackIdentifier != null && fallbackIdentifier.isNotEmpty) {
      final encodedFallback = Uri.encodeComponent(fallbackIdentifier);
      res = await ApiService.instance.get(
        '/v1/customer/products/$encodedFallback',
      );
    }
    if (!res.isSuccess || res.data is! Map) return null;

    final data = res.data['data'] as Map<String, dynamic>? ?? {};
    final stock =
        data['stock'] as Map<String, dynamic>? ??
        data['product'] as Map<String, dynamic>? ??
        {};

    final liveReviews = data['reviews'] is List
        ? (data['reviews'] as List).whereType<Map<String, dynamic>>().toList()
        : const <Map<String, dynamic>>[];

    final parsedAttrs = _parseLiveAttributes(data, stock);
    final effectiveAttrs = parsedAttrs.isNotEmpty
        ? parsedAttrs
        : current.attributes;

    var liveImages = <String>[];
    if (data['images'] is List) {
      liveImages = (data['images'] as List)
          .map((e) => ApiConfig.resolvePublicUrl(e.toString()))
          .where((e) => e.isNotEmpty)
          .toList();
    } else if (stock['images'] is List) {
      liveImages = (stock['images'] as List)
          .map((e) => ApiConfig.resolvePublicUrl(e.toString()))
          .where((e) => e.isNotEmpty)
          .toList();
    }

    final sellerSource = data['seller_source'] is Map
        ? Map<String, dynamic>.from(data['seller_source'] as Map)
        : null;

    Product updated = current;
    if (stock.isNotEmpty) {
      final liveProd = Product.fromServerJson({
        ...stock,
        if (sellerSource != null) ...{
          'business_id': stock['business_id'] ?? sellerSource['business_id'],
          'business_name':
              stock['business_name'] ?? sellerSource['business_name'],
          'business_image':
              stock['business_image'] ?? sellerSource['business_image'],
        },
      });
      updated = current.copyWith(
        name: liveProd.name.isNotEmpty ? liveProd.name : null,
        model: liveProd.model.isNotEmpty ? liveProd.model : null,
        sellerBusiness: liveProd.sellerBusiness.isNotEmpty
            ? liveProd.sellerBusiness
            : null,
        branchName: liveProd.branchName,
        businessId: liveProd.businessId,
        brand: liveProd.brand.isNotEmpty ? liveProd.brand : null,
        sellerAvatarUrl: liveProd.sellerAvatarUrl,
        price: liveProd.price.isNotEmpty ? liveProd.price : null,
        oldPrice: liveProd.oldPrice,
        imageUrl: liveProd.imageUrl,
        images: liveImages.isNotEmpty
            ? liveImages
            : (liveProd.images.isNotEmpty ? liveProd.images : null),
        category: liveProd.category.isNotEmpty ? liveProd.category : null,
        description: liveProd.description.isNotEmpty
            ? liveProd.description
            : null,
        rating: liveProd.rating,
        reviewsCount: liveReviews.isNotEmpty ? liveReviews.length : null,
        stockId: liveProd.stockId,
        encodedStockId: liveProd.encodedStockId,
        availableQuantity: liveProd.availableQuantity,
        attributes: parsedAttrs.isNotEmpty ? parsedAttrs : null,
      );
    } else if (parsedAttrs.isNotEmpty) {
      updated = current.copyWith(attributes: parsedAttrs);
    }

    return ProductLiveDetailsResult(
      product: updated,
      reviews: liveReviews,
      attributes: effectiveAttrs,
    );
  } catch (_) {
    return null;
  }
}

/// Fetches other variants and same-business products for [current].
Future<({List<Product> otherVariants, List<Product> sameSellerProducts})?>
fetchRelatedProducts(Product current) async {
  final identifiers = <String>{
    if (current.encodedStockId?.isNotEmpty == true) current.encodedStockId!,
    if (current.stockId != null) current.stockId.toString(),
  };
  if (identifiers.isEmpty) return null;

  try {
    ApiResponse? response;
    for (final identifier in identifiers) {
      response = await ApiService.instance.get(
        '/v1/customer/products/$identifier/same-seller',
      );
      if (response.isSuccess) break;
    }
    if (response == null || !response.isSuccess || response.data is! Map) {
      return null;
    }
    final payload = response.data['data'];
    if (payload is! Map) return null;

    return (
      otherVariants: _productsFromResponse(payload['other_variants']),
      sameSellerProducts: _productsFromResponse(
        payload['same_business_products'],
      ),
    );
  } catch (_) {
    return null;
  }
}

Map<String, String> _parseLiveAttributes(
  Map<String, dynamic> data,
  Map<String, dynamic> stock,
) {
  final parsedAttrs = <String, String>{};

  void addFromMap(Map rawMap) {
    rawMap.forEach((k, v) {
      if (v is Map) {
        final aName =
            v['attribute_name']?.toString() ??
            v['name']?.toString() ??
            k.toString();
        final rawVal = v['value']?.toString() ?? '';
        final rawUnit = _pickUnit(v['unit_symbol'], v['unit']);
        final aVal = '$rawVal $rawUnit'.trim();
        if (aName.isNotEmpty && aVal.isNotEmpty) {
          parsedAttrs[aName] = aVal;
        }
      } else if (v != null) {
        parsedAttrs[k.toString()] = v.toString();
      }
    });
  }

  if (data['attributes_map'] is Map) {
    addFromMap(data['attributes_map'] as Map);
  }
  if (data['attributes'] is List) {
    for (final attr in data['attributes']) {
      if (attr is Map) {
        final aName =
            attr['name']?.toString() ??
            attr['attribute_name']?.toString() ??
            attr['slug']?.toString() ??
            '';
        final rawVal = attr['value']?.toString() ?? '';
        final rawUnit = _pickUnit(attr['unit'], attr['unit_symbol']);
        final aVal = '$rawVal $rawUnit'.trim();
        if (aName.isNotEmpty && aVal.isNotEmpty) {
          parsedAttrs[aName] = aVal;
        }
      }
    }
  }
  if (parsedAttrs.isEmpty && stock['attributes_map'] is Map) {
    addFromMap(stock['attributes_map'] as Map);
  }
  return parsedAttrs;
}

String _pickUnit(dynamic primary, dynamic fallback) {
  if (primary != null && primary.toString() != 'null') {
    return primary.toString();
  }
  if (fallback != null && fallback.toString() != 'null') {
    return fallback.toString();
  }
  return '';
}

List<Product> _productsFromResponse(dynamic value) {
  if (value is! List) return const [];
  return value.whereType<Map>().map((item) {
    final json = Map<String, dynamic>.from(item);
    final seller = json['seller'];
    if (seller is Map) {
      json['business_name'] ??=
          seller['business_name'] ?? seller['name'] ?? seller['branch_name'];
      json['business_image'] ??= seller['image'];
    }
    final rawImg = json['image_path'] ?? json['image'] ?? json['imageUrl'];
    if (rawImg != null && rawImg.toString().isNotEmpty) {
      json['image_path'] = _relatedImageUrl(rawImg.toString());
    }
    return Product.fromServerJson(json);
  }).toList();
}

String? _relatedImageUrl(String? path) =>
    ApiConfig.resolveImageUrl(path);

/// Partitions cached [sourceProducts] into similar, other, and fallback seller lists.
({List<Product> similar, List<Product> other, List<Product> sellerFallback})
partitionRelatedCatalogProducts({
  required Product current,
  required List<Product> sourceProducts,
}) {
  final hasSpecificCategory =
      current.category.isNotEmpty &&
      current.category.toLowerCase() != 'general';
  final similar = hasSpecificCategory
      ? sourceProducts
            .where((p) => p.id != current.id && p.category == current.category)
            .toList()
      : <Product>[];
  final other = sourceProducts
      .where(
        (p) =>
            p.id != current.id &&
            (!hasSpecificCategory || p.category != current.category),
      )
      .take(6)
      .toList();
  final sellerFallback = sourceProducts.where((p) {
    if (p.id == current.id) return false;
    final s1 = p.sellerBusiness.toLowerCase().trim();
    final s2 = current.sellerBusiness.toLowerCase().trim();
    return s1.isNotEmpty &&
        s2.isNotEmpty &&
        (s1 == s2 || s1.contains(s2) || s2.contains(s1));
  }).toList();
  return (similar: similar, other: other, sellerFallback: sellerFallback);
}
