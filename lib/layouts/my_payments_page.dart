import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:layatanahi_mobile/components/app_page_header.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

/// Payment lifecycle status.
enum PaymentRecordStatus {
  paid,
  pending,
  refunded,
  failed,
}

/// Model representing a payment transaction record.
class PaymentRecord {
  final String transactionId;
  final String orderNumber;
  final String businessName;
  final String branchName;
  final String? businessAvatarUrl;
  final double amount;
  final PaymentRecordStatus status;
  final DateTime date;
  final String paymentMethod;
  final String purchaseDescription;
  final String? receiptNumber;

  const PaymentRecord({
    required this.transactionId,
    required this.orderNumber,
    required this.businessName,
    required this.branchName,
    this.businessAvatarUrl,
    required this.amount,
    required this.status,
    required this.date,
    required this.paymentMethod,
    required this.purchaseDescription,
    this.receiptNumber,
  });

  static List<PaymentRecord> samplePayments = [
    PaymentRecord(
      transactionId: 'TXN-9021481',
      orderNumber: '#LAY-90214',
      businessName: 'Aryana Tech Hub',
      branchName: 'Shahr-e Naw Branch',
      businessAvatarUrl: 'https://images.unsplash.com/photo-1531297484001-80022131f5a1?w=150&q=80',
      amount: 89000,
      status: PaymentRecordStatus.paid,
      date: DateTime.now().subtract(const Duration(hours: 3, minutes: 12)),
      paymentMethod: 'HesabPay Digital Wallet',
      purchaseDescription: 'Apple MacBook Pro M3 Max 16" & Magic Mouse',
      receiptNumber: 'RCP-2026-9021',
    ),
    PaymentRecord(
      transactionId: 'TXN-8842109',
      orderNumber: '#LAY-88421',
      businessName: 'Kabul Carpet & Craft Co.',
      branchName: 'Karte Parwan Showroom',
      businessAvatarUrl: 'https://images.unsplash.com/photo-1600121848594-d8644e57abab?w=150&q=80',
      amount: 18500,
      status: PaymentRecordStatus.paid,
      date: DateTime.now().subtract(const Duration(days: 2, hours: 4)),
      paymentMethod: 'Visa Card •••• 4291',
      purchaseDescription: 'Handwoven Wool Turkmen Runner (2x6m)',
      receiptNumber: 'RCP-2026-8842',
    ),
    PaymentRecord(
      transactionId: 'TXN-7631940',
      orderNumber: '#LAY-76319',
      businessName: 'Khorasan Saffron & Dry Fruits',
      branchName: 'Dehbori Branch',
      businessAvatarUrl: 'https://images.unsplash.com/photo-1596040033229-a9821ebd058d?w=150&q=80',
      amount: 3400,
      status: PaymentRecordStatus.pending,
      date: DateTime.now().subtract(const Duration(days: 5, hours: 1)),
      paymentMethod: 'Cash on Delivery (Pending at Branch)',
      purchaseDescription: 'Super Negin Saffron (10g) & Salted Pistachios',
      receiptNumber: 'RCP-2026-7631',
    ),
    PaymentRecord(
      transactionId: 'TXN-6410294',
      orderNumber: '#LAY-64102',
      businessName: 'Pamir Leatherworks',
      branchName: 'Kabul City Center Branch',
      businessAvatarUrl: 'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?w=150&q=80',
      amount: 4800,
      status: PaymentRecordStatus.paid,
      date: DateTime.now().subtract(const Duration(days: 12)),
      paymentMethod: 'Bakhtar Bank Transfer',
      purchaseDescription: 'Genuine Full-Grain Leather Briefcase',
      receiptNumber: 'RCP-2026-6410',
    ),
    PaymentRecord(
      transactionId: 'TXN-5219088',
      orderNumber: '#LAY-52190',
      businessName: 'Safir Electronics',
      branchName: 'Wazir Akbar Khan Outlet',
      businessAvatarUrl: 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=150&q=80',
      amount: 14500,
      status: PaymentRecordStatus.refunded,
      date: DateTime.now().subtract(const Duration(days: 20)),
      paymentMethod: 'Mastercard •••• 8832 (Refunded)',
      purchaseDescription: 'Sony WH-1000XM5 Wireless Headphones (Return Refund)',
      receiptNumber: 'RCP-2026-5219',
    ),
  ];
}

