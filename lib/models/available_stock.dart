import 'package:layatanahi_mobile/models/catalog_helpers.dart';
import 'package:layatanahi_mobile/models/product.dart';
import 'package:layatanahi_mobile/services/api/api_models.dart';

/// Seller or branch stock lot that offers a given product variant.
class AvailableStock {
  /// Encoded or canonical stock identifier.
  final String stockId;

  /// Decoded numeric stock identifier, when available.
  final int? rawStockId;

  /// Display name of the store offering this stock lot.
  final String storeName;

  /// Optional store URL slug.
  final String? storeSlug;

  /// Optional store logo image URL.
  final String? storeLogo;

  /// Optional branch name fulfilling this stock lot.
  final String? branchName;

  /// Unit price in [currency].
  final double unitPrice;

  /// Currency code for [unitPrice].
  final String currency;

  /// Remaining units available for purchase.
  final int availableQuantity;

  /// Optional stock-specific image URL.
  final String? imageUrl;

  /// Creates an [AvailableStock] listing.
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

  /// Formatted unit price including [currency].
  String get priceLabel => formatCatalogMoney(unitPrice, currency);

  /// Non-empty store display name defaulting to `'Layatanahi Store'`.
  String get effectiveStoreName =>
      storeName.trim().isEmpty ? 'Layatanahi Store' : storeName.trim();

  /// Parses an [AvailableStock] from a backend JSON object.
  factory AvailableStock.fromJson(Map<String, dynamic> json) {
    final rawStockId = parseCatalogInt(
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
      storeSlug: firstNonEmptyCatalogString(
        json['store_slug'] ?? json['business_slug'],
      ),
      storeLogo: ApiConfig.resolveImageUrl(
        firstNonEmptyCatalogString(
          json['store_logo'] ??
              json['business_image'] ??
              json['seller_avatar_url'],
        ),
      ),
      branchName: firstNonEmptyCatalogString(
        json['branch_name'] ??
            json['business_branch_name'] ??
            json['store_branch_name'],
      ),
      unitPrice: parseCatalogDouble(json['unit_price'] ?? json['price'] ?? 0) ?? 0,
      currency: (json['currency'] ?? json['currency_code'] ?? 'AFN').toString(),
      availableQuantity:
          parseCatalogInt(json['available_quantity'] ?? json['quantity'] ?? 0) ??
          0,
      imageUrl: ApiConfig.resolveImageUrl(
        firstNonEmptyCatalogString(
          json['image_path'] ?? json['image'] ?? json['image_url'],
        ),
      ),
    );
  }

  /// Converts this stock lot into a cart-compatible [Product].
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
