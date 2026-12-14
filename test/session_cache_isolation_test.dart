import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/services/cache/app_cache_store.dart';
import 'package:layatanahi_mobile/services/cache/app_preferences_store.dart';
import 'package:layatanahi_mobile/services/customer_notification_service.dart';
import 'package:layatanahi_mobile/services/profile/customer_profile_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUp(() async {
    AppPreferencesStore.instance.resetForTesting();
    tempDir = await Directory.systemTemp.createTemp('session_cache_iso_');
    await AppCacheStore.instance.resetForTesting(directory: tempDir);
    await AppController.instance.debugResetAccountRegistry();
    AppController.instance.debugSetLoggedIn(false);
    AppDataManager.instance.resetForTesting();
    CustomerNotificationService.instance.clearSessionState();
  });

  tearDown(() async {
    ApiService.instance.setClientForTesting(http.Client());
    CustomerNotificationService.instance.clearSessionState();
    AppDataManager.instance.resetForTesting();
    await AppController.instance.debugResetAccountRegistry();
    AppController.instance.debugSetLoggedIn(false);
    await AppCacheStore.instance.resetForTesting();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('switching accounts updates cacheUserId, clears previous user state, and ignores stale in-flight orders', () async {
    final user1OrderCompleter = Completer<http.Response>();

    ApiService.instance.setClientForTesting(
      MockClient((req) async {
        final auth = req.headers['Authorization'] ?? '';
        if (req.url.path.endsWith('/v1/customer/orders')) {
          if (auth.contains('token-user-1')) {
            return user1OrderCompleter.future;
          }
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'current_page': 1,
                'last_page': 1,
                'per_page': 15,
                'total': 1,
                'data': [
                  {'id': 2002, 'order_number': 'ORD-U2', 'status': 'pending'},
                ],
              },
            }),
            200,
          );
        }
        if (req.url.path.endsWith('/v1/customer/notifications/feed')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'current_page': 1,
                'last_page': 1,
                'notifications': [
                  {
                    'id': 91,
                    'title': 'Order Update User 1',
                    'message': 'Only for user 1',
                    'is_read': false,
                    'created_at': '2026-12-10T10:00:00Z',
                  },
                ],
              },
            }),
            200,
          );
        }
        return http.Response(jsonEncode({'success': true, 'data': {}}), 200);
      }),
    );

    AppController.instance.login(
      userId: 101,
      email: 'user1@layatanahi.store',
      username: 'user1',
      firstName: 'First',
      lastName: 'User',
      authToken: 'token-user-1',
    );
    expect(AppController.instance.cacheUserId, 'user_101');

    // Write user 1 profile cache & load notification feed
    await AppCacheStore.instance.write(
      scope: CacheScope.user,
      key: AppCacheStore.keyCustomerProfile,
      locale: 'en',
      userId: 'user_101',
      data: {
        'id': 101,
        'email': 'user1@layatanahi.store',
        'username': 'user1',
        'firstName': 'First',
        'lastName': 'User',
      },
    );
    await CustomerNotificationService.instance.fetchFeed();
    expect(CustomerNotificationService.instance.feed, hasLength(1));

    // Start slow orders fetch for User 1
    final staleOrdersFuture = AppDataManager.instance.fetchUserOrders(
      forceRefresh: true,
    );

    // Immediately switch to User 2
    AppController.instance.login(
      userId: 202,
      email: 'user2@layatanahi.store',
      username: 'user2',
      firstName: 'Second',
      lastName: 'User',
      authToken: 'token-user-2',
    );
    expect(AppController.instance.cacheUserId, 'user_202');
    expect(CustomerNotificationService.instance.feed, isEmpty);
    expect(AppDataManager.instance.orders, isEmpty);

    // Cached profile for user_101 must NOT hydrate into user_202
    final loadedUser2ProfileCache = await CustomerProfileService.instance
        .loadCachedProfile();
    expect(loadedUser2ProfileCache, isFalse);

    // Fetch User 2 orders
    final user2Orders = await AppDataManager.instance.fetchUserOrders(
      forceRefresh: true,
    );
    expect(user2Orders, hasLength(1));
    expect(user2Orders.first['order_number'], 'ORD-U2');

    // Complete User 1's delayed HTTP call — must NOT overwrite User 2's orders
    user1OrderCompleter.complete(
      http.Response(
        jsonEncode({
          'success': true,
          'data': {
            'current_page': 1,
            'last_page': 1,
            'per_page': 15,
            'total': 1,
            'data': [
              {'id': 1001, 'order_number': 'ORD-U1-STALE', 'status': 'delivered'},
            ],
          },
        }),
        200,
      ),
    );
    await staleOrdersFuture;

    expect(AppDataManager.instance.orders, hasLength(1));
    expect(AppDataManager.instance.orders.first['order_number'], 'ORD-U2');
  });
}