/// Dedicated My Payments page layout.
///
/// Features:
/// - Displays purchase/order details, payment amount with "price + AFN", and clear status.
/// - Shows verified seller business & branch for transparency.
/// - Payment summary header (Total paid, completed transactions, pending).
/// - Interactive digital receipt modal.
/// - Fully responsive across mobile, tablet portrait, and wide landscape.
class MyPaymentsPage extends StatefulWidget {
  final Color brandColor;

  const MyPaymentsPage({
    super.key,
    this.brandColor = Colors.cyan,
  });

  @override
  State<MyPaymentsPage> createState() => _MyPaymentsPageState();
}

class _MyPaymentsPageState extends State<MyPaymentsPage> {
  String _selectedFilter = 'All';

  final List<String> _filters = ['All', 'Paid', 'Pending', 'Refunded'];

  List<PaymentRecord> get _filteredPayments {
    if (_selectedFilter == 'All') return PaymentRecord.samplePayments;
    return PaymentRecord.samplePayments.where((payment) {
      switch (_selectedFilter) {
        case 'Paid':
          return payment.status == PaymentRecordStatus.paid;
        case 'Pending':
          return payment.status == PaymentRecordStatus.pending;
        case 'Refunded':
          return payment.status == PaymentRecordStatus.refunded;
        default:
          return true;
      }
    }).toList();
  }

