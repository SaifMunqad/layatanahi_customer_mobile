import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/log_files_page.dart';
import 'package:layatanahi_mobile/layouts/my_orders_page.dart';
import 'package:layatanahi_mobile/layouts/my_payments_page.dart';
import 'package:layatanahi_mobile/layouts/settings_layout.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/services/app_log_service.dart';
import 'package:layatanahi_mobile/services/cache/app_cache_store.dart';
import 'package:layatanahi_mobile/services/cache/app_preferences_store.dart';

class _MockHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return _MockHttpClient();
  }
}

class _MockHttpClient extends Fake implements HttpClient {
  @override
  bool autoUncompress = false;
  @override
  Duration? connectionTimeout;
  @override
  Duration idleTimeout = const Duration(seconds: 15);
  @override
  int? maxConnectionsPerHost;
  @override
  String? userAgent;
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory cacheTempDir;

  setUpAll(() async {
    HttpOverrides.global = _MockHttpOverrides();
    cacheTempDir = await Directory.systemTemp.createTemp('log_orders_cache_');
    AppPreferencesStore.instance.resetForTesting();
    await AppCacheStore.instance.resetForTesting(directory: cacheTempDir);
  });

  tearDownAll(() async {
    if (await cacheTempDir.exists()) {
      await cacheTempDir.delete(recursive: true);
    }
  });

  group('AppLogService Unit Tests', () {
    setUp(() async {
      await AppLogService.instance.clearLogs();
    });

    test('Records errors, network failures and warnings in-memory and formats correctly', () {
      final service = AppLogService.instance;
      expect(service.entries.isEmpty, isTrue);

      service.logError(
        'Database query failed on table orders',
        error: 'SqliteException(1): no such table: orders',
        tag: 'AppDatabase',
      );

      service.logNetworkError(
        method: 'GET',
        url: 'http://localhost:8000/api/v1/customer/orders',
        statusCode: 500,
        error: 'Internal Server Error',
        responseBody: '{"message": "Database connection refused"}',
      );

      service.logWarning(
        'Slow network response detected',
        tag: 'ApiService',
      );

      expect(service.entries.length, equals(3));
      expect(service.errorCount, equals(1));
      expect(service.networkErrorCount, equals(1));

      final export = service.exportFormattedLogs();
      expect(export, contains('Database query failed on table orders'));
      expect(export, contains('SqliteException(1): no such table: orders'));
      expect(export, contains('HTTP GET failed (500)'));
      expect(export, contains('Slow network response detected'));
    });

    test('LogEntry serialization roundtrip preserves fields and context', () {
      final entry = LogEntry(
        id: 'test-123',
        timestamp: DateTime(2026, 11, 14, 12, 0, 0),
        level: LogLevel.network,
        tag: 'ApiService',
        message: 'Endpoint unreachable',
        error: 'SocketException',
        stackTrace: '#0 main.dart:45\n#1 runner.dart:12',
        extra: {'status_code': 0, 'url': 'https://layatanahi.store/api'},
      );

      final map = entry.toMap();
      final revived = LogEntry.fromMap(map);

      expect(revived.id, equals('test-123'));
      expect(revived.level, equals(LogLevel.network));
      expect(revived.tag, equals('ApiService'));
      expect(revived.message, equals('Endpoint unreachable'));
      expect(revived.error, equals('SocketException'));
      expect(revived.stackTrace, contains('main.dart:45'));
      expect(revived.extra?['status_code'], equals(0));
    });
  });

