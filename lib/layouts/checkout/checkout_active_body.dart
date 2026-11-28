import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/checkout/checkout_helpers.dart';
import 'package:layatanahi_mobile/layouts/checkout/checkout_sections.dart';
import 'package:layatanahi_mobile/models/cart_item.dart';

/// Active scrollable checkout form displaying shipment addresses, payment
/// methods, cart line items, price summary, and the pinned Place Order bar.
class CheckoutActiveBody extends StatelessWidget {
  /// Items currently in the customer's cart.
  final List<CartItem> cartItems;

  /// Selected saved shipment address identifier.
  final String? selectedAddressId;

  /// Selected payment method ID (`1` = Cash on Delivery, `2` = HesabPay).
  final int selectedPaymentMethodId;

  /// Whether an order submission request is in progress.
  final bool isSubmitting;

  /// Primary brand accent color.
  final Color brandColor;

  /// Card background surface color.
  final Color cardBg;

  /// Card border color.
  final Color borderColor;

  /// Primary text color.
  final Color textPrimary;

  /// Secondary muted text color.
  final Color textSecondary;

  /// Invoked when the user selects a shipment address.
  final ValueChanged<String?> onSelectAddress;

  /// Invoked when the user opens shipment address management.
  final VoidCallback onAddAddress;

  /// Invoked when the user picks a payment method.
  final ValueChanged<int> onSelectPaymentMethod;

  /// Invoked when the user taps Place Order.
  final VoidCallback onPlaceOrder;

  /// Creates a [CheckoutActiveBody].
  const CheckoutActiveBody({
    super.key,
    required this.cartItems,
    required this.selectedAddressId,
    required this.selectedPaymentMethodId,
    required this.isSubmitting,
    required this.brandColor,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
    required this.onSelectAddress,
    required this.onAddAddress,
    required this.onSelectPaymentMethod,
    required this.onPlaceOrder,
  });

  @override
  Widget build(BuildContext context) {
    final subtotal = calculateCheckoutSubtotal(cartItems);
    final priceParts = cartItems.first.product.price.split(' ');
    final currency = priceParts.length > 1 ? priceParts.last : 'AFN';

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CheckoutAddressSection(
                  addresses: AppController.instance.shipmentAddresses,
                  selectedAddressId: selectedAddressId,
                  brandColor: brandColor,
                  cardBg: cardBg,
                  borderColor: borderColor,
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                  onSelectAddress: onSelectAddress,
                  onAddAddress: onAddAddress,
                ),
                const SizedBox(height: 16),
                CheckoutPaymentMethodSection(
                  selectedMethodId: selectedPaymentMethodId,
                  brandColor: brandColor,
                  cardBg: cardBg,
                  borderColor: borderColor,
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                  onSelectMethod: onSelectPaymentMethod,
                ),
                const SizedBox(height: 16),
                CheckoutOrderItemsSection(
                  cartItems: cartItems,
                  brandColor: brandColor,
                  cardBg: cardBg,
                  borderColor: borderColor,
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                ),
                const SizedBox(height: 16),
                CheckoutPriceBreakdownSection(
                  subtotal: subtotal,
                  currency: currency,
                  brandColor: brandColor,
                  cardBg: cardBg,
                  borderColor: borderColor,
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
        CheckoutBottomPlaceOrderBar(
          subtotal: subtotal,
          currency: currency,
          isSubmitting: isSubmitting,
          brandColor: brandColor,
          cardBg: cardBg,
          borderColor: borderColor,
          onPlaceOrder: onPlaceOrder,
        ),
      ],
    );
  }
}
