import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:layatanahi_mobile/components/brand_card.dart';
import 'package:layatanahi_mobile/components/business_card.dart';
import 'package:layatanahi_mobile/components/category_card.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/app_layout.dart';
import 'package:layatanahi_mobile/layouts/home_layout.dart';
import 'package:layatanahi_mobile/layouts/splash_screen.dart';
import 'package:layatanahi_mobile/main.dart' show MyApp;
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/widgets/app_bottom_nav_bar.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';
import 'package:layatanahi_mobile/widgets/skeleton_loading.dart';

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

Map<String, dynamic> _productJson(int id) => {
      'id': id,
      'stock_id': id,
      'encoded_stock_id': 'stk_$id',
      'name': 'Product Item $id',
      'unit_price': 100 + id,
      'currency_code': 'AFN',
      'available_quantity': 10,
      'business': {'id': 1, 'name': 'Test Shop'},
    };

Map<String, dynamic> _categoryJson(int id) => {
      'id': 'cat_$id',
      'name': 'Category Item $id',
      'products_count': 20 + id,
    };

Map<String, dynamic> _businessJson(int id) => {
      'id': 'biz_$id',
      'name': 'Business Item $id',
      'address': 'Street $id, Kabul',
      'city': 'Kabul',
      'phone': '+9370000000$id',
    };

Map<String, dynamic> _brandJson(int id) => {
      'id': 'brand_$id',
      'name': 'Brand Item $id',
      'tag': 'Official Brand',
    };

