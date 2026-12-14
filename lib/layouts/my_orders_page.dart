import 'dart:async';

import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/orders/order_details_sheet.dart';
import 'package:layatanahi_mobile/layouts/orders/order_hesabpay_helper.dart';
import 'package:layatanahi_mobile/layouts/orders/order_localization_helpers.dart';
import 'package:layatanahi_mobile/layouts/orders/order_tracking_sheet.dart';
import 'package:layatanahi_mobile/layouts/orders/orders_controls_section.dart';
import 'package:layatanahi_mobile/layouts/orders/orders_list_view.dart';
import 'package:layatanahi_mobile/layouts/orders/orders_page_widgets.dart';
import 'package:layatanahi_mobile/models/user_order.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';

export 'package:layatanahi_mobile/models/user_order.dart';

/// Customer Orders and Delivery Tracking page.
///
/// Supports viewing, paying, and cancelling orders on tab `0`, and tracking
/// shipment progress with delivery-state filters and search on tab `1`.
class MyOrdersPage extends StatefulWidget {
  /// Accent color applied to interactive controls and status highlights.
  final Color brandColor;

  /// Initial tab index (`0` for Orders, `1` for Delivery Tracking).
  final int initialTabIndex;

  /// Optional order ID to open immediately after the first frame.
  final int? initialOrderId;

  /// Whether [initialOrderId] should open the tracking sheet instead of details.
  final bool initialOpenTracking;

  /// Creates a [MyOrdersPage].
  const MyOrdersPage({
    super.key,
    this.brandColor = Colors.cyan,
    this.initialTabIndex = 0,
    this.initialOrderId,
    this.initialOpenTracking = false,
  });

  @override
  State<MyOrdersPage> createState() => _MyOrdersPageState();
}

