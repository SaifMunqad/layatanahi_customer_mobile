import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:layatanahi_auth_kit/layatanahi_auth_kit.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/security_settings_page.dart';
import 'package:layatanahi_mobile/layouts/two_factor_challenge_dialog.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/cache/app_preferences_store.dart';
import 'package:layatanahi_mobile/services/two_factor_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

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
    AppPreferencesStore.instance.resetForTesting();
  });

  tearDown(() {
    ApiService.instance.setClientForTesting(http.Client());
  });

  group('TwoFactorService Model Tests', () {
    test('TwoFactorStatus parses correctly from Map', () {
      final map = {
        'enabled': true,
        'available_methods': ['app', 'email'],
        'confirmed_at': '2026-11-12T00:00:00Z',
        'has_recovery_codes': true,
      };

      final status = TwoFactorStatus.fromMap(map);
      expect(status.enabled, isTrue);
      expect(status.availableMethods, equals(['app', 'email']));
      expect(status.hasApp, isTrue);
      expect(status.hasEmail, isTrue);
      expect(status.confirmedAt, equals('2026-11-12T00:00:00Z'));
      expect(status.hasRecoveryCodes, isTrue);
    });

    test('TwoFactorAppSetup parses correctly from Map', () {
      final map = {
        'secret': 'JBSWY3DPEHPK3PXP',
        'qr_code_url': 'otpauth://totp/Layatanahi?secret=JBSWY3DPEHPK3PXP',
        'manual_entry_key': 'JBSW Y3DP EHPK 3PXP',
      };

      final setup = TwoFactorAppSetup.fromMap(map);
      expect(setup.secret, equals('JBSWY3DPEHPK3PXP'));
      expect(setup.qrCodeUrl, contains('otpauth://totp/Layatanahi'));
      expect(setup.manualEntryKey, equals('JBSW Y3DP EHPK 3PXP'));
    });

    test('DeviceSession parses correctly from Map for mobile and web', () {
      final mobileMap = {
        'id': 7,
        'type': 'mobile',
        'device_name': 'Pixel 9 Pro',
        'ip_address': '192.168.1.100',
        'location': 'Kabul, Afghanistan',
        'last_used_at': '2026-11-11T20:00:00Z',
        'created_at': '2026-11-10T10:00:00Z',
        'is_current': true,
      };

      final mobile = DeviceSession.fromMap(mobileMap);
      expect(mobile.id, equals('7'));
      expect(mobile.type, equals('mobile'));
      expect(mobile.isMobile, isTrue);
      expect(mobile.isWeb, isFalse);
      expect(mobile.platformBadge, equals('MOBILE'));
      expect(mobile.deviceName, equals('Pixel 9 Pro'));
      expect(mobile.ipAddress, equals('192.168.1.100'));
      expect(mobile.location, equals('Kabul, Afghanistan'));
      expect(mobile.isCurrent, isTrue);

      final webMap = {
        'id': 'web_Fn282pSptF6tAMvIZqb7tg4l46UBZnUiMiTpNfqb',
        'type': 'web',
        'device_name': 'Chrome on Linux PC',
        'ip_address': '172.20.0.10',
        'location': 'Unknown Location',
        'agent': {
          'browser': 'Chrome',
          'os': 'Linux PC',
          'is_desktop': true,
        },
        'last_used_at': '2026-11-11T20:49:18.000000Z',
        'created_at': '2026-11-11T20:49:18.000000Z',
        'is_current': false,
      };

      final web = DeviceSession.fromMap(webMap);
      expect(web.id, equals('web_Fn282pSptF6tAMvIZqb7tg4l46UBZnUiMiTpNfqb'));
      expect(web.type, equals('web'));
      expect(web.isWeb, isTrue);
      expect(web.isMobile, isFalse);
      expect(web.platformBadge, equals('WEB'));
      expect(web.deviceName, equals('Chrome on Linux PC'));
      expect(web.browser, equals('Chrome'));
      expect(web.os, equals('Linux PC'));
      expect(web.isDesktop, isTrue);
      expect(web.ipAddress, equals('172.20.0.10'));
      expect(web.isCurrent, isFalse);
    });
  });

  group('TwoFactorService API Handling Tests', () {
    test('register submits account details to the backend', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, equals('POST'));
        expect(request.url.path, endsWith('/auth/register'));
        final body = jsonDecode(request.body) as Map;
        expect(body['first_name'], equals('Amina'));
        expect(body['last_name'], equals('Ahmadi'));
        expect(body['username'], equals('amina_ahmadi'));
        expect(body['email'], equals('amina@example.com'));
        expect(body['phone'], equals('+93700000000'));
        expect(body['password'], equals('strong-password'));
        expect(body['password_confirmation'], equals('strong-password'));

        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Account created.',
            'data': {
              'token': 'registration-token',
              'token_type': 'Bearer',
              'user': {'username': 'amina_ahmadi'},
              'customer': {'username': 'amina_ahmadi'},
            },
          }),
          201,
          headers: {'content-type': 'application/json'},
        );
      });

      ApiService.instance.setClientForTesting(mockClient);
      final response = await TwoFactorService.instance.register(
        firstName: ' Amina ',
        lastName: ' Ahmadi ',
        username: ' amina_ahmadi ',
        email: ' amina@example.com ',
        phone: ' +93700000000 ',
        password: 'strong-password',
      );

      expect(response.isSuccess, isTrue);
      expect(response.statusCode, equals(201));
    });

    test('getStatus returns TwoFactorStatus from API', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, endsWith('/two-factor/status'));
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'enabled': true,
              'available_methods': ['app'],
              'confirmed_at': '2026-11-11T20:00:00Z',
              'has_recovery_codes': true,
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      ApiService.instance.setClientForTesting(mockClient);
      final status = await TwoFactorService.instance.getStatus();

      expect(status.enabled, isTrue);
      expect(status.hasApp, isTrue);
      expect(status.hasEmail, isFalse);
    });

    test('enableApp initiates TOTP setup and returns secret & QR code', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, endsWith('/two-factor/app/enable'));
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'secret': 'TESTSECRETKEY123',
              'qr_code_url': 'otpauth://totp/Layatanahi:admin?secret=TESTSECRETKEY123',
              'manual_entry_key': 'TEST SECR ETKE Y123',
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      ApiService.instance.setClientForTesting(mockClient);
      final setup = await TwoFactorService.instance.enableApp();

      expect(setup, isNotNull);
      expect(setup!.secret, equals('TESTSECRETKEY123'));
      expect(setup.manualEntryKey, equals('TEST SECR ETKE Y123'));
    });

    test('confirmApp validates 6-digit code and receives recovery codes', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, endsWith('/two-factor/app/confirm'));
        final body = jsonDecode(request.body) as Map;
        expect(body['code'], equals('123456'));

        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Two-factor authentication enabled successfully.',
            'data': {
              'recovery_codes': ['code1-1111', 'code2-2222', 'code3-3333'],
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      ApiService.instance.setClientForTesting(mockClient);
      final res = await TwoFactorService.instance.confirmApp('123456');

      expect(res.isSuccess, isTrue);
      expect(res.data['data']['recovery_codes'], hasLength(3));
    });

    test('login with 2FA requirement returns LoginResult.twoFactorRequired', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, endsWith('/auth/login'));
        return http.Response(
          jsonEncode({
            'success': true,
            'two_factor_required': true,
            'challenge_token': 'challenge-token-xyz',
            'available_methods': ['app', 'email'],
            'message': 'Two-factor authentication code is required.',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      ApiService.instance.setClientForTesting(mockClient);
      final result = await TwoFactorService.instance.login(
        email: 'user@layatanahi.com',
        password: 'password123',
      );

      expect(result.isSuccess, isTrue);
      expect(result.twoFactorRequired, isTrue);
      expect(result.challengeToken, equals('challenge-token-xyz'));
      expect(result.availableMethods, equals(['app', 'email']));
    });

    test('verifyChallenge verifies OTP and returns bearer token', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, endsWith('/auth/two-factor-challenge'));
        final body = jsonDecode(request.body) as Map;
        expect(body['challenge_token'], equals('challenge-token-xyz'));
        expect(body['code'], equals('654321'));
        expect(body['type'], equals('app'));

        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Authentication successful.',
            'data': {
              'token': 'bearer-auth-token-12345',
              'token_type': 'Bearer',
              'user': {
                'id': 1,
                'first_name': 'Admin',
                'last_name': 'User',
                'email': 'admin@layatanahi.com',
              },
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      ApiService.instance.setClientForTesting(mockClient);
      final result = await TwoFactorService.instance.verifyChallenge(
        challengeToken: 'challenge-token-xyz',
        code: '654321',
        type: 'app',
      );

      expect(result.isSuccess, isTrue);
      expect(result.twoFactorRequired, isFalse);
      expect(result.token, equals('bearer-auth-token-12345'));
      expect(result.user?['email'], equals('admin@layatanahi.com'));
    });

    test('getDevices returns list of active cross-platform device sessions', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, endsWith('/auth/devices'));
        return http.Response(
          jsonEncode({
            'success': true,
            'data': [
              {
                'id': 1,
                'type': 'mobile',
                'device_name': 'Android Mobile',
                'location': 'Kabul',
                'last_used_at': '2026-11-12T00:00:00Z',
                'is_current': true,
              },
              {
                'id': 'web_abc123',
                'type': 'web',
                'device_name': 'Chrome Desktop',
                'ip_address': '172.20.0.10',
                'location': 'Herat',
                'last_used_at': '2026-11-11T12:00:00Z',
                'is_current': false,
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      ApiService.instance.setClientForTesting(mockClient);
      final devices = await TwoFactorService.instance.getDevices();

      expect(devices, hasLength(2));
      expect(devices[0].isCurrent, isTrue);
      expect(devices[0].isMobile, isTrue);
      expect(devices[0].platformBadge, equals('MOBILE'));
      expect(devices[1].isCurrent, isFalse);
      expect(devices[1].isWeb, isTrue);
      expect(devices[1].platformBadge, equals('WEB'));
      expect(devices[1].id, equals('web_abc123'));
    });

    test('revokeDevice revokes web and mobile sessions via string/int IDs', () async {
      String? deletedId;
      final mockClient = MockClient((request) async {
        if (request.method == 'DELETE' && request.url.path.contains('/auth/devices/')) {
          deletedId = request.url.pathSegments.last;
          return http.Response(
            jsonEncode({'success': true, 'message': 'Session revoked successfully.'}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('{}', 404);
      });

      ApiService.instance.setClientForTesting(mockClient);

      final resWeb = await TwoFactorService.instance.revokeDevice('web_Fn282pSptF6tAMvIZqb7tg4l46UBZnUiMiTpNfqb');
      expect(resWeb.isSuccess, isTrue);
      expect(deletedId, equals('web_Fn282pSptF6tAMvIZqb7tg4l46UBZnUiMiTpNfqb'));

      final resMobile = await TwoFactorService.instance.revokeDevice(5);
      expect(resMobile.isSuccess, isTrue);
      expect(deletedId, equals('5'));
    });
  });

  group('TwoFactorChallengeDialog Widget Tests', () {
    testWidgets('renders challenge dialog and supports switching methods', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          const TwoFactorChallengeDialog(
            challengeToken: 'test-challenge-token',
            availableMethods: ['app', 'email'],
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Title & instruction check
      expect(find.text('Two-Factor Authentication'), findsOneWidget);
      expect(find.text('App Code'), findsOneWidget);
      expect(find.text('Email OTP'), findsOneWidget);

      // Switch to Email OTP
      await tester.tap(find.text('Email OTP'));
      await tester.pumpAndSettle();

      expect(
        find.text('A 6-digit verification code was sent to your registered email address.'),
        findsOneWidget,
      );

      // Switch to Recovery Code
      await tester.tap(find.text('Lost access to device? Use a recovery code'));
      await tester.pumpAndSettle();

      expect(
        find.text('Enter one of your 10-character emergency backup recovery codes.'),
        findsOneWidget,
      );
    });
  });

  group('SecuritySettingsPage Widget Tests', () {
    testWidgets('renders Security page with 2FA status, tiles, and device sessions', (tester) async {
      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/two-factor/status')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'enabled': true,
                'available_methods': ['app', 'email'],
                'confirmed_at': '2026-11-12T00:00:00Z',
                'has_recovery_codes': true,
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path.endsWith('/auth/devices')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': [
                {
                  'id': 3,
                  'type': 'mobile',
                  'device_name': 'Pixel 9 Pro (This Device)',
                  'location': 'Kabul, Afghanistan',
                  'last_used_at': '2026-11-12T00:00:00Z',
                  'is_current': true,
                },
                {
                  'id': 'web_chrome_pc',
                  'type': 'web',
                  'device_name': 'Chrome on Linux PC',
                  'ip_address': '172.20.0.10',
                  'location': 'Herat',
                  'last_used_at': '2026-11-11T18:00:00Z',
                  'is_current': false,
                },
              ],
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path.endsWith('/customer/connected-accounts')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'is_google_connected': false,
                'is_facebook_connected': false,
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('{}', 404);
      });

      ApiService.instance.setClientForTesting(mockClient);

      tester.view.physicalSize = const Size(800, 1800);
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

      // Verify header and badge
      expect(find.text('Security'), findsWidgets);
      expect(find.text('ACTIVE'), findsOneWidget);
      expect(find.text('Two-factor authentication is enabled'), findsOneWidget);

      // Verify Authenticator App and Email tiles
      expect(find.text('Authenticator App (TOTP)'), findsOneWidget);
      expect(find.text('Email Verification Codes'), findsOneWidget);
      expect(find.text('Active'), findsNWidgets(2));

      // Verify Recovery Codes and Turn Off button
      expect(find.text('Recovery Codes'), findsOneWidget);
      expect(find.text('Disable Two-Factor Authentication'), findsOneWidget);

      // Verify Cross-Platform Devices & Badges
      expect(find.text('Pixel 9 Pro (This Device)'), findsOneWidget);
      expect(find.text('THIS DEVICE'), findsOneWidget);
      expect(find.text('MOBILE'), findsOneWidget);
      expect(find.text('Chrome on Linux PC'), findsOneWidget);
      expect(find.text('WEB'), findsOneWidget);
      expect(find.text('Log Out All Other Devices'), findsOneWidget);
    });

    testWidgets(
      'keeps web & mobile sessions visible when connected accounts fails and falls back to TwoFactorStatus.devices',
      (tester) async {
        final mockClient = MockClient((request) async {
          if (request.url.path.endsWith('/two-factor/status')) {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {
                  'enabled': false,
                  'available_methods': <String>[],
                  'devices': {
                    'mobile_sessions': [
                      {
                        'id': 11,
                        'device_name': 'Galaxy S25',
                        'is_current': true,
                      },
                    ],
                    'web_sessions': [
                      {
                        'id': 'web_99',
                        'browser': 'Safari',
                        'os': 'macOS',
                      },
                    ],
                  },
                },
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          if (request.url.path.endsWith('/auth/devices')) {
            return http.Response(
              jsonEncode({'success': false, 'message': 'Temporary devices error'}),
              500,
              headers: {'content-type': 'application/json'},
            );
          }
          if (request.url.path.endsWith('/customer/connected-accounts') ||
              request.url.path.endsWith('/customer/passkeys/list') ||
              request.url.path.endsWith('/customer/passkeys')) {
            return http.Response(
              jsonEncode({'success': false, 'message': 'Section error'}),
              500,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response('{}', 404);
        });

        ApiService.instance.setClientForTesting(mockClient);

        tester.view.physicalSize = const Size(800, 1800);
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

        expect(find.text('Galaxy S25'), findsOneWidget);
        expect(find.text('MOBILE'), findsOneWidget);
        expect(find.text('Safari on macOS'), findsOneWidget);
        expect(find.text('WEB'), findsOneWidget);
        expect(find.text('Log Out All Other Devices'), findsOneWidget);
      },
    );

    testWidgets(
      'shows Retry button when /auth/devices fails and status has no fallback devices',
      (tester) async {
        var devicesAttempts = 0;
        final mockClient = MockClient((request) async {
          if (request.url.path.endsWith('/two-factor/status')) {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {'enabled': false, 'available_methods': <String>[]},
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          if (request.url.path.endsWith('/auth/devices')) {
            devicesAttempts++;
            if (devicesAttempts == 1) {
              return http.Response(
                jsonEncode({'success': false, 'message': 'Failed loading active sessions'}),
                500,
                headers: {'content-type': 'application/json'},
              );
            }
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {
                  'web_sessions': [
                    {'id': 'web_retry', 'device_name': 'Chrome Desktop'},
                  ],
                },
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response(
            jsonEncode({'success': true, 'data': {}}),
            200,
            headers: {'content-type': 'application/json'},
          );
        });

        ApiService.instance.setClientForTesting(mockClient);

        tester.view.physicalSize = const Size(800, 1800);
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

        expect(find.text('Retry'), findsOneWidget);
        await tester.tap(find.text('Retry'));
        await tester.runAsync(() async {
          await Future.delayed(const Duration(milliseconds: 100));
        });
        await tester.pump();

        expect(find.text('Chrome Desktop'), findsOneWidget);
        expect(find.text('WEB'), findsOneWidget);
      },
    );

    testWidgets(
      'uses compact SharedSecurityActionPill for Setup, Enable, Add, Connect and hides top-end refresh on phone portrait',
      (tester) async {
        final mockClient = MockClient((request) async {
          if (request.url.path.endsWith('/two-factor/status')) {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {'enabled': false, 'available_methods': <String>[]},
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          if (request.url.path.endsWith('/customer/connected-accounts')) {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {
                  'is_google_connected': false,
                  'is_facebook_connected': false,
                },
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response(
            jsonEncode({'success': true, 'data': []}),
            200,
            headers: {'content-type': 'application/json'},
          );
        });

        ApiService.instance.setClientForTesting(mockClient);

        tester.view.physicalSize = const Size(390, 844);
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

        expect(find.byTooltip('Refresh'), findsNothing);
        expect(find.byType(SharedSecurityActionPill), findsAtLeastNWidgets(3));
        expect(find.text('Setup'), findsOneWidget);
        expect(find.text('Enable'), findsOneWidget);
        expect(find.text('Add'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('connect_google_button')),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pump();

        expect(find.text('Connect'), findsNWidgets(2));
        expect(find.byType(ElevatedButton), findsNothing);
      },
    );
  });

  group('Live Laravel Backend 2FA Integration Test', () {
    test('Can query real backend 2FA status with test token', () async {
      ApiService.instance.setClientForTesting(http.Client());

      final status = await TwoFactorService.instance.getStatus();
      // Server returned a valid status (enabled is boolean)
      expect(status.enabled, isA<bool>());
    });
  });
}
