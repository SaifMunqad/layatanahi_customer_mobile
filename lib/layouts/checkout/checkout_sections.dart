import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/product_image_thumbnail.dart';
import 'package:layatanahi_mobile/layouts/checkout/checkout_helpers.dart';
import 'package:layatanahi_mobile/models/cart_item.dart';

export 'package:layatanahi_mobile/layouts/checkout/checkout_address_section.dart';
export 'package:layatanahi_mobile/layouts/checkout/checkout_payment_section.dart';

/// Summary card listing all cart line items, quantities, and subtotals.
class CheckoutOrderItemsSection extends StatelessWidget {
  /// Cart items included in the checkout order.
  final List<CartItem> cartItems;

  /// Accent color for item thumbnails and header icon.
  final Color brandColor;

  /// Card background color.
  final Color cardBg;

  /// Card border color.
  final Color borderColor;

  /// Primary text color.
  final Color textPrimary;

  /// Secondary text color.
  final Color textSecondary;

  /// Creates a [CheckoutOrderItemsSection].
  const CheckoutOrderItemsSection({
    super.key,
    required this.cartItems,
    required this.brandColor,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.inventory_2_outlined, size: 20, color: brandColor),
              const SizedBox(width: 8),
              Text(
                'Order Items (${cartItems.length})',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...cartItems.map((item) {
            final p = item.product;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  ProductImageThumbnail(
                    imageUrl: p.imageUrl,
                    fallbackIcon: p.fallbackIcon,
                    brandColor: brandColor,
                    width: 48,
                    height: 48,
                    borderRadius: 8,
                    iconSize: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Qty: ${item.quantity} × ${p.price}',
                          style: TextStyle(fontSize: 12, color: textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${formatCheckoutAmount(item.totalPrice)} AFN',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: textPrimary,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

/// Subtotal, delivery fee, and grand total summary card.
class CheckoutPriceBreakdownSection extends StatelessWidget {
  /// Cart subtotal before delivery fee.
  final double subtotal;

  /// Currency code label (e.g. `AFN`).
  final String currency;

  /// Accent color for the grand total text.
  final Color brandColor;

  /// Card background color.
  final Color cardBg;

  /// Card border color.
  final Color borderColor;

  /// Primary text color.
  final Color textPrimary;

  /// Secondary text color.
  final Color textSecondary;

  /// Creates a [CheckoutPriceBreakdownSection].
  const CheckoutPriceBreakdownSection({
    super.key,
    required this.subtotal,
    required this.currency,
    required this.brandColor,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Items Subtotal',
                style: TextStyle(fontSize: 13, color: textSecondary),
              ),
              Text(
                '${formatCheckoutAmount(subtotal)} $currency',
                style: TextStyle(fontSize: 13, color: textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Standard Delivery',
                style: TextStyle(fontSize: 13, color: textSecondary),
              ),
              Text(
                'FREE',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade600,
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Payable',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: textPrimary,
                ),
              ),
              Text(
                '${formatCheckoutAmount(subtotal)} $currency',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: brandColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Sticky bottom bar containing the Place Order submit button.
class CheckoutBottomPlaceOrderBar extends StatelessWidget {
  /// Cart subtotal formatted on the submit button label.
  final double subtotal;

  /// Currency code label (e.g. `AFN`).
  final String currency;

  /// Whether order submission is currently in flight.
  final bool isSubmitting;

  /// Accent color applied to the Place Order button.
  final Color brandColor;

  /// Card background color.
  final Color cardBg;

  /// Top divider border color.
  final Color borderColor;

  /// Callback invoked when pressing Place Order.
  final VoidCallback onPlaceOrder;

  /// Creates a [CheckoutBottomPlaceOrderBar].
  const CheckoutBottomPlaceOrderBar({
    super.key,
    required this.subtotal,
    required this.currency,
    required this.isSubmitting,
    required this.brandColor,
    required this.cardBg,
    required this.borderColor,
    required this.onPlaceOrder,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        border: Border(top: BorderSide(color: borderColor)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            key: const ValueKey('place_order_button'),
            style: ElevatedButton.styleFrom(
              backgroundColor: brandColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 2,
            ),
            onPressed: isSubmitting ? null : onPlaceOrder,
            child: isSubmitting
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.lock_outline_rounded, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Place Order • ${formatCheckoutAmount(subtotal)} $currency',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
