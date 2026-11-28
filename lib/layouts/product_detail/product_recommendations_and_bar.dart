import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/product_detail_page.dart';
import 'package:layatanahi_mobile/widgets/fly_to_cart_animation.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

/// Horizontal carousel of recommended, similar, or same-seller products.
class ProductRecommendationsCarousel extends StatelessWidget {
  /// Section title rendered above the horizontal list.
  final String title;

  /// Products rendered in the carousel.
  final List<Product> products;

  /// Accent color passed to product cards and detail routes.
  final Color brandColor;

  /// Key of the AppBar cart icon used by the fly-to-cart animation.
  final GlobalKey cartKey;

  /// Whether dark mode is active.
  final bool isDark;

  /// Creates a [ProductRecommendationsCarousel].
  const ProductRecommendationsCarousel({
    super.key,
    required this.title,
    required this.products,
    required this.brandColor,
    required this.cartKey,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : const Color(0xFF1B232D),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 365,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: products.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final prod = products[index];
              return SizedBox(
                width: 205,
                child: ProductCard(
                  product: prod,
                  brandColor: brandColor,
                  isInCart: AppController.instance.isInCart(prod.id),
                  onViewProduct: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ProductDetailPage(
                          product: prod,
                          brandColor: brandColor,
                        ),
                      ),
                    );
                  },
                  onAddToCart: (btnCtx) {
                    final inCart = AppController.instance.isInCart(prod.id);
                    if (!inCart) {
                      AppController.instance.addProductToCart(prod);
                      flyProductToCart(
                        context: btnCtx,
                        product: prod,
                        brandColor: brandColor,
                        targetKey: cartKey,
                      );
                    } else {
                      AppController.instance.removeProductFromCart(prod.id);
                    }
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Sticky bottom action bar showing total price and Add/In Cart toggle button.
class ProductStickyBottomBar extends StatelessWidget {
  /// Product currently being viewed.
  final Product product;

  /// Accent color applied to the Add to Cart button.
  final Color brandColor;

  /// Key of the AppBar cart icon used by the fly-to-cart animation.
  final GlobalKey cartKey;

  /// Whether dark mode is active.
  final bool isDark;

  /// Surface background color.
  final Color cardBg;

  /// Top divider border color.
  final Color borderColor;

  /// Secondary label color.
  final Color subtextColor;

  /// Creates a [ProductStickyBottomBar].
  const ProductStickyBottomBar({
    super.key,
    required this.product,
    required this.brandColor,
    required this.cartKey,
    required this.isDark,
    required this.cardBg,
    required this.borderColor,
    required this.subtextColor,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      decoration: BoxDecoration(
        color: cardBg,
        border: Border(top: BorderSide(color: borderColor)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppResponsive.defaultMaxContentWidth,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Total Price',
                        style: TextStyle(
                          fontSize: 11,
                          color: subtextColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      PriceTag(
                        price: product.price,
                        oldPrice: product.oldPrice,
                        fontSize: 18,
                        brandColor: brandColor,
                        priceColor: isDark
                            ? Colors.white
                            : const Color(0xFF1B232D),
                        isDark: isDark,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                ListenableBuilder(
                  listenable: AppController.instance,
                  builder: (context, _) {
                    final isInCart = AppController.instance.isInCart(
                      product.id,
                    );

                    return Builder(
                      builder: (btnCtx) {
                        return FilledButton.icon(
                          onPressed: () {
                            if (!isInCart) {
                              AppController.instance.addProductToCart(product);
                              flyProductToCart(
                                context: btnCtx,
                                product: product,
                                brandColor: brandColor,
                                targetKey: cartKey,
                              );
                            } else {
                              AppController.instance.removeProductFromCart(
                                product.id,
                              );
                            }
                          },
                          icon: Icon(
                            isInCart
                                ? Icons.shopping_cart_rounded
                                : Icons.add_shopping_cart_rounded,
                            size: 18,
                          ),
                          label: Text(
                            isInCart
                                ? (l10n?.addedToCart ?? 'In Cart')
                                : (l10n?.addToCart ?? 'Add to Cart'),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: isInCart
                                ? Colors.green.shade600
                                : brandColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 14,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
