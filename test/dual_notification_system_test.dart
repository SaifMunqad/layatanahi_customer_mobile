import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/customer_join_requests_page.dart';
import 'package:layatanahi_mobile/layouts/customer_support_tickets_page.dart';
import 'package:layatanahi_mobile/layouts/my_orders_page.dart';
import 'package:layatanahi_mobile/layouts/notification_preferences_page.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/customer_deep_link_router.dart';
import 'package:layatanahi_mobile/services/customer_notification_i18n.dart';
import 'package:layatanahi_mobile/services/customer_notification_service.dart';
import 'package:layatanahi_mobile/services/secure_token_storage.dart';
import 'package:layatanahi_mobile/services/two_factor_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

Widget _wrapWithNavApp(Widget child) {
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
    await SecureTokenStorage.instance.writeFcmToken(null);
    await SecureTokenStorage.instance.writePushTokenId(null);
  });

  tearDown(() async {
    CustomerNotificationService.instance.clearSessionState();
    CustomerDeepLinkRouter.instance.registerInboxSwitcher(null);
    ApiService.instance.setClientForTesting(http.Client());
    await AppController.instance.debugResetAccountRegistry();
  });

  group('CustomerNotificationI18n', () {
    test('translates keys and substitutes metadata placeholders across locales', () {
      const meta = {
        'order_number': 'ORD-1024',
        'amount': '1,250.00',
        'currency_code': 'AFN',
      };

      final enTitle = CustomerNotificationI18n.translate(
        'components.notifications.types.delivery.customer_picked_up.title',
        locale: const Locale('en'),
        metadata: meta,
      );
      final enBody = CustomerNotificationI18n.translate(
        'components.notifications.types.order.placed.body',
        locale: const Locale('en'),
        metadata: meta,
      );
      expect(enTitle, 'Order Picked Up');
      expect(enBody, contains('ORD-1024'));
      expect(enBody, contains('1,250.00 AFN'));

      final faTitle = CustomerNotificationI18n.translate(
        'components.notifications.types.delivery.customer_picked_up.title',
        locale: const Locale('fa', 'AF'),
        metadata: meta,
      );
      expect(faTitle, 'سفارش ارسال شد');

      final psCat = CustomerNotificationI18n.categoryLabel(
        'delivery',
        locale: const Locale('ps'),
      );
      expect(psCat, 'تحویلي');
    });

    test('falls back to raw string when key is unknown', () {
      final raw = CustomerNotificationI18n.translate(
        'Custom Alert: :order_number',
        locale: const Locale('en'),
        metadata: {'order_number': 'ORD-99'},
      );
      expect(raw, 'Custom Alert: ORD-99');
    });
  });

  group('CustomerDeepLinkRouter', () {
    test('parses Map and JSON-encoded string deep_link', () {
      final fromString = CustomerDeepLinkRouter.parseDeepLink(
        '{"screen":"customer_order_detail","order_id":45}',
      );
      expect(fromString?['screen'], 'customer_order_detail');
      expect(fromString?['order_id'], 45);

      final fromMap = CustomerDeepLinkRouter.parseDeepLink(
        {'screen': 'customer_order_tracking', 'order_id': 77},
      );
      expect(fromMap?['screen'], 'customer_order_tracking');
      expect(fromMap?['order_id'], 77);
    });

    testWidgets('routes all customer deep_link screens and inbox fallback', (
      tester,
    ) async {
      AppController.instance.login(
        email: 'cust@example.com',
        username: 'cust',
        authToken: 'cust-token',
      );
      ApiService.instance.setClientForTesting(
        MockClient((req) async => http.Response('{"success":true,"data":[]}', 200)),
      );

      bool inboxSwitched = false;
      CustomerDeepLinkRouter.instance.registerInboxSwitcher(() {
        inboxSwitched = true;
      });

      await tester.pumpWidget(_wrapWithNavApp(const Scaffold(body: Text('Home'))));
      await tester.pumpAndSettle();

      await CustomerDeepLinkRouter.instance.handleNotificationTap(
        deepLink: '{"screen":"customer_order_detail","order_id":45}',
      );
      await tester.pumpAndSettle();
      expect(find.byType(MyOrdersPage), findsOneWidget);
      expect(
        tester.widget<MyOrdersPage>(find.byType(MyOrdersPage)).initialOpenTracking,
        isFalse,
      );

      await CustomerDeepLinkRouter.instance.handleNotificationTap(
        deepLink: {'screen': 'customer_order_tracking', 'order_id': 46},
      );
      await tester.pumpAndSettle();
      expect(find.byType(MyOrdersPage), findsOneWidget);
      expect(
        tester.widget<MyOrdersPage>(find.byType(MyOrdersPage)).initialOpenTracking,
        isTrue,
      );

      await CustomerDeepLinkRouter.instance.handleNotificationTap(
        deepLink: '{"screen":"customer_ticket_detail","ticket_id":12}',
      );
      await tester.pumpAndSettle();
      expect(
        find.byType(CustomerSupportTicketsPage, skipOffstage: false),
        findsOneWidget,
      );

      AppToast.navigatorKey.currentState?.popUntil((r) => r.isFirst);
      await tester.pumpAndSettle();

      await CustomerDeepLinkRouter.instance.handleNotificationTap(
        deepLink: '{"screen":"join_requests","request_id":9}',
      );
      await tester.pumpAndSettle();
      expect(
        find.byType(CustomerJoinRequestsPage, skipOffstage: false),
        findsOneWidget,
      );

      await CustomerDeepLinkRouter.instance.handleNotificationTap(
        deepLink: '{"screen":"unknown_screen"}',
      );
      await tester.pumpAndSettle();
      expect(inboxSwitched, isTrue);
    });
  });

  group('Customer Notification Endpoints & Logout Push Cleanup', () {
    test('fetches feed, count, marks read, deletes, and cleans push_token on logout', () async {
      AppController.instance.login(
        email: 'cust@example.com',
        username: 'cust',
        authToken: 'cust-token-123',
      );

      final calls = <String>[];
      Map<String, dynamic>? logoutBody;

      ApiService.instance.setClientForTesting(
        MockClient((req) async {
          calls.add('${req.method} ${req.url.path}');
          if (req.method == 'GET' &&
              req.url.path.endsWith('/v1/customer/notifications/count')) {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {'unreadCount': 3},
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          if (req.method == 'GET' &&
              req.url.path.endsWith('/v1/customer/notifications/feed')) {
            return http.Response(
              jsonEncode({
                'success': true,
                'unreadCount': 3,
                'data': {
                  'notifications': [
                    {
                      'id': 123,
                      'portal': 'customer',
                      'section': 'delivery',
                      'section_key': 'components.notifications.sections.delivery',
                      'category': 'delivery',
                      'title': 'components.notifications.types.delivery.customer_picked_up.title',
                      'body': 'components.notifications.types.delivery.customer_picked_up.body',
                      'metadata': {'order_number': 'ORD-1024'},
                      'deep_link': {
                        'screen': 'customer_order_tracking',
                        'order_id': 45,
                      },
                      'is_read': false,
                    },
                  ],
                  'meta': {'current_page': 1, 'last_page': 1},
                },
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          if (req.method == 'PATCH' &&
              req.url.path.endsWith('/v1/customer/notifications/123/view')) {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {'unreadCount': 2},
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          if (req.method == 'PATCH' &&
              req.url.path.endsWith('/v1/customer/notifications/view-all')) {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {'unreadCount': 0},
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          if (req.method == 'DELETE' &&
              req.url.path.endsWith('/v1/customer/notifications/123')) {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {'deleted_id': 123, 'unreadCount': 0},
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          if (req.method == 'DELETE' &&
              req.url.path.endsWith('/v1/customer/notifications/read')) {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {'deleted': 1, 'unreadCount': 0},
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          if (req.method == 'POST' &&
              req.url.path.endsWith('/v1/auth/logout')) {
            logoutBody = jsonDecode(req.body) as Map<String, dynamic>;
            return http.Response(
              jsonEncode({'success': true, 'message': 'Logged out'}),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response('{}', 404);
        }),
      );

      final count = await CustomerNotificationService.instance.fetchUnreadCount();
      expect(count, 3);

      await CustomerNotificationService.instance.fetchFeed();
      expect(CustomerNotificationService.instance.feed.length, 1);
      expect(
        CustomerNotificationService.instance.feed.first.deepLink?['screen'],
        'customer_order_tracking',
      );

      await CustomerNotificationService.instance.markAsRead(123);
      expect(CustomerNotificationService.instance.unreadCount, 2);

      await CustomerNotificationService.instance.markAllAsRead();
      expect(CustomerNotificationService.instance.unreadCount, 0);

      await CustomerNotificationService.instance.deleteNotification(123);
      await CustomerNotificationService.instance.deleteAllRead();

      await TwoFactorService.instance.logout(
        token: 'cust-token-123',
        pushToken: 'fcm-cust-xyz',
      );
      expect(logoutBody, {'push_token': 'fcm-cust-xyz'});
      expect(
        calls,
        containsAll([
          'GET /api/v1/customer/notifications/count',
          'GET /api/v1/customer/notifications/feed',
          'PATCH /api/v1/customer/notifications/123/view',
          'PATCH /api/v1/customer/notifications/view-all',
          'DELETE /api/v1/customer/notifications/123',
          'DELETE /api/v1/customer/notifications/read',
          'POST /api/v1/auth/logout',
        ]),
      );
    });

    testWidgets('CustomerNotificationPreferencesPage loads and saves preferences', (
      tester,
    ) async {
      AppController.instance.login(
        email: 'cust@example.com',
        username: 'cust',
        authToken: 'cust-token',
      );

      Map<String, dynamic>? savedPayload;

      ApiService.instance.setClientForTesting(
        MockClient((req) async {
          if (req.method == 'GET' &&
              req.url.path.endsWith('/v1/customer/notifications/preferences')) {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {
                  'categories': ['orders', 'delivery'],
                  'preferences': [
                    {
                      'category': 'orders',
                      'in_app_enabled': true,
                      'push_enabled': false,
                      'email_enabled': true,
                    },
                  ],
                },
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          if (req.method == 'PUT' &&
              req.url.path.endsWith('/v1/customer/notifications/preferences')) {
            savedPayload = jsonDecode(req.body) as Map<String, dynamic>;
            return http.Response(
              jsonEncode({'success': true}),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response('{}', 404);
        }),
      );

      await tester.pumpWidget(
        _wrapWithNavApp(const CustomerNotificationPreferencesPage()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Orders'), findsOneWidget);
      expect(find.text('Delivery'), findsOneWidget);
      expect(find.text('In-App Alerts'), findsNWidgets(2));

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(savedPayload, isNotNull);
      final prefs = savedPayload!['preferences'] as List<dynamic>;
      expect(prefs.length, 2);
      expect(prefs.first['category'], 'orders');
      expect(prefs.first['push_enabled'], isFalse);
    });
  });
}
