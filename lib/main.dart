import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widget_previews.dart';
import 'package:google_maps_flutter_android/google_maps_flutter_android.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/app_layout.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/services/app_log_service.dart';
import 'package:layatanahi_mobile/services/customer_notification_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Provides fallback Cupertino localizations for locales without built-in
/// Cupertino translations (such as Pashto).
class FallbackCupertinoLocalizationsDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  /// Creates a fallback Cupertino localizations delegate.
  const FallbackCupertinoLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      DefaultCupertinoLocalizations.load(locale);

  @override
  bool shouldReload(
    covariant LocalizationsDelegate<CupertinoLocalizations> old,
  ) =>
      false;
}

/// Initializes Flutter bindings, error reporting, background data hydration,
/// and starts the application.
void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Force Hybrid Composition on Android for Google Maps so native MapView
  // renders reliably on devices where TextureView produces blank frames.
  final mapsImplementation = GoogleMapsFlutterPlatform.instance;
  if (mapsImplementation is GoogleMapsFlutterAndroid) {
    mapsImplementation.useAndroidViewSurface = true;
  }

  // Global Flutter framework error hook.
  FlutterError.onError = (FlutterErrorDetails details) {
    AppLogService.instance.logError(
      details.exceptionAsString(),
      error: details.exception,
      stackTrace: details.stack,
      tag: 'FlutterError',
      extra: {'library': details.library, 'context': details.context?.toString()},
    );
    FlutterError.presentError(details);
  };

  // Global unhandled asynchronous error hook.
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogService.instance.logError(
      error.toString(),
      error: error,
      stackTrace: stack,
      tag: 'PlatformDispatcher',
    );
    return true;
  };

  // Initialize logging and cached state in the background so the first frame
  // opens immediately without a blocking splash delay.
  unawaited(AppLogService.instance.init().catchError((_) {}));
  unawaited(AppController.instance.startBackgroundHydration());
  unawaited(CustomerNotificationService.instance.initialize().catchError((_) {}));

  runApp(const MyApp());
}

/// Renders an IDE preview of the root [MyApp] widget.
@Preview(name: 'App Preview')
Widget previewMyApp() => const MyApp();

/// Root application widget configuring theme, localization, and shell navigation.
class MyApp extends StatefulWidget {
  /// Creates the root application widget.
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    super.didChangeLocales(locales);
    if (locales != null && locales.isNotEmpty) {
      AppController.instance.handleSystemLocaleChanged(locales.first);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      unawaited(AppDataManager.instance.revalidateIfStale());
      if (AppController.instance.isLoggedIn) {
        unawaited(CustomerNotificationService.instance.fetchUnreadCount());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppController.instance,
      builder: (context, _) {
        final themeMode = AppController.instance.themeMode;
        final locale = AppController.instance.locale;

        return MaterialApp(
          navigatorKey: AppToast.navigatorKey,
          builder: (context, child) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            final scaffoldBg = Theme.of(context).scaffoldBackgroundColor;
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle(
                systemNavigationBarColor: scaffoldBg,
                systemNavigationBarDividerColor: Colors.transparent,
                systemNavigationBarIconBrightness:
                    isDark ? Brightness.light : Brightness.dark,
                statusBarColor: Colors.transparent,
                statusBarIconBrightness:
                    isDark ? Brightness.light : Brightness.dark,
              ),
              child: AppToastHost(child: child ?? const SizedBox.shrink()),
            );
          },
          title: 'Layatanahi',
          onGenerateTitle: (context) =>
              AppLocalizations.of(context)?.appTitle ?? 'Layatanahi',
          debugShowCheckedModeBanner: false,
          themeMode: themeMode,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.cyan,
              brightness: Brightness.light,
            ),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.cyan,
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),
          locale: locale,
          localeResolutionCallback: (deviceLocale, supportedLocales) {
            return AppController.resolveDefaultLocale(deviceLocale);
          },
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            ...AppLocalizations.localizationsDelegates,
            FallbackCupertinoLocalizationsDelegate(),
          ],
          home: const AppLayout(),
        );
      },
    );
  }
}