class _MyOrdersPageState extends State<MyOrdersPage> {
  late int _activeTab;
  String _selectedOrderFilter = 'all';
  String _selectedDeliveryFilter = 'all';
  String _deliverySearchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  Timer? _countdownTimer;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  int? _cancellingOrderId;
  int? _payingOrderId;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTabIndex.clamp(0, 1);
    AppDataManager.instance.addListener(_onAppDataChanged);
    _countdownTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _onCountdownTick(),
    );
    _loadOrdersFromServer();
    if (widget.initialOrderId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openInitialOrder(widget.initialOrderId!);
      });
    }
  }

  void _onCountdownTick() {
    if (!mounted) return;
    final orders = _allOrders;
    final hasExpired = orders.any(
      (o) =>
          o.paymentExpiresAt != null &&
          o.isPaymentExpired &&
          o.paymentStatus != OrderPaymentStatus.paid,
    );
    if (hasExpired) {
      unawaited(AppDataManager.instance.pruneExpiredAndOrphanedPayments());
      return;
    }
    final hasActiveCountdown = orders.any(
      (o) =>
          o.canPay &&
          o.paymentExpiresAt != null &&
          !o.isPaymentExpired &&
          o.paymentStatus != OrderPaymentStatus.paid,
    );
    if (hasActiveCountdown) setState(() {});
  }

  void _openInitialOrder(int orderId) {
    final target = resolveInitialOrderById(_allOrders, orderId);
    if (widget.initialOpenTracking) {
      _openTrackingSheet(target);
    } else {
      _openOrderDetails(target);
    }
  }

  Future<void> _loadOrdersFromServer({bool refreshPaymentsToo = false}) async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final serverStatus =
          (_activeTab == 0 && _selectedOrderFilter != 'all')
              ? _selectedOrderFilter
              : null;
      await AppDataManager.instance.fetchUserOrders(
        page: 1,
        perPage: 15,
        status: serverStatus,
        forceRefresh: true,
      );
      if (refreshPaymentsToo) {
        await AppDataManager.instance.fetchUserPayments(
          page: 1,
          perPage: 15,
          forceRefresh: true,
        );
      }
    } catch (_) {
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadMoreOrders() async {
    if (_isLoadingMore || !AppDataManager.instance.hasMoreOrders) return;
    setState(() => _isLoadingMore = true);
    try {
      final nextPage = AppDataManager.instance.ordersCurrentPage + 1;
      final serverStatus =
          (_activeTab == 0 && _selectedOrderFilter != 'all')
              ? _selectedOrderFilter
              : null;
      await AppDataManager.instance.fetchUserOrders(
        page: nextPage,
        perPage: 15,
        status: serverStatus,
        append: true,
      );
    } finally {
      if (mounted) setState(() => _isLoadingMore = false);
    }
  }

  @override
  void dispose() {
    AppDataManager.instance.removeListener(_onAppDataChanged);
    _countdownTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onAppDataChanged() {
    if (mounted) setState(() {});
  }

  List<UserOrder> get _allOrders {
    final dbOrders =
        AppDataManager.instance.orders.map(UserOrder.fromMap).toList();
    if (!AppController.instance.isLoggedIn && dbOrders.isEmpty) {
      return UserOrder.sampleOrders;
    }
    return dbOrders;
  }

  Future<void> _payOrderWithHesabPay(UserOrder order) async {
    setState(() => _payingOrderId = order.id);
    await launchOrderHesabPayFlow(
      context: context,
      order: order,
      brandColor: widget.brandColor,
      onSessionSettled: () {
        if (mounted) setState(() => _payingOrderId = null);
      },
      onVerifyReturned: (sessionId) =>
          _verifyOrderPayment(order, sessionId: sessionId),
    );
  }

  Future<void> _verifyOrderPayment(UserOrder order, {String? sessionId}) async {
    await verifyOrderHesabPayStatus(
      context: context,
      order: order,
      sessionId: sessionId,
      onRefreshOrdersAndPayments: () =>
          _loadOrdersFromServer(refreshPaymentsToo: true),
    );
  }

  Future<void> _confirmAndCancelOrder(UserOrder order) async {
    final shouldReload = await cancelUserOrderWithFeedback(
      context: context,
      order: order,
      onStart: () => setState(() => _cancellingOrderId = order.id),
      onDone: () {
        if (mounted) setState(() => _cancellingOrderId = null);
      },
    );
    if (shouldReload && mounted) {
      await _loadOrdersFromServer(refreshPaymentsToo: true);
    }
  }

  void _openOrderDetails(UserOrder order, {bool allowActions = true}) {
    showOrderDetailsSheet(
      context,
      initialOrder: order,
      brandColor: widget.brandColor,
      allowActions: allowActions,
      onPayWithHesabPay: _payOrderWithHesabPay,
      onVerifyPayment: _verifyOrderPayment,
      onCancelOrder: _confirmAndCancelOrder,
    );
  }

  void _openTrackingSheet(UserOrder order) {
    showOrderTrackingSheet(
      context,
      initialOrder: order,
      brandColor: widget.brandColor,
      onViewDetails: (resolvedOrder) =>
          _openOrderDetails(resolvedOrder, allowActions: false),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final orders = filterUserOrders(
      orders: _allOrders,
      activeTab: _activeTab,
      selectedOrderFilter: _selectedOrderFilter,
      selectedDeliveryFilter: _selectedDeliveryFilter,
      deliverySearchQuery: _deliverySearchQuery,
    );
    final activeFilterKey =
        _activeTab == 0 ? _selectedOrderFilter : _selectedDeliveryFilter;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded,
          ),
          tooltip: l10n?.back ?? 'Back',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          l10n?.myOrders ?? 'My Orders',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          if (!AppResponsive.isMobilePortrait(context))
            IconButton(
              icon: _isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh_rounded),
              tooltip: l10n?.refreshOrders ?? 'Refresh orders',
              onPressed: _isLoading ? null : () => _loadOrdersFromServer(),
            ),
        ],
        centerTitle: false,
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OrdersControlsSection(
              activeTab: _activeTab,
              activeFilterKey: activeFilterKey,
              searchController: _searchController,
              deliverySearchQuery: _deliverySearchQuery,
              brandColor: widget.brandColor,
              isDark: isDark,
              onTabSelected: (tab) {
                if (tab == _activeTab) return;
                setState(() => _activeTab = tab);
                if (AppController.instance.isLoggedIn) _loadOrdersFromServer();
              },
              onSearchChanged: (value) =>
                  setState(() => _deliverySearchQuery = value),
              onSearchCleared: () {
                _searchController.clear();
                setState(() => _deliverySearchQuery = '');
              },
              onFilterSelected: (filterKey) {
                setState(() {
                  if (_activeTab == 0) {
                    _selectedOrderFilter = filterKey;
                  } else {
                    _selectedDeliveryFilter = filterKey;
                  }
                });
                if (_activeTab == 0 && AppController.instance.isLoggedIn) {
                  _loadOrdersFromServer();
                }
              },
            ),
            const SizedBox(height: 6),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => _loadOrdersFromServer(),
                child: orders.isEmpty
                    ? OrdersEmptyState(
                        isLoading: _isLoading,
                        activeFilterKey: activeFilterKey,
                        brandColor: widget.brandColor,
                      )
                    : OrdersListOrGridView(
                        orders: orders,
                        activeTab: _activeTab,
                        brandColor: widget.brandColor,
                        isDark: isDark,
                        isLoadingMore: _isLoadingMore,
                        cancellingOrderId: _cancellingOrderId,
                        payingOrderId: _payingOrderId,
                        onLoadMore: _loadMoreOrders,
                        onOpenDetails: _openOrderDetails,
                        onOpenTracking: _openTrackingSheet,
                        onPayWithHesabPay: _payOrderWithHesabPay,
                        onCancelOrder: _confirmAndCancelOrder,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
