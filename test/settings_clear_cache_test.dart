import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/profile/settings_clear_cache_tile.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/services/app_image_cache_service.dart';
import 'package:layatanahi_mobile/services/cache/app_cache_store.dart';
import 'package:layatanahi_mobile/services/cache/app_preferences_store.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory jsonDir;
  late Directory imageDir;

  setUp(() async {
    jsonDir = await Directory.systemTemp.createTemp('settings_json_cache_');
    imageDir = await Directory.systemTemp.createTemp('settings_img_cache_');
    AppPreferencesStore.instance.resetForTesting();
    await AppCacheStore.instance.resetForTesting(directory: jsonDir);
    await AppImageCacheService.instance.resetForTesting(directory: imageDir);
    await AppController.instance.debugResetAccountRegistry();
    AppController.instance.setLocale(const Locale('en'));
    AppController.instance.clearCart();
    AppDataManager.instance.resetForTesting();
    AppToast.toastNotifier.value = null;
    ApiService.instance.setClientForTesting(
      MockClient((_) async => throw const SocketException('Offline')),
    );
  });

  tearDown(() async {
    ApiService.instance.setClientForTesting(http.Client());
    if (await jsonDir.exists()) {
      await jsonDir.delete(recursive: true);
    }
    if (await imageDir.exists()) {
      await imageDir.delete(recursive: true);
    }
  });

  testWidgets(
    'SettingsClearCacheTile displays disk cache size and clears cache on confirmation without signing out or wiping cart',
    (tester) async {
      await tester.runAsync(() async {
        AppController.instance.login(
          email: 'user@example.com',
          username: 'user1',
          userId: 11,
          authToken: 'tok_11',
        );
        AppController.instance.addProductToCart(
          const Product(
            id: '10',
            stockId: 10,
            name: 'Kept Cart Item',
            model: 'M1',
            sellerBusiness: 'Store',
            price: '1,000 AFN',
          ),
          1,
        );

        await AppCacheStore.instance.write(
          scope: CacheScope.catalog,
          key: AppCacheStore.keyProducts,
          locale: 'en',
          data: List.generate(
            20,
            (i) => {'id': i, 'name': 'Cached Product $i', 'price': '1000 AFN'},
          ),
        );
        await AppImageCacheService.instance.cacheImageBytes(
          'https://cdn.example.com/item.jpg',
          List<int>.filled(1024, 42),
        );
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: EdgeInsets.all(16),
              child: SettingsClearCacheTile(
                brandColor: Colors.cyan,
                currentLocale: Locale('en'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Displays computed KB badge & subtitle
      expect(find.byKey(const ValueKey('settings_clear_cache_tile')), findsOneWidget);
      expect(find.byKey(const ValueKey('clear_cache_size_badge')), findsOneWidget);
      expect(find.textContaining('KB'), findsWidgets);

      // Tap -> Cancel preserves cache
      await tester.tap(find.byKey(const ValueKey('settings_clear_cache_tile')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('clear_cache_confirm_button')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('clear_cache_cancel_button')));
      await tester.pumpAndSettle();

      final sizeAfterCancel = await tester.runAsync(
        () => AppCacheStore.instance.getTotalSizeBytes(),
      );
      expect(sizeAfterCancel, greaterThan(0));

      // Tap -> Confirm clears cache while keeping login & cart
      await tester.tap(find.byKey(const ValueKey('settings_clear_cache_tile')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('clear_cache_confirm_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      for (var i = 0; i < 20; i++) {
        if (AppToast.toastNotifier.value != null) {
          break;
        }
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();
      }
      await tester.pump(const Duration(milliseconds: 300));

      final jsonSize = await tester.runAsync(
        () => AppCacheStore.instance.getTotalSizeBytes(),
      );
      final imgSize = await tester.runAsync(
        () => AppImageCacheService.instance.getCacheSizeBytes(),
      );
      expect(jsonSize, 0);
      expect(imgSize, 0);
      expect(AppController.instance.isLoggedIn, isTrue);
      expect(AppController.instance.cartItemCount, 1);
      expect(AppToast.toastNotifier.value?.message, 'Offline cache cleared.');
      expect(find.text('0 B'), findsOneWidget);
    },
  );
}
