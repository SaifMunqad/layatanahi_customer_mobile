import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:layatanahi_mobile/components/app_avatar.dart';
import 'package:layatanahi_mobile/layouts/ai_layout.dart';
import 'package:layatanahi_mobile/layouts/app_layout.dart';
import 'package:layatanahi_mobile/layouts/discover_layout.dart';
import 'package:layatanahi_mobile/layouts/message_layout.dart';
import 'package:layatanahi_mobile/layouts/notification_layout.dart';
import 'package:layatanahi_mobile/layouts/profile_layout.dart';
import 'package:layatanahi_mobile/widgets/app_bottom_nav_bar.dart';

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

  group('Main Layout Icon, Top Bar, and 5-Nav Destinations Tests', () {
    testWidgets('Portrait: displays profile on top start, infinity icon in center, and search on top end', (tester) async {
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

      // Infinity icon is displayed in center of HomeLayout top bar
      final infinityFinder = find.byIcon(Icons.all_inclusive_rounded);
      expect(infinityFinder, findsAtLeastNWidgets(1));

      // Profile avatar on top start
      final profileAvatarFinder = find.descendant(
        of: find.byType(SliverAppBar),
        matching: find.byType(UserAvatar),
      );
      expect(profileAvatarFinder, findsOneWidget);

      // Search button on top end
      final searchButtonFinder = find.descendant(
        of: find.byType(SliverAppBar),
        matching: find.byIcon(Icons.search_rounded),
      );
      expect(searchButtonFinder, findsOneWidget);
    });

    testWidgets('Portrait: tapping top end search icon opens Discover tab and focuses search input', (tester) async {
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

      // Tap top end search button
      final searchButtonFinder = find.descendant(
        of: find.byType(SliverAppBar),
        matching: find.byIcon(Icons.search_rounded),
      );
      await tester.tap(searchButtonFinder);
      await tester.pumpAndSettle();

      // Discover tab is active and visible
      expect(find.byType(DiscoverLayout), findsOneWidget);

      // SearchBar in DiscoverLayout is focused
      final searchBarFinder = find.byType(SearchBar);
      expect(searchBarFinder, findsOneWidget);
      final searchBarWidget = tester.widget<SearchBar>(searchBarFinder);
      expect(searchBarWidget.focusNode?.hasFocus, isTrue);
    });

    testWidgets('Portrait: tapping top start profile avatar opens ProfileLayout', (tester) async {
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

      final profileAvatarFinder = find.descendant(
        of: find.byType(SliverAppBar),
        matching: find.byType(UserAvatar),
      );
      await tester.tap(profileAvatarFinder);
      await tester.pumpAndSettle();

      expect(find.byType(ProfileLayout), findsOneWidget);
    });

    testWidgets('Landscape: profile and infinity icon go to navigation bar while search is hidden', (tester) async {
      // 852 x 393 landscape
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

      // Navigation rail is displayed
      final railFinder = find.byType(AppNavRail);
      expect(railFinder, findsOneWidget);

      // Infinity icon is in navigation rail at top
      final infinityInRail = find.descendant(
        of: railFinder,
        matching: find.byIcon(Icons.all_inclusive_rounded),
      );
      expect(infinityInRail, findsOneWidget);

      // Profile avatar is in navigation rail at bottom
      final profileInRail = find.descendant(
        of: railFinder,
        matching: find.byType(UserAvatar),
      );
      expect(profileInRail, findsOneWidget);

      // Search icon is HIDDEN (does not exist in rail or HomeLayout toolbar)
      final searchInRail = find.descendant(
        of: railFinder,
        matching: find.byIcon(Icons.search_rounded),
      );
      expect(searchInRail, findsNothing);

      final searchInHomeAppBar = find.descendant(
        of: find.byType(SliverAppBar),
        matching: find.byIcon(Icons.search_rounded),
      );
      expect(searchInHomeAppBar, findsNothing);

      // Tapping profile in rail opens ProfileLayout
      await tester.tap(profileInRail);
      await tester.pumpAndSettle();
      expect(find.byType(ProfileLayout), findsOneWidget);
    });

    testWidgets('5 Navigations: Home, Discover, AI, Notification, Message with business branches', (tester) async {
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

      final navBarFinder = find.byType(AppBottomNavBar);
      expect(navBarFinder, findsOneWidget);

      // Verify all 5 nav icons exist
      expect(find.byIcon(Icons.home_outlined), findsNothing); // 0 is selected, so filled home
      expect(find.byIcon(Icons.home_rounded), findsOneWidget);
      expect(find.byIcon(Icons.explore_outlined), findsOneWidget);
      expect(find.byIcon(Icons.auto_awesome_outlined), findsOneWidget);
      expect(find.byIcon(Icons.notifications_none_rounded), findsOneWidget);
      expect(find.byIcon(Icons.chat_bubble_outline_rounded), findsOneWidget);

      // Switch to AI tab (index 2)
      await tester.tap(find.byIcon(Icons.auto_awesome_outlined));
      await tester.pumpAndSettle();
      expect(find.byType(AiLayout), findsOneWidget);
      expect(find.text('Layatanahi AI'), findsOneWidget);

      // Switch to Notification tab (index 3)
      await tester.tap(find.byIcon(Icons.notifications_none_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(NotificationLayout), findsOneWidget);

      // Switch to Message tab (index 4)
      await tester.tap(find.byIcon(Icons.chat_bubble_outline_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(MessageLayout), findsOneWidget);
      expect(find.text('Messages'), findsOneWidget);
      expect(find.text('Direct messaging with verified business branches'), findsOneWidget);
      expect(find.textContaining('Shar-e-Naw Branch'), findsOneWidget);

      // Tap on a business branch thread to open branch chat
      await tester.tap(find.textContaining('Shar-e-Naw Branch').first);
      await tester.pumpAndSettle();
      expect(find.byType(BranchChatPage), findsOneWidget);
      expect(find.textContaining('Kabul Tech Hub'), findsAtLeastNWidgets(1));
    });
  });
}
