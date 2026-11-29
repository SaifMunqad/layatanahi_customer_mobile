import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/models/product_json_helpers.dart';
import 'package:layatanahi_mobile/services/api/api_models.dart';

export 'package:layatanahi_mobile/models/cart_item.dart';

/// Product catalog item displayed across storefront grids and detail pages.
class Product {
  /// Unique product or stock identifier.
  final String id;

  /// Display title of the product.
  final String name;

  /// Variant or hardware model label.
  final String model;

  /// Name of the business selling this item.
  final String sellerBusiness;

  /// Optional branch name fulfilling this item.
  final String? branchName;

  /// Optional identifier of the selling business.
  final String? businessId;

  /// Brand name associated with the product.
  final String brand;

  /// Optional avatar URL for the selling business.
  final String? sellerAvatarUrl;

  /// Formatted current selling price (for example, `'1,500 AFN'`).
  final String price;

  /// Optional formatted original price shown with a strikethrough.
  final String? oldPrice;

  /// Primary product thumbnail image URL.
  final String? imageUrl;

  /// Gallery image URLs for the product detail view.
  final List<String> images;

  /// Fallback icon shown when no image URL is available or loading fails.
  final IconData fallbackIcon;

  /// Average customer rating when available.
  final double? rating;

  /// Total number of customer reviews.
  final int reviewsCount;

  /// Category label for the product.
  final String category;

  /// Detailed product description text.
  final String description;

  /// Key-value specification attributes (for example, color or storage).
  final Map<String, String> attributes;

  /// Numeric stock record identifier used by cart and checkout APIs.
  final int? stockId;

  /// Encoded stock identifier used by server endpoints.
  final String? encodedStockId;

  /// Remaining available stock quantity, if known.
  final int? availableQuantity;

  /// Creates a [Product] catalog item.
  const Product({
    required this.id,
    required this.name,
    required this.model,
    required this.sellerBusiness,
    this.branchName,
    this.businessId,
    this.brand = '',
    this.sellerAvatarUrl,
    required this.price,
    this.oldPrice,
    this.imageUrl,
    this.images = const [],
    this.fallbackIcon = Icons.inventory_2_rounded,
    this.rating,
    this.reviewsCount = 0,
    this.category = 'Electronics',
    this.description = '',
    this.attributes = const {},
    this.stockId,
    this.encodedStockId,
    this.availableQuantity,
  });

  /// Returns all image URLs for galleries and media selectors.
  List<String> get allImages {
    if (images.isNotEmpty) return images;
    if (imageUrl != null && imageUrl!.isNotEmpty) return [imageUrl!];
    return const [];
  }

  /// Parses the numeric portion of [price] for subtotal calculations.
  double get numericPrice {
    final clean = price.replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(clean) ?? 0.0;
  }

