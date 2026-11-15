import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widget_previews.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/app_layout.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/services/app_log_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Fallback for Cupertino localizations when targeting languages without
/// out-of-the-box Cupertino translations (e.g., Pashto).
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

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize persistent error logging service
  try {
    await AppLogService.instance.init();
  } catch (_) {}

  // Global Flutter framework error hook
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

  // Global unhandled asynchronous error hook
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogService.instance.logError(
      error.toString(),
      error: error,
      stackTrace: stack,
      tag: 'PlatformDispatcher',
    );
    return true;
  };

  try {
    // Load local storage & cached data first so Home opens immediately with cached data.
    // Server sync starts only after HomeLayout is fully opened.
    await AppController.instance.initStorage().timeout(const Duration(seconds: 3));
    await AppDataManager.instance.loadFromLocalCache().timeout(const Duration(seconds: 3));
  } catch (e) {
    debugPrint('Startup cache/storage initialization: $e');
  }

  runApp(const MyApp());
}

@Preview(name: 'App Preview')
Widget previewMyApp() => const MyApp();

class MyApp extends StatefulWidget {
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
          onGenerateTitle: (context) => AppLocalizations.of(context)?.appTitle ?? 'Layatanahi',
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

@Preview(name: 'Home Page Preview')
Widget previewHomePage() {
  return const MaterialApp(
    home: MyHomePage(title: 'Flutter Demo Home Page'),
  );
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      // This call to setState tells the Flutter framework that something has
      // changed in this State, which causes it to rerun the build method below
      // so that the display can reflect the updated values. If we changed
      // _counter without calling setState(), then the build method would not be
      // called again, and so nothing would appear to happen.
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    // This method is rerun every time setState is called, for instance as done
    // by the _incrementCounter method above.
    //
    // The Flutter framework has been optimized to make rerunning build methods
    // fast, so that you can just rebuild anything that needs updating rather
    // than having to individually change instances of widgets.
    return Scaffold(
      appBar: AppBar(
        // TRY THIS: Try changing the color here to a specific color (to
        // Colors.amber, perhaps?) and trigger a hot reload to see the AppBar
        // change color while the other colors stay the same.
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        // Here we take the value from the MyHomePage object that was created by
        // the App.build method, and use it to set our appbar title.
        title: Text(widget.title),
      ),
      body: Center(
        // Center is a layout widget. It takes a single child and positions it
        // in the middle of the parent.
        child: Column(
          // Column is also a layout widget. It takes a list of children and
          // arranges them vertically. By default, it sizes itself to fit its
          // children horizontally, and tries to be as tall as its parent.
          //
          // Column has various properties to control how it sizes itself and
          // how it positions its children. Here we use mainAxisAlignment to
          // center the children vertically; the main axis here is the vertical
          // axis because Columns are vertical (the cross axis would be
          // horizontal).
          //
          // TRY THIS: Invoke "debug painting" (choose the "Toggle Debug Paint"
          // action in the IDE, or press "p" in the console), to see the
          // wireframe for each widget.
          mainAxisAlignment: .center,
          children: [
            const Text('You have pushed the button this many times:'),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}
