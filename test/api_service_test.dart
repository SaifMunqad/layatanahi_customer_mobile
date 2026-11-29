import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:layatanahi_mobile/services/api_service.dart';

void main() {
  group('ApiConfig Tests', () {
    test('BaseUrl is set to production endpoint', () {
      expect(ApiConfig.baseUrl, equals('https://layatanahi.store/api'));
    });

    test('ServerOrigin is set to production origin', () {
      expect(ApiConfig.serverOrigin, equals('https://layatanahi.store'));
    });
  });

  group('ApiService Request & Response Tests', () {
    test('GET request successfully parses JSON payload', () async {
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
      ApiService.instance.setClientForTesting(
        MockClient((request) async => throw const SocketException('private socket detail')),
      );

      final response = await ApiService.instance.get('/products');

      expect(response.isSuccess, isFalse);
      expect(response.message, contains('Failed to connect'));
      expect(response.message, isNot(contains('private socket detail')));
    });

    test('HealthCheck checks connectivity and returns latency', () async {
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

    test('postMultipart infers image Content-Type instead of application/octet-stream', () async {
      late String bodyPreview;
      final mockClient = MockClient((request) async {
        expect(request.method, equals('POST'));
        expect(request.url.path, equals('/api/v1/customer/profile/avatar'));
        expect(
          request.headers['content-type'] ?? request.headers['Content-Type'],
          startsWith('multipart/form-data; boundary='),
        );
        bodyPreview = utf8.decode(request.bodyBytes, allowMalformed: true);
        return http.Response('{"success": true}', 200);
      });

      ApiService.instance.setClientForTesting(mockClient);

      final pngHeaderBytes = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 1, 2, 3];
      final res = await ApiService.instance.postMultipart(
        '/v1/customer/profile/avatar',
        fileField: 'avatar',
        fileBytes: Uint8List.fromList(pngHeaderBytes),
        filename: 'avatar.png',
      );
      expect(res.isSuccess, isTrue);
      expect(bodyPreview, contains('content-type: image/png'));
      expect(bodyPreview, isNot(contains('application/octet-stream')));
    });

    test('postMultipart returns friendly message on 413 and ClientException', () async {
      ApiService.instance.setClientForTesting(
        MockClient((_) async => http.Response('Payload Too Large', 413)),
      );
      final res413 = await ApiService.instance.postMultipart(
        '/v1/customer/profile/avatar',
        fileField: 'avatar',
        fileBytes: Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0]),
        filename: 'avatar.jpg',
      );
      expect(res413.isSuccess, isFalse);
      expect(res413.statusCode, 413);
      expect(res413.message, contains('too large'));

      ApiService.instance.setClientForTesting(
        MockClient((_) async => throw http.ClientException('connection aborted')),
      );
      final resClientErr = await ApiService.instance.postMultipart(
        '/v1/customer/profile/avatar',
        fileField: 'avatar',
        fileBytes: Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0]),
        filename: 'avatar.jpg',
      );
      expect(resClientErr.isSuccess, isFalse);
      expect(resClientErr.statusCode, 0);
      expect(resClientErr.message, contains('Failed to upload file'));
    });
  });
}
