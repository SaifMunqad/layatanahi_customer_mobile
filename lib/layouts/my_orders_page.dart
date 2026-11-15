import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:layatanahi_mobile/components/app_overlay_browser.dart';
import 'package:layatanahi_mobile/components/app_page_header.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/services/app_date_formatter.dart';
import 'package:layatanahi_mobile/services/payment_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

/// Status of an order lifecycle.
enum OrderStatus {
  inTransit,
  processing,
  delivered,
  cancelled,
}

/// Payment status of the order.
enum OrderPaymentStatus {
  paid,
  unpaid,
}

/// Item inside an order.
class UserOrderItem {
  final String title;
  final int quantity;
  final String price;

  const UserOrderItem({
    required this.title,
    required this.quantity,
    required this.price,
  });
}

/// Model representing a customer's order.
class UserOrder {
  final int? id;
  final int? invoiceId;
  final String orderNumber;
  final String businessName;
  final String branchName;
  final String? businessAvatarUrl;
  final DateTime orderDate;
  final double totalAmount;
  final OrderPaymentStatus paymentStatus;
  final OrderStatus orderStatus;
  final List<UserOrderItem> items;
  final String paymentMethod;
  final String deliveryAddress;
  final String? paymentUrl;
  final DateTime? paymentExpiresAt;

  const UserOrder({
    this.id,
    this.invoiceId,
    required this.orderNumber,
    required this.businessName,
    required this.branchName,
    this.businessAvatarUrl,
    required this.orderDate,
    required this.totalAmount,
    required this.paymentStatus,
    required this.orderStatus,
    required this.items,
    required this.paymentMethod,
    required this.deliveryAddress,
    this.paymentUrl,
    this.paymentExpiresAt,
  });

  bool get isHesabPay => paymentMethod.toLowerCase().contains('hesabpay');
  bool get isPaymentExpired =>
      paymentExpiresAt != null && DateTime.now().isAfter(paymentExpiresAt!);

