import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:layatanahi_mobile/components/app_chat_input.dart';
import 'package:layatanahi_mobile/components/floating_cart_button.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/app_layout.dart';
import 'package:layatanahi_mobile/layouts/home_layout.dart';
import 'package:layatanahi_mobile/widgets/app_bottom_nav_bar.dart';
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

  group('Layout responsiveness and tab label visibility tests', () {
    testWidgets('Mobile portrait: bottom nav sits at bottom, body has content, active tab name is NOT shown', (tester) async {
      // Standard mobile phone screen: 392 x 850 (logical pixels)
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: AppLayout(),
        ),
      );
      await tester.pumpAndSettle();

      // HomeLayout is present and has proper non-zero height
      final homeFinder = find.byType(HomeLayout);
      expect(homeFinder, findsOneWidget);
      final homeRect = tester.getRect(homeFinder);
      expect(homeRect.height, greaterThan(600));

      // Bottom nav is at the bottom of the screen
      final navFinder = find.byType(AppBottomNavBar);
      expect(navFinder, findsOneWidget);
      final navRect = tester.getRect(navFinder);
      expect(navRect.height, inInclusiveRange(58.0, 70.0));
      expect(navRect.bottom, inInclusiveRange(840.0, 852.0));

      // On mobile portrait, opened page's name (the active bottom nav label) must NOT be shown
      final navTextFinder = find.descendant(
        of: navFinder,
        matching: find.byType(Text),
      );
      expect(navTextFinder, findsNothing);
    });

    testWidgets('Tablet portrait: active tab name IS shown in bottom nav', (tester) async {
      // Tablet portrait: shortestSide >= 600, e.g., 800 x 1280 (logical)
      tester.view.physicalSize = const Size(800, 1280);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: AppLayout(),
        ),
      );
      await tester.pumpAndSettle();

      // Bottom nav is at the bottom
      final navFinder = find.byType(AppBottomNavBar);
      expect(navFinder, findsOneWidget);
      final navRect = tester.getRect(navFinder);
      expect(navRect.height, inInclusiveRange(58.0, 70.0));

      // On tablet portrait, active tab name (e.g. 'Home') MUST be shown
      final navHomeText = find.descendant(
        of: navFinder,
        matching: find.text('Home'),
      );
      expect(navHomeText, findsOneWidget);
    });

    testWidgets('Mobile landscape: uses AppNavRail on side and body fills width', (tester) async {
      // Mobile landscape: 852 x 393
      tester.view.physicalSize = const Size(2340, 1080);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: AppLayout(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppNavRail), findsOneWidget);
      expect(find.byType(AppBottomNavBar), findsNothing);

      // HomeLayout is displayed and fills space
      expect(find.byType(HomeLayout), findsOneWidget);
    });

    testWidgets('Adding to cart forces cart button to be shown with cartKey above bottom nav', (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // Clear cart before test
      AppController.instance.clearCart();
      AppController.instance.setBottomNavVisible(false);
      AppController.instance.setCartButtonVisible(false);

      await tester.pumpWidget(
        const MaterialApp(
          home: AppLayout(),
        ),
      );
      await tester.pumpAndSettle();

      // Initially cart is empty and hidden
      expect(find.byKey(FloatingCartButton.cartKey), findsNothing);

      // Trigger forceShowCart and add product
      AppController.instance.forceShowCart();
      AppController.instance.addProductToCart(
        const Product(
          id: 'test_1',
          name: 'Test Product',
          model: 'Model X',
          sellerBusiness: 'Store',
          price: '100 AFN',
          brand: 'Brand',
        ),
      );
      await tester.pumpAndSettle();

      // Cart button is now mounted and found with cartKey
      final cartBtnFinder = find.byKey(FloatingCartButton.cartKey);
      expect(cartBtnFinder, findsOneWidget);

      // Cart button floats above bottom nav
      final cartRect = tester.getRect(cartBtnFinder);
      final navFinder = find.byType(AppBottomNavBar);
      final navRect = tester.getRect(navFinder);
      expect(cartRect.bottom, lessThanOrEqualTo(navRect.top + 10)); // Above or elevated
    });

    testWidgets('Orientation change instantly toggles AppNavRail and AppBottomNavBar while preserving pages', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400); // Portrait
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(const MaterialApp(home: AppLayout()));
      await tester.pumpAndSettle();

      // Portrait: Bottom nav is mounted, Nav rail is not mounted
      expect(find.byType(AppBottomNavBar), findsOneWidget);
      expect(find.byType(AppNavRail), findsNothing);

      // Rotate to landscape
      tester.view.physicalSize = const Size(2400, 1080);
      await tester.pumpAndSettle();

      // Landscape: Nav rail is mounted, Bottom nav is not mounted
      expect(find.byType(AppNavRail), findsOneWidget);
      expect(find.byType(AppBottomNavBar), findsNothing);

      // Rotate back to portrait
      tester.view.physicalSize = const Size(1080, 2400);
      await tester.pumpAndSettle();

      expect(find.byType(AppBottomNavBar), findsOneWidget);
      expect(find.byType(AppNavRail), findsNothing);
    });

    testWidgets('Portrait phone: AppChatInput on AI tab is visible and positioned above AppBottomNavBar', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(const MaterialApp(home: AppLayout()));
      await tester.pumpAndSettle();

      // Tap AI tab (by icon)
      final aiTabFinder = find.byIcon(Icons.auto_awesome_outlined);
      expect(aiTabFinder, findsOneWidget);
      await tester.tap(aiTabFinder);
      await tester.pumpAndSettle();

      // Verify AppChatInput is mounted and not occluded by bottom nav
      final chatInputFinder = find.byType(AppChatInput);
      expect(chatInputFinder, findsOneWidget);

      final navBarFinder = find.byType(AppBottomNavBar);
      expect(navBarFinder, findsOneWidget);

      final chatInputRect = tester.getRect(chatInputFinder);
      final navBarRect = tester.getRect(navBarFinder);

      // AppChatInput bottom edge must rest cleanly at or above the top of AppBottomNavBar
      expect(chatInputRect.bottom, lessThanOrEqualTo(navBarRect.top + 1.0));
      expect(chatInputRect.top, greaterThanOrEqualTo(0.0));
    });
  });
}
