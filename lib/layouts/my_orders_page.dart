import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:layatanahi_mobile/components/app_page_header.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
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

  const UserOrder({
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
  });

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

  final List<String> _filters = ['All', 'In Transit', 'Processing', 'Delivered', 'Cancelled'];

  List<UserOrder> get _filteredOrders {
    if (_selectedFilter == 'All') return UserOrder.sampleOrders;
    return UserOrder.sampleOrders.where((order) {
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

  void _showOrderDetails(UserOrder order) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
          initialChildSize: 0.72,
          minChildSize: 0.4,
          maxChildSize: 0.92,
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
                            DateFormat('MMMM d, y • h:mm a').format(order.orderDate),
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
    final icon = isPaid ? Icons.check_circle_outline_rounded : Icons.pending_outlined;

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
              child: orders.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.inbox_outlined, size: 56, color: Colors.grey.shade400),
                            const SizedBox(height: 12),
                            Text(
                              'No $_selectedFilter orders found',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final isTablet = AppResponsive.isTablet(context);
                        final isLandscape = AppResponsive.isLandscape(context);
                        final useTwoColumns = isTablet || (isLandscape && constraints.maxWidth > 700);

                        if (useTwoColumns) {
                          return GridView.builder(
                            padding: AppResponsive.padding(context, vertical: 12.0, defaultHorizontal: 20.0),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 14,
                              mainAxisSpacing: 14,
                              mainAxisExtent: 215,
                            ),
                            itemCount: orders.length,
                            itemBuilder: (context, index) {
                              return _OrderCard(
                                order: orders[index],
                                brandColor: widget.brandColor,
                                isDark: isDark,
                                onTap: () => _showOrderDetails(orders[index]),
                              );
                            },
                          );
                        }

                        return ListView.separated(
                          padding: AppResponsive.padding(context, vertical: 12.0, defaultHorizontal: 20.0),
                          itemCount: orders.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            return _OrderCard(
                              order: orders[index],
                              brandColor: widget.brandColor,
                              isDark: isDark,
                              onTap: () => _showOrderDetails(orders[index]),
                            );
                          },
                        );
                      },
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

  const _OrderCard({
    required this.order,
    required this.brandColor,
    required this.isDark,
    required this.onTap,
  });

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
                  const SizedBox(width: 8),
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
                    DateFormat('MMM d').format(order.orderDate),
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
