import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_avatar.dart';
import 'package:layatanahi_mobile/components/product_image_thumbnail.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/business_detail_page.dart';
import 'package:layatanahi_mobile/layouts/rtl_slide_route.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';

/// Data model representing a product in Layatanahi.
class Product {
  final String id;
  final String name;
  final String model;
  final String sellerBusiness;
  final String? businessId;
  final String brand;
  final String? sellerAvatarUrl;
  final String price;
  final String? oldPrice;
  final String? imageUrl;
  final List<String> images;
  final IconData fallbackIcon;
  final double? rating;
  final int reviewsCount;
  final String category;
  final String description;
  final Map<String, String> attributes;
  final int? stockId;
  final String? encodedStockId;
  final int? availableQuantity;

  const Product({
    required this.id,
    required this.name,
    required this.model,
    required this.sellerBusiness,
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

  /// Returns the complete list of images for gallery and selectors
  List<String> get allImages {
    if (images.isNotEmpty) return images;
    if (imageUrl != null && imageUrl!.isNotEmpty) return [imageUrl!];
    return const [];
  }

  /// Parse numeric value of price for calculations
  double get numericPrice {
    final clean = price.replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(clean) ?? 0.0;
  }

  static String _formatPriceValue(dynamic val) {
    if (val == null) return '0';
    if (val is String && val.contains(RegExp(r'[A-Za-z]'))) return val;
    final numVal = num.tryParse(val.toString().replaceAll(',', '')) ?? 0;
    return numVal.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]},',
        );
  }

  factory Product.fromServerJson(Map<String, dynamic> json) {
    final currency = json['currency_code']?.toString() ?? 'AFN';
    final rawPrice = json['unit_price'] ?? json['price'];
    final priceStr = '${_formatPriceValue(rawPrice)} $currency';

    final rawOldPrice = json['old_unit_price'] ?? json['compare_unit_price'] ?? json['oldPrice'];
    final oldPriceStr = rawOldPrice != null ? '${_formatPriceValue(rawOldPrice)} $currency' : null;

    final img = json['image_path']?.toString() ?? json['image']?.toString() ?? json['imageUrl']?.toString();
    List<String> imgList = [];
    if (json['images'] is List) {
      imgList = (json['images'] as List).map((e) => e.toString()).toList();
    } else if (img != null && img.isNotEmpty) {
      imgList = [img];
    }

    final stockIdVal = json['stock_id'] is num
        ? (json['stock_id'] as num).toInt()
        : (json['id'] is num ? (json['id'] as num).toInt() : int.tryParse(json['stock_id']?.toString() ?? json['id']?.toString() ?? ''));
    final encodedStockIdVal = json['encoded_stock_id']?.toString() ?? (stockIdVal?.toString() ?? '');
    final qty = json['available_quantity'] is num
        ? (json['available_quantity'] as num).toInt()
        : int.tryParse(json['available_quantity']?.toString() ?? '');

    // Parse attributes map if present
    Map<String, String> attrMap = {};
    if (json['attributes_map'] is Map) {
      (json['attributes_map'] as Map).forEach((k, v) {
        if (v is Map) {
          final aName = v['attribute_name']?.toString() ?? v['name']?.toString() ?? k.toString();
          final rawVal = v['value']?.toString() ?? '';
          final rawUnit = (v['unit_symbol'] != null && v['unit_symbol'].toString() != 'null')
              ? v['unit_symbol'].toString()
              : ((v['unit'] != null && v['unit'].toString() != 'null') ? v['unit'].toString() : '');
          final aVal = '$rawVal $rawUnit'.trim();
          if (aName.isNotEmpty && aVal.isNotEmpty) {
            attrMap[aName] = aVal;
          }
        } else if (v != null) {
          attrMap[k.toString()] = v.toString();
        }
      });
    }

    if (json['attributes'] is List) {
      for (final attr in json['attributes']) {
        if (attr is Map) {
          final aName = attr['name']?.toString() ?? attr['attribute_name']?.toString() ?? attr['slug']?.toString() ?? '';
          final rawVal = attr['value']?.toString() ?? '';
          final rawUnit = (attr['unit'] != null && attr['unit'].toString() != 'null')
              ? attr['unit'].toString()
              : ((attr['unit_symbol'] != null && attr['unit_symbol'].toString() != 'null')
                  ? attr['unit_symbol'].toString()
                  : '');
          final aVal = '$rawVal $rawUnit'.trim();
          if (aName.isNotEmpty && aVal.isNotEmpty) {
            attrMap[aName] = aVal;
          }
        }
      }
    } else if (json['attributes'] is Map) {
      json['attributes'].forEach((k, v) {
        if (v != null) attrMap[k.toString()] = v.toString();
      });
    }

    final nestedBusiness = json['business'] is Map ? json['business'] as Map : null;
    final nestedSeller = json['seller'] is Map ? json['seller'] as Map : null;
    final resolvedBusinessId = (json['business_id'] ??
            nestedBusiness?['id'] ??
            nestedSeller?['business_id'] ??
            nestedSeller?['id'])
        ?.toString();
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
    final rawCategory = (json['category_name'] ?? json['category'] ?? '').toString().trim();
    final resolvedCategory = rawCategory.toLowerCase() == 'general' ? '' : rawCategory;

    return Product(
      id: (json['id'] ?? json['stock_id'] ?? json['product_variant_id'] ?? '').toString(),
      name: (json['product_name'] ?? json['name'] ?? 'Product').toString(),
      model: (json['product_variant_model'] ?? json['product_model'] ?? json['model'] ?? '').toString(),
      sellerBusiness: resolvedBusinessName.isNotEmpty ? resolvedBusinessName : 'Layatanahi Store',
      businessId: resolvedBusinessId != null && resolvedBusinessId.isNotEmpty ? resolvedBusinessId : null,
      brand: (json['brand_name'] ?? json['brand'] ?? '').toString(),
      sellerAvatarUrl: (json['business_image'] ??
              nestedBusiness?['image'] ??
              nestedBusiness?['logo'] ??
              nestedSeller?['image'] ??
              json['sellerAvatarUrl'])
          ?.toString(),
      price: priceStr,
      oldPrice: oldPriceStr,
      imageUrl: img,
      images: imgList,
      category: resolvedCategory,
      description: (json['description'] ?? '').toString(),
      rating: json['rating'] != null ? (json['rating'] as num).toDouble() : 4.8,
      reviewsCount: json['reviews_count'] != null
          ? (json['reviews_count'] as num).toInt()
          : (json['reviewsCount'] != null ? (json['reviewsCount'] as num).toInt() : 14),
      stockId: stockIdVal,
      encodedStockId: encodedStockIdVal,
      availableQuantity: qty,
      attributes: attrMap,
    );
  }

  Product copyWith({
    String? id,
    String? name,
    String? model,
    String? sellerBusiness,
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

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'model': model,
        'sellerBusiness': sellerBusiness,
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

  factory Product.fromDbMap(Map<String, dynamic> map) {
    List<String> imgList = [];
    if (map['images_json'] != null) {
      try {
        final decoded = jsonDecode(map['images_json']);
        if (decoded is List) {
          imgList = decoded.map((e) => e.toString()).toList();
        }
      } catch (_) {}
    }
    Map<String, String> attrMap = {};
    if (map['attributes_json'] != null) {
      try {
        final decoded = jsonDecode(map['attributes_json']);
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
      sellerBusiness: (map['seller_business'] ?? '').toString(),
      businessId: map['business_id']?.toString(),
      brand: (map['brand'] ?? '').toString(),
      sellerAvatarUrl: map['seller_avatar_url']?.toString(),
      price: (map['price'] ?? '0 AFN').toString(),
      oldPrice: map['old_price']?.toString(),
      imageUrl: map['image_url']?.toString(),
      images: imgList,
      category: rawCat.toLowerCase() == 'general' ? '' : rawCat,
      description: (map['description'] ?? '').toString(),
      rating: (map['rating'] as num?)?.toDouble(),
      reviewsCount: (map['reviews_count'] as num?)?.toInt() ?? 0,
      stockId: map['stock_id'] is num ? (map['stock_id'] as num).toInt() : int.tryParse(map['stock_id']?.toString() ?? ''),
      encodedStockId: map['encoded_stock_id']?.toString(),
      availableQuantity: map['available_quantity'] is num ? (map['available_quantity'] as num).toInt() : int.tryParse(map['available_quantity']?.toString() ?? ''),
      attributes: attrMap,
    );
  }

  /// Sample products list is empty; all product data strictly originates from server endpoints.
  static const List<Product> sampleProducts = [];
}

/// Represents an item stored in the user's shopping cart.
class CartItem {
  final Product product;
  int quantity;

  CartItem({
    required this.product,
    this.quantity = 1,
  });

  double get totalPrice => product.numericPrice * quantity;
}

/// Helper widget that guarantees "Price + AFN" (price on the left and AFN on the right)
/// in both LTR and RTL layouts, without cyan coloration on AFN.
class PriceTag extends StatelessWidget {
  final String price;
  final String? oldPrice;
  final double fontSize;
  final Color? priceColor;
  final Color? brandColor;
  final bool isDark;

  const PriceTag({
    super.key,
    required this.price,
    this.oldPrice,
    this.fontSize = 14,
    this.priceColor,
    this.brandColor,
    required this.isDark,
  });

  static String cleanPrice(String val) =>
      val.replaceAll('AFN', '').replaceAll('\$', '').trim();

  @override
  Widget build(BuildContext context) {
    final clean = cleanPrice(price);
    final cleanOld = oldPrice != null ? cleanPrice(oldPrice!) : null;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    // Neutral AFN color (removed cyan color)
    final afnColor = priceColor != null
        ? priceColor!.withValues(alpha: 0.75)
        : (isDark ? Colors.grey.shade400 : Colors.grey.shade600);

    return Align(
      alignment: isRtl ? Alignment.centerRight : Alignment.centerLeft,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: isRtl ? Alignment.centerRight : Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              // Price number ALWAYS on the left
              Text(
                clean,
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.bold,
                  color: priceColor ?? (isDark ? Colors.white : const Color(0xFF1B232D)),
                ),
              ),
              const SizedBox(width: 3),
              // AFN ALWAYS on the right (neutral color, no cyan)
              Text(
                'AFN',
                style: TextStyle(
                  fontSize: (fontSize * 0.75).clamp(9.0, 14.0),
                  fontWeight: FontWeight.w600,
                  color: afnColor,
                ),
              ),
              if (cleanOld != null && cleanOld.isNotEmpty) ...[
                const SizedBox(width: 6),
                Text(
                  '$cleanOld AFN',
                  style: TextStyle(
                    fontSize: (fontSize * 0.75).clamp(9.0, 14.0),
                    color: Colors.grey.shade500,
                    decoration: TextDecoration.lineThrough,
                    decorationColor: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Product card component featuring:
/// 1. Square image with inset padding from card border and smaller rounded corners
/// 2. Small fully rounded seller avatar beside seller name and product brand underneath
/// 3. Product name
/// 4. Product model
/// 5. Price & optional strike-through old price (Price on left, AFN on right in LTR & RTL)
/// 6. "View Product" button and "Add to Cart" icon button (bg color only when in cart)
class ProductCard extends StatelessWidget {
  final Product product;
  final Color brandColor;
  final bool isInCart;
  final VoidCallback? onViewProduct;
  final VoidCallback? onTapBusiness;
  final void Function(BuildContext buttonContext)? onAddToCart;

  const ProductCard({
    super.key,
    required this.product,
    this.brandColor = Colors.cyan,
    this.isInCart = false,
    this.onViewProduct,
    this.onTapBusiness,
    this.onAddToCart,
  });

  void _openBusinessPage(BuildContext context) {
    if (onTapBusiness != null) {
      onTapBusiness!();
      return;
    }
    final business = AppDataManager.instance.resolveBusinessForProduct(product);
    Navigator.of(context).push(
      RtlSlideRoute(
        page: BusinessDetailPage(
          business: business,
          brandColor: brandColor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1B232D) : Colors.white;
    final borderColor = isDark ? const Color(0xFF2C394A) : Colors.grey.shade200;
    final subtextColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    return Material(
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderColor, width: 1),
      ),
      elevation: isDark ? 0 : 1,
      shadowColor: Colors.black.withValues(alpha: 0.05),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onViewProduct,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Square Product Image (with inset padding from card border and smaller rounded corners)
            AspectRatio(
              aspectRatio: 1.0,
              child: Padding(
                padding: const EdgeInsets.all(6.0),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ProductImageThumbnail(
                      imageUrl: product.imageUrl,
                      fallbackIcon: product.fallbackIcon,
                      brandColor: brandColor,
                      borderRadius: 10,
                      iconSize: 44,
                    ),
                    // Optional Sale/Discount Badge if oldPrice is present
                    if (product.oldPrice != null && product.oldPrice!.isNotEmpty)
                      PositionedDirectional(
                        top: 6,
                        start: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.redAccent,
                            borderRadius: BorderRadius.circular(6),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            l10n?.saleTag ?? 'SALE',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Details section
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8.0, 2.0, 8.0, 6.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Upper block: Seller, Title, Model (flexible to prevent overflow)
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // 2. Seller Section: Business name with brand name underneath; tapping opens BusinessDetailPage
                          InkWell(
                            key: ValueKey('product_card_business_${product.id}'),
                            onTap: () => _openBusinessPage(context),
                            borderRadius: BorderRadius.circular(6),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 1.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  SellerAvatar(
                                    imageUrl: product.sellerAvatarUrl,
                                    sellerBusiness: product.sellerBusiness,
                                    radius: 9,
                                    brandColor: brandColor,
                                  ),
                                  const SizedBox(width: 5),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          product.sellerBusiness,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w600,
                                            height: 1.1,
                                            color: isDark ? Colors.white : const Color(0xFF1B232D),
                                            letterSpacing: 0.1,
                                          ),
                                        ),
                                        if (product.brand.isNotEmpty)
                                          Text(
                                            product.brand,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 9.0,
                                              fontWeight: FontWeight.w500,
                                              height: 1.05,
                                              color: subtextColor,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),

                          // 3. Product Name (up to 2 lines)
                          Flexible(
                            child: Text(
                              product.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                height: 1.12,
                              ),
                            ),
                          ),
                          if (product.model.isNotEmpty) ...[
                            const SizedBox(height: 1),
                            // 4. Product Model
                            Text(
                              product.model,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 9.5,
                                height: 1.05,
                                color: subtextColor,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    // Lower block: Price & Action Row (always pinned to bottom)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // 5. Price & Strike-through Old Price (guaranteed visibility on portrait & landscape)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4.0),
                          child: PriceTag(
                            price: product.price,
                            oldPrice: product.oldPrice,
                            fontSize: 13.0,
                            brandColor: brandColor,
                            isDark: isDark,
                          ),
                        ),

                        // 6. Action Row: "View Product" button and "Add to Cart" icon button
                        Row(
                          children: [
                            // View Product Button
                            Expanded(
                              child: SizedBox(
                                height: 30,
                                child: OutlinedButton(
                                  onPressed: onViewProduct,
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 4),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    side: BorderSide(
                                      color: isDark ? Colors.white24 : Colors.grey.shade300,
                                    ),
                                    foregroundColor: isDark ? Colors.white : const Color(0xFF1B232D),
                                  ),
                                  child: Text(
                                    l10n?.viewProduct ?? 'View Product',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            // Add to Cart Icon Button (no bg color unless product is in cart)
                            Builder(
                              builder: (btnCtx) {
                                return Material(
                                  color: isInCart ? brandColor : Colors.transparent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    side: BorderSide(
                                      color: isInCart
                                          ? brandColor
                                          : (isDark ? Colors.white24 : Colors.grey.shade300),
                                      width: 1,
                                    ),
                                  ),
                                  child: Tooltip(
                                    message: isInCart
                                        ? (l10n?.addedToCart ?? 'Added to Cart')
                                        : (l10n?.addToCart ?? 'Add to Cart'),
                                    child: InkWell(
                                      onTap: onAddToCart != null ? () => onAddToCart!(btnCtx) : null,
                                      borderRadius: BorderRadius.circular(8),
                                      child: SizedBox(
                                        width: 30,
                                        height: 30,
                                        child: Icon(
                                          isInCart
                                              ? Icons.shopping_cart_rounded
                                              : Icons.add_shopping_cart_rounded,
                                          size: 16,
                                          color: isInCart
                                              ? Colors.white
                                              : (isDark ? Colors.grey.shade300 : const Color(0xFF1B232D)),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
