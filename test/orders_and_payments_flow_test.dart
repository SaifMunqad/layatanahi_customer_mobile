import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/my_orders_page.dart';
import 'package:layatanahi_mobile/layouts/my_payments_page.dart';
import 'package:layatanahi_mobile/layouts/settings_layout.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/services/cache/app_cache_store.dart';
import 'package:layatanahi_mobile/services/cache/app_preferences_store.dart';
import 'package:layatanahi_mobile/services/external_launcher_service.dart';
import 'package:layatanahi_mobile/services/payment_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';
import 'package:url_launcher/url_launcher.dart';

class _MockHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _MockHttpClient();
}

class _MockHttpClient extends Fake implements HttpClient {
  @override
  bool autoUncompress = false;
  @override
  Duration idleTimeout = const Duration(seconds: 15);
  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _MockHttpClientRequest();
}

class _MockHttpClientRequest extends Fake implements HttpClientRequest {
  @override
  final HttpHeaders headers = _MockHttpHeaders();
  @override
  Future<HttpClientResponse> close() async => _MockHttpClientResponse();
}

class _MockHttpHeaders extends Fake implements HttpHeaders {
  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) {}
  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {}
}

class _MockHttpClientResponse extends Fake implements HttpClientResponse {
  static final _kTransparentImage = <int>[
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, 0x49,
    0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, 0x08, 0x06,
    0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44,
    0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00, 0x05, 0x00, 0x01, 0x0D,
    0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE, 0x42,
    0x60, 0x82,
  ];

  @override
  int get statusCode => 200;
  @override
  int get contentLength => _kTransparentImage.length;
  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;
  @override
  StreamSubscription<List<int>> listen(void Function(List<int> event)? onData,
      {Function? onError, void Function()? onDone, bool? cancelOnError}) {
    return Stream<List<int>>.value(_kTransparentImage).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }
}

class _FallbackCupertinoLocalizationsDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const _FallbackCupertinoLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      DefaultCupertinoLocalizations.load(locale);

  @override
  bool shouldReload(covariant LocalizationsDelegate<CupertinoLocalizations> old) =>
      false;
}

Widget _createLocalizedApp({
  required Widget child,
  Locale locale = const Locale('en'),
}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      _FallbackCupertinoLocalizationsDelegate(),
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    theme: ThemeData(
      colorSchemeSeed: Colors.cyan,
      useMaterial3: true,
    ),
    builder: (context, childWidget) =>
        AppToastHost(child: childWidget ?? const SizedBox.shrink()),
    home: child,
  );
}

Future<void> _pumpRealAsync(
  WidgetTester tester, {
  Finder? waitFor,
  Finder? waitUntilGone,
  int maxCycles = 40,
}) async {
  for (var i = 0; i < maxCycles; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 50));
    if (waitFor != null && waitFor.evaluate().isNotEmpty) {
      await tester.pump(const Duration(milliseconds: 350));
      return;
    }
    if (waitUntilGone != null && waitUntilGone.evaluate().isEmpty) {
      await tester.pump(const Duration(milliseconds: 350));
      return;
    }
  }
  await tester.pump(const Duration(milliseconds: 350));
}

Map<String, dynamic> _sampleServerOrder({
  int id = 101,
  String orderNumber = 'ORD-101',
  String invoiceNumber = 'INV-101',
  int invoiceId = 501,
  String status = 'pending',
  String paymentStatus = 'unpaid',
  bool canPay = true,
  double grandTotal = 4500,
  double paidAmount = 0,
  String businessName = 'Balkh Electronics',
  String trackingNumber = 'TRK-101',
  String shipmentMethod = 'Express Courier',
  String deliveryState = 'pending',
  String deliveryPosition = 'Kabul Hub',
}) {
  return {
    'id': id,
    'order_number': orderNumber,
    'status': status,
    'payment_status': paymentStatus,
    'can_pay': canPay,
    'created_at': '2026-11-25T09:30:00Z',
    'business_name': businessName,
    'branch_name': 'Kabul Central',
    'tracking_number': trackingNumber,
    'shipment_method': shipmentMethod,
    'delivery_state': deliveryState,
    'delivery_position': deliveryPosition,
    'item_count': 2,
    'invoice': {
      'id': invoiceId,
      'invoice_number': invoiceNumber,
      'grand_total': grandTotal,
      'paid_amount': paidAmount,
      'due_amount': (grandTotal - paidAmount).clamp(0.0, double.infinity),
      'payment_status': paymentStatus,
      'can_pay': canPay,
      'purchase_products': [
        {'product_name': 'Wireless Keyboard', 'quantity': 1, 'total_price': 2500},
        {'product_name': 'USB-C Hub', 'quantity': 1, 'total_price': 2000},
      ],
    },
  };
}