  /// Parses a [Product] from a backend JSON payload.
  factory Product.fromServerJson(Map<String, dynamic> json) {
    final currency = json['currency_code']?.toString() ?? 'AFN';
    final rawPrice = json['unit_price'] ?? json['price'];
    final priceStr = '${formatProductPriceValue(rawPrice)} $currency';

    final rawOldPrice =
        json['old_unit_price'] ?? json['compare_unit_price'] ?? json['oldPrice'];
    final oldPriceStr = rawOldPrice != null
        ? '${formatProductPriceValue(rawOldPrice)} $currency'
        : null;

    final rawImg = json['image_path']?.toString() ??
        json['image']?.toString() ??
        json['imageUrl']?.toString();
    final resolvedImg = ApiConfig.resolveImageUrl(rawImg);
    var imgList = <String>[];
    if (json['images'] is List) {
      imgList = (json['images'] as List)
          .map((e) => ApiConfig.resolvePublicUrl(e.toString()))
          .where((e) => e.isNotEmpty)
          .toList();
    } else if (resolvedImg != null && resolvedImg.isNotEmpty) {
      imgList = [resolvedImg];
    }

    final stockIdVal = json['stock_id'] is num
        ? (json['stock_id'] as num).toInt()
        : (json['id'] is num
            ? (json['id'] as num).toInt()
            : int.tryParse(
                json['stock_id']?.toString() ?? json['id']?.toString() ?? '',
              ));
    final encodedStockIdVal =
        json['encoded_stock_id']?.toString() ?? (stockIdVal?.toString() ?? '');
    final qty = json['available_quantity'] is num
        ? (json['available_quantity'] as num).toInt()
        : int.tryParse(json['available_quantity']?.toString() ?? '');

    final attrMap = parseProductAttributes(json);

    final nestedBusiness =
        json['business'] is Map ? json['business'] as Map : null;
    final nestedSeller = json['seller'] is Map ? json['seller'] as Map : null;
    final resolvedBusinessId = (json['business_id'] ??
            nestedBusiness?['id'] ??
            nestedSeller?['business_id'] ??
            nestedSeller?['id'])
        ?.toString();
    final resolvedBranchName = (json['business_branch_name'] ??
            json['branch_name'] ??
            nestedSeller?['branch_name'])
        ?.toString()
        .trim();
    final resolvedBusinessName = (json['business_name'] ??
            nestedBusiness?['name'] ??
            nestedBusiness?['business_name'] ??
            nestedSeller?['business_name'] ??
            nestedSeller?['name'] ??
            json['sellerBusiness'] ??
            json['business_branch_name'] ??
            'Layatanahi Store')
        .toString()
        .trim();
    final rawCategory =
        (json['category_name'] ?? json['category'] ?? '').toString().trim();
    final resolvedCategory =
        rawCategory.toLowerCase() == 'general' ? '' : rawCategory;

    final rawSellerAvatar = (json['business_image'] ??
            nestedBusiness?['image'] ??
            nestedBusiness?['logo'] ??
            nestedSeller?['image'] ??
            json['sellerAvatarUrl'])
        ?.toString();

    return Product(
      id: (json['id'] ?? json['stock_id'] ?? json['product_variant_id'] ?? '')
          .toString(),
      name: (json['product_name'] ?? json['name'] ?? 'Product').toString(),
      model: (json['product_variant_model'] ??
              json['product_model'] ??
              json['model'] ??
              '')
          .toString(),
      sellerBusiness: resolvedBusinessName.isNotEmpty
          ? resolvedBusinessName
          : 'Layatanahi Store',
      branchName: resolvedBranchName != null && resolvedBranchName.isNotEmpty
          ? resolvedBranchName
          : null,
      businessId: resolvedBusinessId != null && resolvedBusinessId.isNotEmpty
          ? resolvedBusinessId
          : null,
      brand: (json['brand_name'] ?? json['brand'] ?? '').toString(),
      sellerAvatarUrl: ApiConfig.resolveImageUrl(rawSellerAvatar),
      price: priceStr,
      oldPrice: oldPriceStr,
      imageUrl: resolvedImg ?? (imgList.isNotEmpty ? imgList.first : null),
      images: imgList,
      category: resolvedCategory,
      description: (json['description'] ?? '').toString(),
      rating: json['rating'] != null
          ? (json['rating'] as num).toDouble()
          : 4.8,
      reviewsCount: json['reviews_count'] != null
          ? (json['reviews_count'] as num).toInt()
          : (json['reviewsCount'] != null
              ? (json['reviewsCount'] as num).toInt()
              : 14),
      stockId: stockIdVal,
      encodedStockId: encodedStockIdVal,
      availableQuantity: qty,
      attributes: attrMap,
    );
  }

  /// Returns a copy of this product with updated fields.
  Product copyWith({
    String? id,
    String? name,
    String? model,
    String? sellerBusiness,
    String? branchName,
    String? businessId,
    String? brand,
    String? sellerAvatarUrl,
    String? price,
    String? oldPrice,
    String? imageUrl,
    List<String>? images,
    IconData? fallbackIcon,
    double? rating,
    int? reviewsCount,
    String? category,
    String? description,
    Map<String, String>? attributes,
    int? stockId,
    String? encodedStockId,
    int? availableQuantity,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      model: model ?? this.model,
      sellerBusiness: sellerBusiness ?? this.sellerBusiness,
      branchName: branchName ?? this.branchName,
      businessId: businessId ?? this.businessId,
      brand: brand ?? this.brand,
      sellerAvatarUrl: sellerAvatarUrl ?? this.sellerAvatarUrl,
      price: price ?? this.price,
      oldPrice: oldPrice ?? this.oldPrice,
      imageUrl: imageUrl ?? this.imageUrl,
      images: images ?? this.images,
      fallbackIcon: fallbackIcon ?? this.fallbackIcon,
      rating: rating ?? this.rating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      category: category ?? this.category,
      description: description ?? this.description,
      attributes: attributes ?? this.attributes,
      stockId: stockId ?? this.stockId,
      encodedStockId: encodedStockId ?? this.encodedStockId,
      availableQuantity: availableQuantity ?? this.availableQuantity,
    );
  }

