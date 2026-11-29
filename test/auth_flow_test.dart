import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:layatanahi_mobile/components/account_auth_tile.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/auth_dialog.dart';
import 'package:layatanahi_mobile/layouts/auth_guard.dart';
import 'package:layatanahi_mobile/layouts/settings_layout.dart';
import 'package:layatanahi_mobile/services/ai_chat_service.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/services/cache/app_cache_store.dart';
import 'package:layatanahi_mobile/services/cache/app_preferences_store.dart';
import 'package:layatanahi_mobile/services/connected_account_service.dart';
import 'package:layatanahi_mobile/services/device_info_service.dart';
import 'package:layatanahi_mobile/services/secure_token_storage.dart';
import 'package:layatanahi_mobile/services/social_auth_service.dart';
import 'package:layatanahi_mobile/services/two_factor_service.dart';
import 'package:layatanahi_mobile/widgets/layatanahi_logo.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

Widget _app(Widget home) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: home,
    );

class _GuardHost extends StatefulWidget {
  const _GuardHost();

  @override
  State<_GuardHost> createState() => _GuardHostState();
}

class _GuardHostState extends State<_GuardHost> {
  String result = 'idle';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          children: [
            ElevatedButton(
              onPressed: () async {
                final ok = await requireSignIn(context);
                setState(() => result = ok ? 'allowed' : 'blocked');
              },
              child: const Text('Protected action'),
            ),
            Text(result),
          ],
        ),
      ),
    );
  }
}

