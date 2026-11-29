import 'dart:async';

import 'package:flutter/material.dart';
import 'package:layatanahi_auth_kit/layatanahi_auth_kit.dart';
import 'package:layatanahi_mobile/layouts/controller/app_locale_helper.dart';
import 'package:layatanahi_mobile/services/app_date_formatter.dart';
import 'package:layatanahi_mobile/services/app_image_cache_service.dart';
import 'package:layatanahi_mobile/services/cache/app_cache_store.dart';
import 'package:layatanahi_mobile/services/cache/app_preferences_store.dart';
import 'package:layatanahi_mobile/services/cache/legacy_sqlite_migrator.dart';
import 'package:layatanahi_mobile/services/secure_token_storage.dart';

/// Output produced when initializing persistent local storage at app startup.
class AppStorageInitResult {
  /// Restored locale if the user had saved a manual preference.
  final Locale? savedLocale;

  /// Restored calendar system preference, if any.
  final AppCalendarType? calendarType;

  /// Restored active multi-account session, or `null` when signed out.
  final SavedAccountSession? activeAccount;

  /// Retained for compatibility; always `false` once SQLite session storage
  /// is retired.
  final bool clearedStaleLegacySession;

  /// Creates an [AppStorageInitResult].
  const AppStorageInitResult({
    this.savedLocale,
    this.calendarType,
    this.activeAccount,
    this.clearedStaleLegacySession = false,
  });
}

/// Performs initial preference store, JSON cache, image cache, legacy cleanup,
/// and multi-account registry hydration during application startup.
Future<AppStorageInitResult?> initializeAppStorage({
  required SavedAccountRegistry accountRegistry,
  required Locale currentLocale,
}) async {
  try {
    await AppPreferencesStore.instance.init();
    await AppCacheStore.instance.init();
    await AppImageCacheService.instance.init();
    unawaited(
      LegacySqliteMigrator.migrateAndCleanupIfNeeded().catchError((_) => false),
    );
    unawaited(AppCacheStore.instance.sweepExpired().catchError((_) => 0));

    Locale? resolvedLocale;
    final savedLang = AppPreferencesStore.instance.getString(
      AppPreferencesStore.keyAppLanguage,
    );
    if (savedLang != null && savedLang.isNotEmpty) {
      resolvedLocale = AppLocaleHelper.fromSavedLanguageCode(savedLang);
    }

    AppCalendarType? resolvedCalendar;
    final savedCalendar = AppPreferencesStore.instance.getString(
      AppPreferencesStore.keyAppCalendarType,
    );
    if (savedCalendar != null && savedCalendar.isNotEmpty) {
      resolvedCalendar = AppCalendarTypeExtension.fromString(savedCalendar);
    }

    final secureToken = await SecureTokenStorage.instance.readToken();
    final registryState = await accountRegistry.load(legacyToken: secureToken);

    final activeAccount = registryState.activeAccount;
    if (activeAccount != null) {
      await SecureTokenStorage.instance.writeToken(activeAccount.token);
    }

    return AppStorageInitResult(
      savedLocale: resolvedLocale,
      calendarType: resolvedCalendar,
      activeAccount: activeAccount,
      clearedStaleLegacySession: false,
    );
  } catch (_) {
    return null;
  }
}
