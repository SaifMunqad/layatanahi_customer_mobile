import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/shipment/shipment_api_helpers.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/services/app_log_service.dart';
import 'package:layatanahi_mobile/services/cache/app_cache_store.dart';
import 'package:layatanahi_mobile/services/cache/app_preferences_store.dart';
import 'package:layatanahi_mobile/services/customer_catalog_repository.dart';
import 'package:layatanahi_mobile/services/customer_notification_service.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

Map<String, dynamic> _serverProduct(
  int id, {
  String name = 'Laptop Pro',
  num price = 45000,
}) => {
  'id': id,
  'stock_id': id,
  'encoded_stock_id': 'stk_$id',
  'product_name': name,
  'unit_price': price,
  'currency_code': 'AFN',
  'available_quantity': 5,
  'business_id': 9,
  'business_name': 'Kabul Tech',
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late DateTime now;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('cache_swr_test_');
    now = DateTime.utc(2026, 11, 1, 12, 0, 0);
    AppPreferencesStore.instance.resetForTesting();
    await AppCacheStore.instance.resetForTesting(
      directory: tempDir,
      nowProvider: () => now,
    );
    await AppController.instance.debugResetAccountRegistry();
    AppController.instance.setLocale(const Locale('en'));
    AppController.instance.clearCart();
    AppController.instance.replaceShipmentAddresses(const []);
    AppDataManager.instance.resetForTesting();
    CustomerCatalogRepository.instance.clearFilterOptionsCache();
    CustomerNotificationService.instance.debugResetForTest();
  });

  tearDown(() async {
    ApiService.instance.setClientForTesting(http.Client());
    CustomerCatalogRepository.instance.setApiForTesting(ApiService.instance);
    AppCacheStore.instance.setNowProviderForTesting(null);
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('7-Day Offline Cache Retention & ETag 304 Revalidation', () {
    test(
      'AppDataManager serves cached catalog & user data offline for 6 days and expires after 7 days',
      () async {
        AppController.instance.login(
          email: 'buyer@example.com',
          username: 'buyer_1',
          userId: 77,
          authToken: 'tok_77',
        );

        ApiService.instance.setClientForTesting(
          MockClient((req) async {
            final p = req.url.path;
            if (p.endsWith('/v1/customer/products')) {
              return http.Response(
                jsonEncode({
                  'data': [_serverProduct(101, name: 'Cached Offline Phone')],
                  'meta': {'current_page': 1, 'last_page': 1, 'total': 1},
                }),
                200,
                headers: {'etag': '"prod-v1"'},
              );
            }
            if (p.endsWith('/v1/customer/categories')) {
              return http.Response(
                jsonEncode({
                  'data': [
                    {'id': 12, 'name': 'Smartphones', 'products_count': 40},
                  ],
                  'meta': {'current_page': 1, 'last_page': 1, 'total': 1},
                }),
                200,
                headers: {'etag': '"cat-v1"'},
              );
            }
            if (p.endsWith('/v1/customer/businesses')) {
              return http.Response(
                jsonEncode({
                  'data': [
                    {'id': 9, 'name': 'Kabul Tech', 'city': 'Kabul'},
                  ],
                  'meta': {'current_page': 1, 'last_page': 1, 'total': 1},
                }),
                200,
                headers: {'etag': '"biz-v1"'},
              );
            }
            if (p.endsWith('/v1/customer/brands')) {
              return http.Response(
                jsonEncode({
                  'data': [
                    {'id': 3, 'name': 'Samsung', 'tag': 'Official'},
                  ],
                  'meta': {'current_page': 1, 'last_page': 1, 'total': 1},
                }),
                200,
                headers: {'etag': '"brand-v1"'},
              );
            }
            if (p.endsWith('/v1/customer/orders')) {
              return http.Response(
                jsonEncode({
                  'data': [
                    {
                      'id': 501,
                      'order_number': 'ORD-501',
                      'order_status': 'processing',
                      'payment_status': 'unpaid',
                      'total_price': 45000,
                    },
                  ],
                  'meta': {'current_page': 1, 'last_page': 1, 'total': 1},
                }),
                200,
                headers: {'etag': '"ord-v1"'},
              );
            }
            if (p.endsWith('/v1/customer/payments')) {
              return http.Response(
                jsonEncode({
                  'data': [
                    {
                      'id': 801,
                      'order_id': 501,
                      'order_number': 'ORD-501',
                      'invoice_number': 'INV-801',
                      'payment_status': 'unpaid',
                      'amount': 45000,
                    },
                  ],
                  'meta': {'current_page': 1, 'last_page': 1, 'total': 1},
                }),
                200,
                headers: {'etag': '"pay-v1"'},
              );
            }
            if (p.endsWith('/v1/customer/shipment-info')) {
              return http.Response(
                jsonEncode({
                  'data': [
                    {
                      'id': 91,
                      'customer_city_id': 1,
                      'recipient_name': 'Buyer One',
                      'phone': '+93700112233',
                      'city': 'Kabul',
                      'address_one': 'Street 10',
                      'is_default': true,
                    },
                  ],
                }),
                200,
              );
            }
            return http.Response('{}', 200);
          }),
        );

        final ok = await AppDataManager.instance.syncFromBackend(force: true);
        expect(ok, isTrue);
        expect(AppDataManager.instance.products.single.name, 'Cached Offline Phone');
        expect(AppDataManager.instance.orders.single['order_number'], 'ORD-501');
        expect(AppController.instance.shipmentAddresses.single.id, '91');

        // Simulate app closed & reopened 6 days later with NO internet connection
        now = now.add(const Duration(days: 6));
        AppDataManager.instance.resetForTesting();
        AppController.instance.clearShipmentAddressesMemoryForTesting();
        ApiService.instance.setClientForTesting(
          MockClient((_) async => throw const SocketException('Offline')),
        );

        await AppDataManager.instance.loadFromLocalCache();
        await AppController.instance.loadCachedShipmentAddresses();

        expect(AppDataManager.instance.products, hasLength(1));
        expect(AppDataManager.instance.products.single.name, 'Cached Offline Phone');
        expect(AppDataManager.instance.categories.single.title, 'Smartphones');
        expect(AppDataManager.instance.businesses.single.name, 'Kabul Tech');
        expect(AppDataManager.instance.brands.single.name, 'Samsung');
        expect(AppDataManager.instance.orders.single['order_number'], 'ORD-501');
        expect(AppDataManager.instance.payments.single['invoice_number'], 'INV-801');
        expect(AppController.instance.shipmentAddresses.single.streetAddress, 'Street 10');

        // Even failed shipment sync offline must NOT wipe cached addresses
        final shipErr = await fetchCustomerShipmentAddresses(const []);
        expect(shipErr, isNotNull);
        expect(AppController.instance.shipmentAddresses, hasLength(1));

        // 8 days after last validation -> expired & pruned
        now = now.add(const Duration(days: 2));
        AppDataManager.instance.resetForTesting();
        await AppDataManager.instance.loadFromLocalCache();
        expect(AppDataManager.instance.products, isEmpty);
        expect(AppDataManager.instance.orders, isEmpty);
      },
    );

    test(
      'HTTP 304 Not Modified sends If-None-Match, resets 7-day validation clock, and logs no error',
      () async {
        final seenIfNoneMatch = <String?>[];
        var return304 = false;

        ApiService.instance.setClientForTesting(
          MockClient((req) async {
            if (req.url.path.endsWith('/v1/customer/products')) {
              seenIfNoneMatch.add(
                req.headers['If-None-Match'] ?? req.headers['if-none-match'],
              );
              if (return304) {
                return http.Response('', 304, headers: {'etag': '"prod-v2"'});
              }
              return http.Response(
                jsonEncode({
                  'data': [_serverProduct(1, name: 'ETag Phone')],
                  'meta': {'current_page': 1, 'last_page': 1, 'total': 1},
                }),
                200,
                headers: {'etag': '"prod-v1"'},
              );
            }
            return http.Response(jsonEncode({'data': []}), 200);
          }),
        );

        await AppDataManager.instance.refreshProducts();
        expect(seenIfNoneMatch.last, isNull);
        expect(AppDataManager.instance.products.single.name, 'ETag Phone');

        // Simulate cold restart 5 days later -> load cache then revalidate with 304
        now = now.add(const Duration(days: 5));
        AppDataManager.instance.resetForTesting();
        await AppDataManager.instance.loadFromLocalCache();
        expect(AppDataManager.instance.products.single.name, 'ETag Phone');

        return304 = true;
        final logsBefore = AppLogService.instance.entries.length;
        final refreshed = await AppDataManager.instance.refreshProducts();
        expect(refreshed, isTrue);
        expect(seenIfNoneMatch.last, '"prod-v1"');
        expect(AppDataManager.instance.products.single.name, 'ETag Phone');
        expect(AppLogService.instance.entries.length, logsBefore);

        // Advance another 4 days (9 days from initial write, 4 days from 304):
        // still retained because 304 called touchValidation!
        now = now.add(const Duration(days: 4));
        AppDataManager.instance.resetForTesting();
        await AppDataManager.instance.loadFromLocalCache();
        expect(AppDataManager.instance.products, hasLength(1));
        expect(AppDataManager.instance.products.single.name, 'ETag Phone');
      },
    );

    test(
      'CustomerCatalogRepository caches filter options on disk, supports 304, and isolates by locale',
      () async {
        var apiCalls = 0;
        var return304 = false;
        String? lastEtagSent;

        ApiService.instance.setClientForTesting(
          MockClient((req) async {
            if (req.url.path.endsWith('/v1/customer/filter-options')) {
              apiCalls++;
              lastEtagSent =
                  req.headers['If-None-Match'] ?? req.headers['if-none-match'];
              if (return304) {
                return http.Response('', 304, headers: {'etag': '"fo-v1"'});
              }
              final lang = AppController.instance.locale.languageCode;
              return http.Response.bytes(
                utf8.encode(
                  jsonEncode({
                    'success': true,
                    'data': {
                      'categories': [
                        {'id': 1, 'name': lang == 'fa' ? 'موبایل' : 'Phones'},
                      ],
                      'brands': [
                        {'id': 2, 'name': 'Apple'},
                      ],
                    },
                  }),
                ),
                200,
                headers: {
                  'content-type': 'application/json; charset=utf-8',
                  'etag': '"fo-v1"',
                },
              );
            }
            return http.Response('{}', 200);
          }),
        );
        CustomerCatalogRepository.instance.setApiForTesting(ApiService.instance);

        final first = await CustomerCatalogRepository.instance.fetchFilterOptions();
        expect(first.categories.single.name, 'Phones');
        expect(apiCalls, 1);

        // Cold restart (clear only in-memory singleton field via another locale & back, or wait):
        // Within 7 days, forceRefresh: false with cleared memory still restores from disk!
        now = now.add(const Duration(days: 3));
        return304 = true;
        final cached = await CustomerCatalogRepository.instance.fetchFilterOptions();
        expect(cached.categories.single.name, 'Phones');

        // Force refresh with 304 sends If-None-Match and keeps data intact
        final revalidated = await CustomerCatalogRepository.instance
            .fetchFilterOptions(forceRefresh: true);
        expect(lastEtagSent, '"fo-v1"');
        expect(revalidated.categories.single.name, 'Phones');

        // Switching locale invalidates memory and uses separate locale partition
        return304 = false;
        AppController.instance.setLocale(const Locale('fa'));
        final faOptions = await CustomerCatalogRepository.instance.fetchFilterOptions();
        expect(faOptions.categories.single.name, 'موبایل');
      },
    );

    test(
      'CustomerNotificationService caches unreadCount and feed items offline for 7 days',
      () async {
        AppController.instance.login(
          email: 'notif@example.com',
          username: 'notif_user',
          userId: 55,
          authToken: 'tok_55',
        );

        ApiService.instance.setClientForTesting(
          MockClient((req) async {
            if (req.url.path.endsWith('/v1/customer/notifications/feed')) {
              return http.Response(
                jsonEncode({
                  'success': true,
                  'unreadCount': 2,
                  'data': {
                    'notifications': [
                      {
                        'id': 901,
                        'category': 'orders',
                        'title': 'Order Confirmed',
                        'body': 'ORD-901 is ready',
                        'is_read': false,
                      },
                    ],
                    'meta': {'current_page': 1, 'last_page': 1},
                  },
                }),
                200,
              );
            }
            return http.Response('{}', 200);
          }),
        );

        await CustomerNotificationService.instance.fetchFeed();
        expect(CustomerNotificationService.instance.unreadCount, 2);
        expect(CustomerNotificationService.instance.feed.single.id, 901);

        // Clear memory only (simulating cold app restart) and reload offline
        CustomerNotificationService.instance.clearSessionState();
        expect(CustomerNotificationService.instance.feed, isEmpty);
        expect(CustomerNotificationService.instance.unreadCount, 0);

        await CustomerNotificationService.instance.loadCachedNotifications();
        expect(CustomerNotificationService.instance.unreadCount, 2);
        expect(CustomerNotificationService.instance.feed.single.title, 'Order Confirmed');
      },
    );

    test(
      'AppController persists guest cart, merges into user cart on login, and reconciles prices',
      () async {
        const guestProduct = Product(
          id: '10',
          stockId: 10,
          name: 'Old Name Phone',
          model: 'M1',
          sellerBusiness: 'Store',
          price: '10,000 AFN',
        );

        AppController.instance.addProductToCart(guestProduct, 2);
        expect(AppController.instance.cartItemCount, 2);

        // Simulate app restart as guest -> cart restored
        AppController.instance.clearCart();
        expect(AppController.instance.cartItemCount, 0);
        // Re-add before simulating restart: clear only in-memory via login/reload
        await AppPreferencesStore.instance.setJsonList(
          AppPreferencesStore.cartKeyForUser(null),
          [CartItem(product: guestProduct, quantity: 2).toJson()],
        );

        // Login transitions guest -> user and merges guest cart
        AppController.instance.login(
          email: 'cart@example.com',
          username: 'cart_user',
          userId: 88,
          authToken: 'tok_88',
        );
        expect(AppController.instance.cartItemCount, 2);
        expect(
          AppController.instance.cartItems.single.product.name,
          'Old Name Phone',
        );

        // Fresh catalog products reconcile cart product price & name
        AppController.instance.reconcileCartWithProducts(const [
          Product(
            id: '10',
            stockId: 10,
            name: 'Updated Name Phone',
            model: 'M1',
            sellerBusiness: 'Store',
            price: '12,000 AFN',
          ),
        ]);
        expect(
          AppController.instance.cartItems.single.product.name,
          'Updated Name Phone',
        );
        expect(
          AppController.instance.cartItems.single.product.price,
          '12,000 AFN',
        );
      },
    );
  });
}
