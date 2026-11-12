import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:layatanahi_mobile/layouts/discover_layout.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/discover_search_service.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('DiscoverSearchService Tests', () {
    late http.Client defaultClient;

    setUp(() {
      defaultClient = http.Client();
      ApiConfig.setCustomBaseUrl('http://localhost:8000/api');
    });

    tearDown(() {
      ApiService.instance.setClientForTesting(defaultClient);
      ApiConfig.setCustomBaseUrl(null);
    });

    test('searchProducts queries /v1/customer/search with full filters and parses products', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, equals('/api/v1/customer/search'));
        expect(request.url.queryParameters['q'], equals('Galaxy'));
        expect(request.url.queryParameters['brand_id'], equals('1'));
        expect(request.url.queryParameters['category_id'], equals('4'));
        expect(request.url.queryParameters['min_price'], equals('10000.0'));
        expect(request.url.queryParameters['max_price'], equals('80000.0'));
        expect(request.url.queryParameters['sort'], equals('price_asc'));
        expect(request.url.queryParameters['available'], equals('true'));
        expect(request.url.queryParameters['page'], equals('1'));

        final responseBody = {
          'success': true,
          'data': [
            {
              'id': 2,
              'stock_id': 2,
              'encoded_stock_id': 'Mg',
              'canonical_slug': 'samsong-samsong-glksy-s24-aoltra-sm-s928b-256-blk',
              'product_name': 'سامسونگ گلکسی S24 اولترا',
              'brand_name': 'سامسونگ',
              'unit_price': 75000,
              'currency_code': 'AFN',
              'currency_symbol': '؋',
              'available_quantity': 7,
              'product_variant_model': 'SM-S928B-256-BLK',
              'sku': 'SGS24U-256-BLK',
              'image_path': 'https://images.unsplash.com/sample.jpg',
              'business_name': 'لایتناهی',
              'business_branch_name': 'فروشگاه لایتناهی - داودزی، کابل',
            }
          ],
          'meta': {
            'current_page': 1,
            'last_page': 1,
            'per_page': 20,
            'total': 1,
          }
        };

        return http.Response(jsonEncode(responseBody), 200, headers: {
          'content-type': 'application/json',
        });
      });

      ApiService.instance.setClientForTesting(mockClient);

      final result = await DiscoverSearchService.instance.searchProducts(
        query: 'Galaxy',
        brandId: 1,
        categoryId: 4,
        minPrice: 10000,
        maxPrice: 80000,
        sort: 'price_asc',
        available: true,
        page: 1,
      );

      expect(result.success, isTrue);
      expect(result.products.length, equals(1));
      expect(result.products.first.name, equals('سامسونگ گلکسی S24 اولترا'));
      expect(result.products.first.stockId, equals(2));
      expect(result.products.first.encodedStockId, equals('Mg'));
      expect(result.total, equals(1));
      expect(result.hasMore, isFalse);
    });

    test('fetchSuggestions queries /v1/customer/search/suggestions and parses products, brands, categories', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, equals('/api/v1/customer/search/suggestions'));
        expect(request.url.queryParameters['q'], equals('app'));

        final responseBody = {
          'success': true,
          'data': {
            'query': 'app',
            'products': [
              {
                'stock_id': 1,
                'encoded_stock_id': 'MQ',
                'product_name': 'آیفون ۱۵ پرو مکس',
                'brand_name': 'اپل',
                'price': 85000,
                'currency_symbol': '؋',
                'image': 'https://images.unsplash.com/iphone.jpg',
                'canonical_slug': 'apl-ayfon-pro-mks-a2849-256-blk',
              }
            ],
            'brands': [
              {
                'id': 1,
                'name': 'اپل',
                'image': 'apple.jpg',
              }
            ],
            'categories': [
              {
                'id': 10,
                'name': 'لوازم خانگی',
                'image': 'https://images.unsplash.com/appliances.jpg',
              }
            ]
          }
        };

        return http.Response(jsonEncode(responseBody), 200, headers: {
          'content-type': 'application/json',
        });
      });

      ApiService.instance.setClientForTesting(mockClient);

      final suggestions = await DiscoverSearchService.instance.fetchSuggestions('app');

      expect(suggestions.success, isTrue);
      expect(suggestions.isNotEmpty, isTrue);
      expect(suggestions.products.length, equals(1));
      expect(suggestions.products.first.name, equals('آیفون ۱۵ پرو مکس'));
      expect(suggestions.products.first.stockId, equals(1));
      expect(suggestions.brands.length, equals(1));
      expect(suggestions.brands.first.name, equals('اپل'));
      expect(suggestions.categories.length, equals(1));
      expect(suggestions.categories.first.title, equals('لوازم خانگی'));
    });

    test('fetchSuggestions returns empty result immediately on empty query without network call', () async {
      int requestCount = 0;
      final mockClient = MockClient((request) async {
        requestCount++;
        return http.Response('{}', 200);
      });

      ApiService.instance.setClientForTesting(mockClient);

      final suggestions = await DiscoverSearchService.instance.fetchSuggestions('   ');
      expect(suggestions.isEmpty, isTrue);
      expect(requestCount, equals(0));
    });
  });

  group('DiscoverLayout Widget Tests', () {
    testWidgets('Renders search bar and popular topics on initial load', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: DiscoverLayout(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SearchBar), findsOneWidget);
      expect(find.text('Popular Topics'), findsOneWidget);
      expect(find.text('Trending'), findsOneWidget);
      expect(find.text('Technology'), findsOneWidget);
      expect(find.text('Top Rated Tech Deals'), findsOneWidget);
    });

    testWidgets('Submitting search displays results and filter chips', (tester) async {
      final mockClient = MockClient((request) async {
        final responseBody = {
          'success': true,
          'data': [
            {
              'id': 101,
              'stock_id': 101,
              'encoded_stock_id': 'MTAx',
              'product_name': 'Dell XPS 15 Laptop',
              'brand_name': 'Dell',
              'unit_price': 120000,
              'currency_code': 'AFN',
              'available_quantity': 5,
              'business_name': 'Layatanahi Store',
              'business_branch_name': 'Main Branch',
            }
          ],
          'meta': {
            'current_page': 1,
            'last_page': 1,
            'per_page': 20,
            'total': 1,
          }
        };

        return http.Response(jsonEncode(responseBody), 200, headers: {
          'content-type': 'application/json',
        });
      });

      ApiService.instance.setClientForTesting(mockClient);

      await tester.pumpWidget(
        const MaterialApp(
          home: DiscoverLayout(),
        ),
      );
      await tester.pumpAndSettle();

      // Enter query and submit
      final searchBarFinder = find.byType(SearchBar);
      await tester.enterText(searchBarFinder, 'Dell');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();

      // Filter chips and results shown
      expect(find.text('Results for "Dell"'), findsOneWidget);
      expect(find.text('In Stock Only'), findsOneWidget);
      expect(find.text('Clear Search'), findsOneWidget);
      expect(find.byType(ProductCard), findsOneWidget);
      expect(find.text('Dell XPS 15 Laptop'), findsOneWidget);

      // Tapping Clear Search restores default feed
      await tester.tap(find.text('Clear Search'));
      await tester.pumpAndSettle();

      expect(find.text('Popular Topics'), findsOneWidget);
      expect(find.byType(ProductCard), findsNothing);
    });

    testWidgets('Live suggestions appear while typing and tapping search tile executes search', (tester) async {
      final mockClient = MockClient((request) async {
        if (request.url.path.contains('/suggestions')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'query': 'app',
                'products': [
                  {
                    'stock_id': 10,
                    'encoded_stock_id': 'MTA=',
                    'product_name': 'Apple AirPods Pro',
                    'brand_name': 'Apple',
                    'price': 15000,
                    'currency_symbol': '؋',
                    'image': 'https://images.unsplash.com/airpods.jpg',
                  }
                ],
                'brands': [
                  {'id': 1, 'name': 'Apple', 'image': 'apple.jpg'}
                ],
                'categories': [
                  {'id': 2, 'name': 'Audio', 'image': 'audio.jpg'}
                ]
              }
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        } else {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': [
                {
                  'id': 10,
                  'stock_id': 10,
                  'product_name': 'Apple AirPods Pro',
                  'brand_name': 'Apple',
                  'unit_price': 15000,
                  'currency_code': 'AFN',
                  'available_quantity': 3,
                }
              ],
              'meta': {'current_page': 1, 'last_page': 1, 'total': 1}
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
      });

      ApiService.instance.setClientForTesting(mockClient);

      await tester.pumpWidget(
        const MaterialApp(
          home: DiscoverLayout(),
        ),
      );
      await tester.pumpAndSettle();

      // Type "app"
      final searchBarFinder = find.byType(SearchBar);
      await tester.enterText(searchBarFinder, 'app');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump();

      // Suggestions dropdown items appear
      expect(find.text('Search for "app"'), findsOneWidget);
      expect(find.text('PRODUCTS'), findsOneWidget);
      expect(find.text('Apple AirPods Pro'), findsOneWidget);
      expect(find.text('BRANDS'), findsOneWidget);
      expect(find.text('Apple'), findsOneWidget);
      expect(find.text('CATEGORIES'), findsOneWidget);
      expect(find.text('Audio'), findsOneWidget);

      // Tapping "Search for 'app'" executes full search
      await tester.tap(find.text('Search for "app"'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();

      expect(find.text('Results for "app"'), findsOneWidget);
      expect(find.byType(ProductCard), findsOneWidget);
    });

    testWidgets('Tapping a popular topic chip searches for that topic', (tester) async {
      String? searchedQuery;
      final mockClient = MockClient((request) async {
        searchedQuery = request.url.queryParameters['q'];
        return http.Response(
          jsonEncode({
            'success': true,
            'data': [],
            'meta': {'current_page': 1, 'last_page': 1, 'total': 0}
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      ApiService.instance.setClientForTesting(mockClient);

      await tester.pumpWidget(
        const MaterialApp(
          home: DiscoverLayout(),
        ),
      );
      await tester.pumpAndSettle();

      // Tap "Technology" chip
      await tester.tap(find.text('Technology'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();

      expect(searchedQuery, equals('Technology'));
      expect(find.text('Results for "Technology"'), findsOneWidget);
      expect(find.text('No products found for "Technology"'), findsOneWidget);
    });
  });
}
