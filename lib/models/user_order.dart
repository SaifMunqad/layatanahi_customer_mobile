import 'package:layatanahi_mobile/models/order_item.dart';
import 'package:layatanahi_mobile/models/order_json_helpers.dart';
import 'package:layatanahi_mobile/models/order_sample_data.dart';

export 'package:layatanahi_mobile/models/order_item.dart';

/// Customer order record along with its invoice and delivery tracking summary.
class UserOrder {
  /// Backend order ID, if known.
  final int? id;

  /// Backend invoice ID associated with this order.
  final int? invoiceId;

  /// Formatted order number (for example, `'#LAY-90214'`).
  final String orderNumber;

  /// Formatted invoice number, if issued.
  final String? invoiceNumber;

  /// Name of the merchant fulfilling the order.
  final String businessName;

  /// Name of the branch fulfilling the order.
  final String branchName;

  /// Optional avatar URL for the merchant.
  final String? businessAvatarUrl;

  /// Timestamp when the order was placed.
  final DateTime orderDate;

  /// Total order amount in AFN.
  final double totalAmount;

  /// Amount already paid toward the order.
  final double paidAmount;

  /// Remaining unpaid balance.
  final double dueAmount;

  /// Payment status of the order.
  final OrderPaymentStatus paymentStatus;

  /// Parsed lifecycle status of the order.
  final OrderStatus orderStatus;

  /// Raw status string returned by the backend.
  final String rawOrderStatus;

  /// Line items included in the order.
  final List<UserOrderItem> items;

  /// Total number of items in the order.
  final int itemCount;

  /// Payment method label selected for this order.
  final String paymentMethod;

  /// Formatted delivery address string.
  final String deliveryAddress;

  /// Optional online payment redirect URL.
  final String? paymentUrl;

  /// Optional expiration timestamp for [paymentUrl].
  final DateTime? paymentExpiresAt;

  /// Optional payment session identifier.
  final String? sessionId;

  /// Explicit server-driven flag indicating whether online payment is allowed.
  final bool? canPayFlag;

  /// Explicit server-driven flag indicating whether cancellation is allowed.
  final bool? canCancelFlag;

  /// Courier tracking number, if assigned.
  final String? trackingNumber;

  /// Shipping method description.
  final String? shipmentMethod;

  /// Delivery state string reported by the carrier or backend.
  final String? deliveryState;

  /// Current location or checkpoint description for the delivery.
  final String? deliveryPosition;

  /// Chronological tracking checkpoints for this order.
  final List<OrderTrackingStep> trackingTimeline;

  /// Raw payment history records attached to the order or invoice.
  final List<Map<String, dynamic>> payments;

  /// Creates a [UserOrder].
  const UserOrder({
    this.id,
    this.invoiceId,
    required this.orderNumber,
    this.invoiceNumber,
    required this.businessName,
    required this.branchName,
    this.businessAvatarUrl,
    required this.orderDate,
    required this.totalAmount,
    this.paidAmount = 0.0,
    this.dueAmount = 0.0,
    required this.paymentStatus,
    required this.orderStatus,
    this.rawOrderStatus = '',
    required this.items,
    this.itemCount = 0,
    required this.paymentMethod,
    required this.deliveryAddress,
    this.paymentUrl,
    this.paymentExpiresAt,
    this.sessionId,
    this.canPayFlag,
    this.canCancelFlag,
    this.trackingNumber,
    this.shipmentMethod,
    this.deliveryState,
    this.deliveryPosition,
    this.trackingTimeline = const [],
    this.payments = const [],
  });

  /// Whether this order uses HesabPay as its payment method.
  bool get isHesabPay => paymentMethod.toLowerCase().contains('hesabpay');

  /// Whether the online payment link has passed [paymentExpiresAt].
  bool get isPaymentExpired =>
      paymentExpiresAt != null && DateTime.now().isAfter(paymentExpiresAt!);

  /// Whether the user can pay this order's unpaid invoice online.
  bool get canPay {
    if (canPayFlag != null) return canPayFlag!;
    return paymentStatus != OrderPaymentStatus.paid &&
        paymentStatus != OrderPaymentStatus.refunded &&
        orderStatus != OrderStatus.cancelled &&
        invoiceId != null &&
        invoiceId! > 0;
  }

  /// Whether the order can still be cancelled by the customer.
  bool get canCancel {
    if (canCancelFlag != null) return canCancelFlag!;
    return orderStatus == OrderStatus.pending ||
        orderStatus == OrderStatus.processing;
  }

  /// Maps a raw backend order status string to an [OrderStatus] value.
  static OrderStatus parseOrderStatus(String raw) => parseUserOrderStatus(raw);

  /// Derives an [OrderPaymentStatus] from a raw order or invoice map.
  static OrderPaymentStatus parsePaymentStatus(
    Map<String, dynamic> map, {
    double grandTotal = 0.0,
    double paidAmount = 0.0,
  }) =>
      parseUserOrderPaymentStatus(
        map,
        grandTotal: grandTotal,
        paidAmount: paidAmount,
      );

