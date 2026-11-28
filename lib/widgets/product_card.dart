import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_avatar.dart';
import 'package:layatanahi_mobile/components/product_image_thumbnail.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/business_detail_page.dart';
import 'package:layatanahi_mobile/layouts/rtl_slide_route.dart';
import 'package:layatanahi_mobile/models/product.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/widgets/price_tag.dart';

export 'package:layatanahi_mobile/models/product.dart';
export 'package:layatanahi_mobile/widgets/price_tag.dart';

/// Card displaying a [Product] with thumbnail, seller info, pricing, and
/// quick cart actions.
class ProductCard extends StatelessWidget {
  /// Product data rendered by this card.
  final Product product;

  /// Brand accent color used for interactive highlights.
  final Color brandColor;

  /// Whether [product] is currently in the shopping cart.
  final bool isInCart;

  /// Callback invoked when the user taps the card or view button.
  final VoidCallback? onViewProduct;

  /// Optional callback invoked when the user taps the seller business row.
  final VoidCallback? onTapBusiness;

  /// Callback invoked when the user taps the add-to-cart button, receiving the
  /// button's [BuildContext] for fly-to-cart animation origin lookup.
  final void Function(BuildContext buttonContext)? onAddToCart;

  /// Creates a [ProductCard].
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
                    if (product.oldPrice != null && product.oldPrice!.isNotEmpty)
                      PositionedDirectional(
                        top: 6,
                        start: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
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
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8.0, 2.0, 8.0, 6.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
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
                                            color: isDark
                                                ? Colors.white
                                                : const Color(0xFF1B232D),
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
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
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
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 30,
                                child: OutlinedButton(
                                  onPressed: onViewProduct,
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    side: BorderSide(
                                      color: isDark
                                          ? Colors.white24
                                          : Colors.grey.shade300,
                                    ),
                                    foregroundColor: isDark
                                        ? Colors.white
                                        : const Color(0xFF1B232D),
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
                            Builder(
                              builder: (btnCtx) {
                                return Material(
                                  color: isInCart
                                      ? brandColor
                                      : Colors.transparent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    side: BorderSide(
                                      color: isInCart
                                          ? brandColor
                                          : (isDark
                                              ? Colors.white24
                                              : Colors.grey.shade300),
                                      width: 1,
                                    ),
                                  ),
                                  child: Tooltip(
                                    message: isInCart
                                        ? (l10n?.addedToCart ?? 'Added to Cart')
                                        : (l10n?.addToCart ?? 'Add to Cart'),
                                    child: InkWell(
                                      onTap: onAddToCart != null
                                          ? () => onAddToCart!(btnCtx)
                                          : null,
                                      borderRadius: BorderRadius.circular(8),
                                      child: SizedBox(
                                        width: 30,
                                        height: 30,
                                        child: Icon(
                                          isInCart
                                              ? Icons.shopping_cart_rounded
                                              : Icons
                                                  .add_shopping_cart_rounded,
                                          size: 16,
                                          color: isInCart
                                              ? Colors.white
                                              : (isDark
                                                  ? Colors.grey.shade300
                                                  : const Color(0xFF1B232D)),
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