  /// Serializes this product to a map for caching or transfer.
  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'model': model,
        'sellerBusiness': sellerBusiness,
        'branchName': branchName,
        'businessId': businessId,
        'brand': brand,
        'sellerAvatarUrl': sellerAvatarUrl,
        'price': price,
        'oldPrice': oldPrice,
        'imageUrl': imageUrl,
        'images': images,
        'category': category,
        'description': description,
        'attributes': attributes,
        'rating': rating,
        'reviewsCount': reviewsCount,
        'stock_id': stockId,
        'encoded_stock_id': encodedStockId,
        'available_quantity': availableQuantity,
      };

  /// Reconstructs a [Product] from a JSON cache envelope produced by [toMap].
  factory Product.fromCacheJson(Map<String, dynamic> map) {
    var imgList = <String>[];
    if (map['images'] is List) {
      imgList = (map['images'] as List)
          .map((e) => ApiConfig.resolvePublicUrl(e.toString()))
          .where((e) => e.isNotEmpty)
          .toList();
    } else if (map['images_json'] != null) {
      try {
        final decoded = jsonDecode(map['images_json'].toString());
        if (decoded is List) {
          imgList = decoded
              .map((e) => ApiConfig.resolvePublicUrl(e.toString()))
              .where((e) => e.isNotEmpty)
              .toList();
        }
      } catch (_) {}
    }

    final attrMap = <String, String>{};
    if (map['attributes'] is Map) {
      (map['attributes'] as Map).forEach((k, v) {
        if (v != null) attrMap[k.toString()] = v.toString();
      });
    } else if (map['attributes_json'] != null) {
      try {
        final decoded = jsonDecode(map['attributes_json'].toString());
        if (decoded is Map) {
          decoded.forEach((k, v) {
            if (v != null) attrMap[k.toString()] = v.toString();
          });
        }
      } catch (_) {}
    }

    final rawCat = (map['category'] ?? '').toString().trim();
    return Product(
      id: (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      model: (map['model'] ?? '').toString(),
      sellerBusiness:
          (map['sellerBusiness'] ?? map['seller_business'] ?? '').toString(),
      branchName: (map['branchName'] ?? map['branch_name'])?.toString(),
      businessId: (map['businessId'] ?? map['business_id'])?.toString(),
      brand: (map['brand'] ?? '').toString(),
      sellerAvatarUrl: ApiConfig.resolveImageUrl(
        (map['sellerAvatarUrl'] ?? map['seller_avatar_url'])?.toString(),
      ),
      price: (map['price'] ?? '0 AFN').toString(),
      oldPrice: (map['oldPrice'] ?? map['old_price'])?.toString(),
      imageUrl: ApiConfig.resolveImageUrl(
        (map['imageUrl'] ?? map['image_url'])?.toString(),
      ),
      images: imgList,
      category: rawCat.toLowerCase() == 'general' ? '' : rawCat,
      description: (map['description'] ?? '').toString(),
      rating: (map['rating'] as num?)?.toDouble(),
      reviewsCount:
          ((map['reviewsCount'] ?? map['reviews_count']) as num?)?.toInt() ?? 0,
      stockId: map['stock_id'] is num
          ? (map['stock_id'] as num).toInt()
          : int.tryParse(map['stock_id']?.toString() ?? ''),
      encodedStockId: map['encoded_stock_id']?.toString(),
      availableQuantity: map['available_quantity'] is num
          ? (map['available_quantity'] as num).toInt()
          : int.tryParse(map['available_quantity']?.toString() ?? ''),
      attributes: attrMap,
    );
  }

  /// Reconstructs a [Product] from a SQLite database row.
  factory Product.fromDbMap(Map<String, dynamic> map) =>
      Product.fromCacheJson(map);

  /// Empty placeholder list; all product data originates from server endpoints.
  static const List<Product> sampleProducts = [];
}
