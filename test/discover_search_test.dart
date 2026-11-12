import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:layatanahi_mobile/components/variant_search_card.dart';
import 'package:layatanahi_mobile/layouts/discover_layout.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/discover_search_service.dart';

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

    test('searchVariants queries /v1/customer/discover/search and parses distinct variants', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, equals('/api/v1/customer/discover/search'));
        expect(request.url.queryParameters['search'], equals('apple'));
        expect(request.url.queryParameters['page'], equals('1'));
        expect(request.url.queryParameters['sort'], equals('price_asc'));
        expect(request.url.queryParameters['available'], equals('true'));

        final responseBody = {
          'status': 'success',
          'data': {
            'current_page': 1,
            'data': [
              {
                'id': 'MTE',
                'raw_id': 11,
                'product_id': 'MTA',
                'title': 'iPhone 15 Pro Max',
                'brand': {'id': 1, 'name': 'Apple'},
                'primary_photo': 'https://example.com/iphone.jpg',
                'starting_price': 95000,
                'max_price': 99000,
                'currency': 'AFN',
                'stocks_count': 2,
                'total_quantity': 8,
                'attributes': [
                  {'attribute': 'Color', 'value': 'Natural Titanium'},
                  {'attribute': 'Storage', 'value': '256GB'},
                ],
              }
            ],
            'total': 3,
            'per_page': 20,
          }
        };

        return http.Response(jsonEncode(responseBody), 200, headers: {
          'content-type': 'application/json',
        });
      });

      ApiService.instance.setClientForTesting(mockClient);

      final result = await DiscoverSearchService.instance.searchVariants(
        query: 'apple',
        sort: 'price_asc',
        available: true,
      );

      expect(result.success, isTrue);
      expect(result.items.length, equals(1));
      expect(result.total, equals(3));
      expect(result.hasMore, isFalse);

      final variant = result.items.first;
      expect(variant.id, equals('MTE'));
      expect(variant.rawId, equals(11));
      expect(variant.productId, equals('MTA'));
      expect(variant.title, equals('iPhone 15 Pro Max'));
      expect(variant.brandName, equals('Apple'));
      expect(variant.primaryPhoto, equals('https://example.com/iphone.jpg'));
      expect(variant.startingPrice, equals(95000));
      expect(variant.maxPrice, equals(99000));
      expect(variant.currency, equals('AFN'));
      expect(variant.stocksCount, equals(2));
      expect(variant.totalQuantity, equals(8));
      expect(variant.attributes.length, equals(2));
      expect(variant.attributes.first.name, equals('Color'));
    });

    test('searchVariants falls back to legacy /v1/customer/search when discover route fails', () async {
      int callCount = 0;
      final mockClient = MockClient((request) async {
        callCount++;
        if (request.url.path.endsWith('/discover/search')) {
          return http.Response(jsonEncode({'message': 'Not Found'}), 404);
        }
        expect(request.url.path, equals('/api/v1/customer/search'));
        expect(request.url.queryParameters['q'], equals('apple'));
        return http.Response(
          jsonEncode({
            'success': true,
            'data': [
              {
                'id': 5,
                'stock_id': 5,
                'product_name': 'Apple Watch Series 9',
                'brand_name': 'Apple',
                'unit_price': 42000,
                'currency_code': 'AFN',
                'available_quantity': 4,
              }
            ],
            'meta': {'current_page': 1, 'last_page': 1, 'total': 1}
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      ApiService.instance.setClientForTesting(mockClient);

      final result = await DiscoverSearchService.instance.searchVariants(query: 'apple');

      expect(callCount, equals(2));
      expect(result.success, isTrue);
      expect(result.items.length, equals(1));
      expect(result.items.first.title, equals('Apple Watch Series 9'));
      expect(result.items.first.brandName, equals('Apple'));
    });

    test('fetchVariantDetails queries the variant endpoint and parses available sellers', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, equals('/api/v1/customer/variants/MTE'));

        final responseBody = {
          'status': 'success',
          'data': {
            'id': 'MTE',
            'raw_id': 11,
            'title': 'iPhone 15 Pro Max',
            'brand': {'id': 1, 'name': 'Apple'},
            'photos': [
              'https://example.com/img1.jpg',
              'https://example.com/img2.jpg',
            ],
            'specifications': [
              {'name': 'Color', 'value': 'Natural Titanium'},
              {'name': 'Storage', 'value': '256GB'},
            ],
            'reviews': {'average_rating': 4.8, 'total_reviews': 12},
            'available_stocks': [
              {
                'stock_id': 'Mg',
                'raw_stock_id': 2,
                'store_name': 'Apple Official Store Kabul',
                'store_logo': 'https://example.com/logo1.png',
                'branch_name': 'City Walk Branch',
                'unit_price': 95000,
                'currency': 'AFN',
                'available_quantity': 5,
              },
              {
                'stock_id': 'NQ',
                'raw_stock_id': 5,
                'store_name': 'Kabul Tech Plaza',
                'branch_name': 'Shar-e-Naw Branch',
                'unit_price': 96500,
                'currency': 'AFN',
                'available_quantity': 3,
              },
            ],
          }
        };

        return http.Response(jsonEncode(responseBody), 200, headers: {
          'content-type': 'application/json',
        });
      });

      ApiService.instance.setClientForTesting(mockClient);

      final result = await DiscoverSearchService.instance.fetchVariantDetails('MTE');

      expect(result.success, isTrue);
      final details = result.details!;
      expect(details.title, equals('iPhone 15 Pro Max'));
      expect(details.brandName, equals('Apple'));
      expect(details.photos.length, equals(2));
      expect(details.specifications.length, equals(2));
      expect(details.reviews.averageRating, equals(4.8));
      expect(details.reviews.totalReviews, equals(12));
      expect(details.availableStocks.length, equals(2));
      expect(details.availableStocks.first.stockId, equals('Mg'));
      expect(details.availableStocks.first.rawStockId, equals(2));
      expect(details.availableStocks.first.storeName, equals('Apple Official Store Kabul'));
      expect(details.availableStocks.first.branchName, equals('City Walk Branch'));
      expect(details.availableStocks.first.unitPrice, equals(95000));
      expect(details.availableStocks.first.availableQuantity, equals(5));
      expect(details.availableStocks.last.storeName, equals('Kabul Tech Plaza'));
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
          'status': 'success',
          'data': {
            'current_page': 1,
            'last_page': 1,
            'per_page': 20,
            'total': 1,
            'data': [
              {
                'id': 'MTAx',
                'raw_id': 101,
                'title': 'Dell XPS 15 Laptop',
                'brand': {'id': 7, 'name': 'Dell'},
                'primary_photo': 'https://example.com/dell.jpg',
                'starting_price': 120000,
                'max_price': 125000,
                'currency': 'AFN',
                'stocks_count': 2,
                'total_quantity': 5,
                'attributes': [
                  {'attribute': 'RAM', 'value': '16GB'},
                  {'attribute': 'Storage', 'value': '512GB'},
                ],
              }
            ],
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
      expect(find.byType(VariantSearchCard), findsOneWidget);
      expect(find.text('Dell XPS 15 Laptop'), findsOneWidget);

      // Tapping Clear Search restores default feed
      await tester.tap(find.text('Clear Search'));
      await tester.pumpAndSettle();

      expect(find.text('Popular Topics'), findsOneWidget);
      expect(find.byType(VariantSearchCard), findsNothing);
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
              'status': 'success',
              'data': {
                'current_page': 1,
                'last_page': 1,
                'total': 1,
                'data': [
                  {
                    'id': 'MTA=',
                    'raw_id': 10,
                    'title': 'Apple AirPods Pro',
                    'brand': {'id': 1, 'name': 'Apple'},
                    'starting_price': 15000,
                    'currency': 'AFN',
                    'stocks_count': 1,
                    'total_quantity': 3,
                  }
                ],
              }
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
      expect(find.byType(VariantSearchCard), findsOneWidget);
    });

    testWidgets('Tapping a popular topic chip searches for that topic', (tester) async {
      String? searchedQuery;
      final mockClient = MockClient((request) async {
        searchedQuery = request.url.queryParameters['search'];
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