  /// Parses a [UserOrder] from a backend API response map.
  factory UserOrder.fromMap(Map<String, dynamic> map) {
    final inv = map['invoice'] is Map
        ? Map<String, dynamic>.from(map['invoice'] as Map)
        : <String, dynamic>{};
    final delivery = map['delivery'] is Map
        ? Map<String, dynamic>.from(map['delivery'] as Map)
        : <String, dynamic>{};

    final totalAmount =
        double.tryParse(map['grand_total']?.toString() ?? '') ??
            double.tryParse(map['total_price']?.toString() ?? '') ??
            double.tryParse(inv['grand_total']?.toString() ?? '') ??
            double.tryParse(map['total']?.toString() ?? '') ??
            double.tryParse(map['total_amount']?.toString() ?? '') ??
            double.tryParse(map['amount']?.toString() ?? '') ??
            0.0;
    final paidAmt = double.tryParse(map['paid_amount']?.toString() ?? '') ??
        double.tryParse(inv['paid_amount']?.toString() ?? '') ??
        0.0;
    final dueAmt = double.tryParse(map['due_amount']?.toString() ?? '') ??
        double.tryParse(inv['due_amount']?.toString() ?? '') ??
        (totalAmount - paidAmt).clamp(0.0, double.infinity);

    final payStatus = parsePaymentStatus(
      map,
      grandTotal: totalAmount,
      paidAmount: paidAmt,
    );

    final rawOrdStatus =
        (map['order_status'] ?? map['status'] ?? map['state'] ?? 'processing')
            .toString();
    final ordStatus = parseOrderStatus(rawOrdStatus);

    DateTime parsedDate;
    final rawDate = map['order_date'] ?? map['created_at'] ?? map['date'];
    try {
      parsedDate = rawDate != null
          ? DateTime.parse(rawDate.toString())
          : DateTime.now();
    } catch (_) {
      parsedDate = DateTime.now();
    }

    DateTime? expiresAt;
    final rawExp = map['payment_expires_at'] ?? map['expires_at'];
    if (rawExp != null) {
      try {
        expiresAt = DateTime.parse(rawExp.toString());
      } catch (_) {}
    } else if (map['payment_method']
                ?.toString()
                .toLowerCase()
                .contains('hesabpay') ==
            true &&
        payStatus != OrderPaymentStatus.paid &&
        map['payment_url'] != null) {
      expiresAt = parsedDate.add(const Duration(minutes: 30));
    }

    final rawItems = map['items'] ??
        inv['purchase_products'] ??
        map['order_items'] ??
        map['products'];
    final itemsList = parseUserOrderItems(rawItems);

    final avatarRaw = map['business_avatar_url']?.toString();
    final validAvatar = (avatarRaw != null &&
            avatarRaw.isNotEmpty &&
            avatarRaw.startsWith('http'))
        ? avatarRaw
        : null;

    final rawTimeline = map['tracking_timeline'] ??
        delivery['timeline'] ??
        delivery['history'] ??
        map['timeline'];
    final timeline = rawTimeline is List
        ? rawTimeline
            .whereType<Map>()
            .map(
              (e) => OrderTrackingStep.fromMap(Map<String, dynamic>.from(e)),
            )
            .toList()
        : <OrderTrackingStep>[];

    final rawPayments = map['payments'] ?? inv['payments'];
    final paymentsList = rawPayments is List
        ? rawPayments
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList()
        : <Map<String, dynamic>>[];

    final dynamic rawCanPay = map['can_pay'] ?? inv['can_pay'];
    final canPayFlag = rawCanPay is bool
        ? rawCanPay
        : (rawCanPay == 1 ? true : (rawCanPay == 0 ? false : null));
    final dynamic rawCanCancel = map['can_cancel'];
    final canCancelFlag = rawCanCancel is bool
        ? rawCanCancel
        : (rawCanCancel == 1 ? true : (rawCanCancel == 0 ? false : null));

    final parsedItemCount =
        int.tryParse(map['item_count']?.toString() ?? '') ??
            (rawItems is List ? rawItems.length : itemsList.length);

    return UserOrder(
      id: int.tryParse(map['id']?.toString() ?? ''),
      invoiceId:
          int.tryParse((map['invoice_id'] ?? inv['id'])?.toString() ?? ''),
      orderNumber: map['order_number']?.toString() ??
          map['order_no']?.toString() ??
          (map['id'] != null ? '#ORD-${map['id']}' : '#ORD'),
      invoiceNumber: map['invoice_number']?.toString() ??
          inv['invoice_number']?.toString(),
      businessName: map['business_name']?.toString() ??
          (map['business'] is Map
              ? map['business']['name']?.toString()
              : null) ??
          'Layatanahi Store',
      branchName: map['branch_name']?.toString() ??
          (map['branch'] is Map ? map['branch']['name']?.toString() : null) ??
          'Main Branch',
      businessAvatarUrl: validAvatar,
      orderDate: parsedDate,
      totalAmount: totalAmount,
      paidAmount: paidAmt,
      dueAmount: dueAmt,
      paymentStatus: payStatus,
      orderStatus: ordStatus,
      rawOrderStatus: rawOrdStatus,
      items: itemsList,
      itemCount: parsedItemCount,
      paymentMethod: map['payment_method']?.toString() ?? 'HesabPay',
      deliveryAddress:
          map['delivery_address']?.toString() ?? 'Kabul, Afghanistan',
      paymentUrl: map['payment_url']?.toString(),
      paymentExpiresAt: expiresAt,
      sessionId: map['session_id']?.toString(),
      canPayFlag: canPayFlag,
      canCancelFlag: canCancelFlag,
      trackingNumber: map['tracking_number']?.toString() ??
          delivery['tracking_number']?.toString(),
      shipmentMethod: map['shipment_method']?.toString() ??
          delivery['shipment_method']?.toString(),
      deliveryState: map['delivery_state']?.toString() ??
          delivery['state']?.toString() ??
          rawOrdStatus,
      deliveryPosition: map['delivery_position']?.toString() ??
          delivery['position']?.toString() ??
          delivery['current_position']?.toString(),
      trackingTimeline: timeline,
      payments: paymentsList,
    );
  }

  /// Sample orders used for offline previews and tests.
  static List<UserOrder> sampleOrders = sampleUserOrders;
}
