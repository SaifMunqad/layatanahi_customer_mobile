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
  final int? invoiceId;
  final int? orderId;
  final String? paymentUrl;
  final DateTime? expiresAt;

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
    this.invoiceId,
    this.orderId,
    this.paymentUrl,
    this.expiresAt,
  });

  bool get isHesabPay => paymentMethod.toLowerCase().contains('hesabpay');
  bool get isExpired => expiresAt != null && DateTime.now().isAfter(expiresAt!);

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
/// - Interactive digital receipt modal with HesabPay 30-minute expiry countdown and direct retry.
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
  Timer? _countdownTimer;
  bool _isLoading = false;

  final List<String> _filters = ['All', 'Paid', 'Pending', 'Refunded'];

  @override
  void initState() {
    super.initState();
    AppDataManager.instance.addListener(_onAppDataChanged);
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    _loadPaymentsFromServer();
  }

  Future<void> _loadPaymentsFromServer() async {
    setState(() => _isLoading = true);
    try {
      await AppDataManager.instance.fetchUserPayments(forceRefresh: true);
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

  List<PaymentRecord> get _allPayments {
    final liveRecords = <PaymentRecord>[];
    for (final o in AppDataManager.instance.orders) {
      final statusStr = o['payment_status']?.toString().toLowerCase() ?? 'unpaid';
      final isPaid = statusStr == 'paid' || statusStr == 'completed';
      final payMethod = o['payment_method']?.toString() ?? 'HesabPay';
      DateTime parsedDate;
      final rawDate = o['created_at'] ?? o['order_date'] ?? o['date'];
      try {
        parsedDate = rawDate != null ? DateTime.parse(rawDate.toString()) : DateTime.now();
      } catch (_) {
        parsedDate = DateTime.now();
      }

      DateTime? exp;
      if (o['payment_expires_at'] != null) {
        try {
          exp = DateTime.parse(o['payment_expires_at'].toString());
        } catch (_) {}
      } else if (payMethod.toLowerCase().contains('hesabpay') && !isPaid) {
        exp = parsedDate.add(const Duration(minutes: 30));
      }

      String desc = 'Order Purchase';
      if (o['items'] is List && (o['items'] as List).isNotEmpty) {
        final titles = (o['items'] as List).map((it) {
          if (it is Map) {
            return it['product_name'] ??
                it['title'] ??
                it['name'] ??
                (it['product'] is Map ? it['product']['name'] : null);
          }
          return it.toString();
        }).where((t) => t != null && t.toString().trim().isNotEmpty).toList();
        if (titles.isNotEmpty) {
          desc = titles.take(2).join(', ');
          if (titles.length > 2) desc += ' +${titles.length - 2} more';
        }
      }

      final double amount = double.tryParse(o['total_price']?.toString() ?? '') ??
          double.tryParse(o['grand_total']?.toString() ?? '') ??
          double.tryParse(o['total']?.toString() ?? '') ??
          double.tryParse(o['amount']?.toString() ?? '') ??
          0.0;

      final ordNum = o['order_number']?.toString() ??
          o['order_no']?.toString() ??
          (o['id'] != null ? '#ORD-${o['id']}' : '#ORD');

      final avatarRaw = o['business_avatar_url']?.toString();
      final validAvatar = (avatarRaw != null && avatarRaw.isNotEmpty && avatarRaw.startsWith('http'))
          ? avatarRaw
          : null;

      liveRecords.add(PaymentRecord(
        transactionId: o['transaction_id']?.toString() ?? 'TXN-${ordNum.replaceAll('#', '')}',
        orderNumber: ordNum,
        businessName: o['business_name']?.toString() ?? 'Layatanahi Store',
        branchName: o['branch_name']?.toString() ?? 'Main Branch',
        businessAvatarUrl: validAvatar,
        amount: amount,
        status: isPaid ? PaymentRecordStatus.paid : PaymentRecordStatus.pending,
        date: parsedDate,
        paymentMethod: payMethod,
        purchaseDescription: desc,
        receiptNumber: o['receipt_number']?.toString() ?? 'RCP-${o['invoice_id'] ?? o['id'] ?? ordNum.replaceAll('#', '')}',
        invoiceId: int.tryParse(o['invoice_id']?.toString() ?? ''),
        orderId: int.tryParse(o['id']?.toString() ?? ''),
        paymentUrl: o['payment_url']?.toString(),
        expiresAt: exp,
      ));
    }
    // For authenticated users, strictly return live records with zero random/mock data
    if (AppController.instance.isLoggedIn) {
      return liveRecords;
    }
    // Only in unauthenticated test/demo mode when empty
    if (liveRecords.isEmpty) {
      return PaymentRecord.samplePayments;
    }
    return liveRecords;
  }

  List<PaymentRecord> get _filteredPayments {
    final all = _allPayments;
    if (_selectedFilter == 'All') return all;
    return all.where((payment) {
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

  Future<void> _payWithHesabPay(PaymentRecord payment) async {
    String? url = payment.paymentUrl;
    final bool expired = payment.isExpired;

    if (expired || url == null || url.isEmpty) {
      if (payment.invoiceId != null) {
        AppToast.info('Renewing temporary payment link...');
        final session = await PaymentService.instance.createHesabPaySession(payment.invoiceId!);
        if (session != null && session['payment_url'] != null) {
          url = session['payment_url'].toString();
          final expiresAt = DateTime.now().add(PaymentService.linkValidityDuration);
          await AppDataManager.instance.saveOrUpdateOrder({
            'id': payment.orderId?.toString() ?? '',
            'order_number': payment.orderNumber,
            'payment_url': url,
            'payment_expires_at': expiresAt.toIso8601String(),
          });
        }
      }
    }

    url ??= 'https://developers.hesab.com/checkout/demo-session?order=${payment.orderId ?? 1}';

    if (!mounted) return;
    await AppOverlayBrowser.show(
      context,
      url: url,
      title: 'HesabPay Secure Checkout',
      brandColor: widget.brandColor,
    );

    if (mounted) {
      await _verifyPaymentStatus(payment);
    }
  }

  Future<void> _verifyPaymentStatus(PaymentRecord payment) async {
    AppToast.info('Verifying payment with HesabPay...');
    final res = await PaymentService.instance.checkOrderPaymentStatus(
      orderId: payment.orderId ?? int.tryParse(payment.orderNumber.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0,
      invoiceId: payment.invoiceId,
    );

    if (!mounted) return;
    if (res.isPaid) {
      AppToast.success('Payment verified & marked as Paid!');
    } else {
      AppToast.info('Payment still pending / unpaid.');
    }
    setState(() {});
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

              // HesabPay 30-Minute Temporary Link Banner inside receipt
              if (payment.isHesabPay && payment.status == PaymentRecordStatus.pending) ...[
                Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: payment.isExpired
                        ? Colors.red.withValues(alpha: 0.10)
                        : Colors.amber.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: payment.isExpired
                          ? Colors.red.withValues(alpha: 0.3)
                          : Colors.amber.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            payment.isExpired ? Icons.timer_off_outlined : Icons.timer_outlined,
                            size: 16,
                            color: payment.isExpired ? Colors.red.shade700 : Colors.amber.shade900,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              payment.isExpired
                                  ? 'Payment link expired (30 min limit)'
                                  : 'Expires in: ${PaymentService.instance.formatCountdown(PaymentService.instance.getRemainingExpiryTime(payment.expiresAt))} (30 min limit)',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: payment.isExpired ? Colors.red.shade700 : Colors.amber.shade900,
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
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              onPressed: () {
                                Navigator.of(ctx).pop();
                                _payWithHesabPay(payment);
                              },
                              icon: const Icon(Icons.payment_rounded, size: 16),
                              label: Text(
                                payment.isExpired ? 'Renew Link' : 'Pay with HesabPay',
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
                            onPressed: () {
                              Navigator.of(ctx).pop();
                              _verifyPaymentStatus(payment);
                            },
                            child: const Text('Check Status', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],

              const Divider(),
              const SizedBox(height: 12),

              _buildReceiptRow('Order Reference', payment.orderNumber, isDark),
              _buildReceiptRow('Business Name', payment.businessName, isDark),
              _buildReceiptRow('Branch', payment.branchName, isDark),
              _buildReceiptRow('Purchase Description', payment.purchaseDescription, isDark),
              _buildReceiptRow('Payment Method', payment.paymentMethod, isDark),
              _buildReceiptRow(
                'Date & Time',
                AppDateFormatter.formatDateTime(payment.date),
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
        icon = Icons.verified_rounded;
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

    final totalPaid = payments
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
        actions: [
          IconButton(
            icon: _isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh payments',
            onPressed: _isLoading ? null : _loadPaymentsFromServer,
          ),
        ],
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
                          '${payments.length}',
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
                          '${payments.where((p) => p.status == PaymentRecordStatus.pending).length}',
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
              child: RefreshIndicator(
                onRefresh: _loadPaymentsFromServer,
                child: payments.isEmpty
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
                                        'Loading your payments from server...',
                                        style: TextStyle(fontSize: 14, color: Colors.grey),
                                      ),
                                    ] else ...[
                                      Icon(Icons.receipt_long_outlined, size: 56, color: Colors.grey.shade400),
                                      const SizedBox(height: 12),
                                      Text(
                                        'No $_selectedFilter payments found',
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
                            physics: const AlwaysScrollableScrollPhysics(),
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

  Widget _buildHesabPayTimerChip() {
    final remaining = PaymentService.instance.getRemainingExpiryTime(payment.expiresAt);
    final isExpired = payment.isExpired;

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
            isExpired ? 'Expired' : PaymentService.instance.formatCountdown(remaining),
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
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (payment.isHesabPay && payment.status == PaymentRecordStatus.pending) ...[
                        _buildHesabPayTimerChip(),
                        const SizedBox(width: 6),
                      ],
                      _MyPaymentsPageState._buildStatusBadge(payment.status),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Business Name & Branch
              Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: brandColor.withValues(alpha: 0.15),
                    backgroundImage: (payment.businessAvatarUrl != null &&
                            payment.businessAvatarUrl!.isNotEmpty &&
                            payment.businessAvatarUrl!.startsWith('http'))
                        ? NetworkImage(payment.businessAvatarUrl!)
                        : null,
                    child: (payment.businessAvatarUrl == null ||
                            payment.businessAvatarUrl!.isEmpty ||
                            !payment.businessAvatarUrl!.startsWith('http'))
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
                    AppDateFormatter.formatShortDate(payment.date),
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
