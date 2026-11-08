import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';

/// Interactive modal sheet to view and manage cart items.
void showCartBottomSheet(BuildContext context, Color brandColor) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return ListenableBuilder(
        listenable: AppController.instance,
        builder: (context, _) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final count = AppController.instance.cartItemCount;

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle bar
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.shopping_cart_rounded, color: brandColor, size: 24),
                          const SizedBox(width: 10),
                          const Text(
                            'My Cart',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: brandColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '$count items',
                              style: TextStyle(
                                color: brandColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (count > 0)
                        TextButton(
                          onPressed: () {
                            AppController.instance.clearCart();
                          },
                          child: const Text('Clear All', style: TextStyle(color: Colors.red)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  if (count == 0)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 32.0),
                        child: Column(
                          children: [
                            Icon(Icons.remove_shopping_cart_outlined, size: 64, color: Colors.grey.shade400),
                            const SizedBox(height: 12),
                            const Text(
                              'Your cart is currently empty',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Browse products on the Home page to add items.',
                              style: TextStyle(color: isDark ? Colors.grey.shade400 : Colors.grey.shade600),
                            ),
                          ],
                        ),
                      ),
                    )
                  else ...[
                    // Sample items in cart
                    _CartItemRow(
                      title: 'Smart Wireless Noise-Cancelling Headphones',
                      price: '\$149.99',
                      brandColor: brandColor,
                      isDark: isDark,
                    ),
                    const Divider(height: 24),
                    _CartItemRow(
                      title: 'Ultra-lightweight Running Shoes Pro',
                      price: '\$89.50',
                      brandColor: brandColor,
                      isDark: isDark,
                    ),
                    const Divider(height: 24),
                    _CartItemRow(
                      title: 'Mechanical Ergonomic Keyboard RGB',
                      price: '\$119.00',
                      brandColor: brandColor,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 20),

                    // Quick Cart Quantity Adjuster
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Quick Quantity:',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                        Row(
                          children: [
                            IconButton.filledTonal(
                              icon: const Icon(Icons.remove, size: 18),
                              onPressed: () => AppController.instance.removeFromCart(1),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 14.0),
                              child: Text(
                                '$count',
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ),
                            IconButton.filledTonal(
                              icon: const Icon(Icons.add, size: 18),
                              onPressed: () => AppController.instance.addToCart(1),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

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
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              behavior: SnackBarBehavior.floating,
                              backgroundColor: brandColor,
                              content: Text('Proceeding to checkout with $count items!'),
                            ),
                          );
                        },
                        child: Text(
                          'Proceed to Checkout ($count)',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

class _CartItemRow extends StatelessWidget {
  final String title;
  final String price;
  final Color brandColor;
  final bool isDark;

  const _CartItemRow({
    required this.title,
    required this.price,
    required this.brandColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: brandColor.withValues(alpha: 0.15),
          child: Icon(Icons.check_rounded, color: brandColor, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 2),
              Text(
                price,
                style: TextStyle(
                  color: brandColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
