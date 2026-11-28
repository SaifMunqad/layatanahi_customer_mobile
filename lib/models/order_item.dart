/// Lifecycle status of a customer order.
enum OrderStatus {
  /// Order created and awaiting confirmation.
  pending,

  /// Order is currently being prepared.
  processing,

  /// Order has been processed for dispatch.
  processed,

  /// Order has been handed off to a carrier.
  shipped,

  /// Order is actively moving toward the destination.
  inTransit,

  /// Order is with a local courier for final delivery.
  outForDelivery,

  /// Order has been delivered to the customer.
  delivered,

  /// Order lifecycle is fully completed.
  completed,

  /// Order was cancelled.
  cancelled,
}

/// Payment status associated with an order.
enum OrderPaymentStatus {
  /// Full invoice amount has been paid.
  paid,

  /// No payment has been recorded yet.
  unpaid,

  /// Partial payment has been applied.
  partial,

  /// Payment was refunded.
  refunded,

  /// Payment attempt failed.
  failed,
}

/// Line item summary inside a customer order.
class UserOrderItem {
  /// Product or line item title.
  final String title;

  /// Ordered unit quantity.
  final int quantity;

  /// Formatted price string for this line item.
  final String price;

  /// Creates a [UserOrderItem].
  const UserOrderItem({
    required this.title,
    required this.quantity,
    required this.price,
  });
}

/// Single timeline entry shown in the delivery tracking view.
class OrderTrackingStep {
  /// Status label for this milestone.
  final String status;

  /// Optional descriptive note for the step.
  final String? description;

  /// Optional city or facility name where the step occurred.
  final String? location;

  /// Optional timestamp of the tracking update.
  final DateTime? timestamp;

  /// Creates an [OrderTrackingStep].
  const OrderTrackingStep({
    required this.status,
    this.description,
    this.location,
    this.timestamp,
  });

  /// Parses an [OrderTrackingStep] from a backend tracking timeline map.
  factory OrderTrackingStep.fromMap(Map<String, dynamic> map) {
    DateTime? ts;
    final rawDate =
        map['timestamp'] ?? map['created_at'] ?? map['date'] ?? map['at'];
    if (rawDate != null) {
      try {
        ts = DateTime.parse(rawDate.toString());
      } catch (_) {}
    }
    return OrderTrackingStep(
      status: (map['status'] ??
              map['state'] ??
              map['title'] ??
              map['label'] ??
              '')
          .toString(),
      description:
          (map['description'] ?? map['note'] ?? map['message'])?.toString(),
      location:
          (map['location'] ?? map['position'] ?? map['city'])?.toString(),
      timestamp: ts,
    );
  }
}
