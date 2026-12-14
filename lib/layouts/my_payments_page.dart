import 'dart:async';

import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_page_header.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/payments/payment_helpers.dart';
import 'package:layatanahi_mobile/layouts/payments/payment_hesabpay_helper.dart';
import 'package:layatanahi_mobile/layouts/payments/payment_receipt_sheet.dart';
import 'package:layatanahi_mobile/layouts/payments/payment_summary_card.dart';
import 'package:layatanahi_mobile/layouts/payments/payments_list_view.dart';
import 'package:layatanahi_mobile/layouts/payments/payments_page_widgets.dart';
import 'package:layatanahi_mobile/models/payment_record.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';

export 'package:layatanahi_mobile/models/payment_record.dart';

/// Customer payments, invoices, and billing receipts page.
///
/// Backed by `/api/v1/customer/payments` with live status filtering, search,
/// HesabPay session checkout, and receipt inspection.
class MyPaymentsPage extends StatefulWidget {
  /// Accent color applied to interactive controls and highlights.
  final Color brandColor;

  /// Creates a [MyPaymentsPage].
  const MyPaymentsPage({
    super.key,
    this.brandColor = Colors.cyan,
  });

  @override
  State<MyPaymentsPage> createState() => _MyPaymentsPageState();
}

class _MyPaymentsPageState extends State<MyPaymentsPage> {
  String _selectedFilter = 'all';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  Timer? _countdownTimer;
  Timer? _searchDebounce;
  bool _isLoading = false;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    AppDataManager.instance.addListener(_onAppDataChanged);
    _countdownTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _onCountdownTick(),
    );
    _loadPaymentsFromServer();
  }

  void _onCountdownTick() {
    if (!mounted) return;
    final hasExpired = AppDataManager.instance.payments.any(
      AppDataManager.isPaymentExpiredMap,
    );
    if (hasExpired) {
      unawaited(AppDataManager.instance.pruneExpiredAndOrphanedPayments());
      return;
    }
    final hasActiveCountdown = _allPayments.any(
      (p) => p.canPay && p.expiresAt != null && !p.isExpired,
    );
    if (hasActiveCountdown) setState(() {});
  }

  Future<void> _loadPaymentsFromServer() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      if (AppController.instance.isLoggedIn) {
        await AppDataManager.instance.fetchUserOrders(
          page: 1,
          perPage: 50,
          forceRefresh: true,
        );
      }
      await AppDataManager.instance.fetchUserPayments(
        page: 1,
        perPage: 15,
        status: _selectedFilter == 'all' ? null : _selectedFilter,
        search: _searchQuery.trim().isEmpty ? null : _searchQuery.trim(),
        forceRefresh: true,
      );
      await AppDataManager.instance.pruneExpiredAndOrphanedPayments();
    } catch (_) {
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadMorePayments() async {
    if (_isLoadingMore || !AppDataManager.instance.hasMorePayments) return;
    setState(() => _isLoadingMore = true);
    try {
      final nextPage = AppDataManager.instance.paymentsCurrentPage + 1;
      await AppDataManager.instance.fetchUserPayments(
        page: nextPage,
        perPage: 15,
        status: _selectedFilter == 'all' ? null : _selectedFilter,
        search: _searchQuery.trim().isEmpty ? null : _searchQuery.trim(),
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
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onAppDataChanged() {
    if (mounted) setState(() {});
  }

  void _onSearchChanged(String value) {
    setState(() => _searchQuery = value);
    if (!AppController.instance.isLoggedIn) return;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) _loadPaymentsFromServer();
    });
  }

  List<PaymentRecord> get _allPayments {
    final mgr = AppDataManager.instance;
    final serverPayments = mgr.payments;
    if (AppController.instance.isLoggedIn) {
      return serverPayments
          .where((raw) {
            if (AppDataManager.isPaymentExpiredMap(raw)) return false;
            if (raw['order_missing'] == true) return false;
            if (mgr.hasSyncedOrdersFromServer &&
                !AppDataManager.doesPaymentMatchAnyOrder(raw, mgr.orders)) {
              final pStatus = (raw['payment_status'] ?? raw['status'] ?? '')
                  .toString()
                  .toLowerCase()
                  .trim();
              final isSettled =
                  pStatus == 'paid' ||
                  pStatus == 'completed' ||
                  pStatus == 'refunded';
              if (mgr.ordersLastPage <= 1 || !isSettled) return false;
            }
            return true;
          })
          .map(PaymentRecord.fromMap)
          .toList();
    }
    if (serverPayments.isNotEmpty) {
      return serverPayments.map(PaymentRecord.fromMap).toList();
    }
    if (mgr.orders.isNotEmpty) {
      return mgr.orders.map(PaymentRecord.fromMap).toList();
    }
    return PaymentRecord.samplePayments;
  }

  Future<void> _payWithHesabPay(PaymentRecord payment) async {
    await launchPaymentHesabPayFlow(
      context: context,
      payment: payment,
      brandColor: widget.brandColor,
      onVerifyReturned: (sessionId) =>
          _verifyPaymentStatus(payment, sessionId: sessionId),
    );
  }

  Future<void> _verifyPaymentStatus(
    PaymentRecord payment, {
    String? sessionId,
  }) async {
    await verifyPaymentHesabPayStatus(
      context: context,
      payment: payment,
      sessionId: sessionId,
      onReloadPayments: _loadPaymentsFromServer,
    );
  }

  void _openReceiptSheet(PaymentRecord payment) {
    showPaymentReceiptSheet(
      context,
      initialPayment: payment,
      brandColor: widget.brandColor,
      onPayWithHesabPay: _payWithHesabPay,
      onVerifyPayment: _verifyPaymentStatus,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final payments = filterPaymentRecords(
      payments: _allPayments,
      selectedFilter: _selectedFilter,
      searchQuery: _searchQuery,
    );

    final totalPaid = payments.fold<double>(0, (sum, p) => sum + p.paidAmount);
    final pendingCount = payments
        .where(
          (p) =>
              p.status == PaymentRecordStatus.pending ||
              p.status == PaymentRecordStatus.partial,
        )
        .length;
    final transactionCount =
        AppController.instance.isLoggedIn &&
                AppDataManager.instance.paymentsTotal > 0
            ? AppDataManager.instance.paymentsTotal
            : payments.length;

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
          l10n?.myPayments ?? 'My Payments',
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
              tooltip: l10n?.refreshPayments ?? 'Refresh payments',
              onPressed: _isLoading ? null : _loadPaymentsFromServer,
            ),
        ],
        centerTitle: false,
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppPageHeader(
              title: l10n?.myPayments ?? 'My Payments',
              subtitle: l10n?.paymentsPageSubtitle ??
                  'Transaction history, payment statuses & billing receipts',
              brandColor: widget.brandColor,
              padding: const EdgeInsets.fromLTRB(20.0, 12.0, 20.0, 8.0),
            ),
            PaymentSummaryCard(
              totalPaid: totalPaid,
              transactionCount: transactionCount,
              pendingCount: pendingCount,
              brandColor: widget.brandColor,
              isDark: isDark,
            ),
            PaymentsSearchField(
              controller: _searchController,
              query: _searchQuery,
              isDark: isDark,
              onChanged: _onSearchChanged,
              onClear: () {
                _searchController.clear();
                _onSearchChanged('');
              },
            ),
            PaymentsFilterChipBar(
              selectedFilter: _selectedFilter,
              brandColor: widget.brandColor,
              isDark: isDark,
              onSelected: (filterKey) {
                setState(() => _selectedFilter = filterKey);
                if (AppController.instance.isLoggedIn) {
                  _loadPaymentsFromServer();
                }
              },
            ),
            const SizedBox(height: 6),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadPaymentsFromServer,
                child: payments.isEmpty
                    ? PaymentsEmptyState(
                        isLoading: _isLoading,
                        selectedFilter: _selectedFilter,
                        brandColor: widget.brandColor,
                      )
                    : PaymentsListOrGridView(
                        payments: payments,
                        brandColor: widget.brandColor,
                        isDark: isDark,
                        isLoadingMore: _isLoadingMore,
                        onLoadMore: _loadMorePayments,
                        onOpenReceipt: _openReceiptSheet,
                        onPayWithHesabPay: _payWithHesabPay,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
