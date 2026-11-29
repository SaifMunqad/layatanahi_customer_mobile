import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:layatanahi_mobile/services/app_image_cache_service.dart';
import 'package:layatanahi_mobile/services/cache/app_cache_store.dart';
import 'package:layatanahi_mobile/services/cache/app_preferences_store.dart';
import 'package:layatanahi_mobile/services/cache/legacy_sqlite_migrator.dart';

void main() {
  group('AppPreferencesStore', () {
    setUp(() {
      AppPreferencesStore.instance.resetForTesting();
    });

    test('stores and retrieves primitive and JSON preferences synchronously after write', () async {
      final store = AppPreferencesStore.instance;

      await store.setString(AppPreferencesStore.keyAppLanguage, 'fa');
      await store.setBool(AppPreferencesStore.keyChatbotThinkingExpanded, true);
      await store.setInt('sample_count', 42);
      await store.setJsonList(
        AppPreferencesStore.cartKeyForUser('42'),
        [
          {'id': '101', 'qty': 2},
        ],
      );
      await store.setJsonMap('sample_map', {'theme': 'dark'});

      expect(store.getString(AppPreferencesStore.keyAppLanguage), 'fa');
      expect(
        store.getBool(AppPreferencesStore.keyChatbotThinkingExpanded),
        isTrue,
      );
      expect(store.getInt('sample_count'), 42);
      expect(
        store.getJsonList(AppPreferencesStore.cartKeyForUser('42')),
        hasLength(1),
      );
      expect(store.getJsonMap('sample_map'), {'theme': 'dark'});

      await store.remove('sample_map');
      expect(store.containsKey('sample_map'), isFalse);
      expect(store.getJsonMap('sample_map'), isNull);
    });

    test('cart and soft-ask keys fall back to guest for empty userId', () {
      expect(AppPreferencesStore.cartKeyForUser(null), 'cart_items_v1_guest');
      expect(AppPreferencesStore.cartKeyForUser('  '), 'cart_items_v1_guest');
      expect(AppPreferencesStore.cartKeyForUser('99'), 'cart_items_v1_99');
      expect(
        AppPreferencesStore.softAskKeyForUser(''),
        'notif_soft_ask_guest',
      );
    });
  });

  group('AppCacheStore', () {
    late Directory tempDir;
    late DateTime now;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('app_cache_store_test_');
      now = DateTime.utc(2026, 11, 1, 12, 0, 0);
      await AppCacheStore.instance.resetForTesting(
        directory: tempDir,
        nowProvider: () => now,
      );
    });

    tearDown(() async {
      AppCacheStore.instance.setNowProviderForTesting(null);
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('enforces softTtl vs 7-day hard offline retention', () async {
      final store = AppCacheStore.instance;
      await store.write(
        scope: CacheScope.catalog,
        key: AppCacheStore.keyProducts,
        locale: 'en',
        etag: '"v1"',
        data: [
          {'id': '1', 'name': 'Laptop'},
        ],
      );

      // Within 15-minute softTtl -> fresh
      now = now.add(const Duration(minutes: 5));
      var res = await store.read(
        scope: CacheScope.catalog,
        key: AppCacheStore.keyProducts,
        locale: 'en',
        policy: CachePolicy.catalog,
      );
      expect(res, isNotNull);
      expect(res!.freshness, CacheFreshness.fresh);
      expect(res.shouldRevalidate, isFalse);
      expect(res.envelope.etag, '"v1"');

      // Past softTtl (15m) but within 7 days -> staleUsable (still usable offline!)
      now = DateTime.utc(2026, 11, 8, 11, 59, 59); // 6d 23h 59m 59s later
      res = await store.read(
        scope: CacheScope.catalog,
        key: AppCacheStore.keyProducts,
        locale: 'en',
        policy: CachePolicy.catalog,
      );
      expect(res, isNotNull);
      expect(res!.freshness, CacheFreshness.staleUsable);
      expect(res.shouldRevalidate, isTrue);
      expect(res.envelope.data, isA<List>());

      // Past 7 days -> expired and removed from disk
      now = DateTime.utc(2026, 11, 8, 12, 0, 1); // 7d + 1s
      res = await store.read(
        scope: CacheScope.catalog,
        key: AppCacheStore.keyProducts,
        locale: 'en',
        policy: CachePolicy.catalog,
      );
      expect(res, isNull);
      expect(await store.getTotalSizeBytes(), 0);
    });

    test('touchValidation refreshes lastValidatedAt on HTTP 304 without altering cachedAt', () async {
      final store = AppCacheStore.instance;
      final initialTime = now;
      await store.write(
        scope: CacheScope.catalog,
        key: AppCacheStore.keyCategories,
        locale: 'fa',
        etag: '"cat-1"',
        data: [
          {'id': '10', 'title': 'Electronics'},
        ],
      );

      now = initialTime.add(const Duration(days: 3));
      final touched = await store.touchValidation(
        scope: CacheScope.catalog,
        key: AppCacheStore.keyCategories,
        locale: 'fa',
        etag: '"cat-2"',
      );
      expect(touched, isNotNull);
      expect(touched!.cachedAt, initialTime);
      expect(touched.lastValidatedAt, now);
      expect(touched.etag, '"cat-2"');

      // 5 days after touch (8 days after initial write) -> still valid because validated 5d ago
      now = initialTime.add(const Duration(days: 8));
      final readAfter = await store.read(
        scope: CacheScope.catalog,
        key: AppCacheStore.keyCategories,
        locale: 'fa',
        policy: CachePolicy.catalog,
      );
      expect(readAfter, isNotNull);
      expect(readAfter!.freshness, CacheFreshness.staleUsable);
    });

    test('isolates catalog by locale and user caches by userId', () async {
      final store = AppCacheStore.instance;
      await store.write(
        scope: CacheScope.catalog,
        key: AppCacheStore.keyProducts,
        locale: 'en',
        data: ['en-item'],
      );
      await store.write(
        scope: CacheScope.catalog,
        key: AppCacheStore.keyProducts,
        locale: 'fa',
        data: ['fa-item'],
      );
      await store.write(
        scope: CacheScope.user,
        key: AppCacheStore.keyOrders,
        locale: 'en',
        userId: 'user_1',
        data: [
          {'id': 1},
        ],
      );
      await store.write(
        scope: CacheScope.user,
        key: AppCacheStore.keyOrders,
        locale: 'en',
        userId: 'user_2',
        data: [
          {'id': 2},
        ],
      );

      final enProds = await store.read(
        scope: CacheScope.catalog,
        key: AppCacheStore.keyProducts,
        locale: 'en',
      );
      final faProds = await store.read(
        scope: CacheScope.catalog,
        key: AppCacheStore.keyProducts,
        locale: 'fa',
      );
      expect(enProds!.envelope.data, ['en-item']);
      expect(faProds!.envelope.data, ['fa-item']);

      // Clearing user_1 does not affect user_2 or catalog
      await store.clearUserCache('user_1');
      expect(
        await store.read(
          scope: CacheScope.user,
          key: AppCacheStore.keyOrders,
          locale: 'en',
          userId: 'user_1',
        ),
        isNull,
      );
      expect(
        await store.read(
          scope: CacheScope.user,
          key: AppCacheStore.keyOrders,
          locale: 'en',
          userId: 'user_2',
        ),
        isNotNull,
      );
      expect(
        await store.read(
          scope: CacheScope.catalog,
          key: AppCacheStore.keyProducts,
          locale: 'en',
        ),
        isNotNull,
      );
    });

    test('discards corrupted files and sweeps expired entries', () async {
      final store = AppCacheStore.instance;
      await store.write(
        scope: CacheScope.catalog,
        key: AppCacheStore.keyBrands,
        locale: 'en',
        data: ['brand-a'],
      );
      expect(await store.getTotalSizeBytes(), greaterThan(0));

      // Write corrupted file & outdated schema file manually
      final badFile = File('${tempDir.path}/catalog/en/corrupt.json');
      await badFile.create(recursive: true);
      await badFile.writeAsString('{not valid json');

      final oldSchemaFile = File('${tempDir.path}/catalog/en/old_schema.json');
      await oldSchemaFile.writeAsString(
        '{"schemaVersion":999,"cachedAt":"2026-11-01T12:00:00Z","locale":"en","userId":"guest","data":[]}',
      );

      // Advance past 7 days so valid brand file expires too
      now = now.add(const Duration(days: 8));
      final swept = await store.sweepExpired();
      expect(swept, 3);
      expect(await store.getTotalSizeBytes(), 0);
    });
  });

  group('LegacySqliteMigrator', () {
    test('deletes legacy layatanahi_v1.db sidecars and photo cache once', () async {
      AppPreferencesStore.instance.resetForTesting();
      final tempDir = await Directory.systemTemp.createTemp('legacy_mig_test_');
      try {
        final dbDir = Directory('${tempDir.path}/databases')..createSync();
        final dbFile = File('${dbDir.path}/layatanahi_v1.db')..writeAsStringSync('sqlite');
        final walFile = File('${dbDir.path}/layatanahi_v1.db-wal')..writeAsStringSync('wal');
        final oldPhotos = Directory('${tempDir.path}/layatanahi_photo_cache')..createSync();
        File('${oldPhotos.path}/abc.jpg').writeAsBytesSync([1, 2, 3]);

        final didRunFirst = await LegacySqliteMigrator.migrateAndCleanupIfNeeded(
          candidateDbDirs: [dbDir],
          candidatePhotoCacheDirs: [oldPhotos],
        );
        expect(didRunFirst, isTrue);
        expect(dbFile.existsSync(), isFalse);
        expect(walFile.existsSync(), isFalse);
        expect(oldPhotos.existsSync(), isFalse);
        expect(
          AppPreferencesStore.instance.getBool(
            AppPreferencesStore.keyMigratedFromSqliteV1,
          ),
          isTrue,
        );

        // Second invocation is a no-op
        final didRunSecond = await LegacySqliteMigrator.migrateAndCleanupIfNeeded(
          candidateDbDirs: [dbDir],
          candidatePhotoCacheDirs: [oldPhotos],
        );
        expect(didRunSecond, isFalse);
      } finally {
        if (tempDir.existsSync()) {
          tempDir.deleteSync(recursive: true);
        }
      }
    });
  });

  group('AppImageCacheService (JSON CacheManager)', () {
    test('uses 7-day retention and clears cleanly without SQLite', () async {
      final tempDir = await Directory.systemTemp.createTemp('img_cache_test_');
      try {
        await AppImageCacheService.instance.resetForTesting(directory: tempDir);
        const url = 'https://cdn.example.com/item.webp';
        final stored = await AppImageCacheService.instance.cacheImageBytes(
          url,
          List<int>.filled(1024, 7),
        );
        expect(stored, isNotNull);
        expect(stored!.existsSync(), isTrue);
        expect(AppImageCacheService.instance.getCachedFile(url), isNotNull);
        expect(await AppImageCacheService.instance.getCachedImageCount(), 1);
        expect(await AppImageCacheService.instance.getCacheSizeBytes(), 1024);

        await AppImageCacheService.instance.evictUrl(url);
        expect(AppImageCacheService.instance.getCachedFile(url), isNull);

        await AppImageCacheService.instance.cacheImageBytes(url, [1, 2, 3, 4]);
        await AppImageCacheService.instance.clearAll();
        expect(await AppImageCacheService.instance.getCachedImageCount(), 0);
      } finally {
        if (tempDir.existsSync()) {
          tempDir.deleteSync(recursive: true);
        }
      }
    });
  });
}