void main() {
  late Directory cacheTempDir;

  setUp(() async {
    cacheTempDir = await Directory.systemTemp.createTemp('auth_flow_cache_');
    AppPreferencesStore.instance.resetForTesting();
    await AppCacheStore.instance.resetForTesting(directory: cacheTempDir);
    await AppController.instance.debugResetAccountRegistry();
    AppController.instance.debugSetLoggedIn(false);
  });

  tearDown(() async {
    AppController.instance.debugSetLoggedIn(false);
    ApiService.instance.setClientForTesting(http.Client());
    if (await cacheTempDir.exists()) {
      await cacheTempDir.delete(recursive: true);
    }
  });

  group('Sign in / sign out', () {
    testWidgets('Settings shows Sign In for guests and no guest-mode switch', (tester) async {
      await tester.pumpWidget(_app(const SettingsLayout()));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('sign_in_tile')), findsOneWidget);
      expect(find.byKey(const ValueKey('sign_out_tile')), findsNothing);
      expect(find.textContaining('Guest Mode'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('sign_in_tile')));
      await tester.pumpAndSettle();
      expect(find.byType(AuthDialog), findsOneWidget);
    });

    testWidgets('Signed-in users can sign out from Settings after confirming', (tester) async {
      AppController.instance.debugSetLoggedIn(true);

      await tester.pumpWidget(_app(const SettingsLayout()));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('sign_out_tile')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('sign_out_tile')));
      await tester.pumpAndSettle();
      expect(find.text('Sign out?'), findsOneWidget);

      // Cancelling keeps the user signed in.
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(AppController.instance.isLoggedIn, isTrue);

      await tester.tap(find.byKey(const ValueKey('sign_out_tile')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('confirm_sign_out_button')));
      await tester.pumpAndSettle();

      expect(AppController.instance.isLoggedIn, isFalse);
      expect(AppController.instance.isGuest, isTrue);
      expect(find.byKey(const ValueKey('sign_in_tile')), findsOneWidget);
    });

    testWidgets('AccountAuthTile toggles with auth state', (tester) async {
      await tester.pumpWidget(_app(const Scaffold(body: AccountAuthTile())));
      expect(find.byKey(const ValueKey('sign_in_tile')), findsOneWidget);

      AppController.instance.debugSetLoggedIn(true);
      await tester.pump();
      expect(find.byKey(const ValueKey('sign_out_tile')), findsOneWidget);
    });

    test('logout revokes server token, deletes cached session & user caches, and preserves token on updateUserProfile', () async {
      bool logoutEndpointCalled = false;
      String? revokedBearerHeader;

      ApiService.instance.setClientForTesting(
        MockClient((request) async {
          if (request.url.path.endsWith('/v1/auth/logout')) {
            logoutEndpointCalled = true;
            revokedBearerHeader = request.headers['Authorization'];
            return http.Response(
              jsonEncode({'success': true, 'message': 'Logged out.'}),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response('{}', 200, headers: {'content-type': 'application/json'});
        }),
      );

      // 1. Login with a valid token
      AppController.instance.login(
        email: 'amina@layatanahi.com',
        username: 'amina_ahmadi',
        authToken: 'sanctum_token_abc_999',
        firstName: 'Amina',
        lastName: 'Ahmadi',
        phone: '+93700112233',
      );
      expect(AppController.instance.isLoggedIn, isTrue);
      expect(AppController.instance.authToken, equals('sanctum_token_abc_999'));
      final cacheUserId = AppController.instance.cacheUserId;

      // 2. Verify updateUserProfile preserves authToken in memory and saved accounts
      AppController.instance.updateUserProfile(
        AppController.instance.userProfile.copyWith(firstName: 'Amina Updated'),
      );
      expect(AppController.instance.authToken, equals('sanctum_token_abc_999'));
      expect(AppController.instance.savedAccounts, isNotEmpty);

      // 3. Populate user-scoped state (cart, addresses, AI session, orders)
      AppController.instance.addProductToCart(
        const Product(
          id: '101',
          name: 'Test Phone',
          model: 'TP-1',
          sellerBusiness: 'Store',
          price: '10,000 AFN',
        ),
      );
      AppController.instance.replaceShipmentAddresses(const [
        ShipmentAddress(
          id: '1',
          recipientName: 'Amina',
          phoneNumber: '+93700112233',
          city: 'Kabul',
          district: 'Dist 1',
          streetAddress: 'St 1',
        ),
      ]);
      AiChatService.instance.setActiveSessionUuid('chat-session-uuid-123');
      await AppDataManager.instance.saveOrUpdateOrder({
        'id': '501',
        'order_number': 'ORD-501',
        'total_price': '10000',
      });

      final preLogoutCachedOrders = await AppCacheStore.instance.read(
        scope: CacheScope.user,
        key: AppCacheStore.keyOrders,
        locale: 'en',
        userId: cacheUserId,
      );
      expect(preLogoutCachedOrders, isNotNull);

      // 4. Perform full logout
      await AppController.instance.logout();

      // 5. Verify all session state & caches are wiped and server logout was called
      expect(AppController.instance.isLoggedIn, isFalse);
      expect(AppController.instance.authToken, isNull);
      expect(AppController.instance.userProfile.email, isEmpty);
      expect(AppController.instance.userProfile.username, isEmpty);
      expect(AppController.instance.cartItems, isEmpty);
      expect(AppController.instance.shipmentAddresses, isEmpty);
      expect(AppDataManager.instance.orders, isEmpty);
      expect(AiChatService.instance.activeSessionUuid, isNull);
      expect(ConnectedAccountService.instance.currentStatus.isGoogleConnected, isFalse);

      final storedToken = await SecureTokenStorage.instance.readToken();
      expect(storedToken, isNull);
      final cachedOrders = await AppCacheStore.instance.read(
        scope: CacheScope.user,
        key: AppCacheStore.keyOrders,
        locale: 'en',
        userId: cacheUserId,
      );
      expect(cachedOrders, isNull);

      expect(logoutEndpointCalled, isTrue);
      expect(revokedBearerHeader, equals('Bearer sanctum_token_abc_999'));
    });
  });

  group('requireSignIn guard', () {
    testWidgets('lets signed-in users straight through', (tester) async {
      AppController.instance.debugSetLoggedIn(true);

      await tester.pumpWidget(_app(const _GuardHost()));
      await tester.tap(find.text('Protected action'));
      await tester.pumpAndSettle();

      expect(find.byType(AuthDialog), findsNothing);
      expect(find.text('allowed'), findsOneWidget);
    });

    testWidgets('sends guests to the sign-in page and blocks when dismissed', (tester) async {
      await tester.pumpWidget(_app(const _GuardHost()));
      await tester.tap(find.text('Protected action'));
      await tester.pumpAndSettle();

      expect(find.byType(AuthDialog), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      expect(find.byType(AuthDialog), findsNothing);
      expect(find.text('blocked'), findsOneWidget);
    });
  });

  group('Create account & password manager', () {
    List<String> hintsOf(WidgetTester tester, Finder field) {
      final editable = tester.widget<EditableText>(
        find.descendant(of: field, matching: find.byType(EditableText)),
      );
      return editable.autofillHints?.toList() ?? const [];
    }

    testWidgets('sign-in fields expose username/password autofill hints', (tester) async {
      await tester.pumpWidget(_app(const AuthDialog(initialIsRegister: false)));
      await tester.pumpAndSettle();

      expect(find.byType(AutofillGroup), findsOneWidget);

      final fields = find.byType(TextFormField);
      expect(hintsOf(tester, fields.at(0)), contains(AutofillHints.username));
      expect(hintsOf(tester, fields.at(1)), contains(AutofillHints.password));
    });

    testWidgets('register uses newPassword hints and can suggest a strong password', (tester) async {
      tester.view.physicalSize = const Size(1080, 3200);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_app(const AuthDialog(initialIsRegister: true)));
      await tester.pumpAndSettle();

      final passwordFinder = find.ancestor(
        of: find.byWidgetPredicate(
          (w) => w is EditableText &&
              w.autofillHints?.contains(AutofillHints.newPassword) == true,
        ),
        matching: find.byType(TextFormField),
      );
      expect(passwordFinder, findsNWidgets(2));
      expect(hintsOf(tester, passwordFinder.at(0)), contains(AutofillHints.newPassword));
      expect(hintsOf(tester, passwordFinder.at(1)), contains(AutofillHints.newPassword));

      await tester.ensureVisible(find.byKey(const ValueKey('suggest_password_button')));
      await tester.tap(find.byKey(const ValueKey('suggest_password_button')));
      await tester.pumpAndSettle();

      final first = tester.widget<TextFormField>(passwordFinder.at(0)).controller!.text;
      final second = tester.widget<TextFormField>(passwordFinder.at(1)).controller!.text;
      expect(first.length, greaterThanOrEqualTo(16));
      expect(first, equals(second));
      expect(RegExp(r'[a-z]').hasMatch(first), isTrue);
      expect(RegExp(r'[A-Z]').hasMatch(first), isTrue);
      expect(RegExp(r'[0-9]').hasMatch(first), isTrue);
    });

    test('register and login send required device_name, store response.data.token in SecureTokenStorage, and send Bearer header without cookies', () async {
      DeviceInfoService.instance.setMockModelName('Samsung Galaxy S24');
      addTearDown(() => DeviceInfoService.instance.setMockModelName(null));

      Map<String, dynamic>? registerPayload;
      Map<String, dynamic>? loginPayload;
      Map<String, String>? protectedHeaders;

      ApiService.instance.setClientForTesting(
        MockClient((request) async {
          if (request.url.path.endsWith('/v1/auth/register')) {
            registerPayload = jsonDecode(request.body) as Map<String, dynamic>;
            return http.Response(
              jsonEncode({
                'data': {
                  'token': '11|sanctum_register_token_xyz',
                  'user': {
                    'first_name': 'Ali',
                    'last_name': 'Ahmadi',
                    'email': 'ali@example.com',
                  },
                },
              }),
              201,
              headers: {'content-type': 'application/json'},
            );
          }
          if (request.url.path.endsWith('/v1/auth/login')) {
            loginPayload = jsonDecode(request.body) as Map<String, dynamic>;
            return http.Response(
              jsonEncode({
                'data': {
                  'token': '22|sanctum_login_token_abc',
                  'user': {
                    'first_name': 'Ali',
                    'last_name': 'Ahmadi',
                    'email': 'ali@example.com',
                  },
                },
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          if (request.url.path.endsWith('/v1/auth/me')) {
            protectedHeaders = request.headers;
            return http.Response(
              jsonEncode({'data': {'user': {'email': 'ali@example.com'}}}),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response('{}', 200);
        }),
      );

      // 1. Register sends required device_name and stores response.data.token securely
      final regRes = await TwoFactorService.instance.register(
        firstName: 'Ali',
        lastName: 'Ahmadi',
        email: 'ali@example.com',
        password: 'Secret123!',
      );
      expect(regRes.isSuccess, isTrue);
      expect(registerPayload, isNotNull);
      expect(registerPayload!['first_name'], equals('Ali'));
      expect(registerPayload!['last_name'], equals('Ahmadi'));
      expect(registerPayload!['email'], equals('ali@example.com'));
      expect(registerPayload!['password'], equals('Secret123!'));
      expect(registerPayload!['password_confirmation'], equals('Secret123!'));
      expect(registerPayload!['device_name'], equals('Samsung Galaxy S24'));
      expect(
        await SecureTokenStorage.instance.readToken(),
        equals('11|sanctum_register_token_xyz'),
      );

      // Protected request uses the stored token from SecureTokenStorage even before AppController.login
      await ApiService.instance.get('/v1/auth/me', headers: {'Cookie': 'laravel_session=ignored'});
      expect(protectedHeaders?['Authorization'], equals('Bearer 11|sanctum_register_token_xyz'));
      expect(protectedHeaders?.containsKey('Cookie'), isFalse);

      // 2. Login sends required device_name and updates stored token in SecureTokenStorage
      final loginRes = await TwoFactorService.instance.login(
        email: 'ali@example.com',
        password: 'Secret123!',
      );
      expect(loginRes.isSuccess, isTrue);
      expect(loginRes.token, equals('22|sanctum_login_token_abc'));
      expect(loginPayload, isNotNull);
      expect(loginPayload!['email'], equals('ali@example.com'));
      expect(loginPayload!['password'], equals('Secret123!'));
      expect(loginPayload!['device_name'], equals('Samsung Galaxy S24'));
      expect(
        await SecureTokenStorage.instance.readToken(),
        equals('22|sanctum_login_token_abc'),
      );

      await ApiService.instance.get('/v1/auth/me');
      expect(protectedHeaders?['Authorization'], equals('Bearer 22|sanctum_login_token_abc'));
    });

    test('GET /api/v1/auth/image does not send Authorization header, resolves relative URLs, and falls back gracefully', () async {
      await SecureTokenStorage.instance.writeToken('99|stored_token_should_not_be_sent');

      Map<String, String>? authImageHeaders;
      bool shouldFail = false;
      bool useRelativeUrl = false;

      ApiService.instance.setClientForTesting(
        MockClient((request) async {
          if (request.url.path.endsWith('/v1/auth/image')) {
            authImageHeaders = request.headers;
            if (shouldFail) {
              return http.Response('{"message":"Server error"}', 500);
            }
            return http.Response(
              jsonEncode({
                'image_url': useRelativeUrl
                    ? '/images/login.jpg'
                    : 'https://images.example.com/login.jpg',
                'photographer_name': 'Photographer Name',
                'photographer_url': 'https://example.com',
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response('{}', 200);
        }),
      );

      // 1. Full URL response + no Authorization header sent
      final img1 = await TwoFactorService.instance.fetchAuthImage();
      expect(authImageHeaders, isNotNull);
      expect(authImageHeaders!.containsKey('Authorization'), isFalse);
      expect(img1.hasNetworkImage, isTrue);
      expect(img1.imageUrl, equals('https://images.example.com/login.jpg'));
      expect(img1.photographerName, equals('Photographer Name'));
      expect(img1.photographerUrl, equals('https://example.com'));

      // 2. Relative URL response (/images/login.jpg) resolved against serverOrigin
      useRelativeUrl = true;
      final img2 = await TwoFactorService.instance.fetchAuthImage();
      expect(img2.hasNetworkImage, isTrue);
      expect(img2.imageUrl, equals('${ApiConfig.serverOrigin}/images/login.jpg'));

      // 3. Fallback when request fails
      shouldFail = true;
      final imgFallback = await TwoFactorService.instance.fetchAuthImage();
      expect(imgFallback.hasNetworkImage, isFalse);
    });

    testWidgets('AuthDialog splits 50/50 on tablet landscape, renders network image & credit, and falls back to local image', (tester) async {
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      ApiService.instance.setClientForTesting(
        MockClient((request) async {
          if (request.url.path.endsWith('/v1/auth/image')) {
            return http.Response(
              jsonEncode({
                'image_url': 'https://images.example.com/login.jpg',
                'photographer_name': 'Photographer Name',
                'photographer_url': 'https://example.com',
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response('{}', 200);
        }),
      );

      await tester.pumpWidget(_app(const Scaffold(body: AuthDialog())));
      await tester.pumpAndSettle();

      // Verify tablet landscape 50/50 split row & halves exist
      expect(find.byKey(const ValueKey('tablet_landscape_split_row')), findsOneWidget);
      expect(find.byKey(const ValueKey('auth_image_panel_half')), findsOneWidget);
      expect(find.byKey(const ValueKey('auth_form_section_half')), findsOneWidget);

      final imageHalfSize = tester.getSize(find.byKey(const ValueKey('auth_image_panel_half')));
      final formHalfSize = tester.getSize(find.byKey(const ValueKey('auth_form_section_half')));
      expect((imageHalfSize.width - formHalfSize.width).abs(), lessThan(2.0));

      // Verify network image widget, Layatanahi logo/title, bottom subtitle, and photographer credit badge are rendered
      expect(find.byKey(const ValueKey('network_login_image')), findsOneWidget);
      expect(find.byType(LayatanahiLogo), findsWidgets);
      expect(find.text('Layatanahi'), findsOneWidget);
      expect(find.text('Layatanahi Marketplace'), findsNothing);
      expect(
        find.text('Login or register to use all of the system\'s features.'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('photographer_credit_badge')), findsOneWidget);
      expect(find.textContaining('Photo by Photographer Name'), findsOneWidget);
    });

    testWidgets('AuthDialog hides image section on portrait phones and tablets for both Sign In and Register', (tester) async {
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      for (final size in const [Size(390, 844), Size(768, 1024)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(_app(const Scaffold(body: AuthDialog(initialIsRegister: false))));
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('auth_image_panel_banner')), findsNothing);
        expect(find.byKey(const ValueKey('auth_image_panel_half')), findsNothing);
        expect(find.text('Welcome to Layatanahi'), findsOneWidget);

        await tester.pumpWidget(_app(const Scaffold(body: AuthDialog(key: ValueKey('register_auth'), initialIsRegister: true))));
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('auth_image_panel_banner')), findsNothing);
        expect(find.byKey(const ValueKey('auth_image_panel_half')), findsNothing);
        expect(find.text('Join Layatanahi'), findsOneWidget);
      }
    });

    testWidgets('AuthDialog supports in-app Forgot Password request and password reset without leaving the app', (tester) async {
      Map<String, dynamic>? forgotPayload;
      Map<String, dynamic>? resetPayload;
      Map<String, String>? forgotHeaders;

      await SecureTokenStorage.instance.writeToken('77|existing_token');

      ApiService.instance.setClientForTesting(
        MockClient((request) async {
          if (request.url.path.endsWith('/v1/auth/image')) {
            return http.Response('{}', 500);
          }
          if (request.url.path.endsWith('/v1/auth/forgot-password')) {
            forgotHeaders = request.headers;
            forgotPayload = jsonDecode(request.body) as Map<String, dynamic>;
            return http.Response(
              jsonEncode({'message': 'Reset code sent to your email.'}),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          if (request.url.path.endsWith('/v1/auth/reset-password')) {
            resetPayload = jsonDecode(request.body) as Map<String, dynamic>;
            return http.Response(
              jsonEncode({'message': 'Your password has been reset!'}),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response('{}', 200);
        }),
      );

      await tester.pumpWidget(_app(const Scaffold(body: AuthDialog())));
      await tester.pumpAndSettle();

      // Local fallback image is used when /v1/auth/image fails
      expect(find.byKey(const ValueKey('local_login_image')), findsOneWidget);

      // Tap "Forgot Password?" button
      final forgotBtn = find.byKey(const ValueKey('forgot_password_button'));
      expect(forgotBtn, findsOneWidget);
      await tester.tap(forgotBtn);
      await tester.pumpAndSettle();

      // Enter email and request reset code
      await tester.enterText(
        find.byKey(const ValueKey('forgot_email_field')),
        'ali@example.com',
      );
      await tester.tap(find.byKey(const ValueKey('send_reset_code_button')));
      await tester.pumpAndSettle();

      expect(forgotPayload, isNotNull);
      expect(forgotPayload!['email'], equals('ali@example.com'));
      expect(forgotHeaders?.containsKey('Authorization'), isFalse);

      // Step 2: Enter reset code and new password
      await tester.enterText(
        find.byKey(const ValueKey('reset_token_field')),
        '654321',
      );
      await tester.enterText(
        find.byKey(const ValueKey('reset_new_password_field')),
        'NewSecret123!',
      );
      await tester.enterText(
        find.byKey(const ValueKey('reset_confirm_password_field')),
        'NewSecret123!',
      );
      await tester.tap(find.byKey(const ValueKey('submit_reset_password_button')));
      await tester.pumpAndSettle();

      expect(resetPayload, isNotNull);
      expect(resetPayload!['email'], equals('ali@example.com'));
      expect(resetPayload!['token'], equals('654321'));
      expect(resetPayload!['password'], equals('NewSecret123!'));
      expect(resetPayload!['password_confirmation'], equals('NewSecret123!'));
    });

    testWidgets('Google and Facebook login use native SDK credentials, exchange with backend for Sanctum token, and do not fake login on cancel', (tester) async {
      DeviceInfoService.instance.setMockModelName('Pixel 8 Pro');
      addTearDown(() {
        DeviceInfoService.instance.setMockModelName(null);
        SocialAuthService.instance.setMockGoogleProvider(null);
        SocialAuthService.instance.setMockFacebookProvider(null);
      });

      Map<String, dynamic>? googleBackendBody;
      Map<String, dynamic>? facebookBackendBody;

      ApiService.instance.setClientForTesting(
        MockClient((request) async {
          if (request.url.path.endsWith('/v1/auth/google')) {
            googleBackendBody = jsonDecode(request.body) as Map<String, dynamic>;
            return http.Response(
              jsonEncode({
                'data': {
                  'token': '33|sanctum_google_token',
                  'user': {
                    'first_name': 'Sara',
                    'last_name': 'Karimi',
                    'email': 'sara@gmail.com',
                  },
                },
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          if (request.url.path.endsWith('/v1/auth/facebook')) {
            facebookBackendBody = jsonDecode(request.body) as Map<String, dynamic>;
            return http.Response(
              jsonEncode({
                'data': {
                  'token': '44|sanctum_facebook_token',
                  'user': {
                    'first_name': 'Omid',
                    'last_name': 'Rahimi',
                    'email': 'omid@fb.com',
                  },
                },
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response('{}', 200);
        }),
      );

      // 1. User cancels native Google account picker -> does NOT log in
      SocialAuthService.instance.setMockGoogleProvider(() async => null);
      await tester.pumpWidget(_app(const Scaffold(body: AuthDialog())));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Google'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Google'));
      await tester.pumpAndSettle();
      expect(AppController.instance.isLoggedIn, isFalse);
      expect(googleBackendBody, isNull);

      // 2. User selects a Google account -> exchanges id_token + device_name with backend and stores Sanctum token
      SocialAuthService.instance.setMockGoogleProvider(
        () async => const SocialProviderCredential(
          provider: 'google',
          providerUserId: 'g_12345',
          idToken: 'google_id_jwt_abc',
          accessToken: 'google_access_xyz',
          email: 'sara@gmail.com',
          displayName: 'Sara Karimi',
        ),
      );

      await tester.ensureVisible(find.text('Google'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Google'));
      await tester.pumpAndSettle();

      expect(AppController.instance.isLoggedIn, isTrue);
      expect(AppController.instance.authToken, equals('33|sanctum_google_token'));
      expect(await SecureTokenStorage.instance.readToken(), equals('33|sanctum_google_token'));
      expect(AppController.instance.userProfile.isGoogleConnected, isTrue);
      expect(googleBackendBody?['id_token'], equals('google_id_jwt_abc'));
      expect(googleBackendBody?['device_name'], equals('Pixel 8 Pro'));

      // 3. Facebook login exchanges access_token + device_name with backend
      await AppController.instance.logout();
      SocialAuthService.instance.setMockFacebookProvider(
        () async => const SocialProviderCredential(
          provider: 'facebook',
          providerUserId: 'fb_98765',
          accessToken: 'fb_oauth_token_999',
          email: 'omid@fb.com',
          displayName: 'Omid Rahimi',
        ),
      );

      await tester.pumpWidget(_app(const Scaffold(body: AuthDialog())));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Facebook'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Facebook'));
      await tester.pumpAndSettle();

      expect(AppController.instance.isLoggedIn, isTrue);
      expect(AppController.instance.authToken, equals('44|sanctum_facebook_token'));
      expect(await SecureTokenStorage.instance.readToken(), equals('44|sanctum_facebook_token'));
      expect(AppController.instance.userProfile.isFacebookConnected, isTrue);
      expect(facebookBackendBody?['access_token'], equals('fb_oauth_token_999'));
      expect(facebookBackendBody?['device_name'], equals('Pixel 8 Pro'));
    });

    testWidgets(
      'AuthDialog keeps Passkey, Google, and Facebook stationary behind keyboard when viewInsets.bottom > 0',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetViewInsets();
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(_app(const AuthDialog()));
        await tester.pumpAndSettle();

        final bottomFinder = find.byKey(const ValueKey('auth_bottom_section'));
        final scrollFinder = find.byType(SingleChildScrollView).first;
        final bottomTopBefore = tester.getTopLeft(bottomFinder).dy;

        tester.view.viewInsets = const FakeViewPadding(bottom: 320);
        await tester.pumpAndSettle();

        expect(tester.getTopLeft(bottomFinder).dy, equals(bottomTopBefore));
        expect(tester.getBottomLeft(scrollFinder).dy, equals(844 - 320));
        expect(
          tester.getBottomLeft(find.byType(TextFormField).at(1)).dy,
          lessThanOrEqualTo(844 - 320),
        );
      },
    );

    testWidgets(
      'AuthDialog moves focus from email to password on return and submits on password return',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        Map<String, dynamic>? loginBody;
        ApiService.instance.setClientForTesting(
          MockClient((request) async {
            if (request.url.path.endsWith('/v1/auth/image')) {
              return http.Response('{}', 404);
            }
            if (request.url.path.endsWith('/v1/auth/login')) {
              loginBody = jsonDecode(request.body) as Map<String, dynamic>;
              return http.Response(
                jsonEncode({
                  'data': {
                    'token': '55|sanctum_return_token',
                    'user': {
                      'id': 7,
                      'first_name': 'Ali',
                      'last_name': 'Ahmadi',
                      'email': 'ali@example.com',
                    },
                  },
                }),
                200,
                headers: {'content-type': 'application/json'},
              );
            }
            return http.Response('{}', 200);
          }),
        );

        await tester.pumpWidget(_app(const AuthDialog()));
        await tester.pumpAndSettle();

        final emailField = find.byType(TextFormField).at(0);
        final passwordField = find.byType(TextFormField).at(1);

        await tester.enterText(emailField, 'ali@example.com');
        await tester.testTextInput.receiveAction(TextInputAction.next);
        await tester.pump();

        final passwordEditable = tester.widget<EditableText>(
          find.descendant(
            of: passwordField,
            matching: find.byType(EditableText),
          ),
        );
        expect(passwordEditable.focusNode.hasFocus, isTrue);

        await tester.enterText(passwordField, 'Secret123!');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();

        expect(loginBody?['email'], equals('ali@example.com'));
        expect(loginBody?['password'], equals('Secret123!'));
        expect(AppController.instance.isLoggedIn, isTrue);
      },
    );
  });

  group('Multi-account switcher & app-scoped logout', () {
    test('loginAndPersist, switchAccount, and app-scoped logoutAccount preserve remaining account', () async {
      await AppController.instance.debugResetAccountRegistry();

      final revokedAuthHeaders = <String>[];
      ApiService.instance.setClientForTesting(
        MockClient((req) async {
          if (req.url.path.endsWith('/auth/logout')) {
            final auth = req.headers['Authorization'] ?? '';
            if (auth.isNotEmpty) revokedAuthHeaders.add(auth);
            return http.Response('{"success": true, "message": "Signed out"}', 200);
          }
          return http.Response('{"data": []}', 200);
        }),
      );

      await AppController.instance.loginAndPersist(
        userId: 1,
        email: 'alice@layatanahi.store',
        username: 'alice',
        firstName: 'Alice',
        lastName: 'Customer',
        authToken: '11|token-a',
      );
      await AppController.instance.loginAndPersist(
        userId: 2,
        email: 'bob@layatanahi.store',
        username: 'bob',
        firstName: 'Bob',
        lastName: 'Shopper',
        authToken: '22|token-b',
      );

      expect(AppController.instance.savedAccounts.length, 2);
      expect(AppController.instance.activeAccountId, 'user_2');
      expect(AppController.instance.authToken, '22|token-b');
      expect(AppController.instance.userProfile.email, 'bob@layatanahi.store');

      // Switch back to Alice
      final alice = AppController.instance.savedAccounts
          .firstWhere((a) => a.accountId == 'user_1');
      final switched = await AppController.instance.switchAccount(alice);
      expect(switched, isTrue);
      expect(AppController.instance.activeAccountId, 'user_1');
      expect(AppController.instance.authToken, '11|token-a');
      expect(AppController.instance.userProfile.email, 'alice@layatanahi.store');

      // Sign out Bob only -> Alice remains logged in, only Bob's token revoked
      await AppController.instance.logoutAccount('user_2');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(AppController.instance.savedAccounts.length, 1);
      expect(AppController.instance.activeAccountId, 'user_1');
      expect(AppController.instance.isLoggedIn, isTrue);
      expect(AppController.instance.authToken, '11|token-a');
      expect(revokedAuthHeaders, contains('Bearer 22|token-b'));
      expect(revokedAuthHeaders, isNot(contains('Bearer 11|token-a')));

      // Sign out remaining account (Alice) -> returns to guest mode
      await AppController.instance.logout();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(AppController.instance.isLoggedIn, isFalse);
      expect(AppController.instance.savedAccounts, isEmpty);
      expect(revokedAuthHeaders, contains('Bearer 11|token-a'));
    });

    testWidgets('SwitchAccountTile opens multi-account switcher sheet', (tester) async {
      await AppController.instance.debugResetAccountRegistry();
      await AppController.instance.loginAndPersist(
        userId: 1,
        email: 'alice@layatanahi.store',
        username: 'alice',
        firstName: 'Alice',
        lastName: 'Customer',
        authToken: '11|token-a',
      );

      await tester.pumpWidget(
        _app(const Scaffold(body: SwitchAccountTile())),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('switch_account_tile')), findsOneWidget);
      expect(find.text('Switch or Add Account'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('switch_account_tile')));
      await tester.pumpAndSettle();

      expect(find.text('Layatanahi Accounts'), findsOneWidget);
      expect(find.text('Alice Customer'), findsOneWidget);
      expect(find.text('Add another account'), findsOneWidget);
    });
  });
}
