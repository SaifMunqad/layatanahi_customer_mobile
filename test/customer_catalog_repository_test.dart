import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:layatanahi_mobile/components/business_card.dart';
import 'package:layatanahi_mobile/components/category_card.dart';
import 'package:layatanahi_mobile/components/variant_search_card.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/business_branch_page.dart';
import 'package:layatanahi_mobile/layouts/business_detail_page.dart';
import 'package:layatanahi_mobile/layouts/category_products_page.dart';
import 'package:layatanahi_mobile/layouts/product_detail_page.dart';
import 'package:layatanahi_mobile/layouts/variant_details_page.dart';
import 'package:layatanahi_mobile/models/catalog.dart';
import 'package:layatanahi_mobile/models/product_query_params.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/services/customer_catalog_repository.dart';
import 'package:layatanahi_mobile/services/discover_search_service.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

class _MockHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _MockHttpClient();
}

class _MockHttpClient extends Fake implements HttpClient {
  @override
  bool autoUncompress = false;
  @override
  Duration? connectionTimeout;
  @override
  Duration idleTimeout = const Duration(seconds: 15);
  @override
  int? maxConnectionsPerHost;
  @override
  String? userAgent;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _MockHttpClientRequest();
}

class _MockHttpClientRequest extends Fake implements HttpClientRequest {
  @override
  final HttpHeaders headers = _MockHttpHeaders();

  @override
  Future<HttpClientResponse> close() async => _MockHttpClientResponse();
}

class _MockHttpHeaders extends Fake implements HttpHeaders {
  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) {}
  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {}
}

class _MockHttpClientResponse extends Fake implements HttpClientResponse {
  static final _kTransparentImage = <int>[
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, 0x49,
    0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, 0x08, 0x06,
    0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44,
    0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00, 0x05, 0x00, 0x01, 0x0D,
    0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE, 0x42,
    0x60, 0x82,
  ];

  @override
  int get statusCode => 200;
  @override
  int get contentLength => _kTransparentImage.length;
  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.value(_kTransparentImage).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }
}

Widget _wrapTestApp(Widget home) {
  return MaterialApp(
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: const [Locale('en'), Locale('fa'), Locale('ps')],
    locale: const Locale('en'),
    home: home,
  );
}

