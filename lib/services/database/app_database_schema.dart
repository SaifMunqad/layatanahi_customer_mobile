import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Creates all SQLite tables and lookup indices for a fresh database.
Future<void> createAppDatabaseSchema(Database db, int version) async {
  // 1. User Sessions (Auth Keys & Tokens)
  await db.execute('''
    CREATE TABLE user_sessions (
      user_id TEXT PRIMARY KEY,
      auth_token TEXT,
      refresh_token TEXT,
      user_name TEXT,
      user_email TEXT,
      user_phone TEXT,
      avatar_url TEXT,
      is_active INTEGER DEFAULT 0,
      created_at INTEGER,
      updated_at INTEGER
    )
  ''');

  // 2. User Settings & Preferences
  await db.execute('''
    CREATE TABLE user_settings (
      user_id TEXT,
      language_code TEXT,
      theme_mode TEXT DEFAULT 'system',
      notification_prefs_json TEXT,
      updated_at INTEGER,
      PRIMARY KEY (user_id, language_code)
    )
  ''');

  // 3. Cached Businesses & Branches
  await db.execute('''
    CREATE TABLE cached_businesses (
      id TEXT,
      user_id TEXT,
      language_code TEXT,
      name TEXT,
      category TEXT,
      rating REAL,
      verified INTEGER,
      avatar_url TEXT,
      cover_url TEXT,
      description TEXT,
      address TEXT,
      phone TEXT,
      whatsapp TEXT,
      telegram TEXT,
      website TEXT,
      branches_json TEXT,
      cached_at INTEGER,
      PRIMARY KEY (id, user_id, language_code)
    )
  ''');

  // 4. Cached Categories
  await db.execute('''
    CREATE TABLE cached_categories (
      id TEXT,
      user_id TEXT,
      language_code TEXT,
      title TEXT,
      count TEXT,
      image_url TEXT,
      cached_at INTEGER,
      PRIMARY KEY (id, user_id, language_code)
    )
  ''');

  // 5. Cached Brands
  await db.execute('''
    CREATE TABLE cached_brands (
      id TEXT,
      user_id TEXT,
      language_code TEXT,
      name TEXT,
      logo_url TEXT,
      category TEXT,
      country TEXT,
      country_flag TEXT,
      product_count INTEGER,
      featured INTEGER,
      cached_at INTEGER,
      PRIMARY KEY (id, user_id, language_code)
    )
  ''');

  // 6. Cached Products
  await db.execute('''
    CREATE TABLE cached_products (
      id TEXT,
      user_id TEXT,
      language_code TEXT,
      name TEXT,
      model TEXT,
      seller_business TEXT,
      brand TEXT,
      seller_avatar_url TEXT,
      price TEXT,
      old_price TEXT,
      image_url TEXT,
      images_json TEXT,
      category TEXT,
      description TEXT,
      attributes_json TEXT,
      rating REAL,
      reviews_count INTEGER,
      stock_id INTEGER,
      encoded_stock_id TEXT,
      available_quantity INTEGER,
      cached_at INTEGER,
      PRIMARY KEY (id, user_id, language_code)
    )
  ''');

  // 7. Cached Notifications
  await db.execute('''
    CREATE TABLE cached_notifications (
      id TEXT,
      user_id TEXT,
      language_code TEXT,
      title TEXT,
      body TEXT,
      timestamp TEXT,
      category TEXT,
      icon_code INTEGER,
      is_read INTEGER DEFAULT 0,
      cached_at INTEGER,
      PRIMARY KEY (id, user_id, language_code)
    )
  ''');

  // 8. Cached Messages & Branch Threads
  await db.execute('''
    CREATE TABLE cached_messages (
      id TEXT,
      user_id TEXT,
      language_code TEXT,
      branch_id TEXT,
      business_name TEXT,
      branch_location TEXT,
      text TEXT,
      is_user INTEGER,
      timestamp TEXT,
      created_at INTEGER,
      PRIMARY KEY (id, user_id, language_code)
    )
  ''');

  // 9. Draft Messages
  await db.execute('''
    CREATE TABLE draft_messages (
      branch_id TEXT,
      user_id TEXT,
      language_code TEXT,
      draft_text TEXT,
      updated_at INTEGER,
      PRIMARY KEY (branch_id, user_id, language_code)
    )
  ''');

  // 10. Shipment Info / Addresses
  await db.execute('''
    CREATE TABLE cached_shipment_addresses (
      id TEXT,
      user_id TEXT,
      language_code TEXT,
      recipient_name TEXT,
      phone_number TEXT,
      province TEXT,
      city TEXT,
      street_address TEXT,
      tag TEXT,
      is_default INTEGER DEFAULT 0,
      cached_at INTEGER,
      PRIMARY KEY (id, user_id, language_code)
    )
  ''');

  // 11. Orders
  await db.execute('''
    CREATE TABLE cached_orders (
      id TEXT,
      user_id TEXT,
      language_code TEXT,
      order_number TEXT,
      business_name TEXT,
      branch_name TEXT,
      order_status TEXT,
      payment_status TEXT,
      payment_method TEXT,
      payment_url TEXT,
      payment_expires_at TEXT,
      invoice_id TEXT,
      total_price TEXT,
      order_date TEXT,
      business_avatar_url TEXT,
      items_json TEXT,
      raw_json TEXT,
      cached_at INTEGER,
      PRIMARY KEY (id, user_id, language_code)
    )
  ''');

  // 12. Payments
  await db.execute('''
    CREATE TABLE cached_payments (
      id TEXT,
      user_id TEXT,
      language_code TEXT,
      order_id TEXT,
      business_name TEXT,
      branch_name TEXT,
      amount TEXT,
      payment_status TEXT,
      payment_method TEXT,
      date TEXT,
      raw_json TEXT,
      cached_at INTEGER,
      PRIMARY KEY (id, user_id, language_code)
    )
  ''');

  // 13. Persistent Image Cache Index
  await db.execute('''
    CREATE TABLE cached_images (
      url TEXT PRIMARY KEY,
      local_path TEXT,
      file_size INTEGER,
      cached_at INTEGER,
      last_accessed_at INTEGER
    )
  ''');

  // Indices for fast partition lookups
  await db.execute(
    'CREATE INDEX idx_products_lookup ON cached_products(user_id, language_code, category)',
  );
  await db.execute(
    'CREATE INDEX idx_categories_lookup ON cached_categories(user_id, language_code)',
  );
  await db.execute(
    'CREATE INDEX idx_businesses_lookup ON cached_businesses(user_id, language_code)',
  );
  await db.execute(
    'CREATE INDEX idx_brands_lookup ON cached_brands(user_id, language_code)',
  );
  await db.execute(
    'CREATE INDEX idx_notifications_lookup ON cached_notifications(user_id, language_code)',
  );
  await db.execute(
    'CREATE INDEX idx_messages_lookup ON cached_messages(user_id, language_code, branch_id)',
  );
  await db.execute(
    'CREATE INDEX idx_orders_lookup ON cached_orders(user_id, language_code)',
  );
  await db.execute(
    'CREATE INDEX idx_payments_lookup ON cached_payments(user_id, language_code)',
  );
  await db.execute(
    'CREATE INDEX idx_shipment_lookup ON cached_shipment_addresses(user_id, language_code)',
  );
  await db.execute(
    'CREATE INDEX idx_images_lru ON cached_images(last_accessed_at)',
  );
}

