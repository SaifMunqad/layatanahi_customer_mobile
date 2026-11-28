import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/payments/payment_card.dart';
import 'package:layatanahi_mobile/layouts/payments/payment_helpers.dart';
import 'package:layatanahi_mobile/layouts/payments/payments_page_widgets.dart';
import 'package:layatanahi_mobile/models/payment_record.dart';

/// Responsive list or two-column grid of [PaymentCard] items.
class PaymentsListOrGridView extends StatelessWidget {
  /// Filtered payment records to render.
  final List<PaymentRecord> payments;

  /// Accent color passed through to cards.
  final Color brandColor;

  /// Whether dark mode surfaces should be used.
  final bool isDark;

  /// Whether another page of payments is currently loading.
  final bool isLoadingMore;

  /// Callback invoked when tapping Load More in the pagination footer.
  final VoidCallback onLoadMore;

  /// Callback invoked when tapping a card to open its receipt sheet.
  final ValueChanged<PaymentRecord> onOpenReceipt;

  /// Callback invoked when tapping Pay on a payable payment card.
  final ValueChanged<PaymentRecord> onPayWithHesabPay;

  /// Creates a [PaymentsListOrGridView].
  const PaymentsListOrGridView({
    super.key,
    required this.payments,
    required this.brandColor,
    required this.isDark,
    required this.isLoadingMore,
    required this.onLoadMore,
    required this.onOpenReceipt,
    required this.onPayWithHesabPay,
  });

  Widget _buildCard(
    PaymentRecord payment,
    AppLocalizations? l10n,
    bool expandInGrid,
  ) {
    return PaymentCard(
      payment: payment,
      brandColor: brandColor,
      isDark: isDark,
      expandInGrid: expandInGrid,
      statusBadgeText: localizedPaymentRecordStatusLabel(payment.status, l10n),
      onTap: () => onOpenReceipt(payment),
      onPayNow: payment.canPay ? () => onPayWithHesabPay(payment) : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = AppResponsive.isTablet(context);
        final isLandscape = AppResponsive.isLandscape(context);
        final useTwoColumns =
            isTablet || (isLandscape && constraints.maxWidth > 700);

        if (useTwoColumns) {
          return CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: AppResponsive.padding(
                  context,
                  vertical: 12.0,
                  defaultHorizontal: 20.0,
                ),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    mainAxisExtent: 215,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _buildCard(payments[index], l10n, true),
                    childCount: payments.length,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: PaymentsPaginationFooter(
                  isLoadingMore: isLoadingMore,
                  isDark: isDark,
                  onLoadMore: onLoadMore,
                ),
              ),
            ],
          );
        }

        return ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: AppResponsive.padding(
            context,
            vertical: 12.0,
            defaultHorizontal: 20.0,
          ),
          itemCount: payments.length + 1,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            if (index == payments.length) {
              return PaymentsPaginationFooter(
                isLoadingMore: isLoadingMore,
                isDark: isDark,
                onLoadMore: onLoadMore,
              );
            }
            return _buildCard(payments[index], l10n, false);
          },
        );
      },
    );
  }
}
