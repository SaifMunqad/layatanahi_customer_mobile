import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/orders/order_badges.dart';
import 'package:layatanahi_mobile/layouts/orders/order_details_pay_banner.dart';
import 'package:layatanahi_mobile/layouts/orders/order_details_sections.dart';
import 'package:layatanahi_mobile/layouts/orders/order_localization_helpers.dart';
import 'package:layatanahi_mobile/models/user_order.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/services/app_date_formatter.dart';

/// Displays the full modal bottom sheet with details for [initialOrder].
void showOrderDetailsSheet(
  BuildContext context, {
  required UserOrder initialOrder,
  required Color brandColor,
  bool allowActions = true,
  required ValueChanged<UserOrder> onPayWithHesabPay,
  required ValueChanged<UserOrder> onVerifyPayment,
  required ValueChanged<UserOrder> onCancelOrder,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: isDark ? const Color(0xFF1B232D) : Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _OrderDetailsSheetBody(
      initialOrder: initialOrder,
      brandColor: brandColor,
      allowActions: allowActions,
      onPayWithHesabPay: onPayWithHesabPay,
      onVerifyPayment: onVerifyPayment,
      onCancelOrder: onCancelOrder,
    ),
  );
}

class _OrderDetailsSheetBody extends StatefulWidget {
  final UserOrder initialOrder;
  final Color brandColor;
  final bool allowActions;
  final ValueChanged<UserOrder> onPayWithHesabPay;
  final ValueChanged<UserOrder> onVerifyPayment;
  final ValueChanged<UserOrder> onCancelOrder;

  const _OrderDetailsSheetBody({
    required this.initialOrder,
    required this.brandColor,
    required this.allowActions,
    required this.onPayWithHesabPay,
    required this.onVerifyPayment,
    required this.onCancelOrder,
  });

  @override
  State<_OrderDetailsSheetBody> createState() => _OrderDetailsSheetBodyState();
}

class _OrderDetailsSheetBodyState extends State<_OrderDetailsSheetBody> {
  late UserOrder _currentOrder;
  late bool _isFetchingDetail;

  @override
  void initState() {
    super.initState();
    _currentOrder = widget.initialOrder;
    _isFetchingDetail =
        AppController.instance.isLoggedIn && widget.initialOrder.id != null;
    if (_isFetchingDetail) {
      AppDataManager.instance.fetchOrderDetail(widget.initialOrder.id!).then((
        res,
      ) {
        if (!mounted) return;
        setState(() {
          _isFetchingDetail = false;
          if (res.success && res.data != null) {
            _currentOrder = UserOrder.fromMap(res.data!);
          }
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final showPayBanner =
        widget.allowActions &&
        _currentOrder.canPay &&
        _currentOrder.paymentStatus != OrderPaymentStatus.paid;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      minChildSize: 0.45,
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
            _buildHeaderRow(l10n, isDark),
            if (_isFetchingDetail) ...[
              const SizedBox(height: 10),
              LinearProgressIndicator(color: widget.brandColor, minHeight: 2),
            ],
            const SizedBox(height: 16),
            if (showPayBanner) ...[
              OrderDetailsPayBanner(
                order: _currentOrder,
                brandColor: widget.brandColor,
                isDark: isDark,
                onPayNow: () {
                  Navigator.of(context).pop();
                  widget.onPayWithHesabPay(_currentOrder);
                },
                onCheckStatus: () {
                  Navigator.of(context).pop();
                  widget.onVerifyPayment(_currentOrder);
                },
              ),
              const SizedBox(height: 14),
            ],
            const Divider(),
            const SizedBox(height: 12),
            _buildSellerRow(isDark),
            const SizedBox(height: 16),
            Text(
              l10n?.orderedItemsCount(_currentOrder.items.length) ??
                  'Ordered Items (${_currentOrder.items.length})',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 8),
            ..._currentOrder.items.map(
              (item) => OrderDetailsItemTile(
                item: item,
                brandColor: widget.brandColor,
                isDark: isDark,
              ),
            ),
            const SizedBox(height: 14),
            ...buildOrderDetailRows(
              order: _currentOrder,
              l10n: l10n,
              isDark: isDark,
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            OrderDetailsTotalsSection(
              order: _currentOrder,
              brandColor: widget.brandColor,
              isDark: isDark,
            ),
            const SizedBox(height: 20),
            if (widget.allowActions && _currentOrder.canCancel) ...[
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onCancelOrder(_currentOrder);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red.shade600,
                    side: BorderSide(color: Colors.red.shade400),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.cancel_outlined, size: 18),
                  label: Text(
                    l10n?.cancelOrder ?? 'Cancel Order',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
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
                  l10n?.closeDetails ?? 'Close Details',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeaderRow(AppLocalizations? l10n, bool isDark) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _currentOrder.orderNumber,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (_currentOrder.invoiceNumber != null &&
                  _currentOrder.invoiceNumber!.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  '${l10n?.invoiceNumberLabel ?? 'Invoice #'}: ${_currentOrder.invoiceNumber}',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  ),
                ),
              ],
              const SizedBox(height: 2),
              Text(
                AppDateFormatter.formatDateTime(_currentOrder.orderDate),
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            OrderPaymentBadge(
              status: _currentOrder.paymentStatus,
              text: localizedOrderPaymentStatusLabel(
                _currentOrder.paymentStatus,
                l10n,
              ),
            ),
            const SizedBox(height: 6),
            OrderStatusBadge(
              status: _currentOrder.orderStatus,
              text: localizedOrderStatusLabel(_currentOrder.orderStatus, l10n),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSellerRow(bool isDark) {
    return Row(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: widget.brandColor.withValues(alpha: 0.15),
          backgroundImage: _currentOrder.businessAvatarUrl != null
              ? NetworkImage(_currentOrder.businessAvatarUrl!)
              : null,
          child: _currentOrder.businessAvatarUrl == null
              ? Icon(
                  Icons.storefront_rounded,
                  color: widget.brandColor,
                  size: 20,
                )
              : null,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _currentOrder.businessName,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              Text(
                _currentOrder.branchName,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