/// Applies idempotent post-open DDL upgrades and legacy cleanup on [db].
Future<void> ensureAppDatabaseUpgrades(Database db) async {
  await db.execute(
    'CREATE TABLE IF NOT EXISTS app_preferences (key TEXT PRIMARY KEY, value TEXT)',
  );
  await db.execute('''
    CREATE TABLE IF NOT EXISTS cached_categories (
      id TEXT,
      user_id TEXT,
      language_code TEXT,
      title TEXT,
      count TEXT,
      image_url TEXT,
      cached_at INTEGER,
      PRIMARY KEY (id, user_id, language_code)
    )
  ''');
  await db.execute(
    'CREATE INDEX IF NOT EXISTS idx_categories_lookup ON cached_categories(user_id, language_code)',
  );

  const alterStatements = [
    'ALTER TABLE cached_products ADD COLUMN stock_id INTEGER',
    'ALTER TABLE cached_products ADD COLUMN encoded_stock_id TEXT',
    'ALTER TABLE cached_products ADD COLUMN available_quantity INTEGER',
    'ALTER TABLE cached_orders ADD COLUMN payment_method TEXT',
    'ALTER TABLE cached_orders ADD COLUMN payment_url TEXT',
    'ALTER TABLE cached_brands ADD COLUMN country TEXT',
    'ALTER TABLE cached_brands ADD COLUMN country_flag TEXT',
    'ALTER TABLE cached_orders ADD COLUMN payment_expires_at TEXT',
    'ALTER TABLE cached_orders ADD COLUMN invoice_id TEXT',
    'ALTER TABLE cached_orders ADD COLUMN raw_json TEXT',
    'ALTER TABLE cached_payments ADD COLUMN raw_json TEXT',
  ];
  for (final sql in alterStatements) {
    try {
      await db.execute(sql);
    } catch (_) {}
  }

  try {
    // Purge legacy mock products cached in older builds
    await db.delete('cached_products', where: "id LIKE 'p%'");
  } catch (_) {}
}
