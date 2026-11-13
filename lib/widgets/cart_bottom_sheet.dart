import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/bottom_sheet_handle.dart';
import 'package:layatanahi_mobile/components/product_image_thumbnail.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/auth_guard.dart';
import 'package:layatanahi_mobile/layouts/checkout_page.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

/// Interactive modal sheet to view and manage only actual items added to cart.
void showCartBottomSheet(BuildContext context, Color brandColor) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      final l10n = AppLocalizations.of(ctx);

      return ListenableBuilder(
        listenable: AppController.instance,
        builder: (context, _) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final cartItems = AppController.instance.cartItems;
          final totalCount = AppController.instance.cartItemCount;
          final formattedTotal = AppController.instance.cartFormattedTotal;

          return SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.8,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Handle bar
                    const BottomSheetHandle(),
                    const SizedBox(height: 16),

                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.shopping_cart_rounded, color: brandColor, size: 24),
                            const SizedBox(width: 10),
                            Text(
                              l10n?.myCart ?? 'My Cart',
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: brandColor.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                l10n?.itemCountLabel(totalCount) ?? '$totalCount items',
                                style: TextStyle(
                                  color: brandColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (cartItems.isNotEmpty)
                          TextButton(
                            onPressed: () {
                              AppController.instance.clearCart();
                              AppToast.info(l10n?.clearedCartSuccess ?? 'Cleared all items from cart');
                            },
                            child: Text(
                              l10n?.clearAll ?? 'Clear All',
                              style: const TextStyle(color: Colors.red),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Empty or Items list
                    if (cartItems.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 36.0),
                          child: Column(
                            children: [
                              Icon(Icons.remove_shopping_cart_outlined, size: 64, color: Colors.grey.shade400),
                              const SizedBox(height: 12),
                              Text(
                                l10n?.cartEmptyTitle ?? 'Your cart is currently empty',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n?.cartEmptySubtitle ?? 'Tap the cart icon on any product to add it here.',
                                style: TextStyle(color: isDark ? Colors.grey.shade400 : Colors.grey.shade600),
                              ),
                            ],
                          ),
                        ),
                      )
                    else ...[
                      // Scrollable list of only the added products
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: cartItems.length,
                          separatorBuilder: (_, _) => const Divider(height: 20),
                          itemBuilder: (context, index) {
                            final item = cartItems[index];
                            return _CartItemRow(
                              item: item,
                              brandColor: brandColor,
                              isDark: isDark,
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Divider(),
                      const SizedBox(height: 8),

                      // Order Summary Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n?.subtotal(totalCount) ?? 'Subtotal ($totalCount items):',
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                            ),
                          ),
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              formattedTotal,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: brandColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Checkout Button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: brandColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            elevation: 2,
                          ),
                          onPressed: () async {
                            final navigator = Navigator.of(context);
                            Navigator.of(ctx).pop();
                            // Checkout requires a signed-in account.
                            if (!await requireSignIn(context)) return;
                            navigator.push(
                              MaterialPageRoute(
                                builder: (_) => CheckoutPage(brandColor: brandColor),
                              ),
                            );
                          },
                          child: Text(
                            '${l10n?.proceedToCheckout ?? "Proceed to Checkout"} ($formattedTotal)',
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

class _CartItemRow extends StatelessWidget {
  final CartItem item;
  final Color brandColor;
  final bool isDark;

  const _CartItemRow({
    required this.item,
    required this.brandColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final product = item.product;

    return Row(
      children: [
        // Product square thumbnail with rounded corners
        ProductImageThumbnail(
          imageUrl: product.imageUrl,
          fallbackIcon: product.fallbackIcon,
          brandColor: brandColor,
          width: 52,
          height: 52,
          borderRadius: 10,
          iconSize: 24,
        ),
        const SizedBox(width: 12),
        // Product Info
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product.sellerBusiness,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: brandColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                product.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 2),
              PriceTag(
                price: product.price,
                fontSize: 13,
                priceColor: isDark ? Colors.white : const Color(0xFF1B232D),
                brandColor: brandColor,
                isDark: isDark,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        // Quantity Controls: [-] qty [+]
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: () => AppController.instance.decrementProduct(product.id),
              borderRadius: BorderRadius.circular(6),
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isDark ? Colors.white24 : Colors.grey.shade300,
                  ),
                ),
                child: const Icon(Icons.remove, size: 14),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                '${item.quantity}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
            InkWell(
              onTap: () => AppController.instance.incrementProduct(product.id),
              borderRadius: BorderRadius.circular(6),
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: brandColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(Icons.add, size: 14, color: brandColor),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
