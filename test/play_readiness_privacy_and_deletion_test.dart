import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/auth_dialog.dart';
import 'package:layatanahi_mobile/layouts/profile/privacy_policy_page.dart';
import 'package:layatanahi_mobile/layouts/security_settings_page.dart';
import 'package:layatanahi_mobile/layouts/settings_layout.dart';
import 'package:layatanahi_mobile/layouts/support/contact_us_page.dart';
import 'package:layatanahi_mobile/layouts/support/help_faq_page.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/external_launcher_service.dart';
import 'package:layatanahi_mobile/services/two_factor_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';
import 'package:url_launcher/url_launcher.dart';

Widget _createApp({required Widget child}) {
  return MaterialApp(
    navigatorKey: AppToast.navigatorKey,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, w) => AppToastHost(child: w ?? const SizedBox.shrink()),
    home: child,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await AppController.instance.debugResetAccountRegistry();
    AppController.instance.debugSetLoggedIn(false);
    ExternalLauncherService.resetTestOverrides();
  });

  tearDown(() async {
    ExternalLauncherService.resetTestOverrides();
    ApiService.instance.setClientForTesting(http.Client());
    await AppController.instance.debugResetAccountRegistry();
  });

  testWidgets(
    'SettingsLayout Privacy tile opens PrivacyPolicyPage with live legal links (no placeholder text)',
    (tester) async {
      final launchedUrls = <String>[];
      ExternalLauncherService.launchUrlOverride = (
        uri, {
        LaunchMode mode = LaunchMode.platformDefault,
      }) async {
        launchedUrls.add(uri.toString());
        return true;
      };

      await tester.pumpWidget(_createApp(child: const SettingsLayout()));
      await tester.pumpAndSettle();

      final privacyTile = find.byKey(const ValueKey('settings_privacy_tile'));
      await tester.scrollUntilVisible(
        privacyTile,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(privacyTile);
      await tester.pumpAndSettle();
      await tester.tap(privacyTile);
      await tester.pumpAndSettle();

      expect(find.byType(PrivacyPolicyPage), findsOneWidget);
      expect(
        find.textContaining('will be configured here soon'),
        findsNothing,
      );

      final policyTile = find.byKey(const ValueKey('privacy_open_policy_tile'));
      await tester.scrollUntilVisible(
        policyTile,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(policyTile);
      await tester.pumpAndSettle();
      await tester.tap(policyTile);
      await tester.pumpAndSettle();

      final termsTile = find.byKey(const ValueKey('privacy_open_terms_tile'));
      await tester.scrollUntilVisible(
        termsTile,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(termsTile);
      await tester.pumpAndSettle();
      await tester.tap(termsTile);
      await tester.pumpAndSettle();

      expect(launchedUrls, contains(PrivacyPolicyPage.privacyPolicyUrl));
      expect(launchedUrls, contains(PrivacyPolicyPage.termsOfServiceUrl));
    },
  );

  testWidgets(
    'SecuritySettingsPage Delete Account requires acknowledgement, deletes on server, and signs out cleanly',
    (tester) async {
      AppController.instance.login(
        userId: 42,
        email: 'customer@layatanahi.store',
        username: 'customer42',
        authToken: 'delete-me-token',
      );

      var deleteCalled = false;
      String? sentPassword;

      ApiService.instance.setClientForTesting(
        MockClient((req) async {
          if (req.url.path.endsWith('/v1/auth/two-factor/status')) {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {'enabled': false, 'has_app': false, 'has_email': false},
              }),
              200,
            );
          }
          if (req.url.path.endsWith('/v1/auth/devices') ||
              req.url.path.endsWith('/v1/customer/passkeys')) {
            return http.Response(jsonEncode({'success': true, 'data': []}), 200);
          }
          if (req.url.path.endsWith('/v1/customer/connected-accounts')) {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {'google': false, 'facebook': false},
              }),
              200,
            );
          }
          if (req.method == 'DELETE' &&
              req.url.path.endsWith('/v1/customer/account')) {
            deleteCalled = true;
            final body = jsonDecode(req.body) as Map<String, dynamic>;
            sentPassword = body['password']?.toString();
            return http.Response(
              jsonEncode({
                'success': true,
                'message': 'Account deleted.',
              }),
              200,
            );
          }
          return http.Response('{}', 404);
        }),
      );

      await tester.pumpWidget(_createApp(child: const SecuritySettingsPage()));
      await tester.pumpAndSettle();

      final deleteTile = find.byKey(
        const ValueKey('security_delete_account_tile'),
      );
      await tester.scrollUntilVisible(
        deleteTile,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(deleteTile);
      await tester.pumpAndSettle();

      final confirmBtn = find.byKey(
        const ValueKey('delete_account_confirm_button'),
      );
      expect(confirmBtn, findsOneWidget);
      expect(tester.widget<ElevatedButton>(confirmBtn).onPressed, isNull);

      await tester.enterText(
        find.byKey(const ValueKey('delete_account_password_field')),
        'SecretPass123!',
      );
      await tester.tap(
        find.byKey(const ValueKey('delete_account_acknowledge_checkbox')),
      );
      await tester.pumpAndSettle();

      expect(tester.widget<ElevatedButton>(confirmBtn).onPressed, isNotNull);
      await tester.tap(confirmBtn);
      await tester.pumpAndSettle();

      expect(deleteCalled, isTrue);
      expect(sentPassword, 'SecretPass123!');
      expect(AppController.instance.isLoggedIn, isFalse);
      expect(AppController.instance.authToken, isNull);
    },
  );

  test('TwoFactorService.deleteAccount falls back to POST when DELETE returns 404', () async {
    final methods = <String>[];
    ApiService.instance.setClientForTesting(
      MockClient((req) async {
        methods.add('${req.method} ${req.url.path}');
        if (req.method == 'DELETE' &&
            req.url.path.endsWith('/v1/customer/account')) {
          return http.Response('{"message":"Not Found"}', 404);
        }
        if (req.method == 'POST' &&
            req.url.path.endsWith('/v1/customer/account/delete')) {
          return http.Response('{"success":true,"message":"Deleted"}', 200);
        }
        return http.Response('{}', 404);
      }),
    );

    final res = await TwoFactorService.instance.deleteAccount(
      password: 'MyPassword1!',
    );

    expect(res.isSuccess, isTrue);
    expect(methods, [
      'DELETE /api/v1/customer/account',
      'POST /api/v1/customer/account/delete',
    ]);
  });

  testWidgets('ContactUsPage, HelpFaqPage, and AuthDialog expose Privacy Policy & Terms links', (tester) async {
    ApiService.instance.setClientForTesting(
      MockClient((req) async {
        if (req.url.path.endsWith('/v1/customer/support/help')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'page_title': 'FAQ',
                'locale': 'en',
                'faqs': [
                  {
                    'key': 'q1',
                    'question': 'How do deliveries work?',
                    'answer': 'Fast local delivery.',
                  },
                ],
                'ticket_statuses': {'open': 'Open'},
              },
            }),
            200,
          );
        }
        if (req.url.path.endsWith('/v1/auth/image')) {
          return http.Response('{}', 404);
        }
        return http.Response('{}', 200);
      }),
    );

    await tester.pumpWidget(_createApp(child: const ContactUsPage()));
    await tester.pumpAndSettle();
    final contactPrivacyLink = find.byKey(
      const ValueKey('contact_privacy_policy_link'),
    );
    await tester.scrollUntilVisible(
      contactPrivacyLink,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(contactPrivacyLink, findsOneWidget);
    expect(find.byKey(const ValueKey('contact_terms_link')), findsOneWidget);

    await tester.pumpWidget(_createApp(child: const HelpFaqPage()));
    await tester.pumpAndSettle();
    final helpPrivacyBtn = find.byKey(
      const ValueKey('help_privacy_policy_button'),
    );
    await tester.scrollUntilVisible(
      helpPrivacyBtn,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(helpPrivacyBtn, findsOneWidget);
    expect(find.byKey(const ValueKey('help_terms_button')), findsOneWidget);

    await tester.pumpWidget(_createApp(child: const AuthDialog()));
    await tester.pumpAndSettle();
    final authPrivacyLink = find.byKey(
      const ValueKey('auth_privacy_policy_link'),
    );
    await tester.ensureVisible(authPrivacyLink);
    expect(authPrivacyLink, findsOneWidget);
    expect(find.byKey(const ValueKey('auth_terms_link')), findsOneWidget);
  });
}
