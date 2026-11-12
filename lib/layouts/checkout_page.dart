import 'dart:async';
import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_overlay_browser.dart';
import 'package:layatanahi_mobile/components/product_image_thumbnail.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/my_orders_page.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/services/payment_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

/// Complete Checkout Page for purchasing items in customer cart.
/// Connects to Laravel `/api/v1/customer/checkout` and `/api/v1/customer/shipment-info`.
class CheckoutPage extends StatefulWidget {
  final Color? brandColor;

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

  @override
  void initState() {
    super.initState();
    _initDefaultAddress();
  }

  @override
  void dispose() {
    _expiryTimer?.cancel();
    super.dispose();
  }

  void _initDefaultAddress() {
    final addresses = AppController.instance.shipmentAddresses;
    if (addresses.isNotEmpty) {
      final defaultAddr = addresses.firstWhere(
        (a) => a.isDefault,
        orElse: () => addresses.first,
      );
      _selectedAddressId = defaultAddr.id;
    }
  }

  Color get _brandColor => widget.brandColor ?? const Color(0xFF0D9488);

  double _calculateSubtotal(List<CartItem> items) {
    double total = 0.0;
    for (final item in items) {
      total += item.totalPrice;
    }
    return total;
  }

  String _formatAmount(double amount) {
    return amount.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]},',
        );
  }

  void _startExpiryTimer() {
    _expiryTimer?.cancel();
    if (_paymentExpiresAt == null) return;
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
    if (_paymentExpiresAt == null) return;
    final diff = _paymentExpiresAt!.difference(DateTime.now());
    setState(() {
      _remainingExpiry = diff.isNegative ? Duration.zero : diff;
    });
    if (diff.isNegative) {
      _expiryTimer?.cancel();
    }
  }

  String _formatCountdown(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _verifyPayment() async {
    if (_activeOrderId == null && _activeInvoiceId == null) return;
    setState(() => _isVerifyingPayment = true);

    try {
      final res = await PaymentService.instance.checkOrderPaymentStatus(
        orderId: _activeOrderId ?? 0,
        invoiceId: _activeInvoiceId,
      );

      if (!mounted) return;
      setState(() {
        _isVerifyingPayment = false;
        _isPaid = res.isPaid;
        if (_completedOrderData != null) {
          _completedOrderData!['is_paid'] = res.isPaid;
          _completedOrderData!['payment_status'] = res.isPaid ? 'paid' : 'unpaid';
        }
      });

      if (res.isPaid) {
        AppToast.success('Payment completed & verified! Order marked as Paid.');
      } else {
        AppToast.info('Payment incomplete. Order registered as Unpaid.');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isVerifyingPayment = false);
      }
    }
  }

  Future<void> _handleResumePayment() async {
    if (_paymentExpiresAt != null && PaymentService.instance.isLinkExpired(_paymentExpiresAt)) {
      // 30 minutes expired: generate fresh payment session
      if (_activeInvoiceId != null) {
        setState(() => _isVerifyingPayment = true);
        final session = await PaymentService.instance.createHesabPaySession(_activeInvoiceId!);
        setState(() => _isVerifyingPayment = false);
        if (session != null && session['payment_url'] != null) {
          _activePaymentUrl = session['payment_url'].toString();
          _paymentExpiresAt = DateTime.now().add(PaymentService.linkValidityDuration);
          _startExpiryTimer();
          await AppDataManager.instance.saveOrUpdateOrder({
            'id': _activeOrderId?.toString() ?? '',
            'payment_url': _activePaymentUrl,
            'payment_expires_at': _paymentExpiresAt?.toIso8601String(),
          });
        }
      }
    }

    if (_activePaymentUrl != null && mounted) {
      await AppOverlayBrowser.show(
        context,
        url: _activePaymentUrl!,
        title: 'HesabPay Secure Checkout',
        brandColor: _brandColor,
      );
      if (mounted) {
        await _verifyPayment();
      }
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

    setState(() => _isSubmitting = true);

    try {
      final stockIds = cartItems
          .map((e) => e.product.stockId ?? int.tryParse(e.product.id) ?? 1)
          .toList();

      final quantitiesMap = <String, int>{
        for (final item in cartItems)
          (item.product.stockId ?? int.tryParse(item.product.id) ?? 1).toString(): item.quantity,
      };

      final body = {
        'shipment_info_id': int.tryParse(_selectedAddressId!) ?? 1,
        'payment_method_id': _selectedPaymentMethodId,
        'stock_ids': stockIds,
        'quantities': quantitiesMap,
      };

      final res = await ApiService.instance.post(
        '/v1/customer/checkout',
        body: body,
      );

      if (res.isSuccess && res.data is Map) {
        final data = res.data['data'] as Map<String, dynamic>? ?? {};
        // Clear cart locally
        AppController.instance.clearCart();

        final orderIds = (data['order_ids'] as List?)?.cast<dynamic>() ?? [];
        final invoiceIds = (data['invoice_ids'] as List?)?.cast<dynamic>() ?? [];
        final int? orderId = orderIds.isNotEmpty ? (int.tryParse(orderIds.first.toString()) ?? 1) : null;
        final int? invoiceId = invoiceIds.isNotEmpty ? (int.tryParse(invoiceIds.first.toString()) ?? 1) : null;
        String? paymentUrl = data['payment_url']?.toString();

        _activeOrderId = orderId;
        _activeInvoiceId = invoiceId;

        final isHesabPay = _selectedPaymentMethodId == 2;
        DateTime? expiresAt;

        if (isHesabPay) {
          if (paymentUrl == null || paymentUrl.isEmpty) {
            if (invoiceId != null) {
              final sessionData = await PaymentService.instance.createHesabPaySession(invoiceId);
              if (sessionData != null) {
                paymentUrl = sessionData['payment_url']?.toString();
              }
            }
          }

          // Fallback simulation URL for test environment if gateway unconfigured
          paymentUrl ??= 'https://developers.hesab.com/checkout/demo-session?order=${orderId ?? 1}';
          _activePaymentUrl = paymentUrl;

          // Temporary payment links are valid for maximum 30 minutes
          expiresAt = DateTime.now().add(PaymentService.linkValidityDuration);
          _paymentExpiresAt = expiresAt;
          _startExpiryTimer();
        }

        // Save order locally in AppDataManager and SQLite
        await AppDataManager.instance.saveOrUpdateOrder({
          'id': orderId?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
          'order_number': data['checkout_reference']?.toString() ?? 'CHK-${DateTime.now().millisecondsSinceEpoch}',
          'business_name': 'Layatanahi Store',
          'branch_name': 'Main Branch',
          'order_status': 'processing',
          'payment_status': 'unpaid',
          'payment_method': isHesabPay ? 'HesabPay' : 'Cash on Delivery (COD)',
          'payment_url': paymentUrl,
          'payment_expires_at': expiresAt?.toIso8601String(),
          'invoice_id': invoiceId?.toString(),
          'total_price': (data['grand_total'] ?? _calculateSubtotal(cartItems)).toString(),
          'order_date': DateTime.now().toIso8601String(),
          'items': cartItems.map((c) => {
            'product_name': c.product.name,
            'quantity': c.quantity,
            'price': c.product.price,
            'total_price': c.totalPrice,
          }).toList(),
        });

        setState(() {
          _isSubmitting = false;
          _completedOrderData = Map<String, dynamic>.from(data);
          _completedOrderData!['payment_url'] = paymentUrl;
          _completedOrderData!['payment_method_id'] = _selectedPaymentMethodId;
          _completedOrderData!['payment_status'] = 'unpaid';
          _isPaid = false;
        });

        // Automatically open payment link in app overlay browser for HesabPay
        if (isHesabPay && paymentUrl != null && paymentUrl.isNotEmpty) {
          if (mounted) {
            await AppOverlayBrowser.show(
              context,
              url: paymentUrl,
              title: 'HesabPay Secure Checkout',
              brandColor: _brandColor,
            );
          }

          // After browser closes, immediately resend verification request to site!
          if (mounted) {
            await _verifyPayment();
          }
        } else {
          AppToast.success('Order placed successfully!');
        }
      } else {
        setState(() => _isSubmitting = false);
        final errMsg = res.message ?? (res.data is Map ? res.data['message']?.toString() : null) ?? 'Checkout failed';
        AppToast.error(errMsg);
      }
    } catch (e, stack) {
      // ignore: avoid_print
      print('DEBUG ERROR in _handlePlaceOrder: $e\n$stack');
      setState(() => _isSubmitting = false);
      AppToast.error('Checkout error: $e');
    }
  }

  void _showAddAddressDialog() {
    final nameCtrl = TextEditingController(
      text: '${AppController.instance.userProfile.firstName} ${AppController.instance.userProfile.lastName}'.trim(),
    );
    final phoneCtrl = TextEditingController(
      text: AppController.instance.userProfile.phone,
    );
    final streetCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    String selectedCity = 'Kabul';
    int selectedCityId = 1;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        final bg = isDark ? const Color(0xFF1E293B) : Colors.white;
        final textColor = isDark ? Colors.white : const Color(0xFF0F172A);

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                ),
                padding: const EdgeInsets.all(24),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Add Delivery Address',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => Navigator.of(ctx).pop(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Recipient Name
                      TextField(
                        controller: nameCtrl,
                        decoration: InputDecoration(
                          labelText: 'Recipient Full Name',
                          prefixIcon: const Icon(Icons.person_outline_rounded),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Phone Number
                      TextField(
                        controller: phoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: 'Phone Number',
                          prefixIcon: const Icon(Icons.phone_outlined),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // City Dropdown
                      DropdownButtonFormField<int>(
                        initialValue: selectedCityId,
                        decoration: InputDecoration(
                          labelText: 'City',
                          prefixIcon: const Icon(Icons.location_city_rounded),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        items: const [
                          DropdownMenuItem(value: 1, child: Text('Kabul')),
                          DropdownMenuItem(value: 2, child: Text('Kandahar')),
                          DropdownMenuItem(value: 3, child: Text('Herat')),
                          DropdownMenuItem(value: 4, child: Text('Mazar-e-Sharif')),
                          DropdownMenuItem(value: 5, child: Text('Jalalabad')),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setModalState(() {
                              selectedCityId = val;
                              selectedCity = val == 1
                                  ? 'Kabul'
                                  : (val == 2
                                      ? 'Kandahar'
                                      : (val == 3
                                          ? 'Herat'
                                          : (val == 4 ? 'Mazar-e-Sharif' : 'Jalalabad')));
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 12),

                      // Street Address
                      TextField(
                        controller: streetCtrl,
                        decoration: InputDecoration(
                          labelText: 'Street Address & District',
                          prefixIcon: const Icon(Icons.home_outlined),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Delivery Instructions
                      TextField(
                        controller: notesCtrl,
                        maxLines: 2,
                        decoration: InputDecoration(
                          labelText: 'Delivery Instructions (Optional)',
                          prefixIcon: const Icon(Icons.note_alt_outlined),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Save Button
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _brandColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () async {
                            final street = streetCtrl.text.trim();
                            if (street.isEmpty) {
                              AppToast.error('Please enter street address');
                              return;
                            }

                            Navigator.of(ctx).pop();

                            // Submit to backend
                            final payload = {
                              'customer_city_id': selectedCityId,
                              'address_one': street,
                              'delivery_instructions': notesCtrl.text.trim(),
                              'latitude': 34.53,
                              'longitude': 69.17,
                              'is_default': true,
                            };

                            final res = await ApiService.instance.post(
                              '/v1/customer/shipment-info',
                              body: payload,
                            );

                            String newId = DateTime.now().millisecondsSinceEpoch.toString();
                            if (res.isSuccess && res.data is Map) {
                              final d = res.data['data'] as Map<String, dynamic>? ?? {};
                              if (d['id'] != null) newId = d['id'].toString();
                            }

                            final newAddr = ShipmentAddress(
                              id: newId,
                              recipientName: nameCtrl.text.trim().isNotEmpty ? nameCtrl.text.trim() : 'Recipient',
                              phoneNumber: phoneCtrl.text.trim(),
                              province: selectedCity,
                              city: selectedCity,
                              district: '',
                              streetAddress: street,
                              deliveryNotes: notesCtrl.text.trim(),
                              label: 'Delivery Address',
                              isDefault: true,
                            );

                            AppController.instance.addShipmentAddress(newAddr);
                            setState(() {
                              _selectedAddressId = newId;
                            });

                            AppToast.success('Address saved successfully');
                          },
                          child: const Text('Save & Use Address', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Checkout', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        elevation: 0,
        backgroundColor: cardBg,
        foregroundColor: textPrimary,
      ),
      body: _completedOrderData != null
          ? _buildOrderSuccessView(isDark, cardBg, textPrimary, textSecondary)
          : ListenableBuilder(
              listenable: AppController.instance,
              builder: (context, _) {
                final cartItems = AppController.instance.cartItems;
                if (cartItems.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.shopping_cart_outlined, size: 72, color: textSecondary),
                          const SizedBox(height: 16),
                          Text(
                            'Your Cart is Empty',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textPrimary),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Add items from catalog before proceeding to checkout.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: textSecondary, fontSize: 14),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _brandColor,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Explore Products'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final subtotal = _calculateSubtotal(cartItems);
                final currency = cartItems.first.product.price.split(' ').length > 1
                    ? cartItems.first.product.price.split(' ').last
                    : 'AFN';

                return Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 1. Delivery Address Card
                            _buildAddressSection(isDark, cardBg, borderColor, textPrimary, textSecondary),
                            const SizedBox(height: 16),

                            // 2. Payment Method Card
                            _buildPaymentMethodSection(isDark, cardBg, borderColor, textPrimary, textSecondary),
                            const SizedBox(height: 16),

                            // 3. Order Items Summary
                            _buildOrderItemsSection(cartItems, isDark, cardBg, borderColor, textPrimary, textSecondary),
                            const SizedBox(height: 16),

                            // 4. Price Breakdown
                            _buildPriceBreakdownSection(subtotal, currency, isDark, cardBg, borderColor, textPrimary, textSecondary),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),

                    // Bottom Sticky Place Order Button
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardBg,
                        border: Border(top: BorderSide(color: borderColor)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, -4),
                          ),
                        ],
                      ),
                      child: SafeArea(
                        child: SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            key: const ValueKey('place_order_button'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _brandColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              elevation: 2,
                            ),
                            onPressed: _isSubmitting ? null : () => _handlePlaceOrder(cartItems),
                            child: _isSubmitting
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.lock_outline_rounded, size: 20),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Place Order • ${_formatAmount(subtotal)} $currency',
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }

  Widget _buildAddressSection(
    bool isDark,
    Color cardBg,
    Color borderColor,
    Color textPrimary,
    Color textSecondary,
  ) {
    final addresses = AppController.instance.shipmentAddresses;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.location_on_outlined, size: 20, color: _brandColor),
                  const SizedBox(width: 8),
                  Text(
                    'Delivery Address',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textPrimary),
                  ),
                ],
              ),
              TextButton.icon(
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Add New', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                style: TextButton.styleFrom(foregroundColor: _brandColor),
                onPressed: _showAddAddressDialog,
              ),
            ],
          ),
          const SizedBox(height: 10),

          if (addresses.isEmpty)
            InkWell(
              onTap: _showAddAddressDialog,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  border: Border.all(color: _brandColor.withValues(alpha: 0.4), style: BorderStyle.solid),
                  borderRadius: BorderRadius.circular(12),
                  color: _brandColor.withValues(alpha: 0.05),
                ),
                child: Row(
                  children: [
                    Icon(Icons.add_location_alt_outlined, color: _brandColor),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'No address saved. Tap to add delivery address.',
                        style: TextStyle(fontSize: 13, color: textPrimary, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...addresses.map((addr) {
              final isSelected = _selectedAddressId == addr.id;
              return InkWell(
                onTap: () => setState(() => _selectedAddressId = addr.id),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isSelected ? _brandColor.withValues(alpha: 0.08) : Colors.transparent,
                    border: Border.all(
                      color: isSelected ? _brandColor : borderColor,
                      width: isSelected ? 1.5 : 1,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      // ignore: deprecated_member_use
                      Radio<String>(
                        value: addr.id,
                        // ignore: deprecated_member_use
                        groupValue: _selectedAddressId,
                        activeColor: _brandColor,
                        // ignore: deprecated_member_use
                        onChanged: (val) => setState(() => _selectedAddressId = val),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  addr.recipientName,
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary),
                                ),
                                if (addr.isDefault) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: _brandColor.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      'Default',
                                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: _brandColor),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${addr.streetAddress}, ${addr.city}',
                              style: TextStyle(fontSize: 13, color: textSecondary),
                            ),
                            if (addr.phoneNumber.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                addr.phoneNumber,
                                style: TextStyle(fontSize: 12, color: textSecondary),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodSection(
    bool isDark,
    Color cardBg,
    Color borderColor,
    Color textPrimary,
    Color textSecondary,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.payment_outlined, size: 20, color: _brandColor),
              const SizedBox(width: 8),
              Text(
                'Payment Method',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Cash on Delivery
          _buildPaymentOption(
            id: 1,
            title: 'Cash on Delivery (COD)',
            subtitle: 'Pay when products arrive at your doorstep',
            icon: Icons.local_shipping_outlined,
            isDark: isDark,
            borderColor: borderColor,
            textPrimary: textPrimary,
            textSecondary: textSecondary,
          ),
          const SizedBox(height: 8),

          // HesabPay Digital Payment
          _buildPaymentOption(
            id: 2,
            title: 'HesabPay',
            subtitle: 'Pay securely via HesabPay digital wallet',
            icon: Icons.account_balance_wallet_outlined,
            isDark: isDark,
            borderColor: borderColor,
            textPrimary: textPrimary,
            textSecondary: textSecondary,
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentOption({
    required int id,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isDark,
    required Color borderColor,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    final isSelected = _selectedPaymentMethodId == id;

    return InkWell(
      onTap: () => setState(() => _selectedPaymentMethodId = id),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? _brandColor.withValues(alpha: 0.08) : Colors.transparent,
          border: Border.all(
            color: isSelected ? _brandColor : borderColor,
            width: isSelected ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            // ignore: deprecated_member_use
            Radio<int>(
              value: id,
              // ignore: deprecated_member_use
              groupValue: _selectedPaymentMethodId,
              activeColor: _brandColor,
              // ignore: deprecated_member_use
              onChanged: (val) {
                if (val != null) setState(() => _selectedPaymentMethodId = val);
              },
            ),
            Icon(icon, color: isSelected ? _brandColor : textSecondary, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderItemsSection(
    List<CartItem> cartItems,
    bool isDark,
    Color cardBg,
    Color borderColor,
    Color textPrimary,
    Color textSecondary,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.inventory_2_outlined, size: 20, color: _brandColor),
              const SizedBox(width: 8),
              Text(
                'Order Items (${cartItems.length})',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...cartItems.map((item) {
            final p = item.product;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  ProductImageThumbnail(
                    imageUrl: p.imageUrl,
                    fallbackIcon: p.fallbackIcon,
                    brandColor: _brandColor,
                    width: 48,
                    height: 48,
                    borderRadius: 8,
                    iconSize: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textPrimary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Qty: ${item.quantity} × ${p.price}',
                          style: TextStyle(fontSize: 12, color: textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${_formatAmount(item.totalPrice)} AFN',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textPrimary),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPriceBreakdownSection(
    double subtotal,
    String currency,
    bool isDark,
    Color cardBg,
    Color borderColor,
    Color textPrimary,
    Color textSecondary,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Items Subtotal', style: TextStyle(fontSize: 13, color: textSecondary)),
              Text('${_formatAmount(subtotal)} $currency', style: TextStyle(fontSize: 13, color: textPrimary)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Standard Delivery', style: TextStyle(fontSize: 13, color: textSecondary)),
              Text('FREE', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.green.shade600)),
            ],
          ),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total Payable', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary)),
              Text(
                '${_formatAmount(subtotal)} $currency',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: _brandColor),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrderSuccessView(
    bool isDark,
    Color cardBg,
    Color textPrimary,
    Color textSecondary,
  ) {
    final ref = _completedOrderData?['checkout_reference']?.toString() ?? 'Reference Pending';
    final total = _completedOrderData?['grand_total']?.toString() ?? '0';
    final isHesabPay = _selectedPaymentMethodId == 2;
    final isExpired = _paymentExpiresAt != null && PaymentService.instance.isLinkExpired(_paymentExpiresAt);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          // Top Icon
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: _isPaid
                  ? Colors.green.shade50
                  : (isHesabPay ? Colors.amber.shade50 : Colors.green.shade50),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _isPaid
                  ? Icons.check_circle_rounded
                  : (isHesabPay ? Icons.pending_actions_rounded : Icons.check_circle_rounded),
              color: _isPaid
                  ? Colors.green.shade600
                  : (isHesabPay ? Colors.amber.shade700 : Colors.green.shade600),
              size: 52,
            ),
          ),
          const SizedBox(height: 18),

          // Title
          Text(
            _isPaid
                ? 'Payment Verified & Confirmed!'
                : (isHesabPay ? 'Order Placed • Payment Pending' : 'Order Placed Successfully!'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: textPrimary),
          ),
          const SizedBox(height: 8),

          // Subtitle
          Text(
            _isPaid
                ? 'Thank you! Your order has been marked as Paid and is being processed.'
                : (isHesabPay
                    ? 'Your order has been registered as Not Paid. Complete your HesabPay payment to start delivery.'
                    : 'Your order has been registered and will be collected on delivery.'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: textSecondary, height: 1.4),
          ),
          const SizedBox(height: 20),

          // HesabPay 30-Minute Expiry Countdown Card
          if (isHesabPay && !_isPaid) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isExpired
                    ? Colors.red.withValues(alpha: 0.08)
                    : Colors.amber.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isExpired
                      ? Colors.red.withValues(alpha: 0.3)
                      : Colors.amber.withValues(alpha: 0.4),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(
                        isExpired ? Icons.timer_off_outlined : Icons.timer_outlined,
                        color: isExpired ? Colors.red.shade700 : Colors.amber.shade800,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isExpired
                                  ? 'Payment Link Expired (30 min limit)'
                                  : 'Payment Link Valid for 30 Minutes',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: isExpired ? Colors.red.shade700 : Colors.amber.shade900,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isExpired
                                  ? 'The 30-minute window has elapsed. Tap below to renew payment.'
                                  : 'Expires in: ${_formatCountdown(_remainingExpiry)}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isExpired ? Colors.red.shade600 : Colors.amber.shade800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Actions within countdown card
                  Row(
                    children: [
                      // Pay Now Button (opens inner browser)
                      Expanded(
                        flex: 3,
                        child: ElevatedButton.icon(
                          key: const ValueKey('pay_now_hesabpay_button'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _brandColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: _handleResumePayment,
                          icon: const Icon(Icons.payment_rounded, size: 18),
                          label: Text(
                            isExpired ? 'Renew & Pay' : 'Pay with HesabPay',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Re-Verify Button
                      Expanded(
                        flex: 2,
                        child: OutlinedButton(
                          key: const ValueKey('verify_status_button'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: textPrimary,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            side: BorderSide(color: isDark ? const Color(0xFF475569) : const Color(0xFFCBD5E1)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: _isVerifyingPayment ? null : _verifyPayment,
                          child: _isVerifyingPayment
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Text(
                                  'Check Status',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Order Details Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Order Reference:', style: TextStyle(fontSize: 13, color: textSecondary)),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        ref,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textPrimary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total Amount:', style: TextStyle(fontSize: 13, color: textSecondary)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '$total AFN',
                        textAlign: TextAlign.end,
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: _brandColor),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Payment Method:', style: TextStyle(fontSize: 13, color: textSecondary)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        isHesabPay ? 'HesabPay Digital Wallet' : 'Cash on Delivery (COD)',
                        textAlign: TextAlign.end,
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textPrimary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Payment Status:', style: TextStyle(fontSize: 13, color: textSecondary)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _isPaid
                            ? Colors.green.withValues(alpha: 0.15)
                            : Colors.amber.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: _isPaid
                              ? Colors.green.withValues(alpha: 0.4)
                              : Colors.amber.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _isPaid ? Icons.check_circle_rounded : Icons.pending_rounded,
                            size: 14,
                            color: _isPaid ? Colors.green.shade600 : Colors.amber.shade800,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _isPaid ? 'PAID' : 'NOT PAID',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: _isPaid ? Colors.green.shade600 : Colors.amber.shade800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // View in My Orders Button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: _brandColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => MyOrdersPage(brandColor: _brandColor)),
                );
              },
              icon: const Icon(Icons.receipt_long_rounded, size: 20),
              label: const Text('View in My Orders', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 10),

          // Continue Shopping Button
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: textPrimary,
                side: BorderSide(color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Continue Shopping', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
