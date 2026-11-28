import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/models/payment_record.dart';

/// Filter keys available on the My Payments screen.
const List<String> paymentFilterKeys = [
  'all',
  'paid',
  'pending',
  'partially_paid',
  'refunded',
  'failed',
];

/// Filters [payments] by [selectedFilter] and free-text [searchQuery].
List<PaymentRecord> filterPaymentRecords({
  required List<PaymentRecord> payments,
  required String selectedFilter,
  required String searchQuery,
}) {
  final q = searchQuery.trim().toLowerCase();
  return payments.where((payment) {
    if (selectedFilter != 'all') {
      switch (selectedFilter) {
        case 'paid':
          if (payment.status != PaymentRecordStatus.paid) return false;
          break;
        case 'pending':
          if (payment.status != PaymentRecordStatus.pending) return false;
          break;
        case 'partially_paid':
          if (payment.status != PaymentRecordStatus.partial) return false;
          break;
        case 'refunded':
          if (payment.status != PaymentRecordStatus.refunded) return false;
          break;
        case 'failed':
          if (payment.status != PaymentRecordStatus.failed) return false;
          break;
      }
    }
    if (q.isNotEmpty) {
      final haystack = [
        payment.transactionId,
        payment.orderNumber,
        payment.invoiceNumber ?? '',
        payment.receiptNumber ?? '',
        payment.businessName,
        payment.branchName,
        payment.purchaseDescription,
      ].join(' ').toLowerCase();
      if (!haystack.contains(q)) return false;
    }
    return true;
  }).toList();
}

/// Returns a localized filter chip label for [key].
String localizedPaymentFilterLabel(String key, AppLocalizations? l10n) {
  switch (key) {
    case 'all':
      return l10n?.filterAll ?? 'All';
    case 'paid':
      return l10n?.filterPaid ?? 'Paid';
    case 'pending':
      return l10n?.filterPending ?? 'Pending';
    case 'partially_paid':
      return l10n?.filterPartial ?? 'Partial';
    case 'refunded':
      return l10n?.filterRefunded ?? 'Refunded';
    case 'failed':
      return l10n?.filterFailed ?? 'Failed';
    default:
      return key;
  }
}

/// Returns a localized status badge string for [status].
String localizedPaymentRecordStatusLabel(
  PaymentRecordStatus status,
  AppLocalizations? l10n,
) {
  switch (status) {
    case PaymentRecordStatus.paid:
      return l10n?.paymentStatusPaid ?? 'PAID';
    case PaymentRecordStatus.pending:
      return l10n?.paymentStatusPending ?? 'PENDING';
    case PaymentRecordStatus.partial:
      return l10n?.paymentStatusPartial ?? 'PARTIAL';
    case PaymentRecordStatus.refunded:
      return l10n?.paymentStatusRefunded ?? 'REFUNDED';
    case PaymentRecordStatus.failed:
      return l10n?.paymentStatusFailed ?? 'FAILED';
  }
}

/// Status badge displaying a [PaymentRecordStatus] with semantic coloring.
class PaymentStatusBadge extends StatelessWidget {
  /// Status determining badge icon and tint.
  final PaymentRecordStatus status;

  /// Localized text label rendered beside the icon.
  final String text;

  /// Creates a [PaymentStatusBadge].
  const PaymentStatusBadge({
    super.key,
    required this.status,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    final Color color;
    final IconData icon;

    switch (status) {
      case PaymentRecordStatus.paid:
        color = const Color(0xFF10B981);
        icon = Icons.verified_rounded;
        break;
      case PaymentRecordStatus.pending:
        color = const Color(0xFFF59E0B);
        icon = Icons.pending_outlined;
        break;
      case PaymentRecordStatus.partial:
        color = const Color(0xFF3B82F6);
        icon = Icons.pie_chart_outline_rounded;
        break;
      case PaymentRecordStatus.refunded:
        color = const Color(0xFF6366F1);
        icon = Icons.replay_rounded;
        break;
      case PaymentRecordStatus.failed:
        color = const Color(0xFFEF4444);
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
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}
