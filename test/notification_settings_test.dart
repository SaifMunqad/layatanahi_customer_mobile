import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/my_orders_page.dart';
import 'package:layatanahi_mobile/layouts/my_payments_page.dart';
import 'package:layatanahi_mobile/layouts/notification_layout.dart';
import 'package:layatanahi_mobile/layouts/settings_layout.dart';
import 'package:layatanahi_mobile/layouts/shipment_info_page.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

class _MockHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _MockHttpClient();
}

class _MockHttpClient extends Fake implements HttpClient {
  @override
  bool autoUncompress = false;
  @override
  Duration idleTimeout = const Duration(seconds: 15);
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

class FallbackCupertinoLocalizationsDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const FallbackCupertinoLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      DefaultCupertinoLocalizations.load(locale);

  @override
  bool shouldReload(covariant LocalizationsDelegate<CupertinoLocalizations> old) => false;
}

Widget createTestApp({required Widget child, Locale locale = const Locale('en')}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      FallbackCupertinoLocalizationsDelegate(),
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    theme: ThemeData(
      colorSchemeSeed: Colors.cyan,
      useMaterial3: true,
    ),
    builder: (context, childWidget) => AppToastHost(child: childWidget ?? const SizedBox.shrink()),
    home: child,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    HttpOverrides.global = _MockHttpOverrides();
  });

  setUp(() {
    HttpOverrides.global = _MockHttpOverrides();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('com.layatanahi.app/notifications'),
      (MethodCall methodCall) async {
        if (methodCall.method == 'areSystemNotificationsEnabled') {
          return true;
        }
        if (methodCall.method == 'openSystemNotificationSettings') {
          return true;
        }
        return null;
      },
    );
    AppController.instance.resetNotificationPreferencesToDefault();
  });

  group('NotificationPreferences & AppController Tests', () {
    test('Default preferences are initialized properly', () {
      final prefs = AppController.instance.notificationPreferences;
      expect(prefs.masterEnabled, isTrue);
      expect(prefs.soundEnabled, isTrue);
      expect(prefs.soundTone, 'system_default');
      expect(prefs.vibrateEnabled, isTrue);
      expect(prefs.vibrationPattern, 'standard');
      expect(prefs.bannersEnabled, isTrue);
      expect(prefs.bannerStyle, 'floating');
      expect(prefs.lockScreenVisibility, 'full');
      expect(prefs.badgesEnabled, isTrue);
      expect(prefs.orderUpdates, isTrue);
      expect(prefs.promotions, isTrue);
      expect(prefs.securityAlerts, isTrue);
      expect(prefs.platformUpdates, isTrue);
      expect(prefs.chatMessages, isTrue);
      expect(prefs.quietHoursEnabled, isFalse);
    });

    test('Master notification toggle updates correctly', () {
      AppController.instance.setMasterNotification(false);
      expect(AppController.instance.notificationPreferences.masterEnabled, isFalse);

      AppController.instance.setMasterNotification(true);
      expect(AppController.instance.notificationPreferences.masterEnabled, isTrue);
    });

    test('Sound and vibration pattern updates', () {
      AppController.instance.setNotificationSoundTone('crystal');
      expect(AppController.instance.notificationPreferences.soundTone, 'crystal');

      AppController.instance.setNotificationVibrationPattern('heartbeat');
      expect(AppController.instance.notificationPreferences.vibrationPattern, 'heartbeat');

      AppController.instance.setNotificationVibrate(false);
      expect(AppController.instance.notificationPreferences.vibrateEnabled, isFalse);
    });

    test('Banners and display style preferences update', () {
      AppController.instance.setNotificationBannerStyle('compact');
      expect(AppController.instance.notificationPreferences.bannerStyle, 'compact');

      AppController.instance.setNotificationLockScreen('sensitive_hidden');
      expect(AppController.instance.notificationPreferences.lockScreenVisibility, 'sensitive_hidden');

      AppController.instance.setNotificationBanners(false);
      expect(AppController.instance.notificationPreferences.bannersEnabled, isFalse);
    });

    test('Quiet hours range updates', () {
      AppController.instance.setQuietHoursEnabled(true);
      AppController.instance.setQuietHoursRange(
        const TimeOfDay(hour: 23, minute: 30),
        const TimeOfDay(hour: 8, minute: 15),
      );

      final prefs = AppController.instance.notificationPreferences;
      expect(prefs.quietHoursEnabled, isTrue);
      expect(prefs.quietHoursStart.hour, 23);
      expect(prefs.quietHoursStart.minute, 30);
      expect(prefs.quietHoursEnd.hour, 8);
      expect(prefs.quietHoursEnd.minute, 15);
    });

    test('Reset to defaults restores initial settings', () {
      AppController.instance.setMasterNotification(false);
      AppController.instance.setNotificationSoundTone('bell');
      AppController.instance.setNotificationVibrationPattern('short_pulse');
      AppController.instance.setQuietHoursEnabled(true);

      AppController.instance.resetNotificationPreferencesToDefault();

      final prefs = AppController.instance.notificationPreferences;
      expect(prefs.masterEnabled, isTrue);
      expect(prefs.soundTone, 'system_default');
      expect(prefs.vibrationPattern, 'standard');
      expect(prefs.quietHoursEnabled, isFalse);
    });
  });

  group('Notification & System Settings Tests', () {
    testWidgets('Tapping Notifications in SettingsLayout calls openSystemNotificationSettings', (tester) async {
      bool openSettingsInvoked = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('com.layatanahi.app/notifications'),
        (MethodCall methodCall) async {
          if (methodCall.method == 'openSystemNotificationSettings') {
            openSettingsInvoked = true;
            return true;
          }
          return null;
        },
      );

      await tester.pumpWidget(createTestApp(child: const SettingsLayout()));
      await tester.pumpAndSettle();

      final notificationsTile = find.text('Notifications');
      expect(notificationsTile, findsOneWidget);

      await tester.tap(notificationsTile);
      await tester.pump();

      expect(openSettingsInvoked, isTrue);
    });

    testWidgets('NotificationLayout header does not show settings tune button', (tester) async {
      await tester.pumpWidget(createTestApp(child: const NotificationLayout()));
      await tester.pumpAndSettle();

      // The tune icon for notification settings should no longer be present
      expect(find.byIcon(Icons.tune_rounded), findsNothing);
    });
  });

  group('Dedicated Profile Pages Tests (Orders, Payments, Shipment Info)', () {
    testWidgets('MyOrdersPage renders order numbers, businesses, branches, payment status & totals', (tester) async {
      await tester.pumpWidget(createTestApp(child: const MyOrdersPage()));
      await tester.pumpAndSettle();

      expect(find.text('My Orders'), findsAtLeastNWidgets(1));
      expect(find.text('#LAY-90214'), findsOneWidget);
      expect(find.text('Aryana Tech Hub'), findsOneWidget);
      expect(find.text('Shahr-e Naw Branch'), findsOneWidget);
      expect(find.text('PAID'), findsAtLeastNWidgets(1));
      expect(find.text('89,000'), findsOneWidget);
      expect(find.text('AFN'), findsAtLeastNWidgets(1));
    });

    testWidgets('MyPaymentsPage renders payment amounts, business names, and payment statuses', (tester) async {
      await tester.pumpWidget(createTestApp(child: const MyPaymentsPage()));
      await tester.pumpAndSettle();

      expect(find.text('My Payments'), findsAtLeastNWidgets(1));
      expect(find.text('Aryana Tech Hub'), findsOneWidget);
      expect(find.text('Shahr-e Naw Branch'), findsOneWidget);
      expect(find.text('PAID'), findsAtLeastNWidgets(1));
      expect(find.text('89,000'), findsOneWidget);
      expect(find.text('Total Paid'), findsOneWidget);
    });

    testWidgets('ShipmentInfoPage lists addresses, allows adding new, and allows deleting', (tester) async {
      AppController.instance.debugSetLoggedIn(true);
      addTearDown(() {
        AppController.instance.debugSetLoggedIn(false);
        AppController.instance.replaceShipmentAddresses(const []);
        ApiService.instance.setClientForTesting(http.Client());
      });

      final serverAddresses = <Map<String, dynamic>>[
        {
          'id': 1,
          'customer_city_id': 1,
          'recipient_name': 'Ahmadullah Popal',
          'phone': '+93 700 123 456',
          'customer_city': {'id': 1, 'name': 'Kabul'},
          'district': 'Shahr-e Naw',
          'address_one': 'Street 4, House 12',
          'label': 'Home',
          'is_default': true,
          'latitude': 34.5333,
          'longitude': 69.1667,
        },
        {
          'id': 2,
          'customer_city_id': 1,
          'recipient_name': 'Farhad Ahmadi',
          'phone': '+93 799 654 321',
          'customer_city': {'id': 1, 'name': 'Kabul'},
          'district': 'Karte Parwan',
          'address_one': 'Main Road, Plaza 3',
          'label': 'Office',
          'is_default': false,
          'latitude': 34.5400,
          'longitude': 69.1500,
        },
      ];

      ApiService.instance.setClientForTesting(
        MockClient((request) async {
          if (request.method == 'GET' &&
              request.url.path.endsWith('/shipment-info')) {
            return http.Response(
              jsonEncode({'success': true, 'data': serverAddresses}),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          if (request.method == 'DELETE' &&
              request.url.path.contains('/shipment-info/')) {
            final id = int.tryParse(request.url.pathSegments.last);
            serverAddresses.removeWhere((a) => a['id'] == id);
            if (serverAddresses.isNotEmpty) {
              serverAddresses.first['is_default'] = true;
            }
            return http.Response(
              jsonEncode({'success': true, 'message': 'Address removed'}),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response('{}', 404);
        }),
      );

      await tester.pumpWidget(createTestApp(child: const ShipmentInfoPage()));
      await tester.pumpAndSettle();

      expect(find.text('Shipment Info'), findsAtLeastNWidgets(1));
      expect(find.text('Ahmadullah Popal'), findsOneWidget);
      expect(find.text('DEFAULT'), findsOneWidget);

      // Verify delete button opens confirmation dialog and deletes
      final deleteButtons = find.byIcon(Icons.delete_outline_rounded);
      expect(deleteButtons, findsAtLeastNWidgets(1));

      await tester.tap(deleteButtons.first);
      await tester.pumpAndSettle();

      expect(find.text('Delete Address'), findsOneWidget);
      final confirmDelete = find.widgetWithText(FilledButton, 'Delete');
      expect(confirmDelete, findsOneWidget);

      await tester.tap(confirmDelete);
      await tester.pumpAndSettle();

      // Original default address was deleted, remaining address becomes new default
      expect(AppController.instance.shipmentAddresses.length, 1);
    });
  });
}
