/// Result of querying order or invoice payment status from the backend.
class PaymentVerificationResult {
  /// Whether the associated order or invoice is confirmed paid.
  final bool isPaid;

  /// Human-readable status string (`Paid`, `Pending`, etc.).
  final String status;

  /// Monetary amount already paid.
  final double paidAmount;

  /// Total payable amount on the invoice/order.
  final double grandTotal;

  /// Remaining unpaid balance (`max(0, grandTotal - paidAmount)`).
  final double dueAmount;

  /// Associated order number, if available.
  final String? orderNumber;

  /// Associated invoice number, if available.
  final String? invoiceNumber;

  /// Temporary checkout URL, if available.
  final String? paymentUrl;

  /// Expiration timestamp for a temporary payment link, if known.
  final DateTime? expiresAt;

  /// Optional status or diagnostic message.
  final String? message;

  /// Creates a [PaymentVerificationResult].
  const PaymentVerificationResult({
    required this.isPaid,
    required this.status,
    required this.paidAmount,
    required this.grandTotal,
    required this.dueAmount,
    this.orderNumber,
    this.invoiceNumber,
    this.paymentUrl,
    this.expiresAt,
    this.message,
  });

  /// Constructs an unpaid [PaymentVerificationResult].
  factory PaymentVerificationResult.unpaid({
    String status = 'Pending',
    double paidAmount = 0.0,
    double grandTotal = 0.0,
    String? orderNumber,
    String? invoiceNumber,
    String? paymentUrl,
    DateTime? expiresAt,
    String? message,
  }) {
    return PaymentVerificationResult(
      isPaid: false,
      status: status,
      paidAmount: paidAmount,
      grandTotal: grandTotal,
      dueAmount: (grandTotal - paidAmount).clamp(0.0, double.infinity),
      orderNumber: orderNumber,
      invoiceNumber: invoiceNumber,
      paymentUrl: paymentUrl,
      expiresAt: expiresAt,
      message: message,
    );
  }

  /// Constructs a paid [PaymentVerificationResult].
  factory PaymentVerificationResult.paid({
    double paidAmount = 0.0,
    double grandTotal = 0.0,
    String? orderNumber,
    String? invoiceNumber,
    String? message,
  }) {
    return PaymentVerificationResult(
      isPaid: true,
      status: 'Paid',
      paidAmount: paidAmount > 0 ? paidAmount : grandTotal,
      grandTotal: grandTotal,
      dueAmount: 0.0,
      orderNumber: orderNumber,
      invoiceNumber: invoiceNumber,
      message: message,
    );
  }
}
