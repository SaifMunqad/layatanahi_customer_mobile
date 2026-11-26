import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/security_settings_page.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/app_database.dart';
import 'package:layatanahi_mobile/services/connected_account_service.dart';
import 'package:layatanahi_mobile/services/social_auth_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Widget _buildTestApp(Widget child, [Locale locale = const Locale('en')]) {
  return MaterialApp(
    navigatorKey: AppToast.navigatorKey,
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      ...AppLocalizations.localizationsDelegates,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: AppToastHost(child: child),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await AppDatabase.instance.init(dbName: inMemoryDatabasePath);
    AppDatabase.instance.setSession(userId: 'test_user_connected', languageCode: 'en');
  });

  tearDownAll(() async {
    await AppDatabase.instance.close();
  });

  tearDown(() {
    ApiService.instance.setClientForTesting(http.Client());
  });

  group('ConnectedAccountsStatus Model Tests', () {
    test('Parses from connected-accounts response map', () {
      final json = {
        'is_google_connected': true,
        'is_facebook_connected': false,
        'connected_accounts': {
          'google': {'provider': 'google', 'connected': true},
          'facebook': {'provider': 'facebook', 'connected': false},
        },
      };

      final status = ConnectedAccountsStatus.fromMap(json);
      expect(status.isGoogleConnected, isTrue);
      expect(status.isFacebookConnected, isFalse);
      expect(status.rawAccounts, contains('google'));
    });

    test('Parses from profile user map', () {
      final json = {
        'id': 1,
        'first_name': 'John',
        'last_name': 'Doe',
        'is_google_connected': false,
        'is_facebook_connected': true,
        'connected_accounts': {
          'google': false,
          'facebook': true,
        },
      };

      final status = ConnectedAccountsStatus.fromMap(json);
      expect(status.isGoogleConnected, isFalse);
      expect(status.isFacebookConnected, isTrue);
    });
  });

  group('ConnectedAccountService API Tests', () {
    test('getConnectedAccounts fetches and parses from /v1/customer/connected-accounts', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, endsWith('/customer/connected-accounts'));
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'is_google_connected': true,
              'is_facebook_connected': false,
              'connected_accounts': {
                'google': {'provider': 'google', 'connected': true},
                'facebook': {'provider': 'facebook', 'connected': false},
              },
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      ApiService.instance.setClientForTesting(mockClient);
      final status = await ConnectedAccountService.instance.getConnectedAccounts();

      expect(status.isGoogleConnected, isTrue);
      expect(status.isFacebookConnected, isFalse);
      expect(ConnectedAccountService.instance.currentStatus.isGoogleConnected, isTrue);
    });

    test('connectGoogle posts id_token and updates status', () async {
      final mockClient = MockClient((request) async {
        if (request.method == 'POST' && request.url.path.endsWith('/customer/connected-accounts/google')) {
          final body = jsonDecode(request.body) as Map;
          expect(body['id_token'], equals('test_google_jwt_token'));
          return http.Response(
            jsonEncode({
              'success': true,
              'message': 'Google account connected successfully.',
              'data': {'is_google_connected': true, 'is_facebook_connected': false},
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.method == 'GET' && request.url.path.endsWith('/customer/connected-accounts')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {'is_google_connected': true, 'is_facebook_connected': false},
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('{}', 404);
      });

      ApiService.instance.setClientForTesting(mockClient);
      final res = await ConnectedAccountService.instance.connectGoogle(idToken: 'test_google_jwt_token');

      expect(res.isSuccess, isTrue);
      expect(ConnectedAccountService.instance.currentStatus.isGoogleConnected, isTrue);
    });

    test('connectGoogle handles 409 conflict gracefully', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'success': false,
            'message': 'This Google account is already connected to another user.',
          }),
          409,
          headers: {'content-type': 'application/json'},
        );
      });

      ApiService.instance.setClientForTesting(mockClient);
      final res = await ConnectedAccountService.instance.connectGoogle(idToken: 'conflict_token');

      expect(res.isSuccess, isFalse);
      expect(res.statusCode, equals(409));
      expect(res.message, contains('already connected to another user'));
    });

    test('connectFacebook posts token and updates status', () async {
      final mockClient = MockClient((request) async {
        if (request.method == 'POST' && request.url.path.endsWith('/customer/connected-accounts/facebook')) {
          final body = jsonDecode(request.body) as Map;
          expect(body['token'], equals('fb_access_token_123'));
          return http.Response(
            jsonEncode({
              'success': true,
              'message': 'Facebook account connected successfully.',
              'data': {'is_google_connected': false, 'is_facebook_connected': true},
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.method == 'GET' && request.url.path.endsWith('/customer/connected-accounts')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {'is_google_connected': false, 'is_facebook_connected': true},
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('{}', 404);
      });

      ApiService.instance.setClientForTesting(mockClient);
      final res = await ConnectedAccountService.instance.connectFacebook(token: 'fb_access_token_123');

      expect(res.isSuccess, isTrue);
      expect(ConnectedAccountService.instance.currentStatus.isFacebookConnected, isTrue);
    });

    test('disconnect sends DELETE and handles 422 password required', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, equals('DELETE'));
        expect(request.url.path, endsWith('/customer/connected-accounts/google'));
        return http.Response(
          jsonEncode({
            'success': false,
            'message': 'Please set a password before disconnecting your only login method.',
          }),
          422,
          headers: {'content-type': 'application/json'},
        );
      });

      ApiService.instance.setClientForTesting(mockClient);
      final res = await ConnectedAccountService.instance.disconnect('google');

      expect(res.isSuccess, isFalse);
      expect(res.statusCode, equals(422));
      expect(res.message, contains('Please set a password'));
    });
  });

  group('SecuritySettingsPage Connected Accounts Widget Tests', () {
    testWidgets('renders Connected Accounts section with Google and Facebook rows', (tester) async {
      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/two-factor/status')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'enabled': true,
                'available_methods': ['app'],
                'confirmed_at': '2026-11-12T00:00:00Z',
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path.endsWith('/auth/devices')) {
          return http.Response(
            jsonEncode({'success': true, 'data': []}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path.endsWith('/customer/connected-accounts')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'is_google_connected': true,
                'is_facebook_connected': false,
                'connected_accounts': {
                  'google': {'provider': 'google', 'connected': true},
                  'facebook': {'provider': 'facebook', 'connected': false},
                },
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('{}', 404);
      });

      ApiService.instance.setClientForTesting(mockClient);

      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(_buildTestApp(const SecuritySettingsPage()));
      await tester.runAsync(() async {
        await Future.delayed(const Duration(milliseconds: 100));
      });
      await tester.pump();

      // Check Section header
      expect(find.text('Connected Accounts'), findsOneWidget);

      // Check Google Row (Connected - Disconnect button removed for security)
      expect(find.text('Google'), findsOneWidget);
      expect(find.text('Connected'), findsOneWidget);
      expect(find.text('Linked securely to your account for fast 1-tap sign-in'), findsOneWidget);
      expect(find.text('Disconnect'), findsNothing);

      // Check Facebook Row (Not connected)
      expect(find.text('Facebook'), findsOneWidget);
      expect(find.text('Not connected'), findsOneWidget);
      expect(find.byKey(const ValueKey('connect_facebook_button')), findsOneWidget);
    });

    testWidgets('connect Facebook error stops loading spinner instead of hanging', (tester) async {
      SocialAuthService.instance.setMockFacebookProvider(
        () async => throw Exception('Facebook SDK not configured.'),
      );
      addTearDown(() => SocialAuthService.instance.setMockFacebookProvider(null));

      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/two-factor/status')) {
          return http.Response(
            jsonEncode({'success': true, 'data': {'enabled': false, 'available_methods': []}}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path.endsWith('/auth/devices')) {
          return http.Response(
            jsonEncode({'success': true, 'data': []}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path.endsWith('/customer/connected-accounts')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {'is_google_connected': false, 'is_facebook_connected': false},
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path.endsWith('/customer/passkeys')) {
          return http.Response(
            jsonEncode({'success': true, 'data': []}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('{}', 404);
      });

      ApiService.instance.setClientForTesting(mockClient);

      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(_buildTestApp(const SecuritySettingsPage()));
      await tester.runAsync(() async {
        await Future.delayed(const Duration(milliseconds: 100));
      });
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('connect_facebook_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Connect with Facebook'));
      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.textContaining('Facebook SDK not configured.'), findsOneWidget);
    });
  });
}
