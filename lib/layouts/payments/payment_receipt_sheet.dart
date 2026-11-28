import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/payments/payment_helpers.dart';
import 'package:layatanahi_mobile/layouts/payments/payment_receipt_sections.dart';
import 'package:layatanahi_mobile/models/payment_record.dart';
import 'package:layatanahi_mobile/services/app_date_formatter.dart';
import 'package:layatanahi_mobile/services/payment_service.dart';

/// Displays the full billing receipt bottom sheet for [initialPayment].
void showPaymentReceiptSheet(
  BuildContext context, {
  required PaymentRecord initialPayment,
  required Color brandColor,
  required ValueChanged<PaymentRecord> onPayWithHesabPay,
  required ValueChanged<PaymentRecord> onVerifyPayment,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: isDark ? const Color(0xFF1B232D) : Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _PaymentReceiptSheetBody(
      initialPayment: initialPayment,
      brandColor: brandColor,
      onPayWithHesabPay: onPayWithHesabPay,
      onVerifyPayment: onVerifyPayment,
    ),
  );
}

class _PaymentReceiptSheetBody extends StatefulWidget {
  final PaymentRecord initialPayment;
  final Color brandColor;
  final ValueChanged<PaymentRecord> onPayWithHesabPay;
  final ValueChanged<PaymentRecord> onVerifyPayment;

  const _PaymentReceiptSheetBody({
    required this.initialPayment,
    required this.brandColor,
    required this.onPayWithHesabPay,
    required this.onVerifyPayment,
  });

  @override
  State<_PaymentReceiptSheetBody> createState() =>
      _PaymentReceiptSheetBodyState();
}

class _PaymentReceiptSheetBodyState extends State<_PaymentReceiptSheetBody> {
  late PaymentRecord _current;
  late bool _isFetchingReceipt;

  @override
  void initState() {
    super.initState();
    _current = widget.initialPayment;
    _isFetchingReceipt =
        AppController.instance.isLoggedIn &&
        (widget.initialPayment.invoiceId != null ||
            widget.initialPayment.id != null);

    if (_isFetchingReceipt) {
      final Future<Map<String, dynamic>?> fetchFuture;
      if (widget.initialPayment.invoiceId != null &&
          widget.initialPayment.invoiceId! > 0) {
        fetchFuture = PaymentService.instance
            .fetchPaymentReceipt(widget.initialPayment.invoiceId!)
            .then((receipt) async {
          if (receipt != null) return receipt;
          if (widget.initialPayment.id != null) {
            return PaymentService.instance
                .fetchPaymentDetail(widget.initialPayment.id!);
          }
          return null;
        });
      } else {
        fetchFuture =
            PaymentService.instance.fetchPaymentDetail(widget.initialPayment.id!);
      }

      fetchFuture.then((data) {
        if (!mounted) return;
        setState(() {
          _isFetchingReceipt = false;
          if (data != null) {
            _current = PaymentRecord.fromMap({
              'id': widget.initialPayment.id,
              'invoice_id': widget.initialPayment.invoiceId,
              'invoice_number': widget.initialPayment.invoiceNumber,
              'order_id': widget.initialPayment.orderId,
              'order_number': widget.initialPayment.orderNumber,
              'business_name': widget.initialPayment.businessName,
              'branch_name': widget.initialPayment.branchName,
              'payment_method': widget.initialPayment.paymentMethod,
              'purchase_description':
                  widget.initialPayment.purchaseDescription,
              'receipt_number': widget.initialPayment.receiptNumber,
              ...data,
            });
          }
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final remaining = PaymentService.instance.getRemainingExpiryTime(
      _current.expiresAt,
    );

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      builder: (_, scrollController) {
        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n?.paymentReceipt ?? 'Payment Receipt',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _current.invoiceNumber ?? _current.transactionId,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? Colors.grey.shade400
                              : Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                PaymentStatusBadge(
                  status: _current.status,
                  text: localizedPaymentRecordStatusLabel(
                    _current.status,
                    l10n,
                  ),
                ),
              ],
            ),
            if (_isFetchingReceipt) ...[
              const SizedBox(height: 10),
              LinearProgressIndicator(color: widget.brandColor, minHeight: 2),
            ],
            const SizedBox(height: 16),
            if (_current.canPay && !_current.isExpired)
              PaymentReceiptPayBanner(
                payment: _current,
                remaining: remaining,
                brandColor: widget.brandColor,
                isDark: isDark,
                onPayNow: () {
                  Navigator.of(context).pop();
                  widget.onPayWithHesabPay(_current);
                },
                onCheckStatus: () {
                  Navigator.of(context).pop();
                  widget.onVerifyPayment(_current);
                },
              ),
            const Divider(),
            const SizedBox(height: 12),
            if (_current.invoiceNumber != null &&
                _current.invoiceNumber!.isNotEmpty)
              PaymentReceiptRow(
                label: l10n?.invoiceNumberLabel ?? 'Invoice #',
                value: _current.invoiceNumber!,
                isDark: isDark,
              ),
            PaymentReceiptRow(
              label: l10n?.orderReferenceLabel ?? 'Order Reference',
              value: _current.orderNumber,
              isDark: isDark,
            ),
            PaymentReceiptRow(
              label: l10n?.businessNameLabel ?? 'Business Name',
              value: _current.businessName,
              isDark: isDark,
            ),
            PaymentReceiptRow(
              label: l10n?.branchLabel ?? 'Branch',
              value: _current.branchName,
              isDark: isDark,
            ),
            PaymentReceiptRow(
              label: l10n?.purchaseDescriptionLabel ?? 'Purchase Description',
              value: _current.purchaseDescription,
              isDark: isDark,
            ),
            PaymentReceiptRow(
              label: l10n?.paymentMethodLabel ?? 'Payment Method',
              value: _current.paymentMethod,
              isDark: isDark,
            ),
            PaymentReceiptRow(
              label: l10n?.dateTimeLabel ?? 'Date & Time',
              value: AppDateFormatter.formatDateTime(_current.date),
              isDark: isDark,
            ),
            if (_current.receiptNumber != null)
              PaymentReceiptRow(
                label: l10n?.receiptIdLabel ?? 'Receipt ID',
                value: _current.receiptNumber!,
                isDark: isDark,
              ),
            ...buildPaymentReceiptHistoryWidgets(payment: _current, l10n: l10n),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 12),
            PaymentReceiptTotalsSection(
              payment: _current,
              brandColor: widget.brandColor,
              isDark: isDark,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                style: FilledButton.styleFrom(
                  backgroundColor: widget.brandColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  l10n?.closeReceipt ?? 'Close Receipt',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
