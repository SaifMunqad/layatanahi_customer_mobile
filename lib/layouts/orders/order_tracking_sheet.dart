import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/orders/order_badges.dart';
import 'package:layatanahi_mobile/layouts/orders/order_localization_helpers.dart';
import 'package:layatanahi_mobile/layouts/orders/order_tracking_sections.dart';
import 'package:layatanahi_mobile/models/user_order.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';

/// Displays the live delivery tracking timeline bottom sheet for [initialOrder].
void showOrderTrackingSheet(
  BuildContext context, {
  required UserOrder initialOrder,
  required Color brandColor,
  required ValueChanged<UserOrder> onViewDetails,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: isDark ? const Color(0xFF1B232D) : Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _OrderTrackingSheetBody(
      initialOrder: initialOrder,
      brandColor: brandColor,
      onViewDetails: onViewDetails,
    ),
  );
}

class _OrderTrackingSheetBody extends StatefulWidget {
  final UserOrder initialOrder;
  final Color brandColor;
  final ValueChanged<UserOrder> onViewDetails;

  const _OrderTrackingSheetBody({
    required this.initialOrder,
    required this.brandColor,
    required this.onViewDetails,
  });

  @override
  State<_OrderTrackingSheetBody> createState() =>
      _OrderTrackingSheetBodyState();
}

class _OrderTrackingSheetBodyState extends State<_OrderTrackingSheetBody> {
  late UserOrder _currentOrder;
  late List<OrderTrackingStep> _steps;
  late String _deliveryState;
  String? _trackingNumber;
  String? _shipmentMethod;
  String? _deliveryPosition;
  late bool _isFetching;

  @override
  void initState() {
    super.initState();
    _currentOrder = widget.initialOrder;
    _steps = List.of(widget.initialOrder.trackingTimeline);
    _deliveryState =
        widget.initialOrder.deliveryState ?? widget.initialOrder.rawOrderStatus;
    _trackingNumber = widget.initialOrder.trackingNumber;
    _shipmentMethod = widget.initialOrder.shipmentMethod;
    _deliveryPosition = widget.initialOrder.deliveryPosition;
    _isFetching =
        AppController.instance.isLoggedIn && widget.initialOrder.id != null;

    if (_isFetching) {
      Future.wait([
        AppDataManager.instance.fetchOrderTracking(widget.initialOrder.id!),
        AppDataManager.instance.fetchOrderDetail(widget.initialOrder.id!),
      ]).then((results) {
        if (!mounted) return;
        final trackRes = results[0];
        final detailRes = results[1];
        setState(() {
          _isFetching = false;
          if (detailRes.success && detailRes.data != null) {
            _currentOrder = UserOrder.fromMap(detailRes.data!);
            _trackingNumber ??= _currentOrder.trackingNumber;
            _shipmentMethod ??= _currentOrder.shipmentMethod;
            _deliveryPosition ??= _currentOrder.deliveryPosition;
            if (_currentOrder.trackingTimeline.isNotEmpty) {
              _steps = _currentOrder.trackingTimeline;
            }
          }
          if (trackRes.success && trackRes.data != null) {
            final t = trackRes.data!;
            _deliveryState = (t['state'] ??
                    t['delivery_state'] ??
                    t['status'] ??
                    t['current_state'] ??
                    _deliveryState)
                .toString();
            _trackingNumber =
                t['tracking_number']?.toString() ?? _trackingNumber;
            _shipmentMethod =
                (t['shipment_method'] ?? t['method'] ?? t['carrier'])
                    ?.toString() ??
                _shipmentMethod;
            _deliveryPosition =
                (t['position'] ??
                        t['current_position'] ??
                        t['current_location'] ??
                        t['location'])
                    ?.toString() ??
                _deliveryPosition;
            final rawList =
                t['timeline'] ?? t['history'] ?? t['events'] ?? t['steps'];
            if (rawList is List) {
              _steps = rawList
                  .whereType<Map>()
                  .map(
                    (e) =>
                        OrderTrackingStep.fromMap(Map<String, dynamic>.from(e)),
                  )
                  .toList();
            }
          }
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final parsedState = UserOrder.parseOrderStatus(_deliveryState);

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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n?.deliveryTracking ?? 'Delivery Tracking',
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${_currentOrder.orderNumber} • ${_currentOrder.businessName}',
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
                OrderStatusBadge(
                  status: parsedState,
                  text: localizedOrderStatusLabel(parsedState, l10n),
                ),
              ],
            ),
            if (_isFetching) ...[
              const SizedBox(height: 10),
              LinearProgressIndicator(color: widget.brandColor, minHeight: 2),
            ],
            const SizedBox(height: 16),
            OrderTrackingSummaryCard(
              trackingNumber: _trackingNumber,
              shipmentMethod: _shipmentMethod,
              deliveryPosition: _deliveryPosition,
              deliveryAddress: _currentOrder.deliveryAddress,
              isDark: isDark,
            ),
            const SizedBox(height: 18),
            Text(
              l10n?.trackingTimeline ?? 'Tracking Timeline',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (_steps.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: widget.brandColor.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.timeline_rounded,
                      color: widget.brandColor,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n?.noTrackingUpdates ??
                            'No tracking updates available yet.',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark
                              ? Colors.grey.shade300
                              : Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              ..._steps.asMap().entries.map(
                (entry) => OrderTrackingTimelineStepTile(
                  step: entry.value,
                  isFirst: entry.key == 0,
                  isLast: entry.key == _steps.length - 1,
                  fallbackState: parsedState,
                  brandColor: widget.brandColor,
                  isDark: isDark,
                ),
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      widget.onViewDetails(_currentOrder);
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      l10n?.viewDetails ?? 'View Details',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: FilledButton.styleFrom(
                      backgroundColor: widget.brandColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      l10n?.close ?? 'Close',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
