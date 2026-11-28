import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/models/payment_record.dart';
import 'package:layatanahi_mobile/services/payment_service.dart';
import 'package:layatanahi_mobile/widgets/price_tag.dart';

/// Action banner inside the receipt sheet when a payment is still pending.
class PaymentReceiptPayBanner extends StatelessWidget {
  /// Payment record currently displayed.
  final PaymentRecord payment;

  /// Remaining time before the checkout link expires.
  final Duration remaining;

  /// Accent color for the Pay button.
  final Color brandColor;

  /// Whether dark mode styling should be applied.
  final bool isDark;

  /// Callback invoked when tapping Pay with HesabPay.
  final VoidCallback onPayNow;

  /// Callback invoked when tapping Check Status.
  final VoidCallback onCheckStatus;

  /// Creates a [PaymentReceiptPayBanner].
  const PaymentReceiptPayBanner({
    super.key,
    required this.payment,
    required this.remaining,
    required this.brandColor,
    required this.isDark,
    required this.onPayNow,
    required this.onCheckStatus,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (payment.expiresAt != null) ...[
            Row(
              children: [
                Icon(
                  Icons.timer_outlined,
                  size: 16,
                  color: Colors.amber.shade900,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n?.paymentExpiresIn(
                          PaymentService.instance.formatCountdown(remaining),
                        ) ??
                        'Expires in: ${PaymentService.instance.formatCountdown(remaining)} (30 min max)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.amber.shade900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: brandColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: onPayNow,
                  icon: const Icon(Icons.payment_rounded, size: 16),
                  label: Text(
                    l10n?.payWithHesabPay ?? 'Pay with HesabPay',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: isDark ? Colors.white : Colors.black87,
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: onCheckStatus,
                child: Text(
                  l10n?.checkStatus ?? 'Check Status',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Label/value row used inside the payment receipt bottom sheet.
class PaymentReceiptRow extends StatelessWidget {
  /// Muted field title label.
  final String label;

  /// Field value text.
  final String value;

  /// Whether dark mode colors should be used.
  final bool isDark;

  /// Creates a [PaymentReceiptRow].
  const PaymentReceiptRow({
    super.key,
    required this.label,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

/// Builds line-item and installment history widgets for [payment].
List<Widget> buildPaymentReceiptHistoryWidgets({
  required PaymentRecord payment,
  required AppLocalizations? l10n,
}) {
  return [
    if (payment.items.isNotEmpty) ...[
      const SizedBox(height: 12),
      const Divider(),
      const SizedBox(height: 8),
      Text(
        l10n?.orderedItemsCount(payment.items.length) ??
            'Ordered Items (${payment.items.length})',
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 8),
      ...payment.items.map((it) {
        final title =
            (it['product_name'] ?? it['title'] ?? it['name'] ?? 'Item')
                .toString();
        final qty = it['quantity'] ?? it['qty'] ?? 1;
        final linePrice =
            it['total_price'] ?? it['price'] ?? it['subtotal'] ?? '';
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${qty}x $title',
                  style: const TextStyle(fontSize: 12.5),
                ),
              ),
              if (linePrice.toString().isNotEmpty)
                Text(
                  linePrice.toString().contains('AFN')
                      ? linePrice.toString()
                      : '$linePrice AFN',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        );
      }),
    ],
    if (payment.payments.isNotEmpty) ...[
      const SizedBox(height: 12),
      const Divider(),
      const SizedBox(height: 8),
      Text(
        l10n?.paymentsHistoryLabel ?? 'Payments History',
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 8),
      ...payment.payments.map((pay) {
        final amt = pay['amount'] ?? pay['paid_amount'] ?? '';
        final method = pay['payment_method'] is Map
            ? pay['payment_method']['name']
            : (pay['payment_method'] ?? pay['method'] ?? '');
        final pStat = (pay['status'] ?? '').toString();
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${method.toString().isNotEmpty ? method : payment.paymentMethod}${pStat.isNotEmpty ? ' ($pStat)' : ''}',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              if (amt.toString().isNotEmpty)
                Text(
                  '$amt AFN',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
        );
      }),
    ],
  ];
}

/// Renders Grand Total, Amount Paid, and Balance Due rows for a payment receipt.
class PaymentReceiptTotalsSection extends StatelessWidget {
  /// Payment record whose amounts are displayed.
  final PaymentRecord payment;

  /// Accent color for the grand total price tag.
  final Color brandColor;

  /// Whether dark mode colors should be applied.
  final bool isDark;

  /// Creates a [PaymentReceiptTotalsSection].
  const PaymentReceiptTotalsSection({
    super.key,
    required this.payment,
    required this.brandColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final totalValue =
        payment.grandTotal > 0 ? payment.grandTotal : payment.amount;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n?.grandTotalLabel ?? 'Grand Total',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            PriceTag(
              price: NumberFormat('#,###').format(totalValue),
              fontSize: 16,
              brandColor: brandColor,
              isDark: isDark,
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n?.amountPaidLabel ?? 'Amount Paid',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            PriceTag(
              price: NumberFormat('#,###').format(payment.paidAmount),
              fontSize: 18,
              brandColor: const Color(0xFF10B981),
              isDark: isDark,
            ),
          ],
        ),
        if (payment.dueAmount > 0) ...[
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n?.balanceDueLabel ?? 'Balance Due',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              PriceTag(
                price: NumberFormat('#,###').format(payment.dueAmount),
                fontSize: 15,
                brandColor: const Color(0xFFF59E0B),
                isDark: isDark,
              ),
            ],
          ),
        ],
      ],
    );
  }
}
