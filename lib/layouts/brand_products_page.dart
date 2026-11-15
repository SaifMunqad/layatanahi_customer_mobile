import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_card.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/components/brand_card.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/product_detail_page.dart';
import 'package:layatanahi_mobile/services/external_launcher_service.dart';
import 'package:layatanahi_mobile/widgets/cart_bottom_sheet.dart';
import 'package:layatanahi_mobile/widgets/fly_to_cart_animation.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';

/// Dedicated page displaying products belonging to a chosen [BrandItem].
///
/// Features:
/// - Brand Header with Origin Country, Official Website, and Verified Status
/// - Total active stock count banner
/// - Responsive Product Grid matching category view (2 for phone portrait, 3 for landscape & tablet portrait, 4 for tablet landscape)
/// - Integrated Cart, Fly-to-cart animation, and tap-to-view product detail
class BrandProductsPage extends StatefulWidget {
  final BrandItem brand;
  final Color brandColor;

  const BrandProductsPage({
    super.key,
    required this.brand,
    this.brandColor = Colors.cyan,
  });

  @override
  State<BrandProductsPage> createState() => _BrandProductsPageState();
}

class _BrandProductsPageState extends State<BrandProductsPage> {
  final GlobalKey _cartKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final scaffoldBg = isDark ? const Color(0xFF10151C) : const Color(0xFFF7F9FB);

    // Filter products matching this brand (strictly live server products)
    final matchingProducts = AppDataManager.instance.products.where((p) {
      final pBrand = p.brand.toLowerCase().trim();
      final target = widget.brand.name.toLowerCase().trim();
      return pBrand == target || pBrand.contains(target) || target.contains(pBrand);
    }).toList();

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded),
          tooltip: l10n?.back ?? 'Back',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.brand.name,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              widget.brand.tag,
              style: TextStyle(
                fontSize: 11,
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        actions: [
          ListenableBuilder(
            listenable: AppController.instance,
            builder: (context, _) {
              final totalCount = AppController.instance.cartItemCount;
              return IconButton(
                key: _cartKey,
                tooltip: 'Cart',
                icon: Badge(
                  isLabelVisible: totalCount > 0,
                  label: Text('$totalCount'),
                  child: const Icon(Icons.shopping_cart_outlined),
                ),
                onPressed: () => showCartBottomSheet(context, widget.brandColor),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: AppResponsive.padding(context, defaultHorizontal: 12.0)
            .copyWith(bottom: 120),
        children: [
          // -------------------------------------------------------------
          // 1. Brand Profile & Country/Website Header Card
          // -------------------------------------------------------------
          AppCard(
            color: isDark ? const Color(0xFF1B232D) : Colors.white,
            borderColor: isDark ? const Color(0xFF2C394A) : Colors.grey.shade200,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: widget.brandColor.withValues(alpha: 0.15),
                      child: Icon(
                        widget.brand.icon,
                        color: widget.brandColor,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  widget.brand.name,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.verified_rounded,
                                color: Colors.green,
                                size: 18,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                widget.brand.countryFlag,
                                style: const TextStyle(fontSize: 13),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                l10n?.originCountry(widget.brand.country) ??
                                    'Origin: ${widget.brand.country}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? Colors.grey.shade300
                                      : Colors.grey.shade800,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: () => ExternalLauncherService.openWebsite(
                              context,
                              widget.brand.website,
                              title: widget.brand.name,
                              brandColor: widget.brandColor,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2.0),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.language_rounded,
                                    size: 13,
                                    color: widget.brandColor,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    widget.brand.website,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: widget.brandColor,
                                      decoration: TextDecoration.underline,
                                      decorationColor: widget.brandColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  widget.brand.description,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.35,
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // -------------------------------------------------------------
          // 2. Count Banner
          // -------------------------------------------------------------
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1B232D) : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark ? const Color(0xFF2C394A) : Colors.grey.shade200,
              ),
            ),
            child: Row(
              children: [
                Text(
                  'Showing ${matchingProducts.length} items',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                  ),
                ),
                const Spacer(),
                Text(
                  'All prices in AFN',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: widget.brandColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // -------------------------------------------------------------
          // 3. Products Grid or Empty State
          // -------------------------------------------------------------
          if (matchingProducts.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      size: 64,
                      color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n?.noProductsForBrand ??
                          'No products currently available for this brand',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final isLandscape = AppResponsive.isLandscape(context);
                final isTablet = AppResponsive.isTablet(context);

                final int crossAxisCount = switch ((isTablet, isLandscape)) {
                  (true, true)   => 4,
                  (true, false)  => 3,
                  (false, true)  => 3,
                  (false, false) => 2,
                };

                const spacing = 8.0;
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
                      itemCount: matchingProducts.length,
                      itemBuilder: (context, index) {
                        final product = matchingProducts[index];
                        final isInCart =
                            AppController.instance.isInCart(product.id);

                        return ProductCard(
                          product: product,
                          brandColor: widget.brandColor,
                          isInCart: isInCart,
                          onViewProduct: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ProductDetailPage(
                                  product: product,
                                  brandColor: widget.brandColor,
                                ),
                              ),
                            );
                          },
                          onAddToCart: (btnCtx) {
                            final inCart =
                                AppController.instance.isInCart(product.id);
                            if (!inCart) {
                              AppController.instance.addProductToCart(product);
                              flyProductToCart(
                                context: btnCtx,
                                product: product,
                                brandColor: widget.brandColor,
                                targetKey: _cartKey,
                              );
                            } else {
                              AppController.instance
                                  .removeProductFromCart(product.id);
                            }
                          },
                        );
                      },
                    );
                  },
                );
              },
            ),
        ],
      ),
    );
  }
}
