import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:layatanahi_auth_kit/layatanahi_auth_kit.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/auth_dialog.dart';
import 'package:layatanahi_mobile/layouts/security_settings_page.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/app_database.dart';
import 'package:layatanahi_mobile/services/device_info_service.dart';
import 'package:layatanahi_mobile/services/passkey_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _TestPasskeyAuthenticator implements PasskeyAuthenticatorDelegate {
  _TestPasskeyAuthenticator({
    this.onCreate,
    this.onAuthenticate,
  });

  final Future<SharedPasskeyCredentialResponse> Function(
    Map<String, dynamic> options,
    String name,
  )? onCreate;

  final Future<SharedPasskeyCredentialResponse> Function(
    Map<String, dynamic> options,
  )? onAuthenticate;

  @override
  Future<SharedPasskeyCredentialResponse> createPasskey({
    required Map<String, dynamic> options,
    required String name,
  }) async {
    if (onCreate != null) {
      return onCreate!(options, name);
    }
    final challenge = options['challenge']?.toString() ?? 'challenge';
    final rpId = (options['rp'] is Map
            ? (options['rp'] as Map)['id']?.toString()
            : null) ??
        'layatanahi.store';
    const credId = 'verified_cred_reg_123';
    return SharedPasskeyCredentialResponse.success(
      credentialId: credId,
      credential: SharedPasskeyService.buildRegistrationPayload(
        credentialId: credId,
        challenge: challenge,
        rpId: rpId,
      ),
    );
  }

  @override
  Future<SharedPasskeyCredentialResponse> authenticatePasskey({
    required Map<String, dynamic> options,
  }) async {
    if (onAuthenticate != null) {
      return onAuthenticate!(options);
    }
    final challenge = options['challenge']?.toString() ?? 'challenge';
    final rpId = options['rpId']?.toString() ?? 'layatanahi.store';
    const credId = 'verified_cred_login_123';
    return SharedPasskeyCredentialResponse.success(
      credentialId: credId,
      credential: SharedPasskeyService.buildAssertionPayload(
        credentialId: credId,
        challenge: challenge,
        rpId: rpId,
      ),
    );
  }

  @override
  Future<void> deleteLocalPasskey(String credentialId) async {}
}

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
    AppDatabase.instance.setSession(userId: 'test_passkey_user', languageCode: 'en');
  });

  tearDownAll(() async {
    await AppDatabase.instance.close();
  });

  tearDown(() {
    PasskeyService.instance.setMockAuthenticator(null);
    ApiService.instance.setClientForTesting(http.Client());
  });

  group('Passkey Model Tests', () {
    test('PasskeyItem parses correctly from Map', () {
      final map = {
        'id': 10,
        'name': 'Pixel 9 Pro Fingerprint',
        'credential_id': 'cred_abc_123',
        'last_used_at': '2026-11-12 11:30:00',
        'created_at': '2026-11-12 10:00:00',
      };

      final item = PasskeyItem.fromMap(map);
      expect(item.id, equals(10));
      expect(item.name, equals('Pixel 9 Pro Fingerprint'));
      expect(item.credentialId, equals('cred_abc_123'));
      expect(item.lastUsedAt, equals('2026-11-12 11:30:00'));
      expect(item.createdAt, equals('2026-11-12 10:00:00'));
    });

    test('PasskeyLoginResult success and failure helpers work', () {
      final success = PasskeyLoginResult.success(
        token: 'token_123',
        user: {'email': 'test@example.com', 'first_name': 'Test'},
      );
      expect(success.isSuccess, isTrue);
      expect(success.token, equals('token_123'));
      expect(success.user?['email'], equals('test@example.com'));

      final failure = PasskeyLoginResult.failure('Challenge expired.');
      expect(failure.isSuccess, isFalse);
      expect(failure.message, equals('Challenge expired.'));

      final cancelled = PasskeyLoginResult.cancelled();
      expect(cancelled.isSuccess, isFalse);
      expect(cancelled.isCancelled, isTrue);
    });
  });

  group('PasskeyService API Unit Tests', () {
    test('getLoginOptions fetches challenge and options', () async {
      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/v1/auth/passkeys/login-options')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'challenge': 'test_challenge_abc',
                'rpId': 'localhost',
                'timeout': 60000,
                'userVerification': 'required',
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('Not Found', 404);
      });

      ApiService.instance.setClientForTesting(mockClient);

      final options = await PasskeyService.instance.getLoginOptions();
      expect(options, isNotNull);
      expect(options!['challenge'], equals('test_challenge_abc'));
      expect(options['rpId'], equals('localhost'));
    });

    test('loginWithPasskey requires native biometric/passkey verification and exchanges assertion for Bearer token', () async {
      PasskeyService.instance.setMockAuthenticator(_TestPasskeyAuthenticator());
      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/v1/auth/passkeys/login-options')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'challenge': 'test_login_challenge',
                'rpId': 'localhost',
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }

        if (request.url.path.endsWith('/v1/auth/passkeys/login')) {
          final payload = jsonDecode(request.body) as Map<String, dynamic>;
          expect(payload['credential_id'], equals('verified_cred_login_123'));
          expect(payload['credential'], isNotNull);

          return http.Response(
            jsonEncode({
              'success': true,
              'message': 'Passkey login successful.',
              'data': {
                'token': '3|n7MsEguvYpUWI54BV1dWDknJCnBIItqhnzWquMjv8828612a',
                'user': {
                  'id': 1,
                  'first_name': 'Saif',
                  'last_name': 'Munqad',
                  'email': 'saif@layatanahi.com',
                },
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }

        return http.Response('Not Found', 404);
      });

      ApiService.instance.setClientForTesting(mockClient);

      final result = await PasskeyService.instance.loginWithPasskey(
        deviceName: 'Test Phone',
      );

      expect(result.isSuccess, isTrue);
      expect(result.token, equals('3|n7MsEguvYpUWI54BV1dWDknJCnBIItqhnzWquMjv8828612a'));
      expect(AppController.instance.isGuest, isFalse);
      expect(AppController.instance.userProfile.email, equals('saif@layatanahi.com'));
    });

    test('loginWithPasskey aborts without sending credentials when biometric prompt is cancelled', () async {
      var postedLogin = false;
      PasskeyService.instance.setMockAuthenticator(
        _TestPasskeyAuthenticator(
          onAuthenticate: (_) async =>
              SharedPasskeyCredentialResponse.cancelled('Biometric verification cancelled.'),
        ),
      );

      ApiService.instance.setClientForTesting(
        MockClient((request) async {
          if (request.url.path.endsWith('/v1/auth/passkeys/login-options')) {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {'challenge': 'chal_123', 'rpId': 'layatanahi.store'},
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          if (request.url.path.endsWith('/v1/auth/passkeys/login')) {
            postedLogin = true;
          }
          return http.Response('Should not be called', 500);
        }),
      );

      final result = await PasskeyService.instance.loginWithPasskey(
        deviceName: 'Test Phone',
      );

      expect(result.isSuccess, isFalse);
      expect(result.isCancelled, isTrue);
      expect(postedLogin, isFalse);
    });

    test('loginWithPasskey fails without sending dummy credentials when no local passkey or hardware is available', () async {
      var postedLogin = false;
      PasskeyService.instance.setMockAuthenticator(
        _TestPasskeyAuthenticator(
          onAuthenticate: (_) async => SharedPasskeyCredentialResponse.failure(
            'No passkey is registered on this device yet.',
            code: 'no_local_passkey',
          ),
        ),
      );

      ApiService.instance.setClientForTesting(
        MockClient((request) async {
          if (request.url.path.endsWith('/v1/auth/passkeys/login-options')) {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {'challenge': 'chal_123', 'rpId': 'layatanahi.store'},
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          if (request.url.path.endsWith('/v1/auth/passkeys/login')) {
            postedLogin = true;
          }
          return http.Response('Should not be called', 500);
        }),
      );

      final result = await PasskeyService.instance.loginWithPasskey(
        deviceName: 'Test Phone',
      );

      expect(result.isSuccess, isFalse);
      expect(result.isCancelled, isFalse);
      expect(result.message, contains('No passkey'));
      expect(postedLogin, isFalse);
    });

    test('getRegisterOptions fetches registration parameters', () async {
      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/v1/customer/passkeys/register-options')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'challenge': 'reg_challenge_xyz',
                'rp': {'name': 'Layatanahi', 'id': 'localhost'},
                'user': {'id': '1', 'name': 'saif@layatanahi.com'},
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('Not Found', 404);
      });

      ApiService.instance.setClientForTesting(mockClient);

      final options = await PasskeyService.instance.getRegisterOptions();
      expect(options, isNotNull);
      expect(options!['challenge'], equals('reg_challenge_xyz'));
      expect(options['rp']['name'], equals('Layatanahi'));
    });

    test('registerPasskey submits verified credential to backend', () async {
      PasskeyService.instance.setMockAuthenticator(_TestPasskeyAuthenticator());
      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/v1/customer/passkeys/register-options')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'challenge': 'reg_challenge_123',
                'rp': {'id': 'localhost'},
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }

        if (request.url.path.endsWith('/v1/customer/passkeys') && request.method == 'POST') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['name'], equals('My Pixel 9'));
          expect(body['credential_id'], equals('verified_cred_reg_123'));
          expect(body['credential'], isNotNull);

          return http.Response(
            jsonEncode({
              'success': true,
              'message': 'Passkey registered successfully.',
              'data': {
                'id': 42,
                'name': 'My Pixel 9',
              },
            }),
            201,
            headers: {'content-type': 'application/json'},
          );
        }

        return http.Response('Not Found', 404);
      });

      ApiService.instance.setClientForTesting(mockClient);

      final res = await PasskeyService.instance.registerPasskey(
        name: 'My Pixel 9',
      );

      expect(res.isSuccess, isTrue);
      expect(res.statusCode, equals(201));
      expect(res.message, contains('registered'));
    });

    test('registerPasskey aborts without posting when biometric verification is cancelled', () async {
      var postedRegister = false;
      PasskeyService.instance.setMockAuthenticator(
        _TestPasskeyAuthenticator(
          onCreate: (_, _) async =>
              SharedPasskeyCredentialResponse.cancelled('Cancelled'),
        ),
      );

      ApiService.instance.setClientForTesting(
        MockClient((request) async {
          if (request.url.path.endsWith('/v1/customer/passkeys/register-options')) {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {
                  'challenge': 'reg_challenge_123',
                  'rp': {'id': 'layatanahi.store'},
                },
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          if (request.url.path.endsWith('/v1/customer/passkeys') && request.method == 'POST') {
            postedRegister = true;
          }
          return http.Response('Should not post', 500);
        }),
      );

      final res = await PasskeyService.instance.registerPasskey(name: 'My Device');
      expect(res.isSuccess, isFalse);
      expect(PasskeyService.isCancelledResponse(res), isTrue);
      expect(postedRegister, isFalse);
    });

    test('listPasskeys returns list of PasskeyItem', () async {
      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/v1/customer/passkeys') && request.method == 'GET') {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': [
                {
                  'id': 1,
                  'name': 'Biometric Key 1',
                  'credential_id': 'cred_1',
                  'created_at': '2026-11-12',
                },
                {
                  'id': 2,
                  'name': 'Biometric Key 2',
                  'credential_id': 'cred_2',
                  'created_at': '2026-11-12',
                },
              ],
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('Not Found', 404);
      });

      ApiService.instance.setClientForTesting(mockClient);

      final list = await PasskeyService.instance.listPasskeys();
      expect(list.length, equals(2));
      expect(list[0].name, equals('Biometric Key 1'));
      expect(list[1].name, equals('Biometric Key 2'));
    });

    test('deletePasskey sends DELETE request with ID', () async {
      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/v1/customer/passkeys/42') && request.method == 'DELETE') {
          return http.Response(
            jsonEncode({
              'success': true,
              'message': 'Passkey revoked.',
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('Not Found', 404);
      });

      ApiService.instance.setClientForTesting(mockClient);

      final res = await PasskeyService.instance.deletePasskey(42);
      expect(res.isSuccess, isTrue);
      expect(res.message, equals('Passkey revoked.'));
    });
  });

  group('Passkey UI Integration Tests', () {
    testWidgets('SecuritySettingsPage renders Passkeys section and list', (tester) async {
      final mockClient = MockClient((request) async {
        final path = request.url.path;
        if (path.endsWith('/two-factor/status')) {
          return http.Response(
            jsonEncode({'success': true, 'data': {'enabled': false, 'methods': []}}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (path.endsWith('/auth/devices')) {
          return http.Response(
            jsonEncode({'success': true, 'data': []}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (path.endsWith('/customer/connected-accounts')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'is_google_connected': false,
                'is_facebook_connected': false,
                'connected_accounts': {},
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (path.endsWith('/customer/passkeys') && request.method == 'GET') {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': [
                {
                  'id': 1,
                  'name': 'Pixel 9 Biometric Key',
                  'credential_id': 'cred_1',
                  'created_at': '2026-11-12 10:00:00',
                },
              ],
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('Not Found', 404);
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
        await Future.delayed(const Duration(milliseconds: 200));
      });
      await tester.pump();

      expect(find.text('Passkeys & Biometrics'), findsOneWidget);
      expect(find.text('Add a Passkey'), findsOneWidget);
      expect(find.text('Pixel 9 Biometric Key'), findsOneWidget);
    });

    testWidgets('AuthDialog Sign In with Passkey directly invokes native verification without fake dialog', (tester) async {
      AppController.instance.debugSetLoggedIn(false);
      DeviceInfoService.instance.setMockModelName('Pixel 8 Pro');
      addTearDown(() {
        DeviceInfoService.instance.setMockModelName(null);
      });
      var authenticatorCalled = false;
      var loginPosted = false;

      PasskeyService.instance.setMockAuthenticator(
        _TestPasskeyAuthenticator(
          onAuthenticate: (_) async {
            authenticatorCalled = true;
            return SharedPasskeyCredentialResponse.cancelled('User cancelled');
          },
        ),
      );

      ApiService.instance.setClientForTesting(
        MockClient((request) async {
          if (request.url.path.endsWith('/v1/auth/passkeys/login-options')) {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {'challenge': 'ui_chal', 'rpId': 'layatanahi.store'},
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          if (request.url.path.endsWith('/v1/auth/passkeys/login')) {
            loginPosted = true;
          }
          return http.Response('{}', 200);
        }),
      );

      await tester.pumpWidget(_buildTestApp(const AuthDialog(initialIsRegister: false)));
      await tester.pumpAndSettle();

      final btn = find.text('Sign In with Passkey');
      expect(btn, findsOneWidget);

      await tester.ensureVisible(btn);
      await tester.pumpAndSettle();
      await tester.tap(btn);
      await tester.pumpAndSettle();

      expect(authenticatorCalled, isTrue);
      expect(loginPosted, isFalse);
      expect(find.text('Verify & Continue'), findsNothing);
      expect(AppController.instance.isLoggedIn, isFalse);
    });
  });
}
