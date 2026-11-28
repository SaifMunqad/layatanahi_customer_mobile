import 'package:layatanahi_mobile/models/payment_sample_data.dart';

/// Lifecycle status of a customer payment or invoice record.
enum PaymentRecordStatus {
  /// Invoice has been paid in full.
  paid,

  /// Payment has not been completed yet.
  pending,

  /// Invoice has been partially paid.
  partial,

  /// Payment was refunded.
  refunded,

  /// Payment attempt failed.
  failed,
}

/// Payment or invoice transaction record displayed in payment history.
class PaymentRecord {
  /// Backend payment record ID, if available.
  final int? id;

  /// External or internal transaction reference identifier.
  final String transactionId;

  /// Associated order number.
  final String orderNumber;

  /// Associated invoice number, if available.
  final String? invoiceNumber;

  /// Merchant business name.
  final String businessName;

  /// Merchant branch name.
  final String branchName;

  /// Optional avatar URL for the merchant.
  final String? businessAvatarUrl;

  /// Primary amount displayed on the payment card.
  final double amount;

  /// Grand total of the underlying invoice.
  final double grandTotal;

  /// Total amount paid so far.
  final double paidAmount;

  /// Remaining unpaid balance.
  final double dueAmount;

  /// Parsed status of the payment record.
  final PaymentRecordStatus status;

  /// Timestamp of the payment or invoice.
  final DateTime date;

  /// Payment method label.
  final String paymentMethod;

  /// Short summary of the purchase or invoice.
  final String purchaseDescription;

  /// Receipt number, if issued.
  final String? receiptNumber;

  /// Associated invoice ID used for payment initiation.
  final int? invoiceId;

  /// Associated order ID.
  final int? orderId;

  /// Optional HesabPay or gateway redirect URL.
  final String? paymentUrl;

  /// Optional expiration timestamp for [paymentUrl].
  final DateTime? expiresAt;

  /// Optional gateway session ID.
  final String? sessionId;

  /// Explicit server-driven flag indicating whether online payment is allowed.
  final bool? canPayFlag;

  /// Raw purchased line items included on the invoice.
  final List<Map<String, dynamic>> items;

  /// Raw payment attempts or installments attached to the invoice.
  final List<Map<String, dynamic>> payments;

  /// Creates a [PaymentRecord].
  const PaymentRecord({
    this.id,
    required this.transactionId,
    required this.orderNumber,
    this.invoiceNumber,
    required this.businessName,
    required this.branchName,
    this.businessAvatarUrl,
    required this.amount,
    this.grandTotal = 0.0,
    this.paidAmount = 0.0,
    this.dueAmount = 0.0,
    required this.status,
    required this.date,
    required this.paymentMethod,
    required this.purchaseDescription,
    this.receiptNumber,
    this.invoiceId,
    this.orderId,
    this.paymentUrl,
    this.expiresAt,
    this.sessionId,
    this.canPayFlag,
    this.items = const [],
    this.payments = const [],
  });

  /// Whether this record uses HesabPay.
  bool get isHesabPay => paymentMethod.toLowerCase().contains('hesabpay');

  /// Whether [expiresAt] has passed.
  bool get isExpired => expiresAt != null && DateTime.now().isAfter(expiresAt!);

  /// Whether the user can initiate online payment for this record.
  bool get canPay {
    if (canPayFlag != null) return canPayFlag!;
    return (status == PaymentRecordStatus.pending ||
            status == PaymentRecordStatus.partial ||
            status == PaymentRecordStatus.failed) &&
        invoiceId != null &&
        invoiceId! > 0;
  }

  /// Derives a [PaymentRecordStatus] from a raw backend payload.
  static PaymentRecordStatus parseStatus(
    Map<String, dynamic> map, {
    double grandTotal = 0.0,
    double paidAmount = 0.0,
    double dueAmount = 0.0,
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
        (grandTotal > 0 && paidAmount >= grandTotal && dueAmount <= 0)) {
      return PaymentRecordStatus.paid;
    }
    if (statusStr == 'refunded') return PaymentRecordStatus.refunded;
    if (statusStr == 'failed') return PaymentRecordStatus.failed;
    if (statusStr == 'partially_paid' ||
        statusStr == 'partial' ||
        (paidAmount > 0 && paidAmount < grandTotal)) {
      return PaymentRecordStatus.partial;
    }
    return PaymentRecordStatus.pending;
  }

