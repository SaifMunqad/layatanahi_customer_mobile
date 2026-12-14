import 'dart:async';

import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/auth_guard.dart';
import 'package:layatanahi_mobile/layouts/checkout/checkout_active_body.dart';
import 'package:layatanahi_mobile/layouts/checkout/checkout_helpers.dart';
import 'package:layatanahi_mobile/layouts/checkout/checkout_sections.dart';
import 'package:layatanahi_mobile/layouts/checkout/checkout_success_view.dart';
import 'package:layatanahi_mobile/layouts/my_orders_page.dart';
import 'package:layatanahi_mobile/layouts/shipment_info_page.dart';
import 'package:layatanahi_mobile/models/cart_item.dart';
import 'package:layatanahi_mobile/services/data_manager/tab_page_fetchers.dart';
import 'package:layatanahi_mobile/services/external_launcher_service.dart';
import 'package:layatanahi_mobile/services/payment_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Complete Checkout Page for purchasing items in customer cart.
///
/// Connects to `/api/v1/customer/checkout` and `/api/v1/customer/shipment-info`,
/// supports Cash on Delivery and HesabPay digital wallet flows with 30-minute
/// session expiry tracking and payment verification.
class CheckoutPage extends StatefulWidget {
  /// Accent color applied across buttons, selections, and totals.
  final Color? brandColor;

  /// Creates a [CheckoutPage].
  const CheckoutPage({super.key, this.brandColor});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  int _selectedPaymentMethodId = 1; // 1: Cash on Delivery, 2: HesabPay
  String? _selectedAddressId;
  bool _isSubmitting = false;
  bool _isVerifyingPayment = false;
  Map<String, dynamic>? _completedOrderData;

  DateTime? _paymentExpiresAt;
  Timer? _expiryTimer;
  Duration _remainingExpiry = Duration.zero;
  String? _activePaymentUrl;
  int? _activeOrderId;
  int? _activeInvoiceId;
  bool _isPaid = false;

  Color get _brandColor => widget.brandColor ?? const Color(0xFF0D9488);

  @override
  void initState() {
    super.initState();
    final existing = AppController.instance.shipmentAddresses;
    if (existing.isNotEmpty) {
      final defaults = existing.where((a) => a.isDefault);
      _selectedAddressId =
          defaults.isNotEmpty ? defaults.first.id : existing.first.id;
    }
    _refreshShipmentAddresses();
  }

  @override
  void dispose() {
    _expiryTimer?.cancel();
    super.dispose();
  }

  Future<void> _refreshShipmentAddresses() async {
    final resolved = await refreshCheckoutShipmentAddresses(_selectedAddressId);
    if (!mounted) {
      return;
    }
    if (resolved != _selectedAddressId) {
      setState(() => _selectedAddressId = resolved);
    }
  }

