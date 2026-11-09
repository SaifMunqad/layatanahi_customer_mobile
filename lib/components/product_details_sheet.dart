import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_avatar.dart';
import 'package:layatanahi_mobile/components/bottom_sheet_handle.dart';
import 'package:layatanahi_mobile/components/product_image_thumbnail.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/widgets/fly_to_cart_animation.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

/// Modal bottom sheet displaying detailed product information, seller verification,
/// pricing, and an action button to add the product to cart with animated fly-to-cart feedback.
class ProductDetailsSheet extends StatelessWidget {
  /// The product to showcase.
  final Product product;

  /// Brand accent color. Defaults to [Colors.cyan].
  final Color brandColor;

  const ProductDetailsSheet({
    super.key,
    required this.product,
    this.brandColor = Colors.cyan,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subtextColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BottomSheetHandle(),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProductImageThumbnail(
                imageUrl: product.imageUrl,
                fallbackIcon: product.fallbackIcon,
                brandColor: brandColor,
                width: 72,
                height: 72,
                borderRadius: 12,
                iconSize: 36,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SellerAvatar(
                          imageUrl: product.sellerAvatarUrl,
                          sellerBusiness: product.sellerBusiness,
                          radius: 10,
                          brandColor: brandColor,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            product.sellerBusiness,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white : const Color(0xFF1B232D),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (product.brand.isNotEmpty) ...[
                      const SizedBox(height: 1),
                      Text(
                        product.brand,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: subtextColor,
                        ),
                      ),
                    ],
                    const SizedBox(height: 2),
                    Text(
                      product.name,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n?.modelLabel(product.model) ?? 'Model: ${product.model}',
                      style: TextStyle(fontSize: 12, color: subtextColor),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 10),
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n?.priceLabel ?? 'Price',
                    style: TextStyle(fontSize: 12, color: subtextColor),
                  ),
                  PriceTag(
                    price: product.price,
                    oldPrice: product.oldPrice,
                    fontSize: 20,
                    brandColor: brandColor,
                    priceColor: brandColor,
                    isDark: isDark,
                  ),
                ],
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: () {
                  AppController.instance.forceShowCart();
                  AppController.instance.addProductToCart(product);
                  final rootContext = Navigator.of(context).context;
                  Navigator.of(context).pop();
                  flyProductToCart(
                    context: rootContext,
                    product: product,
                    brandColor: brandColor,
                  );
                },
                icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
                label: Text(l10n?.addToCart ?? 'Add to Cart'),
                style: FilledButton.styleFrom(
                  backgroundColor: brandColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Helper function to display the standard [ProductDetailsSheet] from any screen or context.
void showProductDetailsBottomSheet(
  BuildContext context,
  Product product, {
  Color brandColor = Colors.cyan,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    backgroundColor: isDark ? const Color(0xFF1B232D) : Colors.white,
    builder: (ctx) => ProductDetailsSheet(
      product: product,
      brandColor: brandColor,
    ),
  );
}
