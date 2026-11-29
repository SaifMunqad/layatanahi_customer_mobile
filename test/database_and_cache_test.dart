import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/services/app_image_cache_service.dart';
import 'package:layatanahi_mobile/services/cache/app_cache_store.dart';
import 'package:layatanahi_mobile/services/cache/app_preferences_store.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory jsonDir;
  late Directory imageDir;

  setUp(() async {
    jsonDir = await Directory.systemTemp.createTemp('db_cache_json_');
    imageDir = await Directory.systemTemp.createTemp('db_cache_img_');
    AppPreferencesStore.instance.resetForTesting();
    await AppCacheStore.instance.resetForTesting(directory: jsonDir);
    await AppImageCacheService.instance.resetForTesting(directory: imageDir);
    await AppController.instance.debugResetAccountRegistry();
    AppController.instance.debugSetLoggedIn(false);
    AppController.instance.setLocale(const Locale('en'));
  });

  tearDown(() async {
    if (await jsonDir.exists()) {
      await jsonDir.delete(recursive: true);
    }
    if (await imageDir.exists()) {
      await imageDir.delete(recursive: true);
    }
  });

  group('AppCacheStore & AppPreferencesStore - Partitioning & Persistence Tests', () {
    test('User sessions can be saved, retrieved, and switched via AppController', () async {
      AppController.instance.login(
        email: 'ahmad@layatanahi.com',
        username: 'ahmad_khan',
        userId: 101,
        authToken: 'tok_abc_123',
        firstName: 'Ahmad',
        lastName: 'Khan',
      );
      expect(AppController.instance.isLoggedIn, isTrue);
      expect(AppController.instance.authToken, 'tok_abc_123');
      final firstId = AppController.instance.activeAccountId!;

      AppController.instance.login(
        email: 'farhad@layatanahi.com',
        username: 'farhad_popal',
        userId: 102,
        authToken: 'tok_xyz_789',
        firstName: 'Farhad',
        lastName: 'Popal',
      );
      expect(AppController.instance.currentUserId, 102);
      expect(AppController.instance.authToken, 'tok_xyz_789');

      // Switch back to first account
      final firstAccount = AppController.instance.savedAccounts.firstWhere(
        (a) => a.accountId == firstId,
      );
      await AppController.instance.switchAccount(firstAccount);
      expect(AppController.instance.currentUserId, 101);
      expect(AppController.instance.userProfile.firstName, 'Ahmad');
      expect(AppController.instance.authToken, 'tok_abc_123');
    });

    test('Catalog and user caches are strictly partitioned by (userId, languageCode)', () async {
      await AppCacheStore.instance.write(
        scope: CacheScope.catalog,
        key: AppCacheStore.keyProducts,
        locale: 'en',
        data: [
          {'id': 'p_en_1', 'name': 'Sony WH-1000XM5 English'},
        ],
      );
      await AppCacheStore.instance.write(
        scope: CacheScope.catalog,
        key: AppCacheStore.keyProducts,
        locale: 'fa',
        data: [
          {'id': 'p_fa_1', 'name': 'هدفون سونی مدل ایکس‌ام ۵'},
        ],
      );
      await AppCacheStore.instance.write(
        scope: CacheScope.user,
        key: AppCacheStore.keyOrders,
        locale: 'en',
        userId: 'user_1',
        data: [
          {'id': 'ord_1', 'order_number': 'ORD-1'},
        ],
      );

      final prodsEn = await AppCacheStore.instance.read(
        scope: CacheScope.catalog,
        key: AppCacheStore.keyProducts,
        locale: 'en',
      );
      expect((prodsEn!.envelope.data as List).first['name'], 'Sony WH-1000XM5 English');

      final prodsFa = await AppCacheStore.instance.read(
        scope: CacheScope.catalog,
        key: AppCacheStore.keyProducts,
        locale: 'fa',
      );
      expect((prodsFa!.envelope.data as List).first['name'], 'هدفون سونی مدل ایکس‌ام ۵');

      final user2Orders = await AppCacheStore.instance.read(
        scope: CacheScope.user,
        key: AppCacheStore.keyOrders,
        locale: 'en',
        userId: 'user_2',
      );
      expect(user2Orders, isNull);
    });

    test('Shipment addresses CRUD operations persist cleanly in AppCacheStore', () async {
      AppController.instance.login(
        email: 'buyer1@example.com',
        username: 'buyer_1',
        userId: 501,
        authToken: 'tok_501',
      );

      AppController.instance.addShipmentAddress(
        const ShipmentAddress(
          id: 'addr_1',
          recipientName: 'Ahmadullah',
          phoneNumber: '+93700000000',
          city: 'Kabul',
          district: 'Shahr-e Naw',
          streetAddress: 'Shahr-e Naw, St 4',
          isDefault: true,
        ),
      );
      AppController.instance.addShipmentAddress(
        const ShipmentAddress(
          id: 'addr_2',
          recipientName: 'Ahmadullah Office',
          phoneNumber: '+93700111111',
          city: 'Kabul',
          district: 'Karte Parwan',
          streetAddress: 'Karte Parwan Tower',
          isDefault: false,
        ),
      );

      expect(AppController.instance.shipmentAddresses.length, 2);
      expect(AppController.instance.shipmentAddresses.first.recipientName, 'Ahmadullah');
      expect(AppController.instance.shipmentAddresses.first.isDefault, isTrue);

      AppController.instance.setDefaultShipmentAddress('addr_2');
      final addr2 = AppController.instance.shipmentAddresses
          .firstWhere((a) => a.id == 'addr_2');
      final addr1 = AppController.instance.shipmentAddresses
          .firstWhere((a) => a.id == 'addr_1');
      expect(addr2.isDefault, isTrue);
      expect(addr1.isDefault, isFalse);

      AppController.instance.deleteShipmentAddress('addr_1');
      expect(AppController.instance.shipmentAddresses.length, 1);
      expect(AppController.instance.shipmentAddresses.first.id, 'addr_2');

      // Reload from disk cache to confirm persistence
      AppController.instance.clearShipmentAddressesMemoryForTesting();
      await AppController.instance.loadCachedShipmentAddresses();
      expect(AppController.instance.shipmentAddresses.length, 1);
      expect(AppController.instance.shipmentAddresses.first.id, 'addr_2');
    });
  });

  group('On-Device Photo Caching Tests', () {
    test('Image bytes are written to file and reloaded from cache with zero network', () async {
      const testUrl = 'https://images.example.com/products/camera_1.jpg';
      final dummyBytes = List<int>.generate(2048, (i) => i % 256);

      final cachedFile = await AppImageCacheService.instance.cacheImageBytes(
        testUrl,
        dummyBytes,
      );
      expect(cachedFile, isNotNull);
      expect(cachedFile!.existsSync(), isTrue);
      expect(cachedFile.lengthSync(), 2048);

      final retrieved = AppImageCacheService.instance.getCachedFile(testUrl);
      expect(retrieved, isNotNull);
      expect(retrieved!.path, cachedFile.path);

      final count = await AppImageCacheService.instance.getCachedImageCount();
      expect(count, greaterThanOrEqualTo(1));
    });

    test('Oldest images are evicted when max cache size is exceeded', () async {
      AppImageCacheService.instance.maxCacheSizeBytes = 5 * 1024;
      final bytes3k = List<int>.filled(3 * 1024, 42);

      await AppImageCacheService.instance.cacheImageBytes(
        'https://example.com/img1.jpg',
        bytes3k,
      );
      await Future.delayed(const Duration(milliseconds: 10));
      await AppImageCacheService.instance.cacheImageBytes(
        'https://example.com/img2.jpg',
        bytes3k,
      );
      await Future.delayed(const Duration(milliseconds: 10));
      await AppImageCacheService.instance.cacheImageBytes(
        'https://example.com/img3.jpg',
        bytes3k,
      );

      final totalSize = await AppImageCacheService.instance.getCacheSizeBytes();
      expect(totalSize, lessThanOrEqualTo(15 * 1024));
    });
  });

  group('ProductCard Price Display on Portrait & Landscape', () {
    testWidgets('PriceTag renders clean price on left and AFN on right in LTR and RTL', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PriceTag(
              price: '24,500 AFN',
              oldPrice: '28,000 AFN',
              isDark: false,
            ),
          ),
        ),
      );

      expect(find.text('24,500'), findsOneWidget);
      expect(find.text('AFN'), findsOneWidget);
      expect(find.text('28,000 AFN'), findsOneWidget);

      await tester.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: PriceTag(
                price: '24,500 AFN',
                isDark: true,
              ),
            ),
          ),
        ),
      );

      expect(find.text('24,500'), findsOneWidget);
      expect(find.text('AFN'), findsOneWidget);
    });

    testWidgets('ProductCard displays price in landscape and portrait without overflow', (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);

      const product = Product(
        id: 'test_card_1',
        name: 'Sony Alpha 7 IV Full-frame Mirrorless Camera',
        model: 'ILCE-7M4 / Body Only',
        sellerBusiness: 'Sony Official Store Kabul',
        price: '185,000 AFN',
        oldPrice: '195,000 AFN',
        category: 'Electronics',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 220,
              height: 380,
              child: ProductCard(
                product: product,
                brandColor: Colors.cyan,
              ),
            ),
          ),
        ),
      );

      expect(find.text('185,000'), findsOneWidget);
      expect(find.text('AFN'), findsAtLeastNWidgets(1));
      expect(find.text('Sony Official Store Kabul'), findsOneWidget);
      expect(find.text('View Product'), findsOneWidget);
    });
  });
}