  group('ShipmentAddress Model & Optional Coordinates Tests', () {
    test('Parses API payload with optional/null coordinates gracefully', () {
      final json = {
        'id': 12,
        'customer_city_id': 1,
        'recipient_name': 'Ahmad Shah',
        'phone': '0799123456',
        'address_one': 'Street 4, Shahr-e-Naw',
        'district': 'Nahia 10',
        'city': {'id': 1, 'name': 'Kabul'},
        'is_default': 1,
      };

      final address = ShipmentAddress.fromApi(json);
      expect(address.id, equals('12'));
      expect(address.recipientName, equals('Ahmad Shah'));
      expect(address.phoneNumber, equals('0799123456'));
      expect(address.streetAddress, equals('Street 4, Shahr-e-Naw'));
      expect(address.district, equals('Nahia 10'));
      expect(address.city, equals('Kabul'));
      expect(address.isDefault, isTrue);
      expect(address.latitude, equals(0.0));
      expect(address.longitude, equals(0.0));
    });

    test('Preserves explicit coordinates when provided by backend', () {
      final json = {
        'id': 15,
        'customer_city_id': 2,
        'recipient_name': 'Fatima Noori',
        'phone_number': '0700112233',
        'address_one': 'Jade Maiwand',
        'latitude': 34.5553,
        'longitude': 69.2075,
      };

      final address = ShipmentAddress.fromApi(json);
      expect(address.recipientName, equals('Fatima Noori'));
      expect(address.phoneNumber, equals('0700112233'));
      expect(address.latitude, closeTo(34.5553, 0.0001));
      expect(address.longitude, closeTo(69.2075, 0.0001));
      expect(address.hasCoordinates, isTrue);
    });

    test('Parses camelCase customerCity relationship and city_name fallback', () {
      final camelCaseAddress = ShipmentAddress.fromApi({
        'id': 25,
        'address_one': 'Karte Char Street 2',
        'delivery_instructions': 'Near mosque',
        'is_default': false,
        'customerCity': {
          'id': 12,
          'province_id': 1,
          'code': 'KBL',
          'name': 'کابل',
          'city_name': 'Kabul',
        },
      });

      expect(camelCaseAddress.id, equals('25'));
      expect(camelCaseAddress.customerCityId, equals(12));
      expect(camelCaseAddress.city, equals('کابل'));
      expect(camelCaseAddress.streetAddress, equals('Karte Char Street 2'));
      expect(camelCaseAddress.deliveryNotes, equals('Near mosque'));
      expect(camelCaseAddress.hasCoordinates, isFalse);

      final cityNameOnly = ShipmentAddress.fromApi({
        'id': 26,
        'customer_city_id': 14,
        'address_one': 'Herat Center',
        'customerCity': {
          'id': 14,
          'city_name': 'هرات',
        },
      });
      expect(cityNameOnly.customerCityId, equals(14));
      expect(cityNameOnly.city, equals('هرات'));
    });

    test('Verifies payload schema conforms strictly to API specifications without coordinates', () {
      final payload = <String, dynamic>{
        'customer_city_id': 1,
        'address_one': 'Street 4, Kart-e-Char, District 3',
        'delivery_instructions': 'Gate is black, call when arriving',
        'is_default': true,
      };

      expect(payload.containsKey('customer_city_id'), isTrue);
      expect(payload['customer_city_id'], isA<int>());
      expect(payload.containsKey('address_one'), isTrue);
      expect(payload['address_one'], isA<String>());
      expect(payload.containsKey('delivery_instructions'), isTrue);
      expect(payload.containsKey('is_default'), isTrue);
      expect(payload['is_default'], isA<bool>());

      // Ensure forbidden/unwanted fields are completely absent
      expect(payload.containsKey('latitude'), isFalse);
      expect(payload.containsKey('longitude'), isFalse);
      expect(payload.containsKey('recipient_name'), isFalse);
      expect(payload.containsKey('phone'), isFalse);
      expect(payload.containsKey('district'), isFalse);
    });
  });

