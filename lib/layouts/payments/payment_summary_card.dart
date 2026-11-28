import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/widgets/price_tag.dart';

/// Top summary banner displaying total paid amount, transaction count, and pending count.
class PaymentSummaryCard extends StatelessWidget {
  /// Sum of paid amounts across the visible transactions.
  final double totalPaid;

  /// Total number of transactions shown or reported by pagination.
  final int transactionCount;

  /// Number of pending or partially paid transactions.
  final int pendingCount;

  /// Accent color applied to borders and primary numbers.
  final Color brandColor;

  /// Whether dark mode surfaces should be applied.
  final bool isDark;

  /// Creates a [PaymentSummaryCard].
  const PaymentSummaryCard({
    super.key,
    required this.totalPaid,
    required this.transactionCount,
    required this.pendingCount,
    required this.brandColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              brandColor.withValues(alpha: isDark ? 0.20 : 0.12),
              brandColor.withValues(alpha: isDark ? 0.08 : 0.04),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: brandColor.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    l10n?.totalPaidLabel ?? 'Total Paid',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark
                          ? Colors.grey.shade400
                          : Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: PriceTag(
                      price: NumberFormat('#,###').format(totalPaid),
                      fontSize: 16,
                      brandColor: brandColor,
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 1,
              height: 32,
              margin: const EdgeInsets.symmetric(horizontal: 6),
              color: brandColor.withValues(alpha: 0.25),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    l10n?.transactionsLabel ?? 'Transactions',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark
                          ? Colors.grey.shade400
                          : Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '$transactionCount',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 1,
              height: 32,
              margin: const EdgeInsets.symmetric(horizontal: 6),
              color: brandColor.withValues(alpha: 0.25),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    l10n?.filterPending ?? 'Pending',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark
                          ? Colors.grey.shade400
                          : Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '$pendingCount',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFF59E0B),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