Widget _buildHomeTestApp() {
  return const MaterialApp(
    localizationsDelegates: [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: [
      Locale('en'),
      Locale('fa'),
      Locale('ps'),
    ],
    locale: Locale('en'),
    home: HomeLayout(),
  );
}

List<Product> _makeProducts(int count) => List.generate(
      count,
      (i) => Product(
        id: 'test_prod_${i + 1}',
        stockId: i + 1,
        encodedStockId: 'stk_${i + 1}',
        name: 'Sample Product ${i + 1}',
        model: 'Model ${i + 1}',
        sellerBusiness: 'Test Store',
        price: '${100 + i} AFN',
        rating: 4.5,
      ),
    );

List<CategoryItem> _makeCategories(int count) => List.generate(
      count,
      (i) => CategoryItem(
        id: 'test_cat_${i + 1}',
        title: 'Category ${i + 1}',
        count: '${10 + i} items',
      ),
    );

List<BusinessItem> _makeBusinesses(int count) => List.generate(
      count,
      (i) => BusinessItem(
        id: 'test_biz_${i + 1}',
        name: 'Business ${i + 1}',
        category: 'Merchant',
        address: 'District ${i + 1}',
        city: 'Kabul',
        icon: Icons.storefront_rounded,
        website: '',
        phone: '+9370000000${i % 10}',
        whatsapp: '+9370000000${i % 10}',
        description: 'Merchant description',
        branches: const [],
      ),
    );

List<BrandItem> _makeBrands(int count) => List.generate(
      count,
      (i) => BrandItem(
        id: 'test_brand_${i + 1}',
        name: 'Brand ${i + 1}',
        tag: 'Official',
        country: 'Global',
        countryFlag: '🌐',
        website: '',
        icon: Icons.verified_rounded,
        description: 'Official brand',
      ),
    );

void main() {
  setUpAll(() {
    HttpOverrides.global = _MockHttpOverrides();
  });

  tearDown(() {
    ApiService.instance.setClientForTesting(http.Client());
    AppController.instance.debugSetLoggedIn(false);
  });

  group('Home Page Independent Tabs, Reload, Scroll & Pagination', () {
    testWidgets(
      'syncFromBackend does NOT trigger a continuous reload loop when logged in',
      (tester) async {
        final callCounts = <String, int>{};

        AppController.instance.debugSetLoggedIn(true);
        ApiService.instance.setClientForTesting(
          MockClient((request) async {
            final path = request.url.path;
            callCounts[path] = (callCounts[path] ?? 0) + 1;

            if (path.endsWith('/v1/customer/profile')) {
              return http.Response(
                jsonEncode({
                  'success': true,
                  'data': {
                    'user': {
                      'first_name': 'Saif',
                      'last_name': 'Tester',
                      'username': 'saiftester',
                      'email': 'saif@example.com',
                      'phone': '+93700111222',
                    },
                  },
                }),
                200,
              );
            }
            if (path.endsWith('/v1/customer/products')) {
              return http.Response(
                jsonEncode({
                  'data': [_productJson(1), _productJson(2)],
                  'meta': {'current_page': 1, 'last_page': 1, 'per_page': 10, 'total': 2},
                }),
                200,
              );
            }
            if (path.endsWith('/v1/customer/categories')) {
              return http.Response(
                jsonEncode({
                  'data': [_categoryJson(1)],
                  'meta': {'current_page': 1, 'last_page': 1, 'per_page': 10, 'total': 1},
                }),
                200,
              );
            }
            if (path.endsWith('/v1/customer/businesses')) {
              return http.Response(
                jsonEncode({
                  'data': [_businessJson(1)],
                  'meta': {'current_page': 1, 'last_page': 1, 'per_page': 10, 'total': 1},
                }),
                200,
              );
            }
            if (path.endsWith('/v1/customer/brands')) {
              return http.Response(
                jsonEncode({
                  'data': [_brandJson(1)],
                  'meta': {'current_page': 1, 'last_page': 1, 'per_page': 10, 'total': 1},
                }),
                200,
              );
            }
            return http.Response(jsonEncode({'data': []}), 200);
          }),
        );

        AppDataManager.instance.resetForTesting();
        await tester.pumpWidget(_buildHomeTestApp());
        // Let post-frame open-sync run
        await tester.pump();

        // Advance simulated time across >10 seconds to prove no background reload loop runs
        for (int i = 0; i < 12; i++) {
          await tester.pump(const Duration(seconds: 1));
        }

        expect(callCounts['/api/v1/customer/profile'], 1);
        expect(callCounts['/api/v1/customer/products'], 1);
        expect(callCounts['/api/v1/customer/categories'], 1);
        expect(callCounts['/api/v1/customer/businesses'], 1);
        expect(callCounts['/api/v1/customer/brands'], 1);
      },
    );

    testWidgets(
      'pull-to-refresh reloads ONLY the currently active tab',
      (tester) async {
        final callCounts = <String, int>{};

        ApiService.instance.setClientForTesting(
          MockClient((request) async {
            final path = request.url.path;
            callCounts[path] = (callCounts[path] ?? 0) + 1;

            if (path.endsWith('/v1/customer/categories')) {
              return http.Response(
                jsonEncode({
                  'data': [_categoryJson(1), _categoryJson(2)],
                  'meta': {'current_page': 1, 'last_page': 1, 'per_page': 10, 'total': 2},
                }),
                200,
              );
            }
            if (path.endsWith('/v1/customer/businesses')) {
              return http.Response(
                jsonEncode({
                  'data': [_businessJson(1), _businessJson(2)],
                  'meta': {'current_page': 1, 'last_page': 1, 'per_page': 10, 'total': 2},
                }),
                200,
              );
            }
            return http.Response(jsonEncode({'data': []}), 200);
          }),
        );

        AppDataManager.instance.setTestData(
          products: _makeProducts(6),
          categories: _makeCategories(6),
          businesses: _makeBusinesses(6),
          brands: _makeBrands(6),
        );

        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_buildHomeTestApp());
        await tester.pumpAndSettle();

        // Switch to Categories tab and pull-to-refresh
        await tester.tap(find.text('Categories'));
        await tester.pumpAndSettle();

        callCounts.clear();
        await tester.fling(find.byType(GridView).first, const Offset(0, 420), 1000);
        await tester.pumpAndSettle();

        expect(callCounts['/api/v1/customer/categories'], 1);
        expect(callCounts['/api/v1/customer/products'], isNull);
        expect(callCounts['/api/v1/customer/businesses'], isNull);
        expect(callCounts['/api/v1/customer/brands'], isNull);

        // Switch to Businesses tab and pull-to-refresh
        await tester.tap(find.text('Businesses'));
        await tester.pumpAndSettle();

        callCounts.clear();
        await tester.fling(find.byType(GridView).first, const Offset(0, 420), 1000);
        await tester.pumpAndSettle();

        expect(callCounts['/api/v1/customer/businesses'], 1);
        expect(callCounts['/api/v1/customer/categories'], isNull);
        expect(callCounts['/api/v1/customer/products'], isNull);
        expect(callCounts['/api/v1/customer/brands'], isNull);
      },
    );

    testWidgets(
      'tabs keep independent scroll positions and can always scroll back to top',
      (tester) async {
        AppDataManager.instance.setTestData(
          products: _makeProducts(16),
          categories: _makeCategories(16),
          businesses: _makeBusinesses(16),
          brands: _makeBrands(16),
        );

        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_buildHomeTestApp());
        await tester.pumpAndSettle();

        ScrollableState activeScrollable() {
          final scrollableFinder = find.descendant(
            of: find.byType(GridView).first,
            matching: find.byType(Scrollable),
          );
          return tester.state<ScrollableState>(scrollableFinder);
        }

        // Scroll Products tab down
        await tester.drag(find.byType(GridView).first, const Offset(0, -450));
        await tester.pumpAndSettle();
        final productsScrolledOffset = activeScrollable().position.pixels;
        expect(productsScrolledOffset, greaterThan(200));

        // Switch to Categories tab -> must start cleanly at top (0.0)
        await tester.tap(find.text('Categories'));
        await tester.pumpAndSettle();
        expect(activeScrollable().position.pixels, 0.0);

        // Scroll Categories tab down separately
        await tester.drag(find.byType(GridView).first, const Offset(0, -300));
        await tester.pumpAndSettle();
        final categoriesScrolledOffset = activeScrollable().position.pixels;
        expect(categoriesScrolledOffset, greaterThan(150));

        // Switch back to Products tab -> Products kept its previous offset
        await tester.tap(find.text('Products'));
        await tester.pumpAndSettle();
        expect(activeScrollable().position.pixels, closeTo(productsScrolledOffset, 1.0));

        // Dragging down returns Products cleanly all the way to 0.0
        await tester.fling(find.byType(GridView).first, const Offset(0, 700), 1500);
        await tester.pumpAndSettle();
        expect(activeScrollable().position.pixels, 0.0);

        // Scroll Products down again, then tap active Products tab -> scrolls back to top (0.0)
        await tester.drag(find.byType(GridView).first, const Offset(0, -400));
        await tester.pumpAndSettle();
        expect(activeScrollable().position.pixels, greaterThan(150));

        await tester.tap(find.text('Products'));
        await tester.pumpAndSettle();
        expect(activeScrollable().position.pixels, 0.0);
      },
    );

    testWidgets(
      'top bar collapses on scroll down and returns on reverse scroll in phone portrait ONLY',
      (tester) async {
        AppDataManager.instance.setTestData(
          products: _makeProducts(18),
          categories: _makeCategories(10),
          businesses: _makeBusinesses(10),
          brands: _makeBrands(10),
        );

        // 1. Phone portrait (390x844) -> top bar collapses & restores
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_buildHomeTestApp());
        await tester.pumpAndSettle();

        Finder topClipFinder() => find.ancestor(
              of: find.byKey(HomeLayout.topBarKey),
              matching: find.byType(ClipRect),
            ).first;

        expect(tester.getSize(topClipFinder()).height, closeTo(kToolbarHeight, 0.5));

        // Scroll down past toolbar height
        await tester.drag(find.byType(GridView).first, const Offset(0, -320));
        await tester.pumpAndSettle();
        expect(tester.getSize(topClipFinder()).height, closeTo(0.0, 0.5));

        // Reverse scroll (scroll up) -> top bar comes back
        await tester.drag(find.byType(GridView).first, const Offset(0, 120));
        await tester.pumpAndSettle();
        expect(tester.getSize(topClipFinder()).height, closeTo(kToolbarHeight, 0.5));

        // 2. Tablet portrait (800x1280) -> top bar stays fixed on scroll
        tester.view.physicalSize = const Size(800, 1280);
        await tester.pumpWidget(_buildHomeTestApp());
        await tester.pumpAndSettle();

        expect(tester.getSize(find.byKey(HomeLayout.topBarKey)).height, closeTo(kToolbarHeight, 0.5));

        await tester.drag(find.byType(GridView).first, const Offset(0, -400));
        await tester.pumpAndSettle();

        expect(tester.getSize(find.byKey(HomeLayout.topBarKey)).height, closeTo(kToolbarHeight, 0.5));
      },
    );

    testWidgets(
      'infinite scroll loads next page via server pagination and stops with nothing shown on last page',
      (tester) async {
        final requestedPages = <int>[];

        ApiService.instance.setClientForTesting(
          MockClient((request) async {
            if (request.url.path.endsWith('/v1/customer/products')) {
              final page = int.tryParse(request.url.queryParameters['page'] ?? '1') ?? 1;
              requestedPages.add(page);

              if (page == 1) {
                return http.Response(
                  jsonEncode({
                    'data': List.generate(10, (i) => _productJson(i + 1)),
                    'meta': {
                      'current_page': 1,
                      'last_page': 2,
                      'per_page': 10,
                      'total': 14,
                    },
                  }),
                  200,
                );
              }

              if (page == 2) {
                return http.Response(
                  jsonEncode({
                    'data': List.generate(4, (i) => _productJson(11 + i)),
                    'meta': {
                      'current_page': 2,
                      'last_page': 2,
                      'per_page': 10,
                      'total': 14,
                    },
                  }),
                  200,
                );
              }
            }
            return http.Response(jsonEncode({'data': []}), 200);
          }),
        );

        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await AppDataManager.instance.refreshProducts();
        expect(AppDataManager.instance.productsState.items.length, 10);
        expect(AppDataManager.instance.productsState.hasMore, isTrue);

        await tester.pumpWidget(_buildHomeTestApp());
        await tester.pumpAndSettle();

        // Scroll toward bottom to trigger infinite scroll page 2
        final gridFinder = find.byType(GridView).first;
        for (int step = 0; step < 6; step++) {
          await tester.drag(gridFinder, const Offset(0, -400));
          await tester.pumpAndSettle();
          if (requestedPages.contains(2)) break;
        }

        expect(requestedPages, [1, 2]);
        expect(AppDataManager.instance.productsState.items.length, 14);
        expect(AppDataManager.instance.productsState.hasMore, isFalse);

        // Scroll all the way to the bottom on the last page
        for (int step = 0; step < 5; step++) {
          await tester.drag(gridFinder, const Offset(0, -500));
          await tester.pumpAndSettle();
        }

        // Must NOT request page 3 and must NOT show any bottom spinner on last page
        expect(requestedPages, [1, 2]);
        expect(AppDataManager.instance.productsState.isLoadingMore, isFalse);
        expect(find.byType(CircularProgressIndicator), findsNothing);
      },
    );

    testWidgets(
      'switching tabs hides old tab icon and reveals new tab icon',
      (tester) async {
        AppDataManager.instance.setTestData(
          products: _makeProducts(4),
          categories: _makeCategories(4),
          businesses: _makeBusinesses(4),
          brands: _makeBrands(4),
        );

        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_buildHomeTestApp());
        await tester.pumpAndSettle();

        final tabBarFinder = find.byType(TabBar);
        // Initially tab 0 (Products) icon is shown, others hidden
        expect(
          find.descendant(of: tabBarFinder, matching: find.byIcon(Icons.inventory_2_outlined)),
          findsOneWidget,
        );
        expect(
          find.descendant(of: tabBarFinder, matching: find.byIcon(Icons.grid_view_outlined)),
          findsNothing,
        );

        // Switch to Categories
        await tester.tap(find.text('Categories'));
        await tester.pumpAndSettle();
        expect(
          find.descendant(of: tabBarFinder, matching: find.byIcon(Icons.inventory_2_outlined)),
          findsNothing,
        );
        expect(
          find.descendant(of: tabBarFinder, matching: find.byIcon(Icons.grid_view_outlined)),
          findsOneWidget,
        );

        // Switch to Brands
        await tester.tap(find.text('Brands'));
        await tester.pumpAndSettle();
        expect(
          find.descendant(of: tabBarFinder, matching: find.byIcon(Icons.grid_view_outlined)),
          findsNothing,
        );
        expect(
          find.descendant(of: tabBarFinder, matching: find.byIcon(Icons.verified_outlined)),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'BrandItem parses server country fields without Global and CategoryCard has no blue accent line',
      (tester) async {
        final brandFromMap = BrandItem.fromServerJson({
          'id': 1,
          'name': 'Kabul Tech',
          'country': {'id': 1, 'name': 'Afghanistan'},
          'website': 'https://kabultech.example',
        });
        expect(brandFromMap.country, 'Afghanistan');
        expect(brandFromMap.countryFlag, '🇦🇫');

        final brandNoCountry = BrandItem.fromServerJson({
          'id': 2,
          'name': 'No Country Brand',
          'country': 'Global',
          'website': 'https://nocountry.example',
        });
        expect(brandNoCountry.country, isEmpty);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  SizedBox(
                    width: 180,
                    height: 180,
                    child: BrandCard(
                      brand: brandFromMap,
                      brandColor: Colors.cyan,
                      onTap: () {},
                    ),
                  ),
                  SizedBox(
                    width: 150,
                    height: 200,
                    child: CategoryCard(
                      category: const CategoryItem(
                        id: 'c1',
                        title: 'Tech',
                        count: '12 items',
                      ),
                      brandColor: Colors.cyan,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Afghanistan'), findsOneWidget);
        expect(find.text('Global'), findsNothing);
        expect(find.text('https://kabultech.example'), findsNothing);

        // Verify no 24x3 blue accent Container exists inside CategoryCard
        final accentLineFinder = find.descendant(
          of: find.byType(CategoryCard),
          matching: find.byWidgetPredicate((w) {
            if (w is Container && w.decoration is BoxDecoration) {
              final box = w.decoration as BoxDecoration;
              return box.color == Colors.cyan && w.constraints?.maxWidth == 24;
            }
            return false;
          }),
        );
        expect(accentLineFinder, findsNothing);
      },
    );

    testWidgets(
      'MyApp opens AppLayout directly without second SplashScreen and starts loading Home data only after Home opens',
      (tester) async {
        final requestedPaths = <String>[];
        final completer = Completer<void>();

        ApiService.instance.setClientForTesting(
          MockClient((request) async {
            requestedPaths.add(request.url.path);
            await completer.future;
            if (request.url.path.endsWith('/v1/customer/products')) {
              return http.Response(
                jsonEncode({
                  'data': [_productJson(99)],
                  'meta': {'current_page': 1, 'last_page': 1, 'per_page': 10, 'total': 1},
                }),
                200,
              );
            }
            return http.Response(jsonEncode({'data': []}), 200);
          }),
        );

        AppDataManager.instance.resetForTesting(
          cachedProducts: [
            const Product(
              id: 'cached_1',
              name: 'Cached Product One',
              model: 'M1',
              sellerBusiness: 'Cached Shop',
              price: '500 AFN',
            ),
          ],
        );

        // Before MyApp renders, zero network requests were sent
        expect(requestedPaths, isEmpty);

        await tester.pumpWidget(const MyApp());
        // On first frame: AppLayout & HomeLayout render immediately with NO SplashScreen
        expect(find.byType(SplashScreen), findsNothing);
        expect(find.byType(AppLayout), findsOneWidget);
        expect(find.byType(HomeLayout), findsOneWidget);
        expect(find.text('Cached Product One'), findsOneWidget);

        // Post-frame callback runs after Home page is opened, initiating server requests
        await tester.pump();
        expect(requestedPaths, contains('/api/v1/customer/products'));
        // Old cached product stays visible while loading
        expect(find.text('Cached Product One'), findsOneWidget);

        completer.complete();
        await tester.pumpAndSettle();

        expect(find.text('Product Item 99'), findsOneWidget);
      },
    );

    testWidgets(
      'keeps showing old cached data when data are not new (304 / unchanged) or on connection error',
      (tester) async {
        final cachedProduct = const Product(
          id: 'cached_77',
          name: 'Cached Persistent Item',
          model: 'CP77',
          sellerBusiness: 'Kabul Store',
          price: '1,200 AFN',
        );

        // 1. Server returns 500 / connection error -> old cached data remains visible
        ApiService.instance.setClientForTesting(
          MockClient((request) async {
            return http.Response('Service Unavailable', 503);
          }),
        );

        AppDataManager.instance.resetForTesting(
          cachedProducts: [cachedProduct],
        );

        await tester.pumpWidget(_buildHomeTestApp());
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text('Cached Persistent Item'), findsOneWidget);
        expect(AppDataManager.instance.productsState.items.length, 1);

        // Advance past the 5s auto-hide timer of ConnectionFailedBanner
        await tester.pump(const Duration(seconds: 6));

        // 2. Server returns 304 Not Modified (data are not new) -> old cached data remains visible with no error banner
        ApiService.instance.setClientForTesting(
          MockClient((request) async {
            return http.Response('', 304);
          }),
        );

        final ok304 = await AppDataManager.instance.refreshProducts();
        expect(ok304, isTrue);
        await tester.pump();
        expect(find.text('Cached Persistent Item'), findsOneWidget);
        expect(AppDataManager.instance.syncError, isNull);

        // 3. Server returns identical 200 payload (data are not new) -> preserves existing item instance
        final beforeRef = AppDataManager.instance.productsState.items.first;
        ApiService.instance.setClientForTesting(
          MockClient((request) async {
            return http.Response(
              jsonEncode({
                'data': [
                  {
                    'id': 'cached_77',
                    'name': 'Cached Persistent Item',
                    'unit_price': 1200,
                    'currency_code': 'AFN',
                    'business': {'name': 'Kabul Store'},
                  },
                ],
                'meta': {'current_page': 1, 'last_page': 1},
              }),
              200,
            );
          }),
        );

        final okSame = await AppDataManager.instance.refreshProducts();
        expect(okSame, isTrue);
        expect(
          identical(AppDataManager.instance.productsState.items.first, beforeRef),
          isTrue,
        );
      },
    );

    testWidgets(
      'header and tab bar sit flush with zero vertical gap between them',
      (tester) async {
        AppDataManager.instance.setTestData(
          products: _makeProducts(6),
          categories: _makeCategories(6),
          businesses: _makeBusinesses(6),
          brands: _makeBrands(6),
        );

        tester.view.physicalSize = const Size(1080, 2340);
        tester.view.devicePixelRatio = 2.75;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_buildHomeTestApp());
        await tester.pumpAndSettle();

        final topBarRect = tester.getRect(find.byKey(HomeLayout.topBarKey));
        final tabBarContainerRect = tester.getRect(find.byKey(HomeLayout.tabBarKey));
        final tabBarRect = tester.getRect(find.byType(TabBar));

        // Tab bar container touches top bar bottom with zero vertical gap
        expect(tabBarContainerRect.top, closeTo(topBarRect.bottom, 0.01));
        // Actual TabBar widget sits flush at the top of the tab bar container
        expect(tabBarRect.top, closeTo(tabBarContainerRect.top, 0.5));
      },
    );

    testWidgets(
      'horizontal tab swipe and tap finish fast and immediately allow vertical Y scrolling',
      (tester) async {
        AppDataManager.instance.setTestData(
          products: _makeProducts(18),
          categories: _makeCategories(18),
          businesses: _makeBusinesses(18),
          brands: _makeBrands(18),
        );

        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_buildHomeTestApp());
        await tester.pumpAndSettle();

        ScrollableState activeVerticalScrollable() {
          final scrollableFinder = find.descendant(
            of: find.byType(GridView).first,
            matching: find.byType(Scrollable),
          );
          return tester.state<ScrollableState>(scrollableFinder);
        }

        // 1. Tap Categories tab -> transition finishes within ~180ms and Y scroll works immediately
        await tester.tap(find.text('Categories'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 180));

        await tester.drag(find.byType(GridView).first, const Offset(0, -320));
        await tester.pumpAndSettle();
        expect(activeVerticalScrollable().position.pixels, greaterThan(150));

        // 2. Horizontal X swipe (fling) to Businesses tab -> fast settle (~200ms) unlocks Y scroll immediately
        await tester.fling(
          find.byType(TabBarView),
          const Offset(-260, 0),
          1400,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 220));
        await tester.pump();

        expect(find.text('Business 1'), findsOneWidget);

        // Immediately scroll vertically (Y) on the newly swiped-in Businesses tab
        await tester.drag(find.byType(GridView).first, const Offset(0, -320));
        await tester.pumpAndSettle();
        expect(activeVerticalScrollable().position.pixels, greaterThan(150));
      },
    );

    testWidgets(
      'syncFromBackend loads ONLY Products first and defers other tabs and auth data until Products completes',
      (tester) async {
        final requestedPaths = <String>[];
        final productsCompleter = Completer<void>();

        AppController.instance.debugSetLoggedIn(true);
        ApiService.instance.setClientForTesting(
          MockClient((request) async {
            final path = request.url.path;
            requestedPaths.add(path);
            if (path.endsWith('/v1/customer/products')) {
              await productsCompleter.future;
              return http.Response(
                jsonEncode({
                  'data': [_productJson(1)],
                  'meta': {'current_page': 1, 'last_page': 1, 'per_page': 10, 'total': 1},
                }),
                200,
              );
            }
            if (path.endsWith('/v1/customer/categories')) {
              return http.Response(
                jsonEncode({
                  'data': [_categoryJson(1)],
                  'meta': {'current_page': 1, 'last_page': 1, 'per_page': 10, 'total': 1},
                }),
                200,
              );
            }
            if (path.endsWith('/v1/customer/businesses')) {
              return http.Response(
                jsonEncode({
                  'data': [_businessJson(1)],
                  'meta': {'current_page': 1, 'last_page': 1, 'per_page': 10, 'total': 1},
                }),
                200,
              );
            }
            if (path.endsWith('/v1/customer/brands')) {
              return http.Response(
                jsonEncode({
                  'data': [_brandJson(1)],
                  'meta': {'current_page': 1, 'last_page': 1, 'per_page': 10, 'total': 1},
                }),
                200,
              );
            }
            if (path.endsWith('/v1/customer/profile')) {
              return http.Response(
                jsonEncode({
                  'success': true,
                  'data': {
                    'user': {'first_name': 'Test', 'last_name': 'User', 'username': 'testuser'},
                  },
                }),
                200,
              );
            }
            return http.Response(jsonEncode({'data': []}), 200);
          }),
        );

        AppDataManager.instance.resetForTesting();
        await tester.pumpWidget(_buildHomeTestApp());
        await tester.pump();

        // While Products is still loading, ONLY /v1/customer/products has been requested.
        expect(requestedPaths, ['/api/v1/customer/products']);

        // Complete Products -> remaining tabs and authenticated endpoints start in background.
        productsCompleter.complete();
        await tester.pumpAndSettle();

        expect(requestedPaths.first, '/api/v1/customer/products');
        expect(requestedPaths, contains('/api/v1/customer/categories'));
        expect(requestedPaths, contains('/api/v1/customer/businesses'));
        expect(requestedPaths, contains('/api/v1/customer/brands'));
        expect(requestedPaths, contains('/api/v1/customer/profile'));
      },
    );

    testWidgets(
      'switching to Categories before Products finishes triggers Categories load immediately on demand',
      (tester) async {
        final requestedPaths = <String>[];
        final productsCompleter = Completer<void>();

        ApiService.instance.setClientForTesting(
          MockClient((request) async {
            final path = request.url.path;
            requestedPaths.add(path);
            if (path.endsWith('/v1/customer/products')) {
              await productsCompleter.future;
              return http.Response(
                jsonEncode({
                  'data': [_productJson(1)],
                  'meta': {'current_page': 1, 'last_page': 1},
                }),
                200,
              );
            }
            if (path.endsWith('/v1/customer/categories')) {
              return http.Response(
                jsonEncode({
                  'data': [_categoryJson(1)],
                  'meta': {'current_page': 1, 'last_page': 1},
                }),
                200,
              );
            }
            return http.Response(jsonEncode({'data': []}), 200);
          }),
        );

        AppDataManager.instance.resetForTesting();
        await tester.pumpWidget(_buildHomeTestApp());
        await tester.pump();

        expect(requestedPaths, ['/api/v1/customer/products']);

        // User taps Categories tab before Products completes -> Categories fetches immediately.
        await tester.tap(find.text('Categories'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(requestedPaths, contains('/api/v1/customer/categories'));
        expect(find.text('Category Item 1'), findsOneWidget);

        productsCompleter.complete();
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'pressing Back from non-Home tabs goes to Home first, then closes app on Home',
      (tester) async {
        tester.view.physicalSize = const Size(440, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        int moveToBackgroundCalls = 0;
        AppLayout.debugMoveToBackgroundHandler = () async {
          moveToBackgroundCalls++;
          return true;
        };
        addTearDown(() => AppLayout.debugMoveToBackgroundHandler = null);

        AppController.instance.setBottomNavVisible(true);
        AppController.instance.debugSetLoggedIn(true);
        addTearDown(() => AppController.instance.debugSetLoggedIn(false));

        AppDataManager.instance.setTestData(
          products: _makeProducts(4),
          categories: _makeCategories(4),
          businesses: _makeBusinesses(4),
          brands: _makeBrands(4),
        );

        await tester.pumpWidget(const MyApp());
        await tester.pumpAndSettle();

        Finder navIcon(IconData icon) => find.descendant(
              of: find.byType(AppBottomNavBar),
              matching: find.byIcon(icon),
            );

        // 1. From Discover -> Back goes to Home without closing
        await tester.tap(navIcon(Icons.explore_outlined));
        await tester.pumpAndSettle();
        expect(navIcon(Icons.explore_rounded), findsOneWidget);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();

        expect(moveToBackgroundCalls, 0);
        expect(navIcon(Icons.home_rounded), findsOneWidget);

        // 2. From AI -> Back goes to Home without closing
        await tester.tap(navIcon(Icons.auto_awesome_outlined));
        await tester.pumpAndSettle();
        expect(navIcon(Icons.auto_awesome), findsOneWidget);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();

        expect(moveToBackgroundCalls, 0);
        expect(navIcon(Icons.home_rounded), findsOneWidget);

        // 3. From Notification -> Back goes to Home without closing
        await tester.tap(navIcon(Icons.notifications_none_rounded));
        await tester.pumpAndSettle();
        expect(navIcon(Icons.notifications_rounded), findsOneWidget);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();

        expect(moveToBackgroundCalls, 0);
        expect(navIcon(Icons.home_rounded), findsOneWidget);

        // 4. From Messages -> Back goes to Home without closing
        await tester.tap(navIcon(Icons.chat_bubble_outline_rounded));
        await tester.pumpAndSettle();
        expect(navIcon(Icons.chat_bubble_rounded), findsOneWidget);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();

        expect(moveToBackgroundCalls, 0);
        expect(navIcon(Icons.home_rounded), findsOneWidget);

        // 5. Pressing Back while already on Home closes/backgrounds the app
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();

        expect(moveToBackgroundCalls, 1);
        expect(find.byType(AppLayout), findsOneWidget);
        expect(navIcon(Icons.home_rounded), findsOneWidget);
      },
    );

    testWidgets(
      'pressing Back pops pushed sub-page first, then returns to Home, then closes app',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2340);
        tester.view.devicePixelRatio = 2.75;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        int moveToBackgroundCalls = 0;
        AppLayout.debugMoveToBackgroundHandler = () async {
          moveToBackgroundCalls++;
          return true;
        };
        addTearDown(() => AppLayout.debugMoveToBackgroundHandler = null);

        AppController.instance.setBottomNavVisible(true);
        AppDataManager.instance.setTestData(
          products: _makeProducts(4),
          categories: _makeCategories(4),
          businesses: _makeBusinesses(4),
          brands: _makeBrands(4),
        );

        await tester.pumpWidget(const MyApp());
        await tester.pumpAndSettle();

        // Switch to Discover and open a category products page
        await tester.tap(find.byIcon(Icons.explore_outlined));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(CategoryCard).first);
        await tester.pumpAndSettle();

        // 1st Back pops CategoryProductsPage back to Discover
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(moveToBackgroundCalls, 0);
        expect(find.byIcon(Icons.explore_rounded), findsOneWidget);

        // 2nd Back goes from Discover to Home
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(moveToBackgroundCalls, 0);
        expect(find.byIcon(Icons.home_rounded), findsOneWidget);

        // 3rd Back on Home closes/backgrounds the app
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(moveToBackgroundCalls, 1);
      },
    );

    testWidgets(
      'shows skeleton loading on initial cold start instead of No Products Available, and hides endpoint URLs on network failure',
      (tester) async {
        final completer = Completer<void>();
        ApiService.instance.setClientForTesting(
          MockClient((request) async {
            if (request.url.path.endsWith('/v1/customer/products')) {
              await completer.future;
              return http.Response(
                jsonEncode({
                  'data': [_productJson(42)],
                  'meta': {
                    'current_page': 1,
                    'last_page': 1,
                    'per_page': 10,
                    'total': 1,
                  },
                }),
                200,
              );
            }
            return http.Response(
              jsonEncode({'data': []}),
              200,
            );
          }),
        );

        AppDataManager.instance.resetForTesting();

        await tester.pumpWidget(_buildHomeTestApp());
        // First frame before sync completes must show skeleton, NEVER No Products Available
        expect(find.byType(ProductCardSkeleton), findsWidgets);
        expect(find.text('No Products Available'), findsNothing);

        await tester.pump();
        expect(find.byType(ProductCardSkeleton), findsWidgets);
        expect(find.text('No Products Available'), findsNothing);

        completer.complete();
        await tester.pumpAndSettle();
        expect(find.text('Product Item 42'), findsOneWidget);

        // Now verify failed refresh with empty state hides endpoint URL and shows clean error message
        ApiService.instance.setClientForTesting(
          MockClient((request) async {
            throw const SocketException('Network is unreachable');
          }),
        );

        AppDataManager.instance.resetForTesting();
        await AppDataManager.instance.refreshProducts();
        await tester.pumpWidget(_buildHomeTestApp());
        await tester.pump();
        await tester.pump(const Duration(seconds: 6));

        expect(find.text('No Products Available'), findsOneWidget);
        expect(
          find.text(
            'Failed to connect. Please check your internet connection and try again.',
          ),
          findsOneWidget,
        );
        expect(find.textContaining('layatanahi.store'), findsNothing);
        expect(find.textContaining('https://'), findsNothing);
        expect(find.textContaining('endpoint'), findsNothing);
      },
    );
  });
}
