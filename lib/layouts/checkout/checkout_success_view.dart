import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/layouts/checkout/checkout_success_cards.dart';
import 'package:layatanahi_mobile/services/payment_service.dart';

/// Post-checkout confirmation screen showing payment countdown, status verification,
/// order summary details, and navigation back to Orders or Catalog.
class CheckoutOrderSuccessView extends StatelessWidget {
  /// Completed checkout response payload.
  final Map<String, dynamic> completedOrderData;

  /// Selected payment method ID (`1` COD, `2` HesabPay).
  final int selectedPaymentMethodId;

  /// Whether the backend verified the order as paid.
  final bool isPaid;

  /// Whether payment status verification is in flight.
  final bool isVerifyingPayment;

  /// Expiration timestamp for HesabPay payment links.
  final DateTime? paymentExpiresAt;

  /// Remaining time before [paymentExpiresAt].
  final Duration remainingExpiry;

  /// Accent color for action buttons and amount highlights.
  final Color brandColor;

  /// Whether dark mode is active.
  final bool isDark;

  /// Card surface background color.
  final Color cardBg;

  /// Primary text color.
  final Color textPrimary;

  /// Secondary text color.
  final Color textSecondary;

  /// Callback invoked when tapping Pay with HesabPay / Renew & Pay.
  final VoidCallback onResumePayment;

  /// Callback invoked when tapping Check Status.
  final VoidCallback onVerifyPayment;

  /// Callback invoked when tapping View in My Orders.
  final VoidCallback onViewOrders;

  /// Callback invoked when tapping Continue Shopping.
  final VoidCallback onContinueShopping;

  /// Creates a [CheckoutOrderSuccessView].
  const CheckoutOrderSuccessView({
    super.key,
    required this.completedOrderData,
    required this.selectedPaymentMethodId,
    required this.isPaid,
    required this.isVerifyingPayment,
    required this.paymentExpiresAt,
    required this.remainingExpiry,
    required this.brandColor,
    required this.isDark,
    required this.cardBg,
    required this.textPrimary,
    required this.textSecondary,
    required this.onResumePayment,
    required this.onVerifyPayment,
    required this.onViewOrders,
    required this.onContinueShopping,
  });

  @override
  Widget build(BuildContext context) {
    final ref =
        completedOrderData['checkout_reference']?.toString() ??
        'Reference Pending';
    final total = completedOrderData['grand_total']?.toString() ?? '0';
    final isHesabPay = selectedPaymentMethodId == 2;
    final isExpired =
        paymentExpiresAt != null &&
        PaymentService.instance.isLinkExpired(paymentExpiresAt);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: isPaid
                  ? Colors.green.shade50
                  : (isHesabPay ? Colors.amber.shade50 : Colors.green.shade50),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isPaid
                  ? Icons.verified_rounded
                  : (isHesabPay
                        ? Icons.pending_actions_rounded
                        : Icons.verified_rounded),
              color: isPaid
                  ? Colors.green.shade600
                  : (isHesabPay
                        ? Colors.amber.shade700
                        : Colors.green.shade600),
              size: 52,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            isPaid
                ? 'Payment Verified & Confirmed!'
                : (isHesabPay
                      ? 'Order Placed • Payment Pending'
                      : 'Order Placed Successfully!'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isPaid
                ? 'Thank you! Your order has been marked as Paid and is being processed.'
                : (isHesabPay
                      ? 'Your order has been registered as Not Paid. Complete your HesabPay payment to start delivery.'
                      : 'Your order has been registered and will be collected on delivery.'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: textSecondary, height: 1.4),
          ),
          const SizedBox(height: 20),
          if (isHesabPay && !isPaid) ...[
            CheckoutHesabPayCountdownCard(
              isExpired: isExpired,
              remainingExpiry: remainingExpiry,
              isVerifyingPayment: isVerifyingPayment,
              brandColor: brandColor,
              isDark: isDark,
              textPrimary: textPrimary,
              onResumePayment: onResumePayment,
              onVerifyPayment: onVerifyPayment,
            ),
            const SizedBox(height: 16),
          ],
          CheckoutOrderSummaryDetailsCard(
            referenceCode: ref,
            totalAmount: total,
            isHesabPay: isHesabPay,
            isPaid: isPaid,
            brandColor: brandColor,
            isDark: isDark,
            cardBg: cardBg,
            textPrimary: textPrimary,
            textSecondary: textSecondary,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: brandColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: onViewOrders,
              icon: const Icon(Icons.receipt_long_rounded, size: 20),
              label: const Text(
                'View in My Orders',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: textPrimary,
                side: BorderSide(
                  color: isDark
                      ? const Color(0xFF334155)
                      : const Color(0xFFCBD5E1),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: onContinueShopping,
              child: const Text(
                'Continue Shopping',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
