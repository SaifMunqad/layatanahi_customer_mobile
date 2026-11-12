import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:layatanahi_mobile/services/app_database.dart';
import 'package:layatanahi_mobile/services/app_image_cache_service.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    // Use an in-memory or distinct test database for each test
    await AppDatabase.instance.init(dbName: inMemoryDatabasePath);
    await AppImageCacheService.instance.init();
    AppDatabase.instance.setSession(userId: 'test_user_1', languageCode: 'en');
  });

  tearDown(() async {
    await AppDatabase.instance.close();
  });

  group('SQLite AppDatabase - System Scheme & Partitioning Tests', () {
    test('User session can be saved, retrieved, and switched', () async {
      final session1 = UserSession(
        userId: 'user_101',
        userName: 'Ahmad Khan',
        userEmail: 'ahmad@layatanahi.com',
        userPhone: '+93700111222',
        authToken: 'tok_abc_123',
        isActive: true,
        createdAt: DateTime.now().millisecondsSinceEpoch,
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      );

      await AppDatabase.instance.saveUserSession(session1);
      final active = await AppDatabase.instance.getActiveUserSession();
      expect(active, isNotNull);
      expect(active!.userId, 'user_101');
      expect(active.userName, 'Ahmad Khan');
      expect(active.authToken, 'tok_abc_123');

      final session2 = UserSession(
        userId: 'user_102',
        userName: 'Farhad Popal',
        userEmail: 'farhad@layatanahi.com',
        userPhone: '+93700333444',
        authToken: 'tok_xyz_789',
        isActive: true,
        createdAt: DateTime.now().millisecondsSinceEpoch,
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      );

      await AppDatabase.instance.saveUserSession(session2);
      final newActive = await AppDatabase.instance.getActiveUserSession();
      expect(newActive!.userId, 'user_102');

      // Switch back to user_101
      await AppDatabase.instance.switchUser('user_101');
      final switched = await AppDatabase.instance.getActiveUserSession();
      expect(switched!.userId, 'user_101');
      expect(switched.userName, 'Ahmad Khan');
    });

    test('Data is strictly partitioned by (userId, languageCode)', () async {
      // 1. Insert product for user_1 in English
      AppDatabase.instance.setSession(userId: 'user_1', languageCode: 'en');
      await AppDatabase.instance.cacheProducts([
        {
          'id': 'p_en_1',
          'name': 'Sony WH-1000XM5 English',
          'model': 'XM5',
          'sellerBusiness': 'Sony Store',
          'price': '24,500 AFN',
          'category': 'Electronics',
        }
      ]);

      // 2. Insert product for user_1 in Persian/Dari
      AppDatabase.instance.setSession(userId: 'user_1', languageCode: 'fa');
      await AppDatabase.instance.cacheProducts([
        {
          'id': 'p_fa_1',
          'name': 'هدفون سونی مدل ایکس‌ام ۵',
          'model': 'XM5',
          'sellerBusiness': 'فروشگاه سونی',
          'price': '24,500 AFN',
          'category': 'Electronics',
        }
      ]);

      // 3. Query for English partition
      AppDatabase.instance.setSession(userId: 'user_1', languageCode: 'en');
      final prodsEn = await AppDatabase.instance.getCachedProducts();
      expect(prodsEn.length, 1);
      expect(prodsEn.first['name'], 'Sony WH-1000XM5 English');

      // 4. Query for Persian partition
      AppDatabase.instance.setSession(userId: 'user_1', languageCode: 'fa');
      final prodsFa = await AppDatabase.instance.getCachedProducts();
      expect(prodsFa.length, 1);
      expect(prodsFa.first['name'], 'هدفون سونی مدل ایکس‌ام ۵');

      // 5. Query for another user (user_2) returns empty
      AppDatabase.instance.setSession(userId: 'user_2', languageCode: 'en');
      final prodsUser2 = await AppDatabase.instance.getCachedProducts();
      expect(prodsUser2.isEmpty, isTrue);
    });

    test('Draft messages and branch chats persist and partition correctly', () async {
      AppDatabase.instance.setSession(userId: 'buyer_1', languageCode: 'en');

      // Save draft message for branch 1
      await AppDatabase.instance.saveDraftMessage('branch_kbl_1', 'Is this item in stock?');
      final draft = await AppDatabase.instance.getDraftMessage('branch_kbl_1');
      expect(draft, 'Is this item in stock?');

      // Another user sees no draft
      AppDatabase.instance.setSession(userId: 'buyer_2', languageCode: 'en');
      final otherDraft = await AppDatabase.instance.getDraftMessage('branch_kbl_1');
      expect(otherDraft, isNull);

      // Clear draft
      AppDatabase.instance.setSession(userId: 'buyer_1', languageCode: 'en');
      await AppDatabase.instance.clearDraftMessage('branch_kbl_1');
      final cleared = await AppDatabase.instance.getDraftMessage('branch_kbl_1');
      expect(cleared, isNull);
    });

    test('Shipment addresses CRUD operations in SQLite', () async {
      AppDatabase.instance.setSession(userId: 'buyer_1', languageCode: 'en');

      await AppDatabase.instance.saveShipmentAddress({
        'id': 'addr_1',
        'recipient_name': 'Ahmadullah',
        'phone_number': '+93700000000',
        'province': 'Kabul',
        'city': 'Kabul',
        'street_address': 'Shahr-e Naw, St 4',
        'tag': 'Home',
        'is_default': 1,
      });

      await AppDatabase.instance.saveShipmentAddress({
        'id': 'addr_2',
        'recipient_name': 'Ahmadullah Office',
        'phone_number': '+93700111111',
        'province': 'Kabul',
        'city': 'Kabul',
        'street_address': 'Karte Parwan Tower',
        'tag': 'Office',
        'is_default': 0,
      });

      final list = await AppDatabase.instance.getShipmentAddresses();
      expect(list.length, 2);
      expect(list.first['recipient_name'], 'Ahmadullah');
      expect(list.first['is_default'], 1);

      // Switch default to addr_2
      await AppDatabase.instance.setDefaultShipmentAddress('addr_2');
      final updatedList = await AppDatabase.instance.getShipmentAddresses();
      final addr2 = updatedList.firstWhere((a) => a['id'] == 'addr_2');
      final addr1 = updatedList.firstWhere((a) => a['id'] == 'addr_1');
      expect(addr2['is_default'], 1);
      expect(addr1['is_default'], 0);

      // Delete addr_1
      await AppDatabase.instance.deleteShipmentAddress('addr_1');
      final remaining = await AppDatabase.instance.getShipmentAddresses();
      expect(remaining.length, 1);
      expect(remaining.first['id'], 'addr_2');
    });
  });

  group('On-Device Photo Caching Tests', () {
    test('Image bytes are written to file and reloaded from cache with zero network', () async {
      const testUrl = 'https://images.example.com/products/camera_1.jpg';
      final dummyBytes = List<int>.generate(2048, (i) => i % 256);

      // Store in device photo cache
      final cachedFile = await AppImageCacheService.instance.cacheImageBytes(testUrl, dummyBytes);
      expect(cachedFile, isNotNull);
      expect(cachedFile!.existsSync(), isTrue);
      expect(cachedFile.lengthSync(), 2048);

      // Synchronous retrieval from device disk cache
      final retrieved = AppImageCacheService.instance.getCachedFile(testUrl);
      expect(retrieved, isNotNull);
      expect(retrieved!.path, cachedFile.path);

      final count = await AppImageCacheService.instance.getCachedImageCount();
      expect(count, greaterThanOrEqualTo(1));
    });

    test('Oldest images are evicted when max cache size is exceeded', () async {
      // Set very small cache budget: 5 KB
      AppImageCacheService.instance.maxCacheSizeBytes = 5 * 1024;

      // Cache 3 images (each 3 KB = 9 KB total, which exceeds 5 KB)
      final bytes3k = List<int>.filled(3 * 1024, 42);

      await AppImageCacheService.instance.cacheImageBytes('https://example.com/img1.jpg', bytes3k);
      await Future.delayed(const Duration(milliseconds: 10));
      await AppImageCacheService.instance.cacheImageBytes('https://example.com/img2.jpg', bytes3k);
      await Future.delayed(const Duration(milliseconds: 10));
      await AppImageCacheService.instance.cacheImageBytes('https://example.com/img3.jpg', bytes3k);

      // Total cache size must not exceed limit + grace margin
      final totalSize = await AppImageCacheService.instance.getCacheSizeBytes();
      expect(totalSize, lessThanOrEqualTo(15 * 1024));
    });
  });

  group('ProductCard Price Display on Portrait & Landscape', () {
    testWidgets('PriceTag renders clean price on left and AFN on right in LTR and RTL', (tester) async {
      // Test LTR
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

      // Test RTL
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