  factory UserOrder.fromMap(Map<String, dynamic> map) {
    final statusStr = (map['payment_status'] ?? map['status'] ?? '').toString().toLowerCase();
    final isPaid = statusStr == 'paid' ||
        statusStr == 'completed' ||
        statusStr == 'successful' ||
        statusStr == 'success' ||
        map['is_paid'] == true ||
        map['is_paid'] == 1;

    final ordStatusStr = (map['order_status'] ?? map['status'] ?? map['state'] ?? 'processing').toString().toLowerCase();
    OrderStatus ordStatus = OrderStatus.processing;
    if (ordStatusStr.contains('transit') ||
        ordStatusStr.contains('ship') ||
        ordStatusStr.contains('dispatch') ||
        ordStatusStr.contains('way')) {
      ordStatus = OrderStatus.inTransit;
    } else if (ordStatusStr.contains('deliver') ||
        ordStatusStr == 'completed' ||
        ordStatusStr == 'received') {
      ordStatus = OrderStatus.delivered;
    } else if (ordStatusStr.contains('cancel') ||
        ordStatusStr.contains('reject') ||
        ordStatusStr.contains('fail') ||
        ordStatusStr.contains('refund')) {
      ordStatus = OrderStatus.cancelled;
    } else {
      ordStatus = OrderStatus.processing;
    }

    DateTime parsedDate;
    final rawDate = map['order_date'] ?? map['created_at'] ?? map['date'];
    try {
      parsedDate = rawDate != null ? DateTime.parse(rawDate.toString()) : DateTime.now();
    } catch (_) {
      parsedDate = DateTime.now();
    }

    DateTime? expiresAt;
    final rawExp = map['payment_expires_at'] ?? map['expires_at'];
    if (rawExp != null) {
      try {
        expiresAt = DateTime.parse(rawExp.toString());
      } catch (_) {}
    } else if (map['payment_method']?.toString().toLowerCase().contains('hesabpay') == true && !isPaid) {
      expiresAt = parsedDate.add(const Duration(minutes: 30));
    }

    List<UserOrderItem> itemsList = [];
    final rawItems = map['items'] ?? map['order_items'] ?? map['purchase_products'] ?? map['products'];
    if (rawItems is List && rawItems.isNotEmpty) {
      itemsList = rawItems.map((it) {
        if (it is Map) {
          final title = it['product_name'] ??
              it['title'] ??
              it['name'] ??
              (it['product'] is Map ? (it['product']['name'] ?? it['product']['title']) : null) ??
              'Order Item';
          final qty = it['quantity'] ?? it['ordered_quantity'] ?? it['qty'] ?? 1;
          final priceRaw = it['total_price'] ?? it['unit_price'] ?? it['price'] ?? it['subtotal'] ?? '';
          final priceStr = priceRaw.toString().isNotEmpty
              ? (priceRaw.toString().contains('AFN') ? priceRaw.toString() : '$priceRaw AFN')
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
      itemsList = [const UserOrderItem(title: 'Order Items', quantity: 1, price: '')];
    }

    final double totalAmount = double.tryParse(map['total_price']?.toString() ?? '') ??
        double.tryParse(map['grand_total']?.toString() ?? '') ??
        double.tryParse(map['total']?.toString() ?? '') ??
        double.tryParse(map['total_amount']?.toString() ?? '') ??
        double.tryParse(map['amount']?.toString() ?? '') ??
        0.0;

    final avatarRaw = map['business_avatar_url']?.toString();
    final validAvatar = (avatarRaw != null && avatarRaw.isNotEmpty && avatarRaw.startsWith('http'))
        ? avatarRaw
        : null;

    return UserOrder(
      id: int.tryParse(map['id']?.toString() ?? ''),
      invoiceId: int.tryParse(map['invoice_id']?.toString() ?? ''),
      orderNumber: map['order_number']?.toString() ??
          map['order_no']?.toString() ??
          map['tracking_number']?.toString() ??
          (map['id'] != null ? '#ORD-${map['id']}' : '#ORD'),
      businessName: map['business_name']?.toString() ??
          (map['business'] is Map ? map['business']['name']?.toString() : null) ??
          'Layatanahi Store',
      branchName: map['branch_name']?.toString() ??
          (map['branch'] is Map ? map['branch']['name']?.toString() : null) ??
          'Main Branch',
      businessAvatarUrl: validAvatar,
      orderDate: parsedDate,
      totalAmount: totalAmount,
      paymentStatus: isPaid ? OrderPaymentStatus.paid : OrderPaymentStatus.unpaid,
      orderStatus: ordStatus,
      items: itemsList,
      paymentMethod: map['payment_method']?.toString() ?? 'HesabPay',
      deliveryAddress: map['delivery_address']?.toString() ?? 'Kabul, Afghanistan',
      paymentUrl: map['payment_url']?.toString(),
      paymentExpiresAt: expiresAt,
    );
  }

  static List<UserOrder> sampleOrders = [
    UserOrder(
      orderNumber: '#LAY-90214',
      businessName: 'Aryana Tech Hub',
      branchName: 'Shahr-e Naw Branch',
      businessAvatarUrl: 'https://images.unsplash.com/photo-1531297484001-80022131f5a1?w=150&q=80',
      orderDate: DateTime.now().subtract(const Duration(hours: 3)),
      totalAmount: 89000,
      paymentStatus: OrderPaymentStatus.paid,
      orderStatus: OrderStatus.inTransit,
      items: const [
        UserOrderItem(title: 'Apple MacBook Pro M3 Max 16"', quantity: 1, price: '86,500 AFN'),
        UserOrderItem(title: 'Apple Magic Mouse 2 (Black)', quantity: 1, price: '2,500 AFN'),
      ],
      paymentMethod: 'HesabPay Digital Wallet',
      deliveryAddress: 'Street 4, House 18, Shahr-e Naw, Kabul',
    ),
    UserOrder(
      orderNumber: '#LAY-88421',
      businessName: 'Kabul Carpet & Craft Co.',
      branchName: 'Karte Parwan Showroom',
      businessAvatarUrl: 'https://images.unsplash.com/photo-1600121848594-d8644e57abab?w=150&q=80',
      orderDate: DateTime.now().subtract(const Duration(days: 2)),
      totalAmount: 18500,
      paymentStatus: OrderPaymentStatus.paid,
      orderStatus: OrderStatus.delivered,
      items: const [
        UserOrderItem(title: 'Handwoven Wool Turkmen Runner (2x6m)', quantity: 1, price: '18,500 AFN'),
      ],
      paymentMethod: 'Visa Card •••• 4291',
      deliveryAddress: 'Main Square Commercial Tower, Suite 502, Kabul',
    ),
    UserOrder(
      orderNumber: '#LAY-76319',
      businessName: 'Khorasan Saffron & Dry Fruits',
      branchName: 'Dehbori Branch',
      businessAvatarUrl: 'https://images.unsplash.com/photo-1596040033229-a9821ebd058d?w=150&q=80',
      orderDate: DateTime.now().subtract(const Duration(days: 5)),
      totalAmount: 3400,
      paymentStatus: OrderPaymentStatus.unpaid,
      orderStatus: OrderStatus.processing,
      items: const [
        UserOrderItem(title: 'Super Negin Organic Saffron (10g Tin)', quantity: 1, price: '2,200 AFN'),
        UserOrderItem(title: 'Roasted Jumbo Salted Pistachios (1kg)', quantity: 1, price: '1,200 AFN'),
      ],
      paymentMethod: 'Cash on Delivery (COD)',
      deliveryAddress: 'Street 4, House 18, Shahr-e Naw, Kabul',
    ),
    UserOrder(
      orderNumber: '#LAY-64102',
      businessName: 'Pamir Leatherworks',
      branchName: 'Kabul City Center Branch',
      businessAvatarUrl: 'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?w=150&q=80',
      orderDate: DateTime.now().subtract(const Duration(days: 12)),
      totalAmount: 4800,
      paymentStatus: OrderPaymentStatus.paid,
      orderStatus: OrderStatus.delivered,
      items: const [
        UserOrderItem(title: 'Genuine Full-Grain Leather Briefcase', quantity: 1, price: '4,800 AFN'),
      ],
      paymentMethod: 'Bakhtar Bank Transfer',
      deliveryAddress: 'Street 4, House 18, Shahr-e Naw, Kabul',
    ),
    UserOrder(
      orderNumber: '#LAY-52190',
      businessName: 'Safir Electronics',
      branchName: 'Wazir Akbar Khan Outlet',
      businessAvatarUrl: 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=150&q=80',
      orderDate: DateTime.now().subtract(const Duration(days: 20)),
      totalAmount: 14500,
      paymentStatus: OrderPaymentStatus.unpaid,
      orderStatus: OrderStatus.cancelled,
      items: const [
        UserOrderItem(title: 'Sony WH-1000XM5 Wireless Headphones', quantity: 1, price: '14,500 AFN'),
      ],
      paymentMethod: 'Cash on Delivery (Cancelled by User)',
      deliveryAddress: 'Street 4, House 18, Shahr-e Naw, Kabul',
    ),
  ];
}

/// Dedicated My Orders page layout.
///
/// Features:
/// - Order number, business/branch name, order date, and item breakdown.
/// - Clear, prominent payment status badge: Paid (green) vs Unpaid (amber).
/// - Order lifecycle status (In Transit, Processing, Delivered, Cancelled).
/// - PriceTag component with guaranteed "price + AFN" (price on left, AFN on right).
/// - Fully responsive across mobile portrait, tablet portrait, and wide landscape viewports.
class MyOrdersPage extends StatefulWidget {
  final Color brandColor;

  const MyOrdersPage({
    super.key,
    this.brandColor = Colors.cyan,
  });

  @override
  State<MyOrdersPage> createState() => _MyOrdersPageState();
}

class _MyOrdersPageState extends State<MyOrdersPage> {
  String _selectedFilter = 'All';
  Timer? _countdownTimer;
  bool _isLoading = false;

  final List<String> _filters = ['All', 'In Transit', 'Processing', 'Delivered', 'Cancelled'];

  @override
  void initState() {
    super.initState();
    AppDataManager.instance.addListener(_onAppDataChanged);
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    _loadOrdersFromServer();
  }

  Future<void> _loadOrdersFromServer() async {
    setState(() => _isLoading = true);
    try {
      await AppDataManager.instance.fetchUserOrders(forceRefresh: true);
    } catch (_) {
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    AppDataManager.instance.removeListener(_onAppDataChanged);
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _onAppDataChanged() {
    if (mounted) setState(() {});
  }

  List<UserOrder> get _allOrders {
    final dbOrders = AppDataManager.instance.orders.map(UserOrder.fromMap).toList();
    if (AppController.instance.isLoggedIn) {
      return dbOrders;
    }
    if (dbOrders.isEmpty) {
      return UserOrder.sampleOrders;
    }
    return dbOrders;
  }

  List<UserOrder> get _filteredOrders {
    final all = _allOrders;
    if (_selectedFilter == 'All') return all;
    return all.where((order) {
      switch (_selectedFilter) {
        case 'In Transit':
          return order.orderStatus == OrderStatus.inTransit;
        case 'Processing':
          return order.orderStatus == OrderStatus.processing;
        case 'Delivered':
          return order.orderStatus == OrderStatus.delivered;
        case 'Cancelled':
          return order.orderStatus == OrderStatus.cancelled;
        default:
          return true;
      }
    }).toList();
  }

  Future<void> _payOrderWithHesabPay(UserOrder order) async {
    String? url = order.paymentUrl;
    final bool expired = order.isPaymentExpired;

    if (expired || url == null || url.isEmpty) {
      if (order.invoiceId != null) {
        AppToast.info('Renewing temporary payment session...');
        final session = await PaymentService.instance.createHesabPaySession(order.invoiceId!);
        if (session != null && session['payment_url'] != null) {
          url = session['payment_url'].toString();
          final expiresAt = DateTime.now().add(PaymentService.linkValidityDuration);
          await AppDataManager.instance.saveOrUpdateOrder({
            'id': order.id?.toString() ?? '',
            'order_number': order.orderNumber,
            'payment_url': url,
            'payment_expires_at': expiresAt.toIso8601String(),
          });
        }
      }
    }

    url ??= 'https://developers.hesab.com/checkout/demo-session?order=${order.id ?? 1}';

    if (!mounted) return;
    await AppOverlayBrowser.show(
      context,
      url: url,
      title: 'HesabPay Secure Checkout',
      brandColor: widget.brandColor,
    );

    // After closing inner browser, verify payment status with site immediately
    if (mounted) {
      await _verifyOrderPayment(order);
    }
  }

  Future<void> _verifyOrderPayment(UserOrder order) async {
    AppToast.info('Verifying payment with HesabPay...');
    final res = await PaymentService.instance.checkOrderPaymentStatus(
      orderId: order.id ?? int.tryParse(order.orderNumber.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0,
      invoiceId: order.invoiceId,
    );

    if (!mounted) return;
    if (res.isPaid) {
      AppToast.success('Payment confirmed! Order marked as Paid.');
    } else {
      AppToast.info('Payment still pending / unpaid.');
    }
    setState(() {});
  }

  void _showOrderDetails(UserOrder order) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUnpaidHesabPay = order.isHesabPay && order.paymentStatus == OrderPaymentStatus.unpaid;
    final remaining = PaymentService.instance.getRemainingExpiryTime(order.paymentExpiresAt);
    final isExpired = order.isPaymentExpired;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF1B232D) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.76,
          minChildSize: 0.4,
          maxChildSize: 0.94,
          builder: (_, scrollController) {
            return ListView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.orderNumber,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            AppDateFormatter.formatDateTime(order.orderDate),
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _buildPaymentBadge(order.paymentStatus, isDark),
                  ],
                ),
                const SizedBox(height: 16),

                // HesabPay 30-Minute Temporary Link Banner inside details
                if (isUnpaidHesabPay) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isExpired
                          ? Colors.red.withValues(alpha: 0.08)
                          : Colors.amber.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isExpired
                            ? Colors.red.withValues(alpha: 0.3)
                            : Colors.amber.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              isExpired ? Icons.timer_off_outlined : Icons.timer_outlined,
                              size: 18,
                              color: isExpired ? Colors.red.shade700 : Colors.amber.shade900,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                isExpired
                                    ? 'Payment link expired (30 min limit)'
                                    : 'Expires in: ${PaymentService.instance.formatCountdown(remaining)} (30 min max)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: isExpired ? Colors.red.shade700 : Colors.amber.shade900,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: widget.brandColor,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                                onPressed: () {
                                  Navigator.of(ctx).pop();
                                  _payOrderWithHesabPay(order);
                                },
                                icon: const Icon(Icons.payment_rounded, size: 16),
                                label: Text(
                                  isExpired ? 'Renew & Pay' : 'Pay with HesabPay',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: isDark ? Colors.white : Colors.black87,
                                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              onPressed: () {
                                Navigator.of(ctx).pop();
                                _verifyOrderPayment(order);
                              },
                              child: const Text('Check Status', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                const Divider(),
                const SizedBox(height: 12),

                // Business & Branch Info
                Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: widget.brandColor.withValues(alpha: 0.15),
                      backgroundImage: order.businessAvatarUrl != null
                          ? NetworkImage(order.businessAvatarUrl!)
                          : null,
                      child: order.businessAvatarUrl == null
                          ? Icon(Icons.storefront_rounded, color: widget.brandColor, size: 20)
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.businessName,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          Text(
                            order.branchName,
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Items list
                Text(
                  'Ordered Items (${order.items.length})',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 8),
                ...order.items.map((item) {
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
                            color: widget.brandColor.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${item.quantity}x',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: widget.brandColor,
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
                }),
                const SizedBox(height: 14),

                // Delivery & Payment Details
                _buildDetailRow(
                  icon: Icons.local_shipping_outlined,
                  label: 'Delivery Address',
                  value: order.deliveryAddress,
                  isDark: isDark,
                ),
                const SizedBox(height: 8),
                _buildDetailRow(
                  icon: Icons.payment_outlined,
                  label: 'Payment Method',
                  value: order.paymentMethod,
                  isDark: isDark,
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 12),

                // Total Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total Amount',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    PriceTag(
                      price: NumberFormat('#,###').format(order.totalAmount),
                      fontSize: 18,
                      brandColor: widget.brandColor,
                      isDark: isDark,
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Close Button
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    style: FilledButton.styleFrom(
                      backgroundColor: widget.brandColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Close Details', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    required bool isDark,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: isDark ? Colors.grey.shade400 : Colors.grey.shade600),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 11, color: isDark ? Colors.grey.shade400 : Colors.grey.shade600),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static Widget _buildPaymentBadge(OrderPaymentStatus status, bool isDark) {
    final isPaid = status == OrderPaymentStatus.paid;
    final color = isPaid ? const Color(0xFF10B981) : const Color(0xFFF59E0B);
    final text = isPaid ? 'PAID' : 'UNPAID';
    final icon = isPaid ? Icons.verified_rounded : Icons.pending_outlined;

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
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildOrderStatusBadge(OrderStatus status, bool isDark) {
    Color color;
    String text;
    IconData icon;

    switch (status) {
      case OrderStatus.inTransit:
        color = Colors.cyan;
        text = 'In Transit';
        icon = Icons.local_shipping_rounded;
        break;
      case OrderStatus.processing:
        color = Colors.blue;
        text = 'Processing';
        icon = Icons.hourglass_top_rounded;
        break;
      case OrderStatus.delivered:
        color = const Color(0xFF10B981);
        text = 'Delivered';
        icon = Icons.verified_rounded;
        break;
      case OrderStatus.cancelled:
        color = Colors.grey;
        text = 'Cancelled';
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final orders = _filteredOrders;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded),
          tooltip: l10n?.back ?? 'Back',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          l10n?.myOrders ?? 'My Orders',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: _isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh orders',
            onPressed: _isLoading ? null : _loadOrdersFromServer,
          ),
        ],
        centerTitle: false,
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Responsive Page Header
            AppPageHeader(
              title: l10n?.myOrders ?? 'My Orders',
              subtitle: 'Track your packages, business branch orders & payment statuses',
              brandColor: widget.brandColor,
              padding: const EdgeInsets.fromLTRB(20.0, 12.0, 20.0, 8.0),
            ),

            // Horizontal Filter Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Row(
                children: _filters.map((filter) {
                  final isSelected = _selectedFilter == filter;
                  return Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8.0),
                    child: ChoiceChip(
                      label: Text(filter),
                      selected: isSelected,
                      showCheckmark: false,
                      shape: const StadiumBorder(),
                      selectedColor: widget.brandColor.withValues(alpha: 0.18),
                      labelStyle: TextStyle(
                        color: isSelected
                            ? widget.brandColor
                            : (isDark ? Colors.grey.shade300 : Colors.grey.shade800),
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        fontSize: 12,
                      ),
                      side: BorderSide(
                        color: isSelected
                            ? widget.brandColor
                            : (isDark ? const Color(0xFF2C394A) : Colors.grey.shade300),
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _selectedFilter = filter);
                        }
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 6),

            // Orders List / Responsive Grid
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadOrdersFromServer,
                child: orders.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.45,
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24.0),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (_isLoading) ...[
                                      CircularProgressIndicator(color: widget.brandColor),
                                      const SizedBox(height: 16),
                                      const Text(
                                        'Loading your orders from server...',
                                        style: TextStyle(fontSize: 14, color: Colors.grey),
                                      ),
                                    ] else ...[
                                      Icon(Icons.inbox_outlined, size: 56, color: Colors.grey.shade400),
                                      const SizedBox(height: 12),
                                      Text(
                                        'No $_selectedFilter orders found',
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 6),
                                      const Text(
                                        'Pull down to refresh or check back later.',
                                        style: TextStyle(fontSize: 12, color: Colors.grey),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          final isTablet = AppResponsive.isTablet(context);
                          final isLandscape = AppResponsive.isLandscape(context);
                          final useTwoColumns = isTablet || (isLandscape && constraints.maxWidth > 700);

                          if (useTwoColumns) {
                            return GridView.builder(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: AppResponsive.padding(context, vertical: 12.0, defaultHorizontal: 20.0),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 14,
                                mainAxisSpacing: 14,
                                mainAxisExtent: 225,
                              ),
                              itemCount: orders.length,
                              itemBuilder: (context, index) {
                                return _OrderCard(
                                  order: orders[index],
                                  brandColor: widget.brandColor,
                                  isDark: isDark,
                                  onTap: () => _showOrderDetails(orders[index]),
                                  onPayNow: () => _payOrderWithHesabPay(orders[index]),
                                );
                              },
                            );
                          }

                          return ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: AppResponsive.padding(context, vertical: 12.0, defaultHorizontal: 20.0),
                            itemCount: orders.length,
                            separatorBuilder: (context, index) => const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              return _OrderCard(
                                order: orders[index],
                                brandColor: widget.brandColor,
                                isDark: isDark,
                                onTap: () => _showOrderDetails(orders[index]),
                                onPayNow: () => _payOrderWithHesabPay(orders[index]),
                              );
                            },
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final UserOrder order;
  final Color brandColor;
  final bool isDark;
  final VoidCallback onTap;
  final VoidCallback? onPayNow;

  const _OrderCard({
    required this.order,
    required this.brandColor,
    required this.isDark,
    required this.onTap,
    this.onPayNow,
  });

  Widget _buildHesabPayTimerChip() {
    final remaining = PaymentService.instance.getRemainingExpiryTime(order.paymentExpiresAt);
    final isExpired = order.isPaymentExpired;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: isExpired
            ? Colors.red.withValues(alpha: 0.12)
            : Colors.amber.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isExpired
              ? Colors.red.withValues(alpha: 0.3)
              : Colors.amber.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isExpired ? Icons.timer_off_outlined : Icons.timer_outlined,
            size: 11,
            color: isExpired ? Colors.red.shade700 : Colors.amber.shade900,
          ),
          const SizedBox(width: 3),
          Text(
            isExpired
                ? 'Expired'
                : PaymentService.instance.formatCountdown(remaining),
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: isExpired ? Colors.red.shade700 : Colors.amber.shade900,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? const Color(0xFF1B232D) : Colors.white;
    final cardBorder = isDark ? const Color(0xFF2C394A) : Colors.grey.shade200;

    return Material(
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top line: Order Number & Payment Status Badge
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            order.orderNumber,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ),
                        const SizedBox(width: 6),
                        _MyOrdersPageState._buildOrderStatusBadge(order.orderStatus, isDark),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  if (order.isHesabPay && order.paymentStatus == OrderPaymentStatus.unpaid) ...[
                    _buildHesabPayTimerChip(),
                    const SizedBox(width: 6),
                  ],
                  _MyOrdersPageState._buildPaymentBadge(order.paymentStatus, isDark),
                ],
              ),
              const SizedBox(height: 10),

              // Business Name and Branch
              Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: brandColor.withValues(alpha: 0.15),
                    backgroundImage: order.businessAvatarUrl != null
                        ? NetworkImage(order.businessAvatarUrl!)
                        : null,
                    child: order.businessAvatarUrl == null
                        ? Icon(Icons.storefront_rounded, size: 14, color: brandColor)
                        : null,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.businessName,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          order.branchName,
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    AppDateFormatter.formatShortDate(order.orderDate),
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Summary of items
              Text(
                order.items.map((i) => '${i.quantity}x ${i.title}').join(', '),
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const Spacer(),

              // Bottom row: Total Amount + Details action
              const Divider(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Text(
                          'Total: ',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                          ),
                        ),
                        PriceTag(
                          price: NumberFormat('#,###').format(order.totalAmount),
                          fontSize: 15,
                          brandColor: brandColor,
                          isDark: isDark,
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (order.isHesabPay && order.paymentStatus == OrderPaymentStatus.unpaid && onPayNow != null) ...[
                        InkWell(
                          onTap: onPayNow,
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: brandColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.payment_rounded, size: 12, color: brandColor),
                                const SizedBox(width: 4),
                                Text(
                                  order.isPaymentExpired ? 'Renew' : 'Pay',
                                  style: TextStyle(
                                    color: brandColor,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        'Details',
                        style: TextStyle(
                          color: brandColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(Icons.chevron_right_rounded, size: 16, color: brandColor),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