Map<String, dynamic> _stockItemJson(
  int id, {
  String name = 'Galaxy S24',
  String businessName = 'Kabul Tech',
  String branchName = 'Shahr-e-Naw Branch',
  num unitPrice = 52000,
}) => {
  'id': id,
  'stock_id': id,
  'encoded_stock_id': 'stk_$id',
  'product_variant_id': 18 + id,
  'product_name': name,
  'brand_name': 'Samsung',
  'category_name': 'Smartphones',
  'unit_price': unitPrice,
  'compare_unit_price': null,
  'currency_code': 'AFN',
  'currency_symbol': '؋',
  'available_quantity': 7,
  'image_path': 'photos/2025/02/phone_$id.webp',
  'business_id': 9,
  'business_name': businessName,
  'business_branch_name': branchName,
  'canonical_slug': 'samsung-galaxy-s24-$id',
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    HttpOverrides.global = _MockHttpOverrides();
  });

  group('Relative Image URL Resolution & Model Parsing', () {
    test('ApiConfig resolves relative, slash-prefixed, and absolute URLs', () {
      expect(
        ApiConfig.resolvePublicUrl('photos/2025/01/example.webp'),
        equals('${ApiConfig.serverOrigin}/photos/2025/01/example.webp'),
      );
      expect(
        ApiConfig.resolvePublicUrl('/storage/media/item.png'),
        equals('${ApiConfig.serverOrigin}/storage/media/item.png'),
      );
      expect(
        ApiConfig.resolvePublicUrl('///storage/media/item.png'),
        equals('${ApiConfig.serverOrigin}/storage/media/item.png'),
      );
      expect(
        ApiConfig.resolvePublicUrl('//cdn.example.com/img.webp'),
        equals('https://cdn.example.com/img.webp'),
      );
      expect(
        ApiConfig.resolvePublicUrl('https://cdn.example.com/img.webp'),
        equals('https://cdn.example.com/img.webp'),
      );
      expect(ApiConfig.resolveImageUrl(''), isNull);
      expect(ApiConfig.resolveImageUrl('null'), isNull);
      expect(ApiConfig.resolveImageUrl(null), isNull);
    });

    test('Catalog models resolve relative paths cleanly', () {
      final category = CategoryItem.fromServerJson({
        'id': 12,
        'name': 'Smartphones',
        'image': 'photos/2025/01/example.webp',
      });
      expect(
        category.imageUrl,
        equals('${ApiConfig.serverOrigin}/photos/2025/01/example.webp'),
      );

      final business = BusinessItem.fromServerJson({
        'id': 9,
        'name': 'Kabul Tech',
        'image': 'photos/2025/01/logo.webp',
        'branches': [
          {
            'id': 21,
            'name': 'Shahr-e-Naw Branch',
            'address': 'Street 4',
            'phone': '+93700000001',
            'city': 'Kabul',
            'is_main': true,
          },
        ],
      });
      expect(
        business.logoUrl,
        equals('${ApiConfig.serverOrigin}/photos/2025/01/logo.webp'),
      );
      expect(business.branches.length, equals(1));
      expect(business.branches.first.isMain, isTrue);

      final product = Product.fromServerJson(_stockItemJson(45));
      expect(
        product.imageUrl,
        equals('${ApiConfig.serverOrigin}/photos/2025/02/phone_45.webp'),
      );
      expect(product.branchName, equals('Shahr-e-Naw Branch'));
      expect(product.stockId, equals(45));

      final variant = VariantSearchResult.fromJson({
        'variant_id': 18,
        'product_name': 'Galaxy S24 Variant',
        'min_price': 51000,
        'max_price': 54000,
        'stocks_count': 3,
        'images': ['photos/2025/02/variant_1.webp'],
      });
      expect(variant.id, equals('18'));
      expect(variant.startingPrice, equals(51000));
      expect(
        variant.primaryPhoto,
        equals('${ApiConfig.serverOrigin}/photos/2025/02/variant_1.webp'),
      );

      final stock = AvailableStock.fromJson({
        'stock_id': 45,
        'business_name': 'Kabul Tech',
        'business_branch_name': 'Shahr-e-Naw Branch',
        'business_image': 'photos/2025/01/logo.webp',
        'image_path': 'photos/2025/02/phone.webp',
        'unit_price': 52000,
        'available_quantity': 7,
      });
      expect(
        stock.storeLogo,
        equals('${ApiConfig.serverOrigin}/photos/2025/01/logo.webp'),
      );
      expect(
        stock.imageUrl,
        equals('${ApiConfig.serverOrigin}/photos/2025/02/phone.webp'),
      );
    });
  });

  group('ProductQueryParams & CustomerCatalogRepository', () {
    late http.Client defaultClient;

    setUp(() {
      defaultClient = http.Client();
      CustomerCatalogRepository.instance.clearFilterOptionsCache();
    });

    tearDown(() {
      ApiService.instance.setClientForTesting(defaultClient);
      CustomerCatalogRepository.instance.setApiForTesting(ApiService.instance);
    });

    test('toQueryParameters clamps per_page and formats filters accurately', () {
      const params = ProductQueryParams(
        page: 2,
        perPage: 100,
        categoryId: 12,
        businessId: 9,
        businessBranchId: 21,
        brandId: 4,
        minPrice: 1000,
        maxPrice: 55000,
        sort: ProductSortOption.priceAsc,
        available: true,
        search: '  galaxy  ',
      );
      final map = params.toQueryParameters();
      expect(map['page'], equals(2));
      expect(map['per_page'], equals(50));
      expect(map['category_id'], equals(12));
      expect(map['business_id'], equals(9));
      expect(map['business_branch_id'], equals(21));
      expect(map['brand_id'], equals(4));
      expect(map['min_price'], equals(1000));
      expect(map['max_price'], equals(55000));
      expect(map['sort'], equals('price_asc'));
      expect(map['available'], equals('1'));
      expect(map['search'], equals('galaxy'));
    });

    test(
      'fetchProducts handles browse mode vs scout_variants search mode',
      () async {
        final mockClient = MockClient((request) async {
          expect(request.url.path, equals('/api/v1/customer/products'));
          final search = request.url.queryParameters['search'];
          if (search != null && search.isNotEmpty) {
            return http.Response(
              jsonEncode({
                'success': true,
                'search_mode': 'scout_variants',
                'data': [
                  {
                    'variant_id': 18,
                    'product_name': 'Galaxy S24',
                    'brand_name': 'Samsung',
                    'min_price': 51000,
                    'max_price': 53500,
                    'stocks_count': 2,
                    'image': 'photos/2025/02/variant.webp',
                  },
                ],
                'meta': {
                  'current_page': 1,
                  'last_page': 1,
                  'per_page': 20,
                  'total': 1,
                },
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }

          return http.Response(
            jsonEncode({
              'success': true,
              'data': [_stockItemJson(45)],
              'meta': {
                'current_page': 1,
                'last_page': 2,
                'per_page': 20,
                'total': 25,
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        });

        ApiService.instance.setClientForTesting(mockClient);
        CustomerCatalogRepository.instance.setApiForTesting(
          ApiService.instance,
        );

        final browsePage = await CustomerCatalogRepository.instance
            .fetchProducts(const ProductQueryParams(categoryId: 12));
        expect(browsePage.success, isTrue);
        expect(browsePage.isVariantSearchMode, isFalse);
        expect(browsePage.hasMore, isTrue);
        expect(browsePage.products.length, equals(1));
        expect(browsePage.products.first.stockId, equals(45));

        final searchPage = await CustomerCatalogRepository.instance
            .fetchProducts(
              const ProductQueryParams(categoryId: 12, search: 'Galaxy'),
            );
        expect(searchPage.success, isTrue);
        expect(searchPage.isVariantSearchMode, isTrue);
        expect(searchPage.variants.length, equals(1));
        expect(searchPage.variants.first.id, equals('18'));
        expect(searchPage.variants.first.startingPrice, equals(51000));
      },
    );

    test('fetchFilterOptions caches category & brand options for session', () async {
      var calls = 0;
      final mockClient = MockClient((request) async {
        expect(request.url.path, equals('/api/v1/customer/filter-options'));
        calls++;
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'categories': [
                {'id': 12, 'name': 'Smartphones'},
              ],
              'brands': [
                {'id': 3, 'name': 'Samsung'},
              ],
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      ApiService.instance.setClientForTesting(mockClient);
      CustomerCatalogRepository.instance.setApiForTesting(ApiService.instance);

      final first = await CustomerCatalogRepository.instance
          .fetchFilterOptions();
      final second = await CustomerCatalogRepository.instance
          .fetchFilterOptions();
      expect(first.categories.single.name, equals('Smartphones'));
      expect(second.brands.single.name, equals('Samsung'));
      expect(calls, equals(1));

      await CustomerCatalogRepository.instance.fetchFilterOptions(
        forceRefresh: true,
      );
      expect(calls, equals(2));
    });

    test(
      'AppDataManager.fetchBusinessDetail does not call non-existent /businesses/{id} or /branches',
      () async {
        final requestedPaths = <String>[];
        final mockClient = MockClient((request) async {
          requestedPaths.add(request.url.path);
          return http.Response(
            jsonEncode({
              'success': true,
              'data': [
                {
                  'id': 9,
                  'name': 'Kabul Tech',
                  'image': 'photos/2025/01/logo.webp',
                  'branches': [
                    {
                      'id': 21,
                      'name': 'Shahr-e-Naw Branch',
                      'address': 'Street 4',
                      'phone': '+93700000001',
                      'city': 'Kabul',
                      'is_main': true,
                    },
                  ],
                },
              ],
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        });

        ApiService.instance.setClientForTesting(mockClient);
        AppDataManager.instance.resetForTesting();

        const initial = BusinessItem(
          id: '9',
          name: 'Kabul Tech',
          category: 'Official Merchant',
          address: 'Kabul',
          city: 'Kabul',
          icon: Icons.storefront,
          website: '',
          phone: '',
          whatsapp: '',
          description: '',
          branches: [],
        );

        final resolved = await AppDataManager.instance.fetchBusinessDetail(
          initial,
        );
        expect(resolved.branches.length, equals(1));
        expect(resolved.branches.first.id, equals('21'));
        expect(requestedPaths, equals(['/api/v1/customer/businesses']));
      },
    );
  });

  group('Category, Business & Branch Screen Flows', () {
    late http.Client defaultClient;

    setUp(() {
      defaultClient = http.Client();
      AppDataManager.instance.resetForTesting();
    });

    tearDown(() {
      ApiService.instance.setClientForTesting(defaultClient);
      CustomerCatalogRepository.instance.setApiForTesting(ApiService.instance);
      DiscoverSearchService.instance.setApiForTesting(ApiService.instance);
    });

    testWidgets(
      'CategoryProductsPage loads ?category_id=12, paginates, switches to scout_variants on search, and routes details correctly',
      (tester) async {
        final requestedUrls = <Uri>[];
        final mockClient = MockClient((request) async {
          requestedUrls.add(request.url);
          if (request.url.path == '/api/v1/customer/products') {
            final page = int.parse(request.url.queryParameters['page'] ?? '1');
            final search = request.url.queryParameters['search'];
            if (search == 'Galaxy') {
              return http.Response(
                jsonEncode({
                  'success': true,
                  'search_mode': 'scout_variants',
                  'data': [
                    {
                      'variant_id': 18,
                      'product_name': 'Galaxy S24 Search Variant',
                      'brand_name': 'Samsung',
                      'min_price': 51000,
                      'stocks_count': 2,
                      'image': 'photos/2025/02/variant.webp',
                    },
                  ],
                  'meta': {
                    'current_page': 1,
                    'last_page': 1,
                    'per_page': 20,
                    'total': 1,
                  },
                }),
                200,
                headers: {'content-type': 'application/json'},
              );
            }

            final items = List.generate(
              10,
              (i) => _stockItemJson(
                (page - 1) * 10 + i + 1,
                name: 'Phone Item ${(page - 1) * 10 + i + 1}',
              ),
            );
            return http.Response(
              jsonEncode({
                'success': true,
                'data': items,
                'meta': {
                  'current_page': page,
                  'last_page': 2,
                  'per_page': 20,
                  'total': 20,
                },
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }

          if (request.url.path == '/api/v1/customer/products/view/1') {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {
                  'stock': _stockItemJson(1, name: 'Phone Item 1'),
                  'images': ['photos/2025/02/phone_1.webp'],
                  'seller_source': {'business_id': 9, 'business_name': 'Kabul Tech'},
                },
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }

          if (request.url.path == '/api/v1/customer/products/variant/18') {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {
                  'variant': {
                    'id': 18,
                    'title': 'Galaxy S24 Search Variant',
                    'photos': ['photos/2025/02/variant.webp'],
                  },
                  'available_stocks': [
                    {
                      'stock_id': 45,
                      'business_name': 'Kabul Tech',
                      'business_branch_name': 'Shahr-e-Naw Branch',
                      'unit_price': 51000,
                      'available_quantity': 4,
                    },
                  ],
                },
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }

          return http.Response('{"success":false}', 404);
        });

        ApiService.instance.setClientForTesting(mockClient);
        CustomerCatalogRepository.instance.setApiForTesting(ApiService.instance);
        DiscoverSearchService.instance.setApiForTesting(ApiService.instance);

        const category = CategoryItem(
          id: '12',
          title: 'Smartphones',
          count: '20 items',
          imageUrl: 'photos/2025/01/cat.webp',
        );

        await tester.pumpWidget(
          _wrapTestApp(const CategoryProductsPage(category: category)),
        );
        await tester.pumpAndSettle();

        expect(
          requestedUrls.any(
            (u) =>
                u.path == '/api/v1/customer/products' &&
                u.queryParameters['category_id'] == '12' &&
                u.queryParameters['page'] == '1' &&
                u.queryParameters['per_page'] == '20',
          ),
          isTrue,
        );
        expect(find.text('Phone Item 1'), findsOneWidget);
        expect(find.byType(ProductCard), findsWidgets);

        // Scroll down to trigger infinite scroll page 2
        await tester.drag(find.byType(ListView).first, const Offset(0, -1800));
        await tester.pumpAndSettle();
        expect(
          requestedUrls.any(
            (u) =>
                u.path == '/api/v1/customer/products' &&
                u.queryParameters['category_id'] == '12' &&
                u.queryParameters['page'] == '2',
          ),
          isTrue,
        );

        // Tap browse ProductCard -> calls /api/v1/customer/products/view/1
        await tester.drag(find.byType(ListView).first, const Offset(0, 1800));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Phone Item 1'));
        await tester.pumpAndSettle();
        expect(find.byType(ProductDetailPage), findsOneWidget);
        expect(
          requestedUrls.any(
            (u) => u.path == '/api/v1/customer/products/view/1',
          ),
          isTrue,
        );

        await tester.pageBack();
        await tester.pumpAndSettle();

        // Enter search query -> triggers scout_variants
        await tester.enterText(find.byType(TextField).first, 'Galaxy');
        await tester.testTextInput.receiveAction(TextInputAction.search);
        await tester.pumpAndSettle();

        expect(find.byType(VariantSearchCard), findsOneWidget);
        expect(find.text('Galaxy S24 Search Variant'), findsOneWidget);

        await tester.tap(find.text('Galaxy S24 Search Variant'));
        await tester.pumpAndSettle();
        expect(find.byType(VariantDetailsPage), findsOneWidget);
        expect(
          requestedUrls.any(
            (u) => u.path == '/api/v1/customer/products/variant/18',
          ),
          isTrue,
        );
      },
    );

    testWidgets(
      'BusinessDetailPage calls ?business_id=9 and switches to ?business_branch_id=21 on chip tap',
      (tester) async {
        final requestedUrls = <Uri>[];
        final mockClient = MockClient((request) async {
          requestedUrls.add(request.url);
          if (request.url.path == '/api/v1/customer/products') {
            final branchId = request.url.queryParameters['business_branch_id'];
            return http.Response(
              jsonEncode({
                'success': true,
                'data': [
                  branchId == '21'
                      ? _stockItemJson(
                          101,
                          name: 'Branch 21 Exclusive',
                          branchName: 'Shahr-e-Naw Branch',
                        )
                      : _stockItemJson(100, name: 'All Branches Item'),
                ],
                'meta': {
                  'current_page': 1,
                  'last_page': 1,
                  'per_page': 20,
                  'total': 1,
                },
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response('{"success":false}', 404);
        });

        ApiService.instance.setClientForTesting(mockClient);
        CustomerCatalogRepository.instance.setApiForTesting(ApiService.instance);

        const branch1 = BusinessBranch(
          id: '21',
          name: 'Shahr-e-Naw Branch',
          address: 'Street 4',
          phone: '+93700000001',
          workingHours: '9 AM - 6 PM',
          city: 'Kabul',
          isMain: true,
        );
        const branch2 = BusinessBranch(
          id: '22',
          name: 'Kote Sangi Branch',
          address: 'Kote Sangi Square',
          phone: '+93700000002',
          workingHours: '9 AM - 6 PM',
          city: 'Kabul',
        );
        const business = BusinessItem(
          id: '9',
          name: 'Kabul Tech',
          category: 'Official Merchant',
          address: 'Shahr-e-Naw, Kabul',
          city: 'Kabul',
          icon: Icons.storefront,
          website: 'https://kabultech.example',
          phone: '+93700000000',
          whatsapp: '+93700000000',
          description: 'Kabul Tech Electronics Ltd',
          branches: [branch1, branch2],
        );

        AppDataManager.instance.setTestData(businesses: [business]);

        await tester.pumpWidget(
          _wrapTestApp(const BusinessDetailPage(business: business)),
        );
        await tester.pumpAndSettle();

        expect(
          requestedUrls.any(
            (u) =>
                u.path == '/api/v1/customer/products' &&
                u.queryParameters['business_id'] == '9' &&
                !u.queryParameters.containsKey('business_branch_id'),
          ),
          isTrue,
        );
        expect(find.text('All Branches Item'), findsNothing);
        await tester.scrollUntilVisible(
          find.text('All Branches Item'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('All Branches Item'), findsOneWidget);

        final branchChip = find.byKey(const ValueKey('branch_selector_21'));
        await tester.ensureVisible(branchChip);
        await tester.tap(branchChip);
        await tester.pumpAndSettle();

        expect(
          requestedUrls.any(
            (u) =>
                u.path == '/api/v1/customer/products' &&
                u.queryParameters['business_branch_id'] == '21' &&
                !u.queryParameters.containsKey('business_id') &&
                u.queryParameters['page'] == '1',
          ),
          isTrue,
        );
        await tester.scrollUntilVisible(
          find.text('Branch 21 Exclusive'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Branch 21 Exclusive'), findsOneWidget);
        expect(find.text('All Branches Item'), findsNothing);
      },
    );

    testWidgets(
      'BusinessDetailPage with initialBranch pre-selects ?business_branch_id=22',
      (tester) async {
        final requestedUrls = <Uri>[];
        final mockClient = MockClient((request) async {
          requestedUrls.add(request.url);
          if (request.url.path == '/api/v1/customer/products') {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': [
                  _stockItemJson(
                    202,
                    name: 'Kote Sangi Laptop',
                    branchName: 'Kote Sangi Branch',
                  ),
                ],
                'meta': {
                  'current_page': 1,
                  'last_page': 1,
                  'per_page': 20,
                  'total': 1,
                },
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response('{"success":false}', 404);
        });

        ApiService.instance.setClientForTesting(mockClient);
        CustomerCatalogRepository.instance.setApiForTesting(ApiService.instance);

        const branch2 = BusinessBranch(
          id: '22',
          name: 'Kote Sangi Branch',
          address: 'Kote Sangi Square',
          phone: '+93700000002',
          workingHours: '9 AM - 6 PM',
          city: 'Kabul',
        );
        const business = BusinessItem(
          id: '9',
          name: 'Kabul Tech',
          category: 'Official Merchant',
          address: 'Shahr-e-Naw, Kabul',
          city: 'Kabul',
          icon: Icons.storefront,
          website: 'https://kabultech.example',
          phone: '+93700000000',
          whatsapp: '+93700000000',
          description: 'Kabul Tech Electronics Ltd',
          branches: [branch2],
        );
        AppDataManager.instance.setTestData(businesses: [business]);

        await tester.pumpWidget(
          _wrapTestApp(
            const BusinessDetailPage(
              business: business,
              initialBranch: branch2,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          requestedUrls.any(
            (u) =>
                u.path == '/api/v1/customer/products' &&
                u.queryParameters['business_branch_id'] == '22' &&
                !u.queryParameters.containsKey('business_id'),
          ),
          isTrue,
        );
        await tester.scrollUntilVisible(
          find.text('Kote Sangi Laptop'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Kote Sangi Laptop'), findsOneWidget);
      },
    );

    testWidgets(
      'BusinessBranchPage loads ?business_branch_id=21 and supports sort chips',
      (tester) async {
        final requestedUrls = <Uri>[];
        final mockClient = MockClient((request) async {
          requestedUrls.add(request.url);
          if (request.url.path == '/api/v1/customer/products') {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': [
                  _stockItemJson(
                    301,
                    name: 'Branch Stock Monitor',
                    branchName: 'Shahr-e-Naw Branch',
                  ),
                ],
                'meta': {
                  'current_page': 1,
                  'last_page': 1,
                  'per_page': 20,
                  'total': 1,
                },
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response('{"success":false}', 404);
        });

        ApiService.instance.setClientForTesting(mockClient);
        CustomerCatalogRepository.instance.setApiForTesting(ApiService.instance);

        const branch = BusinessBranch(
          id: '21',
          name: 'Shahr-e-Naw Branch',
          address: 'Street 4',
          phone: '+93700000001',
          workingHours: '9 AM - 6 PM',
          city: 'Kabul',
          isMain: true,
        );
        const business = BusinessItem(
          id: '9',
          name: 'Kabul Tech',
          category: 'Official Merchant',
          address: 'Shahr-e-Naw, Kabul',
          city: 'Kabul',
          icon: Icons.storefront,
          website: 'https://kabultech.example',
          phone: '+93700000000',
          whatsapp: '+93700000000',
          description: 'Kabul Tech Electronics Ltd',
          branches: [branch],
        );

        await tester.pumpWidget(
          _wrapTestApp(
            const BusinessBranchPage(business: business, branch: branch),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          requestedUrls.any(
            (u) =>
                u.path == '/api/v1/customer/products' &&
                u.queryParameters['business_branch_id'] == '21' &&
                u.queryParameters['page'] == '1' &&
                u.queryParameters['per_page'] == '20',
          ),
          isTrue,
        );
        await tester.scrollUntilVisible(
          find.text('Branch Stock Monitor'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Branch Stock Monitor'), findsOneWidget);

        final sortChip = find.text('Price: Low-High');
        await tester.ensureVisible(sortChip);
        await tester.tap(sortChip);
        await tester.pumpAndSettle();

        expect(
          requestedUrls.any(
            (u) =>
                u.path == '/api/v1/customer/products' &&
                u.queryParameters['business_branch_id'] == '21' &&
                u.queryParameters['sort'] == 'price_asc',
          ),
          isTrue,
        );
      },
    );
  });
}