Map<String, dynamic> _sampleServerPayment({
  int id = 801,
  int invoiceId = 501,
  int orderId = 101,
  String invoiceNumber = 'INV-101',
  String orderNumber = 'ORD-101',
  String status = 'pending',
  double grandTotal = 4500,
  double paidAmount = 0,
  bool canPay = true,
  String businessName = 'Balkh Electronics',
}) {
  return {
    'id': id,
    'invoice_id': invoiceId,
    'order_id': orderId,
    'invoice_number': invoiceNumber,
    'order_number': orderNumber,
    'status': status,
    'payment_status': status,
    'grand_total': grandTotal,
    'paid_amount': paidAmount,
    'due_amount': (grandTotal - paidAmount).clamp(0.0, double.infinity),
    'can_pay': canPay,
    'business_name': businessName,
    'branch_name': 'Kabul Central',
    'payment_method': 'HesabPay',
    'created_at': '2026-11-25T09:30:00Z',
    'items': [
      {'product_name': 'Wireless Keyboard', 'quantity': 1, 'total_price': 2500},
      {'product_name': 'USB-C Hub', 'quantity': 1, 'total_price': 2000},
    ],
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory cacheTempDir;

  setUpAll(() async {
    HttpOverrides.global = _MockHttpOverrides();
    cacheTempDir = await Directory.systemTemp.createTemp('orders_pay_cache_');
    AppPreferencesStore.instance.resetForTesting();
    await AppCacheStore.instance.resetForTesting(directory: cacheTempDir);
  });

  tearDownAll(() async {
    if (await cacheTempDir.exists()) {
      await cacheTempDir.delete(recursive: true);
    }
  });

  setUp(() async {
    HttpOverrides.global = _MockHttpOverrides();
    AppController.instance.debugSetLoggedIn(true);
    AppDataManager.instance.clearUserSessionData();
    await AppCacheStore.instance.clearAll();
    ExternalLauncherService.resetTestOverrides();
  });

  tearDown(() {
    ApiService.instance.setClientForTesting(http.Client());
    AppController.instance.debugSetLoggedIn(false);
    AppDataManager.instance.clearUserSessionData();
    ExternalLauncherService.resetTestOverrides();
    AppToast.toastNotifier.value = null;
  });

  group('Customer Orders & Payments API Contract Tests', () {
    test('fetchUserOrders sends per_page, page, status and appends pagination page 2', () async {
      final recordedRequests = <Uri>[];

      ApiService.instance.setClientForTesting(MockClient((request) async {
        recordedRequests.add(request.url);
        expect(request.url.path, equals('/api/v1/customer/orders'));
        final page = int.tryParse(request.url.queryParameters['page'] ?? '1') ?? 1;
        expect(request.url.queryParameters['per_page'], equals('15'));

        if (page == 1) {
          return http.Response(
            jsonEncode({
              'data': [_sampleServerOrder(id: 101, orderNumber: 'ORD-101')],
              'meta': {'current_page': 1, 'last_page': 2, 'per_page': 15, 'total': 2},
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response(
          jsonEncode({
            'data': [_sampleServerOrder(id: 102, orderNumber: 'ORD-102', status: 'delivered', paymentStatus: 'paid', canPay: false, paidAmount: 4500)],
            'meta': {'current_page': 2, 'last_page': 2, 'per_page': 15, 'total': 2},
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }));

      final page1 = await AppDataManager.instance.fetchUserOrders(
        page: 1,
        perPage: 15,
        status: 'pending',
        forceRefresh: true,
      );

      expect(recordedRequests.last.queryParameters['status'], equals('pending'));
      expect(page1.length, equals(1));
      expect(AppDataManager.instance.ordersCurrentPage, equals(1));
      expect(AppDataManager.instance.ordersLastPage, equals(2));
      expect(AppDataManager.instance.ordersTotal, equals(2));
      expect(AppDataManager.instance.hasMoreOrders, isTrue);

      final page2 = await AppDataManager.instance.fetchUserOrders(
        page: 2,
        perPage: 15,
        append: true,
      );

      expect(page2.length, equals(2));
      expect(page2.map((o) => o['order_number']), containsAll(['ORD-101', 'ORD-102']));
      expect(AppDataManager.instance.hasMoreOrders, isFalse);
    });

    test('fetchOrderDetail & fetchOrderTracking hit /orders/{id} and /orders/{id}/tracking', () async {
      final hitPaths = <String>[];

      ApiService.instance.setClientForTesting(MockClient((request) async {
        hitPaths.add(request.url.path);
        if (request.url.path == '/api/v1/customer/orders/101/tracking') {
          return http.Response(
            jsonEncode({
              'data': {
                'state': 'in_transit',
                'tracking_number': 'TRK-9988',
                'shipment_method': 'Air Cargo',
                'position': 'Mazar Distribution Center',
                'timeline': [
                  {
                    'status': 'in_transit',
                    'description': 'Departed Kabul facility',
                    'location': 'Mazar Distribution Center',
                    'timestamp': '2026-11-26T08:00:00Z',
                  }
                ],
              }
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path == '/api/v1/customer/orders/101') {
          return http.Response(
            jsonEncode({
              'data': _sampleServerOrder(
                id: 101,
                trackingNumber: 'TRK-9988',
                shipmentMethod: 'Air Cargo',
                deliveryState: 'in_transit',
                deliveryPosition: 'Mazar Distribution Center',
              ),
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('{}', 404);
      }));

      final detailRes = await AppDataManager.instance.fetchOrderDetail(101);
      final trackRes = await AppDataManager.instance.fetchOrderTracking(101);

      expect(hitPaths, containsAll(['/api/v1/customer/orders/101', '/api/v1/customer/orders/101/tracking']));
      expect(detailRes.success, isTrue);
      expect(detailRes.data?['tracking_number'], equals('TRK-9988'));
      expect(trackRes.success, isTrue);
      expect(trackRes.data?['state'], equals('in_transit'));
      expect((trackRes.data?['timeline'] as List).length, equals(1));
    });

    test('cancelOrder posts to /orders/{id}/cancel and handles both 200 and 422', () async {
      bool allowCancel = true;

      ApiService.instance.setClientForTesting(MockClient((request) async {
        expect(request.method, equals('POST'));
        expect(request.url.path, equals('/api/v1/customer/orders/101/cancel'));
        if (allowCancel) {
          return http.Response(
            jsonEncode({
              'message': 'Order cancelled.',
              'data': _sampleServerOrder(
                id: 101,
                status: 'cancelled',
                canPay: false,
                deliveryState: 'cancelled',
              ),
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response(
          jsonEncode({'message': 'Shipped orders cannot be cancelled.'}),
          422,
          headers: {'content-type': 'application/json'},
        );
      }));

      final okRes = await AppDataManager.instance.cancelOrder(101);
      expect(okRes.success, isTrue);
      expect(okRes.statusCode, equals(200));
      expect(okRes.data?['order_status'], equals('cancelled'));

      allowCancel = false;
      final rejectedRes = await AppDataManager.instance.cancelOrder(101);
      expect(rejectedRes.success, isFalse);
      expect(rejectedRes.statusCode, equals(422));
      expect(rejectedRes.message, equals('Shipped orders cannot be cancelled.'));
    });

    test('HesabPay session creation, verification, payments list & receipt API contracts', () async {
      final requests = <String>[];

      ApiService.instance.setClientForTesting(MockClient((request) async {
        requests.add('${request.method} ${request.url.path}');
        if (request.method == 'POST' &&
            request.url.path == '/api/v1/customer/payments/hesabpay/session') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['invoice_id'], equals(501));
          return http.Response(
            jsonEncode({
              'data': {
                'session_id': 'sess_abc_123',
                'payment_url': 'https://pay.hesab.com/checkout/sess_abc_123',
                'invoice_id': 501,
                'grand_total': 4500,
              }
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.method == 'POST' &&
            request.url.path == '/api/v1/customer/payments/hesabpay/verify') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['session_id'], equals('sess_abc_123'));
          return http.Response(
            jsonEncode({
              'message': 'Payment verified.',
              'data': {'verified': true, 'status': 'paid'},
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.method == 'GET' &&
            request.url.path == '/api/v1/customer/payments') {
          expect(request.url.queryParameters['status'], equals('paid'));
          expect(request.url.queryParameters['search'], equals('INV-101'));
          return http.Response(
            jsonEncode({
              'data': [
                _sampleServerPayment(
                  id: 801,
                  status: 'paid',
                  paidAmount: 4500,
                  canPay: false,
                ),
              ],
              'meta': {'current_page': 1, 'last_page': 1, 'per_page': 15, 'total': 1},
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.method == 'GET' &&
            request.url.path == '/api/v1/customer/payments/receipt/501') {
          return http.Response(
            jsonEncode({
              'data': {
                'invoice_id': 501,
                'invoice_number': 'INV-101',
                'grand_total': 4500,
                'paid_amount': 4500,
                'due_amount': 0,
                'payment_status': 'paid',
                'items': [
                  {'product_name': 'Wireless Keyboard', 'quantity': 1, 'total_price': 2500},
                ],
                'payments': [
                  {'amount': 4500, 'payment_method': 'HesabPay', 'status': 'paid'},
                ],
              }
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('{}', 404);
      }));

      final session = await PaymentService.instance.createHesabPaySessionDetailed(501);
      expect(session.data?['session_id'], equals('sess_abc_123'));
      expect(session.data?['payment_url'], contains('hesab.com'));

      final verified = await PaymentService.instance.verifyHesabPaySessionDetailed('sess_abc_123');
      expect(verified.isPaid, isTrue);

      final payments = await AppDataManager.instance.fetchUserPayments(
        status: 'paid',
        search: 'INV-101',
        forceRefresh: true,
      );
      expect(payments.length, equals(1));
      expect(payments.first['payment_status'], equals('paid'));

      final receipt = await PaymentService.instance.fetchPaymentReceipt(501);
      expect(receipt?['invoice_number'], equals('INV-101'));
      expect((receipt?['payments'] as List).length, equals(1));

      expect(
        requests,
        containsAll([
          'POST /api/v1/customer/payments/hesabpay/session',
          'POST /api/v1/customer/payments/hesabpay/verify',
          'GET /api/v1/customer/payments',
          'GET /api/v1/customer/payments/receipt/501',
        ]),
      );
    });
  });

  group('MyOrdersPage, MyPaymentsPage & SettingsLayout UI Flow Tests', () {
    testWidgets('SettingsLayout exposes My Orders and My Payments tiles', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(_createLocalizedApp(child: const SettingsLayout()));
      await tester.pumpAndSettle();

      final paymentsTile = find.text('My Payments');
      await tester.scrollUntilVisible(
        paymentsTile,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('My Orders'), findsOneWidget);
      expect(paymentsTile, findsOneWidget);
    });

    testWidgets('Orders tab renders live data, hides Delete, enforces conditional Cancel & Pay + HesabPay flow', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      bool order101Paid = false;
      bool order101Cancelled = false;
      bool verifyCalled = false;
      String? launchedPaymentUrl;

      ExternalLauncherService.launchUrlOverride = (uri, {LaunchMode? mode}) async {
        launchedPaymentUrl = uri.toString();
        return true;
      };

      ApiService.instance.setClientForTesting(MockClient((request) async {
        if (request.url.path == '/api/v1/customer/orders' && request.method == 'GET') {
          return http.Response(
            jsonEncode({
              'data': [
                _sampleServerOrder(
                  id: 101,
                  orderNumber: 'ORD-101',
                  invoiceNumber: 'INV-101',
                  invoiceId: 501,
                  status: order101Cancelled ? 'cancelled' : 'pending',
                  paymentStatus: order101Paid ? 'paid' : 'unpaid',
                  canPay: !order101Paid && !order101Cancelled,
                  paidAmount: order101Paid ? 4500 : 0,
                  businessName: 'Balkh Electronics',
                ),
                _sampleServerOrder(
                  id: 102,
                  orderNumber: 'ORD-102',
                  invoiceNumber: 'INV-102',
                  invoiceId: 502,
                  status: 'shipped',
                  paymentStatus: 'paid',
                  canPay: false,
                  paidAmount: 7800,
                  grandTotal: 7800,
                  businessName: 'Herat Tech',
                ),
              ],
              'meta': {'current_page': 1, 'last_page': 1, 'per_page': 15, 'total': 2},
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path == '/api/v1/customer/payments/hesabpay/session' &&
            request.method == 'POST') {
          return http.Response(
            jsonEncode({
              'data': {
                'session_id': 'sess_ui_101',
                'payment_url': 'https://pay.hesab.com/pay/sess_ui_101',
                'invoice_id': 501,
                'grand_total': 4500,
              }
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path == '/api/v1/customer/payments/hesabpay/verify' &&
            request.method == 'POST') {
          verifyCalled = true;
          order101Paid = true;
          return http.Response(
            jsonEncode({
              'data': {'verified': true, 'status': 'paid'}
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path == '/api/v1/customer/payments' && request.method == 'GET') {
          return http.Response(
            jsonEncode({
              'data': [],
              'meta': {'current_page': 1, 'last_page': 1, 'per_page': 15, 'total': 0},
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path == '/api/v1/customer/orders/101/cancel' &&
            request.method == 'POST') {
          order101Cancelled = true;
          return http.Response(
            jsonEncode({
              'message': 'Order cancelled successfully.',
              'data': _sampleServerOrder(
                id: 101,
                status: 'cancelled',
                canPay: false,
                deliveryState: 'cancelled',
              ),
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('{}', 404);
      }));

      await tester.pumpWidget(_createLocalizedApp(child: const MyOrdersPage()));
      await _pumpRealAsync(tester, waitFor: find.text('ORD-101'));

      // Sample mock order must NOT appear when signed in
      expect(find.text('#LAY-90214'), findsNothing);
      expect(find.text('ORD-101'), findsOneWidget);
      expect(find.text('ORD-102'), findsOneWidget);
      expect(find.textContaining('INV-101'), findsOneWidget);

      // Must show Cancel (only on ORD-101, NOT ORD-102 which is shipped) and NEVER Delete
      expect(find.text('Delete'), findsNothing);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Pay'), findsOneWidget);

      // Trigger HesabPay flow on ORD-101
      await tester.tap(find.text('Pay'));
      await _pumpRealAsync(tester, maxCycles: 10);
      expect(launchedPaymentUrl, equals('https://pay.hesab.com/pay/sess_ui_101'));

      // Simulate leaving to browser popup and returning to trigger verification
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await _pumpRealAsync(tester, waitUntilGone: find.text('Pay'));

      expect(verifyCalled, isTrue);
      // Pay button disappears once paid
      expect(find.text('Pay'), findsNothing);

      // Cancel ORD-101 via confirmation dialog
      await tester.tap(find.text('Cancel'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Cancel Order?'), findsOneWidget);

      await tester.tap(find.text('Yes, Cancel Order'));
      await _pumpRealAsync(tester, maxCycles: 20);

      expect(order101Cancelled, isTrue);
      expect(find.text('Cancel'), findsNothing);
    });

    testWidgets('Delivery Tracking tab renders tracking details, search, timeline, and omits Cancel/Delete/Pay', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      ApiService.instance.setClientForTesting(MockClient((request) async {
        if (request.url.path == '/api/v1/customer/orders') {
          return http.Response(
            jsonEncode({
              'data': [
                _sampleServerOrder(
                  id: 201,
                  orderNumber: 'ORD-201',
                  status: 'pending',
                  paymentStatus: 'unpaid',
                  canPay: true,
                  businessName: 'Pamir Crafts',
                  trackingNumber: 'TRK-PAMIR-201',
                  shipmentMethod: 'City Express',
                  deliveryState: 'in_transit',
                  deliveryPosition: 'Pul-e-Surkh Hub',
                ),
              ],
              'meta': {'current_page': 1, 'last_page': 1, 'per_page': 15, 'total': 1},
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path == '/api/v1/customer/orders/201/tracking') {
          return http.Response(
            jsonEncode({
              'data': {
                'state': 'in_transit',
                'tracking_number': 'TRK-PAMIR-201',
                'shipment_method': 'City Express',
                'position': 'Pul-e-Surkh Hub',
                'timeline': [
                  {
                    'status': 'in_transit',
                    'description': 'Package arrived at sorting hub',
                    'location': 'Pul-e-Surkh Hub',
                    'timestamp': '2026-11-26T10:15:00Z',
                  },
                ],
              }
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path == '/api/v1/customer/orders/201') {
          return http.Response(
            jsonEncode({
              'data': _sampleServerOrder(
                id: 201,
                orderNumber: 'ORD-201',
                trackingNumber: 'TRK-PAMIR-201',
                shipmentMethod: 'City Express',
                deliveryState: 'in_transit',
                deliveryPosition: 'Pul-e-Surkh Hub',
              ),
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('{}', 404);
      }));

      await tester.pumpWidget(_createLocalizedApp(child: const MyOrdersPage()));
      await _pumpRealAsync(tester, waitFor: find.text('ORD-201'));

      // Switch to Delivery Tracking tab
      await tester.tap(find.text('Delivery Tracking'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('ORD-201'), findsOneWidget);
      expect(find.textContaining('TRK-PAMIR-201'), findsOneWidget);
      expect(find.textContaining('City Express'), findsOneWidget);
      expect(find.text('Pul-e-Surkh Hub'), findsOneWidget);
      expect(find.text('2 items'), findsOneWidget);
      expect(find.text('Track Order'), findsOneWidget);
      expect(find.text('View'), findsOneWidget);

      // Delivery Tracking tab must NOT show Cancel, Delete, or Pay actions
      expect(find.text('Cancel'), findsNothing);
      expect(find.text('Delete'), findsNothing);
      expect(find.text('Pay'), findsNothing);

      // Open tracking bottom sheet
      await tester.tap(find.text('Track Order'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await _pumpRealAsync(
        tester,
        waitUntilGone: find.byType(LinearProgressIndicator),
      );

      expect(find.text('Tracking Timeline'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Package arrived at sorting hub'),
        150,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Package arrived at sorting hub'), findsOneWidget);
    });

    testWidgets('MyPaymentsPage loads live payments, opens receipt sheet, and handles pagination', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      ApiService.instance.setClientForTesting(MockClient((request) async {
        if (request.url.path == '/api/v1/customer/payments') {
          final page = int.tryParse(request.url.queryParameters['page'] ?? '1') ?? 1;
          if (page == 1) {
            return http.Response(
              jsonEncode({
                'data': [
                  _sampleServerPayment(
                    id: 801,
                    invoiceId: 501,
                    invoiceNumber: 'INV-801',
                    orderNumber: 'ORD-801',
                    status: 'paid',
                    grandTotal: 12000,
                    paidAmount: 12000,
                    canPay: false,
                    businessName: 'Kabul Solar Co.',
                  ),
                ],
                'meta': {'current_page': 1, 'last_page': 2, 'per_page': 15, 'total': 2},
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response(
            jsonEncode({
              'data': [
                _sampleServerPayment(
                  id: 802,
                  invoiceId: 502,
                  invoiceNumber: 'INV-802',
                  orderNumber: 'ORD-802',
                  status: 'pending',
                  grandTotal: 3500,
                  paidAmount: 0,
                  canPay: true,
                  businessName: 'Kandahar Spices',
                ),
              ],
              'meta': {'current_page': 2, 'last_page': 2, 'per_page': 15, 'total': 2},
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path == '/api/v1/customer/payments/receipt/501') {
          return http.Response(
            jsonEncode({
              'data': {
                'invoice_id': 501,
                'invoice_number': 'INV-801',
                'grand_total': 12000,
                'paid_amount': 12000,
                'due_amount': 0,
                'payment_status': 'paid',
                'items': [
                  {'product_name': 'Solar Inverter 3KW', 'quantity': 1, 'total_price': 12000},
                ],
                'payments': [
                  {'amount': 12000, 'payment_method': 'HesabPay', 'status': 'paid'},
                ],
              }
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('{}', 404);
      }));

      await tester.pumpWidget(_createLocalizedApp(child: const MyPaymentsPage()));
      await _pumpRealAsync(tester, waitFor: find.text('INV-801'));

      expect(find.text('INV-801'), findsOneWidget);
      expect(find.text('Kabul Solar Co.'), findsOneWidget);
      expect(find.text('Page 1 of 2 (2 total)'), findsOneWidget);
      expect(find.text('Load More'), findsOneWidget);

      // Load page 2
      await tester.tap(find.text('Load More'));
      await _pumpRealAsync(tester, waitFor: find.text('INV-802'));

      expect(find.text('INV-802'), findsOneWidget);
      expect(find.text('Kandahar Spices'), findsOneWidget);
      expect(find.text('Pay'), findsOneWidget);

      // Tap first card to open Receipt sheet
      await tester.tap(find.text('INV-801'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await _pumpRealAsync(
        tester,
        waitUntilGone: find.byType(LinearProgressIndicator),
      );

      expect(find.text('Payment Receipt'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Payments History'),
        150,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.textContaining('Solar Inverter 3KW'), findsOneWidget);
      expect(find.text('Payments History'), findsOneWidget);
    });

    testWidgets('Portrait phone (400x800) renders without layout overflow and supports fa_AF & ps locales', (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      ApiService.instance.setClientForTesting(MockClient((request) async {
        if (request.url.path == '/api/v1/customer/orders') {
          return http.Response(
            jsonEncode({
              'data': [_sampleServerOrder(id: 301, orderNumber: 'ORD-301')],
              'meta': {'current_page': 1, 'last_page': 1, 'per_page': 15, 'total': 1},
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path == '/api/v1/customer/payments') {
          return http.Response(
            jsonEncode({
              'data': [_sampleServerPayment(id: 901, invoiceNumber: 'INV-901')],
              'meta': {'current_page': 1, 'last_page': 1, 'per_page': 15, 'total': 1},
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('{}', 404);
      }));

      // Dari (fa_AF) MyOrdersPage
      await tester.pumpWidget(
        _createLocalizedApp(
          locale: const Locale('fa', 'AF'),
          child: const MyOrdersPage(),
        ),
      );
      await _pumpRealAsync(tester, waitFor: find.text('ORD-301'));
      expect(find.text('سفارش‌های من'), findsWidgets);
      expect(find.text('پیگیری تحویل'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Pashto (ps) MyPaymentsPage
      await tester.pumpWidget(
        _createLocalizedApp(
          locale: const Locale('ps'),
          child: const MyPaymentsPage(),
        ),
      );
      await _pumpRealAsync(tester, waitFor: find.text('INV-901'));
      expect(find.text('زما تادیات'), findsWidgets);
      expect(find.text('ټوله تادیه'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Expired & Orphaned Payment Cleanup and Active Link Reuse', () {
    testWidgets(
      'hides and deletes payments whose order is no longer shown on the server',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        // Pre-seed cache with an orphaned payment whose order was deleted after 1h
        await tester.runAsync(() async {
          await AppCacheStore.instance.write(
            scope: CacheScope.user,
            key: AppCacheStore.keyPayments,
            locale: AppController.instance.locale.languageCode,
            userId: AppController.instance.cacheUserId,
            data: [
              _sampleServerPayment(
                id: 991,
                orderId: 9991,
                invoiceId: 8991,
                invoiceNumber: 'INV-ORPHAN',
                orderNumber: 'ORD-ORPHAN',
                status: 'pending',
              ),
            ],
          );
          await AppDataManager.instance.loadFromLocalCache();
        });

        ApiService.instance.setClientForTesting(MockClient((request) async {
          if (request.url.path == '/api/v1/customer/orders') {
            // Only order 101 exists; order 9991 was deleted on server after 1 hour
            return http.Response(
              jsonEncode({
                'data': [
                  _sampleServerOrder(
                    id: 101,
                    orderNumber: 'ORD-101',
                    invoiceNumber: 'INV-101',
                    invoiceId: 501,
                  ),
                ],
                'meta': {'current_page': 1, 'last_page': 1, 'per_page': 50, 'total': 1},
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          if (request.url.path == '/api/v1/customer/payments') {
            return http.Response(
              jsonEncode({
                'data': [
                  _sampleServerPayment(
                    id: 801,
                    orderId: 101,
                    invoiceId: 501,
                    invoiceNumber: 'INV-101',
                    orderNumber: 'ORD-101',
                    status: 'pending',
                  ),
                  // Server still returned a stale payment for deleted order 9991
                  _sampleServerPayment(
                    id: 991,
                    orderId: 9991,
                    invoiceId: 8991,
                    invoiceNumber: 'INV-ORPHAN',
                    orderNumber: 'ORD-ORPHAN',
                    status: 'pending',
                  ),
                ],
                'meta': {'current_page': 1, 'last_page': 1, 'per_page': 15, 'total': 2},
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response('{}', 404);
        }));

        await tester.pumpWidget(_createLocalizedApp(child: const MyPaymentsPage()));
        await _pumpRealAsync(tester, waitFor: find.text('INV-101'));

        // INV-101 is visible; INV-ORPHAN (whose order is missing) must be removed
        expect(find.text('INV-101'), findsOneWidget);
        expect(find.text('INV-ORPHAN'), findsNothing);
        expect(
          AppDataManager.instance.payments.any((p) => p['id']?.toString() == '991'),
          isFalse,
        );

        final cachedRes = await tester.runAsync(
          () => AppCacheStore.instance.read(
            scope: CacheScope.user,
            key: AppCacheStore.keyPayments,
            locale: AppController.instance.locale.languageCode,
            userId: AppController.instance.cacheUserId,
          ),
        );
        final cached = (cachedRes?.envelope.data as List?)
                ?.whereType<Map>()
                .toList() ??
            const [];
        expect(cached.any((p) => p['id']?.toString() == '991'), isFalse);
      },
    );

    testWidgets(
      'removes expired timed payment automatically and creates new HesabPay payment from Orders page',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final expiredAt =
            DateTime.now().subtract(const Duration(minutes: 5)).toIso8601String();
        bool sessionCreateCalled = false;
        String? launchedUrl;

        ExternalLauncherService.launchUrlOverride = (uri, {LaunchMode? mode}) async {
          launchedUrl = uri.toString();
          return true;
        };

        ApiService.instance.setClientForTesting(MockClient((request) async {
          if (request.url.path == '/api/v1/customer/orders') {
            final order = _sampleServerOrder(
              id: 701,
              orderNumber: 'ORD-701',
              invoiceNumber: 'INV-701',
              invoiceId: 1701,
              status: 'pending',
              paymentStatus: 'unpaid',
              canPay: true,
            );
            order['payment_url'] = 'https://pay.hesab.com/expired-link';
            order['payment_expires_at'] = expiredAt;
            return http.Response(
              jsonEncode({
                'data': [order],
                'meta': {'current_page': 1, 'last_page': 1, 'per_page': 50, 'total': 1},
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          if (request.url.path == '/api/v1/customer/payments') {
            final expiredPayment = _sampleServerPayment(
              id: 7001,
              orderId: 701,
              invoiceId: 1701,
              invoiceNumber: 'INV-701',
              orderNumber: 'ORD-701',
              status: 'pending',
            );
            expiredPayment['payment_url'] = 'https://pay.hesab.com/expired-link';
            expiredPayment['expires_at'] = expiredAt;
            return http.Response(
              jsonEncode({
                'data': [expiredPayment],
                'meta': {'current_page': 1, 'last_page': 1, 'per_page': 15, 'total': 1},
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          if (request.url.path == '/api/v1/customer/payments/hesabpay/session' &&
              request.method == 'POST') {
            sessionCreateCalled = true;
            return http.Response(
              jsonEncode({
                'data': {
                  'session_id': 'sess_new_701',
                  'payment_url': 'https://pay.hesab.com/pay/sess_new_701',
                  'invoice_id': 1701,
                  'grand_total': 4500,
                }
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response('{}', 404);
        }));

        // 1. Open MyPaymentsPage -> expired payment must be automatically removed
        await tester.pumpWidget(_createLocalizedApp(child: const MyPaymentsPage()));
        await _pumpRealAsync(tester, maxCycles: 25);

        expect(find.text('INV-701'), findsNothing);
        expect(AppDataManager.instance.payments, isEmpty);

        // 2. Open MyOrdersPage -> expired link was cleared, so tapping Pay creates a new session
        await tester.pumpWidget(_createLocalizedApp(child: const MyOrdersPage()));
        await _pumpRealAsync(tester, waitFor: find.text('ORD-701'));

        expect(find.text('Pay'), findsOneWidget);
        await tester.tap(find.text('Pay'));
        await _pumpRealAsync(tester, maxCycles: 15);

        expect(sessionCreateCalled, isTrue);
        expect(launchedUrl, equals('https://pay.hesab.com/pay/sess_new_701'));
      },
    );

    testWidgets(
      'opens existing HesabPay payment_url directly from Orders page when time remains',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final futureExp =
            DateTime.now().add(const Duration(minutes: 20)).toIso8601String();
        bool sessionCreateCalled = false;
        String? launchedUrl;

        ExternalLauncherService.launchUrlOverride = (uri, {LaunchMode? mode}) async {
          launchedUrl = uri.toString();
          return true;
        };

        ApiService.instance.setClientForTesting(MockClient((request) async {
          if (request.url.path == '/api/v1/customer/orders') {
            final order = _sampleServerOrder(
              id: 702,
              orderNumber: 'ORD-702',
              invoiceNumber: 'INV-702',
              invoiceId: 1702,
              status: 'pending',
              paymentStatus: 'unpaid',
              canPay: true,
            );
            // Active link returned by HesabPay without requiring session_id
            order['payment_url'] = 'https://pay.hesab.com/active/702';
            order['payment_expires_at'] = futureExp;
            return http.Response(
              jsonEncode({
                'data': [order],
                'meta': {'current_page': 1, 'last_page': 1, 'per_page': 15, 'total': 1},
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          if (request.url.path == '/api/v1/customer/payments/hesabpay/session') {
            sessionCreateCalled = true;
            return http.Response('{}', 500);
          }
          return http.Response('{}', 404);
        }));

        await tester.pumpWidget(_createLocalizedApp(child: const MyOrdersPage()));
        await _pumpRealAsync(tester, waitFor: find.text('ORD-702'));

        expect(find.text('Pay'), findsOneWidget);
        await tester.tap(find.text('Pay'));
        await _pumpRealAsync(tester, maxCycles: 15);

        expect(sessionCreateCalled, isFalse);
        expect(launchedUrl, equals('https://pay.hesab.com/active/702'));
      },
    );
  });
}
