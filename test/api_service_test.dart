import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:layatanahi_mobile/services/api_service.dart';

void main() {
  group('ApiConfig Tests', () {
    tearDown(() {
      ApiConfig.setCustomBaseUrl(null);
      ApiConfig.forceLocalhost = false;
    });

    test('BaseUrl returns custom url when set', () {
      ApiConfig.setCustomBaseUrl('http://192.168.1.50:8000/api/');
      expect(ApiConfig.baseUrl, equals('http://192.168.1.50:8000/api'));
    });

    test('BaseUrl allows both http and https and shorthand prefixes', () {
      // Explicit http
      ApiConfig.setCustomBaseUrl('http://xya.sd');
      expect(ApiConfig.baseUrl, equals('http://xya.sd/api'));

      // Explicit https
      ApiConfig.setCustomBaseUrl('https://xya.sd');
      expect(ApiConfig.baseUrl, equals('https://xya.sd/api'));

      // Shorthand http/
      ApiConfig.setCustomBaseUrl('http/xya.sd');
      expect(ApiConfig.baseUrl, equals('http://xya.sd/api'));

      // Shorthand https/
      ApiConfig.setCustomBaseUrl('https/xya.sd');
      expect(ApiConfig.baseUrl, equals('https://xya.sd/api'));

      // Bare host defaults to http (not https)
      ApiConfig.setCustomBaseUrl('xya.sd');
      expect(ApiConfig.baseUrl, equals('http://xya.sd/api'));
    });

    test('normalizeEndpoint previews without mutating customBaseUrl', () {
      expect(ApiConfig.normalizeEndpoint('http://test.local:8000'), equals('http://test.local:8000/api'));
      expect(ApiConfig.normalizeEndpoint('https://api.domain.com'), equals('https://api.domain.com/api'));
      expect(ApiConfig.normalizeEndpoint('http/myhost.com'), equals('http://myhost.com/api'));
      expect(ApiConfig.normalizeEndpoint('https/secure.com'), equals('https://secure.com/api'));
    });

    test('BaseUrl fallback on desktop/test environment', () {
      ApiConfig.setCustomBaseUrl(null);
      expect(ApiConfig.baseUrl, contains(':8000/api'));
    });
  });

  group('ApiService Request & Response Tests', () {
    tearDown(() {
      ApiConfig.setCustomBaseUrl(null);
    });

    test('GET request successfully parses JSON payload', () async {
      ApiConfig.setCustomBaseUrl('http://localhost:8000/api');

      final mockClient = MockClient((request) async {
        expect(request.url.path, equals('/api/products'));
        expect(request.headers['Accept'], equals('application/json'));
        expect(request.headers.containsKey('Authorization'), isFalse);

        return http.Response(
          jsonEncode({
            'status': 'success',
            'data': [
              {'id': 1, 'name': 'MacBook Pro', 'price': '120000'}
            ]
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      ApiService.instance.setClientForTesting(mockClient);

      final response = await ApiService.instance.get('/products');
      expect(response.isSuccess, isTrue);
      expect(response.statusCode, equals(200));
      expect(response.data['status'], equals('success'));
      expect(response.data['data'], isA<List>());
    });

    test('POST request submits JSON body correctly', () async {
      ApiConfig.setCustomBaseUrl('http://localhost:8000/api');

      final mockClient = MockClient((request) async {
        expect(request.method, equals('POST'));
        expect(request.url.path, equals('/api/orders'));
        final body = jsonDecode(request.body);
        expect(body['product_id'], equals(42));

        return http.Response(
          jsonEncode({'message': 'Order created', 'order_id': 999}),
          201,
          headers: {'content-type': 'application/json'},
        );
      });

      ApiService.instance.setClientForTesting(mockClient);

      final response = await ApiService.instance.post(
        '/orders',
        body: {'product_id': 42, 'quantity': 1},
      );

      expect(response.isSuccess, isTrue);
      expect(response.statusCode, equals(201));
      expect(response.message, equals('Order created'));
      expect(response.data['order_id'], equals(999));
    });

    test('Error status codes parse error messages gracefully', () async {
      ApiConfig.setCustomBaseUrl('http://localhost:8000/api');

      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'message': 'Unauthenticated.'}),
          401,
          headers: {'content-type': 'application/json'},
        );
      });

      ApiService.instance.setClientForTesting(mockClient);

      final response = await ApiService.instance.get('/user');
      expect(response.isSuccess, isFalse);
      expect(response.statusCode, equals(401));
      expect(response.message, equals('Unauthenticated.'));
    });

    test('GET connection failures do not expose endpoint or socket details', () async {
      ApiConfig.setCustomBaseUrl('http://private.example:8000/api');

      ApiService.instance.setClientForTesting(
        MockClient((request) async => throw const SocketException('private socket detail')),
      );

      final response = await ApiService.instance.get('/products');

      expect(response.isSuccess, isFalse);
      expect(response.message, contains('Failed to connect'));
      expect(response.message, isNot(contains('private.example')));
      expect(response.message, isNot(contains('private socket detail')));
    });

    test('HealthCheck checks connectivity and returns latency', () async {
      ApiConfig.setCustomBaseUrl('http://localhost:8000/api');

      final mockClient = MockClient((request) async {
        return http.Response('{"status": "ok"}', 200);
      });

      ApiService.instance.setClientForTesting(mockClient);

      final check = await ApiService.instance.checkConnection(testEndpoint: '/health');
      expect(check.isReachable, isTrue);
      expect(check.statusCode, equals(200));
      expect(check.latencyMs, greaterThanOrEqualTo(0));
    });

    test('Endpoint handles both /api/v1/ and /v1/ paths correctly', () async {
      ApiConfig.setCustomBaseUrl('http://localhost:8000/api');

      final mockClient = MockClient((request) async {
        expect(request.url.path, equals('/api/v1/customer/home'));
        return http.Response('{"success": true}', 200, headers: {'content-type': 'application/json'});
      });

      ApiService.instance.setClientForTesting(mockClient);

      final res1 = await ApiService.instance.get('/api/v1/customer/home');
      expect(res1.isSuccess, isTrue);

      final res2 = await ApiService.instance.get('/v1/customer/home');
      expect(res2.isSuccess, isTrue);
    });

    test('Attaches SetApiLocale standard language headers (Accept-Language and X-App-Language)', () async {
      ApiConfig.setCustomBaseUrl('http://localhost:8000/api');

      final mockClient = MockClient((request) async {
        final acceptLang = request.headers['Accept-Language'];
        final xAppLang = request.headers['X-App-Language'];

        if (acceptLang == 'en') {
          expect(xAppLang, equals('1'));
        } else if (acceptLang == 'ps') {
          expect(xAppLang, equals('3'));
        } else {
          expect(acceptLang, equals('fa_AF'));
          expect(xAppLang, equals('2'));
        }

        return http.Response('{"success": true}', 200, headers: {'content-type': 'application/json'});
      });

      ApiService.instance.setClientForTesting(mockClient);

      final response = await ApiService.instance.get('/health');
      expect(response.isSuccess, isTrue);
    });
  });
}
