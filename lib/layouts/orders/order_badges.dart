/// @docImport 'package:layatanahi_mobile/layouts/orders/order_card.dart';
library;

import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/models/user_order.dart';

/// Compact badge showing the payment state of a customer order.
class OrderPaymentBadge extends StatelessWidget {
  /// Payment state determining badge color and icon.
  final OrderPaymentStatus status;

  /// Localized label displayed inside the badge.
  final String text;

  /// Creates an [OrderPaymentBadge].
  const OrderPaymentBadge({
    super.key,
    required this.status,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    final Color color;
    final IconData icon;
    switch (status) {
      case OrderPaymentStatus.paid:
        color = const Color(0xFF10B981);
        icon = Icons.verified_rounded;
        break;
      case OrderPaymentStatus.partial:
        color = const Color(0xFF3B82F6);
        icon = Icons.pie_chart_outline_rounded;
        break;
      case OrderPaymentStatus.refunded:
        color = const Color(0xFF6366F1);
        icon = Icons.replay_rounded;
        break;
      case OrderPaymentStatus.failed:
        color = const Color(0xFFEF4444);
        icon = Icons.error_outline_rounded;
        break;
      case OrderPaymentStatus.unpaid:
        color = const Color(0xFFF59E0B);
        icon = Icons.pending_outlined;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 11,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact pill badge displaying an order or delivery status.
class OrderStatusBadge extends StatelessWidget {
  /// Lifecycle status determining pill color and icon.
  final OrderStatus status;

  /// Localized label displayed inside the badge.
  final String text;

  /// Creates an [OrderStatusBadge].
  const OrderStatusBadge({
    super.key,
    required this.status,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    final Color color;
    final IconData icon;

    switch (status) {
      case OrderStatus.pending:
        color = const Color(0xFFF59E0B);
        icon = Icons.schedule_rounded;
        break;
      case OrderStatus.processing:
      case OrderStatus.processed:
        color = Colors.blue;
        icon = Icons.hourglass_top_rounded;
        break;
      case OrderStatus.shipped:
      case OrderStatus.inTransit:
        color = Colors.cyan;
        icon = Icons.local_shipping_rounded;
        break;
      case OrderStatus.outForDelivery:
        color = Colors.teal;
        icon = Icons.delivery_dining_rounded;
        break;
      case OrderStatus.delivered:
      case OrderStatus.completed:
        color = const Color(0xFF10B981);
        icon = Icons.verified_rounded;
        break;
      case OrderStatus.cancelled:
        color = Colors.grey;
        icon = Icons.cancel_outlined;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

/// Icon + label/value row used across order detail and tracking sheets.
class OrderDetailRow extends StatelessWidget {
  /// Leading icon describing the row field.
  final IconData icon;

  /// Muted field title label.
  final String label;

  /// Field value text.
  final String value;

  /// Whether dark mode colors should be applied.
  final bool isDark;

  /// Creates an [OrderDetailRow].
  const OrderDetailRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 18,
          color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Compact pill button used for Pay and Cancel actions inside [OrderCard].
class OrderCardActionChip extends StatelessWidget {
  /// Short action label shown next to [icon].
  final String label;

  /// Leading action icon.
  final IconData icon;

  /// Foreground tint color for the icon, text, and spinner.
  final Color color;

  /// Translucent pill background color.
  final Color bgColor;

  /// Whether an asynchronous action is currently running.
  final bool isBusy;

  /// Callback invoked when tapped while not busy.
  final VoidCallback? onTap;

  /// Creates an [OrderCardActionChip].
  const OrderCardActionChip({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.isBusy,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isBusy ? null : onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isBusy)
              SizedBox(
                width: 11,
                height: 11,
                child: CircularProgressIndicator(strokeWidth: 1.8, color: color),
              )
            else
              Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
