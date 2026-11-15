import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:layatanahi_mobile/components/app_avatar.dart';
import 'package:layatanahi_mobile/components/business_card.dart';
import 'package:layatanahi_mobile/components/category_card.dart';
import 'package:layatanahi_mobile/layouts/business_detail_page.dart';
import 'package:layatanahi_mobile/layouts/category_products_page.dart';
import 'package:layatanahi_mobile/layouts/product_detail_page.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

class _MockHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return _MockHttpClient();
  }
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
  StreamSubscription<List<int>> listen(void Function(List<int> event)? onData,
      {Function? onError, void Function()? onDone, bool? cancelOnError}) {
    return Stream<List<int>>.value(_kTransparentImage).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }
}

void main() {
  setUpAll(() {
    HttpOverrides.global = _MockHttpOverrides();
  });

  setUp(() {
    AppDataManager.instance.setTestData(products: [
      const Product(
        id: 'p1',
        name: 'Sony WH-1000XM5 Wireless Headphones',
        model: 'WH-1000XM5',
        sellerBusiness: 'Sony Official Store',
        brand: 'Sony',
        category: 'Electronics',
        price: '24,500 AFN',
        oldPrice: '28,000 AFN',
        attributes: {'Brand': 'Sony', 'Model': 'WH-1000XM5', 'Color': 'Matte Black'},
        rating: 4.9,
        reviewsCount: 142,
      ),
      const Product(
        id: 'p2',
        name: 'Nike Air Zoom Pegasus 40 Running Shoes',
        model: 'DV3853-001',
        sellerBusiness: 'Nike Kabul Store',
        brand: 'Nike',
        category: 'Fashion',
        price: '8,500 AFN',
      ),
    ]);
  });

  group('CategoryCard & CategoryProductsPage Tests', () {
    testWidgets('CategoryCard renders in 4:3 portrait shape with no icon', (tester) async {
      bool tapped = false;
      const testCategory = CategoryItem(
        id: 'cat_test',
        title: 'Electronics',
        count: '1,240 items',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 300,
                child: CategoryCard(
                  category: testCategory,
                  onTap: () => tapped = true,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify category title and count
      expect(find.text('Electronics'), findsOneWidget);
      expect(find.text('1,240 items'), findsOneWidget);

      // Verify NO Icon widget inside CategoryCard
      expect(find.descendant(of: find.byType(CategoryCard), matching: find.byType(Icon)), findsNothing);

      // Verify aspect ratio is 3 / 4 (4:3 portrait)
      final aspectRatioFinder = find.descendant(
        of: find.byType(CategoryCard),
        matching: find.byType(AspectRatio),
      );
      expect(aspectRatioFinder, findsOneWidget);
      final AspectRatio aspectRatioWidget = tester.widget(aspectRatioFinder);
      expect(aspectRatioWidget.aspectRatio, closeTo(3 / 4, 0.001));

      // Verify tap callback
      await tester.tap(find.byType(CategoryCard));
      expect(tapped, isTrue);
    });

    testWidgets('CategoryProductsPage filters products strictly to the category', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      const testCategory = CategoryItem(
        id: 'cat_electronics',
        title: 'Electronics',
        count: '1,240 items',
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: CategoryProductsPage(category: testCategory),
        ),
      );
      await tester.pumpAndSettle();

      // Category title in app bar
      expect(find.text('Electronics'), findsWidgets);

      // Electronics product should be present
      expect(find.text('Sony WH-1000XM5 Wireless Headphones'), findsOneWidget);

      // Fashion product should NOT be in Electronics category
      expect(find.text('Nike Air Zoom Pegasus 40 Running Shoes'), findsNothing);
    });
  });

  group('ProductDetailPage Tests', () {
    const testProduct = Product(
      id: 'p1',
      name: 'Sony WH-1000XM5 Wireless Headphones',
      model: 'WH-1000XM5 / Matte Black',
      sellerBusiness: 'Sony Official Store',
      brand: 'Sony',
      category: 'Electronics',
      sellerAvatarUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=100&q=80',
      price: '24,500 AFN',
      oldPrice: '28,000 AFN',
      imageUrl: 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=700&q=80',
      images: [
        'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=700&q=80',
        'https://images.unsplash.com/photo-1484704849700-f032a568e944?w=700&q=80',
        'https://images.unsplash.com/photo-1546435770-a3e426bf472b?w=700&q=80',
      ],
      rating: 4.8,
      reviewsCount: 124,
      description: 'Industry-leading noise cancelling with two processors and 8 microphones.',
      attributes: {
        'Brand': 'Sony',
        'Model': 'WH-1000XM5',
        'Color': 'Matte Black',
      },
    );

    testWidgets('ProductDetailPage renders all required sections in order', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: ProductDetailPage(product: testProduct),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Title & Seller details (Product title in AppBar AND in details card)
      expect(find.text('Sony Official Store'), findsOneWidget);
      expect(find.text('Sony WH-1000XM5 Wireless Headphones'), findsNWidgets(2));

      // 2. PriceTag with Price + AFN
      expect(find.text('24,500'), findsWidgets);
      expect(find.text('AFN'), findsWidgets);

      // 3. Specifications & Attributes section
      expect(find.text('Specifications & Attributes'), findsOneWidget);
      expect(find.text('WH-1000XM5'), findsWidgets);
      expect(find.text('Matte Black'), findsWidgets);

      // 4. Customer Reviews section
      expect(find.text('Customer Reviews'), findsOneWidget);
      expect(find.text('No customer reviews yet for this product'), findsOneWidget);

      // 5. Sticky Bottom Action Bar with Add to Cart
      expect(find.text('Total Price'), findsOneWidget);
      expect(find.text('Add to Cart'), findsOneWidget);
    });

    testWidgets('ProductCard tap opens ProductDetailPage', (tester) async {
      bool opened = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 250,
              height: 400,
              child: ProductCard(
                product: testProduct,
                onViewProduct: () => opened = true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap anywhere on the card
      await tester.tap(find.text('Sony WH-1000XM5 Wireless Headphones'));
      expect(opened, isTrue);
    });

    testWidgets('ProductDetailPage large image is forced to square with BoxFit.cover, no image numbers, and white thumbnail ring on dark theme', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: ProductDetailPage(product: testProduct),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Verify image counter like "1 / 2" or "2 / 2" is not present
      expect(
        find.byWidgetPredicate((w) => w is Text && RegExp(r'^\d+\s*/\s*\d+$').hasMatch(w.data ?? '')),
        findsNothing,
      );

      // 2. Verify large image uses BoxFit.cover to force square and clip
      final images = tester.widgetList<Image>(find.byType(Image));
      expect(images.first.fit, equals(BoxFit.cover));

      // 3. Verify on dark theme, the selected thumbnail container has a white border
      final animatedContainers = tester.widgetList<AnimatedContainer>(find.byType(AnimatedContainer));
      final selectedThumbnail = animatedContainers.firstWhere((c) {
        final box = c.decoration as BoxDecoration?;
        final border = box?.border as Border?;
        return border?.top.color == Colors.white;
      });
      expect(selectedThumbnail, isNotNull);
    });

    testWidgets('More from this seller renders using standard ProductCard widgets same as Similar Products', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      // Ensure AppDataManager has products with the same seller
      const sellerProduct2 = Product(
        id: 'p_sony_2',
        name: 'Sony DualSense Controller',
        model: 'CFI-ZCT1W',
        sellerBusiness: 'Sony Official Store',
        category: 'Gaming',
        price: '5,500 AFN',
        imageUrl: 'https://images.unsplash.com/sample.jpg',
      );

      AppDataManager.instance.setTestData(products: [
        testProduct,
        sellerProduct2,
      ]);

      await tester.pumpWidget(
        MaterialApp(
          home: ProductDetailPage(product: testProduct),
        ),
      );
      await tester.pumpAndSettle();

      // Verify "More from this seller" header is rendered
      expect(find.text('More from this seller'), findsOneWidget);

      // Verify ProductCard is rendered for the seller's product (same as similar products)
      expect(find.byType(ProductCard), findsWidgets);
      expect(find.text('Sony DualSense Controller'), findsAtLeastNWidgets(1));
    });

    test('Product.fromServerJson prioritizes business_name over business_branch_name and omits General category', () {
      final product = Product.fromServerJson({
        'id': 42,
        'product_name': 'iPhone 15 Pro Max',
        'brand_name': 'Apple',
        'business_name': 'Apple Authorized Reseller',
        'business_branch_name': 'Apple Authorized Reseller - Shar-e-Naw Branch',
        'unit_price': 95000,
        'currency_code': 'AFN',
      });

      expect(product.sellerBusiness, equals('Apple Authorized Reseller'));
      expect(product.brand, equals('Apple'));
      expect(product.category, isEmpty);
    });

    testWidgets('ProductCard shows business name with brand underneath and tapping business opens BusinessDetailPage', (tester) async {
      AppDataManager.instance.setTestData(
        businesses: const [
          BusinessItem(
            id: 'biz_apple',
            name: 'Apple Authorized Reseller',
            category: 'Electronics',
            address: 'Shar-e-Naw, Kabul',
            city: 'Kabul',
            icon: Icons.storefront_rounded,
            website: 'https://apple.example.com',
            phone: '+93700000000',
            whatsapp: '+93700000000',
            description: 'Official Apple partner in Kabul.',
            branches: [],
          ),
        ],
      );

      const appleProduct = Product(
        id: 'p_apple_1',
        name: 'iPhone 15 Pro Max',
        model: 'A3106 / 256GB',
        sellerBusiness: 'Apple Authorized Reseller',
        businessId: 'biz_apple',
        brand: 'Apple',
        category: '',
        price: '95,000 AFN',
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 240,
              height: 410,
              child: ProductCard(
                product: appleProduct,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Business name and brand name underneath (without "Brand:" prefix)
      expect(find.text('Apple Authorized Reseller'), findsOneWidget);
      expect(find.text('Apple'), findsOneWidget);
      expect(find.text('Brand: Apple'), findsNothing);

      // Tap the business header on ProductCard -> navigates to BusinessDetailPage
      await tester.tap(find.byKey(const ValueKey('product_card_business_p_apple_1')));
      await tester.pumpAndSettle();

      expect(find.byType(BusinessDetailPage), findsOneWidget);
      expect(find.text('Apple Authorized Reseller'), findsWidgets);
    });

    testWidgets('ProductDetailPage uses circular SellerAvatar, plain brand text, no General pill, and opens BusinessDetailPage on tap', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      AppDataManager.instance.setTestData(
        businesses: const [
          BusinessItem(
            id: 'biz_apple',
            name: 'Apple Authorized Reseller',
            category: 'Electronics',
            address: 'Shar-e-Naw, Kabul',
            city: 'Kabul',
            icon: Icons.storefront_rounded,
            website: 'https://apple.example.com',
            phone: '+93700000000',
            whatsapp: '+93700000000',
            description: 'Official Apple partner in Kabul.',
            branches: [],
          ),
        ],
      );

      const appleProduct = Product(
        id: 'p_apple_detail',
        name: 'iPhone 15 Pro Max',
        model: 'A3106 / 256GB',
        sellerBusiness: 'Apple Authorized Reseller',
        businessId: 'biz_apple',
        brand: 'Apple',
        category: 'General',
        price: '95,000 AFN',
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: ProductDetailPage(product: appleProduct),
        ),
      );
      await tester.pumpAndSettle();

      // 1. SellerAvatar inside the product details header is fully rounded (isSquare == false)
      final sellerAvatarFinder = find.descendant(
        of: find.byKey(const ValueKey('product_detail_business_row')),
        matching: find.byType(SellerAvatar),
      );
      expect(sellerAvatarFinder, findsOneWidget);
      final sellerAvatar = tester.widget<SellerAvatar>(sellerAvatarFinder);
      expect(sellerAvatar.isSquare, isFalse);

      // Verified tick next to the business name uses Icons.verified_rounded with Colors.green
      final verifiedIconFinder = find.descendant(
        of: find.byKey(const ValueKey('product_detail_business_row')),
        matching: find.byIcon(Icons.verified_rounded),
      );
      expect(verifiedIconFinder, findsOneWidget);
      final verifiedIcon = tester.widget<Icon>(verifiedIconFinder);
      expect(verifiedIcon.color, equals(Colors.green));

      // 2. Brand text is "Apple" (not "Brand: Apple")
      expect(find.text('Apple'), findsWidgets);
      expect(find.text('Brand: Apple'), findsNothing);

      // 3. "General" category badge is removed
      expect(find.text('General'), findsNothing);

      // 4. Tapping the seller business row opens BusinessDetailPage
      await tester.tap(find.byKey(const ValueKey('product_detail_business_row')));
      await tester.pumpAndSettle();

      expect(find.byType(BusinessDetailPage), findsOneWidget);
    });
  });
}
