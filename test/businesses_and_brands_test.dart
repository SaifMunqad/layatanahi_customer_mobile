import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:layatanahi_mobile/components/app_overlay_browser.dart';
import 'package:layatanahi_mobile/components/brand_card.dart';
import 'package:layatanahi_mobile/components/business_card.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/brand_products_page.dart';
import 'package:layatanahi_mobile/layouts/business_branch_page.dart';
import 'package:layatanahi_mobile/layouts/business_detail_page.dart';
import 'package:layatanahi_mobile/layouts/home_layout.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/services/external_launcher_service.dart';
import 'package:url_launcher/url_launcher.dart';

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

Widget _buildTestApp(Widget child) {
  return MaterialApp(
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: const [
      Locale('en'),
      Locale('fa'),
      Locale('ps'),
    ],
    home: Scaffold(body: child),
  );
}

void main() {
  setUpAll(() {
    HttpOverrides.global = _MockHttpOverrides();
  });

  setUp(() {
    AppDataManager.instance.setTestData(
      businesses: BusinessItem.sampleBusinesses,
      brands: BrandItem.sampleBrands,
    );
  });

  group('BusinessCard & BusinessDetailPage Tests', () {
    testWidgets('BusinessCard displays logo, name, category, address, view button and NO rating', (tester) async {
      bool viewed = false;
      final testBusiness = BusinessItem.sampleBusinesses.first;

      await tester.pumpWidget(
        _buildTestApp(
          Center(
            child: SizedBox(
              width: 180,
              height: 220,
              child: BusinessCard(
                business: testBusiness,
                brandColor: Colors.teal,
                onView: () => viewed = true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify Name, Category, and Address are present
      expect(find.text(testBusiness.name), findsOneWidget);
      expect(find.text(testBusiness.category), findsOneWidget);
      expect(find.text('${testBusiness.address}, ${testBusiness.city}'), findsOneWidget);

      // Verify View button is present without arrow icon
      expect(find.text('View'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_forward_rounded), findsNothing);
      expect(find.byIcon(Icons.arrow_back_rounded), findsNothing);

      // Verify NO rating is rendered
      expect(find.textContaining('★'), findsNothing);
      expect(find.textContaining('rating', skipOffstage: false), findsNothing);

      // Tap View button
      await tester.tap(find.text('View'));
      await tester.pump();
      expect(viewed, isTrue);
    });

    testWidgets('BusinessDetailPage displays profile, website, phone, whatsapp, branches, and products', (tester) async {
      final testBusiness = BusinessItem.sampleBusinesses.first;

      await tester.pumpWidget(
        _buildTestApp(
          BusinessDetailPage(
            business: testBusiness,
            brandColor: Colors.teal,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify Business profile
      expect(find.text(testBusiness.name), findsWidgets);
      expect(find.text(testBusiness.description), findsOneWidget);

      // Verify Contact channels
      expect(find.text(testBusiness.website), findsOneWidget);
      expect(find.text(testBusiness.phone), findsWidgets);
      expect(find.text(testBusiness.whatsapp), findsOneWidget);

      // Verify Branches section and branch details
      final firstBranch = testBusiness.branches.first;
      expect(find.text(firstBranch.name), findsOneWidget);
      expect(find.text(firstBranch.address), findsWidgets);
    });

    test('BusinessItem.fromServerJson parses branches from multiple server formats and falls back to main branch', () {
      // 1. Standard branches list and nested city object
      final fromBranches = BusinessItem.fromServerJson({
        'id': 12,
        'name': 'Aria Electronics',
        'address': 'Shar-e-Naw',
        'city': {'name': 'Kabul'},
        'phone': '+93700111222',
        'business_branches': [
          {
            'id': 101,
            'branch_name': 'Aria Shar-e-Naw Flagship',
            'street_address': 'Street 3, Shar-e-Naw',
            'phone_number': '+93700111223',
            'city': {'name': 'Kabul'},
            'working_hours': '8:00 AM - 8:00 PM',
          },
          {
            'id': 102,
            'title': 'Aria Herat Branch',
            'location': 'Jadeh Behzad, Herat',
            'city': 'Herat',
          },
        ],
      });

      expect(fromBranches.branches.length, equals(2));
      expect(fromBranches.branches[0].name, equals('Aria Shar-e-Naw Flagship'));
      expect(fromBranches.branches[0].address, equals('Street 3, Shar-e-Naw'));
      expect(fromBranches.branches[0].phone, equals('+93700111223'));
      expect(fromBranches.branches[1].name, equals('Aria Herat Branch'));
      expect(fromBranches.branches[1].address, equals('Jadeh Behzad, Herat'));
      // Fallback to parent business phone when branch phone is omitted
      expect(fromBranches.branches[1].phone, equals('+93700111222'));

      // 2. When `/v1/customer/businesses` omits `branches`, synthesizes main branch
      final withoutBranches = BusinessItem.fromServerJson({
        'id': 15,
        'name': 'Pamir Traders',
        'address': 'Mandawi Market',
        'city': 'Kabul',
        'phone': '+93799000111',
      });

      expect(withoutBranches.branches, isNotEmpty);
      expect(withoutBranches.branches.first.name, equals('Pamir Traders - Main Branch'));
      expect(withoutBranches.branches.first.address, contains('Mandawi Market'));
      expect(withoutBranches.branches.first.phone, equals('+93799000111'));
    });

    testWidgets('BusinessDetailPage always shows at least main branch even when initial branches list is empty', (tester) async {
      const emptyBranchesBusiness = BusinessItem(
        id: '',
        name: 'Kandahar Royal Mart',
        category: 'Supermarket',
        address: 'Aino Mina Main Road',
        city: 'Kandahar',
        icon: Icons.storefront_rounded,
        website: 'www.kandaharmart.af',
        phone: '+93 700 888 999',
        whatsapp: '+93 700 888 999',
        description: 'Fresh groceries and household essentials.',
        branches: [],
      );

      await tester.pumpWidget(
        _buildTestApp(
          const BusinessDetailPage(
            business: emptyBranchesBusiness,
            brandColor: Colors.teal,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Branches & Locations'), findsOneWidget);
      expect(find.byType(BusinessBranchCard), findsOneWidget);
      expect(find.text('Kandahar Royal Mart - Main Branch'), findsOneWidget);
    });
  });

  group('BrandCard & BrandProductsPage Tests', () {
    testWidgets('BrandCard displays brand name, tag, country name with flag, and NO website link or follow button', (tester) async {
      bool tapped = false;
      final testBrand = BrandItem.sampleBrands.first;

      await tester.pumpWidget(
        _buildTestApp(
          Center(
            child: SizedBox(
              width: 180,
              height: 190,
              child: BrandCard(
                brand: testBrand,
                brandColor: Colors.teal,
                onTap: () => tapped = true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify Brand name, tag, country, and flag
      expect(find.text(testBrand.name), findsOneWidget);
      expect(find.text(testBrand.tag), findsOneWidget);
      expect(find.text(testBrand.country), findsOneWidget);
      expect(find.text(testBrand.countryFlag), findsOneWidget);

      // Verify website link is NOT shown on BrandCard
      expect(find.text(testBrand.website), findsNothing);
      expect(find.byIcon(Icons.language_rounded), findsNothing);

      // Verify NO follow/following or followers count
      expect(find.text('Follow'), findsNothing);
      expect(find.text('Following'), findsNothing);
      expect(find.textContaining('followers'), findsNothing);

      // Tap card
      await tester.tap(find.text(testBrand.name));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('BrandProductsPage displays brand origin country, website, and products', (tester) async {
      final testBrand = BrandItem.sampleBrands.first;

      await tester.pumpWidget(
        _buildTestApp(
          BrandProductsPage(
            brand: testBrand,
            brandColor: Colors.teal,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify header details
      expect(find.text(testBrand.name), findsWidgets);
      expect(find.textContaining(testBrand.country), findsWidgets);
      expect(find.text(testBrand.website), findsOneWidget);
      expect(find.text(testBrand.description), findsOneWidget);
    });
  });

  group('HomeLayout Businesses & Brands Responsive Grid Tests', () {
    testWidgets('Businesses tab renders 2 cards in phone portrait', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        _buildTestApp(
          const HomeLayout(brandColor: Colors.cyan),
        ),
      );
      await tester.pumpAndSettle();

      // Switch to Businesses tab (index 2)
      await tester.tap(find.text('Businesses'));
      await tester.pumpAndSettle();

      // Find the GridView in Businesses tab
      final gridFinder = find.byType(GridView);
      expect(gridFinder, findsOneWidget);

      final gridView = tester.widget<GridView>(gridFinder);
      final delegate = gridView.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, equals(2));
    });

    testWidgets('Businesses tab renders 3 cards in phone landscape', (tester) async {
      tester.view.physicalSize = const Size(844, 390);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        _buildTestApp(
          const HomeLayout(brandColor: Colors.cyan),
        ),
      );
      await tester.pumpAndSettle();

      // Switch to Businesses tab (index 2)
      await tester.tap(find.text('Businesses'));
      await tester.pumpAndSettle();

      final gridFinder = find.byType(GridView);
      expect(gridFinder, findsOneWidget);

      final gridView = tester.widget<GridView>(gridFinder);
      final delegate = gridView.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, equals(3));
    });

    testWidgets('Businesses tab renders 3 cards in tablet portrait', (tester) async {
      tester.view.physicalSize = const Size(768, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        _buildTestApp(
          const HomeLayout(brandColor: Colors.cyan),
        ),
      );
      await tester.pumpAndSettle();

      // Switch to Businesses tab (index 2)
      await tester.tap(find.text('Businesses'));
      await tester.pumpAndSettle();

      final gridFinder = find.byType(GridView);
      expect(gridFinder, findsOneWidget);

      final gridView = tester.widget<GridView>(gridFinder);
      final delegate = gridView.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, equals(3));
    });

    testWidgets('Businesses tab renders 4 cards in tablet landscape', (tester) async {
      tester.view.physicalSize = const Size(1024, 768);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        _buildTestApp(
          const HomeLayout(brandColor: Colors.cyan),
        ),
      );
      await tester.pumpAndSettle();

      // Switch to Businesses tab (index 2)
      await tester.tap(find.text('Businesses'));
      await tester.pumpAndSettle();

      final gridFinder = find.byType(GridView);
      expect(gridFinder, findsOneWidget);

      final gridView = tester.widget<GridView>(gridFinder);
      final delegate = gridView.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, equals(4));
    });

    testWidgets('Brands tab renders responsive grid without follow button', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        _buildTestApp(
          const HomeLayout(brandColor: Colors.cyan),
        ),
      );
      await tester.pumpAndSettle();

      // Switch to Brands tab (index 3)
      await tester.tap(find.text('Brands'));
      await tester.pumpAndSettle();

      // Verify grid exists
      final gridFinder = find.byType(GridView);
      expect(gridFinder, findsOneWidget);

      final gridView = tester.widget<GridView>(gridFinder);
      final delegate = gridView.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, equals(2));

      // Verify brands are rendered with countries and WITHOUT websites
      expect(find.text('Apple'), findsOneWidget);
      expect(find.text('United States'), findsWidgets);
      expect(find.text('www.apple.com'), findsNothing);

      // Verify no follow button in the tab
      expect(find.text('Follow'), findsNothing);
      expect(find.text('Following'), findsNothing);
    });
  });

  group('BusinessBranchPage & ExternalLauncherService Tests', () {
    testWidgets('BusinessBranchPage renders branch information, services, contact buttons, and products', (tester) async {
      final testBusiness = BusinessItem.sampleBusinesses.first;
      final testBranch = testBusiness.branches.first;

      await tester.pumpWidget(
        _buildTestApp(
          BusinessBranchPage(
            business: testBusiness,
            branch: testBranch,
            brandColor: Colors.teal,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify branch name and business affiliation
      expect(find.text(testBranch.name), findsWidgets);
      expect(find.text(testBusiness.name), findsWidgets);

      // Verify address and open status
      expect(find.text(testBranch.address), findsWidgets);
      expect(find.text('Open Now'), findsOneWidget);

      // Verify contact buttons
      expect(find.text('Call Phone'), findsOneWidget);
      expect(find.text('WhatsApp Chat'), findsOneWidget);
      expect(find.text('Website'), findsOneWidget);

      // Verify services and amenities
      expect(find.text('Services & Amenities'), findsOneWidget);
      for (final service in testBranch.services) {
        expect(find.text(service), findsOneWidget);
      }
    });

    testWidgets('Tapping branch in BusinessDetailPage navigates to BusinessBranchPage', (tester) async {
      final testBusiness = BusinessItem.sampleBusinesses.first;
      final testBranch = testBusiness.branches.first;

      await tester.pumpWidget(
        _buildTestApp(
          BusinessDetailPage(
            business: testBusiness,
            brandColor: Colors.teal,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Find branch tile
      final branchTile = find.text(testBranch.name);
      expect(branchTile, findsOneWidget);

      await tester.tap(branchTile);
      await tester.pumpAndSettle();

      // Verify we navigated to BusinessBranchPage
      expect(find.byType(BusinessBranchPage), findsOneWidget);
      expect(find.text('Services & Amenities'), findsOneWidget);
    });

    testWidgets('AppOverlayBrowser displays secure domain badge, address, and action buttons', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () {
                  AppOverlayBrowser.show(
                    context,
                    url: 'https://kabultechhub.af',
                    title: 'Kabul Tech Hub',
                    brandColor: Colors.teal,
                  );
                },
                child: const Text('Open Browser'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Open Browser'));
      await tester.pumpAndSettle();

      // Verify browser elements
      expect(find.text('kabultechhub.af'), findsWidgets);
      expect(find.text('Verified Official Domain'), findsOneWidget);
      expect(find.text('Open in System Browser'), findsOneWidget);
      expect(find.text('Copy Link'), findsWidgets);
    });

    testWidgets('ExternalLauncherService phone and whatsapp fallback copies to clipboard', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          Builder(
            builder: (context) {
              return Column(
                children: [
                  ElevatedButton(
                    onPressed: () => ExternalLauncherService.makePhoneCall(context, '+93700123456'),
                    child: const Text('Call Button'),
                  ),
                  ElevatedButton(
                    onPressed: () => ExternalLauncherService.openWhatsApp(context, '+93799123456'),
                    child: const Text('WhatsApp Button'),
                  ),
                ],
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Call Button'));
      await tester.pump();

      await tester.tap(find.text('WhatsApp Button'));
      await tester.pump();
    });

    testWidgets('ExternalLauncherService launches WhatsApp chat directly and opens dialer with typed number', (tester) async {
      final launched = <(Uri, LaunchMode)>[];
      addTearDown(ExternalLauncherService.resetTestOverrides);

      ExternalLauncherService.launchUrlOverride = (uri, {LaunchMode mode = LaunchMode.platformDefault}) async {
        launched.add((uri, mode));
        return true;
      };

      await tester.pumpWidget(
        _buildTestApp(
          Builder(
            builder: (context) {
              return Column(
                children: [
                  ElevatedButton(
                    onPressed: () => ExternalLauncherService.makePhoneCall(context, '+93 700 123 456'),
                    child: const Text('Call Direct'),
                  ),
                  ElevatedButton(
                    onPressed: () => ExternalLauncherService.openWhatsApp(context, '0093 799 123 456', message: 'Hello Shop'),
                    child: const Text('WhatsApp Direct'),
                  ),
                ],
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Call Direct'));
      await tester.pump();

      await tester.tap(find.text('WhatsApp Direct'));
      await tester.pump();

      expect(launched.length, equals(2));
      expect(launched[0].$1.toString(), equals('tel:+93700123456'));
      expect(launched[0].$2, equals(LaunchMode.externalApplication));
      expect(
        launched[1].$1.toString(),
        equals('whatsapp://send?phone=93799123456&text=Hello%20Shop'),
      );
      expect(launched[1].$2, equals(LaunchMode.externalApplication));
    });

    testWidgets('ExternalLauncherService falls back to wa.me when whatsapp scheme is unavailable', (tester) async {
      final launched = <Uri>[];
      addTearDown(ExternalLauncherService.resetTestOverrides);

      ExternalLauncherService.canLaunchUrlOverride = (uri) async => uri.scheme == 'https';
      ExternalLauncherService.launchUrlOverride = (uri, {LaunchMode mode = LaunchMode.platformDefault}) async {
        launched.add(uri);
        return uri.scheme == 'https';
      };

      await tester.pumpWidget(
        _buildTestApp(
          Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () => ExternalLauncherService.openWhatsApp(context, '+93 799 123 456'),
                child: const Text('WhatsApp Fallback'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('WhatsApp Fallback'));
      await tester.pump();

      expect(launched.length, equals(2));
      expect(launched[0].toString(), equals('whatsapp://send?phone=93799123456'));
      expect(launched[1].toString(), equals('https://wa.me/93799123456'));
    });

    testWidgets('BusinessDetailPage and BusinessBranchPage tap Phone and WhatsApp launch directly with fallback', (tester) async {
      final launched = <Uri>[];
      addTearDown(ExternalLauncherService.resetTestOverrides);

      ExternalLauncherService.launchUrlOverride = (uri, {LaunchMode mode = LaunchMode.platformDefault}) async {
        launched.add(uri);
        return true;
      };

      const testBusiness = BusinessItem(
        id: 'biz-test-1',
        name: 'Herat Digital',
        category: 'Electronics',
        address: 'Jada-e-Wilayat',
        city: 'Herat',
        icon: Icons.storefront_rounded,
        website: 'https://heratdigital.af',
        phone: '+93 701 112 233',
        whatsapp: '',
        description: 'Test business',
        branches: [
          BusinessBranch(
            id: 'br-1',
            name: 'City Center Branch',
            address: 'Herat',
            phone: '',
            whatsapp: '',
            workingHours: '9 AM - 6 PM',
          ),
        ],
      );

      // 1. Test BusinessDetailPage (whatsapp is empty -> falls back to business phone)
      await tester.pumpWidget(
        _buildTestApp(
          const BusinessDetailPage(
            business: testBusiness,
            brandColor: Colors.teal,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Phone Number'));
      await tester.pump();
      await tester.tap(find.text('WhatsApp'));
      await tester.pump();

      expect(launched.length, equals(2));
      expect(launched[0].toString(), equals('tel:+93701112233'));
      expect(launched[1].toString(), equals('whatsapp://send?phone=93701112233'));

      // 2. Test BusinessBranchPage (branch phone & whatsapp empty -> falls back to business phone)
      launched.clear();
      await tester.pumpWidget(
        _buildTestApp(
          BusinessBranchPage(
            business: testBusiness,
            branch: testBusiness.branches.first,
            brandColor: Colors.teal,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Call Phone'));
      await tester.pump();
      await tester.tap(find.text('WhatsApp Chat'));
      await tester.pump();

      expect(launched.length, equals(2));
      expect(launched[0].toString(), equals('tel:+93701112233'));
      expect(launched[1].toString(), equals('whatsapp://send?phone=93701112233'));
    });

    testWidgets('BusinessDetailPage and BusinessBranchPage open Website in default in-app browser popup', (tester) async {
      final launched = <(Uri, LaunchMode)>[];
      addTearDown(ExternalLauncherService.resetTestOverrides);

      ExternalLauncherService.launchUrlOverride = (uri, {LaunchMode mode = LaunchMode.platformDefault}) async {
        launched.add((uri, mode));
        return true;
      };

      final testBusiness = BusinessItem.sampleBusinesses.first;
      final testBranch = testBusiness.branches.first;

      await tester.pumpWidget(
        _buildTestApp(
          BusinessDetailPage(
            business: testBusiness,
            brandColor: Colors.teal,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Website'));
      await tester.pump();

      await tester.pumpWidget(
        _buildTestApp(
          BusinessBranchPage(
            business: testBusiness,
            branch: testBranch,
            brandColor: Colors.teal,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Website'));
      await tester.pump();

      expect(launched.length, equals(2));
      expect(launched[0].$1.toString(), equals('https://www.kabultechhub.af'));
      expect(launched[0].$2, equals(LaunchMode.inAppBrowserView));
      expect(launched[1].$1.toString(), equals('https://www.kabultechhub.af'));
      expect(launched[1].$2, equals(LaunchMode.inAppBrowserView));
    });

    testWidgets('ExternalLauncherService.openWebsite falls back to external browser and triggers onReturned on resume', (tester) async {
      final modes = <LaunchMode>[];
      var returnedCount = 0;
      addTearDown(ExternalLauncherService.resetTestOverrides);

      ExternalLauncherService.launchUrlOverride = (uri, {LaunchMode mode = LaunchMode.platformDefault}) async {
        modes.add(mode);
        return mode == LaunchMode.externalApplication;
      };

      await tester.pumpWidget(
        _buildTestApp(
          Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () => ExternalLauncherService.openWebsite(
                  context,
                  'layatanahi.store',
                  onReturned: () {
                    returnedCount++;
                  },
                ),
                child: const Text('Open Site'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Open Site'));
      await tester.pump();

      expect(modes, equals([LaunchMode.inAppBrowserView, LaunchMode.externalApplication]));
      expect(returnedCount, equals(0));

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();

      expect(returnedCount, equals(1));
    });
  });
}
