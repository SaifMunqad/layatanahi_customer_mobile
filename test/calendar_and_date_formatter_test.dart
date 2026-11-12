import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/settings_layout.dart';
import 'package:layatanahi_mobile/services/app_database.dart';
import 'package:layatanahi_mobile/services/app_date_formatter.dart';
import 'package:layatanahi_mobile/services/device_info_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Widget _buildTestApp(Widget child, [Locale locale = const Locale('en')]) {
  return MaterialApp(
    navigatorKey: AppToast.navigatorKey,
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      ...AppLocalizations.localizationsDelegates,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: AppToastHost(child: child),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await AppDatabase.instance.init(dbName: inMemoryDatabasePath);
    AppDatabase.instance.setSession(userId: 'test_calendar_user', languageCode: 'en');
  });

  tearDownAll(() async {
    await AppDatabase.instance.close();
  });

  group('DeviceInfoService Tests', () {
    test('getDeviceModelName and getDefaultPasskeyName return formatted device names', () async {
      DeviceInfoService.instance.setMockModelName('Pixel 9 Pro');

      final model = await DeviceInfoService.instance.getDeviceModelName();
      expect(model, equals('Pixel 9 Pro'));

      final passkeyName = await DeviceInfoService.instance.getDefaultPasskeyName();
      expect(passkeyName, equals('My Pixel 9 Pro'));
    });
  });

  group('AppDateFormatter Calendar Conversion Tests', () {
    test('Converts Gregorian to Solar Hijri (Afghanistan / Persian) correctly', () {
      // 2026-11-12 is 21 or 22 Aqrab 1405
      final j1 = AppDateFormatter.gregorianToJalali(2026, 11, 12);
      expect(j1.year, equals(1405));
      expect(j1.month, equals(8)); // Aqrab
      expect(j1.day, equals(21));

      // Nowruz: 2024-03-20 is 1 Hamal 1403
      final j2 = AppDateFormatter.gregorianToJalali(2024, 3, 20);
      expect(j2.year, equals(1403));
      expect(j2.month, equals(1)); // Hamal
      expect(j2.day, equals(1));
    });

    test('Converts Gregorian to Islamic Lunar Hijri correctly', () {
      final h1 = AppDateFormatter.gregorianToHijri(2026, 11, 12);
      expect(h1.year, equals(1448));
      expect(h1.month, equals(6)); // Jumada al-Thani
      expect(h1.day, equals(1));
    });

    test('Parses Laravel ISO 8601 timestamps with microseconds and Z', () {
      final dt = AppDateFormatter.parse('2026-11-12T07:53:01.000000Z');
      expect(dt, isNotNull);
      expect(dt!.year, equals(2026));
      expect(dt.month, equals(11));

      final dtSpace = AppDateFormatter.parse('2026-11-12 11:30:00');
      expect(dtSpace, isNotNull);
      expect(dtSpace!.year, equals(2026));
      expect(dtSpace.hour, equals(11));
      expect(dtSpace.minute, equals(30));
    });

    test('Resolves System default calendar to Solar Hijri for Dari and Pashto', () {
      AppController.instance.setCalendarType(AppCalendarType.system);

      final calFa = AppDateFormatter.resolveCalendarType(
        locale: const Locale('fa', 'AF'),
      );
      expect(calFa, equals(AppCalendarType.solarHijri));

      final calPs = AppDateFormatter.resolveCalendarType(
        locale: const Locale('ps'),
      );
      expect(calPs, equals(AppCalendarType.solarHijri));

      final calEn = AppDateFormatter.resolveCalendarType(
        locale: const Locale('en'),
      );
      expect(calEn, equals(AppCalendarType.gregorian));
    });

    test('Formats date in Solar Hijri with Afghan month names in Dari and Pashto', () {
      const rawDate = '2026-11-12T14:30:00';

      final faFormatted = AppDateFormatter.formatDateTime(
        rawDate,
        locale: const Locale('fa', 'AF'),
        calendarType: AppCalendarType.solarHijri,
        includeTime: false,
      );
      expect(faFormatted, contains('عقرب'));
      expect(faFormatted, contains('1405'));

      final psFormatted = AppDateFormatter.formatDateTime(
        rawDate,
        locale: const Locale('ps'),
        calendarType: AppCalendarType.solarHijri,
        includeTime: false,
      );
      expect(psFormatted, contains('لړم'));
      expect(psFormatted, contains('1405'));

      final enFormatted = AppDateFormatter.formatDateTime(
        rawDate,
        locale: const Locale('en'),
        calendarType: AppCalendarType.solarHijri,
        includeTime: false,
      );
      expect(enFormatted, contains('Aqrab'));
      expect(enFormatted, contains('1405'));
    });

    test('Formats date in Islamic Lunar Hijri correctly', () {
      const rawDate = '2026-11-12T14:30:00';

      final hijriEn = AppDateFormatter.formatDateTime(
        rawDate,
        locale: const Locale('en'),
        calendarType: AppCalendarType.islamicHijri,
        includeTime: false,
      );
      expect(hijriEn, contains('Jumada II'));
      expect(hijriEn, contains('1448'));
    });

    test('Formats date in Gregorian calendar correctly', () {
      const rawDate = '2026-11-12T14:30:00';

      final gregEn = AppDateFormatter.formatDateTime(
        rawDate,
        locale: const Locale('en'),
        calendarType: AppCalendarType.gregorian,
        includeTime: false,
      );
      expect(gregEn, contains('November'));
      expect(gregEn, contains('2026'));
    });

    test('formatShortDate produces concise badges', () {
      const rawDate = '2026-11-12T14:30:00';

      final shortSolar = AppDateFormatter.formatShortDate(
        rawDate,
        locale: const Locale('en'),
        calendarType: AppCalendarType.solarHijri,
      );
      expect(shortSolar, equals('21 Aqrab'));

      final shortGreg = AppDateFormatter.formatShortDate(
        rawDate,
        locale: const Locale('en'),
        calendarType: AppCalendarType.gregorian,
      );
      expect(shortGreg, equals('Nov 12'));
    });
  });

  group('Calendar Settings Widget & UI Tests', () {
    testWidgets('SettingsLayout displays Calendar System tile and opens modal', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(_buildTestApp(const SettingsLayout()));
      await tester.pumpAndSettle();

      // Check Calendar System Tile exists
      final tileFinder = find.text('Calendar System');
      expect(tileFinder, findsOneWidget);

      // Tap Calendar System Tile
      await tester.tap(tileFinder);
      await tester.pumpAndSettle();

      // Modal bottom sheet should show calendar options
      expect(find.text('Select Calendar System'), findsOneWidget);
      expect(find.text('System Default (Auto)'), findsNWidgets(2));
      expect(find.text('Solar Hijri / Persian (Afghanistan)'), findsOneWidget);
      expect(find.text('Islamic Hijri (Lunar)'), findsOneWidget);
      expect(find.text('Gregorian (Standard)'), findsOneWidget);

      // Select Solar Hijri
      final solarOption = find.text('Solar Hijri / Persian (Afghanistan)');
      await tester.tap(solarOption);
      await tester.pumpAndSettle();

      expect(AppController.instance.calendarType, equals(AppCalendarType.solarHijri));
    });
  });
}