  /// Parses a [PaymentRecord] from a backend API map.
  factory PaymentRecord.fromMap(Map<String, dynamic> p) {
    final inv = p['invoice'] is Map
        ? Map<String, dynamic>.from(p['invoice'] as Map)
        : <String, dynamic>{};
    final ord = p['order'] is Map
        ? Map<String, dynamic>.from(p['order'] as Map)
        : <String, dynamic>{};

    final grandTot = double.tryParse(p['grand_total']?.toString() ?? '') ??
        double.tryParse(inv['grand_total']?.toString() ?? '') ??
        double.tryParse(p['amount']?.toString() ?? '') ??
        double.tryParse(p['total_amount']?.toString() ?? '') ??
        double.tryParse(p['total']?.toString() ?? '') ??
        0.0;
    final paidAmt = double.tryParse(p['paid_amount']?.toString() ?? '') ??
        double.tryParse(p['amount_paid']?.toString() ?? '') ??
        double.tryParse(inv['paid_amount']?.toString() ?? '') ??
        0.0;
    final dueAmt = double.tryParse(p['due_amount']?.toString() ?? '') ??
        double.tryParse(p['balance_due']?.toString() ?? '') ??
        (grandTot - paidAmt).clamp(0.0, double.infinity);

    final status = parseStatus(
      p,
      grandTotal: grandTot,
      paidAmount: paidAmt,
      dueAmount: dueAmt,
    );

    final displayAmt = grandTot > 0
        ? grandTot
        : (double.tryParse(p['amount']?.toString() ?? '') ?? paidAmt);

    DateTime parsedDate;
    final rawDate =
        p['date'] ?? p['paid_at'] ?? p['payment_date'] ?? p['created_at'];
    try {
      parsedDate = rawDate != null
          ? DateTime.parse(rawDate.toString())
          : DateTime.now();
    } catch (_) {
      parsedDate = DateTime.now();
    }

    DateTime? exp;
    final rawExp = p['payment_expires_at'] ?? p['expires_at'];
    if (rawExp != null) {
      try {
        exp = DateTime.parse(rawExp.toString());
      } catch (_) {}
    } else if (p['payment_method']
                ?.toString()
                .toLowerCase()
                .contains('hesabpay') ==
            true &&
        status != PaymentRecordStatus.paid &&
        p['payment_url'] != null) {
      exp = parsedDate.add(const Duration(minutes: 30));
    }

    final avatarRaw = p['business_avatar_url']?.toString();
    final validAvatar = (avatarRaw != null &&
            avatarRaw.isNotEmpty &&
            avatarRaw.startsWith('http'))
        ? avatarRaw
        : null;

    final rawItems =
        p['items'] ?? inv['purchase_products'] ?? p['purchase_products'];
    final itemsList = rawItems is List
        ? rawItems
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList()
        : <Map<String, dynamic>>[];
    final rawPayments = p['payments'] ?? inv['payments'];
    final paymentsList = rawPayments is List
        ? rawPayments
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList()
        : <Map<String, dynamic>>[];

    final dynamic rawCanPay = p['can_pay'] ?? inv['can_pay'];
    final canPayFlag = rawCanPay is bool
        ? rawCanPay
        : (rawCanPay == 1 ? true : (rawCanPay == 0 ? false : null));

    final parsedId = int.tryParse(p['id']?.toString() ?? '');
    final parsedInvoiceId = int.tryParse(
      (p['invoice_id'] ??
                  inv['id'] ??
                  (p['invoice_number'] != null ? p['id'] : null))
              ?.toString() ??
          '',
    );
    final parsedOrderId =
        int.tryParse((p['order_id'] ?? ord['id'])?.toString() ?? '');
    final invoiceNumber =
        p['invoice_number']?.toString() ?? inv['invoice_number']?.toString();
    final orderNumber = p['order_number']?.toString() ??
        ord['order_number']?.toString() ??
        (parsedOrderId != null
            ? '#ORD-$parsedOrderId'
            : (invoiceNumber ?? '#PAY-${parsedId ?? 'N/A'}'));

    return PaymentRecord(
      id: parsedId,
      transactionId: p['transaction_id']?.toString() ??
          p['reference']?.toString() ??
          p['receipt_number']?.toString() ??
          invoiceNumber ??
          'TXN-${parsedId ?? orderNumber.replaceAll('#', '')}',
      orderNumber: orderNumber,
      invoiceNumber: invoiceNumber,
      businessName: p['business_name']?.toString() ?? 'Layatanahi Store',
      branchName: p['branch_name']?.toString() ?? 'Main Branch',
      businessAvatarUrl: validAvatar,
      amount: displayAmt,
      grandTotal: grandTot > 0 ? grandTot : displayAmt,
      paidAmount: paidAmt > 0
          ? paidAmt
          : (status == PaymentRecordStatus.paid ? displayAmt : 0.0),
      dueAmount: status == PaymentRecordStatus.paid ? 0.0 : dueAmt,
      status: status,
      date: parsedDate,
      paymentMethod: p['payment_method']?.toString() ?? 'HesabPay',
      purchaseDescription: p['purchase_description']?.toString() ??
          (invoiceNumber != null ? 'Invoice $invoiceNumber' : 'Order Payment'),
      receiptNumber: p['receipt_number']?.toString() ??
          invoiceNumber ??
          'RCP-${parsedInvoiceId ?? parsedId ?? orderNumber.replaceAll('#', '')}',
      invoiceId: parsedInvoiceId,
      orderId: parsedOrderId,
      paymentUrl: p['payment_url']?.toString(),
      expiresAt: exp,
      sessionId: p['session_id']?.toString(),
      canPayFlag: canPayFlag,
      items: itemsList,
      payments: paymentsList,
    );
  }

  /// Sample payment records used for offline previews and tests.
  static List<PaymentRecord> samplePayments = samplePaymentRecords;
}
