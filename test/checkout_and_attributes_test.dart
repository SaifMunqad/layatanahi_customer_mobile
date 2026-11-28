import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/checkout_page.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/app_database.dart';
import 'package:layatanahi_mobile/services/external_launcher_service.dart';
import 'package:layatanahi_mobile/services/payment_service.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await AppDatabase.instance.init(dbName: inMemoryDatabasePath);
  });

  group('Product Attributes Map Parsing Tests', () {
    test('Product.fromServerJson parses attributes_map with attribute_name and units', () {
      final json = {
        'id': 1,
        'stock_id': 1,
        'encoded_stock_id': 'MQ',
        'product_name': 'iPhone 15 Pro Max',
        'unit_price': 85000,
        'currency_code': 'AFN',
        'attributes_map': {
          'cpu': {
            'value': 'A17 Pro',
            'unit_symbol': null,
            'attribute_name': 'Processor',
          },
          'ram': {
            'value': '8',
            'unit_symbol': 'GB',
            'attribute_name': 'RAM',
          },
          'storage': {
            'value': '256',
            'unit_symbol': 'GB',
            'attribute_name': 'Storage',
          },
          'color': {
            'value': 'Black Titanium',
            'unit_symbol': null,
            'attribute_name': 'Color',
          },
        },
      };

      final product = Product.fromServerJson(json);
      expect(product.attributes['Processor'], equals('A17 Pro'));
      expect(product.attributes['RAM'], equals('8 GB'));
      expect(product.attributes['Storage'], equals('256 GB'));
      expect(product.attributes['Color'], equals('Black Titanium'));
      expect(product.stockId, equals(1));
      expect(product.encodedStockId, equals('MQ'));
    });

    test('Product.copyWith updates attributes and stockId cleanly', () {
      const baseProduct = Product(
        id: '1',
        name: 'Test Product',
        model: 'TP-1',
        sellerBusiness: 'Store',
        price: '10,000 AFN',
      );

      final updated = baseProduct.copyWith(
        attributes: {'RAM': '16 GB', 'Storage': '512 GB'},
        stockId: 42,
        encodedStockId: 'NDI',
        availableQuantity: 5,
      );

      expect(updated.attributes['RAM'], equals('16 GB'));
      expect(updated.attributes['Storage'], equals('512 GB'));
      expect(updated.stockId, equals(42));
      expect(updated.encodedStockId, equals('NDI'));
      expect(updated.availableQuantity, equals(5));
      expect(updated.name, equals('Test Product'));
    });
  });

  group('PaymentService Unit Tests', () {
    test('Calculates remaining time and 30-minute expiry correctly', () {
      final now = DateTime.now();
      final validFuture = now.add(const Duration(minutes: 25, seconds: 30));
      final expiredPast = now.subtract(const Duration(minutes: 5));

      expect(PaymentService.instance.isLinkExpired(validFuture), isFalse);
      expect(PaymentService.instance.isLinkExpired(expiredPast), isTrue);
      expect(PaymentService.instance.isLinkExpired(null), isTrue);

      final remaining = PaymentService.instance.getRemainingExpiryTime(validFuture);
      expect(remaining.inMinutes, inInclusiveRange(24, 26));

      final remainingExpired = PaymentService.instance.getRemainingExpiryTime(expiredPast);
      expect(remainingExpired, equals(Duration.zero));

      expect(PaymentService.instance.formatCountdown(const Duration(minutes: 29, seconds: 45)), equals('29:45'));
      expect(PaymentService.instance.formatCountdown(const Duration(minutes: 5, seconds: 7)), equals('05:07'));
      expect(PaymentService.instance.formatCountdown(Duration.zero), equals('00:00'));
    });
  });

  group('Checkout Page & HesabPay Payment Tests', () {
    setUp(() {
      // Placing an order requires a signed-in user and a saved delivery address.
      AppController.instance.debugSetLoggedIn(true);
      AppController.instance.replaceShipmentAddresses(const [
        ShipmentAddress(
          id: '1',
          customerCityId: 1,
          recipientName: 'Ahmadullah Popal',
          phoneNumber: '+93 700 123 456',
          city: 'Kabul',
          district: 'Shahr-e Naw',
          streetAddress: 'Street 4, House 12',
          isDefault: true,
        ),
      ]);
    });

    tearDown(() {
      ApiService.instance.setClientForTesting(http.Client());
      AppController.instance.clearCart();
      AppController.instance.replaceShipmentAddresses(const []);
      AppController.instance.debugSetLoggedIn(false);
    });

    testWidgets('CheckoutPage renders empty cart state when no items', (tester) async {
      AppController.instance.clearCart();

      await tester.pumpWidget(
        const MaterialApp(
          home: CheckoutPage(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Checkout'), findsOneWidget);
      expect(find.text('Your Cart is Empty'), findsOneWidget);
    });

    testWidgets('CheckoutPage completes COD checkout successfully', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      const product = Product(
        id: '1',
        name: 'Samsung Galaxy S24 Ultra',
        model: 'SM-S928B',
        sellerBusiness: 'Layatanahi Store',
        price: '75,000 AFN',
        stockId: 2,
        encodedStockId: 'Mg',
      );
      AppController.instance.addProductToCart(product);

      bool checkoutCalled = false;
      final mockClient = MockClient((request) async {
        if (request.url.path.contains('checkout')) {
          checkoutCalled = true;
          final payload = jsonDecode(request.body);
          expect(payload['payment_method_id'], equals(1));
          expect(payload['stock_ids'], equals([2]));

          return http.Response(
            jsonEncode({
              'success': true,
              'message': 'Checkout completed successfully.',
              'data': {
                'checkout_reference': 'CHK-20261112-998877',
                'grand_total': 75000,
                'order_ids': [101],
                'invoice_ids': [201],
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {'categories': [], 'banners': [], 'featured_products': []},
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      ApiService.instance.setClientForTesting(mockClient);

      await tester.pumpWidget(
        const MaterialApp(
          home: CheckoutPage(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Checkout'), findsOneWidget);
      expect(find.text('Delivery Address'), findsOneWidget);
      expect(find.text('Payment Method'), findsOneWidget);
      expect(find.text('Cash on Delivery (COD)'), findsOneWidget);

      final placeOrderBtn = find.byKey(const ValueKey('place_order_button'));
      expect(placeOrderBtn, findsOneWidget);
      await tester.runAsync(() async {
        await tester.tap(placeOrderBtn);
        await Future.delayed(const Duration(milliseconds: 200));
      });
      await tester.pumpAndSettle();

      expect(checkoutCalled, isTrue);
      expect(find.text('Order Placed Successfully!'), findsOneWidget);
      expect(find.text('CHK-20261112-998877'), findsOneWidget);
      expect(AppController.instance.cartItems.isEmpty, isTrue);
    });

    testWidgets('CheckoutPage with HesabPay opens in-app browser popup, verifies on return, and shows 30-min countdown', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        ExternalLauncherService.resetTestOverrides();
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final launchedPayments = <(Uri, LaunchMode)>[];
      ExternalLauncherService.launchUrlOverride = (uri, {LaunchMode mode = LaunchMode.platformDefault}) async {
        launchedPayments.add((uri, mode));
        return true;
      };

      const product = Product(
        id: '2',
        name: 'Apple MacBook Pro M3',
        model: 'A2992',
        sellerBusiness: 'Layatanahi Store',
        price: '120,000 AFN',
        stockId: 5,
        encodedStockId: 'NQ',
      );
      AppController.instance.addProductToCart(product);

      bool checkoutCalled = false;
      bool verifyCalled = false;

      final mockClient = MockClient((request) async {
        if (request.url.path.contains('checkout')) {
          checkoutCalled = true;
          final payload = jsonDecode(request.body);
          expect(payload['payment_method_id'], equals(2));

          return http.Response(
            jsonEncode({
              'success': true,
              'message': 'Checkout completed successfully.',
              'data': {
                'checkout_reference': 'CHK-20261112-HESABPAY-1',
                'grand_total': 120000,
                'order_ids': [303],
                'invoice_ids': [404],
                'payment_url': 'https://developers.hesab.com/checkout/test-session-123',
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path.contains('/payments/404') || request.url.path.contains('/orders/303')) {
          verifyCalled = true;
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'id': 404,
                'is_paid': false,
                'status': 'Pending',
                'paid_amount': 0,
                'grand_total': 120000,
                'order': {'id': 303, 'order_number': 'ORD-303'},
                'invoice': {'id': 404, 'invoice_number': 'INV-404'},
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {'categories': [], 'banners': []},
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      ApiService.instance.setClientForTesting(mockClient);

      await tester.pumpWidget(
        const MaterialApp(
          home: CheckoutPage(),
        ),
      );
      await tester.pumpAndSettle();

      // Select HesabPay payment method
      final hesabPayOption = find.text('HesabPay');
      expect(hesabPayOption, findsOneWidget);
      await tester.tap(hesabPayOption);
      await tester.pumpAndSettle();

      // Tap Place Order
      final placeOrderBtn = find.byKey(const ValueKey('place_order_button'));
      await tester.runAsync(() async {
        await tester.tap(placeOrderBtn);
        await Future.delayed(const Duration(milliseconds: 300));
      });
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(checkoutCalled, isTrue);

      // HesabPay checkout link should open in the platform in-app browser popup
      expect(launchedPayments.length, equals(1));
      expect(
        launchedPayments.first.$1.toString(),
        equals('https://developers.hesab.com/checkout/test-session-123'),
      );
      expect(launchedPayments.first.$2, equals(LaunchMode.inAppBrowserView));

      // Simulate user closing the browser popup and returning to the app
      await tester.runAsync(() async {
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await Future.delayed(const Duration(milliseconds: 300));
      });
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Verification should have been called automatically upon return
      expect(verifyCalled, isTrue);

      // Order should be displayed as Unpaid (since mock returned is_paid: false) with 30-min countdown
      expect(find.text('Order Placed • Payment Pending'), findsOneWidget);
      expect(find.text('Payment Link Valid for 30 Minutes'), findsOneWidget);
      expect(find.text('NOT PAID'), findsOneWidget);
      expect(find.byKey(const ValueKey('pay_now_hesabpay_button')), findsOneWidget);
      expect(find.byKey(const ValueKey('verify_status_button')), findsOneWidget);
    });
  });
}
