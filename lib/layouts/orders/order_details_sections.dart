import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/orders/order_badges.dart';
import 'package:layatanahi_mobile/models/user_order.dart';
import 'package:layatanahi_mobile/widgets/price_tag.dart';

/// Renders a single line item row inside the order details modal sheet.
class OrderDetailsItemTile extends StatelessWidget {
  /// Line item to display.
  final UserOrderItem item;

  /// Accent color for the quantity badge.
  final Color brandColor;

  /// Whether dark mode styling should be applied.
  final bool isDark;

  /// Creates an [OrderDetailsItemTile].
  const OrderDetailsItemTile({
    super.key,
    required this.item,
    required this.brandColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF131A22) : const Color(0xFFF7F9FB),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: brandColor.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Text(
              '${item.quantity}x',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: brandColor,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              item.title,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            item.price,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

/// Builds the metadata detail rows for [order] inside the order details sheet.
List<Widget> buildOrderDetailRows({
  required UserOrder order,
  required AppLocalizations? l10n,
  required bool isDark,
}) {
  return [
    OrderDetailRow(
      icon: Icons.local_shipping_outlined,
      label: l10n?.deliveryAddressLabel ?? 'Delivery Address',
      value: order.deliveryAddress,
      isDark: isDark,
    ),
    if (order.trackingNumber != null && order.trackingNumber!.isNotEmpty) ...[
      const SizedBox(height: 8),
      OrderDetailRow(
        icon: Icons.qr_code_2_rounded,
        label: l10n?.trackingNumberLabel ?? 'Tracking #',
        value: order.trackingNumber!,
        isDark: isDark,
      ),
    ],
    if (order.shipmentMethod != null && order.shipmentMethod!.isNotEmpty) ...[
      const SizedBox(height: 8),
      OrderDetailRow(
        icon: Icons.inventory_2_outlined,
        label: l10n?.shipmentMethodLabel ?? 'Shipment Method',
        value: order.shipmentMethod!,
        isDark: isDark,
      ),
    ],
    if (order.deliveryPosition != null &&
        order.deliveryPosition!.isNotEmpty) ...[
      const SizedBox(height: 8),
      OrderDetailRow(
        icon: Icons.location_on_outlined,
        label: l10n?.currentPositionLabel ?? 'Current Position',
        value: order.deliveryPosition!,
        isDark: isDark,
      ),
    ],
    const SizedBox(height: 8),
    OrderDetailRow(
      icon: Icons.payment_outlined,
      label: l10n?.paymentMethodLabel ?? 'Payment Method',
      value: order.paymentMethod,
      isDark: isDark,
    ),
  ];
}

/// Renders the total, paid amount, and balance due summary for an order.
class OrderDetailsTotalsSection extends StatelessWidget {
  /// Order whose amounts are displayed.
  final UserOrder order;

  /// Accent color for the total price tag.
  final Color brandColor;

  /// Whether dark mode colors should be applied.
  final bool isDark;

  /// Creates an [OrderDetailsTotalsSection].
  const OrderDetailsTotalsSection({
    super.key,
    required this.order,
    required this.brandColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n?.totalAmountLabel ?? 'Total Amount',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            PriceTag(
              price: NumberFormat('#,###').format(order.totalAmount),
              fontSize: 18,
              brandColor: brandColor,
              isDark: isDark,
            ),
          ],
        ),
        if (order.paidAmount > 0 && order.dueAmount > 0) ...[
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n?.amountPaidLabel ?? 'Amount Paid',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
              PriceTag(
                price: NumberFormat('#,###').format(order.paidAmount),
                fontSize: 14,
                brandColor: const Color(0xFF10B981),
                isDark: isDark,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n?.balanceDueLabel ?? 'Balance Due',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
              PriceTag(
                price: NumberFormat('#,###').format(order.dueAmount),
                fontSize: 14,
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
