import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/product_detail_page.dart';
import 'package:layatanahi_mobile/widgets/fly_to_cart_animation.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

/// Compact action card for contacting a business or branch via website,
/// phone, or WhatsApp.
class BusinessContactButton extends StatelessWidget {
  /// Channel icon.
  final IconData icon;

  /// Primary channel label.
  final String label;

  /// Secondary value or number preview.
  final String sublabel;

  /// Accent color for the icon badge.
  final Color brandColor;

  /// Whether dark theme is active.
  final bool isDark;

  /// Invoked when the user taps the contact tile.
  final VoidCallback onTap;

  /// Whether to use slightly larger avatar/padding for branch pages.
  final bool large;

  /// Creates a [BusinessContactButton].
  const BusinessContactButton({
    super.key,
    required this.icon,
    required this.label,
    required this.sublabel,
    required this.brandColor,
    required this.isDark,
    required this.onTap,
    this.large = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isDark ? const Color(0xFF1B232D) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(large ? 14 : 12),
        side: BorderSide(
          color: isDark ? const Color(0xFF2C394A) : Colors.grey.shade200,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: large ? 8 : 10,
            vertical: large ? 12 : 10,
          ),
          child: Column(
            children: [
              CircleAvatar(
                radius: large ? 18 : 16,
                backgroundColor: brandColor.withValues(alpha: large ? 0.14 : 0.12),
                child: Icon(icon, color: brandColor, size: large ? 18 : 16),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                sublabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 9,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Responsive product grid shared between business and branch detail pages.
class BusinessProductGrid extends StatelessWidget {
  /// Products belonging to the business or branch.
  final List<Product> products;

  /// Primary brand accent color.
  final Color brandColor;

  /// Cart button key used for the fly-to-cart animation target.
  final GlobalKey cartKey;

  /// Horizontal spacing between grid items.
  final double spacing;

  /// Creates a [BusinessProductGrid].
  const BusinessProductGrid({
    super.key,
    required this.products,
    required this.brandColor,
    required this.cartKey,
    this.spacing = 8.0,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isLandscape = AppResponsive.isLandscape(context);
        final isTablet = AppResponsive.isTablet(context);

        final int crossAxisCount = switch ((isTablet, isLandscape)) {
          (true, true) => 4,
          (true, false) => 3,
          (false, true) => 3,
          (false, false) => 2,
        };

        final totalSpacing = spacing * (crossAxisCount - 1);
        final itemWidth =
            (constraints.maxWidth - totalSpacing) / crossAxisCount;
        final itemHeight = itemWidth + 196.0;
        final childAspectRatio = itemWidth / itemHeight;

        return ListenableBuilder(
          listenable: AppController.instance,
          builder: (context, _) {
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: spacing,
                mainAxisSpacing: spacing,
                childAspectRatio: childAspectRatio,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];
                final isInCart = AppController.instance.isInCart(product.id);

                return ProductCard(
                  product: product,
                  brandColor: brandColor,
                  isInCart: isInCart,
                  onViewProduct: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ProductDetailPage(
                          product: product,
                          brandColor: brandColor,
                        ),
                      ),
                    );
                  },
                  onAddToCart: (btnCtx) {
                    final inCart = AppController.instance.isInCart(product.id);
                    if (!inCart) {
                      AppController.instance.addProductToCart(product);
                      flyProductToCart(
                        context: btnCtx,
                        product: product,
                        brandColor: brandColor,
                        targetKey: cartKey,
                      );
                    } else {
                      AppController.instance.removeProductFromCart(product.id);
                    }
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}