  void _showReceiptSheet(PaymentRecord payment) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF1B232D) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Payment Receipt',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        payment.transactionId,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                  _buildStatusBadge(payment.status),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 12),

              _buildReceiptRow('Order Reference', payment.orderNumber, isDark),
              _buildReceiptRow('Business Name', payment.businessName, isDark),
              _buildReceiptRow('Branch', payment.branchName, isDark),
              _buildReceiptRow('Purchase Description', payment.purchaseDescription, isDark),
              _buildReceiptRow('Payment Method', payment.paymentMethod, isDark),
              _buildReceiptRow(
                'Date & Time',
                DateFormat('MMMM d, y • h:mm a').format(payment.date),
                isDark,
              ),
              if (payment.receiptNumber != null)
                _buildReceiptRow('Receipt ID', payment.receiptNumber!, isDark),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 12),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Amount Paid',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  PriceTag(
                    price: NumberFormat('#,###').format(payment.amount),
                    fontSize: 18,
                    brandColor: widget.brandColor,
                    isDark: isDark,
                  ),
                ],
              ),
              const SizedBox(height: 24),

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
                  child: const Text('Close Receipt', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildReceiptRow(String label, String value, bool isDark) {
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

  static Widget _buildStatusBadge(PaymentRecordStatus status) {
    Color color;
    String text;
    IconData icon;

    switch (status) {
      case PaymentRecordStatus.paid:
        color = const Color(0xFF10B981);
        text = 'PAID';
        icon = Icons.check_circle_outline_rounded;
        break;
      case PaymentRecordStatus.pending:
        color = const Color(0xFFF59E0B);
        text = 'PENDING';
        icon = Icons.pending_outlined;
        break;
      case PaymentRecordStatus.refunded:
        color = const Color(0xFF3B82F6);
        text = 'REFUNDED';
        icon = Icons.replay_rounded;
        break;
      case PaymentRecordStatus.failed:
        color = const Color(0xFFEF4444);
        text = 'FAILED';
        icon = Icons.error_outline_rounded;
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
              letterSpacing: 0.5,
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
    final payments = _filteredPayments;

    final totalPaid = PaymentRecord.samplePayments
        .where((p) => p.status == PaymentRecordStatus.paid)
        .fold<double>(0, (sum, p) => sum + p.amount);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded),
          tooltip: l10n?.back ?? 'Back',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          l10n?.myPayments ?? 'My Payments',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Page Header
            AppPageHeader(
              title: l10n?.myPayments ?? 'My Payments',
              subtitle: 'Transaction history, payment statuses & branch billing receipts',
              brandColor: widget.brandColor,
              padding: const EdgeInsets.fromLTRB(20.0, 12.0, 20.0, 8.0),
            ),

            // Financial Summary Card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      widget.brandColor.withValues(alpha: isDark ? 0.20 : 0.12),
                      widget.brandColor.withValues(alpha: isDark ? 0.08 : 0.04),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: widget.brandColor.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Paid',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        PriceTag(
                          price: NumberFormat('#,###').format(totalPaid),
                          fontSize: 16,
                          brandColor: widget.brandColor,
                          isDark: isDark,
                        ),
                      ],
                    ),
                    Container(
                      width: 1,
                      height: 32,
                      color: widget.brandColor.withValues(alpha: 0.25),
                    ),
                    Column(
                      children: [
                        Text(
                          'Transactions',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${PaymentRecord.samplePayments.length}',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    Container(
                      width: 1,
                      height: 32,
                      color: widget.brandColor.withValues(alpha: 0.25),
                    ),
                    Column(
                      children: [
                        Text(
                          'Pending',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${PaymentRecord.samplePayments.where((p) => p.status == PaymentRecordStatus.pending).length}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFF59E0B),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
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

            // Payments List / Responsive Grid
            Expanded(
              child: payments.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.receipt_long_outlined, size: 56, color: Colors.grey.shade400),
                            const SizedBox(height: 12),
                            Text(
                              'No $_selectedFilter payments found',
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
                              mainAxisExtent: 195,
                            ),
                            itemCount: payments.length,
                            itemBuilder: (context, index) {
                              return _PaymentCard(
                                payment: payments[index],
                                brandColor: widget.brandColor,
                                isDark: isDark,
                                onTap: () => _showReceiptSheet(payments[index]),
                              );
                            },
                          );
                        }

                        return ListView.separated(
                          padding: AppResponsive.padding(context, vertical: 12.0, defaultHorizontal: 20.0),
                          itemCount: payments.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            return _PaymentCard(
                              payment: payments[index],
                              brandColor: widget.brandColor,
                              isDark: isDark,
                              onTap: () => _showReceiptSheet(payments[index]),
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

class _PaymentCard extends StatelessWidget {
  final PaymentRecord payment;
  final Color brandColor;
  final bool isDark;
  final VoidCallback onTap;

  const _PaymentCard({
    required this.payment,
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
              // Order Number & Status Badge
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.receipt_rounded, size: 16, color: brandColor),
                      const SizedBox(width: 6),
                      Text(
                        payment.orderNumber,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ],
                  ),
                  _MyPaymentsPageState._buildStatusBadge(payment.status),
                ],
              ),
              const SizedBox(height: 10),

              // Business Name & Branch
              Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: brandColor.withValues(alpha: 0.15),
                    backgroundImage: payment.businessAvatarUrl != null
                        ? NetworkImage(payment.businessAvatarUrl!)
                        : null,
                    child: payment.businessAvatarUrl == null
                        ? Icon(Icons.storefront_rounded, size: 14, color: brandColor)
                        : null,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          payment.businessName,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          payment.branchName,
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
                    DateFormat('MMM d').format(payment.date),
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Description
              Text(
                payment.purchaseDescription,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const Spacer(),

              // Divider and Amount
              const Divider(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      payment.paymentMethod,
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  PriceTag(
                    price: NumberFormat('#,###').format(payment.amount),
                    fontSize: 15,
                    brandColor: brandColor,
                    isDark: isDark,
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