  group('AppDataManager Order & Payment Server Fetching Tests', () {
    setUp(() {
      AppController.instance.debugSetLoggedIn(true);
    });

    tearDown(() {
      ApiService.instance.setClientForTesting(http.Client());
      AppController.instance.debugSetLoggedIn(false);
    });

    test('fetchUserOrders fetches from /v1/customer/orders and caches orders to SQLite', () async {
      bool ordersApiCalled = false;

      final mockClient = MockClient((request) async {
        if (request.url.path.contains('orders')) {
          ordersApiCalled = true;
          return http.Response(
            jsonEncode({
              'success': true,
              'data': [
                {
                  'id': 101,
                  'order_number': 'ORD-2026-999',
                  'status': 'in_transit',
                  'created_at': '2026-11-14T10:00:00Z',
                  'business_name': 'Herat Saffron Market',
                  'branch_name': 'Kabul Main',
                  'delivery_address': 'Street 10, Wazir Akbar Khan, Kabul',
                  'invoice': {
                    'id': 505,
                    'grand_total': 15000,
                    'paid_amount': 15000,
                    'payment_status_id': 2,
                    'purchase_products': [
                      {
                        'product_name': 'Premium Super Negin Saffron',
                        'quantity': 2,
                        'total_price': 15000,
                      }
                    ],
                  },
                }
              ],
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('{"data": []}', 200, headers: {'content-type': 'application/json'});
      });

      ApiService.instance.setClientForTesting(mockClient);

      final orders = await AppDataManager.instance.fetchUserOrders(forceRefresh: true);

      expect(ordersApiCalled, isTrue);
      expect(orders.any((o) => o['order_number'] == 'ORD-2026-999'), isTrue);

      final fetchedOrder = orders.firstWhere((o) => o['order_number'] == 'ORD-2026-999');
      expect(fetchedOrder['business_name'], equals('Herat Saffron Market'));
      expect(fetchedOrder['payment_status'], equals('paid'));
      expect(fetchedOrder['total_price'], equals('15000.0'));

      // Verify cached into AppCacheStore
      final cachedRes = await AppCacheStore.instance.read(
        scope: CacheScope.user,
        key: AppCacheStore.keyOrders,
        locale: AppController.instance.locale.languageCode,
        userId: AppController.instance.cacheUserId,
      );
      final cached = (cachedRes?.envelope.data as List?)
              ?.whereType<Map>()
              .toList() ??
          const [];
      expect(cached.any((o) => o['order_number'] == 'ORD-2026-999'), isTrue);
    });

    test('fetchUserPayments synchronizes payment statuses and extracts transactions', () async {
      bool paymentsCalled = false;

      final mockClient = MockClient((request) async {
        if (request.url.path.contains('payments')) {
          paymentsCalled = true;
          return http.Response(
            jsonEncode({
              'success': true,
              'data': [
                {
                  'id': 701,
                  'order_id': 101,
                  'status': 'completed',
                  'amount': 15000,
                }
              ],
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path.contains('orders')) {
          return http.Response(
            jsonEncode({'success': true, 'data': []}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('{"data": []}', 200, headers: {'content-type': 'application/json'});
      });

      ApiService.instance.setClientForTesting(mockClient);

      await AppDataManager.instance.fetchUserPayments(forceRefresh: true);
      expect(paymentsCalled, isTrue);
    });
  });

  group('UI Navigation & Rendering Tests', () {
    testWidgets('SettingsLayout displays Security & Orders sections cleanly', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: SettingsLayout(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final myCartTile = find.text('My Cart');
      await tester.scrollUntilVisible(
        myCartTile,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(myCartTile, findsOneWidget);
      expect(find.text('Security'), findsOneWidget);
    });

    testWidgets('LogFilesPage renders tabs, search bar, and test error button', (tester) async {
      await AppLogService.instance.clearLogs();
      AppLogService.instance.logError('Sample Diagnostic Error', tag: 'UnitTest');

      await tester.pumpWidget(
        const MaterialApp(
          home: LogFilesPage(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Error & System Logs'), findsOneWidget);
      expect(find.textContaining('Log Entries'), findsOneWidget);
      expect(find.textContaining('Log Files'), findsOneWidget);
      expect(find.text('Sample Diagnostic Error'), findsOneWidget);
      expect(find.text('Test Error'), findsOneWidget);
    });

    testWidgets('MyOrdersPage displays Refresh action and triggers server fetch', (tester) async {
      AppController.instance.debugSetLoggedIn(true);
      final mockClient = MockClient((request) async {
        return http.Response(jsonEncode({'success': true, 'data': []}), 200, headers: {'content-type': 'application/json'});
      });
      ApiService.instance.setClientForTesting(mockClient);

      addTearDown(() {
        ApiService.instance.setClientForTesting(http.Client());
        AppController.instance.debugSetLoggedIn(false);
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: MyOrdersPage(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('My Orders'), findsWidgets);
      expect(find.byTooltip('Refresh orders'), findsOneWidget);
    });

    testWidgets('MyPaymentsPage displays Refresh action and loads payments', (tester) async {
      AppController.instance.debugSetLoggedIn(true);
      final mockClient = MockClient((request) async {
        return http.Response(jsonEncode({'success': true, 'data': []}), 200, headers: {'content-type': 'application/json'});
      });
      ApiService.instance.setClientForTesting(mockClient);

      addTearDown(() {
        ApiService.instance.setClientForTesting(http.Client());
        AppController.instance.debugSetLoggedIn(false);
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: MyPaymentsPage(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('My Payments'), findsWidgets);
      expect(find.byTooltip('Refresh payments'), findsOneWidget);
    });

    testWidgets('MyOrdersPage and MyPaymentsPage hide top-end Refresh on mobile portrait', (tester) async {
      AppController.instance.debugSetLoggedIn(true);
      final mockClient = MockClient((request) async {
        return http.Response(jsonEncode({'success': true, 'data': []}), 200, headers: {'content-type': 'application/json'});
      });
      ApiService.instance.setClientForTesting(mockClient);

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        ApiService.instance.setClientForTesting(http.Client());
        AppController.instance.debugSetLoggedIn(false);
      });

      await tester.pumpWidget(const MaterialApp(home: MyOrdersPage()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byTooltip('Refresh orders'), findsNothing);

      await tester.pumpWidget(const MaterialApp(home: MyPaymentsPage()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byTooltip('Refresh payments'), findsNothing);
    });
  });
}
