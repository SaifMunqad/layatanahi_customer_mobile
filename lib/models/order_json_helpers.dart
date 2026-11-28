import 'package:layatanahi_mobile/models/order_item.dart';

/// Maps a raw backend order status string to an [OrderStatus] value.
OrderStatus parseUserOrderStatus(String raw) {
  final s = raw.toLowerCase().trim();
  if (s == 'pending' || s == 'awaiting' || s == 'new') {
    return OrderStatus.pending;
  }
  if (s == 'processed') {
    return OrderStatus.processed;
  }
  if (s.contains('out_for_delivery') || s.contains('out for delivery')) {
    return OrderStatus.outForDelivery;
  }
  if (s == 'shipped' || s.contains('dispatch')) {
    return OrderStatus.shipped;
  }
  if (s.contains('transit') || s.contains('way')) {
    return OrderStatus.inTransit;
  }
  if (s == 'completed') {
    return OrderStatus.completed;
  }
  if (s.contains('deliver') || s == 'received') {
    return OrderStatus.delivered;
  }
  if (s.contains('cancel') || s.contains('reject') || s.contains('refund')) {
    return OrderStatus.cancelled;
  }
  return OrderStatus.processing;
}

/// Derives an [OrderPaymentStatus] from a raw order or invoice map.
OrderPaymentStatus parseUserOrderPaymentStatus(
  Map<String, dynamic> map, {
  double grandTotal = 0.0,
  double paidAmount = 0.0,
}) {
  final statusStr = (map['payment_status'] ?? map['status'] ?? '')
      .toString()
      .toLowerCase()
      .trim();
  if (map['is_paid'] == true ||
      map['is_paid'] == 1 ||
      statusStr == 'paid' ||
      statusStr == 'completed' ||
      statusStr == 'successful' ||
      statusStr == 'success' ||
      (grandTotal > 0 && paidAmount >= grandTotal)) {
    return OrderPaymentStatus.paid;
  }
  if (statusStr == 'partially_paid' ||
      statusStr == 'partial' ||
      (paidAmount > 0 && paidAmount < grandTotal)) {
    return OrderPaymentStatus.partial;
  }
  if (statusStr == 'refunded') {
    return OrderPaymentStatus.refunded;
  }
  if (statusStr == 'failed') {
    return OrderPaymentStatus.failed;
  }
  return OrderPaymentStatus.unpaid;
}

/// Parses line items from raw order or invoice payloads.
List<UserOrderItem> parseUserOrderItems(dynamic rawItems) {
  var itemsList = <UserOrderItem>[];
  if (rawItems is List && rawItems.isNotEmpty) {
    itemsList = rawItems.map((it) {
      if (it is Map) {
        final title = it['product_name'] ??
            it['title'] ??
            it['name'] ??
            (it['product'] is Map
                ? (it['product']['name'] ?? it['product']['title'])
                : null) ??
            'Order Item';
        final qty =
            it['quantity'] ?? it['ordered_quantity'] ?? it['qty'] ?? 1;
        final priceRaw = it['total_price'] ??
            it['unit_price'] ??
            it['price'] ??
            it['subtotal'] ??
            '';
        final priceStr = priceRaw.toString().isNotEmpty
            ? (priceRaw.toString().contains('AFN')
                ? priceRaw.toString()
                : '$priceRaw AFN')
            : '';
        return UserOrderItem(
          title: title.toString(),
          quantity: qty is int ? qty : (int.tryParse(qty.toString()) ?? 1),
          price: priceStr,
        );
      }
      return UserOrderItem(title: it.toString(), quantity: 1, price: '');
    }).toList();
  }
  if (itemsList.isEmpty) {
    itemsList = [
      const UserOrderItem(title: 'Order Items', quantity: 1, price: ''),
    ];
  }
  return itemsList;
}
