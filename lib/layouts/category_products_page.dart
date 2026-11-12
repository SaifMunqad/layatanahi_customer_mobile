import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/components/category_card.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/product_detail_page.dart';
import 'package:layatanahi_mobile/widgets/cart_bottom_sheet.dart';
import 'package:layatanahi_mobile/widgets/fly_to_cart_animation.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';

/// Dedicated page displaying products belonging exclusively to a chosen [CategoryItem].
class CategoryProductsPage extends StatefulWidget {
  final CategoryItem category;
  final Color brandColor;

  const CategoryProductsPage({
    super.key,
    required this.category,
    this.brandColor = Colors.cyan,
  });

  @override
  State<CategoryProductsPage> createState() => _CategoryProductsPageState();
}

class _CategoryProductsPageState extends State<CategoryProductsPage> {
  final GlobalKey _cartKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg = isDark ? const Color(0xFF10151C) : const Color(0xFFF7F9FB);

    // Filter products matching this category (strictly live server products)
    final matchingProducts = AppDataManager.instance.products.where((p) {
      final pCat = p.category.toLowerCase().trim();
      final catTitle = widget.category.title.toLowerCase().trim();
      return pCat == catTitle ||
          pCat.contains(catTitle) ||
          catTitle.contains(pCat);
    }).toList();

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.category.title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              widget.category.count,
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
      body: Stack(
        children: [
          if (matchingProducts.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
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
                      'No products in ${widget.category.title} yet',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Check back soon or explore other categories.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ListView(
              padding: AppResponsive.padding(context, defaultHorizontal: 12.0)
                  .copyWith(bottom: 120),
              children: [
                // Category banner header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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

                // Responsive Grid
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
        ],
      ),
    );
  }
}