  void _startExpiryTimer() {
    _expiryTimer?.cancel();
    if (_paymentExpiresAt == null) {
      return;
    }
    _updateRemainingTime();
    _expiryTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) {
        _expiryTimer?.cancel();
        return;
      }
      _updateRemainingTime();
    });
  }

  void _updateRemainingTime() {
    if (_paymentExpiresAt == null) {
      return;
    }
    final diff = _paymentExpiresAt!.difference(DateTime.now());
    setState(() => _remainingExpiry = diff.isNegative ? Duration.zero : diff);
    if (diff.isNegative) {
      _expiryTimer?.cancel();
    }
  }

  Future<void> _openHesabPay(String url) {
    return ExternalLauncherService.openWebsite(
      context,
      url,
      title: 'HesabPay Secure Checkout',
      brandColor: _brandColor,
      onReturned: () async {
        if (mounted) {
          await _verifyPayment();
        }
      },
    );
  }

  Future<void> _verifyPayment() async {
    if (_activeOrderId == null && _activeInvoiceId == null) {
      return;
    }
    setState(() => _isVerifyingPayment = true);
    final paid = await verifyCheckoutOrderPayment(
      orderId: _activeOrderId,
      invoiceId: _activeInvoiceId,
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _isVerifyingPayment = false;
      if (paid != null) {
        _isPaid = paid;
        _completedOrderData?['is_paid'] = paid;
        _completedOrderData?['payment_status'] = paid ? 'paid' : 'unpaid';
      }
    });
    if (paid == true) {
      AppToast.success('Payment completed & verified! Order marked as Paid.');
    } else if (paid == false) {
      AppToast.info('Payment incomplete. Order registered as Unpaid.');
    }
  }

  Future<void> _handleResumePayment() async {
    if (_paymentExpiresAt != null &&
        PaymentService.instance.isLinkExpired(_paymentExpiresAt) &&
        _activeInvoiceId != null) {
      setState(() => _isVerifyingPayment = true);
      final renewed = await renewExpiredHesabPaySession(
        invoiceId: _activeInvoiceId!,
        orderId: _activeOrderId,
      );
      if (mounted) {
        setState(() => _isVerifyingPayment = false);
      }
      if (renewed != null) {
        _activePaymentUrl = renewed.url;
        _paymentExpiresAt = renewed.expiresAt;
        _startExpiryTimer();
      }
    }
    if (_activePaymentUrl != null && mounted) {
      await _openHesabPay(_activePaymentUrl!);
    }
  }

  Future<void> _handlePlaceOrder(List<CartItem> cartItems) async {
    if (cartItems.isEmpty) {
      AppToast.error('Your cart is empty');
      return;
    }
    if (_selectedAddressId == null) {
      AppToast.error('Please select or add a delivery address');
      return;
    }
    if (!await requireSignIn(context) || !mounted) {
      return;
    }
    final addressId = int.tryParse(_selectedAddressId!);
    if (addressId == null) {
      AppToast.error('Select a valid saved delivery address.');
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final result = await submitCheckoutOrder(
        cartItems: cartItems,
        addressId: addressId,
        paymentMethodId: _selectedPaymentMethodId,
      );
      if (!mounted) {
        return;
      }
      if (!result.success) {
        setState(() => _isSubmitting = false);
        AppToast.error(result.errorMessage ?? 'Checkout failed');
        return;
      }

      _activeOrderId = result.orderId;
      _activeInvoiceId = result.invoiceId;
      _activePaymentUrl = result.paymentUrl;
      _paymentExpiresAt = result.paymentExpiresAt;
      if (_paymentExpiresAt != null) {
        _startExpiryTimer();
      }
      setState(() {
        _isSubmitting = false;
        _completedOrderData = result.orderData;
        _isPaid = false;
      });

      final url = result.paymentUrl;
      if (_selectedPaymentMethodId == 2 && url != null && url.isNotEmpty) {
        await _openHesabPay(url);
      } else {
        AppToast.success('Order placed successfully!');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
      AppToast.error(
        formatUserError(
          e,
          fallback: 'Unable to complete checkout. Please try again.',
          devPrefix: 'Checkout error',
        ),
      );
    }
  }

  void _showAddAddressDialog() {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const ShipmentInfoPage()))
        .then((_) => _refreshShipmentAddresses());
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor =
        isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary =
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Checkout',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        elevation: 0,
        backgroundColor: cardBg,
        foregroundColor: textPrimary,
      ),
      body: _completedOrderData != null
          ? CheckoutOrderSuccessView(
              completedOrderData: _completedOrderData!,
              selectedPaymentMethodId: _selectedPaymentMethodId,
              isPaid: _isPaid,
              isVerifyingPayment: _isVerifyingPayment,
              paymentExpiresAt: _paymentExpiresAt,
              remainingExpiry: _remainingExpiry,
              brandColor: _brandColor,
              isDark: isDark,
              cardBg: cardBg,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
              onResumePayment: _handleResumePayment,
              onVerifyPayment: _verifyPayment,
              onViewOrders: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => MyOrdersPage(brandColor: _brandColor),
                ),
              ),
              onContinueShopping: () => Navigator.of(context).pop(),
            )
          : ListenableBuilder(
              listenable: AppController.instance,
              builder: (context, _) {
                final cartItems = AppController.instance.cartItems;
                if (cartItems.isEmpty) {
                  return CheckoutEmptyCartView(
                    brandColor: _brandColor,
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                    onExplore: () => Navigator.of(context).pop(),
                  );
                }
                return CheckoutActiveBody(
                  cartItems: cartItems,
                  selectedAddressId: _selectedAddressId,
                  selectedPaymentMethodId: _selectedPaymentMethodId,
                  isSubmitting: _isSubmitting,
                  brandColor: _brandColor,
                  cardBg: cardBg,
                  borderColor: borderColor,
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                  onSelectAddress: (v) =>
                      setState(() => _selectedAddressId = v),
                  onAddAddress: _showAddAddressDialog,
                  onSelectPaymentMethod: (id) =>
                      setState(() => _selectedPaymentMethodId = id),
                  onPlaceOrder: () => _handlePlaceOrder(cartItems),
                );
              },
            ),
    );
  }
}
